CREATE DATABASE walmart;
USE walmart;
select * from walmart;
rename table walmart to walmart_sales; 
Select * from walmart_sales;
show tables;
describe walmart_sales;

-- Check duplicates
Select Store, Date, count(*) AS duplicate_count
From walmart_sales
Group by Store, Date
having count(*) > 1;

-- Fix date format
set sql_safe_updates = 0;
update walmart_sales
set date = Str_to_date (date,"%d-%m-%Y");
desc walmart_sales;

-- Checking null values
select * from 
walmart_sales 
where store is null 
or Date is null
or weekly_sales is null 
or holiday_flag is null 
or Temperature is null
or fuel_price is null 
or cpi is null 
or unemployment is null;

-- Add Calculated Columns
alter table walmart_sales
add Year int,
add month int,
add Quarter varchar(10),
add season varchar(20);

update walmart_sales
set year = year(Date),
month = month(date);
Select * from walmart_sales;

update walmart_sales
set quarter =
case
  when month between 1 and 3 then "Q1"
  when month between 4 and 6 then "Q2"
  when month between 7 and 9 then "Q3"
  when month between 10 and 12 then "Q4"
end;

select quarter from 
walmart_sales
where quarter = "Q3";
Select month from
walmart_sales
where month = 12;

update walmart_sales
set season =
case 
  when month in (12,1,2) then "Winter"
  when month in (3,4,5) then "Spring"
  when month in (6,7,8) then "Summer"
  when month in (9,10,11) then "Fall"
end;

select * from 
walmart_sales
where season is null;

-- Total Sales per store
select store,round(sum(Weekly_sales),2) as store_wise_sales
from walmart_sales
group by store;

-- Average weekly sales
select store,round(avg(weekly_sales),3) as average_sales
from walmart_sales
group by store;

-- best and worst performing store

Select store,round(sum(weekly_sales),2) as Highest_sales
from walmart_sales
group by store
order by highest_sales desc
limit 1; 

Select store,round(sum(weekly_sales),2) as lowest_sales
from walmart_sales
group by store
order by lowest_sales
limit 1; 

-- Rank store for highest_sales

select store,round(sum(weekly_sales),2)as total_sales,rank()
over(order by sum(weekly_sales) desc) as sales_rank
from walmart_sales
group by store
order by sales_rank;

select * from walmart_sales;
-- identify sales trends per store

select year,month,round(sum(weekly_sales),2) as monthly_sales
from walmart_sales
group by store,year,month
order by store,year,month;

-- Compare sales on holidays vs non-holidays
select holiday_flag,sum(weekly_sales) as holiday_sales
from walmart_sales 
group by holiday_flag;

-- Calculate percentage change in sales during holidays
select round(((avg(case when holiday_flag=1 then weekly_sales end)-
avg(case when holiday_flag=0 then weekly_sales end))/
avg(case when holiday_flag = 0 then weekly_sales end))*100,2)
as holiday_percentage
from walmart_sales; -- Holiday sales are 20% higher than regular weeks

-- difference between holiday and non_holiday
select Store,
round(avg(case when holiday_flag = 1 then weekly_sales end),2)as holiday_avg,
round(avg(case when holiday_flag = 0 then weekly_sales end),2) as non_holiday_avg,
round((avg(case when holiday_flag = 1 then weekly_sales end)-
avg(case when holiday_flag = 0 then weekly_sales end)),2)as holiday_sensitivity
from walmart_sales
group by store
order by holiday_sensitivity desc;
-- Study impact of external factors on sales: 
-- Temperature 
alter table walmart_sales
add Temperature_category varchar(20);
alter table walmart_sales modify Temperature_category varchar(25);
update walmart_sales
set Temperature_category =
case 
  when temperature < 50 then "Low Temperature"
  when temperature between 50 and 75 then "Modernate Temperature"
  else "High Temperature"
end;
select * from walmart_sales;

select temperature_category,avg(weekly_sales) as average_sales
from walmart_sales
group by temperature_category
order by average_Sales desc;

-- Fuel Price
alter table walmart_sales
add Fuel_category varchar(20);
update walmart_sales
set fuel_category =
case 
  when fuel_price < 3 then "Low price"
  when fuel_price between 3 and 3.5 then "Medium price"
  else "High price"
end;

select fuel_category,round(avg(weekly_sales),2) as average_sales
from walmart_sales 
group by fuel_category;

-- CPI
alter table walmart_sales
add CPI_category varchar(20);
update walmart_sales
set CPI_category =
case 
  when CPI < 130 then "Low CPI"
  when CPI between 130 and 150 then "Medium CPI"
  else "High CPI"
end;

select CPI_category,round(avg(weekly_sales),2) as average_sales
from walmart_sales 
group by CPI_category;

-- Unemployment 
select Unemployment from walmart_sales
group by Unemployment
order by unemployment ;

alter table walmart_sales
add Unemployment_category varchar(20);
update walmart_sales
set Unemployment_category =
case 
  when Unemployment < 6 then "Low"
  when Unemployment between 6 and 8 then "Medium"
  else "High"
end;

select Unemployment_category,round(avg(weekly_sales),2) as average_sales
from walmart_sales 
group by unemployment_category;

-- Aggregate weekly sales to monthly, quarterly, yearly 
select year,month,quarter,round(sum(weekly_sales),2) as sales
from walmart_sales
group by year,month,quarter
order by sales desc;
-- Identify: Best months/quarters 
select month,round(sum(weekly_sales),2) as sales
from walmart_sales
group by month
order by sales desc
limit 1;

select quarter,round(sum(weekly_sales),2) as sales
from walmart_sales
group by quarter
order by sales desc
limit 1;
 
-- Seasonal patterns 
select month,round(avg(weekly_sales),2) as average_sales
from walmart_sales
group by month 
order by month;

-- Year-over-Year growth 
with yearly as(
    Select year,SUM(Weekly_Sales) as Total_Sales
	from walmart_sales
    group by year
)
select y1.Year,y1.Total_Sales,
round(((y1.Total_Sales - lag(y1.Total_Sales, 1) over (order by y1.Year)) /
          lag(y1.Total_Sales, 1) over (order by y1.Year)) * 100, 2) AS YOY_Growth
from yearly y1
order by y1.Year;
