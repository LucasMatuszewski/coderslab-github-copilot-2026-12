# Exercise: agents in your daily data work (SQL, Pandas, Spark, Elasticsearch, legacy)

> A self-paced exercise (in class, if time allows, or as homework after the course).
> It needs no web dev or TypeScript. Pick ONE variant closest to your daily work.
> Every variant trains the same course concepts - context (`AGENTS.md`), the
> verification loop, permissions, skills, headless mode - just on YOUR tools.
>
> **Safety rule (mandatory): never connect an agent to a production database.**
> We work on synthetic data or a copy. At work, the target setup is: a separate
> **read-only** DB user + deny rules in `/permissions` (e.g. deny on `psql.*DROP`,
> `DELETE`, `UPDATE`).

## Shared setup (5 min)

1. A new folder outside the course repo, e.g. `~/data-agent-lab`, with `git init` in it (agent = commit often).
2. Start `claude` and ask it to create an `AGENTS.md` for that folder - provide: your SQL dialect / tool versions, naming conventions, the "SELECT only on databases" rule, and the rule "verify every analysis result with a second, independent query".
3. Exercise data (variants A-D use the same dataset) - **option A (recommended): the ready set from the course repo** `course-materials/exercise-data/` (an electronics store: ~5000 orders, 24 months, warranty claims, 4 hidden patterns + the `kb/` product sheets for RAG; details in the README there):

```bash
python3 <repo>/course-materials/exercise-data/load-sqlite.py
```

or `node load-sqlite.mjs` (built-in `node:sqlite`), and for Java `load-h2.sql` (H2 + CSVREAD). This creates `lab.db` in the current directory. After finishing the analysis, compare your results with the trainer's debrief.

**Option B:** generate your own data with an agent:

```text
Generate a synthetic e-commerce dataset for analytics exercises. Create:
1. schema.sql - DDL for tables: products (id, name, category, price, supplier), customers (id, name, country, created_at), orders (id, customer_id, order_date, status), order_items (order_id, product_id, quantity, unit_price), complaints (id, order_id, product_id, reason_category, created_at, resolved_at, decision).
2. CSV files with realistic data: ~200 products, ~1000 customers, ~8000 orders over 24 months, ~600 complaints.
3. Hide 3 non-obvious patterns in the data (e.g. one supplier with rising complaint rate, a seasonal sales spike, one country with high order-cancellation rate) and write them to hidden-patterns.md - I will check later whether analysis finds them.
4. load.py - a script that creates lab.db (SQLite) and imports the CSVs. Run it and verify row counts with SELECT COUNT(*).
```

---

## Variant A - SQL (Postgres / Oracle / MS SQL Server / SQLite)

The following prompts (each one is a separate task; after each, VERIFY the result yourself - that is your expert role):

```text
Explore lab.db: list tables, row counts, and describe relationships. Generate an entity-relationship diagram as Mermaid in docs/erd.md. Add a short data dictionary (column -> meaning).
```

```text
Analysis task: find the top 5 products by complaint rate (complaints per units sold), monthly complaint trend per category, and average time-to-resolution per decision type. For EVERY result: show the SQL, run it, then verify it with a second, differently-constructed query (e.g. different join order or a window function) and compare results. Save the report to docs/analysis-report.md.
```

```text
Take the 3 heaviest queries from docs/analysis-report.md and optimize them: show EXPLAIN QUERY PLAN before and after, propose indexes, create them, and measure the difference. Document in docs/optimization.md.
```

**Dialect migration** (for people coming from Oracle / MS SQL - paste your own, anonymized snippet):

```text
Here is an Oracle PL/SQL procedure [or T-SQL stored procedure]: <PASTE>. 
1. Explain step by step what it does (business logic, edge cases).
2. Translate it to PostgreSQL (PL/pgSQL). List every dialect difference you had to handle (data types, NVL/ISNULL, sequences, ROWNUM/TOP, MERGE, error handling).
3. Write a test script that runs both versions against equivalent sample data and compares outputs row by row.
```

