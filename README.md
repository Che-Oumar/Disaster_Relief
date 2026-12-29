# Disaster_Relief
# Disaster Relief Management System

A command-line Python application for managing household relief requests, backed by PostgreSQL on Supabase, with an SQLite prototype.

## Project details

| Item | Details |
|---|---|
| Course | COMP 3330 Database Management Systems I |
| Student A (design lead) | Melissa Knight - 500000537 |
| Student B (implementation lead) | Che-Oumar Weston-500001890 |

## The problem

[2 to 3 sentences: who needs disaster relief coordination, what goes wrong without this
system, and who uses it.]

## Database

Eight tables: Community, Shelter, Household, Volunteer, Inventory, Donation, Request and Distribution. The ERD, business rules, normalization and data dictionary are in `docs/Requirement and ERD.docx`. 

## Technology

Python, Supabase (PostgreSQL), SQLite, supabase-py and python-dotenv.

## What it does

- Requests: add, search (status, urgency, case number), correct, cancel, reopen, delete
- Supporting features: inventory, donations, distributions and reports
- Role-based access enforced in the database with Row Level Security

| Role | Can do |
|---|---|
| Coordinator | Manage requests, donations, distributions, search and reports |
| Warehouse | View inventory, record donations, view reports |
| Field | Create and search requests, record distributions, view reports |
| Administrator | Log in; accounts are managed in the Supabase dashboard |

## Setup

Run all commands from the project folder.

1. Install Python 3, then run `pip install -r requirements.txt`
2. Copy `.env.example` to `.env` and fill in your Supabase project URL and publishable key.
   Never submit `.env` or use a service-role key.
3. Start the app: `python -m src.main`

## Build the database (Supabase SQL Editor)

**Warning:** `create_schema.sql` drops the tables, and `insert_sample_data.sql` replaces all data.
Run each file in this order:

1. `database/postgre/create_schema.sql`
2. `database/postgre/create_functions_triggers.sql`
3. `database/postgre/insert_sample_data.sql`
4. `database/postgre/create_views.sql`
5. `supabase/security_setup.sql` (run again whenever `create_views.sql` is rerun)

Then, as needed: `business_queries.sql` (one query at a time), `transaction_tests.sql`
and `verify_database.sql` in `database/postgre/`.

## Request rules

- A new request is Pending. Only distributions can make it Fulfilled.
- Fulfilled requests are closed, unless a distribution is reversed.
- A Coordinator may cancel a Pending request, and reopen a Cancelled one unchanged if the
  household has no other pending request for that item.
- Donations and distributions are recorded under the logged-in volunteer.

## Testing

| What | How |
|---|---|
| Python and SQLite tests | `python -m unittest discover -s tests -t . -v` |
| SQLite test log | `python -m src.run_sqlite_tests` |
| SQLite query log | `python -m src.run_queries` |
| Triggers (Supabase) | `database/postgre/trigger_tests.sql` |
| Security setup (Supabase) | `supabase/security_checks.sql`, one query at a time |
| Access rules (Supabase) | `supabase/security_negative_tests.sql` |

Run the Supabase trigger and access tests on freshly loaded sample data.

The live tests in `tests/test_live.py` are skipped.
## Folders

| Folder | Contents |
|---|---|
| `src/` | Application code |
| `database/postgre/` | PostgreSQL scripts |
| `database/sqlite/` | SQLite prototype scripts |
| `supabase/` | Security setup and tests |
| `tests/` | Automated tests | [PASSED / FAILED / SKIPPED counts] | [DATE] |
| Trigger tests | 11 of 11 passed | 28 December 2026 |
| Security tests | 22 of 22 passed | 28 December 2026 |
| App testing, all four roles | Partly complete: lowercase search failed (fixed, retest needed); some tests outstanding | 28 December 2026 |

Details are in `docs/security_test_log.txt`.

## Contributions

| Member | Work completed |
|---|---|
| Melissa Knight | Scope and requirements, ERD and initial tables, Supabase setup and testing, applying fixes, documentation, security, python code|
| Che-Oumar Weston | [WORK] |

## Future improvements

[List any, for example management screens or enforcing the same-shelter rule.]

## Sources and AI use

- Libraries: supabase, python-dotenv
- Tutorials, datasets or adapted code: [LIST OR "None"]
- AI use: Gemini AI was used to fix bugs, explain security errors and tests results, generate fictional sample data
- How we verified the output: [WHAT YOU RAN AND CHECKED]