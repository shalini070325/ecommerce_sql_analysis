-- =====================================================
-- E-COMMERCE DATA ANALYSIS | MYSQL
-- =====================================================


-- DATA UNDERSTANDING
desc customers;
desc products;
desc orders;
desc orderdetails;


-- MARKET SEGMENT ANALYSIS
-- Identify top 3 locations with highest customer count
select
  location,
  count(name) as number_of_customers
from
  customers
group by location
order by number_of_customers desc
limit 3;


-- ENGAGEMENT DEPTH ANALYSIS
-- Analyze customer order frequency
select * from orders limit 10;

with CTE1 as (
  select
    customer_id,
    count(order_id) as NumberOfOrders
  from
   Orders
 group by customer_id
)
select
  NumberOfOrders,
  count(*) as CustomerCount
from
  CTE1
group by NumberOfOrders
order by NumberOfOrders;
    
    
-- HIGH VALUE PRODUCT PURCHASE ANALYSIS
-- Identify products frequently bought in higher quantitites
select
  product_id,
  avg(quantity) as AvgQuantity,
  sum(quantity * price_per_unit) as TotalRevenue
from
  OrderDetails
group by product_id
having AvgQuantity = 2
order by TotalRevenue desc;


-- CATEGORY-WISE CUSTOMER REACH
-- Measure unique customer engagement per category
select * from Orders limit 10;

select * from OrderDetails limit 10;

select * from Products limit 10;

select
  p.category,
  count(distinct o.customer_id) as unique_customers
from Products p
inner join OrderDetails od on p.product_id = od.product_id
inner join Orders o on od.order_id = o.order_id
group by p.category
order by unique_customers desc;


-- SALES TREND ANALYSIS
-- Month-over-month sales growth
with MonthlySales as (
    select
      date_format(order_date, '%Y-%m') as Month,
      sum(total_amount) as TotalSales,
      lag(sum(total_amount)) over (order by date_format(order_date, '%Y-%m')) as PreviousMonthSales
    from 
      Orders
    group by Month
)
select
  Month,
  TotalSales,
  round((TotalSales - PreviousMonthSales)/ PreviousMonthSales * 100, 2) as PercentChange
from
  MonthlySales;
  
  
-- AVERAGE ORDER VALUE FLUCTUATION
-- Analyze changes in average order value over time
with AvgSales as (
    select
      date_format(order_date, '%Y-%m') as Month,
      round(avg(total_amount), 2) as AvgOrderValue,
      round(lag(avg(total_amount)) over (order by date_format(order_date, '%Y-%m')), 2) 
       as PreviousMonthValue
    from 
      Orders
    group by Month
)
select
  Month,
  AvgOrderValue,
  (AvgOrderValue - PreviousMonthValue) as ChangeInValue
from
  AvgSales
order by ChangeInValue desc;


-- INVENTORY REFRESH RATE
-- Identify fast-moving products
select * from orderdetails limit 10;

select
  product_id,
  count(order_id) as SalesFrequency
from
  OrderDetails
group by product_id
order by SalesFrequency desc
limit 5;


-- LOW ENGAGEMENT PRODUCTS
-- Identify products with low customer reach
select
  p.product_id,
  p.name,
  count(distinct o.customer_id) as UniqueCustomerCount
from Products p
inner join OrderDetails od on p.product_id = od.product_id
inner join Orders o on od.order_id = o.order_id
group by p.product_id, p.name
having UniqueCustomerCount <
  (select count(customer_id)*0.4 from customers);

select count(customer_id)* 0.4 from customers;

select * from customers limit 10;
select * from Orders limit 10;


-- CUSTOMER ACQUISITION TRENDS
-- Track new customer growth over time
with FirstMonth as (
    select
      customer_id,
      min(order_date) as FirstMonth
    from
     Orders
    group by customer_id
)
select
  date_format(FirstMonth, '%Y-%m') as FirstPurchaseMonth,
  count(distinct customer_id) as TotalNewCustomers
from
  FirstMonth
group by FirstPurchaseMonth;



-- PEAK SALES PERIOD IDENTIFICATION
-- Identify top revenue-generating months
select
  date_format(order_date, '%Y-%m') as Month,
  sum(total_amount) as TotalSales
from
  Orders
group by Month
order by TotalSales desc 
limit 3;