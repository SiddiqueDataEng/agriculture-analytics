-- Agriculture Analytics Sample Data Generation Script
-- This script generates realistic sample data for agriculture and food safety analytics

USE AgricultureAnalyticsDB;
GO

-- Clear existing sample data
DELETE FROM Analytics.CropYieldAnalysis;
DELETE FROM Analytics.SoilHealthMetrics;
DELETE FROM Analytics.WeatherImpactAnalysis;
DELETE FROM Analytics.PestDiseaseTracking;
DELETE FROM Analytics.IrrigationEfficiency;
DELETE FROM Analytics.FoodSafetyCompliance;
DELETE FROM Analytics.SupplyChainTraceability;
DELETE FROM Analytics.SustainabilityMetrics;
DELETE FROM STG.WeatherData;
DELETE FROM STG.SoilSensorData;
DELETE FROM STG.CropData;
DELETE FROM STG.LivestockData;
DELETE FROM STG.FarmOperationsData;
DELETE FROM REF.Farms;
DELETE FROM REF.Crops;
DELETE FROM REF.Livestock;

-- Insert Reference Data
INSERT INTO REF.Farms (FarmID, FarmName, Location, FarmType, TotalAcres, Owner, EstablishedDate, CreatedDate)
VALUES 
    (1, 'Green Valley Farm', 'Iowa, USA', 'Crop', 2500, 'Johnson Family Trust', '1985-03-15', GETDATE()),
    (2, 'Sunrise Dairy', 'Wisconsin, USA', 'Dairy', 800, 'Miller Dairy Corp', '1992-06-20', GETDATE()),
    (3, 'Prairie Wind Ranch', 'Nebraska, USA', 'Livestock', 5000, 'Prairie Wind LLC', '1978-09-10', GETDATE()),
    (4, 'Organic Harvest Co', 'California, USA', 'Organic', 1200, 'Organic Harvest Inc', '2001-04-12', GETDATE()),
    (5, 'Mountain View Orchards', 'Washington, USA', 'Orchard', 600, 'Mountain View Family', '1965-08-30', GETDATE()),
    (6, 'Coastal Vegetable Farm', 'Florida, USA', 'Vegetable', 400, 'Coastal Ag Partners', '1995-11-18', GETDATE()),
    (7, 'Heritage Grain Farm', 'Kansas, USA', 'Grain', 3200, 'Heritage Farming Co', '1889-05-22', GETDATE()),
    (8, 'Sustainable Acres', 'Oregon, USA', 'Sustainable', 900, 'Sustainable Ag Group', '2005-02-14', GETDATE());

INSERT INTO REF.Crops (CropID, CropName, CropType, GrowingSeason, AverageYield, Unit, CreatedDate)
VALUES 
    (1, 'Corn', 'Grain', 'Spring-Fall', 180, 'bushels/acre', GETDATE()),
    (2, 'Soybeans', 'Legume', 'Spring-Fall', 50, 'bushels/acre', GETDATE()),
    (3, 'Wheat', 'Grain', 'Fall-Summer', 65, 'bushels/acre', GETDATE()),
    (4, 'Tomatoes', 'Vegetable', 'Spring-Fall', 25, 'tons/acre', GETDATE()),
    (5, 'Apples', 'Fruit', 'Year-round', 40, 'tons/acre', GETDATE()),
    (6, 'Lettuce', 'Leafy Green', 'Spring-Fall', 15, 'tons/acre', GETDATE()),
    (7, 'Potatoes', 'Root Vegetable', 'Spring-Fall', 20, 'tons/acre', GETDATE()),
    (8, 'Carrots', 'Root Vegetable', 'Spring-Fall', 18, 'tons/acre', GETDATE()),
    (9, 'Strawberries', 'Berry', 'Spring-Summer', 12, 'tons/acre', GETDATE()),
    (10, 'Almonds', 'Nut', 'Year-round', 2.5, 'tons/acre', GETDATE());

