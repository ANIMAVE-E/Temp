# Intermediate Mock

*Behavioural Interview › Mock Interviews*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/intermediate-mock-interview

Raghav had five years at a logistics SaaS company in Gurugram, the last two as the main backend engineer on the shipment tracking service used by 1,400 business customers. A large e-commerce company in Bengaluru had an SDE 2 opening, and Raghav cleared both coding rounds without much trouble.

Before the final loop, Raghav asked Meera, a former colleague who now ran interviews at a product company, for a mock. Meera spent the first 15 minutes on one project and kept asking "why". Raghav described tickets closed, APIs written and bugs fixed, all accurate and all small. At the end Meera said: *"Every story you told me is an SDE 1 story told by someone with five years. If this were real, I would write 'solid, but at a lower level'. You could get an offer one level below what you applied for."* That was nine days before the real interview.

This topic is the mock round built for engineers with three to six years of experience. It covers how the bar moves at this level, the project deep dive that most mid level rounds use, the questions to rehearse, how to score yourself against a level instead of a pass mark and how Raghav rebuilt the same stories in nine days.

![Map of this topic. At the top is the intermediate mock. Below it are six parts: what it is, a mid level practice round. How the bar moves, from task to project. The question set, covering trade offs, conflict and scope. The project deep dive, 15 minutes on one story. Scoring against level, below, at or above. And Raghav's rebuilt stories, what changed.](../images/intermediate-mock-interview/1796017502919-836190810.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Intermediate Mock Is

> 💡 **In one line**
> 
> An intermediate mock is a full practice behavioral round for engineers with roughly three to six years of experience, built around one long project deep dive and scored not as pass or fail but as below, at or above the mid level bar.

A beginner mock checks whether your stories are real and specific. An intermediate mock assumes that and asks a harder question: **is the scope of your work right for the level you are applying for?**

This matters because at mid level the most common bad outcome is not a rejection. It is a down level, an offer one step below the role you wanted, with a smaller salary band. Companies such as Amazon, Google and Microsoft publicly use levels, and interviewers are asked to say which level a candidate's evidence supports. Your stories are that evidence.

---

## 2. How the Bar Moves From Beginner to Mid Level

The signals are the same names as in the beginner mock. What changes is the size of the thing you own and how many people your work touches.

| Signal | Beginner level sounds like | Mid level sounds like |
|---|---|---|
| Ownership | "I fixed the login bug" | "I owned the login service and cut its failure rate" |
| Decisions | "My lead chose the approach and I built it" | "I compared two designs and chose one for a reason" |
| Collaboration | "I helped a teammate debug" | "I aligned two teams on an API contract" |
| Impact | "The feature shipped on time" | "Support tickets dropped 30 percent in a month" |
| Growth of others | Not expected | "I reviewed and guided two new joiners" |

Notice that every mid level line has a choice or a ripple effect in it. Task stories describe work. Project stories describe judgement.

---

## 3. The Format of the Mock

Many mid level behavioral rounds, especially with hiring managers, spend a large block on one project before the shorter questions. Run the mock the same way, so you are not surprised when an interviewer stays on one story for a quarter of an hour.

![Flow of an intermediate mock in two rows. First row: 5 minutes of intro and context, then a 15 minute project deep dive highlighted in yellow, then three questions over 18 minutes. Second row: 5 minutes for your questions, then the level call in black, below, at or above the mid level bar.](../images/intermediate-mock-interview/1796017503579-470826141.png)

*The deep dive comes early and sets the tone. The level call at the end replaces a simple pass or fail.*

1. **Choose a partner who has worked at least at mid level**, ideally someone who has interviewed candidates. A college friend at your level will not catch scope gaps.
2. **Send them your resume** and ask them to pick the deep dive project themselves, the way a real interviewer would.
3. **Ask them to interrupt**. Mid level interviewers cut in mid story with "why" and "how did you know".
4. **Record the call** and ask for a level call at the end, not just feedback.

---

## 4. The Intermediate Question Set

After the deep dive, the partner picks three of these. Keep the rest for the second mock.

| Question | What it really tests at mid level |
|---|---|
| "Tell me about a technical decision with a real trade off." | Judgement and weighing options |
| "Describe a disagreement with another team." | Influence across team boundaries |
| "Tell me about a time you pushed back on a deadline or scope." | Ownership of outcomes, not only tasks |
| "Tell me about a project that failed or slipped." | Accountability and what changed after |
| "How have you helped a junior engineer grow?" | Early mentoring, a mid level expectation |
| "Tell me about something you improved that nobody asked for." | Initiative beyond assigned tickets |

---

## 5. One Question, Two Levels of Answer

This was the question Meera asked after the deep dive: *"Tell me about a technical decision you made that involved a real trade off."*

#### Raghav's first answer

> We had performance issues in the tracking API, so I added Redis caching to the main endpoints. I wrote the caching layer, handled cache invalidation and tested it thoroughly. After that the API became much faster and the team was happy with the result.

This is a clean SDE 1 answer. It describes a task done well. But there is no trade off in it at all. What else was considered? What did caching cost? Who was affected? Meera's notes said "executed well, no evidence of judgement".

#### Raghav's answer nine days later

> In January our tracking API's p95 latency had crept to 1.8 seconds, and two large customers raised it in their quarterly review. I had two options: add a Redis cache in front of the status endpoint, or move status reads to a read replica. Caching was faster to build but meant customers could see a status up to 60 seconds old, which mattered for same day deliveries. I spoke to our product manager and three support leads, and we agreed 30 seconds was acceptable for all but the live map. So I cached everything except the live map, which went to the replica. I wrote a one page design note, got sign off from the platform team on the Redis cluster size and shipped it in three weeks. p95 dropped to 240 milliseconds, and both customers renewed. The part I would change is that I estimated the Redis memory too low, and we had to resize it in week two.

> 💡 **Why the second answer reads as mid level**
> 
> It names two options, the cost of each and who was affected. It shows Raghav pulling in product, support and another team rather than deciding alone. It ends with a number and an honest miss. That combination of choice, ripple effect and hindsight is exactly what separates a mid level story from a task story.

---

## 6. The Project Deep Dive

The deep dive is where mid level candidates win or lose the level. The interviewer picks one project from your resume and walks down through it, layer by layer, until they reach the edge of what you personally did.

![The deep dive path from top to bottom. Start by picking your biggest project from the last 18 months, shown in black. Then: what was the problem, in users, cost or risk. What was your part versus the team's. Which trade off did you make and what did you reject, in yellow. Who else was involved, such as other teams, product or QA. What was the result, with numbers after launch. And finally, what would you change, honest hindsight, in yellow.](../images/intermediate-mock-interview/1796017504239-277628053.png)

*A typical deep dive goes six layers down. Prepare one project so it holds at every layer.*

Most candidates prepare the top two layers well and collapse at the trade off layer. That is the layer that tells the interviewer you were deciding, not just building. Prepare at least one rejected option for every major choice in your main project.

> **Note**
> 
> Pick a project from the last 18 months where possible. Older projects invite "What have you done recently?", and recent work is easier to recall in the detail a deep dive needs.

---

## 7. Follow Ups That Test Scope

Give your mock partner these follow ups. Each one is designed to find out how far your influence actually reached.

| Follow up | What a mid level answer needs |
|---|---|
| "Whose idea was it?" | Clarity on whether you proposed it or were assigned it |
| "What did you decide not to do?" | At least one rejected option with a reason |
| "Which other teams did this affect?" | Names of teams and how you worked with them |
| "How did you measure success?" | A metric chosen before launch, not after |
| "What happened six months later?" | Whether the work lasted or needed rework |
| "What did a junior engineer learn from you here?" | Some sign of lifting others |

---

## 8. Scoring Against a Level

A beginner mock asks "was that good?". An intermediate mock asks "was that at level?". After the mock, the partner rates each answer using this grid and gives one overall call.

| Signal | Below mid level | At mid level | Above mid level |
|---|---|---|---|
| Scope | Single tasks and tickets | A project or service you owned | Work spanning several teams |
| Decisions | Followed someone else's design | Chose between options with reasons | Set direction others followed |
| Collaboration | Inside own team only | Worked across one or two teams | Aligned many teams or functions |
| Impact | "It worked" | A measured result for users | Lasting change in how teams work |
| Hindsight | No mistakes mentioned | One honest miss and the fix | A pattern changed for the team |

Aim for "at mid level" on every row, with one or two stories reaching above. If a story is below on scope, do not stretch it with words. Either replace it or tell a bigger story from the same period.

---

## 9. Do vs Avoid at Mid Level

**✅ Pros**

- Do: name the option you rejected and why.
- Do: show who outside your team you worked with.
- Do: lead with the problem in users, money or risk.
- Do: mention one junior you helped where it is true.
- Do: end with a metric and one honest miss.

**❌ Cons**

- Avoid: describing only what you built.
- Avoid: stories that never leave your own team.
- Avoid: starting with the technology instead of the problem.
- Avoid: claiming you led things you only joined.
- Avoid: perfect stories with no mistake anywhere.

---

## 10. What Raghav Changed

Raghav had nine days. There was no time to collect new experience, so the work was about telling the same experience at its true scope.

- **Rebuilt one deep dive project:** the tracking API latency work, walked through all six layers with Meera until the trade off and hindsight layers held up.
- **Found the hidden decisions:** in four older stories. Each had a moment where Raghav had chosen between options but had never said so out loud.
- **Added the people:** the product manager, support leads and the platform team, who had been missing from every first version.
- **Ran a second mock:** on day seven. Meera's level call moved from "below" to "at, with the deep dive above".

In the real round the hiring manager spent 17 minutes on the tracking API project, then asked about a disagreement with another team and a slipped deadline. Raghav used the Redis cluster sizing argument with the platform team and a carrier integration that slipped by two weeks. The offer came at SDE 2, the level Raghav had applied for, and the debrief note shared by the recruiter said *"clear ownership of a service and sound trade offs"*.

---

## 11. Try This Today

This takes about 40 minutes and works even before you find a partner.

- **Pick one project:** your biggest from the last 18 months.
- **Write the six layers:** problem, your part, trade off, others involved, result, hindsight, one or two lines each.
- **Name one rejected option:** for every major decision in that project.
- **Score it on the level grid:** and circle any row that sits below mid level.
- **Ask a mid level friend:** to grill you on that project for 15 minutes this week.

---

## 12. Key Takeaways

- An intermediate mock is scored below, at or above level, because the real risk at mid level is a down level, not just a rejection.
- Mid level stories show a project you owned, a choice between options and work that reached beyond your own team.
- Expect a 15 minute deep dive on one project and prepare it six layers down, especially the trade off layer.
- Ask your mock partner for interruptions and a level call, not just general feedback.
- You can usually fix scope in days by telling the decisions and people that were already in your real stories.
- Next up is **Senior Engineer Mock**, which raises the bar again to influence across teams, technical direction and growing other engineers.

