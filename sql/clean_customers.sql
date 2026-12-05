SELECT * INTO clean_customers FROM stg_customers;
select * from clean_customers;
UPDATE clean_customers SET full_name = LTRIM(RTRIM(full_name));
UPDATE clean_customers SET full_name = LOWER(full_name);

UPDATE clean_customers
SET full_name =
    UPPER(LEFT(full_name, 1))
    + SUBSTRING(full_name, 2, CHARINDEX(' ', full_name) - 1)
    + UPPER(SUBSTRING(full_name, CHARINDEX(' ', full_name) + 1, 1))
    + SUBSTRING(full_name, CHARINDEX(' ', full_name) + 2,
                CHARINDEX(' ', full_name, CHARINDEX(' ', full_name) + 1) - CHARINDEX(' ', full_name) - 1)
    
    + UPPER(SUBSTRING(full_name, CHARINDEX(' ', full_name, CHARINDEX(' ', full_name) + 1) + 1, 1))
    + SUBSTRING(full_name, CHARINDEX(' ', full_name, CHARINDEX(' ', full_name) + 1) + 2, LEN(full_name))
WHERE LEN(full_name) - LEN(REPLACE(full_name, ' ', '')) = 2;
UPDATE clean_customers SET full_name = REPLACE(full_name, '  ', ' ');



UPDATE clean_customers set email = LOWER(email);
Update clean_customers SET governorate =LOWER(governorate);
update clean_customers SET acquisition_channel =LOWER(acquisition_channel);
select * from clean_customers;
UPDATE clean_customers SET acquisition_channel =UPPER(left(acquisition_channel,1))+ SUBSTRING(acquisition_channel,2,len (acquisition_channel));
UPDATE clean_customers SET gender = LOWER(gender);
-- Edit Columm phone 

UPDATE clean_customers SET phone = REPLACE(REPLACE(phone,'-',''),' ','');

UPDATE clean_customers SET phone= RIGHT (phone,11)
where LEN (phone) >11;

UPDATE clean_customers SET phone = '0'+ phone
where LEN(phone) = 10 and left (phone,1 ) ='1';

UPDATE clean_customers SET phone = NULL
where LEN(phone)<>11;

select phone from clean_customers
where LEN (phone) <> 11 or phone is NULL;
SELECT COUNT(*) FROM clean_customers WHERE phone LIKE '%[^0-9]%';



-- Edit coulmmn gender 

update clean_customers set gender = REPLACE(REPLACE(gender,'m','male'),'f','female');

--update clean_customers set gender = REPLACE(REPLACE(gender,'أنثى','male'),'ذكر','female');
SELECT DISTINCT gender from clean_customers;
Update clean_customers set gender = case 
when gender = 'famale'then 'female'
when gender = N'ذكر' then 'male'
when CHARINDEX ('le',gender) >0 
then SUBSTRING(gender,1,CHARINDEX('le',gender)+1)
else NULL
end;

select gender from clean_customers;
select * from clean_customers;
--Edit email
select count (*) from clean_customers where email not like '%@%';
select COUNT (*) from clean_customers where email is NULL;

UPDATE clean_customers SET email = 
REPLACE(email, 'gmail.com', '@gmail.com')
WHERE email NOT LIKE '%@%' AND email LIKE '%gmail.com';

UPDATE clean_customers SET email = 
REPLACE(email, 'yahoo.com', '@yahoo.com') 
WHERE email NOT LIKE '%@%' AND email LIKE '%yahoo.com';

UPDATE clean_customers SET email = 
REPLACE(email, 'outlook.com', '@outlook.com') 
WHERE email NOT LIKE '%@%' AND email LIKE '%outlook.com';


UPDATE clean_customers SET email = 
REPLACE(email, 'mail.com', '@mail.com') 
WHERE email NOT LIKE '%@%' AND email LIKE '%mail.com';

update clean_customers set email =email+'.com'
where email not like '%com%';

SELECT email FROM clean_customers WHERE email NOT LIKE '%%';

-- Edit governorte
SELECT governorate, COUNT(*) AS n FROM clean_customers GROUP BY governorate ORDER BY n DESC;


