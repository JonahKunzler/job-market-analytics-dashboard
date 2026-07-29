# Job Market Analytics Dashboard

A 4-page Tableau Public dashboard exploring in-demand skills, salary trends,
and remote-work patterns in tech job postings.

**Stack:** Kaggle CSV → pandas → SQLite → CSV export → Tableau Public

**Live dashboard:** _link here once published_

## Data Source

[arshkon/linkedin-job-postings](https://www.kaggle.com/datasets/arshkon/linkedin-job-postings)
(Kaggle). Not committed to this repo — see Setup below.

> Every day, thousands of companies and individuals turn to LinkedIn in search
> of talent. This dataset contains a nearly comprehensive record of 124,000+
> job postings listed in 2023 and 2024. Each individual posting contains
> dozens of valuable attributes for both postings and companies, including
> the title, job description, salary, location, application URL, and
> work-types (remote, contract, etc), in addition to separate files
> containing the benefits, skills, and industries associated with each
> posting. The majority of jobs are also linked to a company, which are all
> listed in another csv file containing attributes such as the company
> description, headquarters location, and number of employees, and follower
> count.
>
> With so many datapoints, the potential for exploration of this dataset is
> vast and includes exploring the highest compensated titles, companies, and
> locations; predicting salaries/benefits through NLP; and examining how
> industries and companies vary through their internship offerings and
> benefits. Future updates will permit further exploration into time-based
> trends, including company growth, prevalence of remote jobs, and demand of
> individual job titles over time.
>
> — [dataset description](https://www.kaggle.com/datasets/arshkon/linkedin-job-postings), arshkon on Kaggle

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install pandas
```

Download the dataset from Kaggle and unzip into `data/` so you have:

```
data/postings.csv
data/jobs/job_skills.csv
data/mappings/skills.csv
```

Then run:

```bash
python build_dashboard_db.py --data-dir ./data
```

This produces `outputs/jobs.db`, `outputs/tableau_jobs.csv`,
`outputs/tableau_job_skills.csv`, and `outputs/tableau_skill_premium.csv`.

## Analysis

`queries.sql` holds the SQL used to sanity-check and explore the data
(top skills, salary by work type/experience level, remote vs. on-site,
top locations).

## Dashboard Pages

1. _TODO_
2. _TODO_
3. _TODO_
4. _TODO_

## Key Findings

_Phase 1 data-quality notes below; narrative findings from the dashboard
itself still TODO after Phase 3._

- **Salary coverage is sparse.** Only 29.1% of postings (36,073 of 123,849)
  have any salary data. Any salary page is built on less than a third of
  the rows — call this out rather than implying it's dataset-wide.
- **`normalized_salary` has garbage outliers.** 96 rows exceed $500K/yr
  (up to $535.6M) — almost all `HOURLY`-labeled postings where the raw
  rate looks like an annual figure typed into the hourly field, then
  blown up by the normalization math. A few `YEARLY` rows are just
  fat-fingered. Filter to roughly $10K–$500K before charting; don't trust
  a raw average.
- **Work type is dominated by Full-time (79.8%)**, so work-type
  comparisons will always be lopsided toward one bucket.
- **Experience level is often missing** — 23.7% of postings have no
  `formatted_experience_level` at all, almost as many as the top category
  (Mid-Senior, 33.5%).
- **`remote_allowed` is a weak signal.** Only 12.3% of postings are
  flagged `1.0`; the rest are null rather than an explicit `0`, so it
  reads as "explicitly allows remote," not a true remote/on-site split.
- **Top "location" is a placeholder.** "United States" (8,125 postings)
  is the single most common location value — it represents
  remote/unspecified postings, not a real city, and should be handled
  separately from actual metros (NYC, Chicago, Houston, etc.).
