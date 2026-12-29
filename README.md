# Disaster Relief Management System 

| Item | Details |
|---|---|
| Student A (design lead) | Melissa Knight - 500000537 |
| Student B (implementation lead) | Che-Oumar Weston-500001890 |

## The problem
The organization faces the challenge of coordinating disaster relief resources, identifying affected communities, managing shelter availability, tracking household needs and monitoring essential supplies. Without a centralized database, information about requests, donations, inventory and distributions can become difficult to maintain which risks delays, shortages and duplicated information. 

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
Run each file in this order:
1. `database/postgre/create_schema.sql`
2. `database/postgre/create_functions_triggers.sql`
3. `database/postgre/insert_sample_data.sql`
4. `database/postgre/create_views.sql`
5. `supabase/security_setup.sql` (run again whenever `create_views.sql` is rerun)

Use as needed: `business_queries.sql` (one query at a time), `transaction_tests.sql`
and `verify_database.sql` in `database/postgre/`.

## Login accounts

Complete these steps after building the database.

### 1. Create the users

In Supabase Authentication, create one user for each role you want to test.

### 2. Link the volunteer accounts

Run this once for each Field, Warehouse and Coordinator user:

```sql
UPDATE public.volunteer
SET auth_user_id = (SELECT id FROM auth.users WHERE email = 'LOGIN_EMAIL')
WHERE volunteerid = VOLUNTEER_ID;
```

Replace `LOGIN_EMAIL` with the user's email, and `VOLUNTEER_ID` with the number below.

| Role | Volunteer ID |
|---|---|
| Field | 1 |
| Warehouse | 2 |
| Coordinator | 3 |

### 3. Set up the Administrator

Set this in the user's app metadata, No volunteer link is needed.

```
{"role": "Administrator"}
```

## Request rules
- A new request is Pending. Only distributions can make it Fulfilled.
- Fulfilled requests are closed, unless a distribution is reversed.
- A Coordinator may cancel a Pending request, and reopen a Cancelled one unchanged if the
  household has no other pending request for that item.
- Donations and distributions are recorded under the logged-in volunteer.

## Testing
In terminal
| What | How |
|---|---|
| Python and SQLite tests | `python -m unittest discover -s tests -t . -v` |
| SQLite test log | `python -m src.run_sqlite_tests` |
| SQLite query log | `python -m src.run_queries` |
| Triggers (Supabase) | `database/postgre/trigger_tests.sql` |
| Security setup (Supabase) | `supabase/security_checks.sql`, one query at a time |
| Access rules (Supabase) | `supabase/security_negative_tests.sql` |

Run the Supabase trigger and access tests on freshly loaded sample data.

## Folders
| Folder | Contents |
|---|---|
| `src/` | Application code |
| `database/postgre/` | PostgreSQL scripts |
| `database/sqlite/` | SQLite prototype scripts |
| `supabase/` | Security setup and tests |
| `tests/` | Automated tests  |

Trigger tests: 11 of 11 passed 

Security tests: 22 of 22 passed

Details are in `docs/security_test_log.txt`.

## Contributions
Student A (design lead) Melissa Knight- Scope and requirements, ERD and initial tables, Supabase setup and testing, applying fixes, documentation, security, python code

Student B (implementation lead) Che-Oumar Weston- Sqlite, PostgreSQL, Supabase, Testing, Queries, Fixes, Testing, Supabase deployment, python 

## Documentation and Evidence
- `docs/Requirement and ERD.docx` – Requirements, business rules, ERD,
  normalization and data dictionary.
- `docs/Query Documentation.docx` – Business questions, SQL queries,
  explanations and query result figure references.
- `docs/query_execution_log.txt` – SQLite query execution evidence.
- `docs/security_test_log.txt` – Supabase security test evidence.
- `docs/sqlite_test_log.txt` – SQLite testing evidence.
- `docs/postgresql_query_execution_log.txt`-PostgreSQL query execution log

## SQLite Prototype
The SQLite prototype and its rebuild scripts are stored in
`database/sqlite/`. Use the schema script before the sample-data script
when rebuilding the local database.

## AI Declaration
Gemini AI was used to help diagnose bugs, explain security errors and help
interpret test results.

ChatGPT was used to generate fictional sample data and assist with
PostgreSQL SQL implementation.

AI-generated content was reviewed and checked against the database
schema, executed SQL queries and application tests.