CREATE TABLE map_governorate (raw_value NVARCHAR(100), clean_value NVARCHAR(50));
INSERT INTO map_governorate (raw_value, clean_value) VALUES
(N'cairo', N'Cairo'),
(N'cario', N'Cairo'),
(N'القاهرة', N'Cairo'),
(N'al qahirah', N'Cairo'),
(N'giza', N'Giza'),
(N'geza', N'Giza'),
(N'gizah', N'Giza'),
(N'الجيزة', N'Giza'),
(N'alexandria', N'Alexandria'),
(N'alexandra', N'Alexandria'),
(N'alex', N'Alexandria'),
(N'الإسكندرية', N'Alexandria'),
(N'اسكندرية', N'Alexandria'),
(N'qalyubia', N'Qalyubia'),
(N'qaliubiya', N'Qalyubia'),
(N'kalyoubia', N'Qalyubia'),
(N'banha', N'Qalyubia'),
(N'القليوبية', N'Qalyubia'),
(N'dakahlia', N'Dakahlia'),
(N'dakahleya', N'Dakahlia'),
(N'daqahliya', N'Dakahlia'),
(N'mansoura', N'Dakahlia'),
(N'الدقهلية', N'Dakahlia'),
(N'sharqia', N'Sharqia'),
(N'al sharqia', N'Sharqia'),
(N'sharkia', N'Sharqia'),
(N'zagazig', N'Sharqia'),
(N'الشرقية', N'Sharqia'),
(N'gharbia', N'Gharbia'),
(N'gharbeya', N'Gharbia'),
(N'tanta', N'Gharbia'),
(N'الغربية', N'Gharbia'),
(N'monufia', N'Monufia'),
(N'menofia', N'Monufia'),
(N'menia', N'Minya'),
(N'المنوفية', N'Monufia'),
(N'beheira', N'Beheira'),
(N'behera', N'Beheira'),
(N'البحيرة', N'Beheira'),
(N'assiut', N'Assiut'),
(N'asyut', N'Assiut'),
(N'أسيوط', N'Assiut'),
(N'minya', N'Minya'),
(N'el minya', N'Minya'),
(N'المنيا', N'Minya'),
(N'fayoum', N'Fayoum'),
(N'faiyum', N'Fayoum'),
(N'الفيوم', N'Fayoum'),
(N'sohag', N'Sohag'),
(N'suhag', N'Sohag'),
(N'سوهاج', N'Sohag'),
(N'ismailia', N'Ismailia'),
(N'ismailiya', N'Ismailia'),
(N'الإسماعيلية', N'Ismailia'),
(N'beni suef', N'Beni Suef'),
(N'bani sweif', N'Beni Suef'),
(N'بني سويف', N'Beni Suef'),
(N'port said', N'Port Said'),
(N'portsaid', N'Port Said'),
(N'بورسعيد', N'Port Said'),
(N'suez', N'Suez'),
(N'السويس', N'Suez'),
(N'qena', N'Qena'),
(N'kena', N'Qena'),
(N'قنا', N'Qena'),
(N'luxor', N'Luxor'),
(N'الأقصر', N'Luxor'),
(N'kafr el sheikh', N'Kafr El Sheikh'),
(N'kafr elsheikh', N'Kafr El Sheikh'),
(N'كفر الشيخ', N'Kafr El Sheikh'),
(N'aswan', N'Aswan'),
(N'assuan', N'Aswan'),
(N'أسوان', N'Aswan'),
(N'damietta', N'Damietta'),
(N'domyat', N'Damietta'),
(N'دمياط', N'Damietta'),
(N'red sea', N'Red Sea'),
(N'hurghada', N'Red Sea'),
(N'البحر الأحمر', N'Red Sea'),
(N'south sinai', N'South Sinai'),
(N'sharm el sheikh', N'South Sinai'),
(N'جنوب سيناء', N'South Sinai');

SELECT t.*, m.clean_value AS governorate_clean
FROM clean_customers t
LEFT JOIN map_governorate m
  ON LTRIM(RTRIM(LOWER(t.governorate))) = m.raw_value;

ALTER TABLE clean_customers
ADD governorate_clean NVARCHAR(50);



UPDATE t
SET  governorate_clean = m.clean_value
FROM clean_customers t
LEFT JOIN map_governorate m
  ON LTRIM(RTRIM(LOWER(t.governorate))) = m.raw_value;


  -- القيم اللي ملهاش مقابل في الماب
SELECT governorate, COUNT(*) AS cnt
FROM clean_customers
WHERE governorate IS NOT NULL
  AND governorate_clean IS NULL
