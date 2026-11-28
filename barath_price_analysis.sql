create database barath_price_analysis
use barath_price_analysis
select count(*) from master_prices
select State,count(*) from master_prices
group by State
exec sp_help master_prices
create database mart
use mart
---create dimension Date Table
create table dim_date
(
date_key int primary key,
full_date date not null unique,
day_number int,
month_number int,
month_name varchar(50),
quarter_number int,
year_number int
)
---create dimension commodity Table
create table dim_commodity
(
commodity_key int  identity(1,1) primary key,
commodity_code varchar(50),
commodity_name varchar(50) not null
)
alter table dim_commodity
add constraint uq_dim_commodity unique(commodity_code,commodity_name)
---create dimension Location Table
create table dim_location
(
location_key int identity(1,1) primary key,
state_name varchar(50) not null,
district_name varchar(50) not null,
market_name varchar(50) not null
constraint uq_dim_location unique(state_name,district_name,market_name)
)
alter table dim_location
alter column market_name varchar(100) not null
--create Fact Table
create table fact_mandi_prices
(
mandi_price_id bigint identity(1,1) primary key,
date_key int not null,
commodity_key int not null,
location_key int not null,
grade varchar(100),
variety varchar(150),
min_price decimal(18,2),
max_price decimal(18,2),
modal_price decimal(18,2),
constraint fk_fact_date foreign key(date_key) references dim_date(date_key),
constraint fk_fact_commodity foreign key(commodity_key) references dim_commodity(commodity_key),
constraint fk_fact_location foreign key(location_key) references dim_location(location_key)
)
---Insert the values into dim_commodity Table
insert into dim_commodity(commodity_code,commodity_name) 
select distinct ltrim(rtrim(Commodity_Code)),ltrim(rtrim(Commodity)) from barath_price_analysis.dbo.master_prices
select * from dim_commodity
--Insert the values into dim_location Table
insert into dim_location(state_name,district_name,market_name)
select distinct ltrim(rtrim(State)),ltrim(rtrim(District)),ltrim(rtrim(Market)) from barath_price_analysis.dbo.master_prices
select * from dim_location
--Insert the values into dim_date Table
declare @startdate date
declare @enddate date
select @startdate=min(try_convert(date,Arrival_Date)),@enddate=max(try_convert(date,Arrival_Date)) from barath_price_analysis.dbo.master_prices
;with date_range as
(select @startdate as full_date
union all
select dateadd(day,1,full_date) from date_range
where full_date<@enddate
)
insert into dim_date(date_key,full_date,day_number,month_number,month_name,quarter_number,year_number)
select convert(int,convert(char(8),full_date,112)),full_date,day(full_date),month(full_date),datename(month,full_date),
datepart(quarter,full_date),year(full_date) from date_range
option (maxrecursion 0)
select * from dim_date
--Insert the values into fact_mandi_prices Table
select count(*)as total_rows,
sum(case when try_convert(date,Arrival_Date) is null then 1 else 0 end) invalid_dates,
sum(case when try_convert(decimal(18,2),Min_Price) is null then 1 else 0 end) invalid_min_prices,
sum(case when try_convert(decimal(18,2),Max_Price) is null then 1 else 0 end)invalid_max_prices,
sum(case when try_convert(decimal(18,2),Modal_Price) is null then 1 else 0 end)invalid_modal_prices
from barath_price_analysis.dbo.master_prices

insert into fact_mandi_prices(date_key,commodity_key,location_key,grade,variety,min_price,max_price,modal_price)
select d.date_key,c.commodity_key,l.location_key,
s.Grade,s.Variety,try_convert(decimal(18,2),s.Min_Price),
try_convert(decimal(18,2),s.Max_Price),try_convert(decimal(18,2),s.Max_Price) 
from barath_price_analysis.dbo.master_prices s join dim_date d
on d.full_date=try_convert(date,s.Arrival_Date)
join dim_commodity c
on c.commodity_code=ltrim(rtrim(s.Commodity_Code))
and c.commodity_name=ltrim(rtrim(s.Commodity))
join dim_location l
on l.state_name=ltrim(rtrim(s.State))
and l.district_name=ltrim(rtrim(s.District))
and l.market_name=ltrim(rtrim(s.Market))
---BUSINESS ANALYSIS
select count(*) commodity_count from dim_commodity
select count(*) date_count from dim_date
select count(*) location_count from dim_location
select count(*) fact_count from fact_mandi_prices
--1	How many total price records are available in the dataset?	
select count(*) Total_price_records from fact_mandi_prices
--2	How many unique commodities are covered?
select p.commodity_key,commodity_name from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by p.commodity_key,commodity_name
order by p.commodity_key
--3	Which six states are included in the dataset?
select state_name from dim_location
group by state_name
--4	Which districts are covered in Telangana?
select distinct(district_name) from dim_location
where state_name='Telangana'

