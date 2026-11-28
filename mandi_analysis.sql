use mart
--Price intelligence

--1	How have Tomato, Onion and Potato prices changed month by month?
select  year_number,month_name,commodity_name,avg(min_price) avg_min_price,
avg(max_price)avg_max_price,avg(modal_price)avg_modal_price 
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
group by year_number,month_name,commodity_name 
order by year_number, case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end

--2	Which states have the highest and lowest average prices for each commodity?	
with high as
(select state_name,commodity_name,cast(avg(modal_price)as decimal(15,2))avg_modal_price,
rank() over(partition by commodity_name order by avg(modal_price) desc)rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by state_name,commodity_name)
select  state_name,commodity_name,avg_modal_price,rank_pr from high
where rank_pr=1

with low as
(select state_name,commodity_name,cast(avg(modal_price)as decimal(15,2))avg_modal_price,
rank() over(partition by commodity_name order by avg(modal_price) asc)rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by state_name,commodity_name)
select  state_name,commodity_name,avg_modal_price,rank_pr from low
where rank_pr=1

--6	   Which months typically record the highest and lowest prices for each commodity?	
with highest_pr as
(select  commodity_name,year_number,month_name,avg(min_price) avg_min_price,
avg(max_price)avg_max_price,avg(modal_price)avg_modal_price,
rank() over(partition by year_number,commodity_name order by avg(modal_price) desc) rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
group by commodity_name ,year_number,month_name)
select * from highest_pr
where rank_pr=1
order by year_number, case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end
--lowest price month
with lowest_pr as
(select  commodity_name,year_number,month_name,avg(min_price) avg_min_price,
avg(max_price)avg_max_price,avg(modal_price)avg_modal_price,
rank() over(partition by year_number,commodity_name order by avg(modal_price) asc) rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key
group by commodity_name ,year_number,month_name)
select * from lowest_pr
where rank_pr=1
order by year_number, case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end
--7	   How much have prices changed compared with the previous month?	
select commodity_name,year_number,month_name,
cast(avg(modal_price)as decimal(15,2))avg_modal_price,
lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name order by commodity_name,year_number,
case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end)previous_avg_modal_price,
concat(cast(100.0*(cast(avg(modal_price)as decimal(15,2))-
lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name order by commodity_name,year_number,
case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end))/nullif(lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name order by commodity_name,year_number,
case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end),0)as decimal(25,2)),'%')difference_
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
group by commodity_name,year_number,month_name
order by commodity_name,year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end

--8	   How have prices changed compared with the same month last year?	
select commodity_name,year_number,month_name,
cast(avg(modal_price)as decimal(15,2))avg_modal_price,
lag(cast(avg(modal_price)as decimal(15,2)),12) 
over(partition by commodity_name order by year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end)previous_year_avg,
concat(cast(100.0*(cast(avg(modal_price)as decimal(15,2))-
lag(cast(avg(modal_price)as decimal(15,2)),12) 
over(partition by commodity_name order by year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end))/
nullif(lag(cast(avg(modal_price)as decimal(15,2)),12) 
over(partition by commodity_name order by year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end),0)as decimal(25,2)),'%')price_changed_last_year
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
group by commodity_name,year_number,month_name
order by commodity_name,year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end

--Market benchmarking

--3	Which mandis consistently report lower average prices for each commodity?
with low_avg_mandi as
(select year_number,month_name,market_name,commodity_name,
cast(avg(modal_price)as decimal(15,2))avg_modal_price,
rank() over(partition by year_number,month_name,commodity_name order by avg(modal_price))rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_date d
on p.date_key=d.date_key join dim_location l
on p.location_key=l.location_key
group by year_number,month_name, market_name,commodity_name
 )
select * from low_avg_mandi
where rank_pr=1
order by year_number,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end

--9	   Which districts have the highest average prices within each state?
with high_avg_pr as
(select state_name,district_name,commodity_name,
cast(avg(modal_price)as decimal(15,2))avg_modal_price,
rank() over(partition by commodity_name,state_name order by avg(modal_price) desc) rank_pr 
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
group by state_name,district_name,commodity_name)
select  * from high_avg_pr
where rank_pr=1
order by state_name,commodity_name,avg_modal_price desc

--18	How do the top five and bottom five markets compare for each commodity?	
with top_five as
(select state_name,district_name,market_name,commodity_name,
cast(avg(modal_price)as decimal(15,2)) avg_modal_price ,
rank() over(partition by commodity_name order by avg(modal_price) desc) as rank_pr 
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
group by state_name,district_name,market_name,commodity_name
),
bottom_five as
(select state_name,district_name,market_name,commodity_name,
cast(avg(modal_price)as decimal(15,2)) avg_modal_price ,
rank() over(partition by commodity_name order by avg(modal_price) asc) as rank_by_pr 
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
group by state_name,district_name,market_name,commodity_name)
select * from top_five
where rank_pr<6
union all
select * from bottom_five
where rank_by_pr<6
order by commodity_name,avg_modal_price desc;

