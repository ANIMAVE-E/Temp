# Automation Projects

*Behavioural Interview › Innovation & Initiative*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/automation-projects

Ashwin had five years as a backend engineer at a payroll software company in Chennai that ran salaries for about 120 client companies. Every month end, one engineer on the support rotation spent nearly two full working days checking salary transfer files by hand before they went to four different banks. The checks were boring and easy to get wrong: account number lengths, IFSC codes, totals and header formats. Even so, around 9 files a month were rejected by a bank, and every rejection meant a client's employees got paid a day late and the support queue filled up with angry tickets.

When the rotation reached Ashwin for the third time, Ashwin wrote a validator that ran inside the file generation job, fixed the safe errors on its own and sent the ops team a short report of anything it could not fix. It took about eight working days to build. A year later, in a behavioral round at a fintech company in Bengaluru, the interviewer asked, *"Tell me about something you automated."* Ashwin said, *"I automated our bank file checks and it saved the team a lot of time."* The interviewer asked how much time. Ashwin said, *"Quite a lot, maybe a few hours."*

The interviewer moved on, and the feedback later called the answer *"good intent, unclear impact"*. Ashwin had done real, valuable work and still could not prove it in the room. This topic is about choosing the right automation story, doing the time saved maths honestly and telling it so the numbers carry the answer.

