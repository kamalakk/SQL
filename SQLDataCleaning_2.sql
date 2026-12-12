----data cleaning 25-Nov-2026


CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT,
    order_date  DATE,
    amount      DECIMAL(10,2)
);

INSERT INTO orders (order_id, customer_id, order_date, amount) VALUES
(1,  1,  '2026-10-05', 250.00),
(2,  1,  '2026-11-01',  75.50),
(3,  2,  '2026-09-14', 1200.00),
(4,  3,  '2026-11-15',  49.99),
(5,  3,  '2026-07-22', 310.00),
(6,  4,  '2026-06-30',  89.00),
(7,  4,  '2026-11-20',  15.25),
(8,  5,  '2026-08-18', 560.00),
(9,  6,  '2026-10-12',  NULL),
(10, 6,  '2026-10-12',  NULL),
(11, 8,  '2025-03-02', 420.00),
(12, 8,  '2025-03-15',  99.00),
(13, 10, '2024-12-01', 150.00),
(14, 2,  '2026-11-10', 980.00),
(15, 5,  '2026-11-18',   0.00),
(16, 3,  '2026-11-21', -20.00),
(17, 99, '2026-10-01',  60.00),
(18, 1,  '2026-09-01', 300.00),
(19, 4,  '2026-05-18',  45.00),
(20, 2,  '2026-04-03', 710.00);

select * from [dbo].[orders]

select * from [dbo].[customers]


create table dbo.tblCustomer_2 (
                             [customer_id] int,
                             [full_name] nvarchar(100),
                             [email] nvarchar(100),
                             [city] nvarchar(100),
                             [signup_date] varchar(100),
							 [age] int,
                             [phone] varchar(20))

insert into tblCustomer_2 
select * from [dbo].[customers]

select * from tblCustomer_2

SELECT [signup_date],
       TRY_CONVERT(date, [signup_date], 101) AS ParsedDate,
       CONVERT(varchar(10), TRY_CONVERT(date, [signup_date], 101), 23) AS NewValue
FROM dbo.tblCustomer_2;

UPDATE dbo.tblCustomer_2
SET [signup_date] = CONVERT(varchar(10), TRY_CONVERT(date, [signup_date], 101), 23)
WHERE TRY_CONVERT(date, [signup_date], 101) IS NOT NULL;


--1. **Keep the latest record per customer.** When a `customer_id` appears more than once,
--keep only the row with the most recent `signup_date`. Show the kept rows.
--Do not delete anything yet.

--find the customer_id with duplicates, order by sign up date

with ranked as(
select *, ROW_NUMBER() over(partition by customer_id order by signup_date) as rm
from tblCustomer_2 )

select * from ranked where rm=1

--2. **Find near-duplicates.** Find pairs of rows with different `customer_id`
--values where the cleaned email (trimmed and lowercased) is identical. 
--Show both IDs and the shared email.

select * from tblCustomer_2

insert into tblCustomer_2 values(10,'Tara','tithroat@example.com','Frisco','2017-10-11',33,'123-234-1234')

select 
       a.customer_id, 
	 --  b.customer_id,
	   TRIM(a.email)
 from
       tblCustomer_2 a join tblCustomer_2 b
	   on
	    TRIM(a.email)= TRIM(b.email) and a.customer_id < b.customer_id 


--3. **Split names.** Split `full_name` into `first_name` and `last_name`, 
--using the first and last words. Handle names with a middle name or 
--only one word, and show how each case is treated.
		 
select * from tblCustomer_2

Alter table [dbo].[tblCustomer_2] add First_Name varchar(100) null, Middle_name varchar(100) null, Last_name varchar(100) null

with trimmed as(
            select [customer_id],
			LTRIM(RTRIM(full_name)) as trim_full_name from tblCustomer_2
			where LTRIM(RTRIM(full_name)) is not null and LTRIM(RTRIM(full_name)) <> ' ' 
),

postition as(
            select 
			[customer_id],
			trim_full_name,
			CHARINDEX(' ', trim_full_name) as first_space,
			 LEN(trim_full_name)-CHARINDEX(' ',REVERSE(trim_full_name))+1 as last_space
			 from trimmed
),

