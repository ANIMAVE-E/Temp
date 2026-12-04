# Process Improvements

*Behavioural Interview › Innovation & Initiative*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/process-improvements

Vishal had four years as a backend engineer at a logistics SaaS company in Hyderabad. Forty engineers across six teams shared just two staging environments, and booking one meant posting *"taking stg 2"* in a Slack thread. People forgot to post when they were done. Others deployed on top of someone else's build. Every standup had at least one person saying they were stuck waiting for staging, and everyone agreed it was terrible. Nobody fixed it, because the platform team called staging *"best effort"* and every other team assumed it was the platform team's problem.

One week a fix for a large retail client slipped by a full day because Vishal's test run was wiped by another deploy. That evening Vishal scrolled back through three weeks of the booking thread, counted 140 bookings and worked out that the average wait for staging was about 3 hours 20 minutes. Nine test runs a month were broken by overwrites. Vishal fixed it over the next six weeks, and later used it as the main initiative story in interviews.

The first time Vishal told it, in a mock interview with a friend, it came out as *"I built a Slack bot for staging."* The friend said it sounded like a weekend hackathon. This topic is about turning a real process fix into a story that shows ownership, judgement and results, and about the parts interviewers actually dig into.

![Map of this topic. In the centre is process improvements. Around it are six parts: what counts, a broken process nobody owned. Why they ask, ownership and simplifying. Proof with numbers, before and after. The improvement arc, notice, measure, fix, adopt. Bringing people along, pilot first, then share. And Vishal's staging fix, from 3 hours down to 25 minutes.](../images/process-improvements/1796017004410-280927331.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Process Improvement Story Is

> 💡 **In one line**
> 
> A process improvement story shows how you noticed a repeated, costly way of working that nobody owned, measured the damage, fixed the cause and got others to adopt the fix, with numbers to prove it helped.

A process is anything a team does again and again: releases, code reviews, on call handoffs, onboarding, test data setup, incident updates, sprint planning. A broken process wastes time quietly every week. It rarely shows up as a big outage, which is exactly why nobody fixes it.

The words **nobody owned** matter. Fixing something your manager assigned is execution. Fixing something everyone complained about but nobody picked up is initiative, and initiative is what this question is fishing for.

---

## 2. Why Interviewers Ask About It

Product companies want engineers who make the whole team faster, not just their own tickets. A process story is one of the clearest ways to see that, because it needs ownership, persuasion and measurement all at once.

| Company | Public signal this maps to | What they listen for |
|---|---|---|
| Amazon | Leadership Principles such as Invent and Simplify, Ownership and Bias for Action | You acted beyond your role and simplified something for others |
| Google | Emergent leadership and Googleyness | You stepped up without a title and brought people with you |
| Meta | Driving results and communicating effectively | Clear impact and how you got buy in across teams |
| Indian product startups | Ownership and speed | You fix things rather than waiting for a process owner |

Common ways the question is phrased:

- "Tell me about a time you improved a process nobody asked you to fix."
- "Describe something inefficient on your team and what you did about it."
- "Tell me about a time you simplified how your team works."
- "What is one thing you changed at your last job that is still in use?"

The last one is really asking whether your fix outlived you.

---

## 3. Picking the Right Story

Not every improvement makes a good interview story. The best ones have a clear cost, a cause that took some thinking to find and other people who had to change their habits.

| Strong story material | Weak story material |
|---|---|
| Release process that blocked 6 teams for hours | Adding a lint rule to your own repo |
| On call handoff that kept dropping incidents | Renaming a Jira board |
| Onboarding that took new joiners 3 weeks to ship | A script only you ever ran |
| Flaky test suite that everyone retried by habit | A tool built because it was fun, with no problem behind it |
| Manual weekly report eating 5 hours of a lead's time | A fix your manager designed and you only typed |

---

## 4. The Improvement Arc

Strong process stories follow the same six steps. The interviewer may not name them, but they will probe each one.

![The improvement arc in two rows. Top row from left to right: notice the pain through repeated complaints, measure the cost in hours, tickets or rupees, and find the root cause rather than the symptom, highlighted in yellow. Bottom row: run a small pilot with your own team first, win adoption by sharing data and handing over, highlighted in yellow, and measure again to get the result you quote, shown in black.](../images/process-improvements/1796017005152-364969865.png)

*Six steps from noticing a problem to a result you can quote. Root cause and adoption are where most stories are won or lost.*

Vishal's arc looked like this. The pain was the standup complaints. The cost came from counting the Slack thread. The root cause was the surprising part: about 60 percent of the time a staging environment was "booked" it was idle, because people forgot to release it. Real demand was much lower than everyone assumed. So the fix was not more staging environments, it was bookings that expired on their own.

The pilot was a small Slack command that recorded who held which environment and released it automatically after the time asked for. Vishal's own team used it for two weeks. Then Vishal added a check in the deploy pipeline so nobody could deploy to a staging environment held by someone else.

---

## 5. Measure Before and After

Without numbers a process story is just an opinion. You need at least one number from before the change and the same number after it.

| Process | Good before and after metric |
|---|---|
| Releases | Hours from merge to production, failed deploys per month |
| Code review | Median hours until first review, PRs waiting over a day |
| Onboarding | Days until a new joiner's first merged change |
| On call | Incidents dropped in handoff, pages per week |
| Support escalations | Tickets reopened, time to first engineering reply |

If nobody tracked the number before, reconstruct it honestly, the way Vishal did from the Slack thread. Saying *"I counted 140 bookings over three weeks"* is far more convincing than *"it was slow"*.

---

## 6. Bringing People Along

The phrase "no one else had addressed" hides a hard question: why had nobody fixed it? Usually because it sat between teams. How you handled the people who owned it, or felt they owned it, is a big part of the score.

![Decision flow for a broken process. You find a broken process, then ask who owns it. If nobody owns it and it is inside your reach, fix it and then share it, highlighted in yellow. If your own team owns it, raise it with data and offer to drive it. If another team owns it, propose rather than impose and build the fix with the owners. All three paths end in measure and hand over, so the fix outlives you.](../images/process-improvements/1796017005804-330810464.png)

*The right move depends on who owns the process. Every path ends with a measured result and a clear owner.*

Vishal's case touched another team, since the platform team ran staging. Vishal did not quietly add the pipeline check to their system. Vishal showed the pilot numbers in the monthly engineering sync, asked the platform lead what would make them comfortable owning it, and paired with one of their engineers to move the pipeline check into their codebase. The platform team took over the tool a month later.

> 💡 **Why adoption matters more than the code**
> 
> Interviewers know that building a small tool is easy for most engineers. Getting six teams to change a habit, and getting the right team to own the fix, is the rare skill. Spend at least a third of your answer on how people came along, including anyone who pushed back.

---

## 7. The Same Question, Two Answers

The question Vishal got in the real interview, at a product company in Bengaluru: *"Tell me about a time you improved a process that nobody asked you to fix."*

#### The mock interview version

> At my company staging was always a problem, so I built a Slack bot to book staging environments. It made things a lot better and the team really liked it. It is still used now.

This answer has a tool but no problem, no cost, no cause and no result. "A lot better" cannot be checked. It also skips the hard part entirely: how other teams were convinced. An interviewer would write "built a tool" and nothing about ownership.

#### The version Vishal gave in the real interview

> Last year forty engineers shared two staging environments, booked through a Slack thread. I counted three weeks of bookings and found people waited about 3 hours 20 minutes on average, and nine test runs a month were wiped by overwrites. One of those delayed a fix for our biggest retail client by a day. The surprise was that 60 percent of booked time was idle, so we did not need more environments, we needed bookings that expired. I built a small Slack command with auto release and piloted it on my team for two weeks. Then I took the numbers to our engineering sync, worked with the platform team so they owned it, and added a pipeline check that blocks deploys on a held environment. Six weeks later the average wait was 25 minutes and overwrites dropped to one a month.

Every claim in the strong answer can be followed up. There is a cost, a non obvious cause, a pilot, cross team work and a measured result.

---

## 8. Follow Up Questions to Expect

| Follow up | What they are really checking |
|---|---|
| "Why had nobody fixed this before?" | Whether you understood the organisational cause, not just the technical one |
| "Who pushed back, and how did you handle it?" | How you persuade without authority |
| "How did you find time for this?" | Whether you balanced it against your real work |
| "What did you try that did not work?" | Honesty and learning |
| "Is it still in use? Who owns it now?" | Whether the fix outlived you |
| "What would you do differently?" | Self awareness and judgement |

Vishal prepared a true answer for each. For the time question: two evenings for the first version and then about an hour a week, agreed with the manager after the pilot numbers came in. For what did not work: an early version that sent reminder messages was muted by half the team within a week, which is why auto release replaced reminders.

---

## 9. Do and Avoid

**✅ Pros**

- Do start with the cost of the problem in hours, tickets or rupees.
- Do explain the root cause you found, especially if it surprised you.
- Do say who owned the process and how you worked with them.
- Do give the before and after number and who owns the fix today.
- Do mention one thing that failed along the way.

**❌ Cons**

- Avoid opening with the tool or technology you used.
- Avoid making other teams sound lazy or incompetent.
- Avoid claiming the whole team's change as only your work.
- Avoid fixes your manager designed and simply handed to you.
- Avoid stories where the fix died when you moved on.

---

## 10. What Vishal Changed in the Story

After the mock interview, Vishal rebuilt the story in four steps.

1. **Moved the tool to the middle.** The answer now opened with forty engineers, two environments and a three hour wait, and the Slack command appeared only after the root cause.
2. **Added the surprising cause.** The 60 percent idle figure turned a small tool into a judgement call that saved the company from paying for more environments.
3. **Gave the platform team credit.** Vishal described asking the platform lead what they needed, which showed collaboration instead of going around them.
4. **Ended with today.** The last line named who owned the tool now and the latest wait time, so the interviewer knew it had lasted.

In the real round the interviewer asked five follow ups on this one story, including who pushed back. The offer came two weeks later, and the recruiter shared that the panel noted *"clear before and after numbers and brought other teams along"*.

---

## 11. Try This Today

Spend 15 minutes finding your own process story.

- **List three annoyances:** things your team complains about every week, such as slow reviews, flaky tests or manual reports.
- **Pick one you touched:** where you did something about it, even something small.
- **Find one number:** the before and after in hours, tickets, failures or days. Check old dashboards and chat threads.
- **Answer the hardest follow up:** write two lines on why nobody had fixed it before and how you got the owners on board.

If you have never fixed a process, pick the annoyance with the clearest cost and start measuring it this week. In two months it can be your story.

---

## 12. Key Takeaways

- A process improvement story is about a repeated, costly way of working that nobody owned.
- Lead with the cost and the root cause, not the tool you built.
- Show how you brought other people and teams along, including pushback.
- Always give a before and after number, and say who owns the fix today.
- Prepare true answers for why nobody fixed it earlier and what did not work.
- Next up is **Performance Optimizations**, which covers how to tell the story of diagnosing and fixing a real slow system.

