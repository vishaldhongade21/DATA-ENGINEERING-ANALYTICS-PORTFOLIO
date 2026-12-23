
-- Project 01: Advanced Airline Operations Analytics
-- SQL dialect: PostgreSQL
-- Dataset table: airline_operations

-- 1. CTE: Calculate airline-level performance
WITH airline_performance AS (
    SELECT
        airline_code,
        COUNT(*) AS total_flights,
        ROUND(AVG(delay_minutes), 2) AS average_delay,
        SUM(passenger_count) AS total_passengers,
        SUM(
            CASE WHEN delay_minutes <= 15 THEN 1 ELSE 0 END
        ) AS on_time_flights
    FROM airline_operations
    WHERE cancellation_flag = 0
    GROUP BY airline_code
)
SELECT
    airline_code,
    total_flights,
    average_delay,
    total_passengers,
    ROUND(
        100.0 * on_time_flights / NULLIF(total_flights, 0),
        2
    ) AS on_time_percentage
FROM airline_performance
ORDER BY average_delay;


-- 2. Window function: Rank routes by average delay
WITH route_performance AS (
    SELECT
        origin,
        destination,
        COUNT(*) AS total_flights,
        ROUND(AVG(delay_minutes), 2) AS average_delay
    FROM airline_operations
    WHERE cancellation_flag = 0
    GROUP BY origin, destination
)
SELECT
    origin,
    destination,
    total_flights,
    average_delay,
    RANK() OVER (
        ORDER BY average_delay DESC
    ) AS delay_rank
FROM route_performance
ORDER BY delay_rank;


-- 3. Delay reason analysis
SELECT
    delay_reason,
    COUNT(*) AS delayed_flights,
    ROUND(AVG(delay_minutes), 2) AS average_delay
FROM airline_operations
WHERE cancellation_flag = 0
  AND delay_minutes > 0
GROUP BY delay_reason
ORDER BY delayed_flights DESC;


-- 4. Daily flight performance using a window function
WITH daily_performance AS (
    SELECT
        flight_date,
        COUNT(*) AS total_flights,
        ROUND(AVG(delay_minutes), 2) AS average_delay
    FROM airline_operations
    WHERE cancellation_flag = 0
    GROUP BY flight_date
)
SELECT
    flight_date,
    total_flights,
    average_delay,
    SUM(total_flights) OVER (
        ORDER BY flight_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_flights
FROM daily_performance
ORDER BY flight_date;


-- 5. Identify the top three delayed flights
SELECT
    flight_id,
    airline_code,
    origin,
    destination,
    delay_minutes,
    delay_reason,
    DENSE_RANK() OVER (
        ORDER BY delay_minutes DESC
    ) AS delay_rank
FROM airline_operations
WHERE cancellation_flag = 0
ORDER BY delay_rank
LIMIT 3;