Final check: compare the agent's conclusions with the trainer's debrief, or, with your own data, with the `hidden-patterns.md` you created. Which patterns did it find? Which did it miss, and why (too little data in context? a wrong query?).

## Variant B - Pandas / Python

```text
Load the CSVs from this folder into Pandas. Do a data-quality audit: missing values, duplicates, dtype problems, outliers, referential integrity between the files. Write findings to docs/dq-report.md, then write clean.py that fixes the issues (document every decision) and produces cleaned parquet files.
```

```text
TDD on data: write pytest tests FIRST for a function monthly_complaint_rate(category) -> DataFrame (edge cases: empty month, category with zero sales, complaint without matching order). Then implement it in analysis.py. Run tests, show them failing first, then passing.
```

```text
Build report.py that generates a monthly management report (charts with matplotlib saved to reports/) answering: sales trend per category, complaint-rate ranking, anomaly detection month-over-month. Find the 3 hidden patterns in this dataset and describe them.
```

## Variant C - Spark / Scala

The VM may lack the resources - this variant is best run locally or as homework (`pip install pyspark`).

```text
Convert analysis.py (Pandas) to a PySpark job spark_job.py: same results, but written for scale - explain every choice (broadcast join vs shuffle, partitioning by order_date, caching). Run it locally on the CSVs and compare outputs with the Pandas version.
```

```text
Here is a legacy Scala Spark job from my team: <PASTE anonymized>. Document what it does (inputs, outputs, transformations as a Mermaid flow), point out performance smells (shuffles, UDFs that could be native functions, skew risks), and propose a refactoring plan with the 3 highest-impact changes first.
```

## Variant D - Elasticsearch

Without a local ES - we practice "dry" on mappings (the agent has to understand Query DSL anyway):

```text
Create mappings.json for an index of the complaints data (proper types: keyword vs text, dates, nested order items). Then translate these natural-language questions into Elasticsearch Query DSL (aggregations included) and explain each: (1) complaint count per category per month in 2026, (2) top suppliers by complaint rate, (3) full-text search "screen flicker" in complaint reasons filtered to laptops, (4) percentile of time-to-resolution. Validate every query is syntactically correct against mappings.json.
```

Have access to a test cluster? Ask the agent for a curl/Python script that creates the index, loads the CSVs through the bulk API and actually runs the queries.

## Variant E - Legacy code (Delphi / C# / old Java)

See also the existing example: `Legacy-Code-JFTP-modernization.md`. Paste your own, anonymized module (100-500 lines):

```text
Here is a legacy Delphi unit [or C# class]: <PASTE>.
1. Document it: purpose, public API, side effects, hidden business rules, a Mermaid sequence diagram of the main flow.
2. Write characterization tests (golden-master style): given these example inputs, capture current outputs as the expected baseline - in the legacy language if testable, otherwise as a table of input->output in docs/characterization.md.
3. Propose a migration plan to <C#/.NET 8 / Java 21>: order of extraction, risks, what must NOT change.
```

---

## Bonus - knowledge base / RAG (sqlite-vec)

`course-materials/exercise-data/kb/` holds 12 product sheets (specs + "znane problemy",
deliberately correlated with the `complaints` data - e.g. the Nexon X15 battery). A ready
prompt for a `search_kb` tool with embeddings in SQLite (the `sqlite-vec` extension) is in
`exercise-data/README.md`. For Java: FTS in H2 or PGVector/Elasticsearch.

---

## What you practiced (mapped to course modules)

- `AGENTS.md` with DB conventions = context engineering (module 1.3)
- "Verify with a second query", EXPLAIN before/after = the verification loop, TDD (modules 2.4, 3.2)
- Read-only, deny rules, synthetic data = permissions and security (module 1.2)
- A repeatable SQL-review style? Make it a **skill** (module 2.2)
- Daily report: `claude -p "Generate a report from lab.db to reports/$(date +%F).md"` in cron/Jenkins = headless CI/CD (module 3.3)
