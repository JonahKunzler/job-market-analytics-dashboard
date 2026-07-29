"""
Ingest the Kaggle "LinkedIn Job Postings" dataset into a SQLite DB
and export flattened CSVs for Tableau Public.

Usage:
    python build_dashboard_db.py --data-dir ./data

Expects:
    <data-dir>/postings.csv
    <data-dir>/jobs/job_skills.csv
    <data-dir>/mappings/skills.csv
"""

import argparse
import sqlite3
from pathlib import Path

import pandas as pd

POSTINGS_COLUMNS = [
    "job_id",
    "company_name",
    "title",
    "location",
    "formatted_work_type",
    "formatted_experience_level",
    "remote_allowed",
    "min_salary",
    "med_salary",
    "max_salary",
    "pay_period",
    "normalized_salary",
    "currency",
    "views",
    "applies",
    "listed_time",
    "original_listed_time",
]


def load_source_csvs(data_dir: Path):
    postings = pd.read_csv(
        data_dir / "postings.csv",
        usecols=lambda c: c in POSTINGS_COLUMNS,
        low_memory=False,
    )
    job_skills = pd.read_csv(data_dir / "jobs" / "job_skills.csv")
    skills = pd.read_csv(data_dir / "mappings" / "skills.csv")
    return postings, job_skills, skills


def build_database(db_path: Path, postings, job_skills, skills):
    conn = sqlite3.connect(db_path)
    postings.to_sql("jobs", conn, if_exists="replace", index=False)
    job_skills.to_sql("job_skills", conn, if_exists="replace", index=False)
    skills.to_sql("skills", conn, if_exists="replace", index=False)

    conn.execute("CREATE INDEX IF NOT EXISTS idx_jobs_job_id ON jobs(job_id)")
    conn.execute(
        "CREATE INDEX IF NOT EXISTS idx_job_skills_job_id ON job_skills(job_id)"
    )
    conn.execute(
        "CREATE INDEX IF NOT EXISTS idx_job_skills_skill_abr ON job_skills(skill_abr)"
    )
    conn.commit()
    return conn


def run_sanity_checks(conn):
    checks = {
        "job count": "SELECT COUNT(*) FROM jobs",
        "job_skills row count": "SELECT COUNT(*) FROM job_skills",
        "distinct skills": "SELECT COUNT(*) FROM skills",
        "jobs missing salary": (
            "SELECT COUNT(*) FROM jobs WHERE normalized_salary IS NULL"
        ),
        "top 5 skills": """
            SELECT s.skill_name, COUNT(*) AS n
            FROM job_skills js
            JOIN skills s ON s.skill_abr = js.skill_abr
            GROUP BY s.skill_name
            ORDER BY n DESC
            LIMIT 5
        """,
    }

    for label, query in checks.items():
        print(f"\n-- {label} --")
        result = conn.execute(query).fetchall()
        for row in result:
            print(row)


def export_tableau_csvs(conn, outputs_dir: Path):
    jobs_df = pd.read_sql_query("SELECT * FROM jobs", conn)
    jobs_df.to_csv(outputs_dir / "tableau_jobs.csv", index=False)

    job_skills_df = pd.read_sql_query(
        """
        SELECT js.job_id, s.skill_name
        FROM job_skills js
        JOIN skills s ON s.skill_abr = js.skill_abr
        """,
        conn,
    )
    job_skills_df.to_csv(outputs_dir / "tableau_job_skills.csv", index=False)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--data-dir", required=True, type=Path, help="Path to unzipped Kaggle data"
    )
    parser.add_argument(
        "--outputs-dir",
        default=Path("outputs"),
        type=Path,
        help="Where to write jobs.db and tableau_*.csv",
    )
    args = parser.parse_args()

    args.outputs_dir.mkdir(parents=True, exist_ok=True)
    db_path = args.outputs_dir / "jobs.db"

    postings, job_skills, skills = load_source_csvs(args.data_dir)
    conn = build_database(db_path, postings, job_skills, skills)

    run_sanity_checks(conn)
    export_tableau_csvs(conn, args.outputs_dir)

    conn.close()
    print(f"\nDone. Wrote {db_path} and tableau_*.csv to {args.outputs_dir}/")


if __name__ == "__main__":
    main()
