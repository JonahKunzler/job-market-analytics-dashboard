# Job Market Analytics Dashboard

A 5-page Tableau Public dashboard exploring job demand, in-demand skills,
and salary patterns across ~124,000 LinkedIn job postings from a
4-week window in March–April 2024.

**TL;DR:** Only 29% of postings list a salary, and after excluding
mis-annualized outliers, the data shows contract work outpaying full-time,
a ~31% remote-work salary premium, and a >$50K/yr swing between the
highest- and lowest-paying skill categories. Full write-up below.

**Stack:** Kaggle CSV → pandas → SQLite → CSV export → Tableau Public

**Live dashboard: https://public.tableau.com/app/profile/jonah.kunzler/vizzes (Job Market Analytics Pages 1-4)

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

1. **Overview** — KPI tiles (total jobs, avg salary, top title) plus a
   headline postings-over-time trend line.
2. **Job Demand** — top 20 titles, jobs by experience level, jobs by work
   type, top locations, and postings over time broken out by top skill
   category.
3. **Skills Market** — most-requested skills, and a skills-by-experience-level
   heatmap.
4. **Salary Insights** — salary by title, salary by location, remote vs.
   not-flagged-remote, skill pay premium, and a salary distribution
   histogram (with a note on excluded outliers).
5. **Career Explorer** — Title / Location / Experience Level filters that
   cross-filter the salary-by-title view and the avg salary KPI.

## Key Findings

- **Contract work out-earns full-time.** Avg salary for Contract postings
  is $102,654 vs. $98,312 for Full-time — a counterintuitive result worth
  a second look before assuming full-time is always the higher-paying path.
- **Remote-flagged postings pay ~31% more.** $120,210 avg for postings
  explicitly flagged remote vs. $91,888 for postings not flagged — though
  see the Limitations note below on what "flagged" actually means here.
- **Location dominates salary more than title does.** Bay Area locations
  (San Mateo $199,605, Foster City $178,323, Mountain View $163,085) top
  the location rankings by a wide margin over most individual job titles.
- **Skill category pay premiums span more than $80K.** Product Management
  postings average $50,839 more than the rest of the market; Customer
  Service postings average $34,633 less. Engineering, Legal, and IT skew
  the market up; Manufacturing, Administrative, and Customer Service skew
  it down.
- **Salary rises predictably with seniority** — Executive ($196,770) >
  Director ($170,657) > Mid-Senior ($113,020) > Associate ($83,113) >
  Entry ($65,142) — a clean, expected progression that serves as a sanity
  check on the rest of the salary analysis.
- **The postings themselves are broad-market, not tech-specific.** Top
  titles are Sales Manager, Customer Service Representative, and Project
  Manager — this is a general labor-market dataset, not a tech-jobs-only
  one, which shapes how "in-demand skills" should be read (IT is #1, but
  Sales, Management, and Manufacturing aren't far behind).

### Data Quality Notes

- **Salary coverage is sparse.** Only 29.1% of postings (36,073 of 123,849)
  have any salary data. Any salary page is built on less than a third of
  the rows — call this out rather than implying it's dataset-wide.
- **`normalized_salary` has garbage outliers.** 96 rows exceed $500K/yr
  (up to $535.6M) — almost all `HOURLY`-labeled postings where the raw
  rate looks like an annual figure typed into the hourly field, then
  blown up by the normalization math. A few `YEARLY` rows are just
  fat-fingered. Filtered to $10K–$500K throughout the dashboard.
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

## Limitations

- **Salary figures represent ~29% of postings, not the full dataset.**
  Every salary chart is built on the subset of postings that listed a
  salary at all — treat these as directional, not exhaustive, and note
  that postings with salary listed may not be representative of postings
  without one (e.g. certain industries or company sizes may be more or
  less likely to disclose pay).
- **This is a LinkedIn-only sample, and a narrow one in time.** All
  postings come from a single platform, and `listed_time` only spans
  March 24 – April 20, 2024 (~4 weeks) despite the dataset description
  referencing "2023 and 2024" — so any "trend" shown here is a snapshot
  of one month's posting activity, not a multi-year pattern.
- **"Skills" are 35 coarse categories, not specific tools.** The
  `skills.csv` mapping used in v1 groups postings into broad buckets like
  "Information Technology," "Marketing," or "Engineering" — not granular
  tools or technologies (e.g. "Python," "SQL"). Read the Skills Market
  page as "which broad functions are in demand," not "which specific
  tools to learn."
- **`remote_allowed` is a one-sided flag, not a true remote/on-site
  split.** It only ever contains `1` or null — there's no confirmed
  "on-site" signal, so postings not flagged remote are of unknown work
  arrangement, not confirmed on-site.
