-- =============================================
-- Agriculture Analytics Database Creation Script
-- Comprehensive database for agriculture analytics, food safety, and sustainability
-- =============================================

USE master;
GO

-- Create database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'AgricultureAnalyticsDB')
BEGIN
    CREATE DATABASE AgricultureAnalyticsDB
    ON (
        NAME = 'AgricultureAnalyticsDB',
        FILENAME = 'C:\Database\AgricultureAnalyticsDB.mdf',
        SIZE = 1GB,
        MAXSIZE = 100GB,
        FILEGROWTH = 100MB
    )
    LOG ON (
        NAME = 'AgricultureAnalyticsDB_Log',
        FILENAME = 'C:\Database\AgricultureAnalyticsDB_Log.ldf',
        SIZE = 100MB,
        MAXSIZE = 10GB,
        FILEGROWTH = 10MB
    );
END
GO

USE AgricultureAnalyticsDB;
GO

-- =============================================
-- Create Schemas for Data Organization
-- =============================================

-- Main business data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Main')
    EXEC('CREATE SCHEMA Main');
GO

-- Staging data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'STG')
    EXEC('CREATE SCHEMA STG');
GO

-- Logging and audit schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'LOG')
    EXEC('CREATE SCHEMA LOG');
GO

-- Reference data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'REF')
    EXEC('CREATE SCHEMA REF');
GO

-- =============================================
-- Reference Tables
-- =============================================

-- Farm Types Reference
CREATE TABLE REF.FarmTypes (
    FarmTypeID INT IDENTITY(1,1) PRIMARY KEY,
    FarmTypeName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500),
    Category NVARCHAR(50), -- Crop, Livestock, Mixed, Organic, etc.
    SustainabilityRating INT CHECK (SustainabilityRating BETWEEN 1 AND 5),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Crop Types Reference