--5	Display all Tomato price records from Karnataka.
select d.full_date,l.state_name,c.commodity_name,p.grade,
p.variety,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
where state_name='Karnataka' and commodity_name='Tomato'
order by full_date
--6	Retrieve the 10 highest recorded modal prices.	
select top 10 d.full_date,mandi_price_id,l.state_name,l.district_name,
l.market_name,c.commodity_name,modal_price from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key join dim_commodity c
on p.commodity_key=c.commodity_key
order by modal_price desc
--7	Find all Onion price records from 2025.	
select p.mandi_price_id,d.full_date,c.commodity_name,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
where year(d.full_date)>=2025 and commodity_name='Onion'
--8	Display records where the modal price is greater than ₹5,000.
select p.mandi_price_id,d.full_date,c.commodity_name,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
where p.modal_price>5000
order by modal_price desc
--9	Find all records for Tomato, Onion and Potato in Maharashtra.	
select p.mandi_price_id,l.state_name,d.full_date,c.commodity_name,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
where l.state_name='Maharashtra'
--10	Find price records between January and March 2025.
select year_number,month_name,c.commodity_name,mandi_price_id,min_price,max_price,modal_price from fact_mandi_prices p join dim_date d
on p.date_key=d.date_key join dim_commodity c
on p.commodity_key=c.commodity_key
where year_number='2025' and month_number<4

--11.   What is the average modal price across all commodities?	
select c.commodity_name,cast(avg(p.modal_price)as decimal(10,2)) avg_modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name
--12.	What are the minimum and maximum modal prices?	
select c.commodity_name,max(modal_price) min_modal_price,min(modal_price) min_modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name

--13	How many records are available for each commodity?
select c.commodity_name,count(p.mandi_price_id) Records from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name

--15	How many unique mandis are covered in each state?	
select state_name,count(distinct(market_name)) unique_mandis from dim_location
group by state_name
--16	What is the average modal price of each commodity in every state?
select state_name,commodity_name,cast(avg(modal_price) as decimal(10,2)) avg_modal_price from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_commodity c
on p.commodity_key=c.commodity_key
group by state_name,commodity_name
order by state_name asc,avg_modal_price desc
--17	Which states have an average modal price above ₹2,000?	
select state_name,cast(avg(modal_price) as decimal(10,2)) avg_modal_price from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_commodity c
on p.commodity_key=c.commodity_key
group by state_name
having avg(modal_price)>2000 
order by state_name asc,avg_modal_price desc
--18	Which districts have more than five reporting mandis?
select state_name,district_name,count(distinct(market_name)) unique_mandis from dim_location
group by state_name,district_name
having count(distinct(market_name))>5

--19	What is the average minimum, maximum and modal price for each commodity?
select c.commodity_name,cast(avg(modal_price)as decimal(10,2)) avg_modal_price,
max(modal_price) min_modal_price,min(modal_price) min_modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name

--20	Which commodity has the highest average modal price?

select top 1 c.commodity_name,cast(avg(modal_price)as decimal(10,2)) avg_modal_price
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name
order by avg_modal_price desc
--21    Classify modal prices into Low, Medium and High price categories.
with high_price_category as
(select mandi_price_id,d.full_date,c.commodity_name,l.state_name,
l.district_name,l.market_name,grade,variety,min_price,max_price,modal_price,case when modal_price<2000 then 'low'
when modal_price<10000 then 'Medium' when modal_price>10000 then 'High' end as Category 
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key)
select * from high_price_category
where Category='High'
order by commodity_name,modal_price desc

