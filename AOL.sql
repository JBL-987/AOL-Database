CREATE TABLE HotelBranch (
    Branch_id VARCHAR(36) NOT NULL,
    Branch_name VARCHAR(200) NOT NULL,
    Address VARCHAR(500),
    City VARCHAR(100),
    Province VARCHAR(100),
    Country VARCHAR(100),
    Postal_code VARCHAR(20),
    Phone_number VARCHAR(50),
    Email VARCHAR(100),
    Manager_id VARCHAR(36),
    PRIMARY KEY (Branch_id),
    UNIQUE KEY UQ_HotelBranch_Email (Email),
    CONSTRAINT CK_HotelBranch_EmailFmt CHECK (Email IS NULL OR Email LIKE '%@%.%')
);

CREATE TABLE MsCustomer (
    Customer_id VARCHAR(36) NOT NULL,
    Name VARCHAR(200) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone_number VARCHAR(50),
    Address VARCHAR(500),
    ID_card_number VARCHAR(100),
    Created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Customer_id),
    UNIQUE KEY UQ_MsCustomer_Email (Email),
    CONSTRAINT CK_MsCustomer_EmailFmt CHECK (Email LIKE '%@%.%')
);

CREATE TABLE MsEmployee (
    Employee_id VARCHAR(36) NOT NULL,
    Branch_id VARCHAR(36) NOT NULL,
    Name VARCHAR(200) NOT NULL,
    Position VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone_number VARCHAR(50),
    ID_card_number VARCHAR(100),
    Salary DECIMAL(18,2) NOT NULL DEFAULT 0,
    Active_status TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (Employee_id),
    UNIQUE KEY UQ_MsEmployee_Email (Email),
    CONSTRAINT FK_MsEmployee_Branch FOREIGN KEY (Branch_id) REFERENCES HotelBranch(Branch_id),
    CONSTRAINT CK_MsEmployee_EmailFmt CHECK (Email IS NULL OR Email LIKE '%@%.%'),
    CONSTRAINT CK_MsEmployee_Active CHECK (Active_status IN (0,1))
);

ALTER TABLE HotelBranch
ADD CONSTRAINT FK_HotelBranch_Manager FOREIGN KEY (Manager_id) REFERENCES MsEmployee(Employee_id);

CREATE TABLE MsRoom (
    Room_id VARCHAR(36) NOT NULL,
    Branch_id VARCHAR(36) NOT NULL,
    Room_number VARCHAR(50) NOT NULL,
    Room_type VARCHAR(100) NOT NULL,
    Capacity INT NOT NULL,
    Price_per_night DECIMAL(18,2) NOT NULL,
    Status TINYINT(1) NOT NULL DEFAULT 1,
    Floor INT,
    Description VARCHAR(500),
    PRIMARY KEY (Room_id),
    CONSTRAINT FK_MsRoom_Branch FOREIGN KEY (Branch_id) REFERENCES HotelBranch(Branch_id),
    UNIQUE KEY UQ_MsRoom_BranchRoom (Branch_id, Room_number),
    CONSTRAINT CK_MsRoom_Status CHECK (Status IN (0,1)),
    CONSTRAINT CK_MsRoom_Capacity CHECK (Capacity > 0),
    CONSTRAINT CK_MsRoom_Price CHECK (Price_per_night >= 0)
);

CREATE TABLE MsRoomImages (
    Image_id VARCHAR(36) NOT NULL,
    Room_id VARCHAR(36) NOT NULL,
    Image_link VARCHAR(2000) NOT NULL,
    PRIMARY KEY (Image_id),
    CONSTRAINT FK_MsRoomImages_Room FOREIGN KEY (Room_id) REFERENCES MsRoom(Room_id) ON DELETE CASCADE
);

