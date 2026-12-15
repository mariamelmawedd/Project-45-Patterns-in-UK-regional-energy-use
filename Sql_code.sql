#Rows of each table
USE energy_project;

#Create one table with fuel column of entries gas and electricity
create table energy_uk as
select 'Electricity' as fuel, year, region_code, region_clean, country,
		domestic_meters_thouasands, non_domestic_meters_thousands,
       domestic_consumption_gwh, non_domestic_consumption_gwh
from elec_raw
Union all
select 'Gas', year, region_code, region_clean, country,
		domestic_meters_thouasands, non_domestic_meters_thousands,
       domestic_consumption_gwh, non_domestic_consumption_gwh
from gas_raw;

#create table with sector column

create table energy as
select fuel, year, region_code, region_clean as region, country,
       'Domestic' as sector,
       domestic_meters_thouasands as meters_thousands,
       domestic_consumption_gwh as consumption_gwh
from energy_uk
union all
select fuel, year, region_code, region_clean, country,
       'Non-domestic',
       non_domestic_meters_thousands,
       non_domestic_consumption_gwh
from energy_uk;


#Q1. HOW HAVE GAS AND ELECTRICITY USE CHANGED SINCE 2005?

-- 1.1  Total gas and electricity use each year. Is Great Britain using more gas or electricity? 
select year, round(sum(case when fuel='Electricity' then consumption_gwh end)) as elec_consumption, 
round(sum(case when fuel='Gas' then consumption_gwh end)) as gas_consumption from energy group by year order by year; 

-- 1.2 Total change by fuel, 2005 vs 2022 (homes and businesses together)
select fuel,
  round(sum(case when year=2005 then consumption_gwh end)) as gwh_2005,
  round(sum(case when year=2022 then consumption_gwh end)) as gwh_2022,
  round(100 * (sum(case when year=2022 then consumption_gwh end) / sum(case when year=2005 then consumption_gwh end) - 1)) as change_percentage
from energy
group by fuel;

-- 1.3 Is the fall steady, and is it different for homes and businesses? chnages since 2005
with t as (select fuel, sector, year, sum(consumption_gwh) as consumption from energy group by fuel, sector, year)
select fuel, sector, year, Round(consumption) as total_consumption, 
round(100*(consumption/first_value(consumption) over (partition by fuel, sector order by year)-1)) as percentage_change_since2005
from t order by  year, fuel, sector;

# Q2. Which countries and regions use the most? 

-- 2.1 Gas and electricity for each country, every year
--     Shows how each country changed over time 
select year, country, round(sum(case when fuel='Electricity' then consumption_gwh end)) as elec_consumption,
round(sum(case when fuel='Gas' then consumption_gwh end)) as gas_consumption from energy group by country, year;


-- 2.2 Gas and electricity for each country, 2022 only, ranked

select country, round(sum(case when fuel='Electricity' then consumption_gwh end)) as elec_consumption,
rank() over (order by sum(case when fuel='Electricity' then consumption_gwh end) desc) as elec_rank, 
round(sum(case when fuel='Gas' then consumption_gwh end)) as gas_consumption, 
rank() over (order by sum(case when fuel='Gas' then consumption_gwh end) desc) as gas_rank from energy where year=2022  group by country;

#ENGLAND USES THE MOST ENERGY

-- 2.3 English regions only, 2022, ranked

select region, round(sum(case when fuel='Electricity' then consumption_gwh end)) as elec_consumption,
rank() over (order by sum(case when fuel='Electricity' then consumption_gwh end) desc) as elec_rank,
round(sum(case when fuel='Gas' then consumption_gwh end)) as gas_consumption,
rank() over (order by sum(case when fuel='Gas' then consumption_gwh end) desc) as gas_rank from energy where year=2022
and country='England' group by region ;

-- The top region for each fuel (2022, total consumption)
-- which region the most elctricity and which the most gas, total of domestic and non domestic
with t as (
  select region, fuel, round(sum(consumption_gwh)) as region_consumption
  from energy where year =2022 and country='England'
  group by region, fuel
)
select region, fuel, region_consumption
from t
where (fuel, region_consumption) in (select fuel, MAX(region_consumption) from t group by  fuel);


