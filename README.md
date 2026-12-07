# Social Media Screen Time, Morning Phone Habits & Social Comparison

A beginner data analytics project exploring how daily screen time relates to two things: how soon people check their phone after waking, and how much they compare themselves to others, within a **simulated** Kaggle dataset of 7,000 records.

**Tools:** PostgreSQL (Supabase) · SQL · Python (pandas, SciPy, seaborn, matplotlib) · Jupyter in VS Code · Git & GitHub

> **Scope of this analysis**
> The dataset is **simulated**: its Kaggle page describes it as 7,000 simulated people, not survey responses from real individuals. All results describe patterns **in this dataset only**. They are **not** generalised to any real population and should not be read as evidence about real-world screen time or wellbeing. The project's purpose is to practise an end-to-end analysis workflow: database, SQL, Python, statistics and visualisation.

---

## Research questions

| | Question | Hypothesis (H₁) |
|---|---|---|
| **RQ1** | In this dataset, is there a relationship between how soon people check their phone after waking and their daily screen time? | Negative correlation: people who check their phone **sooner** after waking spend **more** hours on screens. |
| **RQ2** | In this dataset, is there a relationship between daily screen time and social comparison? | Positive correlation: more screen time goes with higher social comparison. |

Both are correlational questions, so the results show associations, not cause and effect.

## Key findings

| | Pearson r | Pearson p | Spearman ρ | Spearman p | Result |
|---|---|---|---|---|---|
| **RQ1** Minutes to first check ↔ Daily screen hours | .009 | .470 | .018 | .140 | **Not supported.** No statistically significant relationship was detected. |
| **RQ2** Daily screen hours ↔ Social comparison | .351 | < .001 | .323 | < .001 | **Supported.** Moderate positive relationship. |

> In this simulated dataset of 7,000 records, no statistically significant correlation was detected between minutes to first phone check after waking and daily screen hours (Pearson r = .01, p = .47; Spearman ρ = .02, p = .14), so H₁ for RQ1 was not supported. Daily screen hours showed a moderate positive correlation with social comparison (r = .35, ρ = .32, both p < .001), supporting H₁ for RQ2. These findings apply to this dataset only.

The median daily screen time rises steadily with social comparison score, from **2.0 hours** at a score of 1 to **5.35 hours** at a score of 10.

### RQ1: no detectable trend

![Scatter plot of minutes to first check vs daily screen hours](outputs/figures/rq1_scatter.png)

The trend line is almost flat: records with a quick first phone check and records with a late first check show about the same daily screen time. A non-significant result doesn't prove that no relationship exists, only that none was detected in this data.

### RQ2: screen time rises with social comparison

![Box plots of daily screen hours for each social comparison score](outputs/figures/rq2_boxplot.png)

Each box is one social comparison score. The line inside each box (the median) climbs from left to right.

### Descriptive statistics (n = 7,000 simulated records, no missing values in these variables)

| Variable | Mean | SD | Min | Max |
|---|---|---|---|---|
| Minutes to first check after waking | 20.01 | 13.98 | 0 | 111 |
| Daily screen hours | 3.30 | 1.88 | 0.2 | 14.0 |
| Social comparison (1–10) | 5.32 | 2.09 | 1 | 10 |

![Distributions of the three variables](outputs/figures/distributions.png)

Minutes and screen hours are **right-skewed**: most people sit at the low end, with a long tail of high values. That's why Spearman's ρ is reported alongside Pearson's r. Social comparison is roughly bell-shaped around 5–6.

---

## How the data flows

```
Kaggle CSV  →  Supabase (PostgreSQL)  →  SQL in VS Code  →  Python notebook  →  Charts & stats
```

1. **Source.** Downloaded the [Social Media Screen Time and Mental Health 2026](https://www.kaggle.com/datasets/uditjain13/social-media-screen-time-and-mental-health-2026) dataset from Kaggle (7,000 simulated records, 25 columns).
2. **Storage.** Imported the CSV into a Supabase PostgreSQL database as the table `analytics.raw_social_media_screen_time`.
3. **Connection.** Connected to Supabase using the **Session pooler** connection string (it works on IPv4 networks; the direct connection is IPv6-only). The connection string, including the password, lives in a private `.env` file that Git never uploads. `.env.example` shows the format.
4. **SQL in VS Code.** Used the **Database Client** extension with a **PostgreSQL** connection (SSL on) to profile the table: column types, nulls, ranges, means, SDs and correlations. Queries are in [`sql/`](sql/).
5. **Python.** The notebook reads the table straight from Supabase with SQLAlchemy and pandas, then uses SciPy for correlations with p-values and seaborn for charts.

## Project structure

```
├── README.md                ← you are here
├── requirements.txt         ← Python packages used
├── .env.example             ← template for the database connection (real .env is never uploaded)
├── data/
│   └── README.md            ← where to download the dataset
├── sql/
│   ├── 01_preview_table.sql
│   ├── 02_column_types.sql
│   └── 03_data_quality_and_descriptives.sql
├── notebooks/
│   └── rq_screen_time.ipynb ← main analysis
├── scripts/
│   ├── test_connection.py   ← checks that Python can reach Supabase
│   └── load_csv.py          ← loads the local CSV with pandas
├── outputs/figures/         ← saved charts
└── docs/
    └── progress-log.md      ← step-by-step learning log, including every error and fix
```

## How to run it

1. Install the packages:
   ```
   pip3 install -r requirements.txt
   ```
2. Get the data: download the CSV from Kaggle into `data/` (see [`data/README.md`](data/README.md)), then import it into your own PostgreSQL / Supabase database as `analytics.raw_social_media_screen_time`.
3. Copy `.env.example`, rename it to `.env`, and fill in your own connection details. The URL starts with `postgresql+psycopg://` so SQLAlchemy uses the psycopg 3 driver listed in `requirements.txt`, whichever SQLAlchemy version is installed.
4. Test the connection:
   ```
   python3 scripts/test_connection.py
   ```
   A timestamp means you're connected.
5. Open `notebooks/rq_screen_time.ipynb` in VS Code, select a Python kernel, and run the cells top to bottom.

## Limitations

- **Correlation, not causation.** Other factors, such as age, occupation or primary platform, could influence both screen time and social comparison.
- **Large sample, small p-values.** With 7,000 rows, even weak relationships can reach statistical significance, so effect size (r) matters more than p.
- **Simulated data, no generalisation.** The records are simulated, not collected from real people, and the dataset page doesn't say how they were generated. Patterns here may reflect how the data was simulated rather than real human behaviour, so the findings describe this dataset only.
- **Non-significant ≠ no effect.** For RQ1, failing to detect a relationship is not evidence that none exists.
- **Survey-style measures.** Screen hours and the 1–10 scales mimic self-report items, which in real studies may not match actual behaviour.

## Next steps

- Control for age and occupation (partial correlation or regression).
- Look at other wellbeing outcomes in the dataset, such as anxiety, FOMO and sleep.
- Compare relationships across the most-used platforms.

## About me

I'm a Registered Psychometrician and Clinical Research Coordinator building data analytics skills, with a focus on People, Learning and healthcare analytics. This is my first end-to-end project: setting up a cloud database, querying it with SQL, and analysing it in Python. The full learning journey, including every error I hit and how I fixed it, is in [`docs/progress-log.md`](docs/progress-log.md).