![Map of this topic. In the centre is automation projects. Around it are six parts: what counts, repeated manual work replaced by code. Why they ask, initiative and judgement. Picking the task, whether it is worth automating or not. Time saved maths, minutes, runs and people. Adoption and upkeep, people must actually use it. And Ashwin's payroll files, from 14 hours down to 40 minutes.](../images/automation-projects/1796017274226-902800855.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Automation Story Is

> 💡 **In one line**
> 
> An automation story shows how you spotted a manual, repetitive task that cost real time or caused real errors, replaced it with something that runs on its own, and measured exactly how much time and trouble it saved.

Almost every engineer has automated something: a deploy script, a report, a data fix, a test setup, an alert. What makes it an interview story is not the code. It is the three things around the code: you noticed the pain without being told, you judged it was worth fixing, and you can show the before and after.

Good stories usually come from release steps run from a wiki page, weekly reports built by hand in a spreadsheet, on call chores like re running failed webhooks, or test data setup before every QA cycle.

---

## 2. Why Interviewers Ask About It

An automation question looks technical, but it tests behaviour. Did you change a painful status quo? Did you pick something that mattered? Did you think about the people who would use it?

| Company | Public signal this maps to | What they listen for |
|---|---|---|
| Amazon | Leadership Principles such as Invent and Simplify, Frugality and Bias for Action | You simplified work for others and did more with less |
| Google | General cognitive ability and Googleyness | You framed the problem well and made others' work easier |
| Meta | Driving results and moving fast | Clear, measured impact rather than a clever tool |
| Indian product startups | Ownership and leverage | One engineer's effort freed hours for the whole team |

The question comes in many forms. All of these are asking for the same kind of story:

- "Tell me about a time you automated a manual process."
- "Describe something you built that saved your team time."
- "Tell me about a time you simplified something complex."
- "What is a repetitive task you eliminated, and how did you know it was worth it?"

---

## 3. Picking a Task Worth Automating

The strongest stories show judgement before any code was written. Interviewers like to hear that you considered whether the task deserved automation at all, because many engineers automate things that run twice a year and then never touch the script again.

![Decision flow for a manual task you keep repeating. First question: is it done often and does it take real time? If no, leave it manual or write a checklist. If yes, ask whether the steps are stable and rule based. If no, fix the process first and then automate. If yes, automate it, starting with the riskiest step. Finally measure before and after, which gives the number you will quote.](../images/automation-projects/1796017274919-606093900.png)

*Frequency and stability decide whether automation is worth it. Saying this out loud in the interview shows judgement.*

A simple way to sanity check a task before you start:

| Question | Good sign | Warning sign |
|---|---|---|
| How often does it run? | Daily, weekly or every release | Once a quarter or less |
| How long does one run take? | 30 minutes or more of focused work | Two minutes |
| How error prone is it? | Mistakes reach customers or money | Mistakes are harmless and obvious |
| Are the steps stable? | Same rules every time | Rules change every month |
| Who else does it? | Several people or a whole rotation | Only you, rarely |

Ashwin's task passed every check: monthly, about 14 hours, mistakes that delayed real salaries and rules that rarely changed.

---

## 4. Doing the Time Saved Maths Honestly

Most candidates fail here. They say "a lot of time" or quote a number they cannot explain. Interviewers trust numbers that come with their working.

> 💡 **The formula**
> 
> Time saved per month equals minutes per run, multiplied by runs per month, multiplied by the number of people doing it. Then subtract the time the automation still needs, such as a quick review or upkeep. Compare that against how long it took to build to get the payback period.

Here is Ashwin's version, worked out after that weak interview with help from old rotation notes and the support ticket history.

| Item | Before | After |
|---|---|---|
| Manual checking at month end | About 14 hours by one engineer | About 40 minutes reviewing the report |
| Bank rejections per month | About 9 files | About 1 file |
| Rework per rejection | About 2 hours each, so 18 hours | About 2 hours in total |
| Support tickets from late salaries | About 30 a month | About 4 a month |
| Total engineer time per month | About 32 hours | About 3 hours |

Build time was about eight working days, roughly 64 hours. Saving around 29 hours a month means the work paid for itself in a little over two months. That one sentence is far stronger than "it saved a lot of time".

#### Rules for numbers you quote

- **Round down, not up:** "about 29 hours" is believable, "over 30 hours" invites a challenge.
- **Know where each number came from:** rotation notes, dashboards, ticket counts or a week you timed yourself.
- **Count the second order wins:** fewer errors, fewer tickets and faster turnaround often matter more than raw hours.
- **Include the cost:** build time and upkeep. Leaving them out looks naive.

---

## 5. Structuring the Story

An automation answer has a natural shape. Follow it and the numbers land where they belong instead of being squeezed in at the end.

![Six steps of an automation story in two rows. First row: the pain, who did what and how often. The cost, in hours, errors and tickets, highlighted. Options weighed, such as buying a tool, writing a script or fixing the problem upstream. Second row: what you built, your own decisions. Rollout and adoption, who uses it now, highlighted. And the result, before and after numbers.](../images/automation-projects/1796017275712-627807362.png)

*The cost and the adoption steps are where most answers are thin. Spend time on both.*

1. **The pain.** Who did the task, how often and why it hurt.
2. **The cost.** Hours, errors, tickets or money, in numbers.
3. **Options you weighed.** A paid tool, a script, a cron job, or fixing the source so the task disappears.
4. **What you built.** Your own design choices, kept short and plain.
5. **Rollout and adoption.** How you got people to trust and use it.
6. **The result.** Before and after numbers, plus what you would improve.

---

## 6. The Same Question, Two Answers

The question: *"Tell me about a time you automated a manual process."*

#### Ashwin's first answer

> At my company there was a lot of manual work around bank files, so I automated the checks using a script. It saved the team a lot of time and reduced errors. I always like to automate repetitive things because it improves productivity.

The intent is right, but there is no scale, no number and no decision. "A lot of time" cannot be checked, and "I always like to automate" is a habit, not a story. The interviewer has nothing to probe, so the answer scores as generic.

#### Ashwin's answer six weeks later

> At my payroll company, every month end one engineer spent about 14 hours checking salary files for 120 clients before they went to four banks, and we still had about 9 rejections a month, each one delaying salaries for a client. When the rotation came to me in March, I timed the work and pulled three months of ticket data, which showed around 30 late salary tickets a month. I considered a paid file validation tool, but it did not support two of our banks, so I built a validator inside our file generation job. It auto fixes safe issues like spacing and header formats, and anything risky, like a total mismatch, goes into a report for the ops team. I ran it in parallel with the manual check for two month ends before switching. Manual work dropped to about 40 minutes, rejections fell to about 1 a month and tickets to about 4. It took me eight working days, so it paid back in a little over two months.

The second answer is longer, but every sentence earns its place: a time, a scale, a measured cost, a rejected option with a reason, a careful rollout and a payback period. The parallel run shows Ashwin thought about risk, not just speed.

---

## 7. Follow Ups You Should Expect

These follow ups come up again and again for automation stories.

| Follow up | What they are really checking |
|---|---|
| "How did you measure the time saved?" | Whether your number is real or a guess |
| "Why not just buy a tool?" | Whether you weighed options and cost |
| "What happens when it breaks?" | Whether you planned for failure and alerts |
| "Who maintains it now?" | Whether it outlived you or became a burden |
| "Did anyone resist it?" | How you handled trust and change |
| "Was it worth eight days of your time?" | Whether you think in payback, not just effort |

> **Note**
> 
> A good answer to "what happens when it breaks" is concrete: an alert to a named channel, a fallback to the old manual steps and a short runbook. "It does not break" is the worst possible answer.

---

## 8. Adoption and Upkeep

An automation that nobody trusts is a failed project, even if the code is perfect. Interviewers know this, so the adoption part of your story often decides the score.

- **Run it alongside the old way first:** a parallel run proves it gives the same or better result.
- **Make the output readable:** a short report or Slack message the non engineers can act on.
- **Write the runbook:** what it does, how to switch it off and what to do if it fails.
- **Hand it over:** a named owner or team, so it does not depend on you staying.

Ashwin's ops team was nervous at first, because a missed check meant late salaries. The two month parallel run, where the validator caught everything the humans caught plus three errors they missed, was what won them over. That detail is worth saying in the interview.

---

## 9. Do vs Avoid

**✅ Pros**

- Do quote hours saved with the formula behind them.
- Do mention errors, tickets or customer impact, not only time.
- Do say which options you rejected and why.
- Do admit the build cost and the payback period.

**❌ Cons**

- Avoid saying "a lot of time" or "huge productivity gains".
- Avoid stories where you automated something that ran twice a year.
- Avoid listing tools and libraries for two minutes.
- Avoid inflating numbers you cannot explain when asked.

---

## 10. What Ashwin Changed

After the rejection Ashwin did not look for a more impressive project. The project was already good. What was missing was proof, so Ashwin spent two evenings collecting it: old rotation notes for the manual hours, three months of bank rejection emails and the ticket history from the support tool.

Ashwin rewrote the story in the six step shape and practised with a friend who kept asking, *"How do you know?"* Six weeks later, at a different fintech in Bengaluru, the same question came up. The interviewer asked how the time was measured and why Ashwin had not bought a tool, and both answers were ready. The written feedback mentioned *"clear measured impact and good judgement about risk"*, and the offer followed.

---

## 11. Try This Today

Spend 20 minutes on one task you have automated, however small.

- **Name the task:** what it was, who did it and how often.
- **Do the maths:** minutes per run times runs per month times people, then subtract what still remains.
- **Find one second order win:** errors avoided, tickets reduced or a faster turnaround.
- **Work out the payback:** build time divided by monthly time saved.
- **Answer two follow ups:** "What happens when it breaks?" and "Who owns it now?"

A small, honest number beats a big one you cannot defend.

---

## 12. Key Takeaways

- An automation story is about noticing pain, judging it worth fixing and proving the result.
- Pick tasks that ran often, took real time or caused real errors.
- Quote time saved with the formula behind it, and include the build cost and payback.
- Errors, tickets and customer impact often matter more than raw hours.
- Adoption, a safe rollout and a clear owner are what make the automation a success.
- Next up is **Cost Savings**, which shows how to tell a story about cutting real rupees from a bill with before and after numbers.