-- 2.4 Regions by meters, total use and use per meter, 2022
select fuel, sector, region,
  round(sum(meters_thousands)) as meters_thousands,
  rank() over (partition by fuel, sector order by sum(meters_thousands) desc) as meters_rank,
  round(sum(consumption_gwh)) as total_gwh,
  rank() over (partition by fuel, sector order by sum(consumption_gwh) desc) as total_rank,
  round(sum(consumption_gwh)*1000 / sum(meters_thousands)) as kwh_per_meter,
  rank() over (partition by fuel, sector
               order by sum(consumption_gwh) / sum(meters_thousands) desc) as per_meter_rank
from energy
where year = 2022 and country='England'
group by fuel, sector, region
order by fuel, sector, meters_rank;

-- 2.5  Top regions: most consumption and use per meter 

with t as (select fuel, sector, region, round(sum(consumption_gwh)) as total,  RANK() over (partition by fuel, sector order by 
round(sum(consumption_gwh))  desc) as total_rank, round(sum(consumption_gwh) * 1000 / SUM(meters_thousands)) as kwh_per_meter,
RANK() over (partition by fuel, sector order by round(sum(consumption_gwh) * 1000 / SUM(meters_thousands))  desc) as per_meter_rank from energy where year=2022 AND COUNTRY ='England' group by fuel, sector, region order by fuel, sector, total_rank)
select fuel, sector, region, total, total_rank, kwh_per_meter, per_meter_rank from t where total_rank=1 or per_meter_rank =1;

--  top regions, most meters 
with t as (select fuel, sector, region,
  round(sum(meters_thousands)) as meters_thousands,
  rank() over (partition by fuel, sector order by sum(meters_thousands) desc) as meters_rank
from energy
where year = 2022 
group by fuel, sector, region
order by fuel, sector, meters_rank) select fuel, sector, region, meters_thousands from t where meters_rank=1 ;


# Q3.  HOMES OR BUSINESSES? 

-- 3.1 which uses more in each region, homes or business? including scotland and wales
select fuel, region, round( sum(consumption_gwh) ) as total_cnsumption, round(sum(case when sector='Domestic' then consumption_gwh end)) as domestic_consumption, 
round(sum(case when sector='Non-domestic' then consumption_gwh end)) as non_domestic_consumption, round(100 * sum(case when sector='Domestic' then consumption_gwh end)
        / sum(consumption_gwh)) as domestic_share_percentage
from energy where year= 2022 group by region, fuel order by region, fuel, domestic_share_percentage;

# Q4. Why did use change? Number of meters, or use per meter? 

-- 4.1 Over time: meters and use per meter, 2005 vs 2022

with t as (select fuel,
  round(sum(case when year=2005 then meters_thousands end)) as meters_2005,
  round(sum(case when year=2022 then meters_thousands end)) as meters_2022,
  
  round(sum(case when year=2005 then consumption_gwh end)*1000
        / sum(case when year=2005 then meters_thousands end)) as kwh_per_meter_2005,
  round(sum(case when year=2022 then consumption_gwh end)*1000
        / sum(case when year=2022 then meters_thousands end)) as kwh_per_meter_2022 from energy
group by  fuel
order by fuel) 
select fuel, meters_2005, meters_2022, round(100 * (meters_2022 / meters_2005 - 1)) as meters_change_pct, 
kwh_per_meter_2005, kwh_per_meter_2022, round(100 * (kwh_per_meter_2022 / kwh_per_meter_2005 - 1)) as per_meter_change_pct from t;

-- 4.2 Over time by sector: meters and use per meter, 2005 vs 2022
with t as (select fuel, sector,
  round(sum(case when year=2005 then meters_thousands end)) as meters_2005,
  round(sum(case when year=2022 then meters_thousands end)) as meters_2022,
  
  round(sum(case when year=2005 then consumption_gwh end)*1000
        / sum(case when year=2005 then meters_thousands end)) as kwh_per_meter_2005,
  round(sum(case when year=2022 then consumption_gwh end)*1000
        / sum(case when year=2022 then meters_thousands end)) as kwh_per_meter_2022 from energy
group by  fuel,sector
order by fuel,sector) 
select fuel, sector, meters_2005, meters_2022, round(100 * (meters_2022 / meters_2005 - 1)) as meters_change_pct, 
kwh_per_meter_2005, kwh_per_meter_2022, round(100 * (kwh_per_meter_2022 / kwh_per_meter_2005 - 1)) as per_meter_change_pct from t;

#to export data
select * from energy;
