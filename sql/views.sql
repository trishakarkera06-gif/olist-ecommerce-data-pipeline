-- Main sales analysis view

CREATE OR REPLACE VIEW staging.vw_sales_analysis AS
SELECT
    f.order_id,
    f.order_item_id,
    f.order_date,
    d.year,
    d.month,
    c.customer_city,
    c.customer_state,
    p.product_category_name_english AS category,
    s.seller_city,
    f.price,
    f.freight_value,
    f.total_item_cost,
    s.seller_state
FROM staging.fact_order_items f
JOIN staging.dim_customers c
    ON f.customer_id = c.customer_id
JOIN staging.dim_products p
    ON f.product_id = p.product_id
JOIN staging.dim_sellers s
    ON f.seller_id = s.seller_id
JOIN staging.dim_date d
    ON f.order_date = d.order_date;

    -- Monthly sales analysis
CREATE OR REPLACE VIEW staging.vw_monthly_sales AS
SELECT
    year,
    month,
    SUM(price) AS total_revenue,
    SUM(freight_value) AS total_freight,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items
FROM staging.vw_sales_analysis
GROUP BY year, month;


-- Product category sales
CREATE OR REPLACE VIEW staging.vw_category_sales AS
SELECT
    category,
    SUM(price) AS total_revenue,
    SUM(freight_value) AS total_freight,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items
FROM staging.vw_sales_analysis
GROUP BY category;


-- Seller performance
CREATE OR REPLACE VIEW staging.vw_seller_performance AS
SELECT
    seller_city,
    seller_state,
    SUM(price) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM staging.vw_sales_analysis
GROUP BY seller_city, seller_state;

-- Customer, payment and review analysis

CREATE OR REPLACE VIEW staging.vw_powerbi_interactions AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_state,
    p.payment_type,
    p.payment_value,
    r.review_score
FROM staging.orders o
JOIN staging.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN staging.payments p
    ON o.order_id = p.order_id
LEFT JOIN (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM staging.reviews
    GROUP BY order_id
) r
    ON o.order_id = r.order_id;