================================================================================
'''PROJECT       : DoorDash Delivery Time Prediction & Delay Analysis
    SCRIPT        : 01_data_profiling_and_quality_assessment.sql
    PLATFORM      : Microsoft SQL Server
    DATABASE      : DoorDash_Analytics
    PURPOSE       : Initial SQL data profiling and quality assessment before Python
                    exploratory data analysis and machine-learning preparation.

SOURCE TABLES:
    dbo.deliveries_train  - Training data, including delivery_minutes target
    dbo.deliveries_test   - Test data, excluding delivery_minutes target

NOTES:
    1. This script does not update or delete source records.
    2. Missing values and extreme observations are identified, not modified.
    3. Run sections in order and review the returned result sets.'''

--- CREATING DATABASE 

CREATE DATABASE DoorDash_Analytics;

USE DoorDash_Analytics;

-- SECTION 01 | DATABASE OBJECT INVENTORY
-- Confirm that both imported source tables exist in the current database.

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

-- =============================================================================
-- SECTION 02 | DATASET SIZE VALIDATION
-- Verify imported row counts. Expected: 8,000 training and 2,000 testing rows.
-- =============================================================================

SELECT
    'Training' AS dataset,
    COUNT(*) AS total_records
FROM dbo.deliveries_train

UNION ALL

SELECT
    'Testing',
    COUNT(*)
FROM dbo.deliveries_test;

-- =============================================================================
-- SECTION 03 | INITIAL DATA PREVIEW
-- Inspect sample records and confirm the imported column values.
-- =============================================================================

SELECT TOP 10 *
FROM dbo.deliveries_train;

SELECT TOP 10 *
FROM dbo.deliveries_test;


-- =============================================================================
-- SECTION 04 | MISSING-VALUE SUMMARY
-- Compare missing courier-trip and weather values across train and test.
-- NULLs are retained; no imputation is performed in this script.
-- =============================================================================

SELECT
    'Training' AS dataset,
    COUNT(*) AS total_records,

    SUM(CASE WHEN courier_trips_completed IS NULL
        THEN 1 ELSE 0 END) AS missing_courier_trips,

    SUM(CASE WHEN weather IS NULL
        THEN 1 ELSE 0 END) AS missing_weather

FROM dbo.deliveries_train

UNION ALL

SELECT
    'Testing',
    COUNT(*),

    SUM(CASE WHEN courier_trips_completed IS NULL
        THEN 1 ELSE 0 END),

    SUM(CASE WHEN weather IS NULL
        THEN 1 ELSE 0 END)

FROM dbo.deliveries_test;

-- =============================================================================
-- SECTION 05 | DUPLICATE ORDER-ID CHECK
-- Find order IDs that occur more than once in each dataset.
-- Expected result: zero rows for both queries.
-- =============================================================================

-- Training duplicate records
SELECT 
    COUNT(*) AS duplicate_records
FROM(
    SELECT *,
        ROW_NUMBER() OVER( PARTITION BY order_id ORDER BY order_id) as rn
    FROM dbo.deliveries_train
    ) AS duplicates
WHERE rn>1;

-- Testing duplicate records
SELECT
    COUNT(*) AS duplicate_records
FROM (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_id
        ) AS rn
    FROM dbo.deliveries_test
) AS duplicates
WHERE rn > 1;
    
-- =============================================================================
-- SECTION 06 | TRAIN-TEST ID OVERLAP CHECK
-- Check whether any order_id appears in both datasets.
-- Expected result: zero rows; overlap could indicate an incorrect data split.
-- =============================================================================

SELECT
    train.order_id
FROM dbo.deliveries_train AS train
INNER JOIN dbo.deliveries_test AS test
    ON train.order_id = test.order_id;

