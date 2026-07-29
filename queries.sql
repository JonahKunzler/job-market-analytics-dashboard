-- Phase 2: SQL analysis against outputs/jobs.db
-- Run with: sqlite3 outputs/jobs.db < queries.sql

-- Most in-demand skills overall
SELECT s.skill_name, COUNT(*) AS n
FROM job_skills js
JOIN skills s ON s.skill_abr = js.skill_abr
GROUP BY s.skill_name
ORDER BY n DESC
LIMIT 20;

-- Median salary by work type
SELECT formatted_work_type, ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary IS NOT NULL
GROUP BY formatted_work_type
ORDER BY avg_salary DESC;

-- Remote vs on-site posting counts
SELECT
    CASE WHEN remote_allowed = 1 THEN 'Remote' ELSE 'On-site' END AS remote_status,
    COUNT(*) AS n
FROM jobs
GROUP BY remote_status;

-- Top locations by job count
SELECT location, COUNT(*) AS n
FROM jobs
GROUP BY location
ORDER BY n DESC
LIMIT 20;

-- Experience level vs average salary
SELECT formatted_experience_level, ROUND(AVG(normalized_salary), 0) AS avg_salary, COUNT(*) AS n
FROM jobs
WHERE normalized_salary IS NOT NULL
GROUP BY formatted_experience_level
ORDER BY avg_salary DESC;
