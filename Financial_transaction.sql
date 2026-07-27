/*
============================================================
Project 	: Financial Transaction Data Cleaning
Author 		: MD. OSMAN GONI
Database	: MySQL
Purpose		: Clean dirty financial transaction data for reporting and Power BI dashboard

Workflow:
---------
1. Import Data 
2. Initial Audit
3. Text Cleaning
4. Date Cleaning
5. Numeric Cleaning
6. Business Rule Validation
7. Duplicate Removal
8. Data Type Conversion
9. Create Final Clean Table
10. Exploratory Data Analysis ( EDA )
11. Power BI Dashboard
============================================================
*/

/*
==========================================================
 DATA IMPORT
==========================================================
*/

/*----------------------------------------------------------
 Create Database
-----------------------------------------------------------*/

/*
============================================================
Project 	: Financial Transaction Data Cleaning
Author 		: MD OSMAN GONI
Database 	: MySQL

Description:
------------
This project demonstrates a complete end-to-end SQL
Data Cleaning process on a dirty financial transaction dataset

Objectives:
----------
1. Import Raw Data
2. Audit Dataset
3. Clean Text 
4. Clean Dates
5. Clean Numeric Columns
6. Validate Business Rules
7. Remove Duplicates
8. Convert Data Types
9. Create Final Clean Table
10. Perform EDA
============================================================
*/

/*==========================================================
DATA IMPORT
==========================================================*/

/*----------------------------------------------------------
Create Database
Purpose :
Create a dedicated database for this project.
----------------------------------------------------------*/

-- Remove old database (optional)
DROP DATABASE IF EXISTS Financial_transaction_data;

-- Create new database
CREATE DATABASE Financial_transaction_data;

-- Use database
USE Financial_transaction_data;

/*----------------------------------------------------------
Create Raw Table

Purpose :
Create a raw table to store the original CSV data.

Note :
No cleaning will be performed in this table.
It will always remain unchanged.
----------------------------------------------------------*/
-- DROP TABLE financial_transaction_raw;

CREATE TABLE Financial_transaction_raw
(
    Transaction_ID VARCHAR(20),
    Transaction_Date VARCHAR(30),
    Customer_ID VARCHAR(20),
    Product_Name VARCHAR(100),
    Quantity VARCHAR(20),
    Price VARCHAR(30),
    Payment_Method VARCHAR(50),
    Transaction_Status VARCHAR(50)
);

/*----------------------------------------------------------
Check Secure File Location

Purpose :
Check MySQL secure_file_priv path before importing
CSV file.
----------------------------------------------------------*/

SHOW VARIABLES LIKE 'secure_file_priv';

/*
----------------------------------------------------------
Import CSV File

Purpose :
Load raw transaction data from CSV into
Financial_transaction_raw table.
----------------------------------------------------------
*/

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/All Excel Practice Files CSV/Financial_transaction/dirty_financial_transactions.csv'

INTO TABLE Financial_transaction_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

/*----------------------------------------------------------
Preview Imported Data

Purpose :
Verify that the CSV data has been imported successfully.
----------------------------------------------------------*/

SELECT *
FROM Financial_transaction_raw
LIMIT 20;

/*==========================================================
PHASE 2 : CREATE WORKING TABLE
==========================================================*/

/*----------------------------------------------------------
Create Working Table
Purpose:
Create a working copy of the raw table

Why?
The Raw table should never be modified
ALL Cleaning operations will be performed
inside the working table
----------------------------------------------------------*/
-- DROP TABLE Financial_transaction_working

CREATE TABLE Financial_transaction_working AS
SELECT *,
ROW_NUMBER()
OVER(

PARTITION BY
Transaction_ID,
Transaction_Date,
Customer_ID,
Product_Name,
Quantity,
Price,
Payment_Method,
Transaction_Status
ORDER BY Transaction_ID
) AS row_num

FROM Financial_transaction_raw;

SELECT * 
FROM financial_transaction_working;

/*==========================================================
INITIAL DATA AUDIT
==========================================================*/

/*----------------------------------------------------------
 Count Total Records

Purpose :
Check the total number of records before
starting data cleaning.

Business Question :
How many rows are available in the dataset?
----------------------------------------------------------*/

SELECT COUNT(*) AS Total_Rows
FROM financial_transaction_working;

/*----------------------------------------------------------
Review Table Structure

Purpose :
Understand the table schema,
column names,
and current data types.

Business Question :
Are all columns using the correct datatype?
----------------------------------------------------------*/

DESC financial_transaction_working;

/*----------------------------------------------------------
Preview Dataset

Purpose :
Review sample records before starting
data cleaning.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
LIMIT 20;

/*----------------------------------------------------------
Detect Duplicate Transaction IDs

Purpose:
Identity duplicate Transaction IDs

Business Rule:
Each Transaction_ID should be unique

Exoected Result:
No duplicate Transaction_ID should exist
----------------------------------------------------------*/
SELECT 
	Transaction_ID, 		-- Transaction Identifier
    COUNT(*) AS Duplicate_count 	-- Number of duplicate records
FROM financial_transaction_working
GROUP BY Transaction_ID
HAVING COUNT(*) > 1;

/*----------------------------------------------------------
Missing Value Audit

Purpose:
Count missing values in every column

Business Question:
Which columns contain missing data?

Missing Definition:
NULL
----------------------------------------------------------*/
SELECT
	COUNT(*) AS Total_Rows,
    SUM(Transaction_Date IS NULL
		OR TRIM(Transaction_ID) = '' ) AS Missing_Transaction_ID,
	SUM(Transaction_Date IS NULL
		OR TRIM(Transaction_Date ) = '') AS Missing_Transaction_Date,
	SUM(Customer_ID IS NULL
		OR TRIM(Customer_ID ) = '' ) AS Missing_Customer_ID,
	SUM(Product_Name IS NULL
		OR TRIM(Product_Name) = '') AS Missing_Product_Name,
	SUM(Quantity IS NULL
		OR TRIM(Quantity) = '' ) AS Missing_Quantity,
	SUM(Price IS NULL
		OR TRIM(Price) = '') AS Missing_Price,
	SUM(Payment_Method IS NULL
		OR TRIM(Payment_Method) = '') AS Missing_Payment_Method,
	SUM(Transaction_Status IS NULL
		OR TRIM(Transaction_Status) = '') AS Missing_Transaction_Status
FROM financial_transaction_working;
		
/*----------------------------------------------------------        
Review Missing Transaction_ID

Purpose:
Inspect rows where Transaction_ID is Missing

Business Question:
Which transactions have no Transaction_ID?
----------------------------------------------------------*/
        
/*----------------------------------------------------------
Review Missing Transaction Date

Purpose:
Inspect rows where Transaction_Date is missing.

Business Question:
Which transactions have no Transaction_Date?
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_Date IS NULL
   OR TRIM(Transaction_Date) = '';

/*----------------------------------------------------------
Review Missing Prouduct Names

Purpose:
Inspect rows where Product_Name
is missing

Business Question:
Which transactions have no Product Name?
----------------------------------------------------------*/
SELECT * 
FROM financial_transaction_working
WHERE Product_Name IS NULL
	OR TRIM(Product_Name) = '';

/*----------------------------------------------------------
Review Missing Quantity

Purpose:
Inspect rows where Quantity is missing

Business Question:
Which transactions have no Quantity?
----------------------------------------------------------*/
SELECT *
FROM financial_transaction_working
WHERE Quantity IS NULL 
	OR TRIM(Quantity) ='' ;

