SELECT * INTO clean_products FROM stg_products;
select * from clean_products;
select list_price ,count(*) as n from clean_products group by list_price order by n desc;
--Edit list price 
update clean_products set list_price =LTRIM(rtrim(Replace(replace(list_price,'EGP',''),',','')));
update clean_products set list_price = NULL where TRY_CAST (list_price as decimal(12,2))=0  or TRy_cast (list_price as decimal (12,2)) >100000;


--Edit cost _price 
select cost_price ,count(*) as n from clean_products group by cost_price order by n desc;

update clean_products set cost_price = NULL where TRY_CAST(cost_price as decimal(12,2)) >90000;

UPDATE clean_products SET cost_price = LTRIM(RTRIM(REPLACE(REPLACE(cost_price, 'EGP', ''), ',', '')));
select category ,count (*) as n from clean_products group by category order by category;
update clean_products set category=ltrim(rtrim(lower(category)));
--update clean_products set category =upper(LEFT (category,1))+ SUBSTRING (category,2, len (category));
create table map_category (rew_value NVARCHAR(100), clean_value  NVARCHAR(50)) ;
insert into map_category (rew_value,clean_value) values
(N'Beauty',N'Beauty'),
(N'Electroncs',N'Electronics'),
(N'Electronics',N'Electronics'),
(N'Fashion',N'Fashion'),
(N'Fashon',N'Fashion'),
(N'Groceries',N'Grocery'),
(N'Grocery',N'Grocery'),
(N'Home & kitchen',N'Home & Kitchen'),
(N'Home/kitchen',N'Home & Kitchen'),
(N'Sport',N'Sports'),
(N'Sports',N'Sports'),
(N'Toys',N'Toys'),
(N'Toys & games',N'Toys');

alter table clean_products add category_clean Nvarchar(50);

update p set category_clean = m.clean_value
from clean_products p
 left join map_category m
 on ltrim(rtrim(lower(p.category)))=m.rew_value;

 select category_clean ,count(*) as n from clean_products group by category_clean order by n desc;
 select brand ,count(*) as n from clean_products group by brand order by n desc;


 create table map_brand  (raw_value Nvarchar(100) ,clean_value nvarchar(50)) ;
 

 
INSERT INTO map_brand (raw_value, clean_value) VALUES
(N'Local Brand', N'Local Brand'),
(N'Realme', N'Realme'),
(N'Kiriazi', N'Kiriazi'),
(N'lc waikiki', N'LC Waikiki'),
(N'Lego', N'Lego'),
(N'decathlon', N'Decathlon'),
(N'Garnier', N'Garnier'),
(N'Tefal', N'Tefal'),
(N'Xiaomi', N'Xiaomi'),
(N'Zanussi', N'Zanussi'),
(N'Juhayna', N'Juhayna'),
(N'Optimum', N'Optimum'),
(N'Loreal', N'Loreal'),
(N'Nivea', N'Nivea'),
(N'Baseus', N'Baseus'),
(N'Defacto', N'Defacto'),
(N'Abu Auf', N'Abu Auf'),
(N'afia', N'Afia'),
(N'Black+Decker', N'Black+Decker'),
(N'Logitech', N'Logitech'),
(N'Oppo', N'Oppo'),
(N'Puma', N'Puma'),
(N'Samsung', N'Samsung'),
(N'Adidas', N'Adidas'),
(N'Anker', N'Anker'),
(N'Fisher-Price', N'Fisher-Price'),
(N'fresh', N'Fresh'),
(N'Huawei', N'Huawei'),
(N'Moulinex', N'Moulinex');

alter table clean_products add clean_brand nvarchar(50);

update p set clean_brand =m.clean_value
from clean_products p
left join map_brand m
on ltrim(rtrim(p.brand)) =m.raw_value;

update clean_products
set clean_brand = 'Unknown'
where clean_brand is null;

alter table clean_products add profit DECIMAL(10,2);


select product_id  ,count (*) as n from clean_products group by product_id order by n desc ;

select column_name, data_type
from information_schema.columns
where table_name = 'clean_products';


   update clean_products
set profit = try_cast(list_price as decimal(10,2)) - try_cast(cost_price as decimal(10,2));

select * from clean_products;

select top 10 product_id, product_name, cost_price, list_price, profit
from clean_products
order by profit desc;


select product_id, product_name, cost_price, list_price, profit
from clean_products
where profit is null
   or profit <= 0;

   -- كود بلوك لحذف العمودين الخام بس لسه متفعلش 

   alter table clean_products drop column category, brand;

SELECT LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' '))
AS name_norm, COUNT(*) AS n FROM clean_products 
GROUP BY LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' ')) 
HAVING COUNT(*) > 1;

SELECT product_id, product_name, category, brand, list_price FROM clean_products
WHERE LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' ')) 
IN (SELECT LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' ')) FROM clean_products
GROUP BY LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' ')) 
HAVING COUNT(*) > 1) ORDER BY LOWER(REPLACE(REPLACE(product_name, ' - ', ' '), '-', ' ')), product_id;


CREATE TABLE map_product_dup (dup_id NVARCHAR(20), master_id NVARCHAR(20));
INSERT INTO map_product_dup (dup_id, master_id)
SELECT d.product_id, m.product_id FROM clean_products d
JOIN clean_products m
ON LOWER(REPLACE(REPLACE(d.product_name, ' - ', ' '), '-', ' ')) = LOWER(REPLACE(REPLACE(m.product_name, ' - ', ' '), '-', ' '))
WHERE d.product_id LIKE 'P2%' AND m.product_id LIKE 'P1%';

SELECT COUNT(*) FROM clean_order_items WHERE product_id IN (SELECT dup_id FROM map_product_dup);

UPDATE i SET i.product_id = m.master_id FROM clean_order_items i JOIN map_product_dup m ON i.product_id = m.dup_id;

DELETE FROM clean_products WHERE product_id IN (SELECT dup_id FROM map_product_dup);
SELECT COUNT(*) FROM clean_products;
SELECT COUNT(*) FROM clean_order_items WHERE product_id IN (SELECT dup_id FROM map_product_dup);

SELECT COUNT(*) FROM clean_returns WHERE product_id IN (SELECT dup_id FROM map_product_dup);

--خالى من التكرار