-- =============================================================================
-- SECTION 07 | COLUMN-LEVEL NULL AUDIT: TRAINING DATA
-- Count NULL values across every training column, including the target.
-- =============================================================================

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS missing_order_id,
    SUM(CASE WHEN order_placed_at IS NULL THEN 1 ELSE 0 END) AS missing_order_date,
    SUM(CASE WHEN restaurant_id IS NULL THEN 1 ELSE 0 END) AS missing_restaurant_id,
    SUM(CASE WHEN cuisine IS NULL THEN 1 ELSE 0 END) AS missing_cuisine,
    SUM(CASE WHEN restaurant_avg_prep_minutes IS NULL THEN 1 ELSE 0 END) AS missing_prep_time,
    SUM(CASE WHEN city_zone IS NULL THEN 1 ELSE 0 END) AS missing_city_zone,
    SUM(CASE WHEN distance_km IS NULL THEN 1 ELSE 0 END) AS missing_distance,
    SUM(CASE WHEN items_count IS NULL THEN 1 ELSE 0 END) AS missing_items,
    SUM(CASE WHEN order_subtotal IS NULL THEN 1 ELSE 0 END) AS missing_subtotal,
    SUM(CASE WHEN courier_vehicle IS NULL THEN 1 ELSE 0 END) AS missing_vehicle,
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END) AS missing_courier_trips,
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END) AS missing_weather,
    SUM(CASE WHEN delivery_minutes IS NULL THEN 1 ELSE 0 END) AS missing_delivery_time
FROM dbo.deliveries_train;


-- =============================================================================
-- SECTION 08 | RESTAURANT-LEVEL MISSING-VALUE ANALYSIS
-- Examine whether missing values are concentrated in specific restaurants.
-- Percentages normalize missing counts by each restaurant's order volume.
-- Restaurants with no missing values are excluded from these focused reports.
-- =============================================================================


-- Weather missingness by restaurant.

SELECT
    restaurant_id,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END)
        AS missing_weather,
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END)
        AS missing_courier_trips
FROM dbo.deliveries_train
GROUP BY restaurant_id
HAVING
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END) > 0
    OR
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END) > 0
ORDER BY total_orders DESC;


-- =============================================================================
-- SECTION 09 | CITY-ZONE-LEVEL MISSING-VALUE ANALYSIS
-- Compare missing weather and courier-trip counts across delivery zones.
-- Always interpret counts alongside total order volume.
-- =============================================================================

SELECT
    city_zone,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END)
        AS missing_weather,
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END)
        AS missing_courier_trips
FROM dbo.deliveries_train
GROUP BY city_zone
ORDER BY city_zone;

-- =============================================================================
-- SECTION 10 | OVERLAP BETWEEN MISSING ATTRIBUTES
-- Partition records into both missing.
-- =============================================================================

SELECT
    COUNT(*) AS both_missing
FROM dbo.deliveries_train
WHERE weather IS NULL
AND courier_trips_completed IS NULL;

==============================================================================
--SECTION 11 | COURIER EXPERIENCE SUMMARY
--  Purpose:
--  Examine the minimum, maximum and average completed trips of couriers.
--  NULL values are excluded from the calculation.
==============================================================================

SELECT
    MIN(courier_trips_completed) AS min_trips,
    MAX(courier_trips_completed) AS max_trips,
    AVG(CAST(courier_trips_completed AS FLOAT)) AS avg_trips
FROM dbo.deliveries_train;

/*==============================================================================
  SECTION 12 | RESTAURANT-LEVEL MISSING-VALUE ANALYSIS
  Purpose:
  Identify restaurants with missing weather and courier-trip information.
  Missing percentages help compare restaurants with different order volumes.
==============================================================================*/

-- 12.1 Weather missingness by restaurant
SELECT
    restaurant_id,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END)
        AS missing_weather,
    CAST(
        100.0 * SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS missing_weather_pct
FROM dbo.deliveries_train
GROUP BY restaurant_id
HAVING SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END) > 0
ORDER BY missing_weather_pct DESC;


-- 12.2 Courier-trip missingness by restaurant
SELECT
    restaurant_id,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END)
        AS missing_courier_trips,
    CAST(
        100.0 * SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS missing_courier_pct
FROM dbo.deliveries_train
GROUP BY restaurant_id
HAVING SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END) > 0
ORDER BY missing_courier_pct DESC;


/*==============================================================================
  SECTION 13 | CITY-ZONE MISSING-VALUE ANALYSIS
  Purpose:
  Compare missing weather and courier-trip records across delivery zones.
  Record counts are shown alongside total orders for context.
==============================================================================*/

SELECT
    city_zone,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN weather IS NULL THEN 1 ELSE 0 END)
        AS missing_weather,
    SUM(CASE WHEN courier_trips_completed IS NULL THEN 1 ELSE 0 END)
        AS missing_courier_trips
FROM dbo.deliveries_train
GROUP BY city_zone
ORDER BY city_zone;