split as(
     select [customer_id],
	     case when first_space > 0 then LEFT(trim_full_name,first_space-1) 
		                           else trim_full_name end as split_First_Name,

		 case when first_space > 0 and Last_space > first_space 
		                then LTRIM(RTRIM(substring(trim_full_name,first_space+1,last_space-first_space-1)))
						else null end as split_Middle_Name,

         case when first_space > 0 then LTRIM(RTRIM(substring(trim_full_name,last_space+1,len(trim_full_name))))
		                            else null end as split_Last_Name

          from postition
)

update c set 
c.[First_Name] = s.split_First_Name,
c.[Middle_name] = s.split_Middle_Name,
c.[Last_name] = s.split_Last_Name 

from [dbo].[tblCustomer_2] c
     Join 
	 split s on c.[customer_id]=s.[customer_id]


-------------------------hooooo---my code is workinng..oooo------------------

--4. **Customers with no orders.** Using `customers` and `orders`,
--list customers who have never placed an order. 
--Then list customers whose most recent order is more than 
--365 days before the current date. Write both as separate queries.

select * from [dbo].[orders]
select * from [dbo].[customer_clean]


select * from [dbo].[customer_clean] c
left outer join [dbo].[orders] r on c.[customer_id] = r.[customer_id]
where r.[customer_id] is null 


--select customer where order date -today()>365
select * from [dbo].[customer_clean] c
join [dbo].[orders] r on c.[customer_id] = r.[customer_id]
where DATEDIFF(DAY, r.order_date,CAST(GETDATE() AS DATE)) > 365

SELECT CAST(GETDATE() AS DATE) AS TodayDate;

SELECT DATEDIFF(DAY, '2026-12-01', '2026-12-02') AS DaysDifference;
-- Returns: 1

-----------------------------------------------------------------------------------------------------------------
--**Level 3: Window functions and statistics**

--5. **Fill ages with the group average.
--** Replace invalid ages (NULL, below 0, or above 120)
--with the average of valid ages **in the same city**. 

--If a city has no valid ages, fall back to the overall average.
--Use window functions or subqueries.

with valid as
   (
      select [city],[age] from  [dbo].[customer_clean]
	                      where [age] between 0 and 120
   ),

   city_AvgAge as
   (
     select [city], AVG(age) as city_avgage from  valid
	  group by city 
   ),

   Overall_AvgAge as
   (
    select AVG(age) as overall_avgage from valid
	 --  where age between 0 and 120
	   )

  select cc.[customer_id],
          case when cc.age between 0 and 120 then cc.age 
		  else 
		   COALESCE(ca.city_avgage,oa.overall_avgage)
       end as age

from [dbo].[customer_clean] cc 
     left join city_AvgAge ca on cc.city=ca.city
	 cross join Overall_AvgAge oa


INSERT INTO [dbo].[customer_clean] VALUES(45,'Athiyamaan Athi','AthiyamaanA@example.com','Chicago','2026-4-2',45,'123-456-7890')

update [dbo].[customer_clean] set age=25 where customer_id=35

update [dbo].[customer_clean] set city=LOWER(city)

select UPPER(LEFT(city,1))+SUBSTRING(city,2,len(city)) as city from [dbo].[customer_clean]

update [dbo].[customer_clean] set city=UPPER(LEFT(city,1))+SUBSTRING(city,2,len(city))

--------------------------------------------------------------------------------------------------------------------------

--6. **Detect outliers with IQR.** Compute Q1 and Q3 of valid ages using `PERCENTILE_CONT`.
--Return rows whose age falls outside `Q1 - 1.5*IQR` to `Q3 + 1.5*IQR`.



----------------------------------------------------------------------------------------------------------------------------

--7. **Rank cities by data quality.** For each city, 
--compute the percentage of rows with a valid email, 
--a non-null phone, and a valid age. Rank the cities by an overall score, 
--and show the score for each.