CREATE TABLE MsFacility (
    Facility_id VARCHAR(36) NOT NULL,
    Branch_id VARCHAR(36) NOT NULL,
    Name VARCHAR(200) NOT NULL,
    Facility_type VARCHAR(100) NOT NULL,
    Status TINYINT(1) NOT NULL DEFAULT 1,
    Description VARCHAR(500),
    Capacity INT,
    Price_per_day DECIMAL(18,2),
    PRIMARY KEY (Facility_id),
    CONSTRAINT FK_MsFacility_Branch FOREIGN KEY (Branch_id) REFERENCES HotelBranch(Branch_id),
    CONSTRAINT CK_MsFacility_Status CHECK (Status IN (0,1)),
    CONSTRAINT CK_MsFacility_Capacity CHECK (Capacity IS NULL OR Capacity >= 0),
    CONSTRAINT CK_MsFacility_Price CHECK (Price_per_day IS NULL OR Price_per_day >= 0)
);

CREATE TABLE MsMenu (
    Menu_id VARCHAR(36) NOT NULL,
    Branch_id VARCHAR(36) NOT NULL,
    Name VARCHAR(200) NOT NULL,
    Category VARCHAR(100) NOT NULL,
    Price DECIMAL(18,2) NOT NULL,
    Description VARCHAR(500),
    PRIMARY KEY (Menu_id),
    CONSTRAINT FK_MsMenu_Branch FOREIGN KEY (Branch_id) REFERENCES HotelBranch(Branch_id),
    UNIQUE KEY UQ_MsMenu_BranchName (Branch_id, Name),
    CONSTRAINT CK_MsMenu_Price CHECK (Price >= 0)
);

CREATE TABLE TrReservation (
    Reservation_id VARCHAR(36) NOT NULL,
    Booking_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Check_in_date DATETIME NOT NULL,
    Check_out_date DATETIME NOT NULL,
    Total_price DECIMAL(18,2) NOT NULL DEFAULT 0,
    Reservation_status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    Customer_id VARCHAR(36) NOT NULL,
    Room_id VARCHAR(36) NOT NULL,
    Employee_id VARCHAR(36),
    PRIMARY KEY (Reservation_id),
    CONSTRAINT FK_TrRes_Customer FOREIGN KEY (Customer_id) REFERENCES MsCustomer(Customer_id),
    CONSTRAINT FK_TrRes_Room FOREIGN KEY (Room_id) REFERENCES MsRoom(Room_id),
    CONSTRAINT FK_TrRes_Employee FOREIGN KEY (Employee_id) REFERENCES MsEmployee(Employee_id),
    CONSTRAINT CK_TrRes_Dates CHECK (Check_out_date > Check_in_date),
    CONSTRAINT CK_TrRes_Status CHECK (Reservation_status IN ('Pending','Confirmed','Cancelled')),
    CONSTRAINT CK_TrRes_Total CHECK (Total_price >= 0)
);

CREATE TABLE TrPayment (
    Payment_id VARCHAR(36) NOT NULL,
    Reservation_id VARCHAR(36) NOT NULL,
    Payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Amount DECIMAL(18,2) NOT NULL,
    Payment_method VARCHAR(100) NOT NULL,
    Payment_status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (Payment_id),
    CONSTRAINT FK_TrPayment_Reservation FOREIGN KEY (Reservation_id) REFERENCES TrReservation(Reservation_id) ON DELETE CASCADE,
    UNIQUE KEY UQ_TrPayment_Reservation (Reservation_id),
    CONSTRAINT CK_TrPayment_Amount CHECK (Amount >= 0),
    CONSTRAINT CK_TrPayment_Status CHECK (Payment_status IN ('Pending','Paid','Failed'))
);

CREATE TABLE TrRoomService (
    Service_id VARCHAR(36) NOT NULL,
    Reservation_id VARCHAR(36) NOT NULL,
    Service_name VARCHAR(200) NOT NULL,
    Cost DECIMAL(18,2) NOT NULL,
    Service_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Service_id),
    CONSTRAINT FK_TrSvc_Reservation FOREIGN KEY (Reservation_id) REFERENCES TrReservation(Reservation_id) ON DELETE CASCADE,
    CONSTRAINT CK_TrSvc_Cost CHECK (Cost >= 0)
);

