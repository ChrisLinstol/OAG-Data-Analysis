-- ================================
-- Airline Monthly Seats & Flights
-- ================================
-- Business Logic:
-- 1. The OAG dataset is already at "flight instance" granularity (each row = one scheduled flight, we suppose as airlines reuse codes).
-- 2. Airlines often reuse flight numbers on the same day, so deduping by flight_date + fltno would
--    incorrectly collapse multiple real flights into one.
-- 3. Instead, we trust OAG rows as unique and only filter down to *operating flights* (operating = 'O'),
--    to remove codeshares or marketing-only rows.
-- 4. We then aggregate at airline + month level to get:
--    - Seat totals (by cabin class and total by month).
--    - Number of operated flights (row count by month).
-- ================================

SELECT
    carrier_code,   -- Short airline code (e.g., AA = American Airlines, DL = Delta)
    carrier_name,   -- Airline name (full text, for readability)

    -- Convert the flight_date into a "Year-Month" format (e.g., '2025-01')
    -- This lets us group the results by calendar month.
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM') AS year_month,

    -- =============================
    -- Seat totals (all operating flights only)
    -- =============================

    -- Total seats available across all flights in this month
    SUM(CAST(total_seats AS INTEGER)) AS total_seats,

    -- Economy seats
    SUM(CAST(economy_class_seats AS INTEGER)) AS economy_seats,

    -- Economy Plus seats
    SUM(CAST(economy_plus_class_seats AS INTEGER)) AS economy_plus_seats,

    -- Premium Economy seats
    SUM(CAST(premium_economy_class_seats AS INTEGER)) AS premium_economy_seats,

    -- Business Class seats

    SUM(CAST(business_class_seats AS INTEGER)) AS business_seats,

    -- First Class seats
    SUM(CAST(first_class_seats AS INTEGER)) AS first_class_seats,

    -- =============================
    -- Flight counts
    -- =============================

    -- Number of operated flights in this month.
    -- Each row in the data represents one operated flight instance.
    COUNT(*) AS operated_flight_count

FROM "OAG Data".linstol_usa_sep24_aug25

WHERE
    -- Analysis time window (adjustable)
    flight_date BETWEEN '2025-01-01' AND '2025-08-30'

    -- Filter to specific airline(s). Example here = American Airlines (AA).
    -- This can be extended to multiple carriers by listing more codes.
    AND carrier_code = 'AA'

    -- Only keep flights that actually operated ("O").
    AND operating = 'O'

-- Group results at airline + month level
GROUP BY
    carrier_code,
    carrier_name,
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM')

-- Sort output for readability
ORDER BY
    carrier_name,
    year_month;