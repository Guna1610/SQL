-- Data Cleaning

select * 
from layoffs;

-- 1. Remove Duplicates
-- 2. Standardized the Data
-- 3. NUll Values or Blank Values
-- 4. Remove Any Columns or Rows

-- creating a copy of layoffs table called duplicate table for doing the above experiments 
create table layoffs_staging
like layoffs;

-- checking whether the table is created or not
select * 
from layoffs_staging;

-- inserting contents from original table to the duplicate table
insert layoffs_staging 
select * 
from layoffs;

-- checking whether the data has duplicate values
select *,
row_number() over(
partition by company,industry,total_laid_off,percentage_laid_off, `date`) as row_num
from layoffs_staging;

-- creating a duplicate common table expression for accessing and visualizing purpose
##  whenever we want to see
with duplicate_cte as 
(select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`,
stage, country, funds_raised_millions) as row_num
from layoffs_staging
)
select *
from duplicate_cte
where row_num > 1;

select * 
from layoffs_staging
where company = 'casper';

-- trying to delete the duplicate values within the created cte but the delete option is not updatable
with duplicate_cte as 
(select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`,
stage, country, funds_raised_millions) as row_num
from layoffs_staging
)
delete
from duplicate_cte
where row_num > 1;

## creating the another table layoffs_stagging2 like layoffs_staging1
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * 
from layoffs_staging2;

insert into layoffs_staging2
select * ,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`,
stage, country, funds_raised_millions) as row_num
from layoffs_staging;

select * 
from layoffs_staging2
where row_num > 1;

delete 
from layoffs_staging2
where row_num > 1;

select * 
from layoffs_staging2;

-- Standardizing Data - finding issues in the data and fixing it

select company ,trim(company)
from layoffs_staging2;

update layoffs_staging2
set company = trim(company);

select *
from layoffs_staging2
where industry like 'crypto%';

update layoffs_staging2
set industry = 'crypto'
where industry like 'crypto%';

select distinct industry 
from layoffs_staging2
order by 1;

select distinct country 
from layoffs_staging2
order by 1;

select distinct country, trim(trailing '.' from country)
from layoffs_staging2
order by 1;

update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'united states%';

select * 
from layoffs_staging2;


select `date`,
str_to_date(`date`, '%m/%d/%Y') as date
from layoffs_staging2;

update layoffs_staging2
set `date` = str_to_date(`date`, '%m/%d/%Y');

select date 
from layoffs_staging2;


alter table layoffs_staging2
modify column `date` date;

-- checking for the null values and removing it.
select * 
from layoffs_staging2
where total_laid_off is null 
and percentage_laid_off is null;

select * 
from layoffs_staging2
where industry is null
or industry ='';


select * 
from layoffs_staging2
where company = 'Bally%';

update layoffs_staging2
set industry = null
where industry = '';


select t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
    on t1.company = t2.company
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;


update layoffs_staging2 t1
join layoffs_staging2 t2
    on t1.company = t2.company
set t1.industry = t2.industry 
where t1.industry is null 
and t2.industry is not null;

select * 
from layoffs_staging2;


select *
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete 
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select * 
from layoffs_staging2;

alter table layoffs_staging2
drop column row_num;
