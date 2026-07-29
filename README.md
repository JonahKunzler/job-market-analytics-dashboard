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

This produces `outputs/jobs.db`, `outputs/tableau_jobs.csv`, and
`outputs/tableau_job_skills.csv`.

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

_TODO — fill in after Phase 3 analysis._
