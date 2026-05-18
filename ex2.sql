USE RikkeiClinicDB;

-- 1. Xóa Trigger cũ bị lỗi logic (Dùng NEW thay vì OLD)
DROP TRIGGER IF EXISTS PreventStatusRevert;

-- 2. Tạo lại Trigger mới với logic chuẩn
DELIMITER $$

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu trạng thái đã là 'Completed', hệ thống sẽ chặn mọi cập nhật tiếp theo
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thay đổi thông tin của lịch khám đã hoàn thành!';
    END IF;
END $$

DELIMITER ;

-- 3. Lệnh kiểm chứng sau khi sửa:
UPDATE Appointments SET status = 'Completed' WHERE appointment_id = 104;

-- Thao tác này sẽ bị chặn (Sửa thông tin sau khi đã Completed)
-- UPDATE Appointments SET status = 'Pending' WHERE appointment_id = 104;