CREATE TABLE REF.CropTypes (
    CropTypeID INT IDENTITY(1,1) PRIMARY KEY,
    CropName NVARCHAR(100) NOT NULL,
    ScientificName NVARCHAR(150),
    Category NVARCHAR(50), -- Grain, Vegetable, Fruit, etc.
    GrowingSeason NVARCHAR(50),
    WaterRequirement NVARCHAR(50), -- Low, Medium, High
    SoilType NVARCHAR(100),
    ClimateZone NVARCHAR(50),
    AverageYieldPerAcre DECIMAL(10,2),
    NutritionalValue NVARCHAR(MAX), -- JSON format
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Equipment Types Reference
CREATE TABLE REF.EquipmentTypes (
    EquipmentTypeID INT IDENTITY(1,1) PRIMARY KEY,
    EquipmentName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(50), -- Tractor, Harvester, Irrigation, etc.
    Manufacturer NVARCHAR(100),
    Model NVARCHAR(100),
    FuelType NVARCHAR(50),
    EmissionRating NVARCHAR(50),
    MaintenanceSchedule NVARCHAR(200),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Compliance Standards Reference
CREATE TABLE REF.ComplianceStandards (
    StandardID INT IDENTITY(1,1) PRIMARY KEY,
    StandardName NVARCHAR(100) NOT NULL,
    RegulatoryBody NVARCHAR(100), -- FDA, USDA, HACCP, etc.
    StandardType NVARCHAR(50), -- Food Safety, Environmental, Organic, etc.
    Requirements NVARCHAR(MAX), -- JSON format
    ComplianceLevel NVARCHAR(50),
    EffectiveDate DATE,
    ExpirationDate DATE,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- =============================================
-- Main Business Tables
-- =============================================

-- Farms Master Table
CREATE TABLE Main.Farms (
    FarmID INT IDENTITY(1,1) PRIMARY KEY,
    FarmName NVARCHAR(200) NOT NULL,
    FarmTypeID INT FOREIGN KEY REFERENCES REF.FarmTypes(FarmTypeID),
    OwnerName NVARCHAR(200),
    Location GEOGRAPHY,
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    ZipCode NVARCHAR(20),
    Country NVARCHAR(50),
    TotalAcreage DECIMAL(10,2),
    CultivatedAcreage DECIMAL(10,2),
    OrganicCertified BIT DEFAULT 0,
    CertificationNumber NVARCHAR(100),
    SustainabilityScore DECIMAL(5,2),
    WaterSource NVARCHAR(100),
    SoilType NVARCHAR(100),
    ClimateZone NVARCHAR(50),
    EstablishedDate DATE,
    ContactPhone NVARCHAR(20),
    ContactEmail NVARCHAR(200),
    Website NVARCHAR(200),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Fields/Plots within Farms
CREATE TABLE Main.Fields (
    FieldID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    FieldName NVARCHAR(100) NOT NULL,
    FieldNumber NVARCHAR(50),
    Location GEOGRAPHY,
    Acreage DECIMAL(10,2),
    SoilType NVARCHAR(100),
    SoilPH DECIMAL(4,2),
    DrainageType NVARCHAR(50),
    IrrigationType NVARCHAR(50),
    SlopePercentage DECIMAL(5,2),
    ElevationFeet INT,
    LastSoilTest DATE,
    SoilTestResults NVARCHAR(MAX), -- JSON format
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Crop Plantings
CREATE TABLE Main.CropPlantings (
    PlantingID INT IDENTITY(1,1) PRIMARY KEY,
    FieldID INT FOREIGN KEY REFERENCES Main.Fields(FieldID),
    CropTypeID INT FOREIGN KEY REFERENCES REF.CropTypes(CropTypeID),
    PlantingDate DATE NOT NULL,
    ExpectedHarvestDate DATE,
    ActualHarvestDate DATE,
    SeedVariety NVARCHAR(100),
    SeedLotNumber NVARCHAR(100),
    PlantingMethod NVARCHAR(50), -- Direct Seeding, Transplant, etc.
    PlantingDensity DECIMAL(10,2), -- Plants per acre
    ExpectedYield DECIMAL(10,2),
    ActualYield DECIMAL(10,2),
    YieldUnit NVARCHAR(50), -- Bushels, Tons, etc.
    QualityGrade NVARCHAR(50),
    OrganicCertified BIT DEFAULT 0,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Farm Operations and Activities
CREATE TABLE Main.FarmOperations (
    OperationID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    FieldID INT FOREIGN KEY REFERENCES Main.Fields(FieldID),
    PlantingID INT FOREIGN KEY REFERENCES Main.CropPlantings(PlantingID),
    OperationType NVARCHAR(100) NOT NULL, -- Planting, Fertilizing, Harvesting, etc.
    OperationDate DATE NOT NULL,
    StartTime TIME,
    EndTime TIME,
    Duration AS DATEDIFF(MINUTE, StartTime, EndTime),
    EquipmentUsed NVARCHAR(200),
    OperatorName NVARCHAR(100),
    MaterialsUsed NVARCHAR(MAX), -- JSON format
    Quantity DECIMAL(10,2),
    Unit NVARCHAR(50),
    Cost MONEY,
    WeatherConditions NVARCHAR(200),
    SoilConditions NVARCHAR(200),
    Notes NVARCHAR(MAX),
    GPSCoordinates GEOGRAPHY,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- Equipment Management
CREATE TABLE Main.Equipment (
    EquipmentID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    EquipmentTypeID INT FOREIGN KEY REFERENCES REF.EquipmentTypes(EquipmentTypeID),
    SerialNumber NVARCHAR(100),
    PurchaseDate DATE,
    PurchasePrice MONEY,
    CurrentValue MONEY,
    WarrantyExpiration DATE,
    LastMaintenanceDate DATE,
    NextMaintenanceDate DATE,
    MaintenanceHistory NVARCHAR(MAX), -- JSON format
    FuelConsumption DECIMAL(10,2), -- Gallons per hour
    EmissionLevel DECIMAL(10,2),
    OperatingHours DECIMAL(10,2),
    Status NVARCHAR(50), -- Active, Maintenance, Retired
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- IoT Sensor Data
CREATE TABLE Main.SensorData (
    SensorDataID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SensorID NVARCHAR(100) NOT NULL,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    FieldID INT FOREIGN KEY REFERENCES Main.Fields(FieldID),
    SensorType NVARCHAR(50), -- Soil Moisture, Temperature, pH, etc.
    ReadingTimestamp DATETIME2 NOT NULL,
    Value DECIMAL(10,4),
    Unit NVARCHAR(20),
    Location GEOGRAPHY,
    BatteryLevel DECIMAL(5,2),
    SignalStrength INT,
    DataQuality NVARCHAR(20), -- Good, Fair, Poor
    AlertTriggered BIT DEFAULT 0,
    AlertThreshold DECIMAL(10,4),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Weather Data
CREATE TABLE Main.WeatherData (
    WeatherDataID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    RecordDate DATE NOT NULL,
    RecordTime TIME,
    Temperature DECIMAL(5,2), -- Fahrenheit
    Humidity DECIMAL(5,2), -- Percentage
    Precipitation DECIMAL(5,2), -- Inches
    WindSpeed DECIMAL(5,2), -- MPH
    WindDirection NVARCHAR(10), -- N, NE, E, etc.
    BarometricPressure DECIMAL(6,2),
    SolarRadiation DECIMAL(8,2),
    SoilTemperature DECIMAL(5,2),
    EvapotranspirationRate DECIMAL(5,2),
    GrowingDegreeDays DECIMAL(6,2),
    WeatherStation NVARCHAR(100),
    DataSource NVARCHAR(100), -- API, Local Station, etc.
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Supply Chain Tracking
CREATE TABLE Main.SupplyChainEvents (
    EventID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TrackingNumber NVARCHAR(100) NOT NULL,
    PlantingID INT FOREIGN KEY REFERENCES Main.CropPlantings(PlantingID),
    EventType NVARCHAR(100), -- Harvest, Processing, Packaging, Shipping, etc.
    EventDate DATETIME2 NOT NULL,
    Location NVARCHAR(200),
    Facility NVARCHAR(200),
    BatchNumber NVARCHAR(100),
    Quantity DECIMAL(10,2),
    Unit NVARCHAR(50),
    Temperature DECIMAL(5,2),
    Humidity DECIMAL(5,2),
    QualityCheck BIT DEFAULT 0,
    QualityResults NVARCHAR(MAX), -- JSON format
    Certifications NVARCHAR(200),
    ResponsibleParty NVARCHAR(200),
    NextDestination NVARCHAR(200),
    EstimatedArrival DATETIME2,
    Notes NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Food Safety Compliance
CREATE TABLE Main.FoodSafetyCompliance (
    ComplianceID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    StandardID INT FOREIGN KEY REFERENCES REF.ComplianceStandards(StandardID),
    ComplianceDate DATE NOT NULL,
    InspectorName NVARCHAR(200),
    InspectionType NVARCHAR(100),
    ComplianceStatus NVARCHAR(50), -- Compliant, Non-Compliant, Conditional
    Score DECIMAL(5,2),
    MaxScore DECIMAL(5,2),
    Violations NVARCHAR(MAX), -- JSON format
    CorrectiveActions NVARCHAR(MAX), -- JSON format
    FollowUpDate DATE,
    CertificateNumber NVARCHAR(100),
    ExpirationDate DATE,
    AuditReport NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- Sustainability Metrics
CREATE TABLE Main.SustainabilityMetrics (
    MetricID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT FOREIGN KEY REFERENCES Main.Farms(FarmID),
    MetricDate DATE NOT NULL,
    WaterUsage DECIMAL(12,2), -- Gallons
    EnergyConsumption DECIMAL(12,2), -- kWh
    FuelConsumption DECIMAL(10,2), -- Gallons
    CarbonFootprint DECIMAL(12,2), -- CO2 equivalent
    SoilHealthIndex DECIMAL(5,2),
    BiodiversityScore DECIMAL(5,2),
    WasteGenerated DECIMAL(10,2), -- Tons
    WasteRecycled DECIMAL(10,2), -- Tons
    ChemicalUsage DECIMAL(10,2), -- Pounds
    OrganicMaterialUsage DECIMAL(10,2), -- Tons
    RenewableEnergyUsage DECIMAL(10,2), -- kWh
    WaterConservationSavings DECIMAL(10,2), -- Gallons
    SustainabilityScore DECIMAL(5,2),
    ESGRating NVARCHAR(10), -- A+, A, B+, etc.
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Staging Tables for Data Processing
-- =============================================

-- Staging table for farm operations data
CREATE TABLE STG.FarmOperations_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Staging table for sensor data
CREATE TABLE STG.SensorData_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Staging table for weather data
CREATE TABLE STG.WeatherData_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Staging table for supply chain data
CREATE TABLE STG.SupplyChainEvents_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Logging and Audit Tables
-- =============================================

-- Package execution logging
CREATE TABLE LOG.PackageExecution (
    ExecutionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    PackageName NVARCHAR(200) NOT NULL,
    ExecutionStatus NVARCHAR(50) NOT NULL,
    StartTime DATETIME2 NOT NULL,
    EndTime DATETIME2,
    Duration AS DATEDIFF(SECOND, StartTime, EndTime),
    RecordsProcessed BIGINT,
    ErrorCount INT DEFAULT 0,
    WarningCount INT DEFAULT 0,
    ErrorMessage NVARCHAR(MAX),
    ServerName NVARCHAR(100),
    UserName NVARCHAR(100),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Data quality monitoring
CREATE TABLE LOG.DataQualityMetrics (
    MetricID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(200) NOT NULL,
    MetricDate DATE NOT NULL,
    TotalRecords BIGINT,
    ValidRecords BIGINT,
    InvalidRecords BIGINT,
    DuplicateRecords BIGINT,
    NullValueCount BIGINT,
    DataQualityScore DECIMAL(5,2),
    Issues NVARCHAR(MAX), -- JSON format
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Indexes for Performance Optimization
-- =============================================

-- Farms table indexes
CREATE NONCLUSTERED INDEX IX_Farms_Location ON Main.Farms (Location);
CREATE NONCLUSTERED INDEX IX_Farms_FarmType ON Main.Farms (FarmTypeID);
CREATE NONCLUSTERED INDEX IX_Farms_State ON Main.Farms (State);

-- Fields table indexes
CREATE NONCLUSTERED INDEX IX_Fields_FarmID ON Main.Fields (FarmID);
CREATE NONCLUSTERED INDEX IX_Fields_Location ON Main.Fields (Location);

-- Crop plantings indexes
CREATE NONCLUSTERED INDEX IX_CropPlantings_FieldID ON Main.CropPlantings (FieldID);
CREATE NONCLUSTERED INDEX IX_CropPlantings_CropType ON Main.CropPlantings (CropTypeID);
CREATE NONCLUSTERED INDEX IX_CropPlantings_PlantingDate ON Main.CropPlantings (PlantingDate);

-- Farm operations indexes
CREATE NONCLUSTERED INDEX IX_FarmOperations_FarmID ON Main.FarmOperations (FarmID);
CREATE NONCLUSTERED INDEX IX_FarmOperations_Date ON Main.FarmOperations (OperationDate);
CREATE NONCLUSTERED INDEX IX_FarmOperations_Type ON Main.FarmOperations (OperationType);

-- Sensor data indexes
CREATE NONCLUSTERED INDEX IX_SensorData_FarmID ON Main.SensorData (FarmID);
CREATE NONCLUSTERED INDEX IX_SensorData_Timestamp ON Main.SensorData (ReadingTimestamp);
CREATE NONCLUSTERED INDEX IX_SensorData_SensorType ON Main.SensorData (SensorType);

-- Weather data indexes
CREATE NONCLUSTERED INDEX IX_WeatherData_FarmID ON Main.WeatherData (FarmID);
CREATE NONCLUSTERED INDEX IX_WeatherData_Date ON Main.WeatherData (RecordDate);

-- Supply chain indexes
CREATE NONCLUSTERED INDEX IX_SupplyChain_TrackingNumber ON Main.SupplyChainEvents (TrackingNumber);
CREATE NONCLUSTERED INDEX IX_SupplyChain_PlantingID ON Main.SupplyChainEvents (PlantingID);
CREATE NONCLUSTERED INDEX IX_SupplyChain_EventDate ON Main.SupplyChainEvents (EventDate);

-- =============================================
-- Views for Common Queries
-- =============================================

-- Farm overview with key metrics
CREATE VIEW Main.vw_FarmOverview AS
SELECT 
    f.FarmID,
    f.FarmName,
    ft.FarmTypeName,
    f.TotalAcreage,
    f.CultivatedAcreage,
    f.OrganicCertified,
    f.SustainabilityScore,
    f.State,
    f.Country,
    COUNT(DISTINCT fd.FieldID) as TotalFields,
    COUNT(DISTINCT cp.PlantingID) as ActivePlantings,
    AVG(sm.SustainabilityScore) as AvgSustainabilityScore
FROM Main.Farms f
LEFT JOIN REF.FarmTypes ft ON f.FarmTypeID = ft.FarmTypeID
LEFT JOIN Main.Fields fd ON f.FarmID = fd.FarmID
LEFT JOIN Main.CropPlantings cp ON fd.FieldID = cp.FieldID AND cp.IsActive = 1
LEFT JOIN Main.SustainabilityMetrics sm ON f.FarmID = sm.FarmID 
    AND sm.MetricDate >= DATEADD(MONTH, -12, GETDATE())
WHERE f.IsActive = 1
GROUP BY f.FarmID, f.FarmName, ft.FarmTypeName, f.TotalAcreage, f.CultivatedAcreage,
         f.OrganicCertified, f.SustainabilityScore, f.State, f.Country;
GO

-- Current crop status
CREATE VIEW Main.vw_CurrentCropStatus AS
SELECT 
    cp.PlantingID,
    f.FarmName,
    fd.FieldName,
    ct.CropName,
    cp.PlantingDate,
    cp.ExpectedHarvestDate,
    cp.ExpectedYield,
    cp.YieldUnit,
    DATEDIFF(DAY, cp.PlantingDate, GETDATE()) as DaysFromPlanting,
    CASE 
        WHEN cp.ActualHarvestDate IS NOT NULL THEN 'Harvested'
        WHEN GETDATE() > cp.ExpectedHarvestDate THEN 'Overdue'
        WHEN DATEDIFF(DAY, GETDATE(), cp.ExpectedHarvestDate) <= 30 THEN 'Ready Soon'
        ELSE 'Growing'
    END as CropStatus
FROM Main.CropPlantings cp
INNER JOIN Main.Fields fd ON cp.FieldID = fd.FieldID
INNER JOIN Main.Farms f ON fd.FarmID = f.FarmID
INNER JOIN REF.CropTypes ct ON cp.CropTypeID = ct.CropTypeID
WHERE cp.IsActive = 1;
GO

PRINT 'Agriculture Analytics Database created successfully!';
PRINT 'Database includes comprehensive tables for:';
PRINT '- Farm and field management';
PRINT '- Crop planning and tracking';
PRINT '- Equipment and operations management';
PRINT '- IoT sensor and weather data';
PRINT '- Supply chain traceability';
PRINT '- Food safety compliance';
PRINT '- Sustainability metrics and ESG reporting';
PRINT '- Data staging and logging infrastructure';
GO