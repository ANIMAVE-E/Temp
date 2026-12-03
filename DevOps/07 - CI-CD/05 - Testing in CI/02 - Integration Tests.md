# Integration Tests

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-integration-tests

Saanvi was a platform engineer at a health insurance tech company in Chennai. Hospitals sent cashless claims to the company's claims API, and the service had 640 unit tests that ran in 9 seconds on every pull request. The team was proud of that number. Every database call in those tests was mocked.

One Tuesday a developer shipped a migration that rebuilt the `claims` table to add a new column. The new table definition quietly lost the `UNIQUE` constraint on `claim_ref`. The insert code used `ON CONFLICT (claim_ref) DO NOTHING` to ignore duplicate submissions, and PostgreSQL refuses that statement when no matching unique constraint exists. All 640 tests passed, because a mock does not know what a constraint is.

The release went out at 11 AM. For 38 minutes every claim submission returned HTTP 500, about 2,300 claims from 140 hospitals failed, and patients waited at discharge desks while the team rolled back. Saanvi's task after the incident was clear: test the code against a real database before anything merges. That is what **integration tests** are for.

![Map of this topic. A black header node reads Integration Tests and points to six parts in a dashed box. What they check, your code plus real parts. Service containers, Postgres inside the CI job. Boundaries to test, database, queue, cache and APIs. Keeping them reliable, clean state and health checks. A real DB test, pytest with PostgreSQL. And interview questions, what they really ask.](../images/ci-cd-integration-tests/1796024738519-538024464.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Integration Test Is

> 💡 **In one line**
> 
> An integration test runs your code together with a real dependency it talks to, such as a database, queue or cache, to prove the two actually work together, which unit tests with mocks cannot show.

A unit test asks: is my logic right? An integration test asks: does my code and the thing it talks to agree? The SQL has to be valid for this version of PostgreSQL, the table has to have the columns and constraints the code expects, and the message format has to match what the consumer reads.

Integration tests are slower than unit tests, seconds instead of milliseconds, because real software has to start. So you write fewer of them and aim each one at a **boundary**, the place where your code hands work to something else.

---

## 2. Boundaries Worth Testing

Mocks are perfect for logic and blind at boundaries. These are the boundaries where integration tests pay off most.

| Boundary | What mocks miss | A good integration check |
|---|---|---|
| Relational database | Constraints, SQL syntax, migrations, transactions | Insert, read back, and hit a constraint on purpose |
| Message queue or Kafka | Serialisation, topic names, headers | Publish a message and consume it in the same test |
| Redis cache | Key expiry, data types, eviction | Set with a TTL and confirm the key expires |
| Object storage like S3 | Paths, content types, permissions | Upload to MinIO or LocalStack and download again |
| Another team's HTTP API | Field names, status codes, timeouts | Call a stub server such as WireMock with recorded responses |

> **Note**
> 
> Run the same major version as production. A test against PostgreSQL 17 says little about a server still on PostgreSQL 13.

---

## 3. A Real Database Test With pytest

Here is the insert code from Saanvi's claims service, in `app/claims.py`. It returns True when a new row is written and False when the claim reference already exists.

```python
import psycopg


def save_claim(conn: psycopg.Connection, claim_ref: str, amount: int) -> bool:
    with conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO claims (claim_ref, amount)
            VALUES (%s, %s)
            ON CONFLICT (claim_ref) DO NOTHING
            """,
            (claim_ref, amount),
        )
        return cur.rowcount == 1
```

*psycopg 3 is the current PostgreSQL driver for Python. cur.rowcount is 0 when ON CONFLICT skips the insert.*

The test fixture in `tests/integration/conftest.py` connects to a real database, applies the real schema file and hands a connection to each test.

```python
import os
from pathlib import Path

import psycopg
import pytest

SCHEMA = Path("db/schema.sql").read_text()


@pytest.fixture
def conn():
    with psycopg.connect(os.environ["DATABASE_URL"]) as connection:
        connection.execute("DROP TABLE IF EXISTS claims")
        connection.execute(SCHEMA)
        connection.commit()
        yield connection
        connection.rollback()
```

*Every test gets a freshly created table from the same schema file production migrations use, so the schema itself is under test.*

```python
import psycopg
import pytest

from app.claims import save_claim


def test_new_claim_is_saved(conn):
    assert save_claim(conn, "CLM-1001", 25000) is True
    row = conn.execute(
        "SELECT amount FROM claims WHERE claim_ref = %s", ("CLM-1001",)
    ).fetchone()
    assert row == (25000,)


def test_duplicate_claim_is_ignored(conn):
    save_claim(conn, "CLM-1002", 18000)
    assert save_claim(conn, "CLM-1002", 18000) is False
    count = conn.execute(
        "SELECT count(*) FROM claims WHERE claim_ref = %s", ("CLM-1002",)
    ).fetchone()
    assert count == (1,)


def test_negative_amount_is_rejected(conn):
    with pytest.raises(psycopg.errors.CheckViolation):
        save_claim(conn, "CLM-1003", -500)
```

*tests/integration/test_claims.py. Each test calls the real function, then checks the database directly with a query.*

![Steps inside one integration test, top to bottom. The fixture opens a connection to a real PostgreSQL 17. In yellow, it applies the real schema from db/schema.sql to get a fresh table. The test calls the real code, save_claim, which runs its SQL. It asserts by querying, selecting the row back. The black final step rolls back and closes the connection so the next test starts clean.](../images/ci-cd-integration-tests/1796024739521-359460293.png)

*The real schema and the real SQL meet inside the test, exactly as they will in production.*

---

## 4. Running It Locally With Docker

On a laptop the quickest real database is a container. These commands start PostgreSQL 17, point the tests at it and clean up afterwards.

```bash
docker run -d --name claims-db -e POSTGRES_PASSWORD=localpass -e POSTGRES_DB=claims_test -p 5432:5432 postgres:17
export DATABASE_URL=postgresql://postgres:localpass@localhost:5432/claims_test
python -m pytest tests/integration -q --tb=line
docker rm -f claims-db
```

*--tb=line prints one line per failure, which is handy for a first look.*

Saanvi first ran the tests against the broken schema from that Tuesday, where `claim_ref` had no `UNIQUE`. This is the real output, trimmed to the important lines:

```plaintext
FFF                                                                      [100%]
=================================== FAILURES ===================================
E   psycopg.errors.InvalidColumnReference: there is no unique or exclusion constraint matching the ON CONFLICT specification
=========================== short test summary info ============================
FAILED tests/integration/test_claims.py::test_new_claim_is_saved - psycopg.er...
FAILED tests/integration/test_claims.py::test_duplicate_claim_is_ignored - ps...
FAILED tests/integration/test_claims.py::test_negative_amount_is_rejected - p...
3 failed in 0.04s
```

It is the exact error production threw. Then the schema with the constraint restored:

```plaintext
$ cat db/schema.sql
CREATE TABLE IF NOT EXISTS claims (
    id BIGSERIAL PRIMARY KEY,
    claim_ref TEXT NOT NULL UNIQUE,
    amount INTEGER NOT NULL CHECK (amount > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

$ python -m pytest tests/integration -q
...                                                                      [100%]
3 passed in 0.03s
```

---

## 5. Integration Tests in CI With Service Containers

GitHub Actions can start a database next to your job with `services`. The container lives only as long as the job, so every run starts from nothing.

```yaml
name: integration-tests
on:
  pull_request:

jobs:
  integration:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    services:
      postgres:
        image: postgres:17
        env:
          POSTGRES_PASSWORD: ci-only-password
          POSTGRES_DB: claims_test
        ports:
          - 5432:5432
        options: >-
          --health-cmd "pg_isready -U postgres"
          --health-interval 5s
          --health-timeout 5s
          --health-retries 10
    env:
      DATABASE_URL: postgresql://postgres:ci-only-password@localhost:5432/claims_test
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: python -m pytest tests/integration -v --junitxml=reports/integration.xml
```

*A throwaway PostgreSQL 17 starts beside the job, the health check waits until it accepts connections, and the tests reach it on localhost:5432.*

- **services.postgres.image:** pin the major version you run in production.
- **options:** Docker flags. The health check makes the runner wait until `pg_isready` succeeds before any step runs.
- **ports:** maps the container port to the runner, so `localhost:5432` works when the job runs directly on the VM.
- **POSTGRES_PASSWORD:** a throwaway value for a database that exists for a few minutes. Real credentials never belong here.

![Life of a CI job with a service container, in two rows. Top row, left to right: the CI job starts on an ubuntu-24.04 runner, then the service container postgres:17 starts, then, in yellow, a health check runs pg_isready until the database is ready. Bottom row: the tests connect to localhost:5432, then a black final node, the job ends and the container is removed.](../images/ci-cd-integration-tests/1796024740357-249512781.png)

*The database is born and destroyed with the job, so no run inherits data from another.*

GitLab CI has the same idea with a `services:` keyword, where the database is reached by its service alias such as `postgres` instead of localhost. For local runs, the Testcontainers library can start and stop containers from inside the test code itself.

---

## 6. Keeping Integration Tests Reliable

Slow is acceptable. Flaky is not. These habits keep the suite trustworthy.

- **Fresh state per test:** recreate tables, truncate them, or roll back a transaction. Tests must pass in any order.
- **Never a shared staging database:** other people change its data, so results change for reasons unrelated to your code.
- **Wait for readiness:** health checks, not `sleep 10`. A database that is still starting causes random failures.
- **Separate job:** run integration tests in their own job after unit tests, so a fast failure is not stuck behind a slow one.
- **Timeouts:** set `timeout-minutes` so a hung connection fails in minutes, not hours.

---

## 7. Saanvi's Pipeline, Replayed Properly

1. **Reproduce first:** write `test_duplicate_claim_is_ignored` against the broken schema and watch it fail with the production error.
2. **Fix the migration:** restore `UNIQUE` on `claim_ref` and see all three tests pass.
3. **Use real migrations:** the fixture loads the same schema file that production uses, never a hand written copy.
4. **Add a CI job:** a PostgreSQL 17 service container with a health check, running after unit tests pass.
5. **Make it required:** branch protection blocks merge until the integration job is green.
6. **Grow carefully:** one or two tests per boundary: claims table, the payments queue and the hospital API stub.

> 💡 **What changed**
> 
> The integration job adds about 70 seconds to each pull request. Six weeks later another migration dropped an index the code relied on, and the job went red before review even started. The developer fixed it in ten minutes and no hospital ever saw an error.

---

## 8. Common Myths

**✅ Pros**

- Reality: with service containers, a real database adds seconds, not minutes.
- Reality: mocks cannot catch schema, constraint or SQL errors; only a real database can.
- Reality: a small set of focused integration tests at each boundary is enough.
- Reality: a fresh container per job gives the same result every run.

**❌ Cons**

- Myth: a real database makes CI far too slow.
- Myth: high unit test coverage makes integration tests unnecessary.
- Myth: integration tests should cover every function again.
- Myth: tests that use a real database are always flaky.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing tests at shared staging | Other people's data makes tests fail at random | Start a throwaway database per job |
| Using SQLite in tests but PostgreSQL in production | SQL and constraint behaviour differ, so bugs slip through | Test on the same engine and major version |
| Using sleep instead of a health check | Tests start before the database is ready | Use pg_isready health checks |
| Leaving data from the last test | Tests pass alone and fail together | Reset tables or roll back per test |
| Copying the schema into test code | Tests pass while real migrations are broken | Load the real migration or schema files |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Unit vs integration test? | Unit isolates logic with mocks; integration uses real dependencies to test a boundary |
| How do you run a database in CI? | Service containers or Testcontainers, pinned version, health check, throwaway data |
| How do you stop tests affecting each other? | Fresh schema, truncate or transaction rollback per test |
| Why not use the staging database? | Shared, changing data and network issues make results unreliable |
| Give a bug only integration tests catch. | A missing unique constraint breaking ON CONFLICT, a bad migration, a wrong topic name |

#### A weak answer and a strong one

> Integration tests test that the whole system works together. We run them on staging after deploying.

> Integration tests check one boundary with the real thing behind it, for example my repository code against a real PostgreSQL 17. In CI I start it as a service container with a pg_isready health check, load the real migrations, and reset state per test. It runs after unit tests as a required check. In my last team this caught a migration that dropped a unique constraint, which our mocked unit tests could never have seen.

The strong answer separates the term from end to end testing, explains the setup and gives a bug that proves the value.

---

## 11. Try This Today

You need Docker, Python 3.11 or newer and a free GitHub account. It takes about 40 minutes.

- **Build:** the `app/claims.py`, `db/schema.sql` and test files from this lesson, and `pip install pytest "psycopg[binary]"`.
- **Run:** PostgreSQL 17 with the `docker run` command from section 4 and run the tests.
- **Break it:** remove `UNIQUE` from the schema and read the exact error. Put it back.
- **Push:** to a public repository with the workflow from section 5 and watch the service container start in the job log.
- **Clean up:** with `docker rm -f claims-db`.

---

## 12. Key Takeaways

- Integration tests run your code against real dependencies to prove a boundary works.
- Aim them at databases, queues, caches, object storage and other teams' APIs, where mocks are blind.
- Use throwaway containers on the production version, wait on health checks and reset state per test.
- Load the real schema or migrations, and run the job after unit tests as a required check.
- A small, focused suite catches schema, SQL and configuration bugs that unit tests never will.
- Next up is **End-to-End Tests**, which drives the whole application the way a real user does, from the browser to the database.
