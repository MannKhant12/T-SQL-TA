USE DBMS_II_2026
---------EXCEPTION HANDLING--------

SELECT 1/0




---SYSTEM DEFINED ERROR----
DECLARE @A INT,@B INT,@C INT
SET @A=30
SET @B=0

SET @C=@A/@B

PRINT @C


---HOW TO HANDLE ERROR?

BEGIN TRY
	--EXECUTABLE STATEMENT THAT MIGHT CONTAINS THE ERROR
END TRY

BEGIN CATCH
	--ERROR MESSAGE
END CATCH




--The code inside CATCH only runs if the TRY block fails.
--1)
BEGIN TRY
	DECLARE @A INT,@B INT,@C INT
	SET @A=30
	SET @B=0
	SET @C=@A/@B
	PRINT @C
END TRY

BEGIN CATCH
	PRINT 'VALUE OF B CAN NOT BE ZERO'
END CATCH

select 1/0
--2)
BEGIN TRY
	DECLARE @A INT,@B INT,@C INT
	SET @A=30
	SET @B=0

	SET @C=@A/@B

	PRINT @C
END TRY

BEGIN CATCH
--SYSTEM DEFINED ERROR MESSAGE
	PRINT ERROR_MESSAGE()
END CATCH

---3)Try to convert string to integer and 
--handle the error using try…catch block.
BEGIN TRY
	DECLARE @STR VARCHAR(50)
	DECLARE @I INT
	SET @STR='HELLO'
	
	SET @I=CAST(@STR AS INT)
END TRY

BEGIN CATCH
	
	PRINT ERROR_MESSAGE() 

END CATCH

----
drop table STUDENTINFO
drop table RESULTINFO

CREATE TABLE STUDENTINFO(ENO INT PRIMARY KEY,NAME VARCHAR(50))

INSERT INTO STUDENTINFO VALUES(1, 'RAM'),(2,'SHYAM');

delete from STUDENTINFO
SELECT * FROM STUDENTINFO
---4) CONCATE ENO + NAME


CREATE OR ALTER PROCEDURE PR_ENO_NAME_CONCATE
AS
BEGIN
	BEGIN TRY
		SELECT ENO+NAME FROM STUDENTINFO
	END TRY

	BEGIN CATCH
		SELECT ERROR_MESSAGE() 
	END CATCH
END

EXEC PR_ENO_NAME_CONCATE


SELECT * FROM STUDENTINFO

--4) HANDLE PRIMARY KEY VIOLATION (USE STORED PROCEDURE)

CREATE OR ALTER PROCEDURE PR_PK_VIOLATION
@ENO INT,
@ENAME VARCHAR(50)
AS
BEGIN
	BEGIN TRY
		INSERT INTO STUDENTINFO VALUES(@ENO, @ENAME)
	END TRY

	BEGIN CATCH
		SELECT 'ERROR OCCURED: '+ ERROR_MESSAGE() AS ERROR
	END CATCH
END

PR_PK_VIOLATION 2,'Meera'
PR_PK_VIOLATION 7,'kiran'

CREATE TABLE RESULTINFO(ENO INT REFERENCES  STUDENTINFO(ENO), GRADE VARCHAR(5))


select * from studentinfo
select * from RESULTINFO


delete from resultinfo
---5) HANDLE FORIEGN KEY VIOLATION


CREATE OR ALTER PROCEDURE PR_FK_VIOLATION
@ENO INT,
@GRADE VARCHAR(5)
AS
BEGIN
	BEGIN TRY
		INSERT INTO RESULTINFO VALUES(@ENO,@GRADE)
	END TRY

	BEGIN CATCH
		SELECT  
			 ERROR_NUMBER() AS [Error Number]  
			,ERROR_SEVERITY() AS [Error Severity]  
			,ERROR_STATE() AS [Error State]  
			,ERROR_PROCEDURE() AS [Error Procedure]  
			,ERROR_MESSAGE() AS [Error Message]
			,ERROR_LINE() AS [Error Line];  
	END CATCH
END
------------

SELECT 1/0

SELECT * FROM STUDENTINFO
SELECT * FROM RESULTINFO


PR_FK_VIOLATION 1,'A'
PR_FK_VIOLATION 2,'A++'
PR_FK_VIOLATION 17,'B++'

--1. ERROR_NUMBER()
--The ID of the mistake.
--These error numbers are reserved by SQL Server for system-defined errors.
--EX 547: Foreign key constraint violation.
--RANGE: 1 to 49999


--2. ERROR_SEVERITY()
--Returns the severity level of the error.

