# Load Testing

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-testing

Sia was an SRE at a movie ticketing company in Chennai. The last big Rajinikanth release had gone badly. Bookings opened at 9 AM on a Monday, about 40,000 fans were refreshing the app, and within six minutes the seat selection page was taking 12 seconds to load. Payments timed out halfway. By the time the team added servers, the most excited fans had given up, and the business team later estimated ₹18 lakh in lost bookings.

Now another big release was three weeks away. The capacity plan said six app pods and one PostgreSQL primary could serve 3,000 requests per second, comfortably above the expected peak of 2,400. Everyone nodded at that number in the planning meeting. Sia asked one question nobody could answer: had anyone actually sent 3,000 requests per second at the system and watched what happened? Nobody had. That afternoon Sia started writing a load test.

![Map of this topic. A black header node, Load Testing, points to a dashed box with six parts in two rows. First row: what it is, expected peak load measured, in yellow. Types of tests, load, stress, spike and soak. Modelling real traffic, the journey mix, the request rate and Little's Law. Second row: writing a Locust test, with users, tasks and think time, in yellow. Reading the results, p99, errors and throughput. And interview questions, what they really ask, in grey.](../images/sre-load-testing/1796027164754-931649440.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Load Testing Actually Is

> 💡 **In one line**
> 
> Load testing sends realistic traffic at a system, at the level you expect on a normal peak day plus some headroom, and checks that latency, error rate and throughput stay inside your SLO.

A capacity plan is a prediction. A load test is the experiment that proves or breaks it. You do not try to destroy the system here. You ask a narrower question: *at the traffic we expect, do users still get a fast, correct answer?*

Three numbers decide the answer. **Throughput** is how many requests per second the system completes. **Latency** is how long each request takes, read as percentiles like p95 and p99, never only the average. **Error rate** is the share of requests that fail or time out. A load test passes when all three stay within the targets your SLO already promises.

---

## 2. Load Testing Compared With Other Performance Tests

Performance testing is a family, and people often mix up the names.

| Test type | Question it answers | Typical traffic shape | Usual length |
|---|---|---|---|
| Load test | Do we meet the SLO at expected peak? | Ramp to target, hold steady | 15 to 60 minutes |
| Stress test | Where does it break, and how does it fail? | Keep stepping up past the target | Until it breaks |
| Spike test | Can we survive a sudden jump? | Near zero to very high in seconds | 5 to 15 minutes |
| Soak test | Do slow leaks appear over time? | Normal load held for hours | 4 to 24 hours |
| Breakpoint test | What is the true maximum? | Slow, continuous ramp up | Until errors cross a limit |

---

## 3. Modelling Traffic That Looks Real

A load test is only as honest as its traffic model. Hammering the home page tells you little if real users spend their time on seat selection, which hits the database hardest.

#### Get the journey mix from production

Sia pulled one hour of access logs from the last release day and grouped them by endpoint. About 60% of requests listed shows, 30% fetched the seat map for a show, and 10% created a booking. That 6 to 3 to 1 ratio became the weights in the test.

#### Use Little's Law to size the users

Locust and most tools simulate *users*, not raw requests. Each simulated user sends a request, waits for the response, then pauses for a think time. Little's Law links the numbers: concurrent users equal throughput multiplied by the time each user takes per request. If a response takes about 0.2 seconds and the think time averages 2 seconds, each user produces roughly one request every 2.2 seconds.

```plaintext
users needed = target rps x (response time + think time)
             = 3000 x (0.2 s + 2.0 s)
             = 6600 simulated users
```

*Sizing the test with Little's Law.*

- **Use real test data:** spread requests across many show IDs and cities, or every request hits the same cached row and the test looks better than reality.
- **Match the environment:** staging needs the same instance types, pod limits and database class as production.
- **Generate load from outside:** run the load generators on separate machines so they do not steal CPU from the system under test.

![Load test setup from top to bottom. A black Locust master node plans users and collects stats. It drives 8 Locust workers that send real HTTP requests. They hit the staging load balancer, which has the same setup as production. Behind it are the app pods serving shows, seats and bookings, in yellow. The app pods talk to PostgreSQL with a pool of 100 connections, also in yellow. Dotted lines go from the app pods and PostgreSQL to a grey Prometheus and Grafana node that tracks CPU, pool usage and p99 latency.](../images/sre-load-testing/1796027165824-481873435.png)

*The load generators sit outside the system under test, and dashboards watch every layer while the test runs.*

---

## 4. Writing a Load Test With Locust

Locust is an open source load testing tool where tests are plain Python. k6, Gatling, JMeter and Vegeta are popular alternatives, and the ideas carry over. Here is the test Sia wrote, saved as `locustfile.py`.

```python
import random

from locust import HttpUser, between, events, task

SHOW_IDS = list(range(1001, 1201))
CITIES = ["chennai", "bengaluru", "madurai", "coimbatore"]


class MovieFan(HttpUser):
    wait_time = between(1, 3)

    @task(6)
    def browse_shows(self):
        city = random.choice(CITIES)
        self.client.get(f"/api/shows?city={city}", name="/api/shows")

    @task(3)
    def view_seats(self):
        show_id = random.choice(SHOW_IDS)
        self.client.get(f"/api/shows/{show_id}/seats", name="/api/shows/[id]/seats")

    @task(1)
    def book_ticket(self):
        payload = {"showId": random.choice(SHOW_IDS), "seats": 2, "testMode": True}
        with self.client.post("/api/bookings", json=payload, name="/api/bookings", catch_response=True) as resp:
            if resp.status_code != 201:
                resp.failure(f"booking returned {resp.status_code}")
            elif resp.elapsed.total_seconds() > 2:
                resp.failure("booking slower than 2 s")


@events.quitting.add_listener
def check_slo(environment, **kwargs):
    total = environment.stats.total
    if total.fail_ratio > 0.01:
        environment.process_exit_code = 1
    elif total.get_response_time_percentile(0.99) > 800:
        environment.process_exit_code = 1
    else:
        environment.process_exit_code = 0
```

*A Locust test with a 6 to 3 to 1 journey mix and an SLO check at the end.*

- **wait_time = between(1, 3):** each user pauses 1 to 3 seconds between requests, the think time from Little's Law.
- **@task(6), @task(3), @task(1):** weights that reproduce the production mix of shows, seats and bookings.
- **name=:** groups requests with different IDs under one row, so the report shows one line for all seat maps instead of 200.
- **catch_response=True:** lets the test mark a request as failed even when the HTTP call itself worked, for example a slow booking.
- **The quitting listener:** sets the exit code to 1 if more than 1% of requests failed or p99 went above 800 ms, so a pipeline can fail the build.

---

## 5. Running the Test and Reading the Results

A laptop cannot produce 3,000 requests per second for 30 minutes. Sia ran one master and eight workers on separate cloud VMs in the same region as staging.

```bash
locust -f locustfile.py --master --headless --expect-workers 8 \
  --host https://staging.example.com \
  -u 6600 -r 50 -t 30m --csv run1 --html run1.html

locust -f locustfile.py --worker --master-host 10.0.4.10
```

*The first command runs on the master VM, the second on each of the eight worker VMs.*

- **-u 6600:** total simulated users, from the Little's Law sum.
- **-r 50:** spawn rate, 50 new users per second, so the full ramp takes a little over two minutes.
- **-t 30m:** hold for 30 minutes so caches warm up and slow problems have time to show.
- **--csv and --html:** save the stats and a shareable HTML report for the team.

Here is the end of Sia's first run, trimmed to the key columns. Your numbers will differ.

```plaintext
Type     Name                     # reqs   # fails       |  Avg   Med |   req/s
--------|------------------------|--------|-------------|------|------|--------
GET      /api/shows               2431218   0(0.00%)     |  118    90 |  1350.7
GET      /api/shows/[id]/seats    1214876   31344(2.58%) | 1964  1400 |   674.9
POST     /api/bookings             405102   24306(6.00%) | 2716  2100 |   225.1
--------|------------------------|--------|-------------|------|------|--------
         Aggregated               4051196   55650(1.37%) |  931   180 |  2250.7

Response time percentiles (approximated)
Name                       50%    95%    99%   100%
/api/shows                  90    310    520   2600
/api/shows/[id]/seats     1400   4100   5200  10000
/api/bookings             2100   5400   6800  10000
Aggregated                 180   3800   5100  10000
```

Read it from the SLO outward. The aggregate failure rate is 1.37%, above the 1% limit. The aggregate p99 is 5.1 seconds against a target of 800 ms. Throughput stalled near 2,250 requests per second even though the test was sized for 3,000. With a fixed number of users, slow responses mean fewer requests per second, so the shortfall is itself a sign of saturation. The show list is healthy; seats and bookings are not. Both of those hit PostgreSQL directly.

| Signal | Healthy run | Warning sign |
|---|---|---|
| p99 latency | Flat once the ramp ends | Keeps climbing while load is steady |
| Error rate | Below the SLO limit, often near 0% | Rises with load, mostly 5xx or timeouts |
| Throughput | Matches the target you asked for | Plateaus below the target |
| Resources | CPU and pools below about 70% | One resource pinned at 100% |

![The load test process in three rows of two steps. First row: set the target, 3,000 rps with a p99 of 800 ms, in yellow, then model the traffic with the journey mix and think time. Second row: ramp up at 50 new users per second, then hold at peak for 30 minutes steady. Third row: compare with the SLO using p99, error rate and rps, in yellow, then a black node: pass, or fix and run again.](../images/sre-load-testing/1796027166718-976301958.png)

*Every load test follows the same loop: target, model, ramp, hold, compare, then fix and rerun until it passes.*

---

## 6. Running Load Tests Automatically

A small test every night catches a slow query on the day it is merged instead of three weeks later. GitHub hosted runners cannot generate release day traffic, so the nightly run is a smaller regression check and the full 6,600 user test stays a planned event.

```yaml
name: nightly-load-test

on:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:

jobs:
  load-test:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install locust
      - name: Run a 15 minute load test against staging
        run: >
          locust -f loadtest/locustfile.py --headless
          --host https://staging.example.com
          -u 1500 -r 25 -t 15m --csv results --html report.html
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: load-test-report
          path: |
            report.html
            results_stats.csv
```

*A GitHub Actions workflow that runs at 2 AM IST (20:30 UTC) and uploads the report even when the test fails.*

Because the locustfile sets the exit code from the SLO check, a bad night turns the workflow red, and the attached report shows which endpoint slowed down.

---

## 7. Sia's Load Test, Start to Finish

Here is how the three weeks actually went.

1. **Set the target:** 3,000 requests per second, p99 under 800 ms, errors under 1%, taken straight from the SLO and the capacity plan.
2. **Build the model:** a 6 to 3 to 1 mix from real access logs, 200 show IDs, four cities and a 1 to 3 second think time.
3. **Run it:** the first run failed. From about 1,800 requests per second, seats and bookings started timing out, and throughput never got past 2,250.
4. **Find the bottleneck:** Grafana showed app CPU at only 45%, but the PostgreSQL connection pool was pinned at 100 of 100, with requests queuing for a connection.
5. **Fix it:** the team put PgBouncer in front of PostgreSQL and added an index on the seats table that the seat map query was missing.
6. **Run it again:** the second run held 3,050 requests per second for 30 minutes with p99 at 610 ms and 0.04% errors.

> 💡 **What changed**
> 
> The capacity plan was not wrong about CPU. It simply never looked at the database connection pool. A load test does not care which resource you forgot; it finds the first one that runs out.

On release day bookings opened at 9 AM and traffic peaked at 2,620 requests per second. The seat map stayed under 400 ms at p99, and nobody had to touch a server.

---

## 8. Common Myths

**✅ Pros**

- Reality: realistic traffic mix and data matter more than the raw request count.
- Reality: percentiles like p99 show the users who are actually suffering.
- Reality: a staging test predicts production only when staging matches production sizing.
- Reality: small nightly tests catch regressions long before the big event.

**❌ Cons**

- Myth: hitting one URL with a huge number of requests is a load test.
- Myth: average response time tells you how users feel.
- Myth: any test environment gives you production numbers.
- Myth: load testing is a one time activity before launch.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running the load generator on the same machine | The tool steals CPU and the results look worse or noisier | Run generators on separate machines |
| Reusing one test user and one product ID | Everything hits a warm cache, so the test is too kind | Spread requests across realistic data |
| Skipping think time | A few users create unrealistic bursts | Use wait times and size users with Little's Law |
| Reporting only the average | Slow tails stay hidden behind fast requests | Report p95 and p99 per endpoint |
| Testing too close to the event | No time left to fix what the test finds | Test two to four weeks before, then retest |
| Not watching the backend | You see slowness but not the cause | Keep Grafana open on CPU, pools and queries |

---

## 10. Interview Questions on This Topic

SRE and DevOps interviews often turn this into a scenario: a big sale or launch is coming, how do you get ready?

| Question | What a strong answer includes |
|---|---|
| Load test vs stress test? | Load checks the SLO at expected peak; stress pushes past it to find the breaking point |
| How do you design realistic traffic? | Journey mix from logs, varied data, think time, Little's Law for user count |
| Which metrics decide pass or fail? | p95 and p99 latency, error rate, throughput, compared against the SLO |
| Throughput plateaus below the target. What does it mean? | Saturation; find the resource at its limit, such as CPU, pools or locks |
| Where should the load generators run? | Outside the system under test, close to it in network terms |

#### A weak answer and a strong one

> I would run JMeter with a lot of users before the sale and see if the site stays up.

> I start from the SLO, say p99 under 800 ms and errors under 1% at 3,000 rps. I build the traffic mix from production logs, size users with Little's Law and run distributed Locust from separate machines for 30 minutes while watching Grafana. In my last test latency broke down from about 1,800 rps because the database connection pool was exhausted. We added PgBouncer and an index, and the rerun passed.

The strong answer starts from a target, makes the traffic realistic and ends with a real bottleneck and fix.

---

## 11. Try This Today

Run your first load test for free in about 30 minutes, entirely on your own machine.

- **Start a target:** run `docker run -d -p 8080:80 nginx:1.27` to get a small web server on port 8080.
- **Install Locust:** `python3 -m pip install locust` inside a virtual environment.
- **Write a tiny test:** one `HttpUser` with `wait_time = between(1, 2)` and a task that calls `self.client.get("/")`.
- **Run it:** `locust -f locustfile.py --headless --host http://localhost:8080 -u 200 -r 20 -t 2m`.
- **Then compare:** run it again with `-u 2000` and note how p99 and req/s change. Write down where throughput stops growing.

---

## 12. Key Takeaways

- A load test checks that latency, errors and throughput meet the SLO at expected peak plus headroom.
- Realistic traffic comes from production logs, varied test data and think time, sized with Little's Law.
- Judge results with p95 and p99 per endpoint, the error rate and whether throughput reached the target.
- Throughput that plateaus below the target means one resource is saturated; dashboards tell you which.
- Small automated tests every night catch regressions; big planned tests prove readiness for events.
- Next up is **Stress Testing**, which pushes past the expected peak to find where the system breaks and how it recovers.
