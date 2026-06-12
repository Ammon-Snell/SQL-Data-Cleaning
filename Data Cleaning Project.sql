SELECT *
FROM layoffs;

-- Drop Duplicates

-- Standardaize Data

-- Null Values

-- Remove Unnecessary Columns and Rows

CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT layoffs_staging 
SELECT *
FROM layoffs;

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

WITH duplicate_cte AS(
SELECT *,
ROW_NUMBER() OVER(
partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage,
 country, funds_raised_millions) AS row_num
FROM layoffs_staging)

select *
from duplicate_cte
where row_num >= 2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage,
 country, funds_raised_millions) AS row_num
FROM layoffs_staging;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- Standardize Data 

SELECT distinct(company)
from layoffs_staging2;

update layoffs_staging2
set company = trim(company);

SELECT distinct industry
from layoffs_staging2
ORDER BY 1;

SELECT *
from layoffs_staging2
WHERE industry LIKE 'Crypto%';

UPDATE layoffs_staging2
set industry = 'Crypto'
WHERE industry LIKE 'crypto%';

SELECT DISTINCT country
from layoffs_staging2
order by 1;

UPDATE layoffs_staging2
set country = 'United States'
WHERE country like 'United States%';

select `date`, str_to_date(`date`, '%m/%d/%Y')
from layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Populate Null Values

select *
FROM layoffs_staging2
where total_laid_off is null;

SELECT *
FROM layoffs_staging2
where industry is null
or industry = '';

SELECT *
FROM layoffs_staging2
where company = 'Airbnb';

SELECT t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
    and t1.location = t2.location
WHERE (t1.industry is null or t1.industry = '')
and t2.industry is not null;

update layoffs_staging2
set industry = null
where industry = '';

UPDATE layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry is null
and t2.industry is not null;

-- drop nulls

DELETE 
FROM layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

ALTER table layoffs_staging2
drop column row_num;