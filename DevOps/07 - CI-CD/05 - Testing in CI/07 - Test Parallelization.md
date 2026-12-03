# Test Parallelization

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-parallelization

Shaurya was the only DevOps engineer at a direct to consumer fashion brand in Bengaluru. The whole business ran on one Django monolith with about 4,800 pytest tests, and every pull request ran all of them on a single GitHub Actions runner. A run took 34 minutes. The team opened around 70 pull requests a day, so developers either waited, or stacked three changes into one pull request to wait less, which made reviews worse.

Before the Diwali sale the pressure peaked. One evening a hotfix for a coupon bug sat in CI for 34 minutes, failed on an unrelated test, and took another 34 minutes after a one line fix. The sale page showed the wrong discount for over an hour. The next morning the CTO asked Shaurya a simple question: can the tests run in under 10 minutes without deleting any of them?

![Map of this topic. In the centre is Test Parallelization. Around it are six parts: workers and shards, the two levels of parallel. pytest-xdist, using all cores on one runner. Shared state such as databases, files and ports. Balance by timing, because the slowest shard decides. Shaurya at work with 34 minutes per PR. And interview questions, what they really ask.](../images/ci-cd-test-parallelization/1796024557341-734784974.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Test Parallelization Means

> 💡 **In one line**
> 
> Test parallelization means running independent tests at the same time, either on several CPU cores of one machine or on several CI runners, so the wall clock time of the test stage drops close to the time of its slowest slice instead of the sum of all tests.

Tests usually run one after another because that is the default for most runners. But a unit test for the coupon engine does not need to wait for a test of the size chart. If the tests do not share state, they can run side by side.

The key word is **independent**. Parallel runs expose every hidden link between tests: a shared database row, a fixed port, a file in `/tmp` with a fixed name. Most of the real work in this topic is finding and removing those links.

---

## 2. Two Levels: Workers and Shards

There are two ways to run tests in parallel, and big teams use both.

|  | Workers on one runner | Shards across runners |
|---|---|---|
| What runs in parallel | Processes on the CPU cores of one machine | Separate CI jobs on separate machines |
| Typical tools | pytest-xdist, Jest --maxWorkers, go test -p | pytest-split, Jest --shard, Playwright --shard, GitLab parallel |
| Setup cost | Paid once: one checkout, one install | Paid by every shard: checkout, install, services |
| Upper limit | Number of cores and memory on the runner | Runner quota and budget |
| Report | One file, written by the runner | One file per shard, merged later |
| Best first step when | The runner has idle cores | One machine is already fully busy |

Start with workers. They cost nothing extra on a runner that already has spare cores. Move to shards when one machine is not enough.

---

## 3. Using Every Core With pytest-xdist

**pytest-xdist** starts several worker processes and hands tests out to them. Jest already does this by default with its `--maxWorkers` setting, and Go runs packages in parallel with `-p` and lets tests opt in with `t.Parallel()`.

```bash
pip install pytest-xdist
pytest -n auto
pytest -n auto --dist loadscope
npx jest --ci --maxWorkers=50%
go test -p 4 -parallel 8 ./...
```

*`-n auto` starts one worker per CPU core. `--dist loadscope` keeps tests from the same module or class on the same worker, which helps when they share an expensive fixture.*

On a 4 core Ubuntu runner the start of the run looks like this. Versions and timings will differ on your machine.

```plaintext
============================= test session starts ==============================
platform linux -- Python 3.12.7, pytest-8.3.3, pluggy-1.5.0
rootdir: /home/runner/work/shop/shop
plugins: xdist-3.6.1, django-4.9.0
created: 4/4 workers
4 workers [4812 items]
........................................................................ [  1%]
...
================= 4806 passed, 6 skipped in 702.44s (0:11:42) ==================
```

Four workers did not give a clean 4 times speed up. 34 minutes became about 12, because some tests are slow, some fixtures are shared, and the machine also runs PostgreSQL. That is normal; expect roughly 2.5 to 3.5 times on 4 cores.

---

## 4. Shared State: The Real Blocker

The first time Shaurya ran `pytest -n auto`, 61 tests failed that always passed alone. None of them were real bugs. They were tests stepping on each other.

| Shared thing | How it breaks in parallel | Fix |
|---|---|---|
| One test database | Worker 1 deletes rows worker 2 is reading | One database per worker; pytest-django does this for xdist |
| Fixed file paths | Two workers write /tmp/report.csv at once | Use the tmp_path fixture |
| Fixed ports | Second worker gets address already in use | Bind to port 0 and read the real port |
| Redis or cache keys | One worker flushes another worker's keys | A separate Redis database or key prefix per worker |
| Test order | Test B only passed because test A ran first | Make each test create its own data |

pytest-django already creates one test database per worker, named with a suffix such as `test_shop_gw0`. For other resources, xdist gives you a `worker_id` fixture and a `PYTEST_XDIST_WORKER` environment variable.

```python
import pytest


@pytest.fixture(scope="session")
def redis_db_index(worker_id):
    if worker_id == "master":
        return 0
    return int(worker_id.replace("gw", "")) + 1


@pytest.fixture
def upload_dir(tmp_path):
    path = tmp_path / "uploads"
    path.mkdir()
    return path
```

*conftest.py. Worker gw0 uses Redis database 1, gw1 uses 2, and so on. A plain run without xdist reports master and uses database 0.*

> **Note**
> 
> Run the suite in random order now and then with a plugin such as pytest-randomly. Order dependent tests show up long before they break a parallel run on a busy Friday.

---

## 5. Sharding Across Runners

Twelve minutes was better, but not under 10. The next step was to split the suite across four runners. Each runner gets one slice, called a shard, and the results are merged at the end.

![Sharding flow from top to bottom. At the top, in black, is the test suite with 4,800 tests that take 34 minutes alone. It goes to the split step, highlighted in yellow, using pytest-split with groups 1 to 4. The split feeds three boxes: runner A with shard 1 taking about 8 minutes, runner B with shard 2 taking about 8 minutes, and runners C and D with shards 3 and 4. All of them feed the report job, in black, which merges four JUnit files.](../images/ci-cd-test-parallelization/1796024558418-983600932.png)

*Each runner runs one quarter of the tests, and one final job merges the results.*

#### GitHub Actions with a matrix

```yaml
name: tests

on:
  pull_request:

permissions:
  contents: read
  checks: write

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        group: [1, 2, 3, 4]
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: postgres
        ports:
          - 5432:5432
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - name: Run shard ${{ matrix.group }} of 4
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/shop
        run: >-
          pytest --splits 4 --group ${{ matrix.group }}
          --splitting-algorithm least_duration
          --junitxml=reports/junit-${{ matrix.group }}.xml
      - if: ${{ !cancelled() }}
        uses: actions/upload-artifact@v4
        with:
          name: junit-${{ matrix.group }}
          path: reports/

  report:
    needs: test
    if: ${{ !cancelled() }}
    runs-on: ubuntu-latest
    steps:
      - uses: actions/download-artifact@v4
        with:
          pattern: junit-*
          merge-multiple: true
          path: reports/
      - uses: mikepenz/action-junit-report@v5
        with:
          report_paths: reports/junit-*.xml
          require_tests: true
```

*.github/workflows/tests.yml. Checked with actionlint and yamllint.*

- **matrix.group:** creates four copies of the job. Each passes its own number to `--group`, so every test runs exactly once across the four shards.
- **fail-fast: false:** lets the other shards finish when one fails, so the merged report shows every failure, not just the first shard's.
- **Unique artifact names:** upload-artifact v4 refuses two uploads with the same name in one run, so each shard uploads `junit-1`, `junit-2` and so on.
- **report job:** downloads every `junit-*` artifact into one folder and publishes a single check.

Jest and Playwright have sharding built in: `npx jest --ci --shard=2/4` and `npx playwright test --shard=2/4`. For Playwright, write the blob reporter in each shard and join them with `npx playwright merge-reports`.

#### GitLab CI with parallel

```yaml
test:
  stage: test
  image: python:3.12-slim
  parallel: 4
  script:
    - pip install -r requirements.txt
    - pytest --splits "$CI_NODE_TOTAL" --group "$CI_NODE_INDEX" --junitxml=reports/junit.xml
  artifacts:
    when: always
    reports:
      junit: reports/junit.xml
```

*A job in .gitlab-ci.yml. GitLab sets CI_NODE_INDEX from 1 to 4 and CI_NODE_TOTAL to 4, and merges the JUnit reports in the merge request.*

---

## 6. Balancing Shards by Timing

A pipeline waits for its slowest shard. If one shard gets all the slow checkout tests, it takes 15 minutes while the others finish in 6, and you have paid for four runners to get the speed of one bad split.

Splitting by file count ignores this. Splitting by recorded time fixes it. pytest-split reads a `.test_durations` file and fills each shard so the totals come out close.

```bash
pytest --store-durations
git add .test_durations
git commit -m "Refresh test durations"
```

*Run this on a schedule, for example weekly on main, and commit the file. New tests without a recorded time get an average value.*

![Timing based balancing in two rows. First row: a weekly job runs pytest with store durations. That writes the .test_durations file, highlighted in yellow, holding seconds per test. The least_duration algorithm then fills the lightest shard first. Second row: the shards finish together, 8 to 9 minutes each. The wall time, in black, is set by the slowest shard.](../images/ci-cd-test-parallelization/1796024559293-368334901.png)

*Recorded timings keep the shards even, so no runner sits idle waiting for one heavy shard.*

More shards are not free. Every shard repeats checkout, dependency install and service start, which took about 2.5 minutes here. GitHub bills each job by the minute, so total runner minutes go up even as wall time goes down.

| Shards | Wall time | Runner minutes billed | Comment |
|---|---|---|---|
| 1 | About 36 min | About 36 | Starting point |
| 2 | About 20 min | About 39 | Good first gain |
| 4 | About 11 min | About 44 | The sweet spot here |
| 8 | About 7 min | About 54 | Setup starts to dominate |
| 16 | About 5 min | About 74 | Twice the cost for 2 minutes |

---

## 7. Shaurya's Pipeline, Fixed Properly

Shaurya rolled it out over two weeks, in an order that kept main green the whole time.

1. **Find order dependence:** run the suite in random order and with `-n auto` locally, and fix the 61 tests that shared state.
2. **Use the cores:** turn on `pytest -n auto` in CI. Runs drop from 34 to about 12 minutes on one runner.
3. **Record timings:** commit `.test_durations` and refresh it weekly from main.
4. **Shard:** split into four matrix jobs with `least_duration`, with `fail-fast: false` so every failure is reported.
5. **Merge reports:** one report job publishes a single check for all 4,800 tests.
6. **Measure:** compare wall time and billed minutes for a week before deciding to add more shards.

The test stage settled at about 9 minutes, a little better than the table above, because the pip cache cut setup on each shard to about a minute. Billed runner minutes went up by roughly a quarter, but 70 pull requests a day each waited about 25 minutes less, and developers stopped bundling changes. During the next sale, a pricing hotfix went from push to green in 11 minutes.

> 💡 **What changed**
> 
> Shaurya did not delete or skip a single test. The suite was made safe to run in parallel first, then spread over cores and runners using real timings, so the slowest slice became short and the time and money trade off became visible.

---

## 8. Common Myths

**✅ Pros**

- Reality: speed up is limited by setup time and the slowest shard, so 4 shards rarely means exactly 4 times faster.
- Reality: parallel runs only work after shared state between tests is removed.
- Reality: sharding usually raises total runner minutes while cutting wait time.
- Reality: timing based splits stay balanced; file count splits drift as tests grow.

**❌ Cons**

- Myth: double the runners and the tests finish in half the time.
- Myth: you can switch on -n auto and nothing will break.
- Myth: parallel tests always save money on CI.
- Myth: splitting by number of files is good enough forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharding before fixing shared state | Random failures that pass on re run | Run random order and xdist locally first |
| Same artifact name for every shard | Upload fails or results go missing | Name artifacts with the shard number |
| Splitting by file count | One shard takes twice as long as the rest | Split by recorded durations |
| Never refreshing timings | Shards drift out of balance over months | Refresh .test_durations weekly |
| Adding shards without measuring | Bill rises while wall time barely moves | Track wall time and billed minutes together |

---

## 10. Interview Questions on This Topic

This topic comes up whenever an interviewer asks how you would speed up a slow pipeline.

| Question | What a strong answer includes |
|---|---|
| How would you speed up a 40 minute test stage? | Workers on one runner first, then shards, with numbers before and after |
| Worker versus shard? | Processes on one machine versus jobs on separate machines, and setup cost |
| Why are tests flaky only in parallel? | Shared database, files, ports or order dependence |
| How do you balance shards? | Split by recorded timings, refresh them, watch the slowest shard |
| Does parallel testing cost more? | Wall time down, billed minutes often up, choose the point on the curve |

#### A weak answer and a strong one

> I would run the tests in parallel using a matrix so they finish faster.

> First I would make the suite safe to parallelise by running it in random order and with xdist, then fix tests that share a database, file or port. Then I would use all cores with -n auto, and only then shard across runners with pytest-split using recorded timings. I would track wall time and billed minutes together; at my last job four shards took us from 34 to 9 minutes for about 25 percent more runner minutes.

The strong answer puts safety before speed, uses both levels in the right order, and talks about cost with real numbers.

---

## 11. Try This Today

This works free on a public GitHub repository in about 40 minutes.

- **Create:** a Python repo with 40 small tests, ten of which call `time.sleep(1)` to act as slow tests.
- **Measure:** run `pytest` and note the time, then `pytest -n auto` and compare.
- **Break it:** make two tests write the same file in `/tmp`, run with `-n auto`, and watch them fail; fix it with `tmp_path`.
- **Record:** install pytest-split, run `pytest --store-durations` and commit the file.
- **Shard:** add the matrix workflow from section 5 and check that all four shards finish within a few seconds of each other.

---

## 12. Key Takeaways

- Parallel tests cut wall time to roughly the slowest slice, but only if tests are independent.
- Use workers on one runner first, then shards across runners.
- Shared databases, files, ports and test order are the usual reasons tests break in parallel.
- Split shards by recorded timings and refresh them regularly.
- More shards trade runner minutes for wall time, so measure both.
- Next up is **Test Fail Fast**, which shows how to stop a doomed test run early so a broken change costs one minute instead of the whole suite.
