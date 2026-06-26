use world_layoffs_2025;
select * from world_layoffs_2025.layoffs_raw_2025;
create view l1 as select * from layoffs_raw_2025;
select * from l1;

create table layoffs_raw_2025_staging
like layoffs_raw_2025;

insert layoffs_raw_2025_staging
select * from l1;

select * from layoffs_raw_2025_staging order by company;

