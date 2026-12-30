-- 1. Order status distribution
SELECT order_status, COUNT(*) AS total_orders
FROM staging.orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 2. Total product revenue
SELECT SUM(total_product_revenue) AS total_revenue
FROM staging.orders;

-- 3. Top 10 product categories
SELECT
    p.product_category_name_english AS category,
    SUM(oi.price) AS total_revenue
FROM staging.order_items oi
JOIN staging.products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- 4. Average delivery time
SELECT ROUND(AVG(delivery_days), 2) AS average_delivery_days
FROM staging.orders
WHERE delivery_days IS NOT NULL;

-- 5. Top 10 sellers
SELECT
    seller_id,
    SUM(price) AS total_revenue
FROM staging.order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- 6. Monthly revenue
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    SUM(total_product_revenue) AS monthly_revenue
FROM staging.orders
GROUP BY 1
ORDER BY 1;

-- 7. Payment method analysis
SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    SUM(payment_value) AS total_payment
FROM staging.payments
GROUP BY payment_type
ORDER BY total_payment DESC;

-- 8. Average customer review
SELECT
    AVG(review_score) AS average_review_score,
    COUNT(*) AS total_reviews
FROM staging.reviews;