CREATE DATABASE session05;


CREATE SCHEMA btvn04;

CREATE TABLE customers
(
    customer_id   SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    city          VARCHAR(50)
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customers (customer_id),
    order_date   DATE,
    total_amount NUMERIC(10, 2)
);

CREATE TABLE order_items
(
    item_id      SERIAL PRIMARY KEY,
    order_id     INT REFERENCES orders (order_id),
    product_name VARCHAR(100),
    quantity     INT,
    price        NUMERIC(10, 2)
);

INSERT INTO customers (customer_name, city)
VALUES ('Nguyễn Văn Hùng', 'Hà Nội'),
       ('Trần Thị Mai', 'Đà Nẵng'),
       ('Lê Hoàng Bách', 'Hồ Chí Minh'),
       ('Phạm Tấn Phát', 'Cần Thơ'),
       ('Vũ Thu Hà', 'Hải Phòng'),
       ('Đặng Ngọc Linh', 'Hà Nội'),
       ('Hoàng Minh Trí', 'Huế'),
       ('Bùi Quốc Bảo', 'Đà Lạt'),
       ('Ngô Thanh Trúc', 'Nha Trang'),
       ('Lý Hải Đăng', 'Hồ Chí Minh');

INSERT INTO orders (customer_id, order_date, total_amount)
VALUES (1, '2026-05-01', 15000.00),
       (2, '2026-05-03', 45000.00),
       (3, '2026-05-05', 12000.00),
       (4, '2026-05-10', 85000.00),
       (5, '2026-05-12', 32000.00),
       (6, '2026-05-15', 21000.00),
       (7, '2026-05-18', 64000.00),
       (8, '2026-05-20', 18000.00),
       (9, '2026-05-22', 95000.00),
       (10, '2026-05-25', 27000.00);

INSERT INTO order_items (order_id, product_name, quantity, price)
VALUES (1, 'Chuột không dây', 1, 15000.00),
       (2, 'Bàn phím cơ', 1, 45000.00),
       (3, 'Lót chuột', 2, 6000.00),
       (4, 'Tai nghe Bluetooth', 1, 85000.00),
       (5, 'Cáp sạc Type-C', 4, 8000.00),
       (6, 'USB 64GB', 1, 21000.00),
       (7, 'Sạc dự phòng', 2, 32000.00),
       (8, 'Ốp lưng điện thoại', 1, 18000.00),
       (9, 'Loa mini', 1, 95000.00),
       (10, 'Giá đỡ điện thoại', 3, 9000.00);

--1. ALIAS:
--a. Hiển thị danh sách tất cả các đơn hàng với các cột:
--i. Tên khách (customer_name)
--ii. Ngày đặt hàng (order_date)
--iii. Tổng tiền (total_amount)
select c.customer_name as "Tên khách",
       o.order_date    as "Ngày đặt",
       o.total_amount  as "Tổng tiền"
from customers c
         join orders o on o.customer_id = c.customer_id

--2. Aggregate Functions:
--a. Tính các thông tin tổng hợp:
--i. Tổng doanh thu (SUM(total_amount))
--ii. Trung bình giá trị đơn hàng (AVG(total_amount))
--iii. Đơn hàng lớn nhất (MAX(total_amount))
--iv. Đơn hàng nhỏ nhất (MIN(total_amount))
--v. Số lượng đơn hàng (COUNT(order_id))
select sum(total_amount) as "Tổng doanh thu",
       avg(total_amount) as "Trung bình giá trị",
       max(total_amount) as "Đơn hàng lớn nhất",
       min(total_amount) as "Đơn hàng nhỏ nhất",
       count(order_id)   as "Số lượng đơn hàng"
from orders;

--3. GROUP BY / HAVING:
--a. Tính tổng doanh thu theo từng thành phố
--b. chỉ hiển thị những thành phố có tổng doanh thu lớn hơn 10.000
select c.city,
       o.total_amount as total_revenue
from customers c
         join orders o on c.customer_id = o.customer_id
group by c.city, o.total_amount
having o.total_amount > 50000;

--4. JOIN:
--a. Liệt kê tất cả các sản phẩm đã bán, kèm:
--i. Tên khách hàng
--ii. Ngày đặt hàng
--iii. Số lượng và giá
--iv. (JOIN 3 bảng customers, orders, order_items)
select c.customer_name as "Tên khách hàng",
       o.order_date    as "Ngày đặt",
       oi.product_name as "Sản phẩm",
       oi.price        as "Giá",
       oi.quantity     as "Số lượng",
       o.total_amount  as "Tổng tiền"
from customers c
         join orders o on o.customer_id = c.customer_id
         join order_items oi on oi.order_id = o.order_id
order by c.customer_name;

--5. Subquery:
--a. Tìm tên khách hàng có tổng doanh thu cao nhất.
--b. Gợi ý: Dùng SUM(total_amount) trong subquery để tìm MAX
select c.customer_name,
       sum(o.total_amount) as total_revenue
from customers c
         join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having sum(o.total_amount) = (select max(revenue)
                              from (select sum(total_amount) as revenue
                                    from orders
                                    group by customer_id) as subquery);