use ndap;


-- ----------------------------------------------------------------------------------------------
-- SECTION 1. 
-- SELECT Queries 

-- 	Q1.	Retrieve the names of all states (srcStateName) from the dataset.
select srcStateName from FarmersInsuranceData;




###

-- 	Q2.	Retrieve the total number of farmers covered (TotalFarmersCovered) 
-- 		and the sum insured (SumInsured) for each state (srcStateName), ordered by TotalFarmersCovered in descending order.
Select srcstateName,sum(TotalFarmersCovered) as total , sum(SumInsured) from FarmersInsuranceData group by srcstateName order by total Desc;

-- ###

-- --------------------------------------------------------------------------------------
-- SECTION 2. 
-- Filtering Data (WHERE) 

-- 	Q3.	Retrieve all records where Year is '2020'.
select * from FarmersInsuranceData where srcYear=2020;


-- 	Q4.	Retrieve all rows where the TotalPopulationRural is greater than 1 million and the srcStateName is 'HIMACHAL PRADESH'.
select * from FarmersInsuranceData where TotalPopulationRural >1000000 and srcStateName ='HIMACHAL PRADESH';


-- ###

-- 	Q5.	Retrieve the srcStateName, srcDistrictName, and the sum of FarmersPremiumAmount for each district in the year 2018, 
-- 		and display the results ordered by FarmersPremiumAmount in ascending order.
SELECT 
    srcStateName,srcDistrictName,
    SUM(FarmersPremiumAmount) AS total_premium
FROM FarmersInsuranceData
WHERE srcYear = 2018
GROUP BY srcStateName,srcDistrictName
ORDER BY total_premium;


-- ###

-- 	Q6.	Retrieve the total number of farmers covered (TotalFarmersCovered) and the sum of premiums (GrossPremiumAmountToBePaid) for each state (srcStateName) 
-- 		where the insured land area (InsuredLandArea) is greater than 5.0 and the Year is 2018.
Select srcstateName,sum(GrossPremiumAmountToBePaid),sum(TotalFarmersCovered) as total  from FarmersInsuranceData where InsuredLandArea>5.0 and srcYear=2018 group by srcstateName;


-- SECTION 3.
-- Aggregation (GROUP BY) 

-- 	Q7. 	Calculate the average insured land area (InsuredLandArea) for each year (srcYear).

select srcYear ,avg(InsuredLandArea) as avg  from FarmersInsuranceData group by srcYear;



-- ###

-- 	Q8. 	Calculate the total number of farmers covered (TotalFarmersCovered) for each district (srcDistrictName) where Insurance units is greater than 0.
select srcDistrictName ,TotalFarmersCovered from FarmersInsuranceData where Insuranceunits > 0;



-- ###

-- 	Q9.	For each state (srcStateName), calculate the total premium amounts (FarmersPremiumAmount, StatePremiumAmount, GOVPremiumAmount) 
-- 		and the total number of farmers covered (TotalFarmersCovered). Only include records where the sum insured (SumInsured) is greater than 500,000 (remember to check for scaling).

SELECT srcStateName, SUM(FarmersPremiumAmount), SUM(StatePremiumAmount), SUM(GOVPremiumAmount), SUM(TotalFarmersCovered)
FROM FarmersInsuranceData
WHERE SumInsured > 5
GROUP BY srcStateName
ORDER BY SUM(TotalFarmersCovered) DESC;




-- ###

-- -----------------------------------------------------------------------------------------------
-- SECTION 4.
-- Sorting Data (ORDER BY) 

-- 	Q10.	Retrieve the top 5 districts (srcDistrictName) with the highest TotalPopulation in the year 2020.

SELECT srcDistrictName, TotalPopulation FROM FarmersInsuranceData WHERE srcYear = 2020
ORDER BY TotalPopulation DESC
LIMIT 5;






-- ###

-- 	Q11.	Retrieve the srcStateName, srcDistrictName, and SumInsured for the 10 districts with the lowest non-zero FarmersPremiumAmount, 
-- 		ordered by insured sum and then the FarmersPremiumAmount.
SELECT 
    srcStateName,
    srcDistrictName,
    SumInsured,
    FarmersPremiumAmount
FROM FarmersInsuranceData
WHERE FarmersPremiumAmount > 0
ORDER BY 
    SumInsured ASC,
    FarmersPremiumAmount ASC
LIMIT 10;



###

-- 	Q12. 	Retrieve the top 3 states (srcStateName) along with the year (srcYear) where the ratio of insured farmers (TotalFarmersCovered) to the total population (TotalPopulation) is highest. 
-- 		Sort the results by the ratio in descending order.

SELECT
    srcStateName,
    srcYear,
    SUM(TotalFarmersCovered) / SUM(TotalPopulation) AS insured_population_ratio
FROM FarmersInsuranceData
GROUP BY srcStateName, srcYear
ORDER BY insured_population_ratio DESC
LIMIT 3;





-- ###

-- -------------------------------------------------------------------------------------------------

-- SECTION 5.
-- String Functions [6 Marks]

-- 	Q13. 	Create StateShortName by retrieving the first 3 characters of the srcStateName for each unique state.
SELECT 
    DISTINCT srcStateName,
    LEFT(srcStateName, 3) AS StateShortName
FROM FarmersInsuranceData;




-- ###

-- 	Q14. 	Retrieve the srcDistrictName where the district name starts with 'B'.
SELECT srcDistrictName
FROM FarmersInsuranceData
WHERE (srcDistrictName, 1) = 'B';



-- ###