/*----------------------------------------------------------
Review Missing Price

Purpose:
Inspect rows where Price is Missing

Business Question:
Which transaction have no Price?
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price IS NULL 
	OR TRIM(Price) = '';

/*----------------------------------------------------------
Review Missing Payment Method

Purpose:
Inspect rows where Payment_Method is missing

Business Question:
Which transaction have no Payment_Method
----------------------------------------------------------*/
SELECT *
FROM financial_transaction_working
WHERE Payment_Method IS NULL
	OR TRIM(Payment_Method) = '';

/*----------------------------------------------------------
Review Missing Transaction_Status

Purpose:
Inspect rows where Transaction_Status is missing

Business Question:
Which transacton have no Transaction_Status
----------------------------------------------------------*/
SELECT * 
FROM financial_transaction_working
WHERE Transaction_Status IS NULL 
	 OR TRIM(Transaction_Status) ='';

/*=============================================================
MISSING VALUE HANDLING
=============================================================*/
/*----------------------------------------------------------
Handle Missing Payment Method

Purpose:
Replace missing Payment_Method values with 'Unknown'

Business Rule:
Missing Payment_Method should not remain NULL OR Blank
----------------------------------------------------------*/
/*----------------------------------------------------------
Business Rule:
Payment_Method could not be recovered.
Instead of deleting the record,
Unknown is assigned
to preserve transaction history.
----------------------------------------------------------*/


UPDATE financial_transaction_working
SET Payment_Method = 'Unknown'
WHERE Payment_Method IS NULL
	OR TRIM(Payment_Method) = '';





/*----------------------------------------------------------
Check Validate Payment_Method 

Purpose:
Verify that no missing Payment_Method values remain after the update
----------------------------------------------------------*/
SELECT *
FROM financial_transaction_working
WHERE Payment_Method IS NULL
	OR TRIM(Payment_Method) = '';


/*----------------------------------------------------------
Handle Missing Transaction_Status

Purpose:
Replace missing Transaction_Status with 'Unknown'

Business Rule:
Every transaction should have a status
----------------------------------------------------------*/

/*----------------------------------------------------------
Business Rule:
Payment_Method could not be recovered.
Instead of deleting the record,
Unknown is assigned
to preserve transaction history.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Status = 'Unknown'
WHERE Transaction_Status IS NULL
	OR TRIM(Transaction_Status) = '';
    

    

/*----------------------------------------------------------
Check Validate Transaction_Status

Purpose:
Verify that no missing Transaction_Status values remain
----------------------------------------------------------*/
SELECT *
FROM financial_transaction_working
WHERE Transaction_Status IS NULL
	OR TRIM(Transaction_Status) = '';

/*----------------------------------------------------------
Handle Missing Product_Name

Purpose:
Replace missing Product_Name with 'Unknown'

Business Rule:
Every transaction should contain a product name
----------------------------------------------------------*/

/*----------------------------------------------------------
Business Rule:
Payment_Method could not be recovered.
Instead of deleting the record,
Unknown is assigned
to preserve transaction history.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name = 'Unknown'
WHERE Product_Name IS NULL
	OR TRIM(Product_Name) = '';


/*----------------------------------------------------------
Check Validate Product_Name

Purpose:
Verify that no missing Product_Name
values remain.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Product_Name IS NULL
   OR TRIM(Product_Name) = '';






/*=============================================================
Remove Leading & Trailing Spaces
=============================================================*/


/*=============================================================
TEXT CLEANING
=============================================================*/

/*----------------------------------------------------------
Remove Leading & Trailing Spaces

Purpose:
Remove unnecessary spaces from the beginning
and end of text values.

Business Rule:
Text values should not contain leading
or trailing spaces.

Example:
'   Laptop   ' → 'Laptop'
' Cash '      → 'Cash'
----------------------------------------------------------*/

/*----------------------------------------------------------
Clean Transaction_ID:
Trim Transaction_ID

Purpose:
Remove accidental leading/trailing spaces
from Transaction_ID.

Business Rule:
Transaction_ID values must remain unchanged
except for unnecessary spaces.
----------------------------------------------------------*/
UPDATE financial_transaction_working
SET Transaction_ID = TRIM(Transaction_ID);


/*----------------------------------------------------------
Check Validate Transaction_ID

Purpose:
Verify Transaction_ID values after trimming.
----------------------------------------------------------*/
SELECT * 
FROM financial_transaction_working
ORDER BY Transaction_ID;

/*----------------------------------------------------------
Clean Transaction_Date
TRIM Transaction_Date

Purpose:
Remove leading and trailing spaces from
Transaction_Date before date conversion.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Date = TRIM(Transaction_Date);

/*----------------------------------------------------------
Check Validate Transaction_Date

Purpose:
Verify Transaction_Date values after trimming.
----------------------------------------------------------*/
SELECT * 
FROM financial_transaction_working
ORDER BY Transaction_Date;

/*----------------------------------------------------------
Trim Customer_ID

Purpose:
Remove accidental leading/trailing spaces
from Customer_ID.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Customer_ID = TRIM(Customer_ID);

/*----------------------------------------------------------
Trim Product_Name
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name = TRIM(Product_Name);


/*----------------------------------------------------------
Clean Quantity
Trim Quantity

Purpose:
Remove leading and trailing spaces from
Quantity before numeric conversion.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Quantity = TRIM(Quantity);

/*----------------------------------------------------------
Check Validate Quantity

Purpose:
Verify Quantity values after trimming.
----------------------------------------------------------*/

SELECT DISTINCT Quantity
FROM financial_transaction_working
ORDER BY Quantity;

/*----------------------------------------------------------
Clean Price
Trim Price

Purpose:
Remove leading and trailing spaces from
Price before numeric conversion.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Price = TRIM(Price);

/*----------------------------------------------------------
Check Validate Price

Purpose:
Verify Price values after trimming.
----------------------------------------------------------*/

SELECT DISTINCT Price
FROM financial_transaction_working
ORDER BY Price;

/*----------------------------------------------------------
Trim Payment_Method
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method = TRIM(Payment_Method);

/*----------------------------------------------------------
Trim Transaction_Status
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Status = TRIM(Transaction_Status);



/*=============================================================
Remove Multiple Spaces
=============================================================*/


/*----------------------------------------------------------
Purpose:
Remove multiple consecutive spaces inside text values.

Business Rule:
Text columns should contain only a single space
between words.

Example:

Before:
Coffee      Machine

After:
Coffee Machine

Before:
Credit      Card

After:
Credit Card
----------------------------------------------------------*/


/*----------------------------------------------------------
Clean Transaction_ID:
Trim Transaction_ID

Purpose:
Remove accidental leading/trailing spaces
from Transaction_ID.

Business Rule:
Transaction_ID values must remain unchanged
except for unnecessary spaces.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_ID = 
REGEXP_REPLACE(
	Transaction_ID,
    '[[:space:]]+',
    ' '
);




/*----------------------------------------------------------
Remove Multiple Spaces from Transaction_ID

Purpose:
Replace multiple consecutive spaces with
a single space.

Example:
TR    1001  →  TR 1001
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_ID =
REGEXP_REPLACE(
    Transaction_ID,
    '[[:space:]]+',
    ' '
);

/*----------------------------------------------------------
Check Validate Transaction_ID

Purpose:
Verify Transaction_ID after removing
multiple spaces.
----------------------------------------------------------*/

SELECT DISTINCT Transaction_ID
FROM financial_transaction_working
ORDER BY Transaction_ID;

