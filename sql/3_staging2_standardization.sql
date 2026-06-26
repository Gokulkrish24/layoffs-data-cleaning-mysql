use world_layoffs_2025;

select * from ls
where company = 'Cabify';

select *, row_number() over(partition by company) as row_no
from ls;

with duplicate_table as (
select *, row_number() over(partition by company, location) as row_no
from ls)
select * from duplicate_table
where row_no > 1;

CREATE TABLE `layoffs_raw_2025_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` text,
  `row_no` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_raw_2025_staging2;

insert into layoffs_raw_2025_staging2
select *, row_number() over(partition by company, location) as row_no
from ls;

create view ls2 as select * from  layoffs_raw_2025_staging2;
drop view ls2;

select * from ls2 
where row_no > 1;

delete from ls2 
where row_no > 1;

#---------------------------------  standardizing data-----------------------------------

select company from ls2;

select company , trim(company)
from ls2;
select * from ls2 
where company like 'gorillas%';

delete from ls2
where company like 'gorillas %';

update ls2 set company = trim(company);

delete from ls2 where company ='byjus'; 

select  distinct country from ls2 order by country;

select country from ls2
where country in ('US','us','Us','USA','united states','United states');

update ls2 set country = 'United States'
where country in ('US','us','Us','USA','united states','United states');

update ls2 set country ='United Kingdom'
where country in ('UK','Uk','uk');

select country , trim(country)
from ls2;
update ls2 set country = trim(country);

select company from ls2 where binary left(company,1) between 'a' and 'z';

select company from ls2 where company = 'microsoft';

update ls2 set company = 'Microsoft'
where company = 'microsoft';

select  country from ls2 order by country;

select country from ls2 where binary left(country,1) between 'a' and 'z';

update ls2 set country =  concat(upper(left(country,1)),substring(country,2))
where binary left(country,1) between 'a' and 'z'; 

update ls2 set country= 'South Korea'
where country in ('South korea');

update ls2 set country= 'Saudi Arabia'
where country in ('Saudi arabia');

update ls2 set country = 'India'
where country in ('INDIA');

select distinct industry from ls2 order by industry;

select industry from ls2 where binary left(industry,1) between 'a' and 'z';

update ls2 set industry = concat(upper(left(industry,1)),substring(industry,2))
where binary left(industry,1) between 'a' and 'z';
 
update ls2 set industry = 'BNPL/Fintech'
where industry in ('BNPL/FinTech');

update ls2 set industry = 'Co-Working'
where industry in ('Co-working');

update ls2 set industry = 'E-commerce'
where industry in ('E Commerce', 'E-Commerce', 'Ecommerce');

update ls2 set industry = 'EdTech'
where industry in ('Edtech');

update ls2 set industry = 'Food Delivery'
where industry in ('Food delivery');

update ls2 set industry = 'PropTech'
where industry in ('Proptech');

update ls2 set industry = 'Quick Commerce'
where industry in ('Quick commerce');

update ls2 set industry = 'Ride Hailing'
where industry in ('Ride-Hailing');

update ls2 set industry = 'Technology'
where industry in ('Tech');

update ls2 set industry = trim(industry);

select * from layoffs_raw_2025_staging2;

select date from ls2;

SELECT `date`
FROM ls2
WHERE STR_TO_DATE(`date`, '%d-%m-%Y') IS NULL;

SELECT `date`,
       STR_TO_DATE(`date`, '%d-%m-%Y') AS converted
FROM ls2;

SELECT  `date` , STR_TO_DATE(`date`, '%d-%m-%Y') as format1, 
STR_TO_DATE(`date`, '%Y-%m-%d') AS format2,
    STR_TO_DATE(`date`, '%Y/%m/%d') AS format3,
    STR_TO_DATE(`date`, '%m/%d/%Y') AS format4
FROM ls2 order by date
;

select date, str_to_date(date, '%Y/%m/%d') from ls2 order by date;

select date, str_to_date(date,'%Y/%m/%d') from ls2 where str_to_date(date, '%Y/%m/%d') ;
UPDATE ls2
SET date = STR_TO_DATE(date,'%Y/%m/%d')
WHERE date LIKE '%/%';

update ls2 set date = '2025-01-01'
where date like 'J%';

alter table layoffs_raw_2025_staging2 modify column date DATE;

select * from ls2 where total_laid_off is null and percentage_laid_off is null;

delete from ls2 where total_laid_off is null and percentage_laid_off is null;

select * from ls2 where total_laid_off is null or total_laid_off ='';
select * from ls2 where percentage_laid_off is null or percentage_laid_off ='';
select * from layoffs_raw_2025_staging2;
select * from ls2 where percentage_laid_off ='';

update ls2 set percentage_laid_off = null 
where percentage_laid_off='';

alter table layoffs_raw_2025_staging2 drop row_no;

select * from ls2;


