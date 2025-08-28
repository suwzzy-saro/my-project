create database my_project_db;
use my_project_db;
select * from sales_data_sql;

-- to select distinct values: DISTINCT removes duplicate values.
-- This gives you a unique list of product categories from your dataset.
select distinct Product_Category 
from sales_data_sql;

-- to create a functon: Create a function that calculates profit per item (Unit Price − Unit Cost).
delimiter //
create function calculate_profit(unit_price decimal(10,2), unit_cost decimal(10,2))
returns decimal(10,2)
deterministic
begin
    return unit_price - unit_cost;
end //
delimiter ;

alter table sales_data_sql
add column profit_per_item int after Total_price;

update sales_data_sql
set profit_per_item = Total_Price - Unit_Cost;
select * from sales_data_sql;

-- testing the function, which give the profit per each item
select Product_ID, Product_Category, calculate_profit(Unit_Price, Unit_Cost) as Profit_Per_Item 
from sales_data_sql
limit 5;

--  Create Insert, Delete, and Update Triggers
-- Task is to Log any insert, update, or delete on the sales table.
-- Create an audit table

create table sales_audit (
    id int auto_increment primary key,
    action_type varchar(10),
    description varchar(255),
    action_date timestamp default current_timestamp
);

-- To createa trigger
delimiter //
create trigger after_sales_insert
after insert on sales_data_sql
for each row
begin
    insert into sales_audit (action_type, description)
    values ('insert', concat('new sale added: ', new.Transaction_ID));
end;
//
delimiter ;

-- update trigger
delimiter //
create trigger after_sales_update
after update on sales_data_sql
for each row
begin
    insert into sales_audit (action_type, description)
    values ('update', concat('Sale updated: ', new.Transaction_ID));
end;
//
delimiter ;
-- to test te insertrigger
insert into sales_data_sql (Transaction_ID, Date, Customer_ID, Product_ID, Product_Category, Quantity, Unit_Price, Total_Price,
 Payment_Method, Store_Location, Unit_Cost, Month)
values ('T999999', '2025-07-31', 'C9001', 'P9001', 'Electronics', 1, 200.00, 200.00, 'Cash', 'New York', 150.00, 7);

select * from sales_audit;

-- delete trigger
delimiter //
create trigger after_sales_delete
after delete on sales_data_sql
for each row
begin
    insert into sales_audit (action_type, description)
    values ('delete', concat('Sale deleted: ', old.Transaction_ID));
end;
//
delimiter ;

insert into sales (Transaction_ID, Date, Customer_ID, Product_ID, Product_Category, Quantity, Unit_Price, Total_Price, 
PaymentMethod, StoreLocation, Unit_Cost, Month)
values ('T999999', '2025-07-31', 'C9001', 'P9001', 'Electronics', 1, 200.00, 200.00, 'Cash', 'New York', 150.00, 7);

select * from sales_audit;

-- Create a Stored Procedure
-- Task is to Create a procedure to return sales for a specific store location.
--
delimiter //
create procedure get_sales_by_store(in store_Location varchar(50))
begin
    select Transaction_ID, Product_Category, Total_Price, Payment_Method
    from sales
    where Store_Location = Store_Location;
end //
delimiter ;
drop procedure if exists get_sales_by_store;

-- recreating the procedure
DELIMITER //

create procedure get_sales_by_store(in store_location varchar(50))
begin
    select Transaction_ID, Product_Category, Total_Price, Payment_Method
    from sales_data_sql
    where Store_Location = store_location;
end //

delimiter ;
drop procedure if exists get_sales_by_store;
drop procedure if exists sales_by_store;
-- to test the procedure
call get_sales_by_store('New York');
call get_sales_by_store('Houston');
select * from sales_data_sql;

-- Add a New Field
-- Task is to Add a new column called Discount.
alter table sales_data_sql add Discount decimal(5,2) default 0.00;
-- to check table
describe sales_data_sql;

 -- Rename a Field
-- Task is to Rename Store_Location to City.
alter table sales_data_sql change Store_Location City varchar(50);
select * from sales_data_sql;

-- Create a New User
-- Task is to Create a new MySQL user for this database.
create user 'sarah_user'@'localhost' identified by '12345';

-- Grant Privileges
-- Task is to Give the new user only select, insert, update, and alter privileges.
grant select, insert, update on my_project_db.* to 'sarah_user'@'localhost';
flush privileges;

-- Create 3 Related Tables & Perform Joins
-- Task is to Split the data into 3 smaller tables and perform INNER, LEFT, RIGHT joins.
-- creating tables

create table customers (
    Customer_ID varchar(20) primary key,
    Customer_Name varchar(50)
);

create table products (
    Product_ID varchar(20) primary key,
    Product_Category varchar(50)
);
drop table products;

create table transactions (
    Transaction_ID varchar(20) primary key,
    Customer_ID varchar(20),
    Product_ID varchar(20),
    Total_Price decimal(10,2),
    foreign key (Customer_ID) references customers(Customer_ID),
    foreign key (Product_ID) references products(Product_ID));
    
-- Insert sample data from sales
insert into customers (Customer_ID, Customer_Name)
select distinct Customer_ID, concat('Customer_', Customer_ID)
from sales_data_sql;

insert into products (Product_ID, Product_Category)
select distinct Product_ID, Product_Category
from sales_data_sql;
-- the query above showed duplicate, i have to check and see is there are duplicate
select * from products
order by Product_ID;
-- fixing the duplicate error
insert into products (Product_ID, Product_Category)
select distinct s.Product_ID, s.Product_Category
from sales_data_sql
where not exists (
    select 1
    from products p
    where p.Product_ID = s.Product_ID
);

insert into transactions (Transaction_ID, Customer_ID, Product_ID, Total_Price)
select Transaction_ID, Customer_ID, Product_ID, Total_Price
from sales_data_sql;
    
------ THE END------