/*----------------------------------------------------------
Remove Multiple Spaces from Customer_ID

Purpose:
Replace multiple consecutive spaces with
a single space.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Customer_ID =
REGEXP_REPLACE(
    Customer_ID,
    '[[:space:]]+',
    ' '
);

/*----------------------------------------------------------
Check Validate Customer_ID

Purpose:
Verify Customer_ID after removing
multiple spaces.
----------------------------------------------------------*/

SELECT DISTINCT Customer_ID
FROM financial_transaction_working
ORDER BY Customer_ID;

/*----------------------------------------------------------
Remove Multiple Spaces from Product_Name

Purpose:
Replace multiple consecutive spaces with
a single space.

Example:
Coffee      Machine

↓

Coffee Machine
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name =
REGEXP_REPLACE(
    Product_Name,
    '[[:space:]]+',
    ' '
);


/*----------------------------------------------------------
Check Validate Product_Name

Purpose:
Verify Product_Name after removing
multiple spaces.
----------------------------------------------------------*/

SELECT DISTINCT Product_Name
FROM financial_transaction_working
ORDER BY Product_Name;


/*----------------------------------------------------------
Remove Multiple Spaces from Payment_Method

Purpose:
Replace multiple consecutive spaces with
a single space.

Example:
Credit      Card

↓

Credit Card
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method =
REGEXP_REPLACE(
    Payment_Method,
    '[[:space:]]+',
    ' '
);

/*----------------------------------------------------------
Check Validate Payment_Method

Purpose:
Verify Payment_Method after removing
multiple spaces.
----------------------------------------------------------*/

SELECT DISTINCT Payment_Method
FROM financial_transaction_working
ORDER BY Payment_Method;

/*----------------------------------------------------------
Remove Multiple Spaces from Transaction_Status

Purpose:
Replace multiple consecutive spaces with
a single space.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Status =
REGEXP_REPLACE(
    Transaction_Status,
    '[[:space:]]+',
    ' '
);

/*----------------------------------------------------------
Check Validate Transaction_Status

Purpose:
Verify Transaction_Status after removing
multiple spaces.
----------------------------------------------------------*/

SELECT DISTINCT Transaction_Status
FROM financial_transaction_working
ORDER BY Transaction_Status;








/*=============================================================
STANDARDIZE PRODUCT NAME
=============================================================*/

/*----------------------------------------------------------
Review Product Name Variations

Purpose:
Review all unique Product_Name values before
standardization.

Business Question:
Are there multiple spellings of the same product?

Expected Result:
Different variations of the same product
should be identified.
----------------------------------------------------------*/

SELECT DISTINCT Product_Name
FROM financial_transaction_working
ORDER BY Product_Name;

/*----------------------------------------------------------
Standardize Coffee Machine

Purpose:
Convert all incomplete Coffee Machine values
into one standard value.

Business Rule:
Every Coffee Machine product should be stored
as 'Coffee Machine'.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name = 'Coffee Machine'
WHERE Product_Name IN
(
'C',
'Co',
'Cof',
'Coff',
'Coffe',
'Coffee',
'Coffee M',
'Coffee Ma',
'Coffee Mac',
'Coffee Mach',
'Coffee Machi',
'Coffee Machin',
'Coffee Machine'
);

SELECT DISTINCT Product_Name
FROM financial_transaction_working
ORDER BY Product_Name;


/*----------------------------------------------------------
Standardize Headphones
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name = 'Headphones'
WHERE Product_Name IN
(
'H',
'He',
'Hea',
'Head',
'Headp',
'Headph',
'Headpho',
'Headphon',
'Headphone',
'Headphones'
);


/*----------------------------------------------------------
Standardize Laptop
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name='Laptop'
WHERE Product_Name IN
(
'L',
'La',
'Lap',
'Lapt',
'Lapto',
'Laptop'
);


/*----------------------------------------------------------
Standardize Smartphone
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name='Smartphone'
WHERE Product_Name IN
(
'S',
'Sm',
'Sma',
'Smar',
'Smart',
'Smartp',
'Smartph',
'Smartpho',
'Smartphon',
'Smartphone'
);


/*----------------------------------------------------------
Standardize Tablet
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Product_Name='Tablet'
WHERE Product_Name IN
(
'T',
'Ta',
'Tab',
'Tabl',
'Table',
'Tablet'
);


/*----------------------------------------------------------
Check Validate Product_Name

Purpose:
Verify Product_Name values after
standardization.

Expected Result:
Only standard product names should remain.
----------------------------------------------------------*/

SELECT DISTINCT Product_Name
FROM financial_transaction_working
ORDER BY Product_Name;




/*=============================================================
 STANDARDIZE PAYMENT METHOD
=============================================================*/

/*----------------------------------------------------------
Review Payment Method Variations

Purpose:
Review all unique Payment_Method values
before standardization.
----------------------------------------------------------*/

SELECT DISTINCT Payment_Method
FROM financial_transaction_working
ORDER BY Payment_Method;


/*----------------------------------------------------------
Convert Payment_Method to Lowercase

Purpose:
Convert all values into lowercase to simplify
standardization.

Example:
Cash
cash
CASH

↓

cash
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method = LOWER(Payment_Method);

SELECT DISTINCT Payment_Method
FROM financial_transaction_working
ORDER BY Payment_Method;

/*----------------------------------------------------------
Standardize Cash
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method='Cash'
WHERE Payment_Method='cash';


/*----------------------------------------------------------
Standardize Credit Card
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method='Credit Card'
WHERE Payment_Method IN
(
'credit card',
'creditcard'
);


/*----------------------------------------------------------
Standardize PayPal
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Payment_Method='PayPal'
WHERE Payment_Method IN
(
'paypal',
'pay pal'
);

/*----------------------------------------------------------
Check Validate Payment_Method
----------------------------------------------------------*/

SELECT DISTINCT Payment_Method
FROM financial_transaction_working
ORDER BY Payment_Method;







/*=============================================================
STEP 5.5 : STANDARDIZE TRANSACTION STATUS
=============================================================*/

/*----------------------------------------------------------
Review Transaction Status Values
----------------------------------------------------------*/

SELECT DISTINCT Transaction_Status
FROM financial_transaction_working
ORDER BY Transaction_Status;



/*----------------------------------------------------------
Standardize Completed Status
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Status='Completed'
WHERE Transaction_Status IN
(
'complete',
'completed'
);


UPDATE financial_transaction_working
SET Transaction_Status='Pending'
WHERE Transaction_Status='pending';


UPDATE financial_transaction_working
SET Transaction_Status='Cancelled'
WHERE Transaction_Status IN
(
'cancel',
'cancelled'
);


/*----------------------------------------------------------
Check final Validate Transaction_Status

Purpose:
Verify all Transaction_Status values are
properly standardized.

Expected Result:
Only standard status values should exist.
----------------------------------------------------------*/

SELECT DISTINCT Transaction_Status
FROM financial_transaction_working
ORDER BY Transaction_Status;








/*=============================================================
STEP 5.6 : FINAL TEXT VALIDATION
=============================================================*/





/*================================
Review Final Product Names
================================*/

/*----------------------------------------------------------
Validate Product_Name

Purpose:
Verify that Product_Name contains only
standardized values after cleaning.

Expected Result:
Only valid product names should exist.
----------------------------------------------------------*/

SELECT DISTINCT Product_Name
FROM financial_transaction_working
ORDER BY Product_Name;



