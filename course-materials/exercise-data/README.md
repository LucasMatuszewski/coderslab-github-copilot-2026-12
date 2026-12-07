# Exercise data: an electronics store (orders, warranty claims, product sheets)

A ready, deterministic dataset for DB / BI / BE exercises and for the analytics module
of the course application. Consistent with the application's domain (electronics
returns and warranty claims): the same equipment categories, `ai/human` decisions,
and product sheets for the devices a customer can report.

## Contents

| File | What it is |
|---|---|
| `csv/*.csv` | 5 tables: products (60), customers (800), orders (~5000, 24 months), order_items (~6900), complaints (~435) |
| `schema.sql` | DDL (SQLite/ANSI). Deliberately WITHOUT indexes - adding them is part of the optimization exercise |
| `load-sqlite.py` | `python3 load-sqlite.py` -> creates `lab.db` in the current directory (pure Python, no dependencies) |
| `load-sqlite.mjs` | `node load-sqlite.mjs` -> the same via the built-in `node:sqlite` (Node 22.5+, no npm install) |
| `load-h2.sql` | The Java variant: H2 + `CSVREAD` (run from this directory, instructions in the file's comment) |
| `kb/*.md` | 12 product sheets (spec, warranty, KNOWN ISSUES) - the knowledge base for RAG exercises |

## Quick start

```bash
python3 load-sqlite.py
```

```bash
node load-sqlite.mjs
```

Java/H2: see `load-h2.sql`. Other databases (Postgres/Oracle/MSSQL): run `schema.sql`
(an agent will make the minor type fixes for you) and import the CSVs with your own
client - or simply ask an agent: "load the CSVs from this folder into my local Postgres, adapt schema.sql".

Exercises that use this data: `../Prompt examples/Data-work-agent-exercises-SQL-Pandas-Spark.md`
and the application's analytics module: `../Prompt examples/PRD-analytics-SQL-module-returns-app.md`.

## The `kb/` knowledge base + vectors (sqlite-vec)

The product sheets in `kb/` are designed for the course application's RAG extension: a customer
reports a warranty claim "Nexon X15, bateria pada po pół roku" (the exercise corpus is Polish),
and the agent - before making a decision - queries the knowledge base and hits that sheet's
"Znane problemy" section (deliberately correlated with the `complaints` data!).

Simple variant (enough with 12 documents): load all of `kb/*.md` into the context, or build
a `search_kb` tool on LIKE/FTS5. Vector variant - an example prompt:

```text
Extend the app with a knowledge-base tool. Load the kb/*.md files, chunk them per section,
embed the chunks (use an embedding model via OpenRouter) and store vectors in SQLite using
the sqlite-vec extension (research current usage via Context7/web). Add a search_kb(query)
tool to the chat agent: embed the query, return top-3 chunks with file names. The complaint
decision prompt must cite the "Znane problemy" section when relevant.
```

Java: likewise, H2 has no vectors - use PGVector/Elasticsearch or simply FTS.

## Rules

- **Never connect an agent to a production database** - this is exactly what the safe sandbox is for.
- `lab.db` is NOT committed (it is in .gitignore) - you can rebuild it with the loader in seconds.
- The data is synthetic; company, product and person names are fictional.