CREATE TABLE TrRevenue (
    Revenue_id VARCHAR(36) NOT NULL,
    Reservation_id VARCHAR(36),
    Service_id VARCHAR(36),
    Facility_id VARCHAR(36),
    Amount DECIMAL(18,2) NOT NULL,
    Revenue_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Revenue_type VARCHAR(100) NOT NULL,
    PRIMARY KEY (Revenue_id),
    CONSTRAINT FK_TrRev_Reservation FOREIGN KEY (Reservation_id) REFERENCES TrReservation(Reservation_id),
    CONSTRAINT FK_TrRev_Service FOREIGN KEY (Service_id) REFERENCES TrRoomService(Service_id),
    CONSTRAINT FK_TrRev_Facility FOREIGN KEY (Facility_id) REFERENCES MsFacility(Facility_id),
    CONSTRAINT CK_TrRev_OneSource CHECK (
        (Reservation_id IS NOT NULL AND Service_id IS NULL AND Facility_id IS NULL) OR
        (Reservation_id IS NULL AND Service_id IS NOT NULL AND Facility_id IS NULL) OR
        (Reservation_id IS NULL AND Service_id IS NULL AND Facility_id IS NOT NULL)
    ),
    CONSTRAINT CK_TrRev_Amount CHECK (Amount >= 0)
);

CREATE TABLE TrExpense (
    Expense_id VARCHAR(36) NOT NULL,
    Employee_id VARCHAR(36),
    Branch_id VARCHAR(36),
    Expense_type VARCHAR(100) NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    Expense_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Description VARCHAR(500),
    PRIMARY KEY (Expense_id),
    CONSTRAINT FK_TrExp_Employee FOREIGN KEY (Employee_id) REFERENCES MsEmployee(Employee_id),
    CONSTRAINT FK_TrExp_Branch FOREIGN KEY (Branch_id) REFERENCES HotelBranch(Branch_id),
    CONSTRAINT CK_TrExp_Amount CHECK (Amount >= 0)
);

INSERT INTO HotelBranch (Branch_id, Branch_name, Address, City, Province, Country, Postal_code, Phone_number, Email, Manager_id) VALUES
('BR01', 'Grand Hotel Jakarta', 'Jl. Thamrin No. 1', 'Jakarta', 'DKI Jakarta', 'Indonesia', '10110', '021-123-4567', 'jakarta@grandhotel.com', NULL),
('BR02', 'Grand Hotel Bali', 'Jl. Sunset Road No. 88', 'Denpasar', 'Bali', 'Indonesia', '80361', '0361-234567', 'bali@grandhotel.com', NULL),
('BR03', 'Grand Hotel Surabaya', 'Jl. Pemuda No. 10', 'Surabaya', 'Jawa Timur', 'Indonesia', '60271', '031-345678', 'surabaya@grandhotel.com', NULL);

INSERT INTO MsCustomer (Customer_id, Name, Email, Phone_number, Address, ID_card_number, Created_at) VALUES
('C001', 'Budi Santoso', 'budi@email.com', '81234567890', 'Jl. Sudirman No. 1', '3171000101', '2024-01-15 10:00:00'),
('C002', 'Rina Wijaya', 'rina@email.com', '81987654321', 'Jl. Asia Afrika No. 5', '3173000201', '2024-02-20 14:30:00'),
('C003', 'John Doe', 'john@email.com', '81334444555', 'Sunset Road No. 88', '5171000301', '2024-03-10 09:15:00'),
('C004', 'Jane Smith', 'jane@email.com', '81556677888', 'Jl. Rennon No. 10', '3174000401', '2024-04-05 16:45:00'),
('C005', 'Ahmad Yani', 'ahmad@email.com', '81223344556', 'Jl. Pemuda No. 25', '3571000501', '2024-05-12 11:20:00');

INSERT INTO MsEmployee (Employee_id, Branch_id, Name, Position, Email, Phone_number, ID_card_number, Salary, Active_status) VALUES
('E001', 'BR01', 'Andi Saputra', 'Manager', 'andi@grandhotel.com', '81111111111', '3171001001', 15000000, 1),
('E002', 'BR01', 'Siti Nurhaliza', 'Receptionist', 'siti@grandhotel.com', '81222222222', '3171001002', 6000000, 1),
('E003', 'BR02', 'Dedy Susanto', 'Front Office', 'dedy@grandhotel.com', '81333333333', '5171001003', 7000000, 1),
('E004', 'BR02', 'Fitri Handayani', 'Housekeeping', 'fitri@grandhotel.com', '81444444444', '5171001004', 5500000, 1),
('E005', 'BR03', 'Rizki Ramadhan', 'Security', 'rizki@grandhotel.com', '81555555555', '3571001005', 6000000, 1);

