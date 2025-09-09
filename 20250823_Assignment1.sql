/*
NAME:LAUW IRVANDRI LAWINATA
MARTICULATION NUMBER:G0450260K
*/


#1.	Table considered: baristacoffeesalesTBL  How many product categories are there? For each product category, show the number of records.
SELECT 
	b.product_category, 
    COUNT(*) AS 'Total Category' #Showing the product category name and counting the total number based on each category.
FROM baristacoffeesalestbl b 
GROUP BY product_category; #Grouping so the counting based on the product_category

#2. For each customer_gender and loyalty_member type, show the number of records. Within the same outcome, within each customer_gender and loyalty_member type, for each is_repeat_customer type, show the number of records.
SELECT DISTINCT 
	customer_gender, 
	loyalty_member, 
	COUNT(*) OVER (PARTITION BY customer_gender, loyalty_member) as records, #Make column records for counting loyalty member & customer gender 
	is_repeat_customer, 
	COUNT(*) OVER (PARTITION BY customer_gender, loyalty_member, is_repeat_customer) as records #Make column records for counting loyalty member, customer gender & also repeat customer
FROM baristacoffeesalestbl 
ORDER BY customer_gender ASC, is_repeat_customer DESC; #Sort by customer_gender Ascending and then sort by is_repeat_customer descending

#3 For each product_category and customer_discovery_source, display the sum of total_amount.
#A Rounding
#If just use normal rounding MySQL will use "banking's number" so will round X.5 to even number, but to make it same as the value we need to make X.5 rounding up to X+1.
SELECT 
    product_category,
    customer_discovery_source,
    SUM(
        CASE
            WHEN total_amount - FLOOR(total_amount) = 0.5 THEN CEILING(total_amount) #If total_amount - rounded down = 0.5 then the total_amount will be rounded up.
            ELSE ROUND(total_amount) #Normal rounding for other number
        END
    ) AS total_sales #Summing and make the column name total_sales
FROM baristacoffeesalestbl
GROUP BY product_category, customer_discovery_source
ORDER BY product_category, customer_discovery_source;

#B Normal
SELECT
	product_category,
	customer_discovery_source, 
	SUM(total_amount) as total_sales #Summing the total_amount without any rounding.
FROM baristacoffeesalestbl
GROUP BY product_category, customer_discovery_source #Grouping by their product_category, and customer_discovery_source.
ORDER BY product_category, customer_discovery_source; #Sorting by their product_category, and customer_discovery_source in Ascending.

#Q: Using inline comments, discuss the reasons for the differences and indicate which version is correct.
#A: For me the right one is directly summing the data without any rounding. Because rounding in the total sales will make different value than the real money and will make problem in the accounting process. And if want to do rounding its better after the sum so wont make big difference than the real data

#4 Consider consuming coffee as the beverage, for each time_of_day category and gender, display the average focus_level and average sleep_quality.
SELECT DISTINCT
	CASE #Changing the time column from bollean value in each column to one column with "Morning", "Afternoon", "Evening".
            WHEN time_of_day_morning = "True" THEN "Morning" 
            WHEN time_of_day_afternoon = "True" THEN "Afternoon" 
            WHEN time_of_day_Evening = "True" THEN "Evening" 
            ELSE "Other"
	END AS time_of_day,
	CASE #Changing the female and male column from bollean value in each column to one column with "Male" and "Female".
            WHEN gender_female = "True" THEN "Female" #True gender_female to Female.
            WHEN gender_male = "True" THEN "Male"
            ELSE "Other"
	END AS gender,
  cast(AVG(round(focus_level, 0))   as decimal (5,4)) as avg_focus_level, #Rounding to decimal with 4 number after point. The total front number need to be bigger than decimal so it become 5
  cast(AVG(round(sleep_quality, 0)) as decimal (5,4)) as avg_sleep_quality #Rounding to decimal with 4 number after point. The total front number need to be bigger than decimal so it become 5
FROM caffeine_intake_tracker
WHERE beverage_coffee = 'True' AND beverage_energy_drink = 'False' #Filtering so only take from beverage coffee and not energy drink
GROUP BY time_of_day, gender
ORDER BY 
  CASE time_of_day #Sorting by using time of day and make it into 1 2 3.
        WHEN 'Morning'   THEN 1
        WHEN 'Afternoon' THEN 2
        WHEN 'Evening'   THEN 3
    END, 
  gender;
  
#5 There are problems with the data in this table. List out the problematic records.
SELECT *
FROM list_coffee_shops_in_kota_bogor
WHERE #Showing duplicate by only in url_id because there is possibility a same name but different example: location "Point Coffee"
    url_id IN (
        SELECT url_id
        FROM list_coffee_shops_in_kota_bogor
        GROUP BY url_id
        HAVING COUNT(*) > 1 #If the value is only 1 mean there is no duplicate
    );

#6 List the amount of spending (money) recorded before 12 and after 12. Before 12 is defined as the time between 0 and < 12 hours. After 12 is defined as the time between =12 and <24 hours.
SELECT
	CASE #Naming hour < 12 or > 12
		WHEN hour < 12 THEN "Before 12"
        WHEN hour < 24 THEN "After 12"
	END AS period, 
	ROUND(SUM(money),2) as amt #Summing and rounding with 2 digit decimal