INSERT INTO REF.Livestock (LivestockID, LivestockType, Breed, AverageWeight, ProductionType, CreatedDate)
VALUES 
    (1, 'Cattle', 'Holstein', 1400, 'Dairy', GETDATE()),
    (2, 'Cattle', 'Angus', 1200, 'Beef', GETDATE()),
    (3, 'Pigs', 'Yorkshire', 250, 'Pork', GETDATE()),
    (4, 'Chickens', 'Leghorn', 4, 'Eggs', GETDATE()),
    (5, 'Chickens', 'Broiler', 6, 'Meat', GETDATE()),
    (6, 'Sheep', 'Merino', 150, 'Wool', GETDATE()),
    (7, 'Goats', 'Nubian', 130, 'Dairy', GETDATE()),
    (8, 'Turkeys', 'Broad Breasted', 25, 'Meat', GETDATE());

-- Generate Weather Data (12 months)
DECLARE @StartDate DATE = DATEADD(YEAR, -1, GETDATE());
DECLARE @EndDate DATE = GETDATE();
DECLARE @CurrentDate DATE = @StartDate;

WHILE @CurrentDate <= @EndDate
BEGIN
    INSERT INTO STG.WeatherData (FarmID, RecordDate, Temperature, Humidity, Rainfall, WindSpeed, SolarRadiation, CreatedDate)
    SELECT 
        f.FarmID,
        @CurrentDate,
        CASE 
            WHEN MONTH(@CurrentDate) IN (12, 1, 2) THEN ROUND(25 + RAND() * 30, 1) -- Winter
            WHEN MONTH(@CurrentDate) IN (3, 4, 5) THEN ROUND(45 + RAND() * 35, 1) -- Spring
            WHEN MONTH(@CurrentDate) IN (6, 7, 8) THEN ROUND(70 + RAND() * 25, 1) -- Summer
            ELSE ROUND(50 + RAND() * 30, 1) -- Fall
        END,
        ROUND(40 + RAND() * 50, 1), -- Humidity 40-90%
        CASE 
            WHEN MONTH(@CurrentDate) IN (4, 5, 6, 7, 8, 9) THEN ROUND(RAND() * 2.5, 2) -- Growing season
            ELSE ROUND(RAND() * 1.5, 2) -- Off season
        END,
        ROUND(5 + RAND() * 15, 1), -- Wind speed 5-20 mph
        ROUND(200 + RAND() * 600, 0), -- Solar radiation 200-800 W/m²
        GETDATE()
    FROM REF.Farms f;

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;

-- Generate Soil Sensor Data
SET @CurrentDate = @StartDate;
WHILE @CurrentDate <= @EndDate
BEGIN
    INSERT INTO STG.SoilSensorData (FarmID, SensorLocation, RecordDate, SoilMoisture, SoilTemperature, pH, Nitrogen, Phosphorus, Potassium, OrganicMatter, CreatedDate)
    SELECT 
        f.FarmID,
        'Field-' + CAST((ROW_NUMBER() OVER (ORDER BY f.FarmID) % 5) + 1 AS VARCHAR(1)),
        @CurrentDate,
        ROUND(15 + RAND() * 25, 1), -- Soil moisture 15-40%
        ROUND(45 + RAND() * 30, 1), -- Soil temperature 45-75°F
        ROUND(6.0 + RAND() * 2.0, 1), -- pH 6.0-8.0
        ROUND(20 + RAND() * 80, 0), -- Nitrogen ppm
        ROUND(10 + RAND() * 40, 0), -- Phosphorus ppm
        ROUND(100 + RAND() * 200, 0), -- Potassium ppm
        ROUND(2.0 + RAND() * 4.0, 1), -- Organic matter %
        GETDATE()
    FROM REF.Farms f
    WHERE f.FarmType IN ('Crop', 'Organic', 'Vegetable', 'Grain', 'Sustainable');

    SET @CurrentDate = DATEADD(DAY, 7, @CurrentDate); -- Weekly soil data
END;