--Price risk and volatility

--4	   Which mandis have the highest price volatility?	
select state_name,district_name,market_name,commodity_name,
count(mandi_price_id)observations,cast(avg(modal_price)as decimal(20,2))avg_modal_price,
cast(STDEV(modal_price)as decimal(20,2))stdev_modal_price,
cast(100.0*(STDEV(modal_price)/avg(modal_price))as decimal(20,2))cv_pct,
rank()over(partition by commodity_name order by 100.0*(STDEV(modal_price)/avg(modal_price)) desc)rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
group by state_name,district_name,market_name,commodity_name
having count(mandi_price_id)>=30
order by commodity_name,rank_pr

--5	   Which commodity experiences the highest price fluctuations?	
select year_number,commodity_name,cast(avg(modal_price)as decimal(15,2))avg_modal_price,
cast(STDEV(modal_price)as decimal(20,2))stdev_price,
concat(cast(100*(STDEV(modal_price)/avg(modal_price))as decimal(20,0)),'%') CV
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
group by year_number,commodity_name
order by year_number


--10	Which mandis show unusually high or low prices compared with their commodity's typical price?	
with price_data as
(select state_name,district_name,market_name,l.location_key,
commodity_name,c.commodity_key,full_date,modal_price,
PERCENTILE_CONT(0.25) within group(order by modal_price) over(partition by l.location_key,c.commodity_key)Q1,
PERCENTILE_CONT(0.75) within group(order by modal_price) over(partition by l.location_key,c.commodity_key)Q3
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key),
outlier_bound as
(select *,Q1-1.5*(Q3-Q1)lower_bound,Q3+1.5*(Q3-Q1)upper_bound from price_data)
select state_name,district_name,market_name,commodity_name,
full_date,modal_price,Q1,Q3,lower_bound,upper_bound,
case when modal_price<lower_bound then 'unusually low'
 when modal_price>upper_bound then 'unusually high' end as price_status
from outlier_bound
where modal_price<lower_bound or modal_price>upper_bound
order by state_name,commodity_name



--13	Which mandis have the most consistent prices over time?	
select state_name,district_name,market_name,commodity_name,
count(mandi_price_id)observations,cast(avg(modal_price)as decimal(20,2))avg_modal_price,
cast(STDEV(modal_price)as decimal(20,2))stdev_modal_price,
cast(100.0*(STDEV(modal_price)/nullif(avg(modal_price),0))as decimal(20,2))cv_pct,
rank()over(partition by commodity_name order by 100.0*(STDEV(modal_price)/nullif(avg(modal_price),0)) asc)rank_pr
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
group by state_name,district_name,market_name,commodity_name
having count(mandi_price_id)>=30
order by commodity_name,rank_pr

--Quality and price differences

--11	What is the average difference between maximum and minimum prices for each commodity?
select commodity_name,avg(min_price)avg_min_price,
avg(max_price)avg_max_price,avg(max_price)-avg(min_price)diff_avg_min_max
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key 
group by commodity_name

--12	Which markets have the widest average price spread?	
select market_name,cast(avg(min_price)as decimal(15,2))avg_min_price,
cast(avg(max_price)as decimal(15,2))avg_max_price,
cast(avg(max_price)-avg(min_price)as decimal(15,2))avg_price_spread,
rank() over(order by avg(max_price)-avg(min_price) desc)rank_by_price_spread
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
group by state_name,district_name,market_name,commodity_name
order by avg_price_spread desc
--14	How do prices differ between grades and varieties?	
select commodity_name,variety,grade,
cast(avg(modal_price)as decimal(15,2))avg_modal_price 
from fact_mandi_prices p  join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key
group by commodity_name,variety,grade
order by avg_modal_price desc


--Market data reliability

--15	Which mandis have price increases or decreases across consecutive observations?	
create function 
fn_price_increases_by_mandi(@market_name varchar(100),@commodity_name varchar(50))
returns table 
as
return select market_name,commodity_name,year_number,month_name,day_number,
cast(avg(modal_price)as decimal(15,2))avg_modal_price,
lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name  
order by commodity_name,year_number asc,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end,day_number asc) prev_avg_modal_price,
case 
when (lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name  
order by commodity_name,year_number asc,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end,day_number asc)) is null then 'First_observation' 
when cast(avg(modal_price)as decimal(15,2))-
(lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name  
order by commodity_name,year_number asc,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end,day_number asc))>0 then 'Increased'
when cast(avg(modal_price)as decimal(15,2))-(lag(cast(avg(modal_price)as decimal(15,2)),1) 
over(partition by commodity_name  
order by commodity_name,year_number asc,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end,day_number asc))<0 then 'Decreased'
else 'no change' end as price_movemets

