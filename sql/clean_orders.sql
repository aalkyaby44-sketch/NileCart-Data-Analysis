select * into clean_orders from stg_orders;
select * from clean_orders ;

update clean_orders set order_total =ltrim(rtrim(replace(replace(order_total,'EGP',''),',','')));

select order_total ,count(*) as n from clean_orders group by order_total order by n desc;
alter table clean_orders add clean_ship_governorate nvarchar (50);

update d set clean_ship_governorate =m.clean_value
from clean_orders d
left join map_governorate m
on ltrim (rtrim(lower(d.ship_governorate))) =m.raw_value;

select clean_ship_governorate , count(*) as n from clean_orders group by clean_ship_governorate order by n desc;
select shipping_fee , count(*) as n from clean_orders group by shipping_fee order by n desc;


ALTER TABLE clean_orders ADD clean_shipping_fee decimal(10,2);

UPDATE clean_orders
SET clean_shipping_fee =
    CASE
        WHEN LOWER(LTRIM(RTRIM(shipping_fee))) = 'free' THEN 0
        WHEN TRY_CAST(shipping_fee AS decimal(10,2)) < 0 THEN ABS(TRY_CAST(shipping_fee AS decimal(10,2)))
        ELSE TRY_CAST(shipping_fee AS decimal(10,2))
    END;

select * from clean_orders ;
ALTER TABLE clean_orders ADD clean_order_date date;

UPDATE clean_orders
SET clean_order_date = COALESCE(
    TRY_CONVERT(date, order_date, 23),    -- yyyy-mm-dd (وبتتعامل مع yyyy-mm-dd hh:mm:ss)
    TRY_CONVERT(date, order_date, 103),   -- dd/mm/yyyy
    TRY_CONVERT(date, order_date, 105),   -- dd-mm-yyyy
    TRY_CONVERT(date, order_date, 107)    -- Mar 07, 2026
);

ALTER TABLE clean_orders ADD clean_delivery_date date;

UPDATE clean_orders
SET clean_delivery_date = COALESCE(
    TRY_CONVERT(date, delivery_date, 23),
    TRY_CONVERT(date, delivery_date, 103),
    TRY_CONVERT(date, delivery_date, 105),
    TRY_CONVERT(date, delivery_date, 107)
);

select  payment_method,count (*) as n  from clean_orders group by payment_method order by n desc;

DROP TABLE IF EXISTS map_payment;
CREATE TABLE map_payment (
    raw_value   nvarchar(100) PRIMARY KEY,
    clean_value nvarchar(50)
);

INSERT INTO map_payment (raw_value, clean_value) VALUES
 (N'cod',              N'Cash on Delivery'),
 (N'cash on delivery', N'Cash on Delivery'),
 (N'cash_on_delivery', N'Cash on Delivery'),
 (N'cash',             N'Cash on Delivery'),
 (N'card',             N'Card'),
 (N'credit card',      N'Card'),
 (N'visa',             N'Card'),
 (N'mastercard',       N'Card'),
 (N'fawry',            N'Fawry'),
 (N'vodafone cash',    N'Mobile Wallet'),
 (N'vf cash',          N'Mobile Wallet'),
 (N'instapay',         N'Instapay'),
 (N'insta pay',        N'Instapay'),
 (N'valu',             N'Valu');
 IF COL_LENGTH('clean_orders', 'clean_payment_method') IS NULL
    ALTER TABLE clean_orders ADD clean_payment_method nvarchar(50);

UPDATE o
SET o.clean_payment_method = m.clean_value
FROM clean_orders o
LEFT JOIN map_payment m
       ON LTRIM(RTRIM(LOWER(o.payment_method))) = m.raw_value;

select  clean_payment_method ,count (*) as n  from clean_orders group by clean_payment_method  order by n desc;

select  status ,count (*) as n  from clean_orders group by status  order by n desc;

DROP TABLE IF EXISTS map_status;
CREATE TABLE map_status (
    raw_value   nvarchar(100) PRIMARY KEY,
    clean_value nvarchar(50)
);

