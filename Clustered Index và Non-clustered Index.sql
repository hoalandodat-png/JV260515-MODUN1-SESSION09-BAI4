-- 1. Tạo schema
CREATE SCHEMA IF NOT EXISTS bai_8;

-- 2. Tạo bảng Products
CREATE TABLE bai_8.Products (
                                product_id SERIAL PRIMARY KEY,
                                category_id INT,
                                price NUMERIC(10,2),
                                stock_quantity INT
);

-- 3. Tạo 100,000 dòng dữ liệu ngẫu nhiên (Khoảng 100 danh mục khác nhau)
INSERT INTO bai_8.Products (category_id, price, stock_quantity)
SELECT
    (random() * 100 + 1)::INT,       -- Category từ 1 đến 100
    (random() * 5000)::NUMERIC(10,2),-- Giá từ 0 đến 5000
    (random() * 500)::INT            -- Tồn kho từ 0 đến 500
FROM generate_series(1, 100000);
-- Yêu cầu 1: Tạo Clustered Index trên cột category_id
-- Bước A: Tạo một B-Tree Index thông thường
CREATE INDEX idx_clustered_category ON bai_8.Products(category_id);

-- Bước B: Dùng lệnh CLUSTER để ép PostgreSQL sắp xếp lại ổ cứng dựa trên Index này.
-- Mọi sản phẩm cùng category_id giờ đây sẽ nằm sát cạnh nhau trên ổ cứng!
CLUSTER bai_8.Products USING idx_clustered_category;

-- Yêu cầu 2: Tạo Non-clustered Index trên cột price
-- Mặc định trong PostgreSQL, lệnh CREATE INDEX sẽ tạo ra Non-clustered Index.
-- Nó giống như cuốn mục lục sách, trỏ vị trí về dữ liệu gốc.
CREATE INDEX idx_non_clustered_price ON bai_8.Products(price);
-- Tìm sản phẩm thuộc danh mục số 50 và sắp xếp giá tăng dần
EXPLAIN ANALYZE
SELECT * FROM bai_8.Products
WHERE category_id = 50
ORDER BY price;