select * from [dbo].[customer_clean]

  with cleandata as
   (
    select isnull(city,'null') as city,
	         case when email like '%@%.%' and email not like '% %' then 1.0 else 0  end as email_clean,
			 case when phone is not null and phone <> '' and phone <> 'NA' then 1.0 else 0 end as phone_clean,
			 case when age between 0 and 120 then 1.0 else 0 end as age_clean
          from customer_clean
   ),

   find as
   (
     select city, avg(email_clean)*100 as avgemail,
	              avg(phone_clean) * 100 as avgphone,
				  avg(age_clean) * 100 as age_clean,
				  avg(email_clean)+ avg(phone_clean)+avg(age_clean) / 3 * 100 as score

           from cleandata group by city
   )

   select *, RANK() over(order by score desc) as rank1
   from
   find order by rank1

      	  
----------------------------------------------------------------------------------------------------------------------------

--8. **Find signup gaps.** Using `LAG` or `LEAD`,
--find each customer whose `signup_date` is more than 90 days
--after the previous signup in the list (ordered by `signup_date`). 
--Show the gap in days.

select * from [dbo].[customer_clean]

--update [dbo].[customer_clean] set 

with m as
      (
	  select customer_id, CONVERT(VARCHAR(20), CAST([signup_date] AS DATE), 23) as signup_date ,
	         LAG([signup_date],1) over(order by [signup_date]) as prev_signup_date
      from
	          [dbo].[customer_clean]

	  )

 select 
         customer_id,
         signup_date, 
        prev_signup_date,
		DATEDIFF(Day, signup_date,prev_signup_date) as gap_days
from
        m where DATEDIFF(Day, signup_date,prev_signup_date)>90
			   
----------------------------------------------------------------------------------------------------------------------

--9. **Normalize phone numbers.** Strip spaces, dashes, parentheses, and dots
--from `phone`, keeping only digits. Return numbers that have exactly 10 digits
--after cleaning. Do this without a CLR function; a recursive CTE or a `REPLACE` chain is fine.

select * from [dbo].[customer_clean]

with cte1 as
         (
		 select [customer_id],
		 phone, 
		 REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone,' ',''),'-',''),'(',''),')',''),'.','') as phone_cleaned
		 from [dbo].[customer_clean] 
		 where phone is not null
		 )

 select [customer_id],[phone],phone_cleaned from cte1
		where   
			LEN(phone_cleaned) =10
			and PATINDEX('%[^0-9]%',phone_cleaned)=0
			
----------------------------------------------------------------------------------------------------------------------
--10. **Parse mixed date formats.
--** Suppose `signup_date` may be stored as text in 
--several formats (`YYYY-MM-DD`, `DD/MM/YYYY`, `MM-DD-YYYY`).
--Write a query that converts each row to a proper `DATE` and 
--flags rows it cannot parse. Use `TRY_CONVERT` or `TRY_CAST`.

select * from [dbo].[customer_clean]

select c.[customer_id],c.[signup_date],x.Converted_Date,
              case when x.Converted_Date is null then 'Unparseable' else 'Ok'  end as status
       from [dbo].[customer_clean] c
cross apply
(
select COALESCE(
                Try_convert(Date, c.[signup_date],23),
				Try_Convert(Date,c.[signup_date],103),
				Try_convert(Date,c.[signup_date],110)
             )as Converted_Date
) x;

--------------------------------------------------------------------------------------------------------------------
--11. **Build an upsert.** Write a `MERGE` statement that loads a staging table `customers_stage` 
--into `customers_clean`. It should update changed rows, insert new ones, 
--and delete rows missing from the staging table only when they are older than 1 year.
--Explain how you would test it before running it on live data.





--------------------------------------------------------------------------------------------------------------------

--12. **Write a repeatable cleaning procedure.
--** Wrap the full cleaning pipeline from the earlier exercise 14
--in a stored procedure. It should run inside a transaction, roll back on error,
--and return a summary with counts of rows removed, rows fixed, and rows rejected.

if OBJECT_ID('dbo.usp_DataCleaning01') is not null drop procedure dbo.usp_DataCleaning01










