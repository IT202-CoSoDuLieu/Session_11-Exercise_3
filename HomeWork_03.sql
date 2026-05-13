CREATE DATABASE homework03_session11_db;
USE homework03_session11_db;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Inventories (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE Services (
    service_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL
);

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Service_Usages (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_price DECIMAL(18,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id)
);

INSERT INTO Patients VALUES (1, 'Nguyen Van An', '0901111222', '1990-05-15'), (2, 'Tran Thi Binh', '0912222333', '1985-08-20'), (3, 'Le Hoang Cuong', '0923333444', '2000-12-01');
INSERT INTO Employees VALUES (101, 'Dr. Hoang Minh', 'Doctor', 20000.00), (102, 'Dr. Lan Anh', 'Doctor', 25000.00), (103, 'Nurse Thu Ha', 'Nurse', 12000.00);
INSERT INTO Departments VALUES (1, 'Khoa Ngoai'), (2, 'Khoa Nội'), (3, 'Khoa ICU');
INSERT INTO Beds VALUES (101, 1, 1), (201, 2, NULL), (301, 3, 2);
INSERT INTO Appointments VALUES (104, 1, 101, '2026-06-10 08:30:00', 'Pending'), (105, 2, 102, '2026-05-01 09:00:00', 'Completed'), (106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');
INSERT INTO Inventories VALUES (10, 'Khau trang y te N95', 1000), (11, 'Gang tay vo trung', 500), (12, 'Dung dich sat khuan', 200);
INSERT INTO Medicines VALUES (1, 'Amoxicillin 500mg', 15000, 100), (2, 'Panadol Extra', 5000, 5);
INSERT INTO Patient_Invoices VALUES (1, 1500000.00, NOW()), (2, 0, NOW()), (3, 0, NOW());
INSERT INTO Products (name, price, stock) VALUES ('May do huyet ap Omron', 850000.00, 20), ('May do duong huyet', 450000.00, 15);
INSERT INTO Services VALUES (1, 'Sieu am o bung', 200000.00), (2, 'Xet nghiem mau', 150000.00), (3, 'Chup X-Quang', 250000.00);
INSERT INTO Wallets VALUES (1, 500000.00, 'Active'), (2, 50000.00, 'Active'), (3, 1000000.00, 'Inactive');

DROP PROCEDURE IF EXISTS CancelAppointment;
DELIMITER //
CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM Appointments WHERE appointment_id = p_appointment_id;
    IF v_status IS NULL THEN
        SELECT 'Lỗi: Không tìm thấy mã lịch khám.' AS Message;
    ELSEIF v_status = 'Pending' THEN
        UPDATE Appointments SET status = 'Cancelled' WHERE appointment_id = p_appointment_id;
        SELECT 'Thành công: Lịch khám đã được hủy.' AS Message;
    ELSE
        SELECT CONCAT('Lỗi: Không thể hủy lịch khám đang ở trạng thái ', v_status) AS Message;
    END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS AddInventory;
DELIMITER //
CREATE PROCEDURE AddInventory(IN p_item_id INT, IN p_quantity INT)
BEGIN
    IF p_quantity <= 0 THEN
        SELECT 'Lỗi: Số lượng nhập kho phải lớn hơn 0!' AS Message;
    ELSE
        UPDATE Inventories SET stock_quantity = stock_quantity + p_quantity WHERE item_id = p_item_id;
        SELECT 'Thành công: Đã cập nhật số lượng nhập kho.' AS Message;
    END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS CalculateDischargeCost;
DELIMITER //
CREATE PROCEDURE CalculateDischargeCost(
    IN p_total_cost DECIMAL(18,2),
    IN p_patient_type VARCHAR(20),
    OUT p_final_amount DECIMAL(18,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    IF p_total_cost <= 0 THEN
        SET p_final_amount = 0;
        SET p_status_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        CASE p_patient_type
            WHEN 'BHYT' THEN SET p_final_amount = p_total_cost * 0.2;
            WHEN 'VIP' THEN SET p_final_amount = p_total_cost * 0.9;
            WHEN 'THUONG' THEN SET p_final_amount = p_total_cost;
            ELSE SET p_final_amount = p_total_cost;
        END CASE;
        SET p_status_message = 'Đã tính toán xong';
    END IF;
END //
DELIMITER ;

CALL CancelAppointment(105); 
CALL AddInventory(10, -500);
CALL CalculateDischargeCost(1000000, 'BHYT', @final1, @msg1);
SELECT @final1 AS So_Tien_Phai_Dong, @msg1 AS Thong_Bao;
CALL CalculateDischargeCost(1000000, 'VIP', @final2, @msg2);
SELECT @final2 AS So_Tien_Phai_Dong, @msg2 AS Thong_Bao;
CALL CalculateDischargeCost(1000000, 'THUONG', @final3, @msg3);
SELECT @final3 AS So_Tien_Phai_Dong, @msg3 AS Thong_Bao;
CALL CalculateDischargeCost(-500000, 'BHYT', @final4, @msg4); -- test sai
SELECT @final4 AS So_Tien_Phai_Dong, @msg4 AS Thong_Bao;