GROUP BY governorate
ORDER BY cnt DESC;

-- القيم النضيفة وعدد كل واحدة
SELECT governorate_clean, COUNT(*) AS cnt
FROM clean_customers
GROUP BY governorate_clean
ORDER BY cnt DESC;


 select * from clean_customers;

 --Edit birth_year 
 select birth_year ,count (*) as n from clean_customers group by birth_year order by birth_year desc;

UPDATE clean_customers  SET birth_year = left (birth_year,4)
where len (birth_year) >4;

UPDATE clean_customers SET birth_year = NULL WHERE TRY_CAST(LEFT(birth_year, 4) AS INT) < 1950 OR 
TRY_CAST(LEFT(birth_year, 4) AS INT) > 2008;

update clean_customers set birth_year = NULL WHERE LEN(birth_year) <4;

--Edit signup_date 

select signup_date ,count(*) as n from clean_customers group by signup_date order by n desc ;


SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'clean_customers';

Alter table clean_customers ADD singup_date_clean Date ;

update clean_customers set signup_date_clean =  try_convert ( date ,left(LTRIM(Rtrim( signup_date)) , 10),23 )
where signup_date like '[0-9][0-9][0-9][0-9]-%'  ;

update clean_customers set signup_date_clean =  try_convert ( date ,LTRIM(Rtrim( signup_date)),103 )
where signup_date like  '%/%' ;  

update clean_customers set signup_date_clean = TRY_CONVERT(date , ltrim(rtrim(signup_date)),107)
where signup_date like '[A-Za-z]%' ;

update clean_customers set signup_date_clean = TRY_CONVERT(date , Ltrim(Rtrim(signup_date)),5)
where signup_date like '[0-9][0-9]-[0-9][0-9]-%';

UPDATE clean_customers SET signup_date_clean= NULL WHERE Year (signup_date_clean) =1970
or YEAR(signup_date_clean)=2027;









select signup_date_clean ,count(*) as n from clean_customers group by signup_date_clean order by signup_date_clean desc ;

select *from clean_customers ;


select acquisition_channel , count (*) as n from clean_customers group by acquisition_channel ;

update clean_customers SET acquisition_channel =LOWER(acquisition_channel);



UPDATE clean_customers
SET acquisition_channel = STUFF(
acquisition_channel,
CHARINDEX(' ', acquisition_channel) + 1,
1,
UPPER(SUBSTRING(acquisition_channel, CHARINDEX(' ', acquisition_channel) + 1, 1))
)
WHERE CHARINDEX(' ', acquisition_channel) > 0;

--فحص الجدول 
SELECT
  COUNT(*) AS total_rows,
  SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS null_email,
  SUM(CASE WHEN governorate IS NULL THEN 1 ELSE 0 END) AS null_governorate_old,
  SUM(CASE WHEN governorate_clean IS NULL THEN 1 ELSE 0 END) AS null_governorate_clean,
  SUM(CASE WHEN signup_date IS NULL THEN 1 ELSE 0 END) AS null_signup_date_old,
  SUM(CASE WHEN signup_date_clean IS NULL THEN 1 ELSE 0 END) AS null_signup_date_clean,
  SUM(CASE WHEN birth_year IS NULL THEN 1 ELSE 0 END) AS null_birth_year,
  SUM(CASE WHEN acquisition_channel IS NULL THEN 1 ELSE 0 END) AS null_channel,
  SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS null_gender
FROM clean_customers;

SELECT signup_date, COUNT(*) AS n
FROM clean_customers
WHERE signup_date_clean IS NULL
  AND signup_date NOT LIKE '2027-%'
  AND signup_date NOT LIKE '1970-%'
GROUP BY signup_date
ORDER BY n DESC;
SELECT gender, COUNT(*) AS n FROM clean_customers GROUP BY gender ORDER BY n DESC;

SELECT acquisition_channel_clean, COUNT(*) AS n FROM clean_customers GROUP BY acquisition_channel_clean ORDER BY n DESC;

SELECT governorate_clean, COUNT(*) AS n FROM clean_customers GROUP BY governorate_clean ORDER BY n DESC;

SELECT MIN(signup_date_clean) AS earliest,
       MAX(signup_date_clean) AS latest
FROM clean_customers;

SELECT MIN(TRY_CONVERT(INT, birth_year)) AS min_year,
       MAX(TRY_CONVERT(INT, birth_year)) AS max_year
