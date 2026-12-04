# PAR Method

*Behavioural Interview › Behavioral Interview Frameworks*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/par-method

Vikram had five years as a backend engineer at a logistics company in Gurugram. Vikram had read about the STAR method, practised it for two weeks and walked into a hiring manager round at a fintech company in Bengaluru feeling ready. The first question was about a performance problem Vikram had fixed. Vikram started with the situation: the company, the team, the warehouse network, the tech stack, the reorg that had just happened.

Two minutes in, the manager gently cut in: *"Sorry, can we get to the actual problem?"* It happened again on the next question. The round had time for only three questions instead of the planned five. The recruiter's feedback a week later was polite and clear: *"Good experience, but the answers took a long time to get to the point."*

Vikram's stories were good. The shape was wrong. This topic is about a shorter shape called **PAR**, which opens with the problem instead of the scene, and about how Vikram used it to cut every answer to under two and a half minutes.

![Map of this topic. At the top is the PAR Method header. Below it are six parts: what PAR is, problem, action, result. Sharp problem lines, the cost in one sentence. PAR versus STAR, where the time goes. When to use it, and when not to. Two answers, the same incident in two shapes. And Vikram's rewrite, what changed.](../images/par-method/1796017012240-930194142.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the PAR Method Is

> 💡 **In one line**
> 
> PAR is a way to tell a behavioral story in three parts, the Problem you faced, the Actions you personally took and the Result you can show, starting with the problem so the interviewer knows within 30 seconds why the story matters.

PAR is not a new idea. It has been used for years in resume bullets and short answers, because it forces you to lead with what was at stake. The **problem** replaces both the situation and the task from STAR. Instead of describing the world before anything happened, you describe the thing that was broken and what it was costing.

The difference sounds small. In practice it changes the first sentence of every answer. A STAR opening often starts with "I was working at a logistics company where we had...". A PAR opening starts with "Our nightly routing job took 47 minutes and 300 trucks were leaving late every morning." The second one makes the interviewer lean in.

---

## 2. PAR vs STAR: Where the Time Goes

Both methods cover the same ground. What changes is where your two to three minutes are spent.

|  | STAR | PAR |
|---|---|---|
| Parts | Situation, Task, Action, Result | Problem, Action, Result |
| First sentence | Usually the setting or the team | The thing that was broken and its cost |
| Typical time on setup | 45 to 90 seconds | 20 to 30 seconds |
| Risk | Long backstory before anything happens | Missing context if the problem is unusual |
| Best for | Stories where the setting is the point, like a reorg or a new team | Technical fixes, incidents, process improvements, short slots |

Neither method is better everywhere. But most engineers who struggle with behavioral rounds lose time at the start, not the end. PAR fixes that one habit directly.

> **Note**
> 
> Interviewers write notes while you talk. When your answer arrives as problem, action and result, your strongest points reach those notes intact.

---

## 3. The Three Parts in Detail

![The PAR time budget shown left to right. Problem, highlighted in yellow, takes 20 to 30 seconds and covers what broke and its cost. Action takes 60 to 90 seconds and covers your steps in order. Result takes 20 to 30 seconds and covers numbers and what lasted. Below, an optional one line lesson leads into the follow ups, where the interviewer digs in.](../images/par-method/1796017012903-530670229.png)

*A PAR answer spends most of its time on your actions and keeps the setup short.*

#### Problem

One or two sentences that answer three things: what was broken, who it hurt and how much. Add only the context needed to understand those three. If the interviewer does not need to know your team had eight people, leave it out.

#### Action

This is the longest part and the part that gets scored. Use "I", not "we", for the things you did. Give the steps in order, and for at least one step say why you chose it over another option. Three to four clear steps beat ten rushed ones.

#### Result

A number, a change that stayed after you left the project and, if it fits, one line on what you learned. If the result was mixed, say so. Interviewers trust a story more when it admits that something only partly worked.

---

## 4. Writing a Sharp Problem Statement

The problem line does most of the work in PAR. A weak problem line makes the rest of the story feel small. Here is how to sharpen it.

| Weak problem line | Sharp problem line | What was added |
|---|---|---|
| "Our app was slow." | "Checkout took 9 seconds on 4G, and drop off at payment was 31 percent." | A measurement and a business cost |
| "There were many support tickets." | "Support got 400 tickets a week about failed OTPs, about a third of all tickets." | Volume and share of the total |
| "The team had communication issues." | "Two teams shipped clashing API changes twice in one month, and each clash broke the mobile app for a day." | A concrete event and its impact |
| "Deployments were risky." | "Every release needed a 2 hour manual check on Saturday night, so we shipped only once a week." | Time cost and the knock on effect |

A simple test: read your problem line to a friend who does not work in tech. If they cannot tell why anyone cared, add the cost.

---

## 5. The Same Question, Two Answers

Here is the question Vikram was asked in that fintech round: *"Tell me about a time you improved the performance of a system."*

#### Vikram's first answer, in loose STAR

> So I work at a logistics company, we handle deliveries across about 40 cities in North India. Our team owns the dispatch platform, which is a set of services in Java and Postgres. Around last year there was a reorg and our team took over the routing service from another team. That service was quite old and there were some performance concerns. So my task was to look into it, and I worked on it and optimised the queries and it became much faster, and the ops team was happy.

The interviewer heard 60 seconds of setting, one vague task and a result with no number. The actual work, which was good, was squeezed into a single clause: "optimised the queries".

#### The same story rewritten in PAR

> In August last year our nightly route allocation job was taking 47 minutes. Trucks cannot be loaded until it finishes, so around 300 trucks were leaving our Gurugram hub late every morning, and we were paying close to ₹2 lakh a month in late delivery penalties. I profiled the job and found that about 80 percent of the time went into one query running once per order, roughly 60,000 times a night. I rewrote it as a single batched query, added a composite index on order date and hub, and moved the distance lookups into an in memory cache that refreshed every hour. I tested it against a copy of a full night's data before release. The job dropped to 6 minutes. By October the trucks were leaving on time and penalties had fallen to under ₹20,000 a month. I also added a dashboard alert if the job ever crosses 15 minutes, which has fired once since then and caught a bad index change.

The problem arrives in the first two sentences with a time, a count and a rupee figure. The actions are Vikram's own, in order, with a reason for each. The result has a before and after, plus a change that outlived the fix.

> 💡 **Why the PAR version wins**
> 
> It tells the interviewer what was at stake before asking them to care about how it was fixed. Every number invites a follow up that Vikram can answer, like "how did you find the slow query?" or "why an hourly cache refresh?", and the time saved on setup goes straight into the actions, which is the part that is scored.

---

## 6. When to Use PAR and When to Switch

PAR is a default, not a rule. Some stories need their setting, and cutting it would make them confusing.

![Decision flow for choosing a story shape. It starts with the question asked: tell me about a time. First check: is the problem clear without backstory? If yes, use PAR and lead with the problem. If no, ask: is the backstory the point? If yes, use STAR and set the scene first. If no, trim the backstory to one line and then use PAR.](../images/par-method/1796017013721-325593379.png)

*Most stories can be told in PAR once the backstory is trimmed to one line.*

| Question type | Better shape | Why |
|---|---|---|
| Performance, bug, incident | PAR | The problem is easy to state and has a clear cost |
| Process improvement | PAR | Lead with the waste the old process caused |
| Recruiter screen or quick round | PAR | You may get only 90 seconds per answer |
| Joining a new team or a reorg | STAR | The changing situation is the story |
| Conflict between people | STAR or PAR | Use PAR only if the conflict had a clear cost |
| Resume bullets | PAR | Problem and result fit in one line |

Notice the conflict row. A disagreement with a peer often needs a little context about who wanted what. In that case, one or two lines of situation are fine. The goal is not to remove context, it is to stop context from eating the answer.

---

## 7. How Follow Ups Test a PAR Answer

Because PAR answers are short, interviewers usually have more time to dig. Expect follow ups that target each part.

| Part | Typical follow up | What a strong reply includes |
|---|---|---|
| Problem | "How did you know this was the real problem?" | The data or signal you looked at first |
| Problem | "Who raised it, you or someone else?" | Honest credit, and what you did once you knew |
| Action | "What else did you consider?" | One alternative and why you rejected it |
| Action | "What was the hardest part?" | A real obstacle, not "nothing, it went smoothly" |
| Result | "How did you measure that?" | The dashboard, report or log the number came from |
| Result | "What would you do differently?" | One concrete change, not a general lesson |

If you prepare one extra fact for each of these six follow ups, a two minute PAR answer can comfortably carry a fifteen minute conversation.

---

## 8. Do vs Avoid

**✅ Pros**

- Do open with the problem and its cost in the first two sentences.
- Do spend most of your time on your own actions, in order.
- Do give one reason for at least one choice you made.
- Do end with a number and something that stayed after the fix.
- Do switch to STAR when the setting is what makes the story interesting.

**❌ Cons**

- Avoid starting with your company, team size and tech stack.
- Avoid "we" for every step so nobody knows what you did.
- Avoid listing ten small steps with no reasoning.
- Avoid results like "it became faster" or "everyone was happy".
- Avoid forcing PAR onto a story that makes no sense without context.

---

## 9. What Vikram Changed

After the fintech round, Vikram did not throw the stories away. Vikram rebuilt their shape over two weekends.

1. **Wrote one problem line per story.** Each had to fit in two sentences and include a number and a cost. For three stories Vikram had to search old Slack threads and a monthly ops report to find the numbers.
2. **Cut the backstory to one line or zero.** The reorg, the team size and the stack moved into follow up answers instead of the opening.
3. **Rewrote actions in first person** with three or four steps each, and added one "why" to every story.
4. **Timed every answer.** Using a phone timer, every story had to finish under two and a half minutes. The routing story went from 4 minutes 40 seconds to 2 minutes 10 seconds.
5. **Kept two stories in STAR,** a team handover after a reorg and a disagreement with a product manager, because they needed their setting.

Six weeks later Vikram interviewed at a large ecommerce company in Bengaluru. The behavioral round covered five questions in 45 minutes with time left over for Vikram's own questions. The routing story came up as an answer to a question about ownership. The written feedback mentioned "crisp, outcome focused answers", and the offer followed.

---

## 10. Try This Today

Take one story you already have and convert it to PAR. It takes about 20 minutes.

- **Pick a story:** a bug, incident or improvement you worked on in the last two years.
- **Write the problem line:** two sentences with what broke, who it hurt and one number.
- **List your actions:** three or four steps, each starting with "I", with one reason attached.
- **Write the result:** a before and after number and one thing that is still in place.
- **Time it out loud:** if it runs over two and a half minutes, cut setup first, not actions.

Then read only your first two sentences to a friend and ask whether they want to hear the rest.

---

## 11. Key Takeaways

- PAR tells a story as Problem, Action and Result, leading with what was broken and what it cost.
- It saves the 45 to 90 seconds that STAR openings often spend on setting.
- A sharp problem line has a measurement and a cost, not just a description.
- Most of your time should go to your own actions, with at least one reason for a choice.
- Use STAR instead when the setting itself is what makes the story matter.
- Next up is **How to Create Strong Stories**, which shows how to turn ordinary work into stories with real stakes and a clear arc.