INSERT INTO map_status (raw_value, clean_value) VALUES
 (N'delivered',       N'Delivered'),
 (N'completed',       N'Delivered'),
 (N'deliverd',        N'Delivered'),
 (N'cancelled',       N'Cancelled'),
 (N'canceled',        N'Cancelled'),
 (N'returned',        N'Returned'),
 (N'return',          N'Returned'),
 (N'failed delivery', N'Failed'),
 (N'failed',          N'Failed'),
 (N'processing',      N'Processing'),
 (N'shipped',         N'Shipped'),
 (N'in transit',      N'Shipped');

 IF COL_LENGTH('clean_orders', 'clean_status') IS NULL
    ALTER TABLE clean_orders ADD clean_status nvarchar(50);

UPDATE o
SET o.clean_status = m.clean_value
FROM clean_orders o
LEFT JOIN map_status m
       ON LTRIM(RTRIM(LOWER(o.status))) = m.raw_value;


select  coupon_code ,count (*) as n  from clean_orders group by coupon_code  order by n desc;
IF COL_LENGTH('clean_orders', 'clean_coupon_code') IS NULL
    ALTER TABLE clean_orders ADD clean_coupon_code nvarchar(50);

UPDATE clean_orders
SET clean_coupon_code =
    CASE
        WHEN coupon_code IS NULL THEN N'NONE'
        WHEN UPPER(LTRIM(RTRIM(coupon_code))) IN (N'NONE', N'N/A') THEN N'NONE'
        ELSE UPPER(LTRIM(RTRIM(coupon_code)))
    END;

SELECT clean_coupon_code, COUNT(*) AS n
FROM clean_orders
GROUP BY clean_coupon_code
ORDER BY n DESC;

select *from clean_orders;

select order_id,count (*) as n  from clean_orders group by order_id  order by n desc;
select  customer_id ,count (*) as n  from clean_orders group by customer_id order by n desc;

-- يجد تكرار قيم ف عمود order_id  تقدر """"""""(238)

SELECT order_id, COUNT(*) AS n FROM clean_orders GROUP BY order_id HAVING COUNT(*) > 1;
SELECT COUNT(*) AS distinct_full_rows FROM (SELECT DISTINCT * FROM clean_orders) x;
SELECT COUNT(DISTINCT order_id) AS distinct_ids FROM clean_orders;


WITH x AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY (SELECT NULL)) AS rn FROM clean_orders) SELECT * FROM x WHERE rn > 1;
WITH x AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY (SELECT NULL)) AS rn FROM clean_orders) DELETE FROM x WHERE rn > 1;

SELECT COUNT(*) FROM clean_orders;
SELECT order_id, COUNT(*) AS n FROM clean_orders GROUP BY order_id HAVING COUNT(*) > 1;

--خالى من التكرار

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('final_orders', 'final_products') ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT product_id, cost_price, list_price FROM final_products WHERE (cost_price IS NOT NULL AND TRY_CAST(cost_price AS DECIMAL(12,2)) IS NULL) OR (list_price IS NOT NULL AND TRY_CAST(list_price AS DECIMAL(12,2)) IS NULL);
ALTER TABLE final_products ALTER COLUMN cost_price DECIMAL(12,2);
ALTER TABLE final_products ALTER COLUMN list_price DECIMAL(12,2);
SELECT COLUMN_NAME, DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'final_products' AND COLUMN_NAME IN ('cost_price', 'list_price');
SELECT period, COUNT(*) AS n, ROUND(AVG(ratio), 3) AS avg_ratio FROM (SELECT CASE WHEN o.order_date < '2025-10-01' THEN 'before' ELSE 'after' END AS period, i.unit_price / p.list_price AS ratio FROM final_order_items i JOIN final_orders o ON i.order_id = o.order_id JOIN final_products p ON i.product_id = p.product_id
WHERE i.unit_price IS NOT NULL AND p.list_price > 0) x GROUP BY period;
SELECT TOP 20 i.order_item_id, o.order_date, p.list_price, CASE WHEN o.order_date < '2025-10-01' THEN ROUND(p.list_price / 1.12, 0) ELSE p.list_price END AS filled_price FROM final_order_items i JOIN final_orders o ON i.order_id = o.order_id JOIN final_products p ON i.product_id = p.product_id
WHERE i.unit_price IS NULL;


