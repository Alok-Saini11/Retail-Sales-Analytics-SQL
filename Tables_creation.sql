-- creating database
create database sales_analytics ;

-- creating tables
-- table 1
use sales_analytics ;
create table categories(
category_id int primary key ,
category_name varchar(50)
);
INSERT INTO categories (category_id, category_name)
VALUES
(1, 'Men Clothing'),
(2, 'Women Clothing'),
(3, 'Kids Clothing'),
(4, 'Footwear'),
(5, 'Accessories'),
(6, 'Sportswear'),
(7, 'Formal Wear'),
(8, 'Casual Wear'),
(9, 'Winter Wear'),
(10, 'Ethnic Wear');

-- table 2
create table products(
product_id int primary key, 
product_name varchar(50),
category_id int ,
FOREIGN KEY (category_id) REFERENCES categories(category_id),
brand varchar(50),
size int,
color varchar(20),
price int
);
INSERT INTO products (product_id, product_name, category_id, brand, size, color, price)
VALUES
(1, 'Men T-Shirt', 1, 'Nike', 40, 'Red', 500),
(2, 'Women Dress', 2, 'Zara', 38, 'Blue', 1200),
(3, 'Kids Jacket', 3, 'Puma', 30, 'Green', 800),
(4, 'Men Shoes', 4, 'Adidas', 42, 'Black', 2000),
(5, 'Women Handbag', 5, 'Gucci', 32, 'Brown', 3500),
(6, 'Sports Shorts', 6, 'Reebok', 36, 'Grey', 700),
(7, 'Men Formal Shirt', 7, 'Arrow', 40, 'White', 1500),
(8, 'Casual Jeans', 8, 'Levis', 32, 'Blue', 1200),
(9, 'Winter Coat', 9, 'North Face', 42, 'Black', 5000),
(10, 'Ethnic Kurta', 10, 'FabIndia', 40, 'Yellow', 1300);

-- table 3
create table stores(
store_id int primary key,
store_name varchar(50),
city varchar(50)
);
INSERT INTO stores (store_id, store_name, city)
VALUES
(1, 'City Fashion Hub', 'Jaipur'),
(2, 'Urban Style Store', 'Delhi'),
(3, 'Trendz Clothing', 'Mumbai'),
(4, 'Elite Wear House', 'Bangalore'),
(5, 'Royal Outfitters', 'Udaipur'),
(6, 'Fashion Point', 'Ajmer'),
(7, 'Style Street', 'Chandigarh'),
(8, 'Cloth Villa', 'Indore'),
(9, 'Metro Wear', 'Pune'),
(10, 'Classic Trends', 'Ahmedabad');

-- table 4
create table inventory(
inventory_id int primary key,
store_id int,
product_id int,
stock_quantity int,
FOREIGN KEY (store_id) REFERENCES stores(store_id),
FOREIGN KEY (product_id) REFERENCES products(product_id)
);
INSERT INTO inventory (inventory_id, store_id, product_id, stock_quantity)
VALUES
(1, 1, 1, 50),
(2, 1, 4, 30),
(3, 2, 2, 40),
(4, 3, 8, 25),
(5, 4, 9, 15),
(6, 5, 3, 20),
(7, 6, 5, 35),
(8, 7, 6, 60),
(9, 8, 7, 40),
(10, 9, 10, 18);

-- table 5
create table customers(
customer_id int primary key,
customer_name varchar(50),
phone varchar(100),
gender varchar(50),
city varchar(50)
);
INSERT INTO customers (customer_id, customer_name, phone, gender, city)
VALUES
(1, 'Amit Sharma', '9876543210', 'Male', 'Jaipur'),
(2, 'Neha Verma', '9123456789', 'Female', 'Delhi'),
(3, 'Rahul Meena', '9988776655', 'Male', 'Kota'),
(4, 'Pooja Singh', '9012345678', 'Female', 'Mumbai'),
(5, 'Rohan Gupta', '8899776655', 'Male', 'Bangalore'),
(6, 'Karan Malhotra', '9090909090', 'Male', 'Udaipur'),
(7, 'Sneha Joshi', '9888887777', 'Female', 'Indore'),
(8, 'Vikram Singh', '9777666555', 'Male', 'Jodhpur'),
(9, 'Anjali Kapoor', '9666555444', 'Female', 'Pune'),
(10, 'Mohit Agarwal', '9555444333', 'Male', 'Noida');

-- table 6
create table orders(
order_id int primary key,
customer_id int,
store_id int,
order_date DATE,
order_status varchar(20),
foreign key(customer_id) references customers(customer_id),
foreign key(store_id) references stores(store_id)
);
INSERT INTO orders (order_id, customer_id, store_id, order_date, order_status)
VALUES
(1, 1, 1, '2025-01-05', 'Pending'),
(2, 2, 2, '2025-01-07', 'Confirmed'),
(3, 3, 3, '2025-01-10', 'Delivered'),
(4, 4, 4, '2025-01-12', 'Shipped'),
(5, 5, 5, '2025-01-15', 'Cancelled'),
(6, 6, 6, '2025-01-18', 'Delivered'),
(7, 7, 7, '2025-01-20', 'Confirmed'),
(8, 8, 8, '2025-01-22', 'Pending'),
(9, 9, 9, '2025-01-25', 'Shipped'),
(10, 10, 10, '2025-01-28', 'Delivered');

-- table 7
create table order_items(
order_item_id int primary key,
order_id int,
product_id int,
quantity int,
unit_price int,
foreign key(order_id) references orders(order_id),
foreign key(product_id) references products(product_id)
);
INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 2, 500),
(2, 1, 4, 1, 2000),
(3, 2, 2, 1, 1200),
(4, 3, 3, 2, 800),
(5, 4, 8, 1, 1200),
(6, 5, 5, 1, 3500),
(7, 6, 9, 1, 5000),
(8, 7, 6, 3, 700),
(9, 8, 7, 2, 1500),
(10, 9, 10, 1, 1300);

-- table 8
create table payments(
payment_id int primary key,
order_id int,
payment_method varchar(20),
amount int,
payment_date DATE,
foreign key(order_id) references orders(order_id)
);
INSERT INTO payments (payment_id, order_id, payment_method, amount, payment_date)
VALUES
(1, 1, 'UPI', 3000, '2025-01-05'),
(2, 2, 'Card', 1200, '2025-01-07'),
(3, 3, 'Cash', 1600, '2025-01-10'),
(4, 4, 'NetBanking', 1200, '2025-01-12'),
(5, 5, 'UPI', 3500, '2025-01-15'),
(6, 6, 'Card', 5000, '2025-01-18'),
(7, 7, 'UPI', 2100, '2025-01-20'),
(8, 8, 'Cash', 3000, '2025-01-22'),
(9, 9, 'Card', 1300, '2025-01-25'),
(10, 10, 'NetBanking', 2600, '2025-01-28');

