/*================================
Review Final Payment Method
================================*/
/*----------------------------------------------------------
Validate Payment_Method

Purpose:
Verify that Payment_Method contains only
standardized values.

Expected Result:
Cash
Credit Card
PayPal
Unknown
----------------------------------------------------------*/

SELECT DISTINCT Payment_Method
FROM financial_transaction_working
ORDER BY Payment_Method;



/*================================
Review Final Transaction Status
==================================*/
/*----------------------------------------------------------
Validate Transaction_Status

Purpose:
Verify that Transaction_Status contains
only standardized values.

Expected Result:
Completed
Pending
Cancelled
Unknown
----------------------------------------------------------*/

SELECT DISTINCT Transaction_Status
FROM financial_transaction_working
ORDER BY Transaction_Status;





/*======================================================================
Check Leading / Trailing Space
======================================================================*/

/*----------------------------------------------------------
Check Remaining Leading / Training Space

Purpose:
Find rows that still contain leading or trailing spaces after TRIM()
----------------------------------------------------------*/
SELECT *
FROM financial_transaction_working
WHERE 
Transaction_ID <> TRIM(Transaction_ID)
OR Customer_ID <> TRIM(Customer_ID)
OR Product_Name <> TRIM(Product_Name)
OR Payment_Method <> TRIM(Payment_Method)
OR Transaction_Status <> TRIM(Transaction_STatus);


/*----------------------------------------------------------
Final Missing Value Validation

Purpose:
Verify missing values after text cleaning.

Business Question:
Are there any unexpected missing values
remaining?
----------------------------------------------------------*/

SELECT
COUNT(*) AS Total_Rows,

SUM(Transaction_ID IS NULL OR TRIM(Transaction_ID)='') AS Missing_Transaction_ID,
SUM(Transaction_Date IS NULL OR TRIM(Transaction_Date)='') AS Missing_Transaction_Date,
SUM(Customer_ID IS NULL OR TRIM(Customer_ID)='') AS Missing_Customer_ID,
SUM(Product_Name IS NULL OR TRIM(Product_Name)='') AS Missing_Product_Name,
SUM(Quantity IS NULL OR TRIM(Quantity)='') AS Missing_Quantity,
SUM(Price IS NULL OR TRIM(Price)='') AS Missing_Price,
SUM(Payment_Method IS NULL OR TRIM(Payment_Method)='') AS Missing_Payment_Method,
SUM(Transaction_Status IS NULL OR TRIM(Transaction_Status)='') AS Missing_Transaction_Status
FROM financial_transaction_working;





/*=============================================================
DATE CLEANING
=============================================================*/

/*==================================
Date Profiling
===================================*/

/*----------------------------------------------------------
Date Profiling

Purpose:
Identify every type of value stored inside
Transaction_Date before cleaning.

Business Question:
What types of date values exist?

Expected Result:
NULL
Blank
MM/DD/YYYY
YYYY-MM-DD
Other
----------------------------------------------------------*/

SELECT
    CASE
        -- Missing Value
        WHEN Transaction_Date IS NULL
        THEN 'NULL'

        -- Blank Value
        WHEN TRIM(Transaction_Date) = ''
        THEN 'Blank'

        -- Slash Date Format
        WHEN Transaction_Date REGEXP '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$'
        THEN 'MM/DD/YYYY'

        -- Dash Date Format
        WHEN Transaction_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN 'YYYY-MM-DD'

        -- Unexpected Values
        ELSE 'Other'

    END AS Date_Type,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Date_Type
ORDER BY Date_Type;


/*----------------------------------------------------------
Remove Blank Dates

Purpose:
Convert blank Transaction_Date values into NULL.

Business Rule:
Blank values should never remain inside
the dataset.

Expected Result:
No blank Transaction_Date should exist.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Date = NULL
WHERE TRIM(Transaction_Date) = '';


/*----------------------------------------------------------
Validate Blank Date Cleaning

Purpose:
Verify that all blank dates have been
converted into NULL.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE TRIM(Transaction_Date) = '';


/*----------------------------------------------------------
Detect Invalid Dates

Purpose:
Find dates that cannot be converted into
a valid DATE datatype.

Business Rule:
Only valid dates should be converted.

Expected Result:
Shows invalid date values.
----------------------------------------------------------*/

SELECT
    Transaction_Date,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
WHERE Transaction_Date IS NOT NULL
AND
STR_TO_DATE(Transaction_Date,'%m/%d/%Y') IS NULL
AND
STR_TO_DATE(Transaction_Date,'%Y-%m-%d') IS NULL
GROUP BY Transaction_Date
ORDER BY Transaction_Date;

/*----------------------------------------------------------
Investigate Invalid Dates

Purpose:
Review rows containing impossible dates.

Business Question:
Which records contain invalid dates?

Expected Result:
Displays rows with invalid dates.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_Date IN
(
'2023-13-01',
'2025-02-30'
);


/*----------------------------------------------------------
STEP 6.5 : Handle Invalid Dates

Purpose:
Replace impossible dates with NULL.

Business Rule:
Invalid dates should never be stored.

Expected Result:
Invalid dates become NULL.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Transaction_Date = NULL
WHERE Transaction_Date IN
(
'2023-13-01',
'2025-02-30'
);


/*----------------------------------------------------------
Validate Invalid Date Cleaning

Purpose:
Verify that impossible dates have been
removed successfully.
----------------------------------------------------------*/

SELECT
Transaction_Date,
COUNT(*) AS Total_Rows
FROM financial_transaction_working
WHERE Transaction_Date IN
(
'2023-13-01',
'2025-02-30'
)
GROUP BY Transaction_Date;


/*----------------------------------------------------------
Populate Clean DATE Column

Purpose:
Convert valid text dates into DATE datatype.

Business Rule:
Blank → NULL
NULL → NULL
MM/DD/YYYY → Convert to DATE
YYYY-MM-DD → Convert to DATE

Expected Result:
Only valid dates are stored inside
Clean_Transaction_Date.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Clean_Transaction_Date =
CASE
    -- Rule 1 : NULL
    WHEN Transaction_Date IS NULL
    THEN NULL
    -- Rule 2 : Blank
    WHEN TRIM(Transaction_Date) = ''
    THEN NULL
    -- Rule 3 : MM/DD/YYYY
    WHEN Transaction_Date
         REGEXP '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$'

    THEN STR_TO_DATE(Transaction_Date,'%m/%d/%Y')
    -- Rule 4 : YYYY-MM-DD
    WHEN Transaction_Date
         REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'

    THEN STR_TO_DATE(Transaction_Date,'%Y-%m-%d')
    -- Rule 5 : Others
    ELSE NULL
END;

/*----------------------------------------------------------
Validate Converted Dates

Purpose:
Compare the original Transaction_Date
with the cleaned DATE column.

Business Question:
Were the dates converted correctly?

Expected Result:
Original text date and converted DATE
should match for valid records.
----------------------------------------------------------*/

SELECT
Transaction_Date,
Clean_Transaction_Date
FROM financial_transaction_working
LIMIT 30;


/*----------------------------------------------------------
Validate Conversion Summary

Purpose:
Count successfully converted dates.

Business Question:
How many dates were converted?

Expected Result:
Valid_Dates should contain all valid
converted dates.
----------------------------------------------------------*/

SELECT
COUNT(*) AS Total_Rows,
COUNT(Clean_Transaction_Date) AS Valid_Dates,
SUM(Clean_Transaction_Date IS NULL) AS Null_Dates
FROM financial_transaction_working;