UPDATE HotelBranch SET Manager_id = 'E001' WHERE Branch_id = 'BR01';
UPDATE HotelBranch SET Manager_id = 'E003' WHERE Branch_id = 'BR02';
UPDATE HotelBranch SET Manager_id = 'E005' WHERE Branch_id = 'BR03';

INSERT INTO MsRoom (Room_id, Branch_id, Room_number, Room_type, Capacity, Price_per_night, Status, Floor, Description) VALUES
('RM101', 'BR01', '101', 'Standard', 2, 500000, 1, 1, 'King Bed, Sea View'),
('RM201', 'BR01', '201', 'Deluxe', 3, 800000, 1, 2, 'Queen Bed, City View'),
('RM301', 'BR03', '301', 'Villa', 4, 2500000, 0, 3, 'Private Pool, Garden'),
('RM302', 'BR01', '302', 'Standard', 2, 350000, 0, 1, 'Queen Bed, No View'),
('RM401', 'BR02', '401', 'Superior', 2, 1000000, 1, 4, 'King Bed, Ocean View'),
('RM402', 'BR02', '402', 'Superior', 3, 950000, 1, 4, 'Twin Bed, Garden View');

INSERT INTO MsRoomImages (Image_id, Room_id, Image_link) VALUES
('IMG001', 'RM101', '/images/RM101_bed.jpg'),
('IMG002', 'RM101', '/images/RM101_bath.jpg'),
('IMG003', 'RM201', '/images/hdg/205_living.jpg'),
('IMG004', 'RM301', '/images/hall/301_pool.jpg'),
('IMG005', 'RM401', '/images/bdg/401_garden.jpg');

INSERT INTO MsFacility (Facility_id, Branch_id, Name, Facility_type, Status, Description, Capacity, Price_per_day) VALUES
('FAC01', 'BR01', 'Gym Pass', 'Sport', 1, 'Full Equipment Gym', 50, 100),
('FAC02', 'BR01', 'Meeting Room A', 'Business', 1, 'Projector & Sound System', 30, 2000000),
('FAC03', 'BR02', 'Spa Center', 'Wellness', 1, 'Massage & Sauna', 20, 500000),
('FAC04', 'BR01', 'Karaoke Room', 'Entertainment', 1, 'VIP Room', 10, 500),
('FAC05', 'BR03', 'Swimming Pool', 'Sport', 1, 'Hot & Cold Water', 100, 300);

INSERT INTO MsMenu (Menu_id, Branch_id, Name, Category, Price, Description) VALUES
('SVC01', 'BR01', 'Nasi Goreng', 'Food', 50, 'Indonesian Fried Rice'),
('SVC02', 'BR02', 'Full Spa', 'Wellness', 200, '60 Mins Full Body Massage'),
('SVC03', 'BR03', 'Express Laundry', 'Service', 150, 'Same Day Service'),
('SVC04', 'BR01', 'Breakfast Set', 'Food', 50, 'American Breakfast'),
('SVC05', 'BR02', 'Minibar Refill', 'Service', 150, 'Snacks and Drinks Refill');

INSERT INTO TrReservation (Reservation_id, Booking_time, Check_in_date, Check_out_date, Total_price, Reservation_status, Customer_id, Room_id, Employee_id) VALUES
('RSV001', '2025-10-01 08:00:00', '2025-10-20 14:00:00', '2025-10-25 12:00:00', 2500000, 'Confirmed', 'C001', 'RM101', 'E002'),
('RSV002', '2025-10-02 10:00:00', '2025-10-29 15:00:00', '2025-11-01 11:00:00', 3250000, 'Confirmed', 'C002', 'RM201', 'E002'),
('RSV003', '2025-10-15 14:00:00', '2025-11-05 14:00:00', '2025-12-08 10:00:00', 1200000, 'Confirmed', 'C003', 'RM201', 'E003'),
('RSV004', '2025-10-20 09:00:00', '2025-11-10 16:00:00', '2025-12-15 12:00:00', 950000, 'Cancelled', 'C004', 'RM302', 'E001'),
('RSV005', '2025-10-25 11:00:00', '2025-10-30 13:00:00', '2025-11-02 10:00:00', 1850000, 'Confirmed', 'C005', 'RM401', 'E003');

