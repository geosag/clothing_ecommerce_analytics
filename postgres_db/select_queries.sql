-- events
SELECT 
    id, 
    CASE 
        WHEN user_id = '' THEN NULL
        ELSE CAST(CAST(TRIM(user_id) AS NUMERIC) AS INTEGER)
    END AS user_id, 
    sequence_number,
    TRIM(session_id) AS session_id, 
    CASE 
        WHEN TRIM(created_at) = '' OR TRIM(created_at) IS NULL THEN NULL
        ELSE CAST(TRIM(created_at) AS TIMESTAMP)
    END AS created_at,
    TRIM(traffic_source) AS traffic_source,
    CASE 
        WHEN TRIM(event_type) = 'product' THEN CAST(TRIM(REPLACE(TRIM(uri), '/product/', '')) AS INTEGER)
        ELSE NULL
    END AS product_id,
    TRIM(event_type) AS event_type,
    LEAD(TRIM(event_type)) OVER (
        PARTITION BY TRIM(session_id)
        ORDER BY sequence_number
    ) AS next_event_type
FROM events;

-- users
SELECT 
    id,
    CASE
        WHEN TRIM(country) = 'España' THEN 'Spain'
        WHEN TRIM(country) = 'Deutschland' THEN 'Germany'
        WHEN TRIM(country) = 'Brasil' THEN 'Brazil'
        WHEN TRIM(country) = 'United States' THEN 'USA'
        WHEN TRIM(country) = 'United Kingdom' THEN 'UK'
        ELSE TRIM(country)
    END AS country
FROM users;

-- order_items
SELECT 
    id,
    order_id,
    user_id,
    product_id,
    inventory_item_id,
    TRIM(status) AS status,
    CASE 
        WHEN TRIM(created_at) = '' OR TRIM(created_at) IS NULL THEN NULL
        ELSE CAST(TRIM(created_at) AS TIMESTAMP)
    END AS created_at,
    CASE 
        WHEN TRIM(shipped_at) = '' OR TRIM(shipped_at) IS NULL THEN NULL
        ELSE CAST(TRIM(shipped_at) AS TIMESTAMP)
    END AS shipped_at,
    CASE 
        WHEN TRIM(delivered_at) = '' OR TRIM(delivered_at) IS NULL THEN NULL
        ELSE CAST(TRIM(delivered_at) AS TIMESTAMP)
    END AS delivered_at,
    CASE 
        WHEN TRIM(returned_at) = '' OR TRIM(returned_at) IS NULL THEN NULL
        ELSE CAST(TRIM(returned_at) AS TIMESTAMP)
    END AS returned_at,
    CAST(sale_price AS NUMERIC(10, 2)) AS sale_price
FROM order_items;

-- orders
SELECT 
    order_id,
    user_id,
    TRIM(status) AS status,
    TRIM(gender) AS gender,
    CASE 
        WHEN TRIM(created_at) = '' OR TRIM(created_at) IS NULL THEN NULL
	ELSE CAST(TRIM(created_at) AS TIMESTAMP)
    END AS created_at,
    CASE 
        WHEN TRIM(delivered_at) = '' OR TRIM(delivered_at) IS NULL THEN NULL
	ELSE CAST(TRIM(delivered_at) AS TIMESTAMP)
    END AS delivered_at
FROM orders;

-- distribution_centers
SELECT 
    id,
    TRIM(name) as name
FROM distribution_centers;

-- products
SELECT 
    id,
    CAST(cost AS NUMERIC(10, 2)) AS cost,
    TRIM(category) AS category,
    CASE
        WHEN TRIM(name) = '' THEN NULL
	ELSE TRIM(name)
    END AS name,
    CASE
        WHEN TRIM(brand) = '' THEN NULL
	ELSE TRIM(brand)
    END AS brand,
    CAST(retail_price AS NUMERIC(10, 2)) AS retail_price,
    distribution_center_id
FROM products;

-- inventory_items
SELECT 
    id
FROM inventory_items;