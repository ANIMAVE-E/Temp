# What is SRE?

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-what-is-sre

Pari was a backend engineer at a quick commerce startup in Gurugram that handled about 1.5 lakh orders a day. In October the checkout service went down nine times, for a total of 3 hours and 40 minutes. Every outage meant lost orders, angry tweets and a long call where product blamed operations and operations blamed the Friday release.

The four person operations team was exhausted. Their pager fired about 600 times a month, and most alerts were noise, like CPU at 81% on a server that was perfectly fine. Product wanted three releases a day. Operations wanted a release freeze. Nobody could answer the simple question the CTO kept asking: *how reliable is reliable enough?* So the CTO asked Pari to start the company's first Site Reliability Engineering practice. Pari had read the term many times and had no idea where to begin.

![Map of this topic. A black header node, What is SRE, points to six parts. The core idea, engineers running operations. Where it came from, Google in 2003. SLIs, SLOs and nines, reliability as numbers. Measuring with Prometheus, a real SLI query. Error budgets, when to ship and when to fix. And interview questions, what they really ask.](../images/sre-what-is-sre/1796026709526-346539998.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SRE Actually Is

> 💡 **In one line**
> 
> Site Reliability Engineering (SRE) is a discipline that runs production systems using software engineering: reliability is set as a measurable target, tracked with data, and improved mainly through automation instead of manual effort.

Ben Treynor Sloss, who started the first SRE team at Google, describes SRE as what happens when you ask a software engineer to design an operations team. Instead of people logging into servers to fix the same problems again and again, engineers write code that makes those problems go away.

SRE is both a **job title** and a **set of practices**. Some companies hire dedicated SREs. Others ask every product team to use SRE practices like SLOs and blameless postmortems. Both count, as long as the practices are real and not just a new name on an old operations team.

---

## 2. Where SRE Came From

Google formed its first SRE team in 2003, when its services were growing faster than any operations team could keep up with by hand. Hiring more people to run more servers did not scale. Writing software to run the servers did.

In 2016 Google published the book *Site Reliability Engineering*, followed by *The Site Reliability Workbook* in 2018. Both are free to read online at sre.google. After that, the ideas spread quickly. Today SRE roles are common at product companies, banks, payment firms and cloud providers, including many teams in India.

| Year | What happened | Why it matters |
|---|---|---|
| 2003 | Google creates its first SRE team | Operations treated as a software problem |
| 2016 | Site Reliability Engineering book published | Practices like SLOs and error budgets go public |
| 2018 | The Site Reliability Workbook published | Hands on guidance for companies outside Google |
| Today | SRE roles at banks, startups and cloud companies | SLOs and on call practices are standard interview topics |

---

## 3. The Core Ideas of SRE

Every later topic in this course goes deep into one of these. Here is the short version.

- **SLI (service level indicator):** a number that shows how users experience the service, such as the share of checkout requests that succeed.
- **SLO (service level objective):** the target for that number, such as 99.9% of requests succeed over 30 days.
- **Error budget:** the failure the SLO allows. At 99.9%, 0.1% of requests may fail. The team spends this budget on releases and experiments.
- **Toil:** manual, repetitive work that grows with traffic and adds no lasting value, like restarting the same service by hand.
- **Automation:** the main way SRE removes toil, from scripts to self healing systems.
- **Blameless postmortems:** written reviews after incidents that look for broken systems and processes, not people to punish.

Google's SRE teams cap operational work at about 50% of an engineer's time. The rest goes to engineering that makes the service run better. If ops work keeps going over the cap, that is a signal the system needs fixing, not that the team needs more people.

![How an SRE team spends its time. A black node, SRE team time for one working week, splits into two parts. Ops work, at most half, covering on call, tickets and toil, in white. Engineering, at least half, covering automation and tooling, highlighted in yellow. Engineering leads to the result, less toil next month, also in yellow.](../images/sre-what-is-sre/1796026712237-862282851.png)

*The 50% cap keeps time for engineering, and that engineering shrinks the ops work over time.*

---

## 4. Reliability as Numbers: The Nines

People talk about reliability in "nines". Each extra nine cuts the allowed downtime by ten times, and usually costs far more to achieve. This short Python script shows the budget for a 30 day window.

```python
MINUTES = 30 * 24 * 60
for slo in (99.0, 99.5, 99.9, 99.95, 99.99):
    budget = MINUTES * (100 - slo) / 100
    print(f"{slo:>6}%  {budget:7.1f} minutes of downtime allowed per 30 days")
```

*A 30 day window has 43,200 minutes. The budget is the part the SLO does not cover.*

```plaintext
  99.0%    432.0 minutes of downtime allowed per 30 days
  99.5%    216.0 minutes of downtime allowed per 30 days
  99.9%     43.2 minutes of downtime allowed per 30 days
 99.95%     21.6 minutes of downtime allowed per 30 days
 99.99%      4.3 minutes of downtime allowed per 30 days
```

Pari's checkout service had 220 minutes of downtime in October. That is roughly 99.5%. Moving to 99.9% meant cutting downtime by about five times, a clear and honest goal instead of "never go down".

Many teams prefer counting requests over minutes. If checkout serves 12 million requests a month at a 99.9% SLO, the budget is 12,000 failed requests. A short full outage and a long slow trickle of errors both use the same budget.

> **Note**
> 
> 100% is the wrong target for almost every service. Users reach you over mobile networks and Wi Fi that fail far more often than 0.01% of the time, so they cannot tell 99.99% from 100%, and chasing it freezes all change.

---

## 5. Measuring an SLI with Prometheus

An SLO is useless without data. Most teams measure SLIs with Prometheus, which scrapes request counters from each service. This PromQL query gives the checkout availability over the last 30 days:

```plaintext
sum(rate(http_requests_total{job="checkout", code!~"5.."}[30d]))
/
sum(rate(http_requests_total{job="checkout"}[30d]))
```

*Good requests (anything that is not a 5xx) divided by all requests. Run it in the Prometheus UI or in Grafana Explore.*

In the Prometheus UI the result looks like this; your number will differ.

```plaintext
{}    0.99962
```

That is 99.962%, so over these 30 days checkout met a 99.9% SLO with some budget to spare. In production teams precompute shorter windows with recording rules, because a 30 day range query over raw data is expensive.

---

## 6. Error Budgets: Ending the Ship or Freeze Fight

The error budget is the most useful idea in SRE, because it turns an argument into a rule both sides agree on in advance.

![The error budget loop from top to bottom. Pick an SLI, good requests divided by all requests. Set an SLO, 99.9% over 30 days. Measure all the time with Prometheus and dashboards. A yellow decision asks whether budget is left. If yes, ship features and take reasonable risks. If no, fix reliability and pause risky releases. Both paths lead to a black node, review every week, which goes back to measuring.](../images/sre-what-is-sre/1796026711102-314553222.png)

*When budget is left, the team ships. When it is spent, reliability work comes first.*

SREs also alert on how fast the budget is burning, not on CPU or memory. This Prometheus rule pages someone when checkout fails at more than 14.4 times the allowed rate for an hour, which would use about 2% of a 30 day budget in that hour:

```yaml
groups:
  - name: checkout-slo
    rules:
      - record: job:slo_errors_per_request:ratio_rate1h
        expr: |
          sum(rate(http_requests_total{job="checkout",code=~"5.."}[1h]))
          /
          sum(rate(http_requests_total{job="checkout"}[1h]))
      - alert: CheckoutErrorBudgetBurn
        expr: job:slo_errors_per_request:ratio_rate1h > (14.4 * 0.001)
        for: 5m
        labels:
          severity: page
        annotations:
          summary: Checkout is burning its monthly error budget too fast
```

*0.001 is the error rate a 99.9% SLO allows. The 14.4 burn rate threshold comes from The Site Reliability Workbook.*

> 💡 **Why this cut the noise**
> 
> A CPU alert fires whenever a machine is busy, even if every user is happy. A burn rate alert fires only when users are actually failing fast enough to threaten the SLO. That one change is how SRE teams turn hundreds of pages into a handful that all matter.

---

## 7. Pari's First 90 Days

Pari did not try to copy Google. Pari started small, with one service and one number.

1. **Pick one critical journey:** checkout, because every failed request was a lost order.
2. **Define the SLI:** share of checkout API requests that return a non 5xx response in under 2 seconds.
3. **Agree the SLO with product:** 99.9% over a rolling 30 days, written in a one page document both heads signed.
4. **Write the error budget policy:** if the budget runs out, only reliability fixes ship until it recovers.
5. **Replace noisy alerts:** delete CPU and memory pages, add burn rate alerts like the one above.
6. **Run blameless postmortems:** every outage over 10 minutes gets a written review with owned action items.

By January the pager fired about 70 times a month instead of 600, and almost every page was real. Then a bad cache change burned the whole budget in two days. Under the old way that would have started a week of blame. This time the policy decided it: product paused features for six days, the team fixed the cache and added a canary release step, and the budget recovered. Nobody argued, because everyone had signed the rule in advance.

---

## 8. Common Myths

**✅ Pros**

- Reality: SRE is a set of practices; a team without SLOs and error budgets is not doing SRE.
- Reality: the goal is the right reliability for users, which is almost never 100%.
- Reality: SREs write code every week to automate away toil.
- Reality: a startup can begin with one SLO on one service in a single week.

**❌ Cons**

- Myth: SRE is just a new name for the operations team.
- Myth: SRE aims for 100% uptime on everything.
- Myth: SREs only watch dashboards and answer pages.
- Myth: SRE only works at Google sized companies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming ops to SRE and changing nothing | Same toil, same burnout, new job titles | Start with SLOs, toil limits and postmortems |
| Setting SLOs on CPU or server uptime | Targets look green while users see errors | Measure what users feel: success rate and latency |
| Choosing 99.99% because it sounds good | Releases freeze and the budget is always empty | Start near current performance and tighten later |
| No error budget policy | SLO misses change nothing | Agree in writing what happens when the budget is spent |
| Rolling out SRE across every team at once | Shallow adoption and confusion | Prove it on one critical service, then expand |

---

## 10. Interview Questions on This Topic

"What is SRE?" is a common opener for SRE and senior DevOps roles. Interviewers listen for numbers and trade offs.

| Question | What a strong answer includes |
|---|---|
| What is SRE? | Software engineering applied to operations, started at Google, reliability as a measured target |
| SLI vs SLO vs SLA? | Indicator is the measurement, objective is the internal target, agreement is the contract with penalties |
| What is an error budget? | 1 minus the SLO, spent on change, with a policy when it runs out |
| What is toil? | Manual, repetitive, automatable work that scales with load, capped at about 50% |
| Why not aim for 100%? | Users cannot notice it, cost rises sharply, and it stops all change |

#### A weak answer and a strong one

> SRE is about keeping systems up all the time. SREs monitor servers and fix problems when they go down.

> SRE treats operations as a software problem. It started at Google in 2003. You define SLIs that reflect what users feel, set an SLO like 99.9% over 30 days, and the gap to 100% becomes an error budget that tells you when to ship and when to fix. SREs cap toil at about half their time and automate the rest. In my last team, replacing CPU alerts with burn rate alerts cut our pages from 600 to 70 a month.

The strong answer explains the mechanism, uses real numbers, and ends with a result. That is the difference between knowing the words and having done the work.

---

## 11. Try This Today

Set an SLO for something you run, even a hobby project, in under an hour and for free.

- **Read:** the free chapter "Service Level Objectives" of the SRE book at sre.google.
- **Measure:** use a free uptime checker such as UptimeRobot on a personal site, or run Prometheus locally with Docker using `docker run -p 9090:9090 prom/prometheus`.
- **Calculate:** run the Python script from section 4 and pick an SLO that matches your current performance.
- **Write it down:** one line SLI, one line SLO, and one line about what you will do when the budget runs out.

---

## 12. Key Takeaways

- SRE runs production with software engineering: measure reliability, then improve it mostly through automation.
- It began at Google in 2003 and is now standard across product companies, banks and cloud providers.
- SLIs measure what users feel, SLOs set the target, and the error budget is the allowed failure.
- Each extra nine costs far more; 100% is the wrong goal for almost every service.
- Burn rate alerts and a toil cap of about 50% keep on call sane and engineering time protected.
- Next up is **SRE vs DevOps**, which explains how the two relate, where they overlap and why people say SRE implements DevOps.
