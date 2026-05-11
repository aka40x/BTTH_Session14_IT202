USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE ProcessEquipmentPurchase (
	IN p_MaBenhNhan INT,
    IN p_MaSanPham INT,
    IN p_SoLuong INT,
    OUT p_thongBao VARCHAR(100)
)
BEGIN
	DECLARE v_soLuong INT DEFAULT 0;
    DECLARE v_gia DECIMAL(10,2);

    DECLARE v_soDu DECIMAL(10,2);
    DECLARE v_trangThai VARCHAR(20);

    DECLARE v_tong DECIMAL(10,2);
    
    START TRANSACTION;

	SELECT stock, price
    INTO v_soLuong, v_gia
    FROM Products
    WHERE product_id = p_MaSanPham;
    
    IF p_SoLuong > v_soLuong THEN
		ROLLBACK;
        SET p_thongBao = 'Số lượng tồn kho không đủ';
	ELSE
		SELECT balance, status
        INTO v_soDu, v_trangThai
        FROM wallets
        WHERE patient_id = p_MaBenhNhan;
        
        IF v_trangThai = 'Inactive' THEN
			ROLLBACK;
            SET p_thongBao = 'Ví đang bị khóa';
		ELSE
			SET v_tong = p_soLuong * v_gia;
            
            IF v_tong > v_soDu THEN
				ROLLBACK;
                SET p_thongBao = 'Số dư trong ví không đủ';
			ELSE 
				UPDATE products
                SET stock = stock - p_soLuong
                WHERE product_id = p_MaSanPham;
                UPDATE Wallets
                SET balance = balance - v_tong
                WHERE patient_id = p_MaBenhNhan;
	COMMIT;
	SET p_thongBao = 'Thành công: Đã xử lý đơn hàng';

			END IF;

		END IF;

	END IF;
END //
DELIMITER ;

CALL ProcessEquipmentPurchase(1, 1, 2, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(1, 2, 100, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(3, 2, 1, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(2, 1, 1, @msg);
SELECT @msg;

SELECT * FROM Products;

SELECT * FROM Wallets;