/*----------------------------------------------------------
Validate Date Range

Purpose:
Review the earliest and latest transaction
dates after cleaning.

Business Question:
What is the minimum and maximum
transaction date?

Expected Result:
Displays valid date range.
----------------------------------------------------------*/

SELECT
MIN(Clean_Transaction_Date) AS Min_Date,
MAX(Clean_Transaction_Date) AS Max_Date
FROM financial_transaction_working;

/*----------------------------------------------------------
Final Date Validation

Purpose:
Verify that no non-null transaction date
failed conversion.

Business Rule:
Every remaining valid Transaction_Date
should have a corresponding
Clean_Transaction_Date.

Expected Result:
Zero rows should be returned.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_Date IS NOT NULL
AND Clean_Transaction_Date IS NULL;

SELECT
Transaction_Date,
Clean_Transaction_Date
FROM financial_transaction_working
LIMIT 20;


SELECT * 
FROM financial_transaction_working;


/*
NUMERIC CLEANING

Numeric Profiling
Handle Missing Quantity
Handle Missing Price
Detect Invalid Quantity
Detect Invalid Price
Review Negative Quantity
Review Negative Price
Create Clean Numeric Columns
Populate Clean Columns
Final Numeric Validation
*/

/*=============================================================
NUMERIC CLEANING
=============================================================*/

/*----------------------------------------------------------
Numeric Profiling

Purpose:
Profile Quantity and Price columns before
performing numeric cleaning.

Business Question:
How many values are NULL, Blank and
Non-Blank?

Expected Result:
Shows data quality summary for
Quantity and Price.
----------------------------------------------------------*/

SELECT
COUNT(*) AS Total_Rows,
SUM(Quantity IS NULL) AS Null_Quantity,
SUM(TRIM(Quantity)='') AS Blank_Quantity,
SUM(Quantity IS NOT NULL
AND TRIM(Quantity)<>'') AS NonBlank_Quantity,
SUM(Price IS NULL) AS Null_Price,
SUM(TRIM(Price)='') AS Blank_Price,
SUM(Price IS NOT NULL
AND TRIM(Price)<>'') AS NonBlank_Price
FROM financial_transaction_working;


/*----------------------------------------------------------
Review Missing Quantity

Purpose:
Inspect rows where Quantity is missing.

Business Question:
Which transactions have no Quantity?

Expected Result:
Displays rows with NULL or Blank Quantity.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Quantity IS NULL
OR TRIM(Quantity)='';



/*----------------------------------------------------------
Review Missing Price

Purpose:
Inspect rows where Price is missing.

Business Question:
Which transactions have no Price?

Expected Result:
Displays rows with NULL or Blank Price.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price IS NULL
OR TRIM(Price)='';



/*----------------------------------------------------------
Missing Value Pattern Analysis

Purpose:
Check whether Quantity and Price are
missing together or separately.

Business Question:
Are Quantity and Price missing in the
same transaction?

Expected Result:
Shows missing value combinations.
----------------------------------------------------------*/

SELECT
COUNT(*) AS Total_Rows,
SUM(TRIM(Quantity)='' AND TRIM(Price)='') AS Both_Blank,
SUM(TRIM(Quantity)='' AND TRIM(Price)<>'') AS Only_Quantity_Blank,
SUM(TRIM(Quantity)<>'' AND TRIM(Price)='') AS Only_Price_Blank
FROM financial_transaction_working;


/*=============================================================
Investigate Missing Quantity
=============================================================*/

/*----------------------------------------------------------
Review Rows with Blank Quantity

Purpose:
Inspect transactions where Quantity is blank.

Business Question:
Which transactions have missing Quantity?

Expected Result:
Displays all rows with blank Quantity.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE TRIM(Quantity) = '';


/*=============================================================
Investigate Missing Price
=============================================================*/

/*----------------------------------------------------------
Review Rows with Blank Price

Purpose:
Inspect transactions where Price is blank.

Business Question:
Which transactions have missing Price?

Expected Result:
Displays all rows with blank Price.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE TRIM(Price) = '';


/*=============================================================
Investigate Rows Missing Both
=============================================================*/

/*----------------------------------------------------------
Review Transactions Missing Both
Quantity and Price.

Purpose:
Inspect rows where both Quantity and
Price are blank.

Business Question:
Which transactions are missing both
important numeric values?

Expected Result:
Displays rows with both Quantity and
Price blank.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE TRIM(Quantity) = ''
AND TRIM(Price) = '';







/*=============================================================
Handle Blank Numeric Values
=============================================================*/





/*----------------------------------------------------------
Convert Blank Quantity to NULL

Purpose:
Replace blank Quantity values with NULL.

Business Rule:
Blank numeric values should always be
stored as NULL.

Expected Result:
No blank Quantity values remain.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Quantity = NULL
WHERE TRIM(Quantity) = '';



/*----------------------------------------------------------
Convert Blank Price to NULL

Purpose:
Replace blank Price values with NULL.

Business Rule:
Blank numeric values should always be
stored as NULL.

Expected Result:
No blank Price values remain.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Price = NULL
WHERE TRIM(Price) = '';



/*=============================================================
Validate Blank Cleaning
=============================================================*/

/*----------------------------------------------------------
Validate Blank Quantity & Price Cleaning

Purpose:
Verify that no blank Quantity or Price
values remain.

Business Question:
Were blank values successfully converted
into NULL?

Expected Result:
Returns zero rows.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE TRIM(Quantity) = ''
OR TRIM(Price) = '';


/*=============================================================
Numeric Data Profiling
=============================================================*/



/*----------------------------------------------------------
Price Profiling

Purpose:
Classify Price values.

Business Question:
How many Price values are NULL,
Numeric and Invalid?

Expected Result:
NULL
Numeric
Invalid
----------------------------------------------------------*/

SELECT
CASE
WHEN Price IS NULL
THEN 'NULL'
WHEN Price REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
THEN 'Numeric'

ELSE 'Invalid'
END AS Price_Type,
COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Price_Type
ORDER BY Price_Type;


/*----------------------------------------------------------
Investigate Invalid Price Values

Purpose:
Review all non-numeric Price values before cleaning.

Business Question:
Which Price values are invalid?

Expected Result:
Displays every invalid Price value with frequency.
----------------------------------------------------------*/

SELECT
    Price,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
WHERE Price IS NOT NULL
AND TRIM(Price) <> ''
AND Price NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
GROUP BY Price
ORDER BY Total_Rows DESC;


/*==========================================================
Price Pattern Profiling

Purpose:
Identify different formats stored in the Price column
before cleaning.

Business Question:
What kinds of Price values exist?

Expected Result:
NULL
Blank
Numeric
Currency ($)
Accounting Negative
Negative
Other Invalid
==========================================================*/

SELECT
    CASE
        WHEN Price IS NULL
        THEN 'NULL'

        WHEN TRIM(Price) = ''
        THEN 'Blank'

        WHEN Price REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 'Positive Numeric'

        WHEN Price REGEXP '^\\$[0-9]+(\\.[0-9]+)?$'
        THEN 'Currency ($)'

        WHEN Price REGEXP '^\\(\\$[0-9]+(\\.[0-9]+)?\\)$'
        THEN 'Accounting Negative'

        WHEN Price REGEXP '^-[0-9]+(\\.[0-9]+)?$'
        THEN 'Negative Number'

        ELSE 'Other Invalid'

    END AS Price_Type,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Price_Type
