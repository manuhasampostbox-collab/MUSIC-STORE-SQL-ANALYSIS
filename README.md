[README.md](https://github.com/user-attachments/files/30653076/README.md)

# Music Store Sales & Catalog Analysis (SQL)

SQL analysis of a digital music store's sales, catalog, and customer
data — built and run against a real SQLite database in this repo.

## About this project

The dataset is the well-known "Chinook"-style digital music store
schema (customers, invoices, tracks, albums, artists, genres,
employees) commonly used for SQL practice. All 10 queries in
`analysis.sql` were written from scratch for this project and verified
by running them against the loaded database — see `query_results.txt`
for the actual output of every query.

## What's here

- `dataset/` — raw CSVs (customers, invoices, tracks, albums, artists,
  genres, employees, playlists)
- `music_store.db` — SQLite database built by loading the CSVs
- `analysis.sql` — 10 original analysis queries
- `run_analysis.py` — loads the DB and executes every query, printing
  and saving results
- `query_results.txt` — actual verified output of every query
- `MusicDatabaseSchema.png` — schema diagram

## Questions answered

1. Top 10 best-selling tracks by revenue
2. Revenue and order count by country, with average order value
3. Top 5 genres by revenue and % share of total revenue
4. Monthly revenue trend across the dataset
5. Customer spend segmentation into quartiles (window function: `NTILE`)
6. Top-earning sales support employee by revenue of supported customers
7. Average track length vs. average revenue per sale, by genre
8. Churn-risk check: customers with no purchase in the most recent 2
   years of data (result: none found — every customer in this dataset
   purchased within the last 2 years, which is itself a useful finding)
9. Playlist variety: distinct genres per playlist
10. Running cumulative revenue over time (window function: `SUM() OVER`)

## Key findings

- **Rock** is the top genre by revenue (~55% of total), followed by
  Metal (~13%) and Alternative & Punk (~10%).
- The **USA** leads in both order count and total revenue, but the
  **Czech Republic** has the highest average order value (~$9.11).
- Revenue is fairly evenly distributed month-to-month with no strong
  seasonal spike in this dataset.
- All 3 sales support employees carry a comparable share of supported
  customer revenue (no single employee dominates).

## Reproducing this

```bash
python3 -c "
import sqlite3, pandas as pd, glob, os
conn = sqlite3.connect('music_store.db')
for f in glob.glob('dataset/*.csv'):
    name = os.path.splitext(os.path.basename(f))[0]
    pd.read_csv(f, encoding='utf-8-sig').to_sql(name, conn, if_exists='replace', index=False)
"
python3 run_analysis.py
```

## Tools

SQLite, Python (pandas, sqlite3)
