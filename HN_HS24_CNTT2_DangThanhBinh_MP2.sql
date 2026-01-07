CREATE DATABASE mini_project_ss08;
USE mini_project_ss08;

-- Xóa bảng nếu đã tồn tại (để chạy lại nhiều lần)
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;

-- Bảng khách hàng
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100),
    phone VARCHAR(20)
);

-- Bảng phòng
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_type VARCHAR(50),
    price_per_day DECIMAL(10,0)
);

-- Bảng đặt phòng
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

INSERT INTO guests (guest_name, phone) VALUES
('Nguyễn Văn An', '0901111111'),
('Trần Thị Bình', '0902222222'),
('Lê Văn Cường', '0903333333'),
('Phạm Thị Dung', '0904444444'),
('Hoàng Văn Em', '0905555555');

INSERT INTO rooms (room_type, price_per_day) VALUES
('Standard', 500000),
('Standard', 500000),
('Deluxe', 800000),
('Deluxe', 800000),
('VIP', 1500000),
('VIP', 2000000);

INSERT INTO bookings (guest_id, room_id, check_in, check_out) VALUES
(1, 1, '2024-01-10', '2024-01-12'), -- 2 ngày
(1, 3, '2024-03-05', '2024-03-10'), -- 5 ngày
(2, 2, '2024-02-01', '2024-02-03'), -- 2 ngày
(2, 5, '2024-04-15', '2024-04-18'), -- 3 ngày
(3, 4, '2023-12-20', '2023-12-25'), -- 5 ngày
(3, 6, '2024-05-01', '2024-05-06'), -- 5 ngày
(4, 1, '2024-06-10', '2024-06-11'); -- 1 ngày

-- truy vấn dữ liệu cơ bản 
-- liệt kê tên khách và sdt của tất cả khách
select guest_name,phone from guests;

-- liệt kê các loại phòng khác nhau trong khách sạn
select room_type from rooms;

-- hiển thị loại phòng và giá thuê theo ngày sắp xếp theo giá tăng dần 
select room_type,price_per_day from rooms order by price_per_day asc;

-- hiển thị các phòng có giá thuê lớn hơn 1 triệu
select room_type from rooms where price_per_day > 1000000;

-- các lần đặt phòng trong năm 2024
select * from bookings where year(check_in) =2024;

-- số lượng phòng của từng loại phòng
select room_type, count(*) `Số lượng phòng`
from rooms
group by room_type;


-- PHẦN 2 TRUY VẤN NÂNG CAO
-- danh sách đặt phòng(tên khách hàng ,loại phòng, ngày nhận phòng)
select g.guest_name, r.room_type, b.check_in
from bookings b
join guests g on b.guest_id = g.guest_id
join rooms r on b.room_id = r.room_id;

-- mỗi khách đã đặt phòng bao nhiêu lần
select g.guest_name, COUNT(b.booking_id) `Số lần đặt`
from guests g
left join bookings b on g.guest_id = b.guest_id
group by g.guest_id;

-- tính doanh thu của mỗi phòng
select 
    b.booking_id,
    r.room_id,
    DATEDIFF(b.check_out, b.check_in) * r.price_per_day `Doanh thu`
from bookings b
join rooms r on b.room_id = r.room_id;


-- tổng doang thu của mỗi phòng
select 
    r.room_type,
    SUM(DATEDIFF(b.check_out, b.check_in) * r.price_per_day) `Tổng doanh thu`
from bookings b
join rooms r on b.room_id = r.room_id
group by r.room_type;

-- tìm những khách hàng có số lần đặt phòng 2 lần trở lên
select g.guest_name, COUNT(b.booking_id) `Số lần đặt`
from guests g
join bookings b on g.guest_id = b.guest_id
group by g.guest_id
having COUNT(b.booking_id) >= 2;

-- tìm loại phòng có số lượt đặt nhiều nhất
select r.room_type, COUNT(*) as so_luot_dat
from bookings b
join rooms r on b.room_id = r.room_id
group by r.room_type
order by so_luot_dat desc
limit 1;

-- PHẦN 3 TRUY VẤN LỒNG
-- phòng có giá cao hơn giá trung bình
select *
from rooms
where price_per_day > (
    select avg(price_per_day)
    from rooms
);

-- khách hàng chưa từng đặt phòng
select *
from guests
where guest_id not in (
    select distinct guest_id
    from bookings
);

-- phòng được đặt nhiều lần nhất
select room_id, COUNT(*) `Số lần đặt`
from bookings
group by room_id
having COUNT(*) = (
    select MAX(so_lan)
    from (
        select COUNT(*) as so_lan
        from bookings
        group by room_id
    ) t
);
