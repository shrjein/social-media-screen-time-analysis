# Progress Log

> This log was written while the project lived in a folder called `Project 1` inside a larger learning repo. Folder names in older entries (`02_sql`, `03_notebooks`, `04_output`) were later renamed to `sql`, `notebooks` and `outputs`.

## 2026-11-27

- Continued practicing SQL for the social media screen-time and mental-health dataset.
- Corrected the sample query to use `SELECT *`, a `FROM` clause, double quotes around the table name (it starts with numbers), and `LIMIT 10`.
- Investigated why the VS Code SQL editor could not connect. The file had pointed to local PostgreSQL at `127.0.0.1:5433`, while the saved local connection shown in VS Code used port `5432`. Removing the file's active-connection line left the editor without a selected connection.
- Found that the VS Code **SQL Book - Database Client** view asks for a kernel. Did not install one; a notebook kernel is separate from a database connection.
- Supabase SQL Editor is currently where I can run SQL. Connecting Supabase to VS Code is still a future task; I plan to investigate the Supabase connection string later.
- Next: choose a known database connection in VS Code, test it with `SELECT 1;`, then confirm the dataset table has been imported into that database before querying it.

## 2026-12-07 — Connected Python (VS Code) to my Supabase database

**Goal:** Get my Python code in VS Code to talk to my Supabase database, keep my password safe from GitHub, and test the connection.

**Result:** ✅ Connected. The test printed a timestamp from the database.

### Quick glossary (plain words)

- **Supabase** – a website that hosts my PostgreSQL ("Postgres") database online.
- **Connection string** – one long address that tells Python where my database is and how to log in. It looks like `postgresql://user:password@host:port/database`.
- **Terminal (zsh)** – the window where I type *commands* (like `cd`, `pip3`, `python3`, `git`). It does **not** understand Python code.
- **`.py` file** – where Python code goes. I run it from the terminal with `python3 filename.py`.
- **`.env` file** – a private text file that holds secrets (my database password). It stays on my laptop only.
- **`.gitignore` file** – a list of files Git should never upload to GitHub. It must be a **file**, not a folder.
- **Package / driver** – add-on code Python needs. I install packages with `pip3 install ...`.

---

### Step 1 — Get the connection string from Supabase

1. Supabase dashboard → click **Connect** (top of the page).
2. Supabase first showed the **Direct connection** (`db.<project-id>.supabase.co:5432`).
   - ⚠️ The direct connection only works on IPv6 networks, and many home/office networks are IPv4 only, so it may time out.
3. I switched to the **Shared pooler (Session mode)** connection instead, which works on IPv4:
   - host: `aws-0-ap-southeast-1.pooler.supabase.com`
   - port: `5432`
   - database: `postgres`
   - user: `postgres.<project-id>` ← **note:** the username includes my project ID, not just `postgres`.
4. Reminder: if the password has special characters (`@`, `#`, `%` …) they must be "percent-encoded" (e.g. `@` → `%40`). Easier: use a password with only letters and numbers.
5. Skipped the optional "Install Agent Skills" step (`npx skills add supabase/agent-skills`). It is only for AI coding tools and isn't needed for the database to work.

### Step 2 — Save the password safely in `.env`

1. In the `Project 1` folder, created a file named `.env` with one line (real password, no square brackets):
   ```
   DATABASE_URL=postgresql://postgres.<project-id>:MY_PASSWORD@aws-0-ap-southeast-1.pooler.supabase.com:5432/postgres
   ```
2. **Never** paste the password into a `.py` file or commit `.env` to GitHub.

### Step 3 — Write the test script

Created `test_connection.py` in the `Project 1` folder:

```python
import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()                                    # reads my .env file
engine = create_engine(os.getenv("DATABASE_URL"))  # sets up the connection

df = pd.read_sql("SELECT now();", engine)        # asks the database for the current time
print(df)
```

Installed the packages it needs (in the terminal):

```
pip3 install sqlalchemy psycopg2-binary python-dotenv pandas
```

### Step 4 — Run it (and fix the errors along the way)

#### ❌ Error 1 — `zsh: command not found: import`

```
zsh: command not found: import
zsh: command not found: from
zsh: number expected
```