FROM clean_customers;

SELECT email, COUNT(*) AS n
FROM clean_customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY n DESC;



SELECT *
FROM clean_customers
WHERE email IN (
    SELECT email
    FROM clean_customers
    WHERE email IS NOT NULL
    GROUP BY email
    HAVING COUNT(*) > 1
)
ORDER BY email;

SELECT email
FROM clean_customers
WHERE email IS NOT NULL
  AND (email NOT LIKE '%@%.%' OR email LIKE '%.com.com%');


CREATE TABLE map_chanull (raw_value NVARCHAR(100), clean_value NVARCHAR(50));
INSERT INTO map_chanull(raw_value, clean_value) VALUES

(N'facebook Ads', N'Facebook Ads'),
(N'facebook', N'Facebook Ads'),
(N'fb Ads', N'Facebook Ads'),
(N'instagram', N'Instagram'),
(N'insta', N'Instagram'),
(N'tiktok Ads', N'TikTok Ads'),
(N'tiktok', N'TikTok Ads'),
(N'tik Tok', N'TikTok Ads'),
(N'google Ads', N'Google Ads'),
(N'google', N'Google Ads'),
(N'organic', N'Organic'),
(N'organic Search', N'Organic'),
(N'referral', N'Referral'),
(N'friend Referral', N'Referral');

ALTER TABLE clean_customers ADD acquisition_channel_clean NVARCHAR(50);

UPDATE t SET t.acquisition_channel_clean = m.clean_value FROM clean_customers t 
JOIN map_channel m ON LTRIM(RTRIM(LOWER(t.acquisition_channel))) = m.raw_value;
SELECT acquisition_channel, COUNT(*) AS n FROM clean_customers WHERE acquisition_channel_clean IS NULL AND acquisition_channel IS NOT NULL 
GROUP BY acquisition_channel;

EXEC sp_rename 'clean_customers.singup_date_clean', 'signup_date_clean', 'COLUMN';
EXEC sp_rename 'map_chanull', 'map_channel';

CREATE TABLE map_customer_dup (dup_id NVARCHAR(20), master_id NVARCHAR(20));


SELECT email, COUNT(*) AS n FROM clean_customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1 ORDER BY n DESC;
SELECT email, COUNT(*) AS n FROM clean_customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1 ORDER BY n DESC;
SELECT *
FROM clean_customers
WHERE email IN (
    SELECT email
    FROM clean_customers
    WHERE email IS NOT NULL
    GROUP BY email
    HAVING COUNT(*) > 1
)
ORDER BY email;
UPDATE map_governorate SET clean_value = N'Minya' WHERE raw_value = N'menia';
UPDATE clean_customers SET governorate_clean = N'Minya' WHERE LOWER(LTRIM(RTRIM(governorate))) = 'menia';

CREATE TABLE map_customer_dup (dup_id NVARCHAR(20), master_id NVARCHAR(20));
INSERT INTO map_customer_dup (dup_id, master_id) SELECT customer_id, master_id FROM
(SELECT customer_id, MIN(customer_id) OVER (PARTITION BY email, phone) AS master_id FROM clean_customers 
WHERE email IS NOT NULL AND phone IS NOT NULL) x WHERE customer_id <> master_id;
SELECT dup_id, COUNT(*) FROM map_customer_dup GROUP BY dup_id HAVING COUNT(*) > 1;
SELECT TOP 10 m.dup_id, m.master_id, c1.full_name, c2.full_name FROM map_customer_dup m 
JOIN clean_customers c1 ON c1.customer_id = m.dup_id JOIN clean_customers c2 ON c2.customer_id = m.master_id;

SELECT COUNT(*) FROM clean_orders WHERE customer_id IN (SELECT dup_id FROM map_customer_dup);
UPDATE o SET o.customer_id = m.master_id FROM clean_orders o JOIN map_customer_dup m ON o.customer_id = m.dup_id;
DELETE FROM clean_customers WHERE customer_id IN (SELECT dup_id FROM map_customer_dup);

SELECT COUNT(*) FROM clean_orders WHERE customer_id IN (SELECT dup_id FROM map_customer_dup);

SELECT COUNT(*) FROM clean_customers;
SELECT COUNT(*) FROM clean_orders WHERE customer_id NOT IN (SELECT customer_id FROM clean_customers);






