UPDATE i SET i.unit_price = CASE WHEN o.order_date < '2025-10-01' 
THEN ROUND(p.list_price / 1.12, 0) ELSE p.list_price END FROM final_order_items i 
JOIN final_orders o ON i.order_id = o.order_id JOIN final_products p ON i.product_id = p.product_id WHERE i.unit_price IS NULL;

SELECT COUNT(*) FROM final_order_items WHERE unit_price IS NULL;

SELECT CASE WHEN o.order_id IS NULL THEN 'order_id يتيم' WHEN p.product_id IS NULL THEN 'product_id يتيم' WHEN p.list_price IS NULL THEN 'سعر المنتج NULL' END AS reason, COUNT(*) AS n FROM final_order_items i LEFT JOIN final_orders o ON i.order_id = o.order_id LEFT JOIN final_products p ON i.product_id = p.product_id WHERE i.unit_price IS NULL GROUP BY CASE WHEN o.order_id IS NULL THEN 'order_id يتيم'
WHEN p.product_id IS NULL THEN 'product_id يتيم' WHEN p.list_price IS NULL THEN 'سعر المنتج NULL' END;

SELECT COUNT(*) AS orphan_order_id FROM final_order_items WHERE order_id NOT IN (SELECT order_id FROM final_orders);
SELECT COUNT(*) AS orphan_product_id FROM final_order_items WHERE product_id NOT IN (SELECT product_id FROM final_products);UPDATE final_order_items SET order_id = LTRIM(RTRIM(order_id)), product_id = LTRIM(RTRIM(product_id));
SELECT COUNT(*) AS orphan_order_id FROM final_order_items WHERE order_id NOT IN (SELECT order_id FROM final_orders);
SELECT TOP 20 order_id, LEN(order_id) AS len_chars, DATALENGTH(order_id) / 2 AS real_chars FROM final_order_items WHERE order_id NOT IN (SELECT order_id FROM final_orders);
SELECT TOP 20 product_id, LEN(product_id) AS len_chars, DATALENGTH(product_id) / 2 AS real_chars FROM final_order_items WHERE product_id NOT IN (SELECT product_id FROM final_products);


SELECT * FROM final_orders WHERE order_id = 'ORD-968825';
SELECT COUNT(*) AS total_items, SUM(CASE WHEN order_id NOT IN (SELECT order_id FROM final_orders) THEN 1 ELSE 0 END) AS orphan_orders, SUM(CASE WHEN product_id NOT IN (SELECT product_id FROM final_products) THEN 1 ELSE 0 END) AS orphan_products FROM final_order_items;
SELECT COUNT(*) FROM final_order_items;

SELECT COUNT(*) FROM final_order_items WHERE order_id NOT IN (SELECT order_id FROM final_orders);

SELECT COUNT(*) FROM final_order_items WHERE product_id NOT IN (SELECT product_id FROM final_products);

DROP TABLE orphan_order_items;

SELECT * INTO orphan_order_items FROM final_order_items 
WHERE order_id NOT IN (SELECT order_id FROM final_orders) OR product_id NOT IN (SELECT product_id FROM final_products);

SELECT COUNT(*) FROM orphan_order_items;
DELETE i FROM final_order_items i LEFT JOIN final_orders o ON o.order_id = i.order_id LEFT JOIN final_products p ON p.product_id = i.product_id 
WHERE o.order_id IS NULL OR p.product_id IS NULL;

SELECT COUNT(*) FROM final_order_items i LEFT JOIN final_orders o ON o.order_id = i.order_id LEFT JOIN final_products p ON p.product_id = i.product_id 
WHERE o.order_id IS NULL OR p.product_id IS NULL;


SELECT COUNT(*) FROM final_order_items;




SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order, MIN(delivery_date) AS first_delivery, MAX(delivery_date) AS last_delivery FROM final_orders;



SELECT COUNT(*) FROM final_orders WHERE delivery_date < order_date;



