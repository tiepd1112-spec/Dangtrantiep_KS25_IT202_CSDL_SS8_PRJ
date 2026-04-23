create database sales_management;
use sales_management;

create table Customer(
	customer_id int primary key auto_increment,
	full_name varchar(100) not null,
	email varchar(100) unique,
	gender varchar(10),
	date_of_birth date
);

create table Category(
	category_id int primary key auto_increment,
	category_name varchar(100) not null
);

create table Product(
	product_id int primary key auto_increment,
	product_name varchar(100) not null,
	price decimal(18,2) not null,
	category_id int,
	foreign key (category_id) references Category(category_id)
);

create table Orders(
	order_id int primary key auto_increment,
	customer_id int,
	order_date date,
	foreign key (customer_id) references Customer(customer_id)
);

create table Order_Detail(
	order_id int,
	product_id int,
	quantity int,
	price decimal(18,2),
	primary key(order_id, product_id),
	foreign key (order_id) references Orders(order_id),
	foreign key (product_id) references Product(product_id)
);

-- THÊM DỮ LIỆU
insert into Customer(full_name, email, gender, date_of_birth) values
('Nguyen Van A','a@gmail.com','M','2000-01-01'),
('Tran Thi B','b@gmail.com','F','2002-05-10'),
('Le Van C','c@gmail.com','M','1999-03-15'),
('Pham Thi D','d@gmail.com','F','2003-07-20'),
('Hoang Van E','e@gmail.com','M','2001-12-01');

insert into Category(category_name) values
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Đồ ăn');

insert into Product(product_name, price, category_id) values
('iPhone', 20000000, 1),
('Laptop', 15000000, 1),
('Áo sơ mi', 500000, 2),
('Nồi cơm', 1200000, 3),
('Sách Java', 300000, 4);

insert into Orders(customer_id, order_date) values
(1, '2025-01-01'),
(2, '2025-02-01'),
(1, '2025-03-01'),
(3, '2025-03-10'),
(4, '2025-04-01');

insert into Order_Detail(order_id, product_id, quantity, price) values
(1,1,1,20000000),
(1,3,2,500000),
(2,2,1,15000000),
(3,1,1,20000000),
(4,4,1,1200000),
(5,5,3,300000);


-- UPDATE
update Product
set price = 21000000
where product_name = 'iPhone';

update Customer
set email = 'new@gmail.com'
where customer_id = 1;

-- DELETE
delete from Order_Detail
where order_id = 5;

--   
-- 1. CASE + AS
select 
	full_name as 'Họ tên',
	email as 'Email',
	case
		when gender = 'M' then 'Nam'
		when gender = 'F' then 'Nữ'
	end as 'Giới tính'
from Customer;


-- 2.Khách hàng ít tuổi nhất
select full_name,
year(now()) - year(date_of_birth) as age
from Customer
order by age asc
limit 3;


-- 3.INNER JOIN
select o.order_id, c.full_name, o.order_date
from Orders o
join Customer c on o.customer_id = c.customer_id;


-- 4. gr by + having
select c.category_name, count(p.product_id) as total_product
from Category c
join Product p on c.category_id = p.category_id
group by c.category_id
having count(p.product_id) >= 2;


-- 5.Scalar Subquery
select product_name, price
from Product
where price > (select avg(price) from Product);


-- 6. Column Subquery
select full_name
from Customer
where customer_id not in (
	select customer_id from Orders
);


-- 7. Subquery + SUM(Doanh thu)
select category_id, sum(quantity * price) as total
from Order_Detail od
join Product p on od.product_id = p.product_id
group by category_id
having sum(quantity * price) > (
	select avg(total)
	from (
		select sum(quantity * price) as total
		from Order_Detail
		group by order_id
	) as t
) * 1.2;


-- 8.Correlated Subquery
select product_name, price, category_id
from Product p
where price = (
	select max(price)
	from Product
	where category_id = p.category_id
);

-- 9.Truy vấn lồng nhiều cấp (VIP mua điện tử)
select full_name
from Customer
where customer_id in (
	select customer_id
	from Orders
	where order_id in (
		select order_id
		from Order_Detail
		where product_id in (
			select product_id
			from Product
			where category_id = (
				select category_id
				from Category
				where category_name = 'Điện tử'
			)
		)
	)
);