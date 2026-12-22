-- QUERY 1: Category performance (sales revenue, units and transactions)
SELECT c.category_name,
       SUM(s.quantity * s.unit_price_rupees) AS revenue_rupees,
       SUM(s.quantity) AS units_sold,
       COUNT(DISTINCT s.sale_id) AS transactions
FROM sales s
JOIN products p ON p.product_id = s.product_id
JOIN categories c ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY revenue_rupees DESC;

-- QUERY 2: Product performance, including products with zero sales
SELECT p.product_name,
       c.category_name,
       COALESCE(SUM(s.quantity * s.unit_price_rupees), 0) AS revenue_rupees,
       COALESCE(SUM(s.quantity), 0) AS units_sold,
       COUNT(s.sale_id) AS transactions
FROM products p
JOIN categories c ON c.category_id = p.category_id
LEFT JOIN sales s ON s.product_id = p.product_id
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY revenue_rupees DESC, p.product_name;

-- QUERY 3: Region performance; NULL region is displayed as 'Unknown'
SELECT COALESCE(region, 'Unknown') AS region,
       SUM(quantity * unit_price_rupees) AS revenue_rupees,
       SUM(quantity) AS units_sold,
       COUNT(*) AS transactions
FROM sales
GROUP BY COALESCE(region, 'Unknown')
ORDER BY revenue_rupees DESC;

-- QUERY 4: Monthly sales trend
SELECT substr(sale_date, 1, 7) AS sales_month,
       SUM(quantity * unit_price_rupees) AS revenue_rupees,
       SUM(quantity) AS units_sold,
       COUNT(*) AS transactions
FROM sales
GROUP BY substr(sale_date, 1, 7)
ORDER BY sales_month;

-- QUERY 5: Customer performance
SELECT customer_name,
       SUM(quantity * unit_price_rupees) AS revenue_rupees,
       SUM(quantity) AS units_sold,
       COUNT(*) AS transactions
FROM sales
GROUP BY customer_name
ORDER BY revenue_rupees DESC;

-- RECONCILIATION CHECK: category and product totals must both equal raw sales total
SELECT
    (SELECT SUM(quantity * unit_price_rupees) FROM sales) AS raw_sales_total_rupees,
    (SELECT SUM(category_revenue) FROM (
        SELECT SUM(s.quantity * s.unit_price_rupees) AS category_revenue
        FROM sales s JOIN products p ON p.product_id = s.product_id
        JOIN categories c ON c.category_id = p.category_id
        GROUP BY c.category_id
    )) AS category_report_total_rupees,
    (SELECT SUM(product_revenue) FROM (
        SELECT COALESCE(SUM(s.quantity * s.unit_price_rupees), 0) AS product_revenue
        FROM products p LEFT JOIN sales s ON s.product_id = p.product_id
        GROUP BY p.product_id
    )) AS product_report_total_rupees;
