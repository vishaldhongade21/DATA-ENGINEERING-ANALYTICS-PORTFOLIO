
-- Project 01: Airline Operations Analytics
-- Database: PostgreSQL
-- Purpose: Create the table for synthetic airline flight data.

CREATE TABLE IF NOT EXISTS airline_operations (
    flight_id VARCHAR(20) PRIMARY KEY,
    flight_date DATE NOT NULL,
    airline_code VARCHAR(10) NOT NULL,
    origin VARCHAR(10) NOT NULL,
    destination VARCHAR(10) NOT NULL,
    aircraft_type VARCHAR(20),
    scheduled_departure TIME,
    actual_departure TIME,
    scheduled_arrival TIME,
    actual_arrival TIME,
    delay_minutes INTEGER DEFAULT 0,
    cancellation_flag SMALLINT DEFAULT 0,
    passenger_count INTEGER DEFAULT 0,
    route_distance_km INTEGER,
    delay_reason VARCHAR(50),

    CONSTRAINT chk_delay_nonnegative
        CHECK (delay_minutes >= 0),

    CONSTRAINT chk_cancellation_flag
        CHECK (cancellation_flag IN (0, 1)),

    CONSTRAINT chk_passenger_count
        CHECK (passenger_count >= 0)
);

-- Indexes for common analytical queries
CREATE INDEX IF NOT EXISTS idx_airline_flight_date
    ON airline_operations(flight_date);

CREATE INDEX IF NOT EXISTS idx_airline_route
    ON airline_operations(origin, destination);

CREATE INDEX IF NOT EXISTS idx_airline_code
    ON airline_operations(airline_code);
