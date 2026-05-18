CREATE DATABASE HospitalWalletDB;
USE HospitalWalletDB;

-- Phan A: Phan tich
-- Input: Ma benh nhan va so tien thanh toan.
-- Output: Thong bao ket qua giao dich.
-- Tham so IN dung de nhan du lieu.
-- Tham so OUT dung de tra thong bao.

-- Cach 1:
-- Thuc hien update truc tiep va rollback khi gap loi.
-- Uu diem: Viet nhanh.
-- Nhuoc diem: Co the bi tru tien truoc khi xay ra loi.

-- Cach 2:
-- Kiem tra du lieu truoc khi update.
-- Neu vi khong du tien hoac so tien <= 0 thi dung giao dich.
-- Uu diem: Bao ve du lieu an toan hon.
-- Nhuoc diem: Xu ly dai hon.

-- Lua chon cach 2 de tranh am vi va mat tien.

CREATE TABLE WalletPatients(
    patient_id CHAR(5) PRIMARY KEY,
    patient_name VARCHAR(100),
    wallet_money DECIMAL(12,2),
    patient_debt DECIMAL(12,2)
);

INSERT INTO WalletPatients
VALUES
('BN01','Le Van A',600000,350000),
('BN02','Pham Thi B',80000,200000);

DROP PROCEDURE IF EXISTS WalletPayment;
DELIMITER //

CREATE PROCEDURE WalletPayment(
    IN p_id CHAR(5),
    IN p_money DECIMAL(12,2),
    OUT p_result VARCHAR(255)
)
BEGIN
    DECLARE current_wallet DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'He thong gap loi';
    END;

    START TRANSACTION;

    SELECT wallet_money
    INTO current_wallet
    FROM WalletPatients
    WHERE patient_id = p_id;

    IF p_money <= 0 THEN

        ROLLBACK;
        SET p_result = 'So tien khong hop le';

    ELSEIF current_wallet < p_money THEN

        ROLLBACK;
        SET p_result = 'Vi khong du tien';

    ELSE

        UPDATE WalletPatients
        SET wallet_money = wallet_money - p_money
        WHERE patient_id = p_id;

        UPDATE WalletPatients
        SET patient_debt = patient_debt - p_money
        WHERE patient_id = p_id;

        COMMIT;
        SET p_result = 'Thanh toan thanh cong';

    END IF;

END //

DELIMITER ;

-- Test 1: Thanh toan hop le
CALL WalletPayment('BN01',100000,@tb1);
SELECT @tb1;

SELECT * FROM WalletPatients;

-- Test 2: Vi khong du tien
CALL WalletPayment('BN02',500000,@tb2);
SELECT @tb2;

SELECT * FROM WalletPatients;

-- Test 3: So tien am
CALL WalletPayment('BN01',-50000,@tb3);
SELECT @tb3;

SELECT * FROM WalletPatients;