--0 - 10	Information	These aren't "real" errors. They are just SQL Server giving you a status update or a warning.
--11 - 16	User Errors	The most common. This is where "Divide by Zero" or "Primary Key Violations" live. These are mistakes we made in our code that we can fix.
--17 - 19	Resource Errors	The server is tired. It ran out of memory, disk space, or hit a limit it couldn't handle.
--20 - 25	Fatal Errors


--3.ERROR_STATE()
--Returns the state number associated with the error.
--Helps narrow down the root cause of an error.
--it's An integer number.
--It returns an integer between 0 and 255.

--For example, a foreign key constraint violation (ERROR_NUMBER = 547) can occur under different conditions:
--State 0: Inserting a child record with no parent.
--State 1:Deleting a parent that has children.



--4. ERROR_PROCEDURE()
-- Returns the name of the stored procedure where the error occurred.

--5. ERROR_MESSAGE()
--Returns the complete text of the error message.

--6. ERROR_LINE()
--Returns the line number where the error occurred.


--6) Create a procedure that prints the sum of two numbers: take both numbers as integer & handle exception with all error functions if any one enters string value in numbers otherwise print result.
--TAKE DATATYPE OF NUM AS VARCHAR

CREATE or ALTER PROCEDURE PR_Calculation_SumWithErrorHandling
    @num1 VARCHAR(50),
    @num2 VARCHAR(50)
AS
BEGIN
    BEGIN TRY
        DECLARE @intNum1 INT = CAST(@num1 AS INT);
        DECLARE @intNum2 INT = CAST(@num2 AS INT);
        PRINT @intNum1 + @intNum2 
    END TRY
    BEGIN CATCH
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Severity: ' + CAST(ERROR_SEVERITY() AS VARCHAR(10));
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS VARCHAR(10));
        PRINT 'Error Message: ' + ERROR_MESSAGE();
    END CATCH;
END;


PR_Calculation_SumWithErrorHandling 4,5


PR_Calculation_SumWithErrorHandling '4','5'
PR_Calculation_SumWithErrorHandling 1,'HELLO'
PR_Calculation_SumWithErrorHandling 'HELLO',1

--7) Create a procedure which prints the error message that 
--“The ENROLMENT NUMBER is already EXIST. Try another one”.

CREATE OR ALTER PROCEDURE PR_Customers_InsertWithDuplicateCheck
    @ENO INT,
    @NAME VARCHAR(50)
AS
BEGIN
    IF EXISTS (SELECT * FROM STUDENTINFO WHERE ENO = @ENO)
    BEGIN
        PRINT 'The ENROLMENT NUMBER is already EXIST. Try another one';
    END
    ELSE
    BEGIN
        INSERT INTO STUDENTINFO VALUES (@ENO, @NAME);
		PRINT 'STUDENT RECORD INSERTED SUCESSSFULLY';
    END
END;


---
EXEC PR_Customers_InsertWithDuplicateCheck 1,'RAM'
---
EXEC PR_Customers_InsertWithDuplicateCheck 5,'RAM'

select 1/0

--------THROW--------
--THROW is used to raise an error.
--either used to create a custom error or 
--to re-throw an existing error.


--1) To Raise Custom Errors: 
--You can define your own error message and code and state.
--2) To Re-Throw Errors: 
--Inside a CATCH block, you can pass the error to the caller.

-- 1 Example of creating a custom error

--syntax

THROW  error_number, 'message', state 



--error_number: A user-defined error number (range: 50,000 - 2,147,483,647).
--message: The error message string.
--state: A value between 0 and 255 that indicates the state of the error.



-------------THROW-------------------------

SELECT 1/0

THROW 50000, 'This is a custom error message.', 1;

-------
THROW 40000, 'This is a custom error message.', 1;
--------

--1) GENERATE CUSTUM MESSEGE USING THROW
BEGIN TRY
	THROW 50001, 'DIVIDE BY ZERO IS NOT VALID OPERATION', 1;
END TRY
BEGIN CATCH
    -- Handle the error
    
	select error_number();
	select error_message();
	select error_state();
	select error_severity();
	select ERROR_LINE();
	select error_procedure();
	
END CATCH;

--------
--When you raise a custom error with THROW, the severity is implicitly set to 16 
--if you provide an error number greater than or equal to 50000. 


--This is the default severity level for user-defined errors.

select 1/0
--2) throw an custom error in devide by zero error using SP

CREATE OR ALTER PROCEDURE spDivideBy2
	@No1 INT, 
	@No2 INT
