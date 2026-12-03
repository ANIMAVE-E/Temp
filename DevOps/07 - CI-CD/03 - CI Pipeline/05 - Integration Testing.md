# Integration Testing

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-integration-testing

Yuvan was a backend engineer at a quick commerce startup in Hyderabad. The order service was a Python FastAPI app on PostgreSQL, and it had 480 unit tests that finished in 40 seconds. Every one of them mocked the database layer. The team was proud of that number, and the CI badge on the README had been green for months.

One Thursday a release went out with an Alembic migration that renamed the `delivery_slot` column to `slot_id`. Most of the code was updated. One raw SQL query in the checkout repository was not. The unit tests never touched a real database, so they passed. In production, every scheduled delivery order failed with a database error for 52 minutes before the rollback finished. About 2,900 orders were lost, worth roughly ₹11 lakh in carts, and the support team spent the weekend issuing apology coupons.

The postmortem had one action item with Yuvan's name on it: tests that run the real migrations against a real PostgreSQL on every pull request. This lesson follows how Yuvan built that, and why it works.

![Map of this topic. A black header node reads Integration Testing and points to six parts. What it is, real parts across a real boundary. Testcontainers, a real Postgres for every run. Where it fits, its place in the test pyramid. In the pipeline, a job that runs after unit tests. Fast and reliable, using rollback and proper waits. Interview questions, what they really ask.](../images/ci-cd-integration-testing/1796034138672-204627602.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Integration Testing Is

> 💡 **In one line**
> 
> Integration testing checks that your code works correctly together with the real things it talks to, such as a database, cache, queue or another service, by running them for real instead of replacing them with mocks.

A unit test asks: does this function do the right thing, assuming everything around it behaves? An **integration test** removes that assumption at one boundary. Your repository code sends real SQL to a real PostgreSQL. Your cache layer talks to a real Redis. Your consumer reads a real message from a real Kafka topic.

Bugs at boundaries are a different kind of bug. A wrong column name, a missing index that makes a query time out, a JSON field the driver serialises differently, a migration that cannot run on existing data. No mock catches these, because the mock was written by the same person who made the mistake.

> A mock tells you what you believe the database does. An integration test tells you what it actually does.

---

## 2. Where It Fits Among Other Tests

Integration tests sit in the middle of the test pyramid. You want many unit tests, a solid layer of integration tests, and a few end to end tests.

|  | Unit test | Integration test | End to end test |
|---|---|---|---|
| What is real | One function or class | Your code plus one or two real dependencies | The whole deployed system |
| Typical speed | Milliseconds each | Tens of milliseconds to seconds each | Seconds to minutes each |
| Needs Docker or services | No | Yes, usually containers | A full environment |
| Catches | Logic and edge case bugs | SQL, schema, driver, config and serialisation bugs | Broken user journeys |
| When it runs in CI | Every push, first | Every pull request, after unit tests | After deploy to staging |

#### Boundaries worth testing

- **Database:** queries, migrations, constraints, transactions. This is where most teams start.
- **Cache:** key formats, expiry and what happens on a cache miss with real Redis.
- **Message broker:** a producer and consumer agreeing on topic names and message format.
- **Object storage:** uploads and presigned URLs against MinIO or LocalStack instead of real S3.
- **Other teams' HTTP APIs:** a stub server such as WireMock that returns recorded responses, so your client code is tested without calling the real service.

---

## 3. How a Test Gets a Real Database

There are three common ways to give a CI job real dependencies. Yuvan compared them before choosing.

| Approach | How it works | Good for | Watch out for |
|---|---|---|---|
| Testcontainers | Test code starts containers through the Docker API and stops them after | Same setup on laptop and CI, per test suite isolation | Needs a Docker daemon on the runner |
| CI service containers | The pipeline file declares services, for example `services:` in GitHub Actions or GitLab CI | Simple single database setups | Config lives only in CI, harder to run locally |
| Docker Compose | `docker compose up -d --wait` before tests, `down -v` after | Several services that must start together | Port clashes and leftover volumes if cleanup is skipped |

Yuvan chose **Testcontainers**, because developers can run the same tests on a laptop with Docker Desktop or Colima and get the database version CI uses. Here is what happens during one test session.

![Flow of a Testcontainers test session from top to bottom. A black node: the pytest session starts and the engine fixture runs once. Testcontainers calls Docker and starts postgres 16 alpine. It waits until the port is open and the server is accepting connections. Alembic upgrade head builds the real schema from migrations, highlighted in yellow. Tests run real SQL and each one rolls back after, also yellow. A black final node: the container is removed and Ryuk cleans up any leftovers.](../images/ci-cd-integration-testing/1796034139387-419727665.png)

*One container serves the whole session. Migrations run once, and every test rolls back its own data.*

Notice the migration step. Running Alembic inside the test session means every pull request proves that the migrations apply cleanly on an empty PostgreSQL 16. That one step would have caught the renamed column.

---

## 4. Writing an Integration Test With pytest

The project uses `testcontainers[postgres]`, SQLAlchemy 2, psycopg 3 and Alembic. The fixtures live in `tests/integration/conftest.py`.

```python
import pytest
from alembic import command
from alembic.config import Config
from sqlalchemy import create_engine
from testcontainers.postgres import PostgresContainer


@pytest.fixture(scope="session")
def engine():
    with PostgresContainer("postgres:16-alpine", driver="psycopg") as pg:
        url = pg.get_connection_url()
        cfg = Config("alembic.ini")
        cfg.set_main_option("sqlalchemy.url", url)
        command.upgrade(cfg, "head")
        eng = create_engine(url)
        yield eng
        eng.dispose()


@pytest.fixture
def conn(engine):
    with engine.connect() as connection:
        tx = connection.begin()
        yield connection
        tx.rollback()

```

*The session fixture starts one container and applies every migration. The `conn` fixture wraps each test in a transaction and rolls it back, so tests never see each other's rows.*

```python
import pytest
from orders.repository import create_order, find_scheduled_orders

pytestmark = pytest.mark.integration


def test_scheduled_order_is_saved_and_found(conn):
    order_id = create_order(conn, customer_id=101, slot_id=7, amount_paise=45900)
    found = find_scheduled_orders(conn, slot_id=7)
    assert [o.id for o in found] == [order_id]


def test_amount_must_be_positive(conn):
    with pytest.raises(Exception, match="orders_amount_positive"):
        create_order(conn, customer_id=101, slot_id=7, amount_paise=0)

```

*`tests/integration/test_orders.py`. The second test proves a real CHECK constraint exists, something a mock could never confirm.*

The `integration` marker is registered under `[tool.pytest.ini_options]` in `pyproject.toml`, so the two kinds of tests can be selected separately.

```bash
pytest -m "not integration" -q
pytest -m integration -v
```

*The first command runs only unit tests. The second runs only integration tests and needs Docker running.*

On a laptop with Docker Desktop, the integration run looks like this; your timings will differ. The first run is slower because the image is pulled.

```plaintext
============================= test session starts ==============================
platform linux -- Python 3.12.7, pytest-8.3.4, pluggy-1.5.0
collected 486 items / 480 deselected / 6 selected

tests/integration/test_orders.py::test_scheduled_order_is_saved_and_found PASSED [ 16%]
tests/integration/test_orders.py::test_amount_must_be_positive PASSED    [ 33%]
tests/integration/test_slots.py::test_full_slot_rejects_new_order PASSED [ 50%]
tests/integration/test_slots.py::test_slot_capacity_is_released PASSED   [ 66%]
tests/integration/test_cache.py::test_menu_cache_miss_reads_db PASSED    [ 83%]
tests/integration/test_cache.py::test_menu_cache_expires PASSED          [100%]

====================== 6 passed, 480 deselected in 8.71s =======================
```

---

## 5. Running Integration Tests in the Pipeline

GitHub hosted `ubuntu` runners already have Docker installed, so Testcontainers works there without extra setup. Yuvan split the workflow into two jobs so fast feedback comes first.

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

jobs:
  unit:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: pytest -m "not integration" -q

  integration:
    needs: unit
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: pytest -m integration --junitxml=reports/integration.xml
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: integration-report
          path: reports/integration.xml

```

*`.github/workflows/ci.yml`. `needs: unit` makes the integration job wait for unit tests. `if: always()` uploads the report even when tests fail, which is exactly when you need it.*

- **timeout-minutes: 15:** a hung container or deadlocked test fails the job instead of burning the default 6 hours.
- **--junitxml:** writes a standard report that GitHub, GitLab and Jenkins can all display test by test.
- **Branch protection:** mark the `integration` check as required, so a red run blocks the merge button.

![Pipeline in two rows. First row from left to right: a black node, pull request pushed and the workflow starts. The unit job, about 40 seconds. The integration job, highlighted yellow, which needs the unit job. Second row: Docker on the runner, where Postgres starts, highlighted yellow. The JUnit report, always uploaded. A black final node: the merge gate, a required check.](../images/ci-cd-integration-testing/1796034140207-282811294.png)

*Unit tests give fast feedback first. Integration tests then decide whether the pull request can merge.*

> **Note**
> 
> On GitLab with the Docker executor, Testcontainers needs a Docker daemon inside the job, usually a `docker:dind` service plus `DOCKER_HOST`. If that is not allowed on your runners, use GitLab's `services:` keyword for the database instead.

---

## 6. Keeping Integration Tests Fast and Reliable

Integration tests earn a bad name when they are slow or flaky. Most of that comes from a few habits.

- **One container per session:** starting PostgreSQL takes a few seconds. Start it once, not once per test.
- **Rollback per test:** the transaction trick keeps data isolated without truncating tables after every test.
- **Wait for readiness, never sleep:** Testcontainers and `docker compose up --wait` wait for the service to accept connections. `sleep 10` is too long on a fast runner and too short on a busy one.
- **Pin image tags:** use `postgres:16-alpine`, matching the major version production runs, not `postgres:latest`.
- **Own your test data:** each test creates the rows it needs. Never depend on rows another test left behind.

> 💡 **The rule Yuvan wrote on the team wiki**
> 
> If a bug could only happen because two real things disagree, such as code and schema, client and broker, or config and server, it needs an integration test. If it could happen inside one function, a unit test is cheaper and faster.

---

## 7. Yuvan's Release, Replayed Properly

Three weeks later another developer opened a pull request that renamed a column again, this time in the slots table. Here is how it went.

1. **Push:** the developer pushes the branch with the new Alembic migration and opens a pull request.
2. **Unit job:** all 480 unit tests pass in 41 seconds, as before.
3. **Integration job:** Testcontainers starts PostgreSQL 16, Alembic applies every migration, and the tests run real SQL.
4. **Failure:** one query still uses the old column name, and the job goes red in under 2 minutes.
5. **Fix:** the developer updates the query, pushes again, and both jobs pass.
6. **Merge:** the required check turns green and the change ships with no incident.

This is the failing part of the job log from GitHub Actions; the paths and timings are from Yuvan's repository.

```plaintext
FAILED tests/integration/test_slots.py::test_full_slot_rejects_new_order - sqlalchemy.exc.ProgrammingError: (psycopg.errors.UndefinedColumn) column "capacity_left" does not exist
LINE 1: SELECT capacity_left FROM slots WHERE id = $1
               ^
=========== 1 failed, 5 passed, 480 deselected in 11.42s ===========
Error: Process completed with exit code 1.
```

The same class of bug that cost ₹11 lakh in production now cost one red check and five minutes of a developer's time.

---

## 8. Common Myths

**✅ Pros**

- Reality: with containers and rollback, a suite of hundreds of integration tests often runs in a minute or two.
- Reality: high unit coverage says nothing about SQL, schemas or drivers, which is exactly where integration bugs live.
- Reality: Testcontainers runs the same tests on a laptop and in CI with one command.
- Reality: H2 or SQLite behave differently from PostgreSQL, so tests against them can pass while production fails.

**❌ Cons**

- Myth: integration tests are always too slow for pull requests.
- Myth: 90 percent unit test coverage means integration tests are not needed.
- Myth: integration tests only work on a shared staging server.
- Myth: an in memory database is just as good as the real one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one long lived test database | Tests pass or fail depending on leftover data and run order | Start a fresh container per run and roll back per test |
| Using sleep to wait for services | Random failures on slow runners, wasted time on fast ones | Use readiness checks, Testcontainers waits or compose --wait |
| Using postgres:latest | A new major version lands and tests break for no code change | Pin the same major version production uses |
| Creating the schema by hand in tests | Migrations are never tested, so they fail in production | Run the real migration tool inside the test setup |
| Calling real third party APIs | Flaky tests, rate limits and real charges | Use a stub server such as WireMock with recorded responses |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Unit test vs integration test? | Mocks versus real dependencies, speed, the kinds of bugs each one catches |
| How do you run a database in CI? | Testcontainers, CI service containers or compose, and why you pin the version |
| How do you keep tests isolated? | Fresh container per run, transaction rollback per test, each test owns its data |
| Your integration tests are flaky. What do you check? | Sleeps instead of readiness waits, shared data, test order, timeouts, resource limits on runners |
| Where do integration tests go in the pipeline? | After unit tests, before build and deploy, as a required check on pull requests |

#### A weak answer and a strong one

> Integration tests test the integration between modules. We run them in CI after unit tests.

> Integration tests run my code against real dependencies at one boundary, usually the database. I use Testcontainers to start the same PostgreSQL major version as production, run the real migrations once per session and roll back each test. In CI it is a separate job after unit tests and a required check. That setup caught a renamed column on a pull request that would otherwise have broken checkout in production.

The strong answer names the tool, explains isolation, places the job and ends with a real bug.

---

## 11. Try This Today

You need Python 3.12, Docker and a free GitHub account. It takes about 30 minutes.

- **Set up:** create a folder, run `python3 -m venv .venv`, activate it and install `pytest`, `sqlalchemy`, `psycopg[binary]` and `testcontainers[postgres]`.
- **Write one test:** start `PostgresContainer("postgres:16-alpine", driver="psycopg")`, create a table with a CHECK constraint and assert that a bad insert fails.
- **Run it:** `pytest -v` and watch `docker ps` in another terminal to see the container appear and disappear.
- **Put it in CI:** push to a public GitHub repository with the two job workflow above and confirm the integration job goes green, then break the SQL on purpose and see it go red.

---

## 12. Key Takeaways

- Integration tests run your code against real dependencies such as a database, cache or broker, without mocks at that boundary.
- They catch schema, SQL, driver and config bugs that unit tests with mocks cannot see.
- Testcontainers gives every run a fresh, pinned database and works the same on laptops and CI runners.
- Run migrations once per session and roll back each test to keep runs fast and isolated.
- Put integration tests in their own job after unit tests, with a timeout, a JUnit report and a required check.
- Next up is **Static Code Analysis**, which finds bugs and risky patterns by reading the code without running it.
