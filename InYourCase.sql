
-- 1. CUSTOMER
CREATE TABLE Customer (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    complete_address VARCHAR(300) NOT NULL,
    email VARCHAR(150),
    contact_number VARCHAR(20) NOT NULL
);

-- 2. PHONE
CREATE TABLE Phone (
    phone_id INT IDENTITY(1,1) PRIMARY KEY,
    unitname VARCHAR(100) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',

    CHECK (status IN ('Available', 'Unavailable'))
);

-- 3. TEMPLATE
CREATE TABLE Template (
    template_id INT IDENTITY(1,1) PRIMARY KEY,
    template_name VARCHAR(50) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',

    CHECK (status IN ('Available', 'Unavailable'))
);

-- 4. REGULAR INK
CREATE TABLE Ink (
    ink_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    hexnumber CHAR(7) NOT NULL,
    capacity_ml DECIMAL(10,2) NOT NULL,
    remaining_ml DECIMAL(10,2) NOT NULL,

    status AS (
        CASE
            WHEN remaining_ml <= 0 THEN 'Unavailable'
            ELSE 'Available'
        END
    ) PERSISTED,

    CHECK (capacity_ml > 0),
    CHECK (remaining_ml >= 0),
    CHECK (remaining_ml <= capacity_ml)
);

-- 5. PHOTO INK
CREATE TABLE PhotoInk (
    PInk_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    hexnumber CHAR(7) NOT NULL,
    capacity_ml DECIMAL(10,2) NOT NULL,
    remaining_ml DECIMAL(10,2) NOT NULL,

    status AS (
        CASE
            WHEN remaining_ml <= 0 THEN 'Unavailable'
            ELSE 'Available'
        END
    ) PERSISTED,

    CHECK (capacity_ml > 0),
    CHECK (remaining_ml >= 0),
    CHECK (remaining_ml <= capacity_ml)
);

-- 6. PRODUCT / CUSTOMER ORDER
CREATE TABLE Product (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_id INT NOT NULL,
    phone_id INT NOT NULL,
    template_id INT NOT NULL,

    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id),

    FOREIGN KEY (phone_id)
        REFERENCES Phone(phone_id),

    FOREIGN KEY (template_id)
        REFERENCES Template(template_id)
);

-- 7. PRODUCT CUSTOMIZATION
CREATE TABLE ProductCustomization (
    customization_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,

    BGInkID INT NULL,
    DesignInkID INT NULL,
    AccentInkID INT NULL,

    uploaded_photo VARCHAR(500) NULL,

    FOREIGN KEY (product_id)
        REFERENCES Product(product_id),

    FOREIGN KEY (BGInkID)
        REFERENCES Ink(ink_id),

    FOREIGN KEY (DesignInkID)
        REFERENCES Ink(ink_id),

    FOREIGN KEY (AccentInkID)
        REFERENCES Ink(ink_id)
);

-- 8. TEMPLATE COMPONENT
CREATE TABLE TemplateComponent (
    component_id INT IDENTITY(1,1) PRIMARY KEY,
    template_id INT NOT NULL,
    component_name VARCHAR(50) NOT NULL,

    FOREIGN KEY (template_id)
        REFERENCES Template(template_id),

    UNIQUE (template_id, component_name)
);

-- 9. INK CONSUMPTION RULE
CREATE TABLE InkConsumptionRule (
    rule_id INT IDENTITY(1,1) PRIMARY KEY,
    component_id INT NOT NULL,
    ink_type VARCHAR(20) NOT NULL,
    consumption_percentage DECIMAL(5,2) NOT NULL,

    FOREIGN KEY (component_id)
        REFERENCES TemplateComponent(component_id),

    CHECK (ink_type IN ('Regular', 'Photo')),
    CHECK (
        consumption_percentage > 0
        AND consumption_percentage <= 100
    ),

    UNIQUE (component_id, ink_type)
);

-- 10. PRODUCTION
CREATE TABLE Production (
    production_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,

    production_status VARCHAR(30) NOT NULL
        DEFAULT 'Pending',

    start_date DATETIME2 NULL,
    finished_date DATETIME2 NULL,

    FOREIGN KEY (product_id)
        REFERENCES Product(product_id),

    CHECK (
        production_status IN (
            'Pending',
            'In Progress',
            'Completed',
            'Cancelled'
        )
    )
);

