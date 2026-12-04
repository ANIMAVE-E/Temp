# Adding Metrics

*Behavioural Interview › Story Building Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/adding-metrics

Pooja had four years as a backend engineer at a food delivery company in Hyderabad. The best piece of work on Pooja's resume was a rewrite of the restaurant search service. In a behavioral round at a fintech product company in Bengaluru, the interviewer asked about a project Pooja was proud of, and Pooja described the rewrite with real energy: the new caching layer, the cleaner queries, how much happier everyone was.

Then came the follow up. *"How much faster did search get?"* Pooja paused. "A lot faster. Users noticed." The interviewer tried once more: *"Roughly how many searches a day, and what was the latency before?"* Pooja did not know. The feedback a week later said: *"Good technical depth, impact unclear."*

The painful part was that the numbers existed. They were sitting in a Grafana dashboard Pooja had looked at every day for six months. This topic is about getting those numbers into your stories, choosing the kind of metric that matters to the person listening, and saying it in a way that sticks.

![Map of this topic. A black header node reads Adding Metrics and points to six parts. Why numbers matter, proof not adjectives. Four metric families, latency, cost, revenue and retention. The impact chain, from code to business. Finding lost numbers, in dashboards, tickets and bills. Saying it well, with a baseline, an after value and a timeframe. And Pooja's retry, what changed.](../images/adding-metrics/1796016998979-423469572.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Metric Does in a Story

> 💡 **In one line**
> 
> A metric is the single number in your story that proves the result happened, so the interviewer can judge the size of your impact instead of taking your word for it.

Words like *faster*, *better*, *huge* and *smooth* are opinions. Every candidate uses them. A number is evidence. "Search latency dropped from 1.8 seconds to 420 milliseconds for 2.3 million daily searches" cannot be said by someone who was not close to the work.

Metrics do three jobs in a behavioral answer:

- **They show scale:** fixing a bug for 40 internal users and fixing it for 4 lakh customers are different stories.
- **They show you measure:** engineers who check results before and after are trusted with bigger problems.
- **They make notes easy:** interviewers write feedback after the call, and a number is the easiest thing to write down and defend in a debrief.

> **Note**
> 
> Amazon lists Deliver Results and Dive Deep among its 16 Leadership Principles. Interviewers at companies like this often follow a story with "How did you measure that?" so a story without a number usually loses points on those principles.

---

## 2. The Four Metric Families Interviewers Respond To

Almost every useful engineering number falls into one of four families. Each family speaks to a different listener.

| Family | Typical numbers | Who cares most |
|---|---|---|
| Latency and reliability | p95 or p99 latency, error rate, uptime, incidents per month, time to recover | Senior engineers, tech leads, SRE minded interviewers |
| Cost | Cloud bill in rupees or dollars, machines removed, engineer hours saved | Hiring managers, directors, anyone who owns a budget |
| Revenue and conversion | Orders, payments completed, checkout success rate, sign ups | Product minded managers, bar raisers, founders |
| Retention and engagement | Repeat users, churn, daily active users, support tickets, onboarding time | Product managers, managers who care about users and teams |

You do not need all four in one story. You need the one that best matches what your work actually changed, and ideally one step further towards the business.

#### The impact chain

A strong metric line often walks up a short chain: what you changed, the technical number it moved, the user number that followed and, where you can honestly claim it, the business number.

![The impact chain in two rows. First row: your change, added a cache layer, leads to the technical metric, p95 latency from 1.8 seconds to 420 milliseconds, which leads to the user metric, slow search tickets down 80 percent, highlighted in yellow. Second row: the business metric, search to order conversion up 3 percent, highlighted in yellow, leads to the story impact in black, the interviewer sees the value.](../images/adding-metrics/1796016999886-460477204.png)

*Each step up the chain makes the number mean more to a wider set of listeners.*

Stopping at the technical number is fine for a peer engineer. Climbing one or two steps is what makes a hiring manager lean forward. Only climb as far as your data honestly goes.

---

## 3. Latency and Reliability Numbers

These are the most natural metrics for backend, platform and infrastructure work. The mistake is quoting them without context.

| Weak | Strong |
|---|---|
| "API became fast" | "p95 latency of the order API went from 900 ms to 180 ms" |
| "We fixed the outages" | "Incidents on the payments path went from 6 a month to 1 over the next quarter" |
| "Average response time improved" | "p99 dropped from 4 s to 800 ms, which is what the slowest 1% of users actually felt" |
| "Recovery became quicker" | "Mean time to recover went from about 2 hours to 20 minutes after the runbook and alerts" |

Prefer percentiles to averages when you have them. Experienced interviewers know averages hide the bad tail, and quoting p95 or p99 quietly shows you know it too.

---

## 4. Cost Numbers

Cost is the family most engineers forget, and it is the one managers remember. Every company watches its cloud bill and its people hours.

- **Infrastructure:** "Moved the image pipeline to spot instances and cut that part of the AWS bill from about ₹6 lakh to ₹2.5 lakh a month."
- **People time:** "Automated the weekly reconciliation script, which saved the finance ops team around 10 hours a week."
- **Avoided cost:** "Tuning the database indexes meant we did not need the bigger instance the team had planned to buy."

If you are not sure of exact rupees, say the order of magnitude and how you know it: "roughly 40% of that service's monthly bill, based on the cost explorer view I checked before and after."

---

## 5. Revenue, Conversion and Retention Numbers

These are the most powerful numbers and the easiest to overclaim. A checkout fix rarely changes revenue on its own, and a smart interviewer will ask how you separated your change from everything else that shipped that month.

| Metric | Honest way to claim it | Follow up you should expect |
|---|---|---|
| Conversion | "Payment success went from 91% to 96% in the two weeks after the retry fix" | "How do you know it was your change?" |
| Revenue | "That recovered roughly ₹18 lakh a month in failed payments, by the finance team's estimate" | "Who calculated that?" |
| Retention | "Day 7 retention for new users in the A/B test went from 22% to 26%" | "How long did the test run?" |
| Support load | "Tickets tagged as login issues fell from 300 a week to 70" | "Did anything else change that week?" |

If an experiment backed your number, say so. If several teams contributed, say what share was yours. Honesty here earns more trust than a bigger number.

---

## 6. Finding Numbers You Never Wrote Down

Most engineers did not record their impact at the time. That is normal. The numbers usually still exist somewhere, and a short search brings them back.

![Decision flow for getting a number into a story. Start: do you have the exact number? If yes, say it plainly with before and after values. If no, ask whether you can find it in dashboards or tickets; if yes, say it plainly. If not, ask whether you can estimate it with a clear method; if yes, say roughly and show the method. If not, use a proxy such as tickets, hours or steps removed.](../images/adding-metrics/1796017000527-225452438.png)

*There is almost always some honest number you can use. Exact is best, a clear estimate is fine, a proxy beats nothing.*

Places to dig, in the order that usually works fastest:

1. **Monitoring dashboards.** Grafana, Datadog, New Relic or CloudWatch often keep months of history. Look at the week before and after your release.
2. **Tickets and incident notes.** Jira, the incident channel and post mortems carry counts, dates and timings.
3. **Pull requests and release notes.** Your own PR description may already contain a benchmark.
4. **Cloud billing.** Cost explorer views by service show before and after spend.
5. **Old Slack threads and demo slides.** Managers often share numbers in launch messages.
6. **A quick message to a former teammate.** Ask for a rough figure, never for confidential data.

> **Note**
> 
> Do not share confidential figures such as exact company revenue. Percentages, ranges and per service numbers are usually safe and still convincing.

---

## 7. The Same Question, Two Answers

The question Pooja was asked: *"Tell me about a project you are proud of."*

#### Pooja's first answer

> I rewrote our restaurant search service. The old one was slow and hard to maintain, so I added a caching layer and cleaned up the queries. After the rewrite it was much faster and the team was really happy. Users also noticed the difference.

#### The answer Pooja gave three months later

> In early 2025 our restaurant search handled about 2.3 million searches a day, and p95 latency had crept up to 1.8 seconds at dinner time. Support was getting around 140 tickets a week about search being slow. I proposed a Redis cache keyed by area and cuisine, rewrote the two heaviest queries and added a load test to our pipeline. I owned the design and the rollout, and a teammate handled the cache invalidation for menu updates. After a two week staged rollout, p95 came down to 420 ms, slow search tickets dropped to about 25 a week, and the product team saw search to order conversion go up by around 3% that quarter, though a menu redesign shipped in the same period, so I only claim part of that.

The second answer has a baseline, an after value, a scale, a timeframe and a clear line between Pooja's work and the teammate's. It even admits a confounding change, which makes the rest of the numbers more believable.

> 💡 **Why the second answer wins**
> 
> Each number opens a door for a good follow up: why Redis, why area and cuisine as the key, how the staged rollout worked. And the honest caveat on conversion tells the interviewer this candidate does not inflate, so every other number gets taken at face value.

---

## 8. Saying a Number So It Lands

A number said badly is almost as weak as no number. Use this simple shape: **metric, before, after, scale, timeframe, your share**.

| Part | Example | Why it matters |
|---|---|---|
| Metric | p95 search latency | Names exactly what moved |
| Before and after | 1.8 s to 420 ms | A percent alone hides the starting point |
| Scale | 2.3 million searches a day | Shows how many people felt it |
| Timeframe | over a two week rollout | Shows it was measured, not guessed |
| Your share | I owned design and rollout | Separates your work from the team's |

Keep it to one or two headline numbers per story. Five numbers in thirty seconds sounds like a report, and the interviewer will remember none of them. Save the rest for follow ups.

---

## 9. Do vs Avoid

**✅ Pros**

- Do: give a before and after, not just a percentage.
- Do: pick the metric family that matches the listener and your actual change.
- Do: say "roughly" and explain your method when you estimate.
- Do: name your share when several people worked on it.
- Do: use proxy metrics like tickets or hours when hard numbers are missing.

**❌ Cons**

- Avoid: "improved performance by 300%" with no baseline or context.
- Avoid: claiming company revenue growth for a single feature.
- Avoid: making up precise numbers you cannot explain under follow up.
- Avoid: stacking five numbers into one sentence.
- Avoid: averages when the real problem was the slow tail.

---

## 10. How Pooja's Next Interview Went

After the rejection, Pooja spent one Saturday on a single task: going back through six months of dashboards, Jira tickets and the cost explorer. Pooja wrote one line of metrics under each of seven stories on a single sheet. Two stories had no clean number, so Pooja used proxies: hours saved per week and steps removed from a deployment checklist.

Three months later, in a behavioral round at a large e-commerce company, the search story came up again. This time the interviewer asked three follow ups, all about the cache key choice and the rollout, and none about whether the impact was real. The recruiter's feedback called out "clear, measured impact", and Pooja got the offer with a 35% hike.

---

## 11. Try This Today

This takes about 20 minutes and is worth more than reading another article.

- **Pick your best project:** the one you would describe if asked what you are proud of.
- **Write one metric line:** metric, before, after, scale, timeframe, your share.
- **Find the evidence:** open the dashboard, ticket or bill that backs it up, and note where it lives.
- **Climb one step:** turn the technical number into a user or cost number if you honestly can.
- **Test it:** ask yourself "How do you know it was your change?" and answer out loud.

---

## 12. Key Takeaways

- A metric turns your claim into evidence and shows you measure your own work.
- Most useful numbers belong to four families: latency and reliability, cost, revenue and conversion, retention and engagement.
- Climb the impact chain from technical to user to business numbers, but only as far as your data honestly goes.
- Lost numbers usually live in dashboards, tickets, PRs and billing; estimates and proxies are fine when explained.
- Say each number with a baseline, an after value, a scale, a timeframe and your share.
- Next up is **Technical vs Non-Technical Stories**, which shows when to reach for a system design story and when a people or process story serves you better.

