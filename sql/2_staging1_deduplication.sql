# -----------------DATA CLEANING---------------------------------------

create table layoffs_raw_2025_staging
like layoffs_raw_2025;

insert layoffs_raw_2025_staging
select * from l1;

select * from layoffs_raw_2025_staging;

create view ls as select * from  layoffs_raw_2025_staging;

select *, row_number() over(partition by company) as row_no
from ls;

select * from (
select *, row_number() over(partition by company) as row_no
from ls) as a1
where row_no > 1;

