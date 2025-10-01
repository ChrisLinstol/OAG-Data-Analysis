-- ================================
-- Airline Monthly Seats & Flights
-- ================================
-- Business Logic:
-- 1. The OAG dataset is already at "flight instance" granularity (each row = one scheduled flight).
-- 2. Airlines often reuse flight numbers on the same day, so deduping by flight_date + fltno
--    would incorrectly collapse multiple real flights into one.
-- 3. Here we are NOT filtering by operating = 'O', meaning the results include all flights:
--    - Operating flights
--    - Codeshares
--    - Marketing-only records
-- ================================

SELECT
    carrier_code,   -- Airline code (e.g., AA)
    carrier_name,   -- Airline name

    -- Extract Year-Month from flight_date
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM') AS year_month,

    -- Seat totals
    SUM(CAST(total_seats AS INTEGER)) AS total_seats,
    SUM(CAST(economy_class_seats AS INTEGER)) AS economy_seats,
    SUM(CAST(economy_plus_class_seats AS INTEGER)) AS economy_plus_seats,
    SUM(CAST(premium_economy_class_seats AS INTEGER)) AS premium_economy_seats,
    SUM(CAST(business_class_seats AS INTEGER)) AS business_seats,
    SUM(CAST(first_class_seats AS INTEGER)) AS first_class_seats

FROM "OAG Data".linstol_usa_sep24_aug25
WHERE
    flight_date BETWEEN '2025-01-01' AND '2025-08-30'
    AND carrier_code = 'AA'

GROUP BY
    carrier_code,
    carrier_name,
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM')

ORDER BY
    carrier_name,
    year_month;
