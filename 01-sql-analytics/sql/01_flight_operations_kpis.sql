
-- Project 01: Airline Operations SQL Analytics
-- Purpose: Calculate key airline operational KPIs.
-- Dataset: Synthetic airline operations CSV.

-- KPI 1: Total flights
SELECT
    COUNT(*) AS total_flights
FROM airline_operations;

-- KPI 2: Total passengers
SELECT
    SUM(passenger_count) AS total_passengers
FROM airline_operations;

-- KPI 3: Average departure delay
SELECT
    ROUND(AVG(delay_minutes), 2) AS average_delay_minutes
FROM airline_operations
WHERE cancellation_flag = 0;

-- KPI 4: Delayed flights
SELECT
    COUNT(*) AS delayed_flights
FROM airline_operations
WHERE delay_minutes > 0
  AND cancellation_flag = 0;

-- KPI 5: On-time performance
SELECT
    ROUND(
        100.0 * SUM(
            CASE
                WHEN delay_minutes <= 15
                 AND cancellation_flag = 0 THEN 1
                ELSE 0
            END
        ) / NULLIF(
            SUM(CASE WHEN cancellation_flag = 0 THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS on_time_performance_pct
FROM airline_operations;