------------------------------------------------------------------------------------------------------------------

	select * from [dbo].[tblCustomer_2] ORDER BY customer_id



		 WITH numbered_customers AS (
    SELECT
        [customer_id],
        ROW_NUMBER() OVER (
            ORDER BY [signup_date], [full_name], [email] ASC
        ) AS new_customer_id
    FROM [dbo].[tblCustomer_2]
)
UPDATE numbered_customers
SET [customer_id] = new_customer_id;


-----------------------------------------------------------------------------
                                     

select 
      customer_id,
	  full_name,
      [email],
      [city],
      [signup_date],
      [age],
     [phone]
from
     tblCustomer_2


select 
       TRIM(full_name), CHARINDEX(' ',TRIM(full_name)) AS CI,
     LEFT(TRIM(full_name),CHARINDEX(' ',TRIM(full_name))) as FirstName,
	 SUBSTRING(TRIM(full_name), CHARINDEX(' ',TRIM(full_name))+1,LEN(TRIM(full_name))) as LastName
  from
   tblCustomer_2

   -- To make first letter capital in name
  select * from tblCustomer_2  
  select TRIM(full_name) from tblCustomer_2

  

 CREATE FUNCTION fnCapName (@cn nvarchar(100))
  returns nvarchar(100)
  as
  begin
    set @cn=LOWER(trim(@cn))
	return upper(left(@cn,1)) + substring(@cn,2,len(trim(@cn)))
  end


  select dbo.fnCapName(full_name) from tblCustomer_2


  --select fnCapName(full_name) from tblCustomer_2

--   CREATE FUNCTION dbo.InitCap (@s NVARCHAR(4000))
--RETURNS NVARCHAR(4000)
--AS
--BEGIN
--    SET @s = LOWER(LTRIM(RTRIM(@s)));
--    RETURN UPPER(LEFT(@s, 1)) + SUBSTRING(@s, 2, LEN(@s));
--END;


--SELECT dbo.InitCap(Name) FROM Employees;



--	 WITH trimmed AS (
--    SELECT Id, LTRIM(RTRIM(Name)) AS n
--    FROM Employees
--),
--split AS (
--    SELECT Id,
--           CASE WHEN CHARINDEX(' ', n) > 0
--                THEN LEFT(n, CHARINDEX(' ', n) - 1)
--                ELSE n END AS fn,
--           CASE WHEN CHARINDEX(' ', n) > 0
--                THEN LTRIM(SUBSTRING(n, CHARINDEX(' ', n) + 1, LEN(n)))
--           END AS ln
--    FROM trimmed
--)
--UPDATE e
--SET e.FirstName = UPPER(LEFT(s.fn, 1)) + LOWER(SUBSTRING(s.fn, 2, LEN(s.fn))),
--    e.LastName  = UPPER(LEFT(s.ln, 1)) + LOWER(SUBSTRING(s.ln, 2, LEN(s.ln)))
--FROM Employees e
--JOIN split s ON s.Id = e.Id;



--SQLServer
select SUBSTRING('SQLServer',4,LEN('SQLServer')) 
--'EMP-2024-0087'
select SUBSTRING('EMP-2024-0087',5,4)
--AB123XYZ
select SUBSTRING('AB123XYZ',3,3)
--Given 'priya@example.com', return 'example.com'. Use CHARINDEX('@', ...) for the start position.
 select CHARINDEX('@','priya@example.com')
 select SUBSTRING('priya@example.com',CHARINDEX('@','priya@example.com')+1,LEN('priya@example.com'))
 --Given '9876543210', return 'XXXXXX3210'. Use SUBSTRING for the last 4 digits and REPLICATE for the masked part.
 select REPLICATE('x',6)+SUBSTRING('9876543210',7,LEN(9876543210))


 --Reverse key word

 select TRIM(REVERSE(full_name)) from tblCustomer_2

 SELECT * FROM tblCustomer_2

 INSERT INTO tblCustomer_2 VALUES(11,'kml dara aaa','kmlaaa@gmail.com','West borough','2016-3-4',34,'123-3456-7890')
 INSERT INTO tblCustomer_2 VALUES(12,'qqq vvv fff','qml@gmail.com','Minnosota','2016-2-1',24,'132-1462-0890')




