ORDER BY Total_Rows DESC;


/*----------------------------------------------------------
Review Positive Price

Purpose:
Review normal numeric prices.

Expected Result:
Displays positive prices.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price REGEXP '^[0-9]+(\\.[0-9]+)?$'
LIMIT 20;


/*----------------------------------------------------------
Review Negative Price

Purpose:
Review negative prices.

Business Question:
Are these refunds or data errors?

Expected Result:
Displays negative prices.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price REGEXP '^-[0-9]+(\\.[0-9]+)?$'
LIMIT 20;

/*----------------------------------------------------------
Review Currency Price

Purpose:
Review prices stored with "$".

Expected Result:
Displays currency formatted prices.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price REGEXP '^\\$[0-9]+(\\.[0-9]+)?$'
LIMIT 20;

/*----------------------------------------------------------
Review Accounting Negative

Purpose:
Review accounting negative values.

Expected Result:
Displays values like ($120.50)
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Price REGEXP '^\\(\\$[0-9]+(\\.[0-9]+)?\\)$'
LIMIT 20;


/*----------------------------------------------------------
Add Clean_Price Column

Purpose:
Create a new column to store cleaned numeric prices.

Business Rule:
Never overwrite the original Price column.

Expected Result:
A new Clean_Price column is added.
----------------------------------------------------------*/

ALTER TABLE financial_transaction_working
ADD COLUMN Clean_Price DECIMAL(10,2);


/*----------------------------------------------------------
Populate Clean_Price

Purpose:
Convert different Price formats into
a standard numeric value.

Business Rules:
Positive Number      -> 그대로
Negative Number      -> 그대로
$250.50              -> 250.50
($250.50)            -> -250.50
NULL / Blank         -> NULL

Expected Result:
Clean_Price contains standardized values.
----------------------------------------------------------*/

UPDATE financial_transaction_working
SET Clean_Price =
CASE

    -- NULL
    WHEN Price IS NULL
    THEN NULL

    -- Blank
    WHEN TRIM(Price) = ''
    THEN NULL

    -- Positive Number
    WHEN Price REGEXP '^[0-9]+(\\.[0-9]+)?$'
    THEN CAST(Price AS DECIMAL(10,2))

    -- Negative Number
    WHEN Price REGEXP '^-[0-9]+(\\.[0-9]+)?$'
    THEN CAST(Price AS DECIMAL(10,2))

    -- Currency ($250.50)
    WHEN Price REGEXP '^\\$[0-9]+(\\.[0-9]+)?$'
    THEN CAST(REPLACE(Price,'$','') AS DECIMAL(10,2))

    -- Accounting Negative (($250.50))
    WHEN Price REGEXP '^\\(\\$[0-9]+(\\.[0-9]+)?\\)$'
    THEN
        -CAST(
            REPLACE(
                REPLACE(
                    REPLACE(Price,'(',''),
                ')',''),
            '$','')
        AS DECIMAL(10,2))

    ELSE NULL

END;


/*----------------------------------------------------------
Validate Clean_Price

Purpose:
Compare original Price with Clean_Price.

Business Question:
Was every value converted correctly?

Expected Result:
Original and cleaned values match.
----------------------------------------------------------*/

SELECT
    Price,
    Clean_Price
FROM financial_transaction_working
LIMIT 30;

/*----------------------------------------------------------
Validate Conversion Summary

Purpose:
Count successfully converted prices.

Business Question:
How many prices were converted?

Expected Result:
Shows converted and NULL values.
----------------------------------------------------------*/

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(Clean_Price) AS Valid_Prices,
    SUM(Clean_Price IS NULL) AS Null_Prices
FROM financial_transaction_working;


/*----------------------------------------------------------
Validate Price Range

Purpose:
Review the minimum and maximum cleaned price.

Business Question:
What is the price range after cleaning?

Expected Result:
Displays minimum and maximum prices.
----------------------------------------------------------*/

SELECT
    MIN(Clean_Price) AS Min_Price,
    MAX(Clean_Price) AS Max_Price
FROM financial_transaction_working;
/*----------------------------------------------------------
Original raw data was preserved.
A separate cleaned column was created
to ensure data lineage
and auditability.
----------------------------------------------------------*/



/*==================================
Quantity Profiling
===================================*/


/*----------------------------------------------------------
Quantity Profiling

Purpose:
Classify Quantity values.

Business Question:
How many Quantity values are NULL,
Numeric and Invalid?

Expected Result:
NULL
Numeric
Invalid
----------------------------------------------------------*/

SELECT
CASE
WHEN Quantity IS NULL
THEN 'NULL'
WHEN Quantity REGEXP '^-?[0-9]+$'
THEN 'Numeric'

ELSE 'Invalid'
END AS Quantity_Type,
COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Quantity_Type
ORDER BY Quantity_Type;




/*----------------------------------------------------------
Quantity Profiling

Purpose:
Identify every type of value stored inside
the Quantity column before cleaning.

Business Question:
What types of Quantity values exist?

Expected Result:
NULL
Blank
Positive Numeric
Negative Numeric
Other Invalid
----------------------------------------------------------*/

SELECT
    CASE
        -- Missing Value
        WHEN Quantity IS NULL
        THEN 'NULL'
        
        -- Blank Value
        WHEN TRIM(Quantity) = ''
        THEN 'Blank'

        -- Positive Number
        WHEN Quantity REGEXP '^[0-9]+$'
        THEN 'Positive Numeric'

        -- Negative Number
        WHEN Quantity REGEXP '^-[0-9]+$'
        THEN 'Negative Numeric'

        -- Unexpected Values
        ELSE 'Other Invalid'

    END AS Quantity_Type,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Quantity_Type
ORDER BY Quantity_Type;

/*----------------------------------------------------------
Review Missing Quantity

Purpose:
Review records where Quantity is
NULL or Blank.

Business Question:
Which transactions have missing Quantity?

Expected Result:
Displays rows with NULL or Blank Quantity.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Quantity IS NULL
   OR TRIM(Quantity) = '';

/*----------------------------------------------------------
Review Negative Quantity

Purpose:
Review transactions with negative Quantity.

Business Question:
Are negative quantities valid business
transactions or data entry errors?

Expected Result:
Displays transactions having
negative Quantity.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Quantity REGEXP '^-[0-9]+$'
LIMIT 30;


/*==========================================================
Create Clean_Quantity Column

Purpose:
Create a new column to store cleaned Quantity values
without modifying the original Quantity column.

Business Reason:
Keeping the original data unchanged ensures
traceability, auditability, and rollback capability.

Expected Result:
A new nullable integer column named Clean_Quantity.
==========================================================*/

ALTER TABLE financial_transaction_working
ADD COLUMN Clean_Quantity INT;

SELECT * FROM financial_transaction_working;
/*==========================================================
Populate Clean_Quantity

Purpose:
Convert valid numeric Quantity values into integers.

Business Rule:
- Positive Quantity → Keep
- Negative Quantity → Keep (Business review pending)
- NULL / Blank / Invalid → NULL

Expected Result:
Clean_Quantity contains only valid numeric values.
==========================================================*/

UPDATE financial_transaction_working
SET Clean_Quantity =
CASE
    WHEN Quantity REGEXP '^-?[0-9]+$'
        THEN CAST(Quantity AS SIGNED)

    ELSE NULL
END;


/*----------------------------------------------------------
Validate Clean Quantity

Purpose:
Verify that all Quantity values have been
correctly transferred to Clean_Quantity.

Expected Result:
Displays distribution of cleaned Quantity values.
----------------------------------------------------------*/