-- Generate Crop Data
INSERT INTO STG.CropData (FarmID, CropID, PlantingDate, HarvestDate, AcresPlanted, ExpectedYield, ActualYield, QualityGrade, CreatedDate)
SELECT 
    f.FarmID,
    c.CropID,
    CASE 
        WHEN c.GrowingSeason = 'Spring-Fall' THEN DATEADD(DAY, ROUND(RAND() * 30, 0), DATEFROMPARTS(YEAR(GETDATE()), 4, 1))
        WHEN c.GrowingSeason = 'Fall-Summer' THEN DATEADD(DAY, ROUND(RAND() * 30, 0), DATEFROMPARTS(YEAR(GETDATE()) - 1, 10, 1))
        ELSE DATEADD(DAY, ROUND(RAND() * 60, 0), DATEFROMPARTS(YEAR(GETDATE()), 3, 1))
    END,
    CASE 
        WHEN c.GrowingSeason = 'Spring-Fall' THEN DATEADD(DAY, ROUND(RAND() * 30, 0), DATEFROMPARTS(YEAR(GETDATE()), 10, 1))
        WHEN c.GrowingSeason = 'Fall-Summer' THEN DATEADD(DAY, ROUND(RAND() * 30, 0), DATEFROMPARTS(YEAR(GETDATE()), 7, 1))
        ELSE DATEADD(DAY, ROUND(RAND() * 60, 0), DATEFROMPARTS(YEAR(GETDATE()), 9, 1))
    END,
    ROUND(f.TotalAcres * (0.3 + RAND() * 0.4), 0), -- 30-70% of farm acres
    ROUND(c.AverageYield * (0.9 + RAND() * 0.2), 1), -- Expected yield ±10%
    ROUND(c.AverageYield * (0.8 + RAND() * 0.3), 1), -- Actual yield ±15%
    CASE 
        WHEN RAND() > 0.8 THEN 'Premium'
        WHEN RAND() > 0.5 THEN 'Grade A'
        WHEN RAND() > 0.2 THEN 'Grade B'
        ELSE 'Grade C'
    END,
    GETDATE()
FROM REF.Farms f
CROSS JOIN REF.Crops c
WHERE (f.FarmType = 'Crop' AND c.CropType IN ('Grain', 'Legume'))
   OR (f.FarmType = 'Vegetable' AND c.CropType IN ('Vegetable', 'Leafy Green', 'Root Vegetable'))
   OR (f.FarmType = 'Orchard' AND c.CropType IN ('Fruit', 'Nut'))
   OR (f.FarmType = 'Organic' AND c.CropType IN ('Vegetable', 'Fruit', 'Leafy Green'))
   OR (f.FarmType = 'Grain' AND c.CropType = 'Grain')
   OR (f.FarmType = 'Sustainable' AND c.CropType IN ('Grain', 'Vegetable', 'Berry'));

-- Generate Livestock Data
INSERT INTO STG.LivestockData (FarmID, LivestockID, AnimalCount, AverageWeight, ProductionAmount, ProductionUnit, HealthStatus, FeedConsumption, RecordDate, CreatedDate)
SELECT 
    f.FarmID,
    l.LivestockID,
    CASE 
        WHEN l.LivestockType = 'Cattle' THEN ROUND(50 + RAND() * 200, 0)
        WHEN l.LivestockType = 'Pigs' THEN ROUND(100 + RAND() * 500, 0)
        WHEN l.LivestockType = 'Chickens' THEN ROUND(1000 + RAND() * 5000, 0)
        WHEN l.LivestockType = 'Sheep' THEN ROUND(200 + RAND() * 800, 0)
        WHEN l.LivestockType = 'Goats' THEN ROUND(50 + RAND() * 200, 0)
        WHEN l.LivestockType = 'Turkeys' THEN ROUND(500 + RAND() * 2000, 0)
    END,
    ROUND(l.AverageWeight * (0.9 + RAND() * 0.2), 0),
    CASE 
        WHEN l.ProductionType = 'Dairy' THEN ROUND(25 + RAND() * 15, 1) -- gallons/day
        WHEN l.ProductionType = 'Eggs' THEN ROUND(0.8 + RAND() * 0.3, 2) -- eggs/bird/day
        WHEN l.ProductionType = 'Wool' THEN ROUND(8 + RAND() * 4, 1) -- pounds/year
        ELSE ROUND(l.AverageWeight * (0.6 + RAND() * 0.2), 1) -- meat production
    END,
    CASE 
        WHEN l.ProductionType = 'Dairy' THEN 'gallons/day'
        WHEN l.ProductionType = 'Eggs' THEN 'eggs/bird/day'
        WHEN l.ProductionType = 'Wool' THEN 'pounds/year'
        ELSE 'pounds'
    END,
    CASE 
        WHEN RAND() > 0.9 THEN 'Sick'
        WHEN RAND() > 0.7 THEN 'Under Treatment'
        ELSE 'Healthy'
    END,
    ROUND(l.AverageWeight * 0.03 * (0.9 + RAND() * 0.2), 1), -- 3% of body weight in feed
    DATEADD(DAY, -ROUND(RAND() * 30, 0), GETDATE()),
    GETDATE()