-- 	Q15. 	Retrieve the srcStateName and srcDistrictName where the district name contains the word 'pur' at the end.
SELECT srcStateName, srcDistrictName
FROM FarmersInsuranceData
WHERE srcDistrictName LIKE '%pur';


-- -------------------------------------------------------------------------------------------------

-- SECTION 6.
-- Joins

-- 	Q16. 	Perform an INNER JOIN between the srcStateName and srcDistrictName columns to retrieve the aggregated FarmersPremiumAmount for districts where the district’s Insurance units for an individual year are greater than 10.
SELECT 
    srcStateName,
    srcDistrictName,
    Year,
    SUM(FarmersPremiumAmount) AS TotalFarmersPremium
FROM FarmersInsuranceData
WHERE InsuranceUnits > 10
GROUP BY srcStateName, srcDistrictName, Year;





-- 	Q17.	Write a query that retrieves srcStateName, srcDistrictName, Year, TotalPopulation for each district and the the highest recorded FarmersPremiumAmount for that district over all available years
-- 		Return only those districts where the highest FarmersPremiumAmount exceeds 20 crores.
SELECT 
    f.srcStateName,
    f.srcDistrictName,
    f.Year,
    f.TotalPopulation,
    f.FarmersPremiumAmount AS HighestFarmersPremium
FROM FarmersInsuranceData f
INNER JOIN (
    SELECT srcDistrictName, MAX(FarmersPremiumAmount) AS max_premium
    FROM FarmersInsuranceData
    GROUP BY srcDistrictName
    HAVING MAX(FarmersPremiumAmount) > 200000000
) m
ON f.srcDistrictName = m.srcDistrictName
AND f.FarmersPremiumAmount = m.max_premium;



-- 	Q18.	Perform a LEFT JOIN to combine the total population statistics with the farmers’ data (TotalFarmersCovered, SumInsured) for each district and state. 
-- 		Return the total premium amount (FarmersPremiumAmount) and the average population count for each district aggregated over the years, where the total FarmersPremiumAmount is greater than 100 crores.
-- 		Sort the results by total farmers' premium amount, highest first.
SELECT
    p.srcStateName,
    p.srcDistrictName,
    SUM(f.FarmersPremiumAmount) AS total_farmers_premium,
    AVG(p.TotalPopulation) AS avg_population
FROM  FarmersInsuranceData p
LEFT JOIN FarmersInsuranceData f
    ON p.srcStateName = f.srcStateName
   AND p.srcDistrictName = f.srcDistrictName
   AND p.srcYear = f.srcYear
GROUP BY
    p.srcStateName,
    p.srcDistrictName
HAVING SUM(f.FarmersPremiumAmount) > 1000000000
ORDER BY total_farmers_premium DESC;






-- SECTION 7.
-- Subqueries 

-- 	Q19.	Write a query to find the districts (srcDistrictName) where the TotalFarmersCovered is greater than the average TotalFarmersCovered across all records.
select distinct srcDistrictName from FarmersInsuranceData where TotalFarmersCovered > (select avg(TotalFarmersCovered) from FarmersInsuranceData );




-- 	Q20.	Write a query to find the srcStateName where the SumInsured is higher than the SumInsured of the district with the highest FarmersPremiumAmount.
SELECT DISTINCT srcStateName
FROM FarmersInsuranceData
WHERE SumInsured >
(
    SELECT SumInsured
    FROM FarmersInsuranceData
    ORDER BY FarmersPremiumAmount DESC
    LIMIT 1
);





-- 	Q21.	Write a query to find the srcDistrictName where the FarmersPremiumAmount is higher than the average FarmersPremiumAmount of the state that has the highest TotalPopulation.
SELECT DISTINCT srcDistrictName
FROM FarmersInsuranceData
WHERE FarmersPremiumAmount >
(
    SELECT AVG(FarmersPremiumAmount)
    FROM FarmersInsuranceData
    WHERE srcStateName IN
    (
        SELECT srcStateName
        FROM FarmersInsuranceData
        WHERE TotalPopulation =
        (
            SELECT MAX(TotalPopulation)
            FROM FarmersInsuranceData
        )
    )
);


-- SECTION 8.
-- Data Integrity 

-- 	Q22.	Create a table 'districts' with DistrictCode as the primary key and columns for DistrictName and StateCode. 
-- 		Create another table 'states' with StateCode as primary key and column for StateName.
CREATE TABLE states (
    StateCode INT PRIMARY KEY,
    StateName VARCHAR(100)
);
CREATE TABLE districts (
    DistrictCode INT PRIMARY KEY,
    DistrictName VARCHAR(100),
    StateCode INT,
    FOREIGN KEY (StateCode) REFERENCES states(StateCode)
);



-- 	Q23.	Add a foreign key constraint to the districts table that references the StateCode column from a states table.

ALTER TABLE districts
ADD CONSTRAINT fk_districts_state
FOREIGN KEY (StateCode)
REFERENCES states(StateCode);


-- SECTION 9.

-- 	Q24.	Update the FarmersPremiumAmount to 500.0 for the record where rowID is 1.
UPDATE FarmersInsuranceData
SET FarmersPremiumAmount = 500.0
WHERE rowID = 1;


-- 	Q25.	Update the Year to '2021' for all records where srcStateName is 'HIMACHAL PRADESH'.
UPDATE FarmersInsuranceData
SET Year = 2021
WHERE srcStateName = 'HIMACHAL PRADESH';




-- 	Q26.	Delete all records where the TotalFarmersCovered is less than 10000 and Year is 2020.
DELETE
FROM FarmersInsuranceData
WHERE TotalFarmersCovered < 10000
  AND Year = 2020;