SELECT
    CASE
        WHEN Clean_Quantity IS NULL
            THEN 'NULL'

        WHEN Clean_Quantity < 0
            THEN 'Negative'

        WHEN Clean_Quantity = 0
            THEN 'Zero'

        ELSE 'Positive'

    END AS Quantity_Status,
    COUNT(*) AS Total_Rows
FROM financial_transaction_working
GROUP BY Quantity_Status;


/*----------------------------------------------------------
Validate Quantity Range

Purpose:
Review the minimum and maximum cleaned Quantity.

Business Question:
What is the Quantity range after cleaning?

Expected Result:
Displays minimum and maximum Quantity.
----------------------------------------------------------*/

SELECT
    MIN(Clean_Quantity) AS Min_Quantity,
    MAX(Clean_Quantity) AS Max_Quantity
FROM financial_transaction_working;


/*----------------------------------------------------------
Business Validation

Purpose:
Review all transactions having negative
Clean_Quantity for business confirmation.

Business Question:
Are these returns/refunds or data entry errors?

Expected Result:
Displays all transactions having
negative cleaned Quantity.
----------------------------------------------------------*/

SELECT
    Transaction_ID,
    Product_Name,
    Clean_Quantity,
    Clean_Price,
    Transaction_Status,
    Payment_Method,
    Clean_Transaction_Date

FROM financial_transaction_working
WHERE Clean_Quantity < 0
ORDER BY Clean_Transaction_Date;




/*==========================================================
Investigate High Quantity Values

Purpose:
Identify unusually large quantity values.

Reason:
Very high quantities may indicate
bulk purchases or data entry errors.

Portfolio Assumption:
Any quantity greater than or equal to 500
will be reviewed manually.

Expected Result:
Displays transactions where
Clean_Quantity >= 500.
==========================================================*/

SELECT
    Transaction_ID,
    Product_Name,
    Clean_Quantity,
    Clean_Price,
    Transaction_Status,
    Payment_Method,
    Clean_Transaction_Date
FROM financial_transaction_working
WHERE Clean_Quantity >= 500
ORDER BY Clean_Quantity DESC;



/*==========================================================
Quantity Distribution

Purpose:
Understand the distribution of cleaned Quantity.

Business Question:
How are quantities distributed?

Expected Result:
Shows frequency of each Quantity.
==========================================================*/

SELECT
    Clean_Quantity,
    COUNT(*) AS Total_Transactions
FROM financial_transaction_working
GROUP BY Clean_Quantity
ORDER BY Clean_Quantity;



/*==========================================================
Final Quantity Validation

Purpose:
Verify that Clean_Quantity contains
only valid numeric values.

Expected Result:
NULL
Negative
Positive
==========================================================*/

SELECT
CASE
WHEN Clean_Quantity IS NULL
THEN 'NULL'

WHEN Clean_Quantity < 0
THEN 'Negative'

ELSE 'Positive'

END AS Quantity_Status,
COUNT(*) AS Total
FROM financial_transaction_working
GROUP BY Quantity_Status;

/*==========================================================
Negative Value Review

Purpose:
Review negative Quantity and Price values.

Decision:
Negative values were NOT modified because
no business rule or domain requirement was provided.

Reason:
Negative values may represent refunds,
returns, cancellations, or accounting adjustments.

==========================================================*/

/*==========================================================
Quantity Cleaning Summary

Cleaning Performed
------------------
Converted blank values to NULL
Converted valid numeric values to INTEGER
Converted invalid text values to NULL
Preserved negative numeric values

Status
------
Quantity Cleaning Completed.
==========================================================*/


/*==========================================================
Final Data Quality Validation
==========================================================*/

/*----------------------------------------------------------
Final Data Quality Summary

Purpose:
Generate a final summary of data quality
after completing all cleaning activities.

Business Question:
How many missing or unknown values remain
in each critical business column?

Business Rule:
The cleaned dataset should contain
only validated and standardized values.

Expected Result:
Displays the total number of:

• Missing Transaction_ID
• Missing Customer_ID
• Unknown Product_Name
• Unknown Payment_Method
• Unknown Transaction_Status
• Missing Clean_Price
• Missing Clean_Quantity
• Missing Clean_Transaction_Date

This summary provides a final quality
assessment of the cleaned dataset.
----------------------------------------------------------*/

SELECT
    COUNT(*) AS Total_Rows,
    SUM(Transaction_ID IS NULL
        OR TRIM(Transaction_ID) = '') AS Missing_Transaction_ID,
    SUM(Customer_ID IS NULL
        OR TRIM(Customer_ID) = '') AS Missing_Customer_ID,
    SUM(Product_Name = 'Unknown') AS Unknown_Product,
    SUM(Payment_Method = 'Unknown') AS Unknown_Payment,
    SUM(Transaction_Status = 'Unknown') AS Unknown_Status,
    SUM(Clean_Price IS NULL) AS Missing_Price,
    SUM(Clean_Quantity IS NULL) AS Missing_Quantity,
    SUM(Clean_Transaction_Date IS NULL) AS Missing_Dat
FROM financial_transaction_working;


SELECT * FROM financial_transaction_working;









/*=============================================================
TRANSACTION_ID VALIDATION
=============================================================*/


/*==================================
Transaction_ID Profiling
===================================*/

/*----------------------------------------------------------
Check Missing Transaction_ID

Purpose:
Identify transactions where the
Transaction_ID is missing.

Business Question:
Does every transaction have a unique
business identifier?

Business Rule:
Every transaction must contain
a valid Transaction_ID.

Expected Result:
Returns rows having NULL or Blank
Transaction_ID values.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_ID IS NULL
   OR TRIM(Transaction_ID) = '';



/*----------------------------------------------------------
Validate Missing Transaction_ID

Purpose:
Count the total missing Transaction_ID.

Business Question:
How many transactions have missing IDs?

Expected Result:
Returns the total number of missing
Transaction_ID values.
----------------------------------------------------------*/

SELECT
COUNT(*) AS Missing_Transaction_ID
FROM financial_transaction_working
WHERE Transaction_ID IS NULL
   OR TRIM(Transaction_ID) = '';



/*----------------------------------------------------------
Detect Duplicate Transaction_ID

Purpose:
Identify duplicate transaction IDs.

Business Question:
Is each Transaction_ID unique?

Business Rule:
Every transaction should have
a unique Transaction_ID.

Expected Result:
Returns duplicated Transaction_ID values
along with their occurrence count.
----------------------------------------------------------*/

SELECT
    Transaction_ID,
    COUNT(*) AS Duplicate_Count
FROM financial_transaction_working
GROUP BY Transaction_ID
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;



/*----------------------------------------------------------
Investigate Duplicate Transaction_ID

Purpose:
Review duplicate Transaction_ID records
before making any cleaning decision.

Business Question:
Are duplicate IDs true duplicates
or multiple line items belonging to
the same transaction?

Expected Result:
Displays duplicate transaction records
for manual investigation.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_ID IN
(
SELECT Transaction_ID
FROM financial_transaction_working
GROUP BY Transaction_ID
HAVING COUNT(*) > 1
)
ORDER BY Transaction_ID;



/*----------------------------------------------------------
Validate Transaction_ID Format

Purpose:
Verify that every Transaction_ID follows
the expected business format.

Business Rule:
Transaction_ID should start with
the letter 'T' followed by digits.

Expected Result:
Returns records having
invalid Transaction_ID format.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_ID IS NOT NULL
AND Transaction_ID NOT REGEXP '^T[0-9]+$';


/*----------------------------------------------------------
Transaction_ID Validation Summary

Purpose:
Generate a summary of Transaction_ID
quality after validation.

Expected Result:
Displays Missing, Duplicate,
Invalid Format and Valid IDs.
----------------------------------------------------------*/

