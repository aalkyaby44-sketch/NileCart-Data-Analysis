select * into clean_marketing from stg_marketing_spend;
select * from clean_marketing;


select spend_egp ,count (* )as n from clean_marketing group by spend_egp order by n desc;
select spend_egp
from clean_marketing
where spend_egp like '%k%';

update clean_marketing set spend_egp=ltrim(rtrim(REPLACE(replace(replace(spend_egp,'EGP',''),'k','000'),',','')));

update clean_marketing set channel= ltrim (rtrim(lower(channel)));
alter table clean_marketing add clean_channel nvarchar(50);
update m set clean_channel = c.clean_value
from clean_marketing m
left join map_channel c
on m.channel =c.raw_value

insert into map_channel(raw_value,clean_value) values
(N'ig',N'Instagram'),
(N'fb',N'Facebook Ads');

--edit month 

alter table clean_marketing add clean_month DATE;

update clean_marketing set clean_month =TRY_CONVERT(date,left(ltrim(rtrim(month)),7) +'01',23)
where month like '[0-9][0-9][0-9][0-9]-%';

UPDATE clean_marketing SET clean_month = TRY_CONVERT(date, '01 ' + REPLACE(LTRIM(RTRIM(month)), '-', ' '), 106) 
WHERE month LIKE '[A-Za-z]%';
UPDATE clean_marketing SET clean_month = TRY_CONVERT(date, RIGHT(LTRIM(RTRIM(month)), 4) + '-' + LEFT(LTRIM(RTRIM(month)), 2) + '-01', 23) 
WHERE month LIKE '%/%';

ALTER TABLE clean_marketing ALTER COLUMN spend_egp DECIMAL(12,2);
--تعديل التكرار ف الجدول 
BEGIN TRAN;

WITH d AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY clean_month, clean_channel
               ORDER BY (SELECT NULL)
           ) AS rn
    FROM clean_marketing
)
DELETE FROM d WHERE rn > 1;

COMMIT 

select * from clean_marketing;

UPDATE clean_marketing SET clean_month = TRY_CONVERT(date, LEFT(LTRIM(RTRIM(month)), 7) + '-01', 23) WHERE month LIKE '[0-9][0-9][0-9][0-9]-%';


SELECT clean_month, clean_channel, COUNT(*) AS n FROM clean_marketing GROUP BY clean_month, clean_channel HAVING COUNT(*) > 1;
SELECT *
FROM clean_marketing
WHERE (clean_month = '2025-02-01' AND clean_channel = 'Google Ads')
   OR (clean_month = '2026-02-01' AND clean_channel = 'Instagram');


select * from clean_marketing;
select  clean_month,count(*) as n from clean_marketing group by clean_month order by n desc;

SELECT clean_month, clean_channel, COUNT(*) AS n FROM clean_marketing GROUP BY clean_month, clean_channel HAVING COUNT(*) > 1;

SELECT COUNT(*) FROM clean_marketing;