INSERT INTO TrPayment (Payment_id, Reservation_id, Payment_date, Amount, Payment_method, Payment_status) VALUES
('PAY001', 'RSV001', '2025-10-20 15:00:00', 2500000, 'Credit Card', 'Paid'),
('PAY002', 'RSV002', '2025-11-01 10:00:00', 3250000, 'Bank Transfer', 'Paid'),
('PAY003', 'RSV003', '2025-12-10 14:30:00', 1200000, 'Cash', 'Paid'),
('PAY004', 'RSV004', '2025-12-15 09:15:00', 950000, 'Credit Card', 'Paid'),
('PAY005', 'RSV005', '2025-11-03 16:00:00', 1850000, 'Debit Card', 'Paid');

INSERT INTO TrRoomService (Service_id, Reservation_id, Service_name, Cost, Service_date) VALUES
('TRX_SVC01', 'RSV001', 'Nasi Goreng', 50, '2025-10-20 19:00:00'),
('TRX_SVC02', 'RSV002', 'Full Spa', 200, '2025-11-02 14:00:00'),
('TRX_SVC03', 'RSV003', 'Express Laundry', 150, '2025-12-11 10:00:00'),
('TRX_SVC04', 'RSV004', 'Breakfast Set', 50, '2025-10-26 07:30:00'),
('TRX_SVC05', 'RSV005', 'Minibar Refill', 150, '2025-10-31 18:00:00');

INSERT INTO TrRevenue (Revenue_id, Reservation_id, Service_id, Facility_id, Amount, Revenue_date, Revenue_type) VALUES
('REV001', 'RSV001', NULL, NULL, 2500000, '2025-10-22 12:00:00', 'Room & Service'),
('REV002', 'RSV002', NULL, NULL, 3250000, '2025-11-03 11:00:00', 'Full Package'),
('REV003', 'RSV003', NULL, 'FAC01', 1200000, '2025-12-12 15:00:00', 'Room Rental'),
('REV004', NULL, 'TRX_SVC04', NULL, 950, '2025-10-26 08:00:00', 'Room Charge'),
('REV005', NULL, NULL, 'FAC05', 1300000, '2025-10-10 09:00:00', 'Facility Out');

INSERT INTO TrExpense (Expense_id, Employee_id, Branch_id, Expense_type, Amount, Expense_date, Description) VALUES
('EXP001', 'E001', 'BR01', 'Utilities', 5000000, '2025-10-01 08:00:00', 'Listrik & Air Oktober'),
('EXP002', 'E003', 'BR02', 'Maintenance', 1500000, '2025-10-05 10:00:00', 'Service AC Lobby'),
('EXP003', 'E003', 'BR03', 'Supplies', 1000000, '2025-11-01 14:00:00', 'Toiletries Stock'),
('EXP004', 'E001', 'BR01', 'F&B Stock', 2500000, '2025-10-10 09:00:00', 'Restock Barang & Minyal'),
('EXP005', NULL, 'BR02', 'Payroll', 1000000, '2025-10-25 16:00:00', 'Employee Salaries');

