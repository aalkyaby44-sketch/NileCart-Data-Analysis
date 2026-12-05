select *  into clean_returns from stg_returns;
select * from clean_returns;
select order_id,count (*) as v      from clean_returns  group by order_id order by v desc;
select product_id,count (*) as v      from clean_returns  group by product_id order by v desc;

SELECT return_id, COUNT(*) AS n
FROM clean_returns
GROUP BY return_id
HAVING COUNT(*) > 1;

SELECT order_id, product_id, clean_return_date, refund_amount, COUNT(*) AS n
FROM clean_returns
GROUP BY order_id, product_id, clean_return_date, refund_amount
HAVING COUNT(*) > 1;

SELECT
  COUNT(*) AS total_rows,
  SUM(CASE WHEN refund_amount IS NULL THEN 1 ELSE 0 END) AS null_values,
  SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), refund_amount) IS NULL
            AND refund_amount IS NOT NULL THEN 1 ELSE 0 END) AS not_a_number,
  SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), refund_amount) < 0 THEN 1 ELSE 0 END) AS negative,
  SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), refund_amount) = 0 THEN 1 ELSE 0 END) AS zero_values,
  MIN(TRY_CONVERT(DECIMAL(10,2), refund_amount)) AS min_amount,
  MAX(TRY_CONVERT(DECIMAL(10,2), refund_amount)) AS max_amount
FROM clean_returns;

SELECT TOP 5 return_id, order_id, product_id, refund_amount
FROM clean_returns
ORDER BY TRY_CONVERT(DECIMAL(10,2), refund_amount) DESC;


select refund_amount,count (*) as v      from clean_returns  group by refund_amount order by v desc;
select return_date,count (*) as v      from clean_returns  group by return_date order by v desc;
update clean_returns set clean_return_date =  try_convert ( date ,left(LTRIM(Rtrim( return_date)) , 10),23 )
where return_date like '[0-9][0-9][0-9][0-9]-%'  ;

update clean_returns set clean_return_date =  try_convert ( date ,LTRIM(Rtrim( return_date)),103 )
where return_date like  '%/%' ;  

update clean_returns set clean_return_date = TRY_CONVERT(date , ltrim(rtrim(return_date)),107)
where return_date like '[A-Za-z]%' ;

update clean_returns set clean_return_date = TRY_CONVERT(date , Ltrim(Rtrim(return_date)),5)
where return_date like '[0-9][0-9]-[0-9][0-9]-%';

SELECT return_id, return_date, clean_return_date
FROM clean_returns
WHERE clean_return_date IS NULL;




SELECT SUM(CASE WHEN return_date LIKE '[0-9][0-9][0-9][0-9]-%' THEN 1 ELSE 0 END) AS ymd, 
SUM(CASE WHEN return_date LIKE '%/%' THEN 1 ELSE 0 END) AS dmy_slash, 
SUM(CASE WHEN return_date LIKE '[A-Za-z]%' THEN 1 ELSE 0 END) AS month_name, 
SUM(CASE WHEN return_date LIKE '[0-9][0-9]-[0-9][0-9]-%' THEN 1 ELSE 0 END) AS dmy_dash FROM clean_returns;

alter table clean_returns add clean_return_date date ;

select reason,count (*) as v      from clean_returns  group by reason order by v desc;

create table map_reason (raw_value nvarchar(100) ,clean_value nvarchar(50));
insert into map_reason (raw_value , clean_value) values
(N'defective',         N'Defective'),
 (N'defective item',    N'Defective'),
 (N'منتج بايظ',         N'Defective'),
 (N'wrong size',        N'Wrong Size'),
 (N'size issue',        N'Wrong Size'),
 (N'not as described',  N'Not as Described'),
 (N'مش زي الصورة',      N'Not as Described'),
 (N'damaged in shipping', N'Damaged in Shipping'),
 (N'damaged',           N'Damaged in Shipping'),
 (N'changed mind',      N'Changed Mind'),
 (N'late delivery',     N'Late Delivery'),
 (N'late',              N'Late Delivery'),
 (N'اتأخر',             N'Late Delivery'),
 (N'wrong item sent',   N'Wrong Item Sent'),
 (N'wrong item',        N'Wrong Item Sent'),
 (N'other',             N'Other'),
 (N'n/a',               N'Other');

 alter table clean_returns add clean_reason nvarchar(50);
 update r set clean_reason =m.clean_value
 from clean_returns r
 left join  map_reason m
 on ltrim(rtrim(lower(r.reason))) =m.raw_value;

 UPDATE clean_returns
SET clean_reason = N'Unknown'
WHERE clean_reason IS NULL;
 select clean_reason ,count(*) as n from clean_returns group by clean_reason order by n desc; 
 select * from clean_returns;
 SELECT reason, COUNT(*) AS n
FROM clean_returns
WHERE clean_reason IS NULL AND reason IS NOT NULL
GROUP BY reason
ORDER BY n DESC;

IF COL_LENGTH('clean_returns', 'clean_reason') IS NULL
    ALTER TABLE clean_returns ADD clean_reason nvarchar(50);

--كود بلوك لحذف العمودين الخام لسه مشتغلش 

ALTER TABLE clean_returns DROP COLUMN reason;
ALTER TABLE clean_returns DROP COLUMN return_date;

SELECT return_id, COUNT(*) AS n FROM clean_returns GROUP BY return_id HAVING COUNT(*) > 1;
SELECT order_id, product_id, COUNT(*) AS n FROM clean_returns GROUP BY order_id, product_id HAVING COUNT(*) > 1;
--خالى من التكرار