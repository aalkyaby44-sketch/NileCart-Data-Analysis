select * from clean_order_items;

select  unit_price, count(*) as n
from clean_order_items
group by unit_price
order by n desc;

update clean_order_items set unit_price =LTRIM(RTRIM(REPLACE(REPLACE(unit_price, 'EGP', ''), ',', '')))
from clean_order_items;
Update clean_order_items set unit_price = NULL where ltrim(rtrim( unit_price))  = '';

SELECT unit_price FROM clean_order_items WHERE unit_price IS NOT NULL AND TRY_CAST(unit_price AS DECIMAL(10,2)) IS NULL;

SELECT LTRIM(RTRIM(REPLACE(REPLACE(unit_price, 'EGP', ''), ',', ''))) AS unit_price_clean FROM clean_order_items;

SELECT TOP 10 unit_price, TRY_CAST(unit_price AS DECIMAL(10,2)) AS test FROM clean_order_items;
SELECT SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS nulls,
SUM(CASE WHEN LTRIM(RTRIM(unit_price)) = '' THEN 1 ELSE 0 END) AS empty_text FROM clean_order_items;

select quantity ,count (*) as n from stg_order_items group by quantity order by n desc;
select quantity ,count (*) as n from clean_order_items group by quantity order by n desc;


select ltrim(Rtrim(Replace(quantity,'pcs',''))) as quantity_clean from clean_order_items  ;

update clean_order_items set quantity=ltrim(Rtrim(Replace(quantity,'pcs',''))) from clean_order_items ;
SELECT *
FROM clean_order_items
WHERE order_id IN (
    SELECT order_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(*) > 1
)
ORDER BY order_id;

update clean_order_items set quantity = NULL where TRY_CAST (quantity as int)<=0 or TRY_CAST(quantity as int) >10;
select  unit_price, count(*) as n
from final_order_items
group by unit_price
order by n desc;

select  * from final_order_items;

-- كودين  بلوك للتاكد من تحويل القيم ف عمود discoun_pct  بشكلين مختلفين

SELECT order_id, product_id, quantity, unit_price, discount_pct, COUNT(*) AS n
FROM clean_order_items
GROUP BY order_id, product_id, quantity, unit_price, discount_pct
HAVING COUNT(*) > 1
ORDER BY n DESC;

select discount_pct ,count (*) as n from clean_order_items group by discount_pct order by n desc;

SELECT discount_pct,
  CASE
    WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', '')) IS NULL THEN NULL
    WHEN TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', '')) > 0
     AND TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', '')) <= 1
      THEN TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', '')) * 100
    ELSE TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', ''))
  END AS discount_clean,
  COUNT(*) AS n
FROM clean_order_items
GROUP BY discount_pct
ORDER BY discount_pct;



SELECT discount_pct,
  CASE
    WHEN v.x IS NULL THEN NULL
    WHEN v.x > 0 AND v.x <= 1 THEN CAST(v.x * 100 AS INT)
    ELSE CAST(v.x AS INT)
  END AS discount_clean,
  COUNT(*) AS n
FROM clean_order_items
CROSS APPLY (SELECT TRY_CONVERT(DECIMAL(10,2), REPLACE(discount_pct, '%', '')) AS x) v
GROUP BY discount_pct, v.x
ORDER BY discount_pct;
-------------------------------------------------------------------------------------------------------------------------------------------------
Alter table clean_order_items ADD clean_discount int ;

go
update t set clean_discount=
   case
     when v.x is NULL then NULL
     when v.x >0 and v.x <= 1 then CAST(v.x *100 as int)
     Else CAST(v.x as int)
     end 
from clean_order_items t
cross apply (select TRY_CONVERT(DECiMAL(10,2),REPLACE(discount_pct,'%',''))as x)v;

update clean_order_items set clean_discount=0 where clean_discount is  NULL;

go

select quantity ,count (*) as n from stg_order_items group by quantity order by n desc;
select quantity ,count (*) as n from clean_order_items group by quantity order by n desc;
SELECT unit_price FROM final_order_items WHERE unit_price IS NOT NULL AND TRY_CAST(unit_price AS DECIMAL(12,2)) IS NULL;
SELECT order_total FROM final_orders WHERE order_total IS NOT NULL AND TRY_CAST(order_total AS DECIMAL(12,2)) IS NULL;
SELECT birth_year FROM final_customers WHERE birth_year IS NOT NULL AND TRY_CAST(birth_year AS INT) IS NULL;

ALTER TABLE final_order_items ALTER COLUMN quantity INT;

ALTER TABLE final_order_items ALTER COLUMN unit_price DECIMAL(12,2);

ALTER TABLE final_orders ALTER COLUMN order_total DECIMAL(12,2);

ALTER TABLE final_customers ALTER COLUMN birth_year INT;























































