CREATE INDEX idx_room_branch ON MsRoom(Branch_id);
CREATE INDEX idx_room_status ON MsRoom(Status);
CREATE INDEX idx_employee_branch ON MsEmployee(Branch_id);
CREATE INDEX idx_employee_active ON MsEmployee(Active_status);
CREATE INDEX idx_reservation_customer ON TrReservation(Customer_id);
CREATE INDEX idx_reservation_room ON TrReservation(Room_id);
CREATE INDEX idx_reservation_dates ON TrReservation(Check_in_date, Check_out_date);
CREATE INDEX idx_reservation_status ON TrReservation(Reservation_status);
CREATE INDEX idx_payment_reservation ON TrPayment(Reservation_id);
CREATE INDEX idx_service_reservation ON TrRoomService(Reservation_id);
CREATE INDEX idx_revenue_reservation ON TrRevenue(Reservation_id);
CREATE INDEX idx_revenue_date ON TrRevenue(Revenue_date);
CREATE INDEX idx_expense_branch ON TrExpense(Branch_id);
CREATE INDEX idx_expense_date ON TrExpense(Expense_date);

SELECT 
    r.Reservation_id,
    c.Name AS Customer_Name,
    c.Email AS Customer_Email,
    rm.Room_number,
    rm.Room_type,
    hb.Branch_name,
    r.Check_in_date,
    r.Check_out_date,
    r.Total_price,
    r.Reservation_status,
    e.Name AS Employee_Name
FROM TrReservation r
INNER JOIN MsCustomer c ON r.Customer_id = c.Customer_id
INNER JOIN MsRoom rm ON r.Room_id = rm.Room_id
INNER JOIN HotelBranch hb ON rm.Branch_id = hb.Branch_id
LEFT JOIN MsEmployee e ON r.Employee_id = e.Employee_id
ORDER BY r.Booking_time DESC;

SELECT 
    r.Reservation_id,
    c.Name AS Customer_Name,
    rm.Room_number,
    r.Check_in_date,
    r.Check_out_date,
    r.Total_price,
    p.Payment_date,
    p.Amount AS Payment_Amount,
    p.Payment_method,
    p.Payment_status
FROM TrReservation r
INNER JOIN MsCustomer c ON r.Customer_id = c.Customer_id
INNER JOIN MsRoom rm ON r.Room_id = rm.Room_id
INNER JOIN TrPayment p ON r.Reservation_id = p.Reservation_id
WHERE p.Payment_status = 'Paid'
ORDER BY p.Payment_date DESC;

SELECT 
    hb.Branch_name,
    rm.Room_number,
    rm.Room_type,
    rm.Price_per_night,
    rm.Status,
    rm.Floor,
    rm.Description
FROM MsRoom rm
INNER JOIN HotelBranch hb ON rm.Branch_id = hb.Branch_id
WHERE rm.Status = 1 AND hb.Branch_id = 'BR01'
ORDER BY rm.Floor, rm.Room_number;

SELECT 
    r.Reservation_id,
    c.Name AS Customer_Name,
    rm.Room_number,
    rs.Service_name,
    rs.Cost,
    rs.Service_date
FROM TrRoomService rs
INNER JOIN TrReservation r ON rs.Reservation_id = r.Reservation_id
INNER JOIN MsCustomer c ON r.Customer_id = c.Customer_id
INNER JOIN MsRoom rm ON r.Room_id = rm.Room_id
WHERE rs.Service_date >= '2025-10-01'
ORDER BY rs.Service_date DESC;

SELECT 
    hb.Branch_name,
    SUM(rev.Amount) AS Total_Revenue,
    COUNT(rev.Revenue_id) AS Transaction_Count,
    AVG(rev.Amount) AS Average_Revenue
FROM TrRevenue rev
INNER JOIN TrReservation r ON rev.Reservation_id = r.Reservation_id
INNER JOIN MsRoom rm ON r.Room_id = rm.Room_id
INNER JOIN HotelBranch hb ON rm.Branch_id = hb.Branch_id
WHERE rev.Revenue_date >= '2025-10-01'
GROUP BY hb.Branch_id, hb.Branch_name
ORDER BY Total_Revenue DESC;

SELECT 
    e.Name AS Employee_Name,
    e.Position,
    hb.Branch_name,
    e.Salary,
    e.Active_status
FROM MsEmployee e
INNER JOIN HotelBranch hb ON e.Branch_id = hb.Branch_id
WHERE e.Active_status = 1
ORDER BY hb.Branch_name, e.Position;

SELECT 
    hb.Branch_name,
    ex.Expense_type,
    SUM(ex.Amount) AS Total_Expense,
    COUNT(ex.Expense_id) AS Expense_Count