SELECT COUNT(*) FROM final_orders WHERE order_date > CAST(GETDATE() AS DATE) OR order_date < '2025-01-01';


SELECT COUNT(*) FROM final_orders WHERE delivery_date > CAST(GETDATE() AS DATE);



SELECT COUNT(*) FROM final_orders WHERE shipping_fee < 0;

SELECT COUNT(*) FROM final_orders WHERE delivery_date < order_date AND order_date <= CAST(GETDATE() AS DATE);
SELECT TOP 15 order_id, order_date, delivery_date, status FROM final_orders WHERE delivery_date < order_date AND order_date <= CAST(GETDATE() AS DATE) ORDER BY order_id;
SELECT TOP 15 order_id, order_date, delivery_date, status FROM final_orders WHERE order_date > CAST(GETDATE() AS DATE) ORDER BY order_id;

ALTER TABLE final_orders ADD date_issue NVARCHAR(40);
UPDATE final_orders SET date_issue = N'delivery_before_order', delivery_date = NULL WHERE delivery_date < order_date AND order_date <= CAST(GETDATE() AS DATE);
UPDATE final_orders SET date_issue = N'order_date_placeholder_2027', order_date = NULL WHERE order_date > CAST(GETDATE() AS DATE);
SELECT date_issue, COUNT(*) AS n FROM final_orders GROUP BY date_issue;
SELECT COUNT(*) FROM final_orders WHERE delivery_date < order_date;
SELECT COUNT(*) FROM final_orders WHERE order_date > CAST(GETDATE() AS DATE);


SELECT status, COUNT(*) AS n FROM final_orders GROUP BY status ORDER BY n DESC;

SELECT payment_method, COUNT(*) AS n FROM final_orders GROUP BY payment_method ORDER BY n DESC;
SELECT coupon_code, COUNT(*) AS n FROM final_orders GROUP BY coupon_code ORDER BY n DESC;

SELECT TOP 20 o.order_id, o.order_total, o.shipping_fee, SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) AS items_net FROM final_orders o JOIN final_order_items i ON i.order_id = o.order_id GROUP BY o.order_id, o.order_total, o.shipping_fee ORDER BY o.order_id;

SELECT COUNT(*) AS mismatched FROM (SELECT o.order_id, o.order_total, ISNULL(o.shipping_fee, 0) AS ship, SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) AS net, SUM(CASE WHEN i.quantity IS NULL OR i.unit_price IS NULL THEN 1 ELSE 0 END) AS null_items FROM final_orders o JOIN final_order_items i ON i.order_id = o.order_id GROUP BY o.order_id, o.order_total, o.shipping_fee) x WHERE null_items = 0 AND ABS(order_total - (net + ship)) > 0.5;
SELECT COUNT(DISTINCT order_id) AS orders_with_null_items FROM final_order_items WHERE quantity IS NULL OR unit_price IS NULL;
SELECT TOP 20 order_id, order_total, ship, net FROM (SELECT o.order_id, o.order_total, ISNULL(o.shipping_fee, 0) AS ship, SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) AS net, SUM(CASE WHEN i.quantity IS NULL OR i.unit_price IS NULL THEN 1 ELSE 0 END) AS null_items FROM final_orders o JOIN final_order_items i ON i.order_id = o.order_id GROUP BY o.order_id, o.order_total, o.shipping_fee) x WHERE null_items = 0 AND ABS(order_total - (net + ship)) > 0.5 ORDER BY order_id;

SELECT TOP 20 o.order_id, o.order_total, ISNULL(o.shipping_fee, 0) AS ship, x.net, y.orph, x.net + y.orph + ISNULL(o.shipping_fee, 0) AS rebuilt FROM final_orders o JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount_pct / 100.0)) AS net FROM final_order_items GROUP BY order_id) x ON x.order_id = o.order_id JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount_pct / 100.0)) AS orph FROM orphan_order_items GROUP BY order_id) y ON y.order_id = o.order_id ORDER BY o.order_id;