/*==============================================================================
  SECTION 14 | MISSING-VALUE OVERLAP ANALYSIS
  Purpose:
  Determine whether weather and courier-trip missing values occur in
  the same orders or in separate orders.
==============================================================================*/

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN weather IS NULL
         AND courier_trips_completed IS NULL
        THEN 1 ELSE 0
    END) AS both_missing,

    SUM(CASE
        WHEN weather IS NULL
         AND courier_trips_completed IS NOT NULL
        THEN 1 ELSE 0
    END) AS only_weather_missing,

    SUM(CASE
        WHEN weather IS NOT NULL
         AND courier_trips_completed IS NULL
        THEN 1 ELSE 0
    END) AS only_courier_missing,

    SUM(CASE
        WHEN weather IS NOT NULL
         AND courier_trips_completed IS NOT NULL
        THEN 1 ELSE 0
    END) AS neither_missing

FROM dbo.deliveries_train;


/*==============================================================================
  SECTION 15 | NUMERICAL FEATURE PROFILING
  Purpose:
  Examine the minimum, maximum and average values of numerical variables.
  This provides an initial understanding of feature ranges and distributions.
==============================================================================*/

SELECT
    MIN(distance_km) AS min_distance,
    MAX(distance_km) AS max_distance,
    AVG(distance_km) AS avg_distance,

    MIN(restaurant_avg_prep_minutes) AS min_prep_time,
    MAX(restaurant_avg_prep_minutes) AS max_prep_time,
    AVG(restaurant_avg_prep_minutes) AS avg_prep_time,

    MIN(order_subtotal) AS min_subtotal,
    MAX(order_subtotal) AS max_subtotal,
    AVG(order_subtotal) AS avg_subtotal,

    MIN(items_count) AS min_items,
    MAX(items_count) AS max_items,

    MIN(courier_trips_completed) AS min_courier_trips,
    MAX(courier_trips_completed) AS max_courier_trips,

    MIN(delivery_minutes) AS min_delivery,
    MAX(delivery_minutes) AS max_delivery,
    AVG(CAST(delivery_minutes AS FLOAT)) AS avg_delivery

FROM dbo.deliveries_train;


/*==============================================================================
  SECTION 16 | EXTREME-VALUE INVESTIGATION
  Purpose:
  Identify unusually high courier experience and delivery-time observations.
  These records require investigation, not automatic deletion.
==============================================================================*/

-- 16.1 Ten highest courier completed-trip counts
SELECT TOP 10
    order_id,
    courier_trips_completed
FROM dbo.deliveries_train
WHERE courier_trips_completed IS NOT NULL
ORDER BY courier_trips_completed DESC;


-- 16.2 Ten longest delivery durations
SELECT TOP 10
    order_id,
    distance_km,
    delivery_minutes
FROM dbo.deliveries_train
ORDER BY delivery_minutes DESC;


/*==============================================================================
  SECTION 17 | NUMERICAL BUSINESS-RULE VALIDATION
  Purpose:
  Identify records containing non-positive values in fields expected to
  contain positive values.

  Expected result: zero rows based on the completed validation.
==============================================================================*/

SELECT *
FROM dbo.deliveries_train
WHERE distance_km <= 0
   OR restaurant_avg_prep_minutes <= 0
   OR items_count <= 0
   OR order_subtotal <= 0
   OR courier_trips_completed < 0
   OR delivery_minutes <= 0;


/*==============================================================================
  FINAL SUMMARY & KEY FINDINGS
  PROJECT: DoorDash Delivery Time Prediction

  1. DATASET OVERVIEW
     - Training records: 8,000
     - Testing records : 2,000

  2. DATA QUALITY
     - No duplicate order IDs found.
     - No train-test ID overlap found.
     - No invalid numerical records identified.

  3. MISSING VALUES
     - Weather: 228 (2.85%)
     - Courier trips: 329 (4.11%)
     - Both missing: 16 records.
     - No missing-value imputation performed.

  4. KEY NUMERICAL FINDINGS
     - Average delivery time: 32.05 minutes.
     - Maximum delivery time: 139 minutes.
     - Maximum delivery distance: 13.30 km.
     - Maximum courier trips: 45,151.

  5. DATA HANDLING
     - Original datasets preserved.
     - Extreme values retained for further investigation.
     - No records deleted.

  6. NEXT PHASE
     - Python EDA and visualization.
     - Missing-value treatment.
     - Outlier analysis and feature engineering.
     - Linear Regression and XGBoost modelling.
     - Power BI dashboard.

  CONCLUSION:
  Initial SQL data profiling and quality assessment completed.
  The datasets are ready for further Python-based analysis and preprocessing.

==============================================================================*/