FROM TrExpense ex
INNER JOIN HotelBranch hb ON ex.Branch_id = hb.Branch_id
WHERE ex.Expense_date >= '2025-10-01'
GROUP BY hb.Branch_id, hb.Branch_name, ex.Expense_type
ORDER BY hb.Branch_name, Total_Expense DESC;

SELECT 
    c.Name AS Customer_Name,
    c.Email,
    COUNT(r.Reservation_id) AS Total_Bookings,
    SUM(r.Total_price) AS Total_Spent,
    MAX(r.Check_in_date) AS Last_Check_in
FROM MsCustomer c
INNER JOIN TrReservation r ON c.Customer_id = r.Customer_id
GROUP BY c.Customer_id, c.Name, c.Email
HAVING COUNT(r.Reservation_id) > 0
ORDER BY Total_Spent DESC;

SELECT 
    rm.Room_number,
    rm.Room_type,
    hb.Branch_name,
    r.Check_in_date,
    r.Check_out_date,
    c.Name AS Customer_Name
FROM MsRoom rm
INNER JOIN HotelBranch hb ON rm.Branch_id = hb.Branch_id
LEFT JOIN TrReservation r ON rm.Room_id = r.Room_id 
    AND r.Reservation_status = 'Confirmed'
    AND r.Check_in_date <= '2025-12-31'
    AND r.Check_out_date >= '2025-10-01'
LEFT JOIN MsCustomer c ON r.Customer_id = c.Customer_id
WHERE rm.Status = 1
ORDER BY hb.Branch_name, rm.Room_number;

SELECT 
    hb.Branch_name,
    f.Name AS Facility_Name,
    f.Facility_type,
    f.Capacity,
    f.Price_per_day,
    f.Status
FROM MsFacility f
INNER JOIN HotelBranch hb ON f.Branch_id = hb.Branch_id
WHERE f.Status = 1
ORDER BY hb.Branch_name, f.Facility_type;

SELECT 
    r.Reservation_id,
    c.Name AS Customer_Name,
    rm.Room_number,
    hb.Branch_name,
    r.Check_in_date,
    r.Check_out_date,
    DATEDIFF(r.Check_out_date, r.Check_in_date) AS Nights,
    r.Total_price,
    p.Payment_status,
    GROUP_CONCAT(rs.Service_name SEPARATOR ', ') AS Services_Ordered
FROM TrReservation r
INNER JOIN MsCustomer c ON r.Customer_id = c.Customer_id
INNER JOIN MsRoom rm ON r.Room_id = rm.Room_id
INNER JOIN HotelBranch hb ON rm.Branch_id = hb.Branch_id
LEFT JOIN TrPayment p ON r.Reservation_id = p.Reservation_id
LEFT JOIN TrRoomService rs ON r.Reservation_id = rs.Reservation_id
WHERE r.Reservation_status IN ('Confirmed', 'Pending')
GROUP BY r.Reservation_id, c.Name, rm.Room_number, hb.Branch_name, 
         r.Check_in_date, r.Check_out_date, r.Total_price, p.Payment_status
ORDER BY r.Check_in_date;

SELECT 
    hb.Branch_name,
    COALESCE(SUM(rev.Amount), 0) AS Total_Revenue,
    COALESCE(SUM(ex.Amount), 0) AS Total_Expense,
    COALESCE(SUM(rev.Amount), 0) - COALESCE(SUM(ex.Amount), 0) AS Net_Profit
FROM HotelBranch hb
LEFT JOIN MsRoom rm ON hb.Branch_id = rm.Branch_id
LEFT JOIN TrReservation r ON rm.Room_id = r.Room_id
LEFT JOIN TrRevenue rev ON r.Reservation_id = rev.Reservation_id
    AND rev.Revenue_date >= '2025-10-01'
LEFT JOIN TrExpense ex ON hb.Branch_id = ex.Branch_id
    AND ex.Expense_date >= '2025-10-01'
GROUP BY hb.Branch_id, hb.Branch_name
ORDER BY Net_Profit DESC;