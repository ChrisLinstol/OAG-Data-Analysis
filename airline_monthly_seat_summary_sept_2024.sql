SELECT
    carrier_code,  -- Airline code (e.g. AA = American, DL = Delta, etc.)
    carrier_name,  -- Airline name for readability

    -- Convert flight_date (stored as text) into a date, then extract year + month in YYYY-MM format
    -- This allows us to group by "airline-month" instead of individual days
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM') AS year_month,

    -- =========================
    -- Seat totals by cabin class
    -- =========================
    SUM(CAST(total_seats AS INTEGER)) AS total_seats_raw,
    TO_CHAR(SUM(CAST(total_seats AS INTEGER)), 'FM999,999,999') AS total_seats_formatted,

    SUM(CAST(economy_class_seats AS INTEGER)) AS economy_seats_raw,
    TO_CHAR(SUM(CAST(economy_class_seats AS INTEGER)), 'FM999,999,999') AS economy_seats_formatted,

    SUM(CAST(economy_plus_class_seats AS INTEGER)) AS economy_plus_seats_raw,
    TO_CHAR(SUM(CAST(economy_plus_class_seats AS INTEGER)), 'FM999,999,999') AS economy_plus_seats_formatted,

    SUM(CAST(premium_economy_class_seats AS INTEGER)) AS premium_economy_seats_raw,
    TO_CHAR(SUM(CAST(premium_economy_class_seats AS INTEGER)), 'FM999,999,999') AS premium_economy_seats_formatted,

    SUM(CAST(business_class_seats AS INTEGER)) AS business_seats_raw,
    TO_CHAR(SUM(CAST(business_class_seats AS INTEGER)), 'FM999,999,999') AS business_seats_formatted,

    SUM(CAST(first_class_seats AS INTEGER)) AS first_class_seats_raw,
    TO_CHAR(SUM(CAST(first_class_seats AS INTEGER)), 'FM999,999,999') AS first_class_seats_formatted,

    -- =========================
    -- Unique flights count
    -- =========================
    --   - flight_date || '_' || fltno creates a unique string like "2024-09-10_1234"
    --   - DISTINCT ensures each flight number on each date is counted once
    --   - COUNT(...) gives the number of unique flights for that airline in that month
    COUNT(DISTINCT flight_date || '_' || fltno) AS unique_flights_raw,
    TO_CHAR(COUNT(DISTINCT flight_date || '_' || fltno), 'FM999,999,999') AS unique_flights_formatted

FROM "OAG Data".linstol_usa_sep24_aug25

WHERE
    -- Only keep flights in September 2024 (testing scope)
    flight_date BETWEEN '2024-09-01' AND '2024-09-30'

    -- Only include 4 specific airlines (American, Copa, Delta, Aeroméxico)
    AND carrier_code IN ('AA', 'CM', 'DL', 'AM')

    -- Only count rows where operating = 'O'
    -- This filters out codeshares and marketing carriers, keeping only true operating flights
    AND operating = 'O'

-- Group by airline code, name, and year_month (so each row = one airline-month)
GROUP BY
    carrier_code,
    carrier_name,
    TO_CHAR(TO_DATE(flight_date, 'YYYY-MM-DD'), 'YYYY-MM')

-- Sort results alphabetically by airline, then by month
ORDER BY
    carrier_name,
    year_month;