FROM REF.Farms f
CROSS JOIN REF.Livestock l
WHERE (f.FarmType = 'Dairy' AND l.ProductionType = 'Dairy')
   OR (f.FarmType = 'Livestock' AND l.LivestockType IN ('Cattle', 'Pigs', 'Sheep'))
   OR (f.FarmType = 'Crop' AND l.LivestockType = 'Chickens')
   OR (f.FarmType = 'Sustainable' AND l.LivestockType IN ('Chickens', 'Goats'));

-- Generate Farm Operations Data
INSERT INTO STG.FarmOperationsData (FarmID, OperationType, OperationDate, Equipment, LaborHours, FuelConsumption, Cost, Notes, CreatedDate)
SELECT 
    f.FarmID,
    op.OperationType,
    DATEADD(DAY, -ROUND(RAND() * 90, 0), GETDATE()),
    op.Equipment,
    ROUND(f.TotalAcres * op.HoursPerAcre * (0.8 + RAND() * 0.4), 1),
    ROUND(f.TotalAcres * op.FuelPerAcre * (0.8 + RAND() * 0.4), 1),
    ROUND(f.TotalAcres * op.CostPerAcre * (0.8 + RAND() * 0.4), 2),
    op.Notes,
    GETDATE()
FROM REF.Farms f
CROSS JOIN (
    SELECT 'Planting' AS OperationType, 'Tractor + Planter' AS Equipment, 0.5 AS HoursPerAcre, 2.5 AS FuelPerAcre, 25.00 AS CostPerAcre, 'Spring planting operations' AS Notes
    UNION ALL SELECT 'Fertilizing', 'Spreader', 0.3, 1.5, 15.00, 'Fertilizer application'
    UNION ALL SELECT 'Spraying', 'Sprayer', 0.2, 1.0, 12.00, 'Pesticide/herbicide application'
    UNION ALL SELECT 'Cultivating', 'Cultivator', 0.4, 2.0, 18.00, 'Soil cultivation and weed control'
    UNION ALL SELECT 'Harvesting', 'Combine Harvester', 0.8, 4.0, 45.00, 'Crop harvesting operations'
    UNION ALL SELECT 'Irrigation', 'Irrigation System', 0.1, 0.5, 8.00, 'Irrigation management'
) op
WHERE f.FarmType IN ('Crop', 'Grain', 'Vegetable', 'Organic', 'Sustainable');

-- Generate Analytics Data
-- Crop Yield Analysis
INSERT INTO Analytics.CropYieldAnalysis (FarmID, CropID, Season, YieldPerAcre, QualityScore, WeatherImpact, SoilHealthScore, PestPressure, IrrigationEfficiency, CreatedDate)
SELECT 
    cd.FarmID,
    cd.CropID,
    YEAR(cd.HarvestDate),
    cd.ActualYield,
    CASE cd.QualityGrade
        WHEN 'Premium' THEN 95 + RAND() * 5
        WHEN 'Grade A' THEN 85 + RAND() * 10
        WHEN 'Grade B' THEN 70 + RAND() * 15
        ELSE 50 + RAND() * 20
    END,
    ROUND(70 + RAND() * 30, 1), -- Weather impact score
    ROUND(60 + RAND() * 40, 1), -- Soil health score
    ROUND(10 + RAND() * 30, 1), -- Pest pressure score
    ROUND(75 + RAND() * 25, 1), -- Irrigation efficiency
    GETDATE()
FROM STG.CropData cd;

-- Soil Health Metrics
INSERT INTO Analytics.SoilHealthMetrics (FarmID, FieldLocation, SoilHealthScore, OrganicMatterLevel, NutrientBalance, pHLevel, MoistureRetention, MicrobialActivity, CreatedDate)
SELECT 
    ssd.FarmID,
    ssd.SensorLocation,
    ROUND(60 + RAND() * 40, 1), -- Overall soil health score
    ssd.OrganicMatter,
    ROUND(70 + RAND() * 30, 1), -- Nutrient balance score
    ssd.pH,
    ROUND(65 + RAND() * 35, 1), -- Moisture retention score
    ROUND(50 + RAND() * 50, 1), -- Microbial activity score
    GETDATE()