from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join  dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key
where market_name=@market_name and commodity_name=@commodity_name
group by market_name,commodity_name,year_number,month_name,day_number

select * from fn_price_increases_by_mandi('Bangalore','Onion')
order by commodity_name,year_number asc,case month_name when 'January' then 1
when 'February' then 2
when 'March' then 3
when 'April' then 4
when 'May' then 5
when 'June' then 6
when 'July' then 7
when 'August' then 8
when 'September' then 9
when 'October' then 10
when 'November' then 11
when 'December' then 12 end,day_number asc

--16	Are there significant gaps in price reporting for particular markets?	
create function 
fn_price_gaps_by_market(@market_name varchar(100))
returns table
as
return select market_name,full_date,commodity_name,
avg(min_price)avg_min_price,avg(max_price)avg_max_price,avg(modal_price)avg_modal_price,
lag(full_date,1) over(partition  by commodity_name order by full_date)previous_record,
DATEDIFF(DAY,lag(full_date,1) over(partition  by commodity_name order by full_date),full_date)days_btw_previous_record
from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key join dim_commodity c
on p.commodity_key=c.commodity_key
where market_name=@market_name
group by market_name,full_date,commodity_name
select * from fn_price_gaps_by_market('Bangalore')

--17	Which markets have insufficient price observations for reliable comparison?	
  select l.location_key,l.state_name,l.district_name,l.market_name,
  l.market_name,count(modal_price)price_observations,
  avg(modal_price)avg_modal_price,
  case when count(modal_price)<30 then 'In sufficient observations' else 'Sufficient observations'
  end as data_status
  from fact_mandi_prices p join dim_commodity c
  on p.commodity_key=c.commodity_key join  dim_location l
  on p.location_key=l.location_key
  group by l.location_key,l.state_name,l.district_name,l.market_name,
  l.market_name
  having count(modal_price)<30
  order by price_observations desc
  
  -----Views for power bi

  ----view for outliers
  create view vw_price_outliers as
with price_data as
(select state_name,district_name,market_name,l.location_key,
commodity_name,c.commodity_key,full_date,modal_price,
PERCENTILE_CONT(0.25) within group(order by modal_price) over(partition by l.location_key,c.commodity_key)Q1,
PERCENTILE_CONT(0.75) within group(order by modal_price) over(partition by l.location_key,c.commodity_key)Q3
from fact_mandi_prices p join dim_commodity c
on p.commodity_key=c.commodity_key join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key),
outlier_bound as
(select *,Q1-1.5*(Q3-Q1)lower_bound,Q3+1.5*(Q3-Q1)upper_bound from price_data)
select state_name,district_name,market_name,commodity_name,
full_date,modal_price,Q1,Q3,lower_bound,upper_bound,
case when modal_price<lower_bound then 'unusually low'
 when modal_price>upper_bound then 'unusually high' end as price_status
from outlier_bound
where modal_price<lower_bound or modal_price>upper_bound
select * from vw_price_outliers


---view for reporting gaps
with reporting_gaps as
(select l.location_key,c.commodity_key, state_name,district_name,market_name,commodity_name,
avg(min_price)avg_min_price,avg(max_price)avg_max_price,avg(modal_price)avg_modal_price,full_date,
lag(full_date,1) over(partition  by commodity_name order by full_date)previous_record
from fact_mandi_prices p join dim_location l
on p.location_key=l.location_key join dim_date d
on p.date_key=d.date_key join dim_commodity c
on p.commodity_key=c.commodity_key
group by l.location_key,c.commodity_key,state_name,district_name,market_name,full_date,commodity_name)
select *,DATEDIFF(DAY,previous_record,full_date)days_btw_previous_record from reporting_gaps
where previous_record is not null and DATEDIFF(DAY,previous_record,full_date) >7


CREATE VIEW vw_reporting_gaps AS

WITH Daily_Prices AS
(
    SELECT DISTINCT
        p.Location_Key,
        p.Commodity_Key,
        l.State_Name,
        l.District_Name,
        l.Market_Name,
        c.Commodity_Name,
        d.Full_Date
    FROM fact_mandi_prices p
    JOIN dim_location l
        ON p.Location_Key = l.Location_Key
    JOIN dim_commodity c
        ON p.Commodity_Key = c.Commodity_Key
    JOIN dim_date d
        ON p.Date_Key = d.Date_Key
),
Date_Gaps AS
(
    SELECT *,
        LAG(Full_Date) OVER (
            PARTITION BY Location_Key, Commodity_Key
            ORDER BY Full_Date
        ) AS Previous_Date
    FROM Daily_Prices
)

