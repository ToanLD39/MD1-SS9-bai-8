CREATE OR REPLACE FUNCTION add_order_and_update_customer(p_customer_id INT, p_amount NUMERIC)
RETURNS VOID AS $$
DECLARE
    customer_exists BOOLEAN;
BEGIN
    -- Kiểm tra xem customer_id có tồn tại không
    SELECT EXISTS(SELECT 1 FROM Customers WHERE customer_id = p_customer_id) INTO customer_exists;

    IF NOT customer_exists THEN
        RAISE EXCEPTION 'Khách hàng không tồn tại';
    END IF;

    -- Thêm đơn hàng mới vào bảng Orders
    INSERT INTO Orders (customer_id, total_amount) VALUES (p_customer_id, p_amount);

    -- Cập nhật total_spent trong bảng Customers
    UPDATE Customers
    SET total_spent = total_spent + p_amount
    WHERE customer_id = p_customer_id;
END;
$$ LANGUAGE plpgsql;

-- Gọi procedure với customer_id = 999 (không tồn tại) → sẽ báo lỗi
CALL add_order_and_update_customer(999, 1000);

-- Gọi procedure với customer_id = 1 (tồn tại) → thành công
CALL add_order_and_update_customer(1, 500);

-- Kiểm tra kết quả trên cả hai bảng
SELECT * FROM Orders;
SELECT * FROM Customers;