SELECT
COUNT(*) AS Total_Rows,
SUM(Transaction_ID IS NULL
OR TRIM(Transaction_ID)='') AS Missing_ID,
SUM(Transaction_ID REGEXP '^T[0-9]+$') AS Valid_ID,
SUM(Transaction_ID IS NOT NULL
AND Transaction_ID NOT REGEXP '^T[0-9]+$') AS Invalid_Format
FROM financial_transaction_working;



/*----------------------------------------------------------
Review Invalid Transaction IDs

Purpose:
Identify Transaction_ID values that do not
follow the expected business format.

Business Question:
Which Transaction_ID values are invalid?

Business Rule:
A valid Transaction_ID must start with
the letter 'T' followed only by digits.

Valid Examples:
T1001
T25489
T999999

Invalid Examples:
1001
TX123
T-100
T100A
ABC123

Expected Result:
Displays all distinct invalid
Transaction_ID values.
----------------------------------------------------------*/

SELECT DISTINCT
    Transaction_ID
FROM financial_transaction_working
WHERE Transaction_ID IS NOT NULL
AND TRIM(Transaction_ID) <> ''
AND Transaction_ID NOT REGEXP '^T[0-9]+$';



/*----------------------------------------------------------
Business Decision

Missing Transaction_ID values
cannot be recovered because
they uniquely identify a transaction.

Therefore,

these records are retained
and flagged for manual review
instead of generating artificial IDs.
----------------------------------------------------------*/

/*----------------------------------------------------------
Review Specific Transaction

Purpose:
Review all details of a specific transaction.

Business Question:
What information is stored for
Transaction_ID 'T1258'?

Business Rule:
Each Transaction_ID should represent
a single transaction record.

Expected Result:
Displays the complete transaction
details for Transaction_ID 'T1258'.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE Transaction_ID = 'T1258';

/*----------------------------------------------------------
Business Decision

Observation:
5018 Transaction_ID values are missing.

Analysis:
Transaction_ID is a business-generated
unique identifier and cannot be inferred
from other columns.

Decision:
Missing Transaction_ID values were
retained and flagged for manual review.
No artificial IDs were generated.

Reason:
Creating new Transaction_ID values
would compromise data integrity.
----------------------------------------------------------*/


/*----------------------------------------------------------
Business Decision

Observation:
Duplicate Transaction_ID records were
investigated manually.

Analysis:
All duplicated records contain identical
values across every business column.

Decision:
These records are classified as
true duplicate records.

Action:
Duplicate records will be removed
using the ROW_NUMBER() technique,
keeping only the first occurrence.
----------------------------------------------------------*/


/*----------------------------------------------------------
Remove Fully Duplicated Records

Purpose:
Remove duplicate records identified
using ROW_NUMBER().

Business Rule:
Keep the first occurrence of each
duplicate record.

Expected Result:
Only unique records remain.
----------------------------------------------------------*/
/*----------------------------------------------------------
Duplicate records were identified
using all business columns instead of
Transaction_ID only.
----------------------------------------------------------*/

DELETE
FROM financial_transaction_working
WHERE row_num > 1;



/*----------------------------------------------------------
Validate Duplicate Removal

Purpose:
Verify that duplicate records have
been removed successfully.

Expected Result:
Zero rows should be returned.
----------------------------------------------------------*/

SELECT *
FROM financial_transaction_working
WHERE row_num > 1;



/*----------------------------------------------------------
Remove Helper Column

Purpose:
Remove temporary helper column
used for duplicate detection.

Business Rule:
Helper columns should not exist
in the final cleaned dataset.

Expected Result:
row_num column is removed.
----------------------------------------------------------*/

ALTER TABLE financial_transaction_working
DROP COLUMN row_num;

SELECT * FROM financial_transaction_working;




/*----------------------------------------------------------
Clean Dataset Preview

Purpose:
Preview the final cleaned dataset after
all data cleaning and validation steps.

Business Question:
What does the final analysis-ready
dataset look like?

Business Rule:
Only standardized and validated columns
should be displayed for reporting and
business analysis.

Expected Result:
Displays a sample of cleaned transaction
records including:

• Transaction_ID
• Customer_ID
• Product_Name
• Clean_Quantity
• Clean_Price
• Payment_Method
• Transaction_Status
• Clean_Transaction_Date

This preview represents the final
analysis-ready dataset.
----------------------------------------------------------*/

SELECT
    Transaction_ID,
    Customer_ID,
    Product_Name,
    Clean_Quantity,
    Clean_Price,
    Payment_Method,
    Transaction_Status,
    Clean_Transaction_Date
FROM financial_transaction_working
LIMIT 20;



/*------------------------------------------------------------
Create Final Clean Dataset

Purpose:
Create a production-ready cleaned table containing only the
validated and standardized fields required for reporting
and business analysis.

Business Question:
How can we prepare a final clean dataset while preserving
the original raw and working tables?

Expected Result:
Creates a new table named financial_transaction_clean
containing cleaned transaction date, quantity, and price.
------------------------------------------------------------*/

CREATE TABLE financial_transaction_clean AS
SELECT
    Transaction_ID,
    Customer_ID,
    Product_Name,
    Clean_Quantity AS Quantity,
    Clean_Price AS Price,
    Payment_Method,
    Transaction_Status,
    Clean_Transaction_Date AS Transaction_Date
FROM financial_transaction_working;

/*------------------------------------------------------------
Validate Final Clean Dataset

Purpose:
Verify that the final cleaned table has been created
successfully and contains the expected records.

Business Question:
Was the clean dataset created correctly?

Expected Result:
Displays the total number of records in the final clean table.
------------------------------------------------------------*/

SELECT
    COUNT(*) AS Total_Rows
FROM financial_transaction_clean;


/*------------------------------------------------------------
Convert Data Types in Final Clean Table

Purpose:
Convert cleaned columns into appropriate SQL data types
to create a production-ready dataset for reporting,
analysis, and dashboard development.

Business Rule:
Quantity         → INT
Price            → DECIMAL(10,2)
Transaction_Date → DATE

Expected Result:
The final clean table stores values using the correct
data types instead of VARCHAR.
------------------------------------------------------------*/

ALTER TABLE financial_transaction_clean
    MODIFY COLUMN Quantity INT,
    MODIFY COLUMN Price DECIMAL(10,2),
    MODIFY COLUMN Transaction_Date DATE;


/*------------------------------------------------------------
Validate Data Types

Purpose:
Verify that the final clean table columns have been
successfully converted into the expected data types.

Business Question:
Are the cleaned columns using the correct SQL data types?

Expected Result:
Quantity         → INT
Price            → DECIMAL(10,2)
Transaction_Date → DATE
------------------------------------------------------------*/

DESC financial_transaction_clean;


/*------------------------------------------------------------
Review Final Clean Dataset

Purpose:
Inspect sample records after data type conversion
to ensure values appear correctly.

Business Question:
Is the final dataset ready for reporting and analytics?

Expected Result:
Displays cleaned records with correct data types.
------------------------------------------------------------*/

SELECT *
FROM financial_transaction_clean
LIMIT 20;















































