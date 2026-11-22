--Practice  22-Nov-2026

select * from [dbo].[Customers]

--**1. Inspect the data**
--Select all rows and count how many there are.

select count(*) from [dbo].[customers]

--**2. Find missing names**
--Return every row where `full_name` is `NULL`.

select * from [dbo].[customers] 
where full_name is null

--**3. Remove extra spaces**
--Show `customer_id` and `full_name` with leading and trailing spaces removed.

select customer_id, TRIM(full_name) from [dbo].[customers]

--**4. Standardize capitalization**
--Show `city` in uppercase with spaces removed.

select UPPER(trim(city)) from [dbo].[customers]


--**5. Find duplicate records**
--Show each `customer_id` that appears more than once, along with how many times.

select customer_id,COUNT(customer_id) from  [dbo].[customers]
group by customer_id
having COUNT(customer_id)>1

--**6. Remove duplicates**
--Delete the duplicate rows so only one row remains for each `customer_id`.
--*Hint: use a CTE with `ROW_NUMBER()`. A CTE can be the target of a `DELETE`.*

with cte1 as (
               select *, ROW_NUMBER() over(partition by customer_id order by customer_id)as rm
			   from [dbo].[customers]
			   )
select * from cte1


--**7. Convert empty strings to NULL**
--Show `phone`, replacing empty strings with `NULL`.
--*Hint: `NULLIF(phone, '')`*

select customer_id, nullif(phone,'') from [dbo].[customers]

update [dbo].[customers] set phone=NULL where phone =''

select * from [dbo].[customers]


--**8. Replace missing values with a default**
--Show `city`, replacing `NULL` with `'Unknown'`.
--*Hint: `COALESCE` or `ISNULL`*

update [dbo].[customers] set city='unknown'
where city is null

select customer_id, COALESCE(city,'unknown') from [dbo].[customers]


--**9. Find invalid ages**
--Return rows where `age` is negative or greater than 120.

select * from [dbo].[customers]
select * from customers where age > 0 and age <120


insert into [dbo].[customers] (customer_id, full_name, email, city, signup_date, age, phone) VALUES
(8, '  smilice amith ', 'smile@example.com', 'Dallas', '2024-01-15', 135,   ' '),
(9, '  Ticce throat ', 'tithroat@example.com', 'Bentonville', '2024-01-15', -6,   '555-1234')

select 
      case 
	   when age Between 0 and 120  then age
     --         when  age < 0 then  'NA'
			  --when age > 120 then 'NA'
			  else 
			   000
      end as age

from [dbo].[customers]


--**10. Find invalid emails**
--Return rows where `email` is `NULL` or does not contain `@` followed later by `.`.
--*Hint: `LIKE '%@%.%'`*

select * from customers 
where email NOT LIKE '%@%.%'
      or email is null

       
--	*11. Find rows with placeholder values**
--Return rows where `phone` is `'N/A'`, `''`, or `NULL`.

select * from customers
where phone in ('N/A', ' ') or phone is null


--**12. Fill missing ages with the average**
--Show `customer_id` and `age`, replacing `NULL` or invalid ages (below 0 or above 120) with the average of the valid ages.
--*Hint: In SQL Server, `AVG` on an `INT` column returns an integer, so cast to `DECIMAL` first.*

-- 1) fins avg 
--2) fill null , invlaid values with avg


		update customers set age=(
select avg(age) as avgagecolumn  from customers
where age is not null
        and age between 0 and 120) 
		where age is null 
		     or age < 0  or age >120


--**13. Check date format**
--Return rows where `signup_date` is not in `YYYY-MM-DD` format.
--*Hint: `NOT LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'`*


select * from customers 
where signup_date NOT LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'

--**14. Build a cleaned table (combined challenge)**
--Create a new table called `customers_clean` that:
--- Removes exact duplicates
--- Trims names and lowercases emails
--- Uppercases the city name and replaces `NULL` cities with `'Unknown'`
--- Sets invalid ages to `NULL`
--- Replaces empty or `'N/A'` phone numbers with `NULL`
--- Keeps only rows with a valid-looking email

--*Hint: `SELECT DISTINCT ... INTO customers_clean FROM customers WHERE ...`*

select * from customers

select * from customers_clean

insert into customers_clean
      select 
	  customer_id, 
	   TRIM(full_name),
	   LOWER(email),
	  COALESCE(UPPER(city),'Unknown'),
	  signup_date,
	   case when age <0 then Null 
	         when age >120 then Null
			 else
			 age
		end,
		NULLIF(NULLIF(phone,' '),'N/A'),
		ROW_NUMBER() over (partition by customer_id order by (SELECT NULL)) as rm

	  from customers 

	  where email like '%@%.%' 
	  

	  --WHERE rm=1
	  --group by customer_id HAVING RM = 1
	  --ROW_NUMBER() over (partition by customer_id order by (SELECT NULL)) as rm,
	  drop  table customers_clean
	  select * from customers_clean





--	  insert into customer_clean


	  with cte1 as
	  ( select 
	  customer_id as customer_id,
	   TRIM(full_name) as full_name,
	   LOWER(email) as email,
	  COALESCE(UPPER(city),'Unknown') as city,
	  signup_date as signup_date,
	   case when age <0 then Null 
	         when age >120 then Null
			 else
			 age
		end as age,
		NULLIF(NULLIF(phone,' '),'N/A') as phone,
		ROW_NUMBER() over (partition by customer_id order by (SELECT NULL)) as rm

	  from customers 

	  where email like '%@%.%' ) 
	  
	  select customer_id, full_name, email, city, signup_date, age, phone
      INTO customer_clean
	 from cte1
	  where rm=1


	  select * from customer_clean