-- 11. INK TRANSACTION
CREATE TABLE InkTransaction (
    transaction_id INT IDENTITY(1,1) PRIMARY KEY,

    ink_id INT NULL,
    PInk_id INT NULL,
    product_id INT NULL,

    transaction_type VARCHAR(20) NOT NULL,
    quantity_ml DECIMAL(10,2) NOT NULL,

    transaction_date DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    remarks VARCHAR(255),

    FOREIGN KEY (ink_id)
        REFERENCES Ink(ink_id),

    FOREIGN KEY (PInk_id)
        REFERENCES PhotoInk(PInk_id),

    FOREIGN KEY (product_id)
        REFERENCES Product(product_id),

    CHECK (
        (ink_id IS NOT NULL AND PInk_id IS NULL)
        OR
        (ink_id IS NULL AND PInk_id IS NOT NULL)
    ),

    CHECK (
        transaction_type IN ('Deduction', 'Restock')
    ),

    CHECK (quantity_ml > 0)
);
GO


INSERT INTO Template (template_name)
VALUES
('Stripe'),
('Polka Dots'),
('Photo');

-- STRIPE COMPONENTS
INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Background'
FROM Template WHERE template_name = 'Stripe';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Stripe'
FROM Template WHERE template_name = 'Stripe';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Accent'
FROM Template WHERE template_name = 'Stripe';


-- POLKA DOTS COMPONENTS
INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Background'
FROM Template WHERE template_name = 'Polka Dots';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Polka Dots'
FROM Template WHERE template_name = 'Polka Dots';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Accent'
FROM Template WHERE template_name = 'Polka Dots';


-- PHOTO COMPONENTS
INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Background'
FROM Template WHERE template_name = 'Photo';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Photo'
FROM Template WHERE template_name = 'Photo';

INSERT INTO TemplateComponent
(template_id, component_name)
SELECT template_id, 'Accent'
FROM Template WHERE template_name = 'Photo';
GO


INSERT INTO InkConsumptionRule
(component_id, ink_type, consumption_percentage)

SELECT
    TC.component_id,
    CASE
        WHEN T.template_name = 'Photo'
             AND TC.component_name = 'Photo'
        THEN 'Photo'
        ELSE 'Regular'
    END,

    CASE
        WHEN TC.component_name = 'Background'
             AND T.template_name IN ('Stripe', 'Polka Dots')
        THEN 13.00

        WHEN TC.component_name = 'Stripe'
        THEN 5.00

        WHEN TC.component_name = 'Polka Dots'
        THEN 5.00

        WHEN TC.component_name = 'Accent'
             AND T.template_name IN ('Stripe', 'Polka Dots')
        THEN 2.00

        WHEN TC.component_name = 'Background'
             AND T.template_name = 'Photo'
        THEN 8.00

        WHEN TC.component_name = 'Photo'
        THEN 10.00

        WHEN TC.component_name = 'Accent'
             AND T.template_name = 'Photo'
        THEN 2.00
    END

FROM TemplateComponent TC
INNER JOIN Template T
    ON TC.template_id = T.template_id;
GO

INSERT INTO PhotoInk
(name, hexnumber, capacity_ml, remaining_ml)
VALUES
('Yellow',  '#FFFF00', 100, 100),
('Magenta', '#FF00FF', 100, 100),
('Cyan',    '#00FFFF', 100, 100),
('Black',   '#000000', 100, 100);

INSERT INTO Ink (Name, hexnumber, capacity_ml, remaining_ml)
VALUES
('Baby Pink', '#F4C2C2'),
('Burgundy', '#800020'),
('Cream', '#FFF1D0'),
('Beige', '#E8DCC4'),
('Lilac', '#D8B4E2'),
('Baby Blue', '#A7C7E7'),
('Sage Green', '#A3B18A'),
('Peach', '#FFCBA4'),
('Chocolate Brown', '#7B4B2A'),
('White', '#FFFFFF');