- **What happened:** I pasted the Python code directly into the terminal.
- **Why:** The terminal only understands shell commands. It read each Python line as a command and failed.
- **Fix:** Put the code in a `.py` file, save it, then run the file from the terminal:
  ```
  python3 test_connection.py
  ```
- 💡 **Remember:** "command not found" on lines like `import` / `from` = Python code is in the terminal instead of a `.py` file.

#### ❌ Error 2 — `can't open file ... [Errno 2] No such file or directory`

```
can't open file '/Users/.../Project 1/"/Users/.../Project 1/.gitignore/test_connection.py"': [Errno 2] No such file or directory
```

- **What happened:** By accident, `.gitignore` had been created as a **folder**, and `test_connection.py` was saved *inside* it. The folder name `Project 1` also has a space, which made the path quoting messy.
- **Fix** (run one line at a time in the terminal):
  ```
  cd "/Users/<your-name>/Projects/My Project"            # go to the project (quotes because of the space)
  ls -a .gitignore                                      # see what's inside the wrong folder
  mv .gitignore/test_connection.py .                    # move the Python file out
  rmdir .gitignore                                      # delete the now-empty folder
  echo ".env" > .gitignore                              # create the real .gitignore FILE
  ```
  (If `.env` had also been inside, I'd run `mv .gitignore/.env .` before `rmdir`.)
- 💡 **Remember:** `.gitignore`, `.env` and `test_connection.py` should sit **side by side** in the project folder. Files starting with a dot are hidden in Finder but visible in VS Code.
- 💡 **Remember:** Paths with spaces need quotes: `cd "Project 1"`.

#### Filling in `.gitignore`

Replaced the one-line `.gitignore` with a fuller list for Python data projects on a Mac:

```
# Secrets: never upload these
.env

# Python cache files
__pycache__/
*.pyc

# Virtual environments, if you make one later
venv/
.venv/

# Mac system files
.DS_Store

# Jupyter notebook autosaves
.ipynb_checkpoints/

# VS Code personal settings
.vscode/
```

- The most important line is `.env`. The rest keeps clutter out of my GitHub portfolio.
- Never commit raw work data (participant/patient info) to GitHub, even in a private repo.

#### ⚠️ Not really an error — `fatal: pathspec '.env' did not match any files`

```
git rm --cached .env
fatal: pathspec '.env' did not match any files
```

- **What it means:** Git was **never** tracking `.env`, so there was nothing to remove. ✅ Good news: my password was never committed.
- `git rm --cached .env` is only needed if `.env` shows up in `git status`.

#### ❌ Error 3 — `ModuleNotFoundError: No module named 'psycopg'`

```
File ".../sqlalchemy/dialects/postgresql/psycopg.py", line 498, in import_dbapi
    import psycopg
ModuleNotFoundError: No module named 'psycopg'
```

- **Good sign first:** Python *did* find my `.env` and read the database address.
- **Why:** My SQLAlchemy version uses the newer Postgres driver `psycopg` (version 3) by default, but I had only installed the older one, `psycopg2-binary`.
- **Fix:**
  ```
  pip3 install "psycopg[binary]"
  ```
  (Quotes are needed in zsh because of the square brackets.)
- **Backup fix** (if that install fails): in `.env`, change the start of the URL from `postgresql://` to `postgresql+psycopg2://`.
- 💡 **Remember:** `ModuleNotFoundError: No module named 'X'` = a package is missing → `pip3 install X`.

#### ✅ Success

```
python3 test_connection.py
                               now
0 2026-12-06 23:08:38.926402+00:00
```

- The time is in **UTC** (the database server's time), which is why it shows Dec 6, 11:08 PM instead of my local Dec 7 time. That's normal.


#### ❌ Error 4 — VS Code Database Client: `Connect timeout!`

- **What happened:** The Supabase connection in the VS Code **Database Client** sidebar kept showing "Connect timeout!", even though `test_connection.py` worked.
- **Why:** The connection had a **dolphin icon** 🐬, which means it was set up as **MySQL**. Supabase is **PostgreSQL**, so it could never connect. There was also an extra connection to the wrong region (`aws-0-ap-northeast-2`).
- **Fix:**
  1. Right-click each wrong connection → **Delete**.
  2. **+** (Create Connection) → **Server Type: PostgreSQL**.
  3. Host `aws-0-ap-southeast-1.pooler.supabase.com`, port `5432`, username `postgres.<project-id>`, my password, database `postgres`.
  4. Turn **SSL on**, then **Connect**. The icon should be an elephant 🐘.
  5. Test with `SELECT 1;`
- 💡 **Remember:** Check the icon. 🐬 = MySQL, 🐘 = PostgreSQL. Supabase always needs **PostgreSQL**.

---

### Commands I used today (cheat sheet)

| Command | What it does |
|---|---|
| `cd "path/to/folder"` | Go into a folder (use quotes if the name has spaces) |
| `ls -a` | List everything in a folder, including hidden dot-files |
| `mv source destination` | Move a file (`.` means "here") |
| `rmdir foldername` | Delete an **empty** folder |
| `echo ".env" > .gitignore` | Create/overwrite a file with that one line |
| `pip3 install package-name` | Install a Python package |
| `python3 file.py` | Run a Python file |
| `git status` | See what Git will upload |
| `git rm --cached file` | Stop Git tracking a file (keeps my local copy) |

### Key lessons

1. **Terminal ≠ Python.** Commands go in the terminal; Python code goes in a `.py` file.
2. **Secrets go in `.env`, and `.env` goes in `.gitignore`.**
3. **Read the last line of an error first** — it usually names the problem (missing file, missing module, etc.).
4. On Supabase, use the **Session pooler** connection, and the username is `postgres.<project-id>`.

### Next steps

- [x] Commit to GitHub: `git add .` → `git status` (check `.env` is **not** listed) → `git commit -m "Connect to Supabase Postgres database"` → `git push`
- [x] Load a practice dataset into a Supabase table and query it from Python.
- [ ] Confirm the new PostgreSQL connection in VS Code Database Client works with `SELECT 1;`.

## 2026-12-07 (later) — Analysis and turning this into a portfolio project

- Wrote two research questions and hypotheses (see README), then ran data-quality checks, descriptive stats and correlations in SQL and Python.
- **RQ1:** no relationship between minutes to first phone check and daily screen hours (r = .009, p = .47). **RQ2:** moderate positive relationship between daily screen hours and social comparison (r = .351, ρ = .323, p < .001).
- 💡 `p = 0.0000` in Python output isn't really zero; it's just very small. Report it as **p < .001**.

#### ❌ Error 5 — Saved chart was a blank image

- **What happened:** `plt.savefig(...)` was in its own cell after the chart, and the saved PNG was empty.
- **Why:** `plt.show()` finishes the chart. Anything after it starts a new, empty figure.
- **Fix:** put `plt.savefig(...)` in the **same cell**, **before** `plt.show()`.

#### ❌ Error 6 — `trailing junk after numeric literal` / `relation ... does not exist`

- **Why:** the table name started with numbers (`000_...`), so Postgres read it as a number. With quotes added, the name still didn't exist in Supabase, because the table there is `analytics.raw_social_media_screen_time`.
- **Fix:** use the real table name with its schema: `analytics.raw_social_media_screen_time`. Table names that start with a letter don't need quotes.

#### ❌ Error 7 — Querying column info returned an error

- **Why:** `column_name`, `data_type` and similar live in `information_schema.columns`, not in the data table.
- **Fix:** `FROM information_schema.columns WHERE table_schema = 'analytics' AND table_name = 'raw_social_media_screen_time'`.

#### Git lessons today

- `dquote>` in the terminal = an unclosed `"`. Press **Ctrl + C** and retype the command with both quotes.
- "Changes not staged for commit" = nothing in the box yet → `git add` first, then `git commit`.
- Merge conflict in `.DS_Store` (a Mac junk file) → `git rm --cached` it and add `.DS_Store` to `.gitignore`.

#### Reorganised into a standalone portfolio repo

- Moved the project into its own folder and GitHub repo: `social-media-screen-time-analysis`.
- Clean structure: `data/`, `sql/`, `notebooks/`, `scripts/`, `outputs/figures/`, `docs/`.
- The raw CSV and `.env` stay on my computer only (both in `.gitignore`). `.env.example` shows others the format.

