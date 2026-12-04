# Performance Optimizations

*Behavioural Interview › Innovation & Initiative*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/performance-optimizations

Komal had three years of backend experience at an edtech company in Noida that ran national mock tests for engineering aspirants. On result day around 2 lakh students opened the results page within the same hour. The page showed each student's score, section wise analysis and all India rank. On the March result day it took 4.8 seconds at p95, the database CPU sat at 92 percent, and support got more than 600 tickets saying *"result not loading"*. The infra team's plan was to move to a bigger database instance costing an extra ₹85,000 a month.

Komal asked for one week before that upgrade. Using traces and the slow query log, Komal found the real cause in two days, fixed it in three, and the next result day the same page loaded in 380 milliseconds. The upgrade was cancelled.

A year later, in an interview at a fintech company, Komal was asked about a performance problem and said: *"I optimised our results API using caching and indexes and made it ten times faster."* The interviewer asked one question, *"How did you know where the time was going?"*, and Komal could not explain it clearly. This topic is about telling a performance story the way the work really happened: diagnosis first, then the fix, then the proof.

![Map of this topic. In the centre is performance optimizations. Around it are six parts: what the story is, diagnose, fix, prove. Why they ask, depth and data driven thinking. Diagnosis first, where the time really goes. Choosing the fix and its trade offs. Numbers that count, p95, cost and user impact. And Komal's results page, from 4.8 seconds to 380 milliseconds.](../images/performance-optimizations/1796017086004-949311556.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Performance Story Is

> 💡 **In one line**
> 
> A performance optimization story shows how you found the real cause of something slow or expensive using evidence, chose a fix with clear trade offs, and proved the improvement with the same numbers before and after.

Notice the order. Most candidates lead with the fix because the fix feels like the clever part. Interviewers care more about the diagnosis, because anyone can add a cache once they are told where the problem is. Finding where the problem is, under pressure, is the skill they are hiring for.

The problem does not have to be a huge outage. A slow page, a batch job that runs for six hours, an Android app that takes 5 seconds to start, a cloud bill that doubled, or a test suite that takes 40 minutes all count, as long as it mattered to someone.

---

## 2. Why Interviewers Ask About It

A performance story is a technical story told in a behavioral round. It lets the interviewer check depth, judgement and ownership in one answer.

| Company | Public signal this maps to | What they listen for |
|---|---|---|
| Amazon | Leadership Principles such as Dive Deep, Insist on the Highest Standards and Frugality | You went to the data yourself and avoided spending money on a guess |
| Google | General cognitive ability and role related knowledge | Structured problem solving and real understanding of the system |
| Meta | Driving results | Measurable impact on users or infrastructure |
| Indian product companies | Ownership at scale | You handled real traffic, not just a toy project |

Common ways the question is phrased:

- "Tell me about a time you improved the performance of a system."
- "Describe the hardest bug or slowdown you have debugged."
- "Tell me about a time you used data to find the root cause of a problem."
- "Have you ever reduced cost or latency significantly? Walk me through it."

---

## 3. The Shape of a Strong Performance Story

Real performance work follows a loop. A strong answer walks through it in order, and spends the most time on the steps highlighted in yellow.

![Performance story in two rows. Top row from left to right: the symptom, when users or alerts complain, then the baseline, measuring p95, load and cost today, then locate, using traces, profiles and query plans, highlighted in yellow. Bottom row: fix the biggest cause with one change at a time, then verify with the same metric under the same load, highlighted in yellow, and finally guard it with an alert or test so it stays fast, shown in black.](../images/performance-optimizations/1796017086902-80491790.png)

*Six steps from a complaint to a lasting fix. Locating the cause and verifying the result carry most of the score.*

The last step is often missing. If your fix can quietly regress next month, it is a patch. If you added an alert, a load test or a query check in code review, it is an engineering improvement.

---

## 4. Diagnosis Is the Story

Komal's real investigation took two days and went like this. The request traces showed that 4.1 of the 4.8 seconds were spent in the database. The slow query log showed one query running about 90 times per request, once for each question in the test, to fetch section wise marks. That is the classic N plus 1 pattern. On top of that, the rank query sorted all 2 lakh results on every request because there was no index on test id and score.

Be ready to name the tools and what each one told you. Interviewers can tell quickly whether you used them or read about them.

| Symptom | Tool you might have used | What it can reveal |
|---|---|---|
| Slow API | APM traces, request timing logs | Which step of the request takes the time |
| Database under load | Slow query log, EXPLAIN plan | Full table scans, missing indexes, repeated queries |
| High CPU in the app | Profiler or flame graph | The hot function or a bad algorithm |
| Memory growing | Heap dump | Objects that are never released |
| Slow web page | Browser DevTools performance tab | Large bundles, blocking scripts, layout work |

> **Note**
> 
> Say what you ruled out too. Komal checked the network and the app servers first and found both under 20 percent load, which is why the database became the suspect. Ruling things out shows method, not luck.

---

## 5. Choosing the Fix and Its Trade Offs

Once you know where the time goes, the fix usually falls into one of three families. Each has a cost, and naming it shows judgement.

![Decision flow for choosing a fix. Start with where does the time go, then ask what the trace showed. If it is the database, fix the query or index by rewriting, batching or adding an index, highlighted in yellow. If it is app code, change the algorithm or make fewer calls so each request does less work. If the same work is repeated, cache or precompute and accept some staleness. All three paths end with measuring again on p95, CPU and cost.](../images/performance-optimizations/1796017087560-163109398.png)

*The trace decides the fix. Whichever path you take, you measure again with the same numbers.*

| Fix | What it costs you |
|---|---|
| Add an index | Slower writes and more storage |
| Batch queries | More complex code, bigger single queries |
| Cache results | Stale data and cache invalidation bugs |
| Precompute in a background job | Data is a few minutes old, one more job to monitor |
| Bigger hardware | Monthly money, and the real problem stays |

Komal did three things in order of impact. First, replaced the 90 queries with one batched query. Second, added a compound index on test id and score. Third, moved rank calculation to a background job that ran every two minutes during result day, after agreeing with the product manager that a rank up to two minutes old was acceptable. That last conversation is a strong detail, because it shows Komal treated staleness as a product decision, not a purely technical one.

---

## 6. Numbers That Count

Performance stories live or die on numbers. Use the right ones and quote both sides.

| Weak way to say it | Strong way to say it |
|---|---|
| "It became much faster." | "p95 went from 4.8 seconds to 380 milliseconds at the same traffic." |
| "We reduced load." | "Database CPU dropped from 92 percent to 35 percent at peak." |
| "Users were happier." | "Result day tickets fell from over 600 to about 40." |
| "We saved money." | "We cancelled an upgrade worth ₹85,000 a month." |

Prefer p95 or p99 over averages, because averages hide the slow requests users actually feel. Always tie at least one number to a user or business outcome.

---

## 7. The Same Question, Two Answers

The question: *"Tell me about a time you improved the performance of a system."*

#### Komal's first answer

> In my company our results API was slow, so I optimised it using caching and indexes. After my changes it became ten times faster and the users were very happy. I am very passionate about performance.

There is a fix but no diagnosis. "Ten times faster" has no baseline, no load and no percentile. The interviewer's first follow up, how did you know where the time went, has no answer inside the story.

#### The answer Komal gave six months later

> On our March result day, 2 lakh students hit the results page in an hour and p95 was 4.8 seconds, with database CPU at 92 percent. The plan was an ₹85,000 a month database upgrade, and I asked for a week to find the cause first. Traces showed 4.1 seconds in the database. The slow query log showed one query running 90 times per request, one per question, and the rank query sorting all results without an index. I batched those 90 queries into one, added a compound index on test id and score, and agreed with our product manager that ranks could be two minutes old so we could precompute them. I load tested it at twice the March traffic. On the next result day p95 was 380 milliseconds, CPU peaked at 35 percent, tickets fell from 600 to about 40, and we cancelled the upgrade. I also added an alert on p95 for that endpoint.

> 💡 **Why the second answer wins**
> 
> It shows the method, not just the outcome. Evidence led to the cause, the cause led to the fix, the trade off was agreed with the product owner, and the same metrics prove the result. An interviewer can dig into any step and find a real answer waiting.

---

## 8. Follow Up Questions to Expect

| Follow up | What they are really checking |
|---|---|
| "How did you know where the time was going?" | Whether you diagnosed or guessed |
| "What else did you consider?" | Whether you compared options and costs |
| "What was the downside of your fix?" | Honest view of trade offs such as staleness or write cost |
| "How did you test it before result day?" | Safe rollout and load testing |
| "What would happen at ten times the traffic?" | Whether you understand the limits of your fix |
| "How do you make sure it does not regress?" | Long term ownership |

For the ten times question Komal had a true answer ready: the precompute job would hold, but the single database would become the next limit, so read replicas would be the next step.

---

## 9. Myth vs Reality

**✅ Pros**

- Reality: the diagnosis is the most impressive part of the story, not the fix.
- Reality: a 30 percent gain with clear evidence beats an unexplained 10x claim.
- Reality: frontend, mobile, batch jobs and cloud cost are all valid performance stories.
- Reality: saying what you ruled out and what the fix cost makes the story more believable.

**❌ Cons**

- Myth: just say you added caching, interviewers love caching.
- Myth: only huge speedups are worth talking about.
- Myth: performance stories must be about backend latency.
- Myth: admitting trade offs makes the fix sound weaker.

---

## 10. What Komal Changed

After that rejection Komal rebuilt the story over two weekends.

1. **Rewrote it in the order of the work:** symptom, baseline, investigation, fix, verification, guard.
2. **Recovered the real numbers** from the old monitoring dashboard and the support ticket export instead of saying "ten times".
3. **Added the tools and the ruled out suspects,** so the diagnosis sounded like a method, not a lucky guess.
4. **Named one trade off and who agreed to it,** the two minute old rank, which turned a technical story into a judgement story.

Six months later Komal interviewed at a payments company in Bengaluru. The interviewer spent almost 20 minutes on this one story, asking about the EXPLAIN plan and what would break next. Komal had an answer for each. The offer came through, and the feedback said *"very structured debugging, backs every claim with data"*.

---

## 11. Try This Today

Take 15 minutes and build your own performance story skeleton.

- **Pick one slow thing you fixed:** an API, page, job, query, build or bill.
- **Write the baseline:** the number before, under what load, and who felt it.
- **Write the diagnosis in three lines:** the tool you used, what it showed and what you ruled out.
- **Write the trade off and the after number:** what the fix cost, who agreed and the same metric after.

If you cannot remember the numbers, look for old dashboards, pull request descriptions or incident notes. A slightly rough real number beats a polished made up one.

---

## 12. Key Takeaways

- A performance story is diagnose, fix, prove, in that order.
- Spend the most time on how you found the cause, including the tools and what you ruled out.
- Name the trade off of your fix and who agreed to it.
- Quote p95 or p99, load and a user or cost outcome, before and after.
- End with how you stopped it from regressing.
- Next up is **Automation Projects**, which shows how to tell the story of replacing repeated manual work with something that runs on its own.