SELECT o.coupon_code, COUNT(*) AS n, ROUND(AVG((o.order_total - ISNULL(o.shipping_fee, 0)) / NULLIF(x.net, 0)), 3) AS avg_ratio FROM final_orders o JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount_pct / 100.0)) AS net FROM final_order_items GROUP BY order_id HAVING SUM(CASE WHEN quantity IS NULL OR unit_price IS NULL THEN 1 ELSE 0 END) = 0) x ON x.order_id = o.order_id WHERE o.order_id NOT IN (SELECT order_id FROM orphan_order_items) GROUP BY o.coupon_code;
SELECT COUNT(*) FROM orphan_order_items WHERE order_id IN (SELECT order_id FROM final_orders);
ALTER TABLE final_order_items ADD product_key_issue BIT NOT NULL DEFAULT 0;
INSERT INTO final_order_items (order_item_id, order_id, product_id, quantity, unit_price, discount_pct, product_key_issue) SELECT order_item_id, order_id, NULL, quantity, unit_price, discount_pct, 1 FROM orphan_order_items WHERE order_id IN (SELECT order_id FROM final_orders);
SELECT COUNT(*) FROM final_order_items;
SELECT COUNT(*) AS mismatched FROM (SELECT o.order_id, o.order_total, ISNULL(o.shipping_fee, 0) AS ship, SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) AS net, SUM(CASE WHEN i.quantity IS NULL OR i.unit_price IS NULL THEN 1 ELSE 0 END) AS null_items FROM final_orders o JOIN final_order_items i ON i.order_id = o.order_id GROUP BY o.order_id, o.order_total, o.shipping_fee) x WHERE null_items = 0 AND ABS(order_total - (net + ship)) > 0.5;
CREATE VIEW v_order_check AS SELECT o.order_id, o.order_total, o.shipping_fee, ISNULL(o.shipping_fee, 0) AS ship, SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) AS net, SUM(CASE WHEN i.quantity IS NULL OR i.unit_price IS NULL THEN 1 ELSE 0 END) AS null_items FROM final_orders o JOIN final_order_items i ON i.order_id = o.order_id GROUP BY o.order_id, o.order_total, o.shipping_fee;
SELECT SUM(CASE WHEN order_total > net + ship THEN 1 ELSE 0 END) AS total_higher, SUM(CASE WHEN order_total < net + ship THEN 1 ELSE 0 END) AS total_lower FROM v_order_check WHERE null_items = 0 AND ABS(order_total - (net + ship)) > 0.5;
SELECT TOP 10 ROUND(order_total - (net + ship), 2) AS diff, COUNT(*) AS n FROM v_order_check WHERE null_items = 0 AND ABS(order_total - (net + ship)) > 0.5 GROUP BY ROUND(order_total - (net + ship), 2) ORDER BY n DESC;
ALTER TABLE final_orders ADD total_check NVARCHAR(30);
UPDATE o SET o.total_check = CASE WHEN v.null_items > 0 THEN N'incomplete_items' WHEN ABS(v.order_total - (v.net + v.ship)) <= 0.5 THEN N'ok' WHEN v.order_total > v.net + v.ship THEN N'total_higher' ELSE N'total_lower' END FROM final_orders o JOIN v_order_check v ON v.order_id = o.order_id;
UPDATE final_orders SET total_check = N'no_items' WHERE total_check IS NULL;
SELECT total_check, COUNT(*) AS n FROM final_orders GROUP BY total_check ORDER BY n DESC;

SELECT 'customers' AS tbl, COUNT(*) AS n FROM final_customers UNION ALL SELECT 'orders', COUNT(*) FROM final_orders UNION ALL SELECT 'order_items', COUNT(*) FROM final_order_items UNION ALL SELECT 'products', COUNT(*) FROM final_products UNION ALL SELECT 'marketing', COUNT(*) FROM final_marketing UNION ALL SELECT 'returns', COUNT(*) FROM final_returns;

SELECT ROUND(SUM(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)), 0) AS total_sales FROM final_order_items i JOIN final_orders o ON o.order_id = i.order_id WHERE o.status NOT IN ('Cancelled', 'Failed');