SELECT
    Location_Key,
    Commodity_Key,
    State_Name,
    District_Name,
    Market_Name,
    Commodity_Name,
    Previous_Date,
    Full_Date,
    DATEDIFF(DAY, Previous_Date, Full_Date) AS Gap_Days
FROM Date_Gaps
WHERE Previous_Date IS NOT NULL
  AND DATEDIFF(DAY, Previous_Date, Full_Date) > 7;

  --low coverage markets
  CREATE VIEW vw_low_coverage_markets AS

SELECT
    p.Location_Key,
    p.Commodity_Key,
    l.State_Name,
    l.District_Name,
    l.Market_Name,
    c.Commodity_Name,
    COUNT(DISTINCT p.Date_Key) AS Observation_Days,
    MIN(d.Full_Date) AS First_Observation,
    MAX(d.Full_Date) AS Last_Observation
FROM fact_mandi_prices p
JOIN dim_location l
    ON p.Location_Key = l.Location_Key
JOIN dim_commodity c
    ON p.Commodity_Key = c.Commodity_Key
JOIN dim_date d
    ON p.Date_Key = d.Date_Key
WHERE p.Modal_Price IS NOT NULL
GROUP BY
    p.Location_Key,
    p.Commodity_Key,
    l.State_Name,
    l.District_Name,
    l.Market_Name,
    c.Commodity_Name
HAVING COUNT(DISTINCT p.Date_Key) < 30;

--market_volatility
CREATE VIEW vw_market_volatility AS

WITH Monthly_Prices AS
(
    SELECT
        p.Location_Key,
        p.Commodity_Key,
        l.State_Name,
        l.District_Name,
        l.Market_Name,
        c.Commodity_Name,
        YEAR(d.Full_Date) AS Price_Year,
        MONTH(d.Full_Date) AS Price_Month,
        AVG(CAST(p.Modal_Price AS DECIMAL(18,2)))
            AS Monthly_Avg_Price
    FROM fact_mandi_prices p
    JOIN dim_location l
        ON p.Location_Key = l.Location_Key
    JOIN dim_commodity c
        ON p.Commodity_Key = c.Commodity_Key
    JOIN dim_date d
        ON p.Date_Key = d.Date_Key
    WHERE p.Modal_Price IS NOT NULL
    GROUP BY
        p.Location_Key,
        p.Commodity_Key,
        l.State_Name,
        l.District_Name,
        l.Market_Name,
        c.Commodity_Name,
        YEAR(d.Full_Date),
        MONTH(d.Full_Date)
),
Volatility AS
(
    SELECT
        Location_Key,
        Commodity_Key,
        State_Name,
        District_Name,
        Market_Name,
        Commodity_Name,
        COUNT(*) AS Months_Observed,
        AVG(Monthly_Avg_Price) AS Average_Monthly_Price,
        STDEV(Monthly_Avg_Price) AS Price_Std_Deviation
    FROM Monthly_Prices
    GROUP BY
        Location_Key,
        Commodity_Key,
        State_Name,
        District_Name,
        Market_Name,
        Commodity_Name
)
SELECT *,
    CASE
        WHEN Average_Monthly_Price = 0 THEN NULL
        ELSE
            (Price_Std_Deviation / Average_Monthly_Price) * 100
    END AS Volatility_CV_Percent
FROM Volatility;
SELECT
    Commodity_Name,
    COUNT(*) AS Market_Count,
    AVG(Volatility_CV_Percent) AS Average_CV_Percent,
    MAX(Volatility_CV_Percent) AS Highest_CV_Percent
FROM vw_market_volatility
WHERE Months_Observed >= 3
GROUP BY Commodity_Name
ORDER BY Average_CV_Percent DESC;

--
CREATE VIEW vw_price_spread AS

SELECT
    p.Commodity_Key,
    c.Commodity_Name,
    COUNT(*) AS Total_Observations,
    AVG(
        CAST(p.Max_Price - p.Min_Price AS DECIMAL(18,2))
    ) AS Average_Price_Spread,
    MAX(p.Max_Price - p.Min_Price) AS Maximum_Price_Spread,
    MIN(p.Max_Price - p.Min_Price) AS Minimum_Price_Spread
FROM fact_mandi_prices p
JOIN dim_commodity c
    ON p.Commodity_Key = c.Commodity_Key
WHERE
    p.Min_Price IS NOT NULL
    AND p.Max_Price IS NOT NULL
    AND p.Max_Price >= p.Min_Price
GROUP BY
    p.Commodity_Key,
    c.Commodity_Name;

SELECT *
FROM vw_price_spread
ORDER BY Average_Price_Spread DESC;