FROM ( #Filtering data only Hour < 24, because there is some data haave more like 48 hours etc
	SELECT *, CAST(SUBSTRING(datetime, 1, 2) AS SIGNED) as hour #taking the data from datetime string digit 1 & 2 and changed it to INTEGER 
	FROM coffeesales
    WHERE SUBSTRING(datetime, 1, 2) BETWEEN 0 and 23) AS Under24 #Only take<24 hour
GROUP BY period
ORDER by period DESC;
#The data has more than 24 hours like 48 or 46. So I only process the data <24 hours

#7 For each category of Ph values, show the average Liking, FlavorIntensity, Acidity, and Mouthfeel. 
SELECT 
    phlist.Ph AS Ph,
    ROUND(AVG(cp.Liking), 2) AS avgLiking, #Average and show 2 decimal
    ROUND(AVG(cp.FlavorIntensity), 2) AS avgFlavorIntensity, #Average and show 2 decimal
    ROUND(AVG(cp.Acidity), 2) AS avgAcidity, #Average and show 2 decimal
    ROUND(AVG(cp.Mouthfeel), 2) AS avgMouthfeel #Average and show 2 decimal
FROM ( #Making derived table for joining so can show the null data
    SELECT '0 to 1' AS Ph, 0.0 AS min_pH, 1.0 AS max_pH UNION ALL
    SELECT '1 to 2', 1.0, 2.0 UNION ALL
    SELECT '2 to 3', 2.0, 3.0 UNION ALL
    SELECT '3 to 4', 3.0, 4.0 UNION ALL
    SELECT '4 to 5', 4.0, 5.0 UNION ALL
    SELECT '5 to 6', 5.0, 6.0 UNION ALL
    SELECT '6 to 7', 6.0, 7.0
) phlist
LEFT JOIN consumerpreference cp #Join to consumerpreference table where categorize the pH into a group of pH list
    ON cp.pH >= phlist.min_pH AND cp.pH < phlist.max_pH #Categorie the value to phlist.ph if the value between min and max data
GROUP BY phlist.Ph #Group by the average to phlist.Ph
ORDER BY phlist.Ph;

#8
WITH MonthlySales AS ( #Making CTE to sum,count,and average the needed data
	SELECT
		UPPER(DATE_FORMAT(STR_TO_DATE(c.date, '%d/%m/%y'), '%b')) AS trans_month, #Changing the format to date and only show the month with abbreviation so will be APR instead of APRIL and make it upper case.
		EXTRACT(MONTH FROM STR_TO_DATE(c.date, '%d/%m/%y')) AS month_number, #Changing the format to date and only show the month with numerical format 1-12 so April will be 4.
		b.store_id,
		c.shopid,
		MIN(l.location_name) AS location_name, # For getting location name but without groupby can be done by selecting the first word of it. If included in group by the value will change because we also group it by this parameter. It choose the first word of the store_location 
		MIN(b.store_location) AS store_location, # For getting location name but without groupby can be done by selecting the first word of it. If included in group by the value will change because we also group it by this parameter. It choose the first word of the store_location 
		CAST(AVG(agtron) AS DECIMAL(18, 6)) AS avg_agtron, #show Average agtron decimal with 6 digit
		COUNT(*) AS trans_amt, #count
		ROUND(SUM(c.money),2) AS total_sales #show Sum money decimal with 2 digit
	FROM
		coffeesales c #Joining all 4 table
	JOIN `top-rated-coffee` t ON c.coffeeID = t.ID
	JOIN list_coffee_shops_in_kota_bogor l ON c.shopID = l.no
	JOIN baristacoffeesalestbl b ON c.customer_id = SUBSTRING(b.customer_id, 6)
	GROUP BY
		trans_month, month_number, b.store_id, c.shopid #Grouping based on 4 category except the location.
),

RankedSales AS ( # Making CTE to rank based on sum of total_sales
	SELECT
		*,
		ROW_NUMBER() OVER(PARTITION BY trans_month ORDER BY total_sales DESC) AS sales_rank #Giving rank number to every row based on the total sales in each month.
	FROM
		MonthlySales
)

SELECT #Selecting the data from rankedsales, sorting and filtering.
	trans_month,
	store_id,
    store_location,
	location_name,
	avg_agtron,
	trans_amt,
	CAST(total_sales AS DECIMAL(18, 2)) AS total_sales #To make the data show 2 digit decimal
FROM
	RankedSales
WHERE
	sales_rank <= 3 #Only pick top3 of the sales_rank
ORDER BY
	month_number, #Order by the month number first January to December
	sales_rank; #Order by the sales rank 1,2,3 based on the summed total sales
#The average agtron, trans_amt, total sales are right, but the value of store_id, store_location, location_name some wrong because choose to pick the first word.
#This can be happened because the selection of the word based on the first word of it. and If we put the location name in group by it will make another grouping process.