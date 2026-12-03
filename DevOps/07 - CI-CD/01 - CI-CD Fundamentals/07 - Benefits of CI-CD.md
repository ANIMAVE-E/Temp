# Benefits of CI/CD

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-benefits-of-cicd

Samar was the only DevOps engineer at a personal loans app in Gurugram. Over one quarter, Samar had moved the team of nine developers from a fortnightly manual release to GitHub Actions pipelines for the Node.js API and the React web app. Things felt better. Releases happened on weekday afternoons and nobody stayed late on Fridays any more.

Then the quarterly review arrived. The CFO put one slide on the screen: the GitHub Actions bill was now about ₹14,000 a month, and Samar had spent roughly three months on pipelines instead of on the cloud cost project. The question was simple. "What did we actually get for this?" Samar said releases were faster and safer. The CFO asked, "By how much?" Samar did not have a number.

This lesson is about the benefits of CI/CD, and more importantly about how to show them with numbers that a CFO, a CTO or an interviewer will accept.

![Map of this topic. At the top is Benefits of CI/CD. Below it are six parts: benefits one by one, speed, quality and safety. The four numbers, DORA metrics. How benefits compound, small changes and fast feedback. Measure it yourself, with gh and a small script. Samar's quarterly review, proving the spend. And interview questions, answering with numbers.](../images/ci-cd-benefits-of-cicd/1796033790010-412780903.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Benefits of CI/CD Really Are

> 💡 **In one line**
> 
> The benefits of CI/CD are faster delivery of changes and fewer, smaller, quicker to fix failures, and both can be measured with a few numbers such as deployment frequency, lead time, change failure rate and recovery time.

The previous topic looked at the pain of manual releases. This one looks at what you gain once a pipeline is in place. The gains fall into three groups.

- **Speed:** changes reach users in hours instead of weeks.
- **Quality:** bugs are caught by tests minutes after the commit, not by customers after the release.
- **Safety:** each release is small, logged and easy to roll back.

These are not just opinions. The DORA research programme, now part of Google Cloud, has surveyed tens of thousands of professionals since 2014. Its reports consistently find that teams with strong delivery practices ship more often *and* have fewer failed changes. Speed and stability go together; you do not have to trade one for the other.

---

## 2. The Benefits, One by One

| Benefit | What changes day to day | How you can see it |
|---|---|---|
| Faster releases | Fixes ship the same day they are merged | Deployment frequency goes up |
| Shorter lead time | No waiting for the next release window | Time from commit to production goes down |
| Fewer production bugs | Tests run on every pull request | Fewer hotfixes and rollbacks |
| Faster recovery | A small change is easy to find and revert | Minutes to restore, not hours |
| Consistent builds | One artifact is built once on a clean runner | No "works on my machine" incidents |
| Audit trail | Every deploy links to a commit, a run and an approver | Audits answered from run logs |
| Happier engineers | No late night release calls | Releases happen in working hours |
| Earlier security checks | Dependency and secret scans run on each change | Issues flagged before merge |

Notice the right column. Every benefit has a sign you can observe or count. That is what Samar was missing in the review.

---

## 3. The Four Numbers That Prove It

DORA groups delivery performance into four key metrics. Two measure speed and two measure stability. Recent DORA reports call the last one *failed deployment recovery time*; older material calls it *time to restore service*.

![Delivery performance, four numbers from DORA, shown as a black header. First row, the two speed metrics: deployment frequency, how often you release, in yellow, and lead time for changes, commit to production. Second row, the two stability metrics: change failure rate, deploys needing a fix, in yellow, and recovery time, back to healthy.](../images/ci-cd-benefits-of-cicd/1796033791480-429070764.png)

*Two numbers for speed and two for stability. Watch all four together.*

| Metric | Question it answers | Where the data comes from |
|---|---|---|
| Deployment frequency | How often do we release to production? | Successful runs of the deploy workflow |
| Lead time for changes | How long from commit to running in production? | Commit time and deploy time |
| Change failure rate | What share of deploys needed a rollback or hotfix? | Incidents and rollbacks linked to deploys |
| Recovery time | How long until a failed deploy is fixed? | Incident start and resolve times |

> **Note**
> 
> A failed pipeline run is not a change failure. If tests stop a bad pull request, the pipeline worked. Change failure rate only counts deployments that reached production and then needed a fix.

---

## 4. How the Benefits Feed Each Other

The benefits are not separate items on a list. Each one makes the next one easier, which is why teams that start with CI/CD often keep improving.

![A loop of benefits in two rows. First row: small changes, few commits per deploy, highlighted in yellow. Fast tests on every pull request. Bugs caught early while context is still fresh. Second row: easy rollback, one change to undo. Trusted deploys, no Friday fear, highlighted in yellow. Final outcome in black: deploy more often, which keeps changes small.](../images/ci-cd-benefits-of-cicd/1796033792693-480765402.png)

*The last box feeds back into the first. Frequent deploys keep each change small.*

Compare this with the manual world. A release with 40 commits that breaks checkout means checking 40 commits. A deploy with two commits that breaks checkout means checking two, and reverting one is usually enough.

---

## 5. Measuring the Benefits Yourself

You do not need a paid analytics tool to start. Samar used the GitHub CLI and a short Python script.

#### Count deployments

```bash
gh run list --workflow deploy.yml --branch main --created ">=2026-09-01" --limit 500 --json conclusion --jq 'map(select(.conclusion == "success")) | length'
```

*Counts successful runs of the deploy workflow on main since 1 September. `--json` picks fields and `--jq` filters them.*

```plaintext
52
```

That one number, 52 deployments in 13 weeks, was already a big change from two a month.

#### Lead time, failure rate and recovery time

Samar added a final step to the deploy workflow that appends one row per production deploy to a CSV in an internal bucket. Rows for failed deploys get the time the service was healthy again. Here is a two week sample.

```plaintext
sha,committed_at,deployed_at,failed,restored_at
a41c9e2,2026-11-02 11:20,2026-11-02 16:05,no,
7b03d18,2026-11-03 10:45,2026-11-04 12:10,no,
c92e5f0,2026-11-05 14:30,2026-11-05 17:40,yes,2026-11-05 18:02
e1d7a34,2026-11-06 09:15,2026-11-06 15:20,no,
5fa2b61,2026-11-09 12:00,2026-11-10 11:30,no,
0c8e4d9,2026-11-11 16:10,2026-11-12 10:05,no,
9d6b1f7,2026-11-12 11:40,2026-11-12 15:55,no,
3e7c0a5,2026-11-13 10:20,2026-11-13 14:45,no,
```

*deploys.csv: one row per production deploy.*

```python
import csv
import statistics
import sys
from datetime import datetime

FMT = "%Y-%m-%d %H:%M"


def hours(start, end):
    return (datetime.strptime(end, FMT) - datetime.strptime(start, FMT)).total_seconds() / 3600


def main(path, days):
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f))
    lead = [hours(r["committed_at"], r["deployed_at"]) for r in rows]
    failed = [r for r in rows if r["failed"] == "yes"]
    restore = [hours(r["deployed_at"], r["restored_at"]) for r in failed]
    print(f"Deployments:         {len(rows)} in {days} days ({len(rows) / days * 7:.1f} per week)")
    print(f"Median lead time:    {statistics.median(lead):.1f} hours")
    print(f"Change failure rate: {len(failed) / len(rows) * 100:.1f}% ({len(failed)} of {len(rows)})")
    if restore:
        print(f"Median restore time: {statistics.median(restore) * 60:.0f} minutes")


if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]))
```

*dora.py: reads the CSV and prints the four numbers. It uses only the standard library.*

```bash
python3 dora.py deploys.csv 14
```

Running it on the sample above prints exactly this:

```plaintext
Deployments:         8 in 14 days (4.0 per week)
Median lead time:    5.4 hours
Change failure rate: 12.5% (1 of 8)
Median restore time: 22 minutes
```

- **Median, not average:** one deploy that waited over a weekend would pull an average up. The median shows the typical case.
- **Lead time:** here it is commit to deploy. Some teams start the clock at the first commit on a branch; pick one rule and keep it.
- **Failed:** means a rollback or hotfix was needed in production, not a red pipeline run.

---

## 6. Benefits Beyond Speed

Not every benefit shows up in the four numbers, but each is real and easy to explain.

- **Cheaper bugs:** a bug found by a unit test on a pull request costs a few minutes. The same bug found by a customer costs support time, a hotfix and trust.
- **Faster onboarding:** a new developer can ship on day two because the pipeline knows the steps, not one senior engineer.
- **Compliance:** for a lending app that follows RBI digital lending rules, run logs that show who approved what and when make audits much easier.
- **Security:** tools like Dependabot, CodeQL or Trivy can run on each change, so known issues are flagged before merge.
- **Focus:** engineers spend time on the product instead of on release calls.

---

## 7. Samar's Quarterly Review, Done Properly

Samar went back, pulled the numbers for the quarter before the pipelines and the quarter after, and brought a single table to the next review.

| Metric | Before (Apr to Jun) | After (Sep to Nov) |
|---|---|---|
| Deployments | 6 in 13 weeks | 52 in 13 weeks |
| Median lead time | 9 days | 6 hours |
| Change failure rate | 33% (2 of 6) | 9.6% (5 of 52) |
| Median recovery time | 3.5 hours | 25 minutes |
| Engineer hours on releases | About 60 | About 8 |

1. **Pick the four metrics** and write down how each one is counted.
2. **Get a baseline** from old release notes, chat history and incident tickets.
3. **Collect new data** automatically from the deploy workflow, not by hand.
4. **Compare equal periods**, for example 13 weeks against 13 weeks.
5. **Translate to money**: about 52 engineer hours saved per quarter, plus fewer failed loan applications during incidents.
6. **Show speed and stability together**, so nobody thinks faster meant riskier.

> 💡 **What changed**
> 
> The pipelines had not changed between the two reviews. What changed was the evidence. With four numbers measured the same way before and after, the CFO could see that the team released almost nine times as often and recovered from failures in minutes. The ₹14,000 a month was approved, along with budget for a larger runner.

---

## 8. Common Myths

**✅ Pros**

- Reality: DORA research finds that speed and stability usually improve together.
- Reality: small teams benefit too; a two person team saves hours every week.
- Reality: the benefits can be measured with free tools like gh and a short script.
- Reality: benefits start with CI alone, before any automatic deployment.

**❌ Cons**

- Myth: releasing faster always means more production bugs.
- Myth: only large companies see real benefits from CI/CD.
- Myth: proving the benefits needs an expensive metrics platform.
- Myth: there is no benefit until deployment is fully automatic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Measuring only deployment frequency | More deploys may hide more failures | Track speed and stability together |
| Counting red pipeline runs as failures | Caught bugs look like problems | Count only production rollbacks and hotfixes |
| No baseline before the change | Nothing to compare against | Record current numbers before you start |
| Using averages | One outlier distorts the picture | Use the median for lead and recovery time |
| Using metrics to rank people | Teams game the numbers | Use them to improve the system, not to judge individuals |

---

## 10. Interview Questions on This Topic

Interviewers want to hear benefits you can measure, not a list of buzzwords.

| Question | What a strong answer includes |
|---|---|
| What are the benefits of CI/CD? | Speed, quality and safety, each tied to a metric |
| What are the DORA metrics? | Deployment frequency, lead time, change failure rate and recovery time |
| Does deploying more often make things less stable? | No, smaller changes fail less and are easier to roll back |
| How would you prove CI/CD was worth it? | Baseline, automatic data from the pipeline, equal periods, translate to money |
| Is a failed pipeline run a change failure? | No, it is the pipeline catching a problem before production |

#### A weak answer and a strong one

> CI/CD gives faster delivery, better quality and more automation, so the team is more productive.

> The benefits show up in four numbers: deployment frequency, lead time, change failure rate and recovery time. At my last team we went from 6 deploys a quarter to 52, lead time dropped from 9 days to 6 hours, and change failure rate fell from 33% to under 10%. I pulled deploy counts with gh and computed the rest from a CSV our deploy job wrote.

The strong answer names the metrics, gives before and after numbers and explains where the numbers came from.

---

## 11. Try This Today

Measure your own project in about 30 minutes, free on GitHub.

- **Pick a repo:** use any repository with a GitHub Actions workflow, your own or a public one you can read.
- **Count runs:** install the GitHub CLI, run `gh auth login`, then use `gh run list` with `--json conclusion,createdAt` to count successful runs for the last 30 days.
- **Build a CSV:** copy the sample `deploys.csv` above and add ten rows from your own history or a made up week.
- **Run the script:** save `dora.py` and run `python3 dora.py deploys.csv 14`.
- **Explain it:** write three sentences that a manager could understand about what the numbers say.

---

## 12. Key Takeaways

- CI/CD brings speed, quality and safety, and each benefit has a sign you can measure.
- DORA's four key metrics are deployment frequency, lead time for changes, change failure rate and recovery time.
- Track speed and stability together; good teams improve both.
- A red pipeline run is not a change failure; it is the pipeline catching a bug.
- Get a baseline first, then collect data automatically from the deploy workflow.
- Next up is **CI/CD Lifecycle**, which walks through every stage a change passes through, from commit to build, test, release and monitoring.
