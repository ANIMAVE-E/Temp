# Metrics Cheat Sheet

*Behavioural Interview › Behavioral Cheat Sheets*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/metrics-cheat-sheet

Om had four years as a full stack engineer at an edtech company in Noida, on the app that about 2 million students used to watch recorded classes. Om had fixed slow video starts, cut the AWS bill and onboarded three juniors. In a behavioral round at a quick commerce company in Gurugram, Om described all of it well, and the interviewer kept asking the same thing: *"How much faster?"*, *"How much did it save?"*, *"How many users?"*

Om did not know. The honest answer was "a lot" every time. The feedback after the loop said the work sounded real but the impact was *"hard to judge"*. The rejection stung more because Om knew the numbers existed somewhere, in Grafana, in Jira, in the monthly AWS invoice. They had simply never been collected.

This topic is the sheet Om built afterwards: a short reference of metric types, where to find each one and how to say it in a single line, so that every story ends on a number the interviewer can write down.

![Map of this topic. At the top is the black header node, Metrics Cheat Sheet. Below it, inside a dashed box, are six parts. Top row: eight metric families, scale, speed, cost and more. Where numbers hide, dashboards, tickets and bills. Metric by story type, which number fits which story. Bottom row: before, after, delta, the shape of a good number. Honest estimates, when you lack exact data. And Om's second loop, knowing the numbers.](../images/metrics-cheat-sheet/1796017539993-676721886.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Metrics Cheat Sheet Is

> 💡 **In one line**
> 
> A metrics cheat sheet is a one page list of the measurable things your work changed, grouped by type, with the real number and its source next to each, ready to drop into the result of any story.

It is not a list of buzzwords like "improved efficiency". Every line has a unit you can count: seconds, rupees, users, tickets, hours, percent. If a line has no unit, it does not belong on the sheet.

Interviewers write notes while you talk. A number is the easiest thing for them to copy into those notes, and it is often what the hiring committee remembers about your story later.

---

## 2. What a Number Tells the Interviewer

A number is not there to impress. It answers three silent questions the interviewer has about every story.

| Silent question | What a number proves | Example line |
|---|---|---|
| Was this real? | You were close enough to the work to know the details | "Refund failures went from 1.8 percent to 0.3 percent" |
| Was it big or small? | The scope, so they can level you correctly | "Across 2 million students in 14 states" |
| Did you check the result? | You measure your work instead of assuming | "We watched it for two weeks before calling it done" |

Amazon's Deliver Results and Dive Deep principles both ask for exactly this kind of evidence, and most product companies score the result part of an answer the same way, whatever they call it.

---

## 3. The Eight Metric Families

Almost any engineering story can be measured with one of these eight families. Keep this table as the first page of your sheet.

| Family | Common metrics | One line example |
|---|---|---|
| Scale | Users, requests per second, records, regions | "The service handled 3,000 requests per second at exam time" |
| Speed | p95 latency, page load, build time, query time | "Video start time fell from 6 seconds to 2" |
| Reliability | Uptime, error rate, incidents per month, time to recover | "Incidents dropped from 5 a month to 1" |
| Cost | Rupees per month, servers, licence spend | "We saved about ₹2.4 lakh a month on AWS" |
| Quality | Bugs escaped to production, crash rate, test coverage | "Crash free sessions rose from 97.1 to 99.4 percent" |
| Delivery | Release frequency, lead time, deadlines met | "We went from one release a fortnight to three a week" |
| People | People mentored, onboarding days, team size | "New joiners shipped their first change in 4 days instead of 15" |
| Business | Conversion, retention, revenue, support tickets | "Payment related support tickets fell by 40 percent" |

> **Note**
> 
> p95 latency means 95 percent of requests finish within that time. Interviewers at product companies often prefer it to an average, because averages hide the slow requests users actually notice.

---

## 4. Where Your Numbers Hide

Most engineers have the numbers. They just never wrote them down. Each family has a usual hiding place.

| Family | Where to look |
|---|---|
| Speed and reliability | Grafana, Datadog or New Relic dashboards, incident reports, on call notes |
| Scale | Analytics tools, database row counts, load test reports |
| Cost | The monthly cloud bill, finance emails, cost dashboards |
| Quality | Bug tracker filters, Firebase Crashlytics, Play Console vitals, test reports |
| Delivery | Release notes, git tags, sprint reports in Jira |
| People and business | Onboarding docs, review notes, product team updates, support ticket exports |

Om collected most of the sheet in one evening, in this order:

1. **Listed every project** from the last four years, eleven in total.
2. **Wrote the family** each project most likely moved, such as speed for the video start fix.
3. **Opened the source** for that family and searched by the project's month.
4. **Copied the before and after** numbers with the date and source next to them.
5. **Messaged two old teammates** for the numbers Om could no longer access.

---

## 5. The Before, After, Delta Shape

A lone number is weak. "Checkout takes 1.1 seconds" means nothing without knowing where it started. The strongest metric lines follow one shape.

![The before, after, delta shape in two rows. Top row: before, checkout took 4.2 seconds. Your change, cached the price call. After, 1.1 seconds at p95. Bottom row: the delta, 74 percent faster, shown in yellow, leading to the so what, drop offs fell by 9 percent, shown in black as the outcome.](../images/metrics-cheat-sheet/1796017540638-603766065.png)

*Before, your change, after, the delta, and then the reason anyone cared.*

> 💡 **The so what test**
> 
> After every metric, ask "so what?" once. Faster checkout is a technical result. Fewer users dropping off at checkout is the reason the company cared. The best answers end on the so what, because that is the line a hiring manager repeats in the debrief.

You do not always need all five parts out loud. But you should know all five, because the follow up will ask for whichever one you left out.

---

## 6. When You Do Not Have Exact Numbers

Sometimes the dashboard is gone or the project was never measured. You can still be specific without inventing anything.

| Situation | Weak way to say it | Honest and specific way |
|---|---|---|
| No dashboard access now | "It improved a lot" | "Roughly 30 to 40 percent faster, from the load tests I ran then" |
| Never measured | "Users loved it" | "Support stopped forwarding that complaint, it used to come about 10 times a week" |
| Team result | "We increased revenue" | "My part was the retry logic, which recovered about 2,000 failed payments a month" |
| Too small to measure | "It made things better" | "It removed a manual step that took the on call engineer about 20 minutes a day" |

Two rules keep estimates safe. Say "about" or give a range when you are not sure. And never claim a number you could not explain if the interviewer asked how it was measured.

---

## 7. Matching the Metric to the Story

Picking the wrong family makes a good story sound small. A mentoring story told with a cost number feels odd. A quick way to choose:

![Decision flow for choosing a metric. Start with your story in black. First question in grey: did users feel the change? If yes, use speed, reliability or business metrics such as latency, uptime and conversion. If no, ask: did the team feel it? If yes, use delivery, quality or people metrics such as release time, bugs and onboarding. If no, use cost or scale metrics such as rupees, servers and records. The three answers are yellow.](../images/metrics-cheat-sheet/1796017541222-266129428.png)

*Start from who felt the change. That usually points to the right family.*

Most strong stories have one main metric and one supporting metric. Om's video start story led with speed, 6 seconds down to 2, and supported it with business, a 12 percent rise in classes completed.

---

## 8. Weak and Strong Answers to the Same Question

The question Om was asked in Gurugram: *"Tell me about a technical improvement you are proud of."*

#### Om's first answer

> Our videos used to load slowly, which was a big problem for students. I looked into it and optimised the player and the CDN setup, and after that videos started much faster. Students were happier and the product team was very pleased with the improvement.

Every claim is a feeling. Slowly, much faster, happier, very pleased. The interviewer cannot tell if this was a 10 percent tweak or a rewrite.

#### Om's answer three months later

> In January last year, video start time on our Android app was about 6 seconds at p95, and students on 4G in smaller towns were leaving before the class began. I found that we fetched the full video manifest and three tracking calls before playing a single frame. I moved the tracking calls after playback starts and switched to a smaller first segment. p95 start time fell to 2 seconds within two releases. Over the next month, classes completed per student rose about 12 percent, and the product team used that number in the quarterly review.

The strong answer has a before, a change Om personally made, an after and a so what. Each number also opens a good follow up, which is exactly what you want.

| Likely follow up | What Om was ready to say |
|---|---|
| "How did you measure start time?" | Player events in our analytics tool, p95 over 7 days |
| "Was the 12 percent only from your change?" | Mostly, but a content push also ran that month, so I say about |
| "Why p95 and not average?" | The average was 2.5 seconds and hid the slow 4G users |

---

## 9. Myths and Reality

**✅ Pros**

- Reality: a small honest number beats a big vague claim every time.
- Reality: freshers can use project numbers like test cases, users of a college app or hours saved.
- Reality: one or two numbers per story is enough, more becomes a list.
- Reality: saying "about" with a clear source is fully acceptable.

**❌ Cons**

- Myth: only huge numbers like crores or millions are worth saying.
- Myth: metrics are only for senior engineers with big projects.
- Myth: the more numbers in an answer, the stronger it sounds.
- Myth: a number must be exact to the decimal or it should be left out.

---

## 10. Om's Second Loop

Om's finished sheet fit on one page: eleven projects, each with a family, a before, an after, a so what and the source in brackets. Om read it once on the morning of each interview.

Four months after the first rejection, Om interviewed at a travel booking company in Bengaluru. The behavioral round asked about an improvement, a cost decision and helping a teammate. Om used the video story with speed and completion numbers, the AWS story with ₹2.4 lakh a month saved, and the onboarding story with first change time cut from 15 days to 4. When the interviewer asked how the AWS saving was measured, Om named the bill and the two months compared.

The offer came a week later. The recruiter shared one line of the feedback: *"Knew the impact of the work in detail."* The projects were the same ones as before. Only the numbers were new.

---

## 11. Try This Today

This takes about 25 minutes and gives you the first lines of your own sheet.

- **Pick three projects:** ones you would most like to talk about in an interview.
- **Name the family:** for each one, using the eight family table.
- **Find the before and after:** open the dashboard, bill or tracker and note the real numbers with the month.
- **Write the so what:** one line on why the company or users cared.
- **Say it in one breath:** before, change, after and so what, in under 20 seconds.

---

## 12. Key Takeaways

- A metrics cheat sheet lists the measurable results of your work with real numbers and their sources.
- Eight families cover almost every story: scale, speed, reliability, cost, quality, delivery, people and business.
- The strongest shape is before, change, after, delta and so what.
- When exact numbers are missing, give honest ranges and say how you know.
- Pick the family by asking who felt the change: users, the team or the company.
- Next up is **Answer Structures**, which shows the exact sentences to open, carry and close an answer so these numbers land at the right moment.

