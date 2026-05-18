USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS PayHospitalFeeSafe;
DELIMITER $$

CREATE PROCEDURE PayHospitalFeeSafe(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống - giao dịch đã được hoàn tác';
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số tiền thanh toán không hợp lệ';

    ELSE

        SELECT balance
        INTO v_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;

        IF v_balance < p_amount THEN

            ROLLBACK;

            SET p_message = 'Lỗi: Số dư ví không đủ';

        ELSE

            UPDATE Wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;

            UPDATE Patient_Invoices
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message = 'Thanh toán thành công';

        END IF;

    END IF;

END $$

DELIMITER ;

-- KIỂM THỬ TRƯỜNG HỢP 1
-- GIAO DỊCH HỢP LỆ

CALL PayHospitalFeeSafe(1, 100000, @msg);

SELECT @msg;

SELECT * FROM Wallets
WHERE patient_id = 1;

SELECT * FROM Patient_Invoices
WHERE patient_id = 1;

-- KIỂM THỬ TRƯỜNG HỢP 2
-- SỐ DƯ KHÔNG ĐỦ

CALL PayHospitalFeeSafe(2, 200000, @msg);

SELECT @msg;

SELECT * FROM Wallets
WHERE patient_id = 2;

SELECT * FROM Patient_Invoices
WHERE patient_id = 2;

-- KIỂM THỬ TRƯỜNG HỢP 3
-- SỐ TIỀN ÂM

CALL PayHospitalFeeSafe(1, -50000, @msg);

SELECT @msg;

SELECT * FROM Wallets
WHERE patient_id = 1;

SELECT * FROM Patient_Invoices
WHERE patient_id = 1;