create database EcommerceCustomerAnalytics
--------All Data Count Check----
select COUNT(*) As Rowspage1 from [online_retail_II page 1]
select COUNT(*) As Rowspage2 from [online_retail_II page 2]

---------Combine Both Tables and convert type---
Select 
      Invoice, StockCode, Description, Quantity,
	  COALESCE(
	         TRY_CONVERT(datetime2, InvoiceDate, 120),
			 TRY_CONVERT(datetime2, InvoiceDate, 105))
			 As InvoiceDate,
			 TRY_CONVERT(Decimal(10,2), Price) As Price,
			 Customer_ID, Country, 'online_retail_II page 1' As SourceSheet
			 into dbo.RetailCombined_1
			 from dbo.[online_retail_II page 1]
Union All
Select 
      Invoice, StockCode, Description, Quantity,
	  COALESCE(
	         TRY_CONVERT(datetime2, InvoiceDate, 120),
			 TRY_CONVERT(datetime2, InvoiceDate, 105))
			 As InvoiceDate,
			 TRY_CONVERT(Decimal(10,2), Price) As Price,
			 Customer_ID, Country, 'online_retail_II page 2' As SourceSheet
			 from dbo.[online_retail_II page 2];

-------------Confirm the conversion worked------
Select COUNT(*) As Total_Rows From RetailCombined_1
Select COUNT(*) As Failed_Dates From RetailCombined_1 where InvoiceDate IS NULL
Select COUNT(*) As Failed_Prices From RetailCombined_1 where Price IS NULL

------- Missing Customer_Id----
Select COUNT(*) As Missing_Costomerid From	RetailCombined_1 where Customer_ID is null

----- Negative or Zero Quantity-----
Select COUNT(*) As Negative_Qnt From RetailCombined_1 where Quantity <=0

--------Missing Description----
Select COUNT(*) As Missing_Desc from RetailCombined_1 where Description is null

--------Exact Duplicate Rows------
Select Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country, COUNT(*) As ExactDPL_Count
from RetailCombined_1
Group by Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country Having COUNT(*)>1;

-------Duplicate and Produce the Final Table----
With Dedupend As (
      Select *, ROW_NUMBER() Over (
	  PARTITION BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
	  ORDER BY (select null)
	  ) As Rownum from RetailCombined_1)
	  Select Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country, Sourcesheet
	  into RetailCleaned_1
	  From Dedupend
	  Where Rownum = 1;

select COUNT(*) From RetailCleaned_1
select * From RetailCleaned_1







 	         