AS
BEGIN
  DECLARE @Result INT
  SET @Result = 0
  BEGIN TRY
    IF @No2 = 0
    	THROW 50001,'DIVISOR CANNOT BE ZERO', 1
   ELSE
    	SET @Result = @No1 / @No2
    	PRINT 'THE RESULT IS: '+CAST(@Result AS VARCHAR)
  END TRY
  BEGIN CATCH
    PRINT ERROR_NUMBER()
    PRINT ERROR_MESSAGE()
    PRINT ERROR_STATE()
  END CATCH
END


spDivideBy2 10,2

spDivideBy2 10,0

---3) CREATE PROCEDURE CheckAge for eligibility for voting (AGE>=18)
--age<18 : generate custom error : Age must be 18 or older to vote 
--age>=18 : Eligibile to give vote


CREATE OR ALTER PROCEDURE CheckAge
   @Age INT
AS
BEGIN
	BEGIN TRY
    IF @Age < 18
        THROW 50002, 'Age must be 18 or older to vote.', 1;
    ELSE
        PRINT 'Eligibile for voting';
	END TRY
	BEGIN CATCH
		SELECT  
			 ERROR_NUMBER() AS [Error Number]  
			,ERROR_SEVERITY() AS [Error Severity]  
			,ERROR_STATE() AS [Error State]  
			,ERROR_PROCEDURE() AS [Error Procedure]  
			,ERROR_MESSAGE() AS [Error Message]
			,ERROR_LINE() AS [Error Line]; 
	END CATCH
END;


CheckAge 15
CheckAge 30


--4) THROW statement used to raise an System Exception (RETHROW)


BEGIN TRY
    -- Cause an error (division by zero)
    SELECT 1 / 0;
END TRY
BEGIN CATCH
    -- Re-throw the caught error (existing error from try block)
	-- raise system exception 
    THROW;
END CATCH;


create table ErrorLog
(
ErrorNumber int,
ErrorMessage varchar(50), 
ErrorTime datetime
)

--5) error LOG 
BEGIN TRY
    SELECT 1 / 0;

END TRY
BEGIN CATCH
    -- Log the error
    INSERT INTO ErrorLog (ErrorNumber, ErrorMessage, ErrorTime)
    VALUES (ERROR_NUMBER(), ERROR_MESSAGE(), GETDATE());
    -- Rethrow the error
    THROW;
	
END CATCH;


delete from ErrorLog

select * from ErrorLog

--For custom errors, the severity is 16 by default.
--For rethrowing errors, the severity of the original error is preserved.

---------------RAISEERROR()----------------

--If you need more control over severity RAISEERROR() is a better option.

--syntax: RAISERROR (message_string, severity, state)



RAISERROR('Note: This is just a warning.', 10, 1);
PRINT 'The code is still running!';
--1)
CREATE or ALTER PROCEDURE spDivideBy0(@No1 INT, @No2 INT)
AS
BEGIN
  DECLARE @Result INT
  SET @Result = 0
  BEGIN TRY
    IF @No2 = 0
    	RAISERROR ('DIVISOR CANNOT BE ZERO', 16, 1)
    ELSE
  	SET @Result = @No1 / @No2
    	PRINT 'THE RESULT IS: '+CAST(@Result AS VARCHAR)
  END TRY
  BEGIN CATCH
    	PRINT ERROR_NUMBER()
    	PRINT ERROR_MESSAGE()
    	PRINT ERROR_SEVERITY()
    	PRINT ERROR_STATE()
  END CATCH
END


spDivideBy0 10, 0
spDivideBy0 10, 5

--ASSIGN DEFAULT ERROR NUMBER:50000



DECLARE @Age INT = -5;
BEGIN TRY
    IF @Age < 0
    BEGIN
        RAISERROR('Age cannot be negative', 16, 1);
    END
END TRY
BEGIN CATCH
	PRINT ERROR_NUMBER();
    PRINT ERROR_MESSAGE();
	PRINT ERROR_SEVERITY()
    PRINT ERROR_STATE()
END CATCH;
-------

--RAISERROR(..., 10, 1)	Prints message + Continues code.
--RAISERROR(..., 16, 1) Prints message + Jumps to CATCH.


--2) SET SEVERITY TO 10 (WARNING)
DECLARE @Balance INT = 5;

BEGIN TRY
   
    IF @Balance < 10
    BEGIN
       
        RAISERROR('WARNING: Your balance is getting low.', 10, 1);
    END
	    -- This line WILL run because Severity 10 doesn't stop the code
    PRINT 'Transaction Completed Successfully.';
END TRY
BEGIN CATCH
    
    PRINT 'This message will never appear because Severity 10 is not a crash.';
END CATCH

--Use THROW when:

--You are writing new code (it’s the modern standard).

--You want the code to stop immediately no matter what.

--You want to "Re-throw"

--Use RAISERROR when:

--You want to show a Warning (Severity 1-10) without stopping the script.