# MTBF

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-mtbf

Tara was an SRE at a quick commerce startup in Hyderabad. The order service ran on twelve EC2 machines behind a load balancer, and every failure meant riders waiting outside dark stores while customers stared at a spinning checkout. In July the company spent ₹22 lakh moving the order database to a managed Multi AZ setup and rewriting the retry logic. In October the CTO asked Tara a simple question in the weekly review: "Did all that money make us more reliable?"

Tara had no clean answer. The Grafana board showed 99.2% uptime for the year, which said nothing about before and after. Someone pasted a vendor brochure claiming an MTBF of 1.2 million hours for the new storage. Worse, the ticket count looked bad: 17 incident tickets in Q3 against 14 in Q2. Tara had one week to turn a pile of tickets into a number the CTO could trust, and that number was MTBF.

![Map of this topic. A black header node reads MTBF and points to six parts. What MTBF means, uptime divided by failures. The up and down cycle, MTBF, MTTR and availability. Hardware versus software, datasheets and fleets. Measuring it, from the incident log, boot history and PromQL. Tara's question, did the upgrade help. And interview questions, what they really ask.](../images/sre-mtbf/1796024610275-487256254.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What MTBF Actually Means

> 💡 **In one line**
> 
> MTBF, mean time between failures, is the average amount of working time a repairable system runs before it fails, calculated as total operating time divided by the number of failures in that period.

The formula is short: **MTBF = total uptime ÷ number of failures**. If a service ran for 2,200 hours in a quarter and failed 4 times, its MTBF is 550 hours, about 23 days. Higher is better. A service with an MTBF of 23 days fails less often than one with an MTBF of 10 days.

MTBF is about *how often* things break. It says nothing about how long each failure lasts. That is the job of MTTR, the next topic. Together they describe the full life of a service: long healthy stretches broken by failures and repairs.

- **Repairable systems:** servers, services, databases and clusters that you fix and put back in service. MTBF applies here.
- **Non repairable parts:** a single disk or a fan that you throw away when it dies. For these the right term is MTTF, mean time to failure.
- **A failure:** whatever your team agrees counts as one. In SRE work this is usually an event that breached an SLO or hurt users, not every alert.

---

## 2. The Up and Down Cycle

Every repairable service lives in a loop. It runs, it fails, someone repairs it, and it runs again. MTBF is the average length of the healthy stretches. MTTR is the average length of the repair stretches.

![Two rows showing the life cycle of a service. Top row from left to right: service up, running and healthy. Then failure, SLO breached and users hurt, highlighted in yellow. Then repair, down until restored. An arrow drops to the second row: service up again, the next healthy stretch. Then next failure, the cycle repeats, in yellow. Then a black node, MTBF, the average of the up stretches.](../images/sre-mtbf/1796024611048-869416266.png)

*MTBF measures the healthy stretches between failures, not the repairs.*

This loop gives you the classic availability formula:

```plaintext
availability = MTBF / (MTBF + MTTR)

Example: MTBF = 551.2 hours, MTTR = 0.8 hours
availability = 551.2 / 552.0 = 0.99855 = 99.855%
```

*Availability improves if failures get rarer (higher MTBF) or repairs get faster (lower MTTR).*

> **Note**
> 
> Some reliability texts define MTBF as MTTF plus MTTR, so it covers the whole cycle from one failure to the next. Most SRE teams use the simpler uptime divided by failures. The difference is tiny when repairs take minutes and failures are weeks apart, but always write down which definition your team uses.

---

## 3. MTBF for Hardware: Reading a Datasheet Properly

Disk and server vendors publish MTBF figures like 1.2 million or 2 million hours. That is more than 130 years, and no disk lasts that long. The number does not mean one disk lives 130 years. It describes a failure rate across a large population during the useful life of the part.

The useful conversion is the **annualised failure rate** (AFR). A year has about 8,766 hours.

```plaintext
AFR = 8,766 / MTBF
AFR = 8,766 / 1,200,000 = 0.73% per disk per year

Fleet of 400 disks:
expected failures per year = 400 x 0.0073 = about 2.9
```

*Turn a huge datasheet number into something you can plan around.*

So with 400 disks, Tara's team should expect around three disk failures a year even if the datasheet is accurate. Field studies of large disk fleets have often reported higher real world rates than datasheets suggest, so treat vendor MTBF as a best case and track your own replacements.

There is one more trap. If failures happen at a constant random rate, the chance that one unit survives a full MTBF without failing is only about 37% (e raised to the power minus one). MTBF is an average across many units and many cycles, not a promise for any single machine.

---

## 4. Defining a Failure Before You Count

For software services, the hardest part of MTBF is not the maths. It is agreeing what a failure is. Tara found that the 17 Q3 tickets included a planned database migration, a slow admin page and a typo on an email template. Counting those as failures would make MTBF meaningless.

| Event | Count as a failure? | Why |
|---|---|---|
| SEV1: checkout down for all users | Yes | Clear user impact and SLO breach |
| SEV2: 30% of orders failing for 40 minutes | Yes | Partial outage still breaks the SLO |
| SEV3: admin dashboard slow | Usually no | Internal only, no customer SLO affected |
| Planned maintenance with notice | No | Scheduled downtime is tracked separately |
| Pod restarted, traffic unaffected | No for service MTBF | Useful for component MTBF, not user facing MTBF |

Write this rule down once and keep it fixed. If the definition changes every quarter, the trend line is fiction.

---

## 5. Calculating MTBF From an Incident Log

Most teams already have the raw data in PagerDuty, Opsgenie, Jira or a spreadsheet. Export the incidents for a window with a severity, a start time, an end time and a planned flag. Here is Tara's Q3 export for the order service.

```plaintext
id,severity,start,end,planned
INC-311,SEV2,2026-07-04T02:10:00,2026-07-04T03:22:00,no
INC-314,SEV3,2026-07-19T11:00:00,2026-07-19T11:35:00,no
INC-318,SEV1,2026-08-02T21:47:00,2026-08-02T22:28:00,no
INC-320,SEV2,2026-08-14T01:30:00,2026-08-14T03:30:00,yes
INC-325,SEV2,2026-08-29T14:05:00,2026-08-29T15:00:00,no
INC-329,SEV4,2026-09-08T09:15:00,2026-09-08T09:20:00,no
INC-333,SEV1,2026-09-21T19:12:00,2026-09-21T19:36:00,no
```

*incidents.csv, a trimmed sample of the Q3 export.*

A short Python script applies the failure rule and does the maths. It uses only the standard library, so it runs anywhere Python 3 is installed.

```python
import csv
import sys
from datetime import datetime

FAILURE_SEVERITIES = {"SEV1", "SEV2"}


def hours(start, end):
    fmt = "%Y-%m-%dT%H:%M:%S"
    delta = datetime.strptime(end, fmt) - datetime.strptime(start, fmt)
    return delta.total_seconds() / 3600


def main(path, window_start, window_end):
    window = hours(window_start, window_end)
    failures = 0
    downtime = 0.0
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            if row["severity"] not in FAILURE_SEVERITIES or row["planned"] == "yes":
                continue
            failures += 1
            downtime += hours(row["start"], row["end"])
    uptime = window - downtime
    print(f"window hours   : {window:.1f}")
    print(f"failures       : {failures}")
    print(f"downtime hours : {downtime:.1f}")
    if failures == 0:
        print("MTBF           : no failures in this window")
        return
    mtbf = uptime / failures
    print(f"MTBF hours     : {mtbf:.1f} ({mtbf / 24:.1f} days)")
    print(f"MTTR minutes   : {downtime / failures * 60:.0f}")
    print(f"availability   : {uptime / window * 100:.3f}%")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3])
```

*mtbf.py: keeps only unplanned SEV1 and SEV2 incidents, then divides uptime by the failure count.*

```bash
python3 mtbf.py incidents.csv 2026-07-01T00:00:00 2026-10-01T00:00:00
```

*Run it for Q3, from 1 July to 1 October.*

```plaintext
window hours   : 2208.0
failures       : 4
downtime hours : 3.2
MTBF hours     : 551.2 (23.0 days)
MTTR minutes   : 48
availability   : 99.855%
```

*Real output of the script on the sample file above.*

Seven tickets, but only four real failures. The SEV3, the SEV4 and the planned migration drop out. The 3.2 hours of downtime come off the 2,208 hour window, leaving 2,204.8 hours of uptime, and 2,204.8 ÷ 4 gives 551.2 hours.

![Two rows showing how to calculate MTBF. Top row: incident log, all tickets. Then filter, keep unplanned SEV1 and SEV2 incidents, highlighted in yellow. Then uptime, the window minus downtime. An arrow drops to the second row: divide uptime by failures, in yellow. Then trend, quarter by quarter. Then a black node, act, fix the top cause.](../images/sre-mtbf/1796024611809-904647382.png)

*The same steps work for any service, whatever tool holds your incidents.*

---

## 6. Measuring MTBF Straight From Your Systems

Incident logs give the user facing view. You can also measure MTBF for components using data the systems already record.

#### Boot history on one Linux server

```bash
journalctl --list-boots --no-pager
```

*Lists every boot the journal remembers, with the first and last log entry of each. It needs persistent journald storage, which Ubuntu enables by default.*

```plaintext
IDX BOOT ID                          FIRST ENTRY                 LAST ENTRY
 -3 4c1e9f0a2b7d4e8c9a6f3b2d1e0c7a58 Tue 2026-07-07 10:02:14 IST Sun 2026-08-02 21:49:03 IST
 -2 b7d2a6e1c94f4a0e8d3c5f6a7b8e9d01 Sun 2026-08-02 21:55:40 IST Sat 2026-08-29 14:07:22 IST
 -1 0e9c8b7a6d5f4e3c2b1a09f8e7d6c5b4 Sat 2026-08-29 14:12:51 IST Mon 2026-09-21 19:13:10 IST
  0 5a4b3c2d1e0f49a8b7c6d5e4f3a2b1c0 Mon 2026-09-21 19:20:33 IST Thu 2026-10-01 10:15:02 IST
```

*From order-api-03, an Ubuntu 24.04 EC2 machine, on 1 October. Your IDs and dates will differ.*

Three boots ended suddenly in this window, each matching an incident in the log. Check whether a boot ended with a clean shutdown in `journalctl -b -1 -n 20` before counting it, because planned patch reboots are not failures.

#### Container restarts across a Kubernetes namespace

If you run kube-state-metrics with Prometheus, every container restart is already counted. This PromQL gives the mean hours between restarts over the last 30 days (720 hours).

```plaintext
720 / clamp_min(
  sum by (namespace, container) (
    increase(kube_pod_container_status_restarts_total{namespace="orders"}[30d])
  ), 1)
```

*PromQL. clamp_min stops a division by zero when a container never restarted, so the answer is at least 720 hours.*

```plaintext
{container="order-api", namespace="orders"}        145.2
{container="payment-worker", namespace="orders"}   47.9
{container="inventory-sync", namespace="orders"}  720
```

*Example result in the Prometheus UI. increase() extrapolates, so values are rarely round.*

Here `payment-worker` restarts about every two days, which deserves a look even if users never noticed. To keep this on a dashboard, save it as a recording rule:

```yaml
groups:
  - name: reliability
    interval: 5m
    rules:
      - record: namespace_container:mtbf_hours:30d
        expr: |
          720 / clamp_min(
            sum by (namespace, container) (
              increase(kube_pod_container_status_restarts_total[30d])
            ), 1)
```

*A Prometheus rule file. Load it through rule_files in prometheus.yml or a PrometheusRule resource if you use the Prometheus Operator.*

---

## 7. MTBF and Its Neighbours

| Metric | Question it answers | Formula | Better when |
|---|---|---|---|
| MTBF | How often does it fail? | uptime ÷ failures | Higher |
| MTTF | How long until a non repairable part dies? | total running time ÷ units failed | Higher |
| MTTR | How long does a repair take? | total downtime ÷ failures | Lower |
| MTTD | How long until we notice? | sum of detection delays ÷ failures | Lower |
| Availability | What share of time was it up? | MTBF ÷ (MTBF + MTTR) | Higher |
| AFR | What share of units fail per year? | 8,766 ÷ MTBF for hardware | Lower |

---

## 8. Tara's Answer to the CTO

With the failure rule fixed, Tara ran the same script on Q2 and Q3. The ticket count had gone up, but the real picture was the opposite.

1. **Agree the rule:** only unplanned SEV1 and SEV2 incidents count, signed off by the engineering managers.
2. **Export both quarters:** 14 Q2 tickets and 17 Q3 tickets from the incident tool as CSV.
3. **Run the script:** Q2 had 9 real failures and 11.5 hours of downtime, so MTBF was 241.4 hours, about 10 days.
4. **Compare:** Q3 had 4 real failures and 3.2 hours of downtime, so MTBF was 551.2 hours, about 23 days.
5. **Explain the tickets:** Q3 had more tickets because the team started logging small SEV3 and SEV4 issues, which is a good habit.
6. **Pick the next fix:** two of the four Q3 failures were the same payment worker crash, which became the top item for Q4.

> 💡 **What changed**
> 
> The data was the same pile of tickets. What changed was a written definition of failure and one consistent formula. MTBF went from 10 days to 23 days, and the CTO could see the ₹22 lakh had more than doubled the time between outages.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: MTBF is a population average, and one unit can fail long before it.
- Reality: MTBF is only as good as your definition of a failure.
- Reality: a few failures make a noisy MTBF, so look at trends over several periods.
- Reality: high MTBF with a slow MTTR can still mean painful outages.

**❌ Cons**

- Myth: a 1.2 million hour MTBF means each disk lasts 137 years.
- Myth: counting every ticket gives an honest MTBF.
- Myth: one quarter's MTBF proves the system is reliable.
- Myth: if MTBF is high, nothing else matters.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Counting planned maintenance | MTBF drops for work you chose to do | Track planned downtime separately |
| Changing the failure rule each quarter | Trends compare apples with oranges | Write the rule once and keep it fixed |
| Trusting the vendor datasheet | You under plan spares and replacements | Convert to AFR and track your own fleet |
| Calculating from two failures | One extra outage halves the number | Use longer windows or show a rolling trend |
| Reporting MTBF without MTTR | A slow repair hides behind a nice number | Always show both side by side |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is MTBF? | Uptime divided by failures, for repairable systems, higher is better |
| MTBF vs MTTF? | MTTF is for parts you replace, MTBF for systems you repair |
| How do MTBF and MTTR relate to availability? | Availability equals MTBF over MTBF plus MTTR |
| A disk says 2 million hours MTBF. What does that mean? | A fleet failure rate; convert to AFR, about 0.44% a year |
| How would you measure MTBF for a microservice? | Agree what a failure is, export incidents, exclude planned work, trend it |

#### A weak answer and a strong one

> MTBF is the mean time between failures. It shows how reliable a system is, and a higher number is better.

> MTBF is total uptime divided by the number of failures for a repairable system. The hard part is defining a failure, so in my last team we counted only unplanned SEV1 and SEV2 incidents. Our order service went from an MTBF of about 10 days to 23 days after a database upgrade, and we always reported it next to MTTR, because availability depends on both.

The strong answer gives the formula, names the definition problem and shows a real before and after. Interviewers often follow up with "so how did you reduce MTTR?", which sets up the next topic nicely.

---

## 11. Try This Today

This takes about 20 minutes and needs nothing beyond Python 3.

- **Copy the sample:** save the CSV and the `mtbf.py` script from section 5 and run it. Confirm you get 551.2 hours.
- **Change the rule:** add `SEV3` to `FAILURE_SEVERITIES` and run again. Watch how much the number moves.
- **Use real data:** export the last 6 months of incidents for one service your team owns and calculate MTBF per quarter.
- **Check a server:** on any Linux machine or WSL, run `journalctl --list-boots` and count how many boots ended without a planned shutdown.

---

## 12. Key Takeaways

- MTBF is total uptime divided by the number of failures, and higher means failures are rarer.
- It applies to repairable systems; use MTTF for parts you throw away.
- A written, fixed definition of failure matters more than the formula.
- Hardware MTBF is a fleet failure rate; convert it to AFR with 8,766 ÷ MTBF.
- Availability equals MTBF ÷ (MTBF + MTTR), so always report MTBF next to MTTR.
- Next up is **MTTR**, which measures how fast your team restores service once a failure happens.
