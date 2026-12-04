# Quantifying Impact

*Behavioural Interview › Story Building Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/quantifying-impact

Aditya had four years as an Android engineer at an edtech company in Noida. The app had about 2 million students, many of them on low cost phones in small towns. Aditya's biggest piece of work was a rebuilt video player, three months of effort that everyone on the team agreed had made the app far better. Nobody had written down how much better.

In the behavioral round at a travel company in Bengaluru, the interviewer asked about Aditya's most impactful project. Aditya described the player rebuild clearly and with real pride. Then came the follow up: *"How much did crashes go down?"* Aditya said "significantly". The interviewer asked, "Roughly?" Aditya guessed "maybe 50 percent" and then could not answer "How did you measure that?" The feedback said *"good engineer, impact of work unclear"*.

The work was real. The numbers existed too, sitting in tools Aditya opened every week. This topic is about why numbers matter so much in behavioral answers and how to recover them even when you never tracked a single one.

![Map of this topic. At the top is the Quantifying Impact header. Below it are six parts: why numbers matter, claims become checkable. Kinds of numbers: scale, time, money and quality. Two answers, vague versus measured. Finding lost numbers in tools that kept records. Estimating honestly and saying how you got it. And Aditya's numbers, what changed.](../images/quantifying-impact/1796017238974-808633524.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Quantifying Impact Means

> 💡 **In one line**
> 
> Quantifying impact means attaching a believable number to the result of your work, a before and after, a count or a cost, and being able to say where that number came from.

The second half of that line matters as much as the first. A number with no source is just a confident adjective. "Crashes dropped 50 percent" sounds strong until the interviewer asks how you know, and then it sounds worse than saying nothing.

Quantifying is not about big numbers. A fix that saved one support agent 40 minutes a day is a perfectly good result. What makes it work is that it is specific and checkable.

---

## 2. Why Numbers Make a Story Credible

Interviewers hear dozens of stories every month. Most sound alike. Numbers do three jobs that words cannot.

| Without a number | With a number | What the interviewer learns |
|---|---|---|
| "The app became much more stable." | "Crash free users went from 97.8 to 99.6 percent." | The size of the change and that you looked |
| "Support tickets reduced a lot." | "Buffering tickets fell from about 140 a month to 35." | Real users felt it, not just engineers |
| "It saved the team time." | "Release checks went from 3 hours to 40 minutes." | The scale of the benefit, every release |
| "We reduced our cloud costs." | "Our monthly storage bill dropped by about ₹1.8 lakh." | That you think about money, not only code |

There is also a quieter reason. When you know your numbers, it shows you cared enough to check whether your work worked. Engineers who measure their results are trusted to own bigger things, and the interviewer is trying to predict exactly that.

> **Note**
> 
> Amazon's Leadership Principles, which are public, include **Deliver Results** and **Dive Deep**. Interviewers scoring against principles like these commonly ask "how did you measure that?" because a vague result is hard to score.

---

## 3. The Kinds of Numbers You Can Use

Engineers often think only of latency or uptime. In practice, almost any work can be measured in one of five ways.

| Kind | Examples | Good for stories about |
|---|---|---|
| Scale | Users, requests a day, records migrated, cities | Showing how much your work touched |
| Time | Latency, build time, hours saved, days to ship | Performance, tooling, process fixes |
| Money | Rupees saved, revenue protected, cloud bill, penalties | Cost work, incidents, business impact |
| Quality | Crash rate, error rate, bugs escaped, test coverage | Reliability, testing, code health |
| People | Tickets, onboarding days, people trained, reviews | Helping others, support, mentoring |

A strong story usually carries one scale number to set the size and one or two result numbers to show the change. More than three numbers in one answer starts to blur.

---

## 4. Finding Numbers You Never Tracked

Most engineers did not write numbers down while doing the work. That is normal. The good news is that your tools did. Your job now is to go back and read them.

![How to recover an impact number. In the first row: your work, such as a fix, feature or process, then the trail it left in logs, tickets and dashboards, then the before number from the week before release. In the second row: the after number from a few weeks later, and finally one clean line, highlighted in yellow, saying it went from X to Y in Z weeks.](../images/quantifying-impact/1796017239617-127204518.png)

*Find the release date, then read the same metric before and after it.*

| Where the number lives | What you can get from it |
|---|---|
| Firebase Crashlytics or Sentry | Crash free users, error counts before and after a release |
| Google Play Console or App Store Connect | ANR rate, crash rate, ratings, reviews that mention a problem |
| Grafana, Datadog or CloudWatch | Latency percentiles, error rates, traffic on a date range |
| Jira or your ticket tool | Tickets with a tag or keyword per month, time to close |
| Git history and CI logs | Build times, deploy frequency, lines removed, release dates |
| Cloud billing console | Monthly cost of a service before and after your change |
| Support or ops teammates | Their own counts, complaints, hours spent on a manual task |

The trick is the release date. Once you know the week your change went live, you can compare the same metric for a few weeks before and after. Even if the data has expired in one tool, it is often still in another, or in an old sprint demo slide.

---

## 5. Estimating Honestly When Data Is Gone

Sometimes the data really is gone. You left the company, the dashboard was deleted or nobody logged it. You can still give a number, as long as you are honest about how you got it.

![A decision flow for when you need a number for a story. First: is there recorded data? If yes, use the real number and name the source. If no: can you rebuild it? If yes, estimate with a method and say how you counted. If no: is there a proxy signal? If yes, use the proxy, such as tickets, reviews or hours. If no, describe the scale, who and how many people used it.](../images/quantifying-impact/1796017240236-868172549.png)

*Always prefer the real number, but an honest estimate beats a confident guess.*

An honest estimate sounds like this: *"I don't have the exact figure any more, but we were doing the manual check on every release, about four releases a month, and it took two people around three hours each. So roughly 24 hours a month, which went to almost zero."* The interviewer can follow your maths, which makes the number believable.

> 💡 **Estimate, never invent**
> 
> An estimate shows your method and can be checked with a follow up question. An invented number has no method behind it, so it collapses at "how did you measure that?". If you guess in the room and get caught, the interviewer starts doubting every other part of your story too.

---

## 6. The Same Question, Two Answers

Here is the question Aditya was asked: *"Tell me about the most impactful project you have worked on."*

#### Aditya's first answer

> The most impactful one was rebuilding our video player. The old one had a lot of problems, especially on low end phones. I rewrote it using ExoPlayer, improved the buffering logic and fixed many crashes. After the release the app became much more stable and users were happier. Crashes went down significantly, I think around 50 percent.

The work sounds solid, but the impact is three vague phrases and one guess. When the interviewer asked how the 50 percent was measured, there was no answer, and that single moment made the whole project sound smaller than it was.

#### The answer Aditya gave two months later

> In early 2025 our video player was the top source of crashes in the app. Crashlytics showed crash free users at 97.8 percent, and on phones with 2 GB of RAM it was much worse. About 2 million students used the app, so that was tens of thousands of students hitting a crash in a typical week. I rebuilt the player on ExoPlayer, moved decoding off the main thread and added adaptive bitrate so it stepped down quality on weak networks instead of stalling. I rolled it out to 10 percent of users first and compared the two groups for a week. After full rollout, crash free users reached 99.6 percent, our ANR rate in Play Console dropped from 0.9 to 0.3 percent, and the support team's buffering tickets fell from about 140 a month to 35.

Every number has a source the interviewer could ask about: Crashlytics, Play Console and the support team. There is a scale number (2 million students), a before and after for reliability and a people number from support. The staged rollout also shows Aditya thought about measuring before shipping.

---

## 7. Saying Numbers So They Land

Having the numbers is half the job. The other half is saying them so the interviewer can hold them in their head.

| Weak way to say it | Stronger way to say it | Why |
|---|---|---|
| "Latency improved by 62 percent." | "Latency went from 800 to 300 milliseconds." | Before and after is easier to picture than a bare percentage |
| "Huge reduction in tickets." | "Tickets fell from 140 to 35 a month." | Adjectives cannot be checked |
| Six numbers in one breath | One scale number and two result numbers | Too many numbers blur together |
| "It saved lakhs." | "About ₹1.8 lakh a month, from the billing console." | A source turns a claim into a fact |
| "Exactly 99.63 percent." | "Around 99.6 percent." | Round numbers are easier to remember |

---

## 8. Do vs Avoid

**✅ Pros**

- Do give a before and after, not just a percentage.
- Do know where every number came from.
- Do say "roughly" and show your method when you estimate.
- Do pair one scale number with one or two result numbers.
- Do use people numbers like tickets or hours when system metrics are missing.

**❌ Cons**

- Avoid guessing a number on the spot to sound confident.
- Avoid adjectives like "huge", "significant" and "massive" as results.
- Avoid taking credit for a team wide number without saying your part.
- Avoid stacking five or six numbers in one answer.
- Avoid giving up on a story just because nobody tracked it.

---

## 9. What Aditya Changed

After the travel company rejection, Aditya spent two weekends treating each story like a small investigation.

1. **Listed release dates** for every story using git tags and old release notes, so each change had a clear "went live" week.
2. **Opened the tools that kept records.** Crashlytics still had a year of crash free user data. Play Console showed the ANR rate drop on the exact release.
3. **Asked the support lead** for monthly counts of tickets tagged buffering. It took them ten minutes to export.
4. **Estimated the rest honestly.** For a build pipeline story with no saved data, Aditya worked it out from builds per day and minutes per build, and practised saying the method out loud.
5. **Wrote one clean impact line per story** in the form "from X to Y in Z weeks, according to source", and memorised only those lines.

Two months later Aditya interviewed at a fintech company in Bengaluru. When the interviewer asked "how did you measure that?" about the player, Aditya named Crashlytics, the staged rollout and the support export without pausing. The interviewer moved on quickly, and the feedback called out "strong ownership of outcomes". Aditya joined as a senior Android engineer.

---

## 10. Try This Today

Pick your best story and give it one solid number. Set aside 25 minutes.

- **Find the release week:** check git tags, release notes or your old sprint board.
- **Pick one metric:** crashes, latency, tickets, cost, hours or users, whichever your work touched most.
- **Read it before and after:** open the tool that kept records and compare a few weeks on each side.
- **If the data is gone:** build an estimate from things you do know and write down the maths.
- **Write the line:** "from X to Y in Z weeks, measured in source" and say it out loud twice.

Then ask a friend to reply with "how did you measure that?". If you can answer in one breath, the number is ready for an interview.

---

## 11. Key Takeaways

- Numbers turn claims into facts an interviewer can check and score.
- Every number needs a source; a number you cannot explain hurts more than no number.
- Use scale, time, money, quality or people numbers, whichever fits the work.
- Recover old numbers from crash tools, dashboards, ticket systems, git history and teammates.
- When data is gone, give an honest estimate and show how you counted.
- Next up is **Adding Metrics**, which shows exactly where to place numbers inside a story so they carry the most weight.