FROM STG.SoilSensorData ssd
WHERE ssd.RecordDate = (SELECT MAX(RecordDate) FROM STG.SoilSensorData WHERE FarmID = ssd.FarmID AND SensorLocation = ssd.SensorLocation);

-- Weather Impact Analysis
INSERT INTO Analytics.WeatherImpactAnalysis (FarmID, Season, TemperatureImpact, RainfallImpact, DroughtStress, HeatStress, FrostRisk, GrowingDegreeDays, CreatedDate)
SELECT 
    f.FarmID,
    YEAR(GETDATE()),
    ROUND(70 + RAND() * 30, 1), -- Temperature impact score
    ROUND(60 + RAND() * 40, 1), -- Rainfall impact score
    ROUND(RAND() * 40, 1), -- Drought stress score
    ROUND(RAND() * 30, 1), -- Heat stress score
    ROUND(RAND() * 20, 1), -- Frost risk score
    ROUND(2500 + RAND() * 1500, 0), -- Growing degree days
    GETDATE()
FROM REF.Farms f
WHERE f.FarmType IN ('Crop', 'Grain', 'Vegetable', 'Orchard', 'Organic', 'Sustainable');

-- Sustainability Metrics
INSERT INTO Analytics.SustainabilityMetrics (FarmID, CarbonFootprint, WaterUsageEfficiency, SoilConservation, BiodiversityIndex, EnergyEfficiency, WasteReduction, OrganicPractices, CreatedDate)
SELECT 
    f.FarmID,
    ROUND(f.TotalAcres * (2.5 + RAND() * 2.0), 1), -- Carbon footprint tons CO2/acre
    ROUND(75 + RAND() * 25, 1), -- Water usage efficiency score
    ROUND(80 + RAND() * 20, 1), -- Soil conservation score
    ROUND(60 + RAND() * 40, 1), -- Biodiversity index
    ROUND(70 + RAND() * 30, 1), -- Energy efficiency score
    ROUND(65 + RAND() * 35, 1), -- Waste reduction score
    CASE WHEN f.FarmType IN ('Organic', 'Sustainable') THEN ROUND(90 + RAND() * 10, 1) ELSE ROUND(30 + RAND() * 40, 1) END, -- Organic practices score
    GETDATE()
FROM REF.Farms f;

-- Summary Statistics
SELECT 'Sample Data Generation Complete' AS Status;

SELECT 
    'Weather Records' AS DataType,
    COUNT(*) AS RecordCount
FROM STG.WeatherData
UNION ALL
SELECT 
    'Soil Sensor Records',
    COUNT(*)
FROM STG.SoilSensorData
UNION ALL
SELECT 
    'Crop Production Records',
    COUNT(*)
FROM STG.CropData
UNION ALL
SELECT 
    'Livestock Records',
    COUNT(*)
FROM STG.LivestockData
UNION ALL
SELECT 
    'Farm Operations Records',
    COUNT(*)
FROM STG.FarmOperationsData
UNION ALL
SELECT 
    'Yield Analysis Records',
    COUNT(*)
FROM Analytics.CropYieldAnalysis
UNION ALL
SELECT 
    'Soil Health Records',
    COUNT(*)
FROM Analytics.SoilHealthMetrics
UNION ALL
SELECT 
    'Weather Impact Records',
    COUNT(*)
FROM Analytics.WeatherImpactAnalysis
UNION ALL
SELECT 
    'Sustainability Records',
    COUNT(*)
FROM Analytics.SustainabilityMetrics;

PRINT 'Agriculture Analytics sample data generation completed successfully!';
PRINT 'Generated data includes:';
PRINT '- 12 months of weather data for 8 farms';
PRINT '- Weekly soil sensor readings with nutrient analysis';
PRINT '- Crop production data with yield and quality metrics';
PRINT '- Livestock tracking with health and production data';
PRINT '- Farm operations with equipment and cost tracking';
PRINT '- Advanced analytics for yield, soil health, and sustainability';