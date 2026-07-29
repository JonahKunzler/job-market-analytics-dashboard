-- Phase 2: SQL analysis against outputs/jobs.db
-- Run with: sqlite3 outputs/jobs.db < queries.sql
--
-- normalized_salary is filtered to 10000-500000 in salary queries below.
-- Phase 1 found HOURLY-labeled rows whose raw rate is really an annual
-- figure, which the normalization math blows up into the millions/billions
-- (see README Key Findings). listed_time only covers 2024-03-24 to
-- 2024-04-20 (~4 weeks) despite the dataset description claiming
-- 2023-2024 coverage, so "postings over time" is a daily-volume view of
-- that window, not a multi-month trend.

-- ============================================================
-- Page 1: Market Overview
-- ============================================================

-- Top 20 job titles by count
SELECT title, COUNT(*) AS n
FROM jobs
GROUP BY title
ORDER BY n DESC
LIMIT 20;

-- Job counts by work type
SELECT formatted_work_type, COUNT(*) AS n
FROM jobs
GROUP BY formatted_work_type
ORDER BY n DESC;

-- Job counts by experience level (NULL = not declared, 23.7% of postings)
SELECT
    COALESCE(formatted_experience_level, '(not declared)') AS experience_level,
    COUNT(*) AS n
FROM jobs
GROUP BY experience_level
ORDER BY n DESC;

-- Top 20 locations by count ("United States" is a remote/unspecified
-- placeholder, not a real city - handle separately from actual metros)
SELECT location, COUNT(*) AS n
FROM jobs
GROUP BY location
ORDER BY n DESC
LIMIT 20;

-- Postings per day (full listed_time range; see note above on coverage)
SELECT date(datetime(listed_time / 1000, 'unixepoch')) AS day, COUNT(*) AS n
FROM jobs
GROUP BY day
ORDER BY day;

-- ============================================================
-- Page 2: Skills In Demand
-- ============================================================

-- Top skills overall
SELECT s.skill_name, COUNT(*) AS n
FROM job_skills js
JOIN skills s ON s.skill_abr = js.skill_abr
GROUP BY s.skill_name
ORDER BY n DESC
LIMIT 20;

-- Does having a given skill pay more? avg salary with vs. without,
-- per skill, against the overall salaried population.
WITH salaried AS (
    SELECT job_id, normalized_salary
    FROM jobs
    WHERE normalized_salary BETWEEN 10000 AND 500000
),
totals AS (
    SELECT SUM(normalized_salary) AS sum_all, COUNT(*) AS n_all FROM salaried
),
with_skill AS (
    SELECT s.skill_abr, s.skill_name,
           SUM(sal.normalized_salary) AS sum_with,
           COUNT(*) AS n_with
    FROM skills s
    JOIN job_skills js ON js.skill_abr = s.skill_abr
    JOIN salaried sal ON sal.job_id = js.job_id
    GROUP BY s.skill_abr
)
SELECT
    w.skill_name,
    w.n_with,
    ROUND(w.sum_with / w.n_with, 0) AS avg_salary_with_skill,
    ROUND((t.sum_all - w.sum_with) / (t.n_all - w.n_with), 0) AS avg_salary_without_skill,
    ROUND(w.sum_with / w.n_with - (t.sum_all - w.sum_with) / (t.n_all - w.n_with), 0) AS pay_diff
FROM with_skill w, totals t
ORDER BY pay_diff DESC;

-- ============================================================
-- Page 3: Salary Trends
-- ============================================================

-- Avg salary by work type
SELECT formatted_work_type, ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary BETWEEN 10000 AND 500000
GROUP BY formatted_work_type
ORDER BY avg_salary DESC;

-- Avg salary by experience level
SELECT COALESCE(formatted_experience_level, '(not declared)') AS experience_level,
       ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary BETWEEN 10000 AND 500000
GROUP BY experience_level
ORDER BY avg_salary DESC;

-- Avg salary by title (top 20 by avg, restricted to titles with a
-- meaningful sample size so a single high/low posting can't skew it)
SELECT title, ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary BETWEEN 10000 AND 500000
GROUP BY title
HAVING COUNT(*) >= 20
ORDER BY avg_salary DESC
LIMIT 20;

-- Avg salary by location (same sample-size guard; "United States"
-- placeholder included but should be flagged/excluded in the viz)
SELECT location, ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary BETWEEN 10000 AND 500000
GROUP BY location
HAVING COUNT(*) >= 20
ORDER BY avg_salary DESC
LIMIT 20;

-- ============================================================
-- Page 4: Remote Work Patterns
-- ============================================================
-- remote_allowed only ever has 1.0 or NULL (no explicit 0), so this is
-- "explicitly flagged remote" vs. "not flagged" (unknown), not a true
-- remote/on-site split - see README Key Findings.

-- Posting counts: flagged remote vs. not flagged
SELECT
    CASE WHEN remote_allowed = 1 THEN 'Remote (flagged)' ELSE 'Not flagged remote' END AS remote_status,
    COUNT(*) AS n
FROM jobs
GROUP BY remote_status;

-- Avg salary: flagged remote vs. not flagged
SELECT
    CASE WHEN remote_allowed = 1 THEN 'Remote (flagged)' ELSE 'Not flagged remote' END AS remote_status,
    ROUND(AVG(normalized_salary), 0) AS avg_salary,
    COUNT(*) AS n
FROM jobs
WHERE normalized_salary BETWEEN 10000 AND 500000
GROUP BY remote_status;