--22	Identify records where minimum price is greater than modal price.
select d.full_date,p.mandi_price_id,l.state_name,l.district_name,l.market_name,d.full_date,
c.commodity_name,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
where min_price>modal_price
--23	Identify records where modal price is greater than maximum price.	
select d.full_date,p.mandi_price_id,l.state_name,l.district_name,l.market_name,
c.commodity_name,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
where modal_price>max_price
--24	Find records with missing grade or variety values.
select d.full_date,p.mandi_price_id,l.state_name,l.district_name,l.market_name,c.commodity_name,p.grade,
p.variety,p.min_price,p.max_price,p.modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
where grade is null or variety is null
--25	Calculate the price spread between maximum and minimum prices for each record.	
select d.full_date,p.mandi_price_id,l.state_name,l.district_name,l.market_name,c.commodity_name,p.grade,
p.variety,p.min_price,p.max_price,p.modal_price,(p.max_price-p.min_price) price_diff from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
--26	Calculate the percentage difference between modal and minimum prices.
select mandi_price_id,date_key,commodity_key,location_key,grade,variety,min_price,
max_price,modal_price,(modal_price-min_price) from fact_mandi_prices


--27	Which records have a price spread greater than ₹1,000?
select d.full_date,p.mandi_price_id,l.state_name,l.district_name,l.market_name,c.commodity_name,p.grade,
p.variety,p.min_price,p.max_price,p.modal_price,(p.max_price-p.min_price) price_diff from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
where(p.max_price-p.min_price)>1000

--28	Display commodity names in alphabetical order and their average prices.
select c.commodity_name,cast(avg(modal_price)as decimal(10,2)) avg_modal_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key
group by c.commodity_name

--  Which mandis have an average modal price above the overall average for their commodity?
with high_avg_mandi as
(select l.market_name,c.commodity_name,cast(avg(p.modal_price)as decimal(15,2)) as avg_modal_price_mandi,
cast(avg(p.modal_price) over(partition by commodity_name) as decimal(15,2)) as avg_commodity_price from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by l.market_name,c.commodity_name,modal_price)
select * from high_avg_mandi
where avg_modal_price_mandi>avg_commodity_price

--	Which districts have average prices above their state average for each commodity?
with high_avg_districts as
(select l.district_name,c.commodity_name,cast(avg(p.modal_price)as decimal(15,2)) as avg_modal_price, 
cast(avg(p.modal_price) over(partition by state_name) as decimal(15,2)) as state_avg from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by l.district_name,c.commodity_name,state_name,modal_price)
select * from high_avg_districts
where avg_modal_price>state_avg
--	Find the top five highest-priced mandis for each commodity.
with highest_priced_mandis as 
(select c.commodity_name,l.state_name,l.market_name,p.min_price,p.max_price,p.modal_price,
rank() over(partition by c.commodity_name order by modal_price desc) as price_rank from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
)
select commodity_name,market_name,state_name,min_price,max_price,modal_price from highest_priced_mandis
where price_rank<=5
order by  commodity_name,modal_price desc
--	Identify states whose average price is higher than the overall commodity average.
with states_avg_price as 
(select l.state_name,c.commodity_name,
cast(avg(p.modal_price) over(partition by c.commodity_name)as decimal(15,2)) as overall_commodity_avg,
cast(avg(p.modal_price)as decimal(15,2)) as avg_modal_price_by_state  from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by state_name,commodity_name,modal_price
)
select * from states_avg_price
where avg_modal_price_by_state>overall_commodity_avg


--	Calculate the average price spread by commodity and rank the results.
select c.commodity_name,cast(avg(p.modal_price)as decimal(10,2)) avg_modal_price,
rank() over(order by avg(p.modal_price) desc) as price_rank
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key 
group by c.commodity_name
order by avg_modal_price desc

--Rank states based on average modal price for each commodity.
select l.state_name,c.commodity_name,cast(avg(p.modal_price)as decimal(15,2)) avg_modal_price,
rank() over(partition by commodity_name order by avg(p.modal_price) desc) rank_avg_modal
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by l.state_name,c.commodity_name
order by commodity_name,avg_modal_price desc

--	Find the top three mandis in each state for each commodity.	
with top_three_mandis as
(select l.state_name,l.market_name,c.commodity_name,cast(avg(p.modal_price)as decimal(15,2)) avg_modal_price,
rank() over(partition by commodity_name,state_name order by avg(p.modal_price) desc) as rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by l.state_name,l.market_name,c.commodity_name)
select state_name,market_name,commodity_name,avg_modal_price from top_three_mandis
where rank_pr<4
order by state_name
