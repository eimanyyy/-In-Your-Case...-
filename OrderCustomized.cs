using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace IN_YOUR_CASE
{
    public partial class CustomizedCases : Form
    {
        private readonly string[] phoneModels =
       {
            "iPhone 13 mini", "iPhone 13", "iPhone 13 Pro", "iPhone 13 Pro Max",
            "iPhone SE (3rd generation)", "iPhone 14", "iPhone 14 Plus", "iPhone 14 Pro",
            "iPhone 14 Pro Max", "iPhone 15", "iPhone 15 Plus", "iPhone 15 Pro",
            "iPhone 15 Pro Max", "iPhone 16", "iPhone 16 Plus", "iPhone 16 Pro",
            "iPhone 16 Pro Max", "iPhone 16e", "iPhone 17", "iPhone Air",
            "iPhone 17 Pro", "iPhone 17 Pro Max", "iPhone 17e", "iPhone 18 Pro",
            "iPhone 18 Pro Max"
        };
        private readonly Dictionary<string, Color> caseColors =
            new Dictionary<string, Color>
        {
            { "Baby Pink", ColorTranslator.FromHtml("#F4C2C2") },
            { "Burgundy", ColorTranslator.FromHtml("#800020") },
            { "Cream", ColorTranslator.FromHtml("#FFF1D0") },
            { "Beige", ColorTranslator.FromHtml("#E8DCC4") },
            { "Lilac", ColorTranslator.FromHtml("#D8B4E2") },
            { "Baby Blue", ColorTranslator.FromHtml("#A7C7E7") },
            { "Sage Green", ColorTranslator.FromHtml("#A3B18A") },
            { "Peach", ColorTranslator.FromHtml("#FFCBA4") },
            { "Chocolate Brown", ColorTranslator.FromHtml("#7B4B2A") },
            { "White", Color.White }
        };

        private Image uploadedPhoto;
        private bool wasCheckedBeforeClick;
        public CustomizedCases()
        {
            InitializeComponent();
            WireUpEvents();
        }

        private void WireUpEvents()
        {
            Load += CustomizedCases_Load;
            FormClosed += CustomizedCases_FormClosed;

            cbUnitSelection.SelectedIndexChanged += OptionsChanged;
            cbAccent.SelectedIndexChanged += OptionsChanged;
            cbBackground.SelectedIndexChanged += OptionsChanged;

            foreach (RadioButton radio in new[]
            {
                rbStripes, rbPolkaDots, rbPhoto
            })
            {
                radio.MouseDown += DesignRadio_MouseDown;
                radio.Click += DesignRadio_Click;
            }

            btnChooseFile.Click += btnChooseFile_Click;
            btnClear.Click += btnClear_Click;
        }

        private void CustomizedCases_Load(object sender, EventArgs e)
        {
            FillDropdown(cbUnitSelection, phoneModels);
            FillDropdown(cbAccent, caseColors.Keys);
            FillDropdown(cbBackground, caseColors.Keys);

            UpdatePreview();
        }

        private void FillDropdown(
            ComboBox box, IEnumerable<string> items)
        {
            if (box.Items.Count == 0)
            {
                foreach (string item in items)
                {
                    box.Items.Add(item);
                }
            }

            if (box.SelectedIndex == -1)
            {
                box.SelectedIndex = 0;
            }
        }

        private void DesignRadio_MouseDown(object sender, MouseEventArgs e)
        {
            RadioButton clicked = (RadioButton)sender;
            wasCheckedBeforeClick = clicked.Checked;
        }

        private void DesignRadio_Click(object sender, EventArgs e)
        {
            RadioButton clicked = (RadioButton)sender;

            if (wasCheckedBeforeClick)
            {
                SelectDesign(null);
            }
            else
            {
                SelectDesign(clicked);
            }

            UpdatePreview();
        }

        private void SelectDesign(RadioButton chosen)
        {
            rbStripes.Checked = (chosen == rbStripes);
            rbPolkaDots.Checked = (chosen == rbPolkaDots);
            rbPhoto.Checked = (chosen == rbPhoto);
        }
        private void btnChooseFile_Click(object sender, EventArgs e)
        {
            using (OpenFileDialog dialog = new OpenFileDialog())
            {
                dialog.Title = "Select a Phone Case Design";
                dialog.Filter = "Image Files|*.jpg;*.jpeg;*.png;*.bmp";

                if (dialog.ShowDialog() != DialogResult.OK)
                    return;

                try
                {
                    Bitmap newPhoto;

                    using (Image fromFile = Image.FromFile(dialog.FileName))
                    {
                        newPhoto = new Bitmap(fromFile);
                    }

                    uploadedPhoto?.Dispose();
                    uploadedPhoto = newPhoto;
                }
                catch (Exception ex)
                {
                    MessageBox.Show(
                        "Unable to load the selected image.\n" + ex.Message, "Upload Error",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error);

                    return;
                }

                lblFileName.Text = Path.GetFileName(dialog.FileName);
                SelectDesign(rbPhoto);
                UpdatePreview();
            }
        }

        private void btnClear_Click(object sender, EventArgs e)
        {
            uploadedPhoto?.Dispose();
            uploadedPhoto = null;
            lblFileName.Text = "No Photo Selected yet.";

            UpdatePreview();
        }

        private void CustomizedCases_FormClosed(object sender, FormClosedEventArgs e)
        {
            uploadedPhoto?.Dispose();
            uploadedPhoto = null;
        }
        
    private void OptionsChanged(object sender, EventArgs e)
        {
            UpdatePreview();
        }

        private void UpdatePreview()
        {
            lblModelDetails.Text = cbUnitSelection.Text;

            lblModelDetails.Text =
                "Design: " +
                (rbStripes.Checked ? "\nSTRIPES" :
                 rbPolkaDots.Checked ? "\nPOLKA DOTS" :
                 rbPhoto.Checked ? "\nPHOTO" :
                 "\nNo design selected") +
                 "\nAccent: " + cbAccent.Text +
                 "\nBackground: " + cbBackground.Text;
        }
    }
}

