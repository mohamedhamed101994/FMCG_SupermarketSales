use SupermarketSales

select  *  from customers



-- create fact sales table with order id
create view fact_sales_view as
select 
transaction_date,dense_rank() over (order by transaction_date, customer_id, store_id) as order_id,stock_date,product_id,store_id,quantity
from fact_sales
---------


-- edit fact_sales_view table to add sales_amount columne
alter view fact_sales_view as
select 
f.transaction_date,
dense_rank() over (order by f.transaction_date, f.customer_id, f.store_id) as order_id,
f.stock_date,
f.product_id,
f.store_id,
f.customer_id,
f.quantity,
f.quantity * p.product_retail_price as sales_amount,
DATEDIFF(DAY,f.stock_date,f.transaction_date) as Product_turn_over
from fact_sales f join products p 
on f.product_id = p.product_id
---------


-- add "product_profit" as a new column to the products table
alter table products
add product_profit as (product_retail_price - product_cost)
---------


-- add grocery sqft pcg as a new column to the stores table
alter table stores 
add "grocery_sqft%" as  (grocery_sqft*1.0 / total_sqft) 
---------


-- add customers_age and age_segmentation cols to customers table
alter table customers
add  cst_age 
as datediff(year,birthdate,acct_open_date), 
age_segmentation as
case
when (datediff(year,birthdate,acct_open_date)) < 30 then '20s'
when (datediff(year,birthdate,acct_open_date)) < 40 then '30s'
when (datediff(year,birthdate,acct_open_date)) < 50 then '40s'
when (datediff(year,birthdate,acct_open_date)) < 60 then '50s'
when (datediff(year,birthdate,acct_open_date)) < 70 then '60s'
else '70+'
end
---------


-- create orders dim table
create view dim_orders as
select 
distinct dense_rank() over (order by transaction_date, customer_id, store_id) as order_id ,transaction_date,customer_id,store_id
from fact_sales  
---------


-- result validation
select transaction_date , store_id , count(distinct (customer_id)) as cst# from fact_sales
group by transaction_date , store_id
having transaction_date = '1997-01-01'

select * from fact_sales_view
where Product_turn_over <= 0