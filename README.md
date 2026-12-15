# Project-45-Patterns-in-UK-regional-energy-use

I'm interested in energy, so I used UK government data on gas and electricity consumption to practise my Excel, SQL and Power BI skills. The project looks at how gas and electricity use changed across 11 regions of Great Britain, how homes compare with businesses, and whether changes in use came from the number of meters or from how much each meter used.

## The questions

1. How have gas and electricity use changed since 2005, in homes and in businesses?
2. Is total use changing differently from average use per meter?
3. Who uses the most: which regions, and homes or businesses?
4. How do gas and electricity compare, and is the balance shifting?

## The data

The data comes from the UK government's sub-national electricity and gas consumption statistics (published by DESNZ). I used two files, one for electricity and one for gas, with one row per region per year from 2005 to 2022. Each row has the number of meters (in thousands) and total consumption (in GWh) for domestic and non-domestic customers.

## What I did

**1. Cleaning in Excel.** Both files contained inconsistent geographical records, including repeated area codes with different region names, as well as aggregate categories such as Great Britain, England and Wales, England total and unallocated areas. I first identified the geographical codes and records I needed to retain.
- I used `UNIQUE` to list unique area code in the file, and built a small lookup list of the 13 codes I wanted: the 9 English regions, Scotland, Wales, and Inner and Outer London.
- In the both gas and electricity file I used `VLOOKUP` on the area code to add a clean region name and a country. Any code not in my list was marked for deletion.
- I deleted the Great Britain, England and Wales, England total and all "Unallocated" rows. I matched on the area code instead of the name, because names change between years (for example, Scotland's label changes in 2015).
- I dropped the columns that exist for only one fuel or only some years (Standard and Economy 7 splits, medians, "all" and mean columns). 
- The gas file has no London row for 2014, only Inner and Outer London. I checked that Inner plus Outer equals London in every other year, so I created the missing London 2014 row by adding the two together. I then removed Inner and Outer London so London isn't counted twice i removeed inner and outer from both files and kept th elondon region.
- Both files ended with 198 rows (11 regions × 18 years) and identical column names.

**2. Combining and analysing in SQL (MySQL).**

- I imported the two cleaned CSV files as `elec_raw` and `gas_raw`.
- I combined them using `UNION ALL`, adding a `fuel` column to distinguish between electricity and gas.
- I then restructured the data by separating domestic and non-domestic consumption into individual rows, adding a `sector` column to identify homes and businesses.
- The final `energy` table contains 792 rows (11 regions × 18 years × 2 fuels × 2 sectors), which I used as a validation check.
- I used `CASE WHEN`, CTEs (`WITH`), `RANK()`, `FIRST_VALUE()`, `GROUP BY` and aggregate functions to analyse the data.

### The queries cover:

- Annual energy consumption by fuel and sector, comparing changes over time and percentage changes since 2005.
- Comparing energy consumption across countries and regions, identifying those with the highest total consumption.
- Ranking regions by total consumption, number of meters and average consumption per meter.
- Comparing total consumption with consumption per meter to understand differences in regional energy use.
- Comparing changes in the number of meters and average consumption per meter between 2005 and 2022.
- Comparing domestic and non-domestic energy consumption across regions, including the domestic share of total consumption.


**3. Reporting in Power BI.** I loaded the final table and built three pages, each matching a question, with slicers for fuel and sector and a short written finding on each page.
- Q1: line charts of gas and electricity use from 2005 to 2022, by fuel and by sector.
- Q2: who uses the most in 2022, by country and by region, for total use and for use per meter, with a table of ranks.
- Q3 and Q4: homes compared with businesses by region, and meters and use per meter over time.

## What I found

- Total use fell for both fuels. Gas fell by about a third (roughly 667,000 GWh in 2005 to 445,000 GWh in 2022) and electricity by about a fifth (roughly 315,000 to 247,000 GWh). The fall was not steady every year.
- Gas is the larger fuel overall. Homes use more gas than businesses in every region, while businesses use more electricity than homes in every region.
- Meters and use per meter moved in opposite directions. Home electricity meters rose 12% and home gas meters 13%, but use per meter fell 30% and 41%. So total use fell even though there were more meters.
- Business gas is the exception. Its meters fell 38% while use per meter rose 7%, so its total fell because there were fewer meters.
- Gas is used far more per meter than electricity (about 11,200 kWh per home in 2022, against about 3,200).
- The biggest region by total is not always the biggest by use per meter. For example, the South East uses the most gas in homes, but London has the highest use per home.

## Limitations

- The data shows what changed, not why. Efficiency, prices, weather and housing could all play a part, and I haven't tested them.
- "Unallocated" consumption, which the government could not match to an area, is excluded, so the regions don't add up to the Great Britain total.
- From 2015 Scotland's figures are labelled as including unallocated use, so there may be a small break in the series.
- Business gas has very few meters, and a handful of very large sites push its average per meter up. It is not what a typical business uses.
- London gas for 2014 is a calculated value (Inner London + Outer London).
- Gas and electricity meters are not the same population, because not every property has a gas meter.



## Contact

Mariam El Mawed: [LinkedIn](https://www.linkedin.com/in/YOUR-PROFILE) | YOUR-EMAIL
