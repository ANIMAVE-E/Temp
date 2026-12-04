# Uber Behavioral

*Behavioural Interview › Company-Specific Behavioral*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/uber-behavioral

Zoya had five years at a bike rental startup in Gurugram, owning the payout service that paid about 14,000 riders and partners every week. In June, Zoya reached the final rounds for an SDE II role at Uber's engineering office in Bengaluru. Two coding rounds and a design round on a surge pricing service went smoothly. The last slot was with a hiring manager.

The manager asked two things. *"Tell me about a time you acted like an owner of something that was not strictly yours."* And: *"Tell me about a bold bet you made at work."* Zoya talked for 20 minutes about the payout migration to Kafka, using "we" in almost every sentence. When the manager asked what Zoya personally decided, Zoya said, "It was a team effort, really." The bold bet story had no numbers and no moment where anything could have gone wrong.

Three weeks later the recruiter called with the result: *"Strong technically, but the panel could not see clear personal ownership or impact."* This topic explains what Uber's behavioral round looks for, where its values come from and how Zoya rebuilt the same stories for a second try.

![Map of this topic. In the centre is Uber Behavioral. Around it are six parts: what it evaluates, values shown in real actions. Where the values came from, the 2017 reset. The loop, the hiring manager round. Ownership, separating I from we. Bold bets, risk with a safety net. And Zoya's second attempt, what changed.](../images/uber-behavioral/1796017498916-55712810.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Uber's Behavioral Round Evaluates

> 💡 **In one line**
> 
> Uber's behavioral round checks whether your past actions match its stated cultural values, especially ownership, customer focus, doing the right thing and making bold but careful bets, using specific stories that the interviewer can test with follow ups.

Uber runs a two sided marketplace in real time: riders, drivers, couriers, merchants and cities, all at once. A bug in pricing or payments can hurt thousands of people within minutes, and many teams own services that other teams depend on. So Uber cares a lot about engineers who take ownership beyond their ticket, think about every side of the marketplace and move fast without being careless.

The round is not a chat about whether you like the company. It is a structured check of how you have behaved when it mattered.

---

## 2. Where Uber's Values Came From

In 2017 Uber went through a very public culture reset. The earlier list of 14 values, which included phrases like "toe stepping" and "always be hustlin'", was widely criticised. Later that year the new CEO, Dara Khosrowshahi, announced a fresh set of cultural norms written with input from employees. Knowing this history helps: Uber wants ambition, but not ambition that ignores people or rules.

| 2017 cultural norm | What a story should show |
|---|---|
| We build globally, we live locally | A solution that worked at scale but respected local needs |
| We are customer obsessed | You started from a rider, driver or merchant problem |
| We celebrate differences | You sought out and used a different view |
| We do the right thing. Period. | You chose integrity when a shortcut was easier |
| We act like owners | You fixed something beyond your own task |
| We persevere | You kept going through setbacks with a plan |
| We value ideas over hierarchy | The best idea won, even against seniority |
| We make big bold bets | You took a calculated risk with a clear upside |

> **Note**
> 
> Uber has refreshed the wording of its values on its careers pages since 2017. Read the current list on Uber's official site a week before your round. The themes of ownership, customers, integrity and bold thinking have stayed close.

---

## 3. Where It Sits in the Uber Loop

For software engineers in India, public candidate accounts describe a fairly steady shape. The behavioral weight is heaviest in the hiring manager round, though any interviewer may ask about past projects.

![The Uber interview flow in two rows. First row: an online coding test with timed problems, then a phone screen coding with an engineer, then technical rounds covering coding and design. Second row: the hiring manager round on projects and values, highlighted in yellow, then the debrief, where the level and decision are set.](../images/uber-behavioral/1796017499544-298921678.png)

*The hiring manager round carries most of the behavioral weight, and its notes also feed the level decision.*

The hiring manager round usually mixes a deep dive into one or two of your projects with values based questions. It also shapes your level. Two candidates with equal coding scores can land at different levels because one showed ownership across teams and the other only within a ticket.

---

## 4. The Questions That Map to Each Value

You will rarely hear the value named. You will hear a plain question that tests it.

| Question you may hear | Value it tests | Signal the interviewer wants |
|---|---|---|
| "Tell me about something you fixed that was not your job." | Act like owners | You noticed, acted and followed through |
| "Describe a decision driven by user data." | Customer obsessed | A real user problem and a measured result |
| "Tell me about a risky technical bet." | Big bold bets | Upside, downside and a safety net |
| "When did you push back on a senior person?" | Ideas over hierarchy | Respectful challenge backed by evidence |
| "Tell me about a time you refused a shortcut." | Do the right thing | Integrity even when it cost time |
| "Describe a project that kept failing before it worked." | Persevere | Adjusting the plan, not just trying harder |

---

## 5. The Same Question, Two Answers

Here is the question Zoya fumbled: *"Tell me about a time you acted like an owner of something that was not strictly yours."*

#### Zoya's first answer

> We migrated our payout system to Kafka because the old cron jobs were unreliable. It was a big effort and we all worked late for weeks. We coordinated with finance and the mobile team and finally it went live. It was a team effort, really, and everyone took ownership.

The interviewer cannot tell what Zoya did. The answer has no problem size, no decision and no result. "Everyone took ownership" means nobody in particular did.

#### The answer Zoya gave five months later

> In January I noticed that about 900 riders a week were getting payouts two days late. The delay came from a reconciliation job owned by the finance tech team, not my team. They had a three month backlog. I read their job's code over a weekend and found it retried failed bank calls only once a day. I wrote a fix that retried every 30 minutes with a cap, and asked their lead to review it rather than pushing it myself. We ran it on 5 percent of payouts for a week. Late payouts dropped from 900 a week to under 40, and support tickets about payments fell by 70 percent. Their team kept the change and now owns it, and I wrote the runbook so they did not depend on me.

This answer shows ownership beyond Zoya's own service, respect for the owning team, a careful rollout and a measured result for real users. It also ends by handing ownership back, which shows maturity rather than empire building.

> 💡 **Why the second answer wins at Uber**
> 
> It touches three values in one story without naming any: acting like an owner, customer focus on riders who were paid late, and doing the right thing by asking for review instead of pushing to another team's service.

---

## 6. Ownership: Separating I From We

Zoya's first answer failed mainly on pronouns. Interviewers at Uber, like most product companies, write notes about what *you* did. If every sentence says "we", there is nothing to write.

| Weak | Strong |
|---|---|
| "We decided to move to Kafka." | "I proposed Kafka after comparing it with a database queue on cost and replay." |
| "We worked with finance." | "I set up a weekly 20 minute call with the finance lead to agree on cut off times." |
| "The team fixed the bug." | "I found the root cause in the retry logic. Arjun wrote the test." |
| "It was a team effort." | "I owned the rollout plan. The team owned the consumers." |

Use "we" for the team's shared goal and "I" for your decisions and actions. Name teammates where they did real work. That is honest and still clear.

---

## 7. Bold Bets Without Recklessness

"Make big bold bets" is easy to misread. Uber learned the cost of recklessness in public. A strong bold bet story shows ambition and judgement together.

![Flow of a strong bold bet story. First row: the bet, what you proposed and why, shown in black. Then the downside, what could go wrong. Then the safety net, such as a feature flag, a pilot or a rollback, highlighted in yellow. Second row: the signal, the metric you watched, then a decision: did the data support it? If yes, scale it and share the result, highlighted in yellow. If no, stop or adjust and say what you learned.](../images/uber-behavioral/1796017500267-593925697.png)

*A bold bet story is strongest when the safety net and the stopping rule are as clear as the ambition.*

Notice that the "no" branch is still a good story. If your bet failed but you had a pilot, a metric and a stopping rule, you show exactly the judgement Uber wants. Explain what the data said and what you did next.

---

## 8. Follow Ups You Should Expect

Hiring managers tend to go deep on one project instead of wide across many. Prepare for these.

| Follow up | What a strong reply includes |
|---|---|
| "What exactly did you decide?" | One or two decisions in the first person, with the option you rejected |
| "Who else was affected?" | Every side touched: users, partners, support, other teams |
| "What could have gone wrong?" | The real risk and how you limited it |
| "How did you measure success?" | A before and after number |
| "Would you do the same at Uber's scale?" | What changes at millions of trips, such as regions or rollouts |

The last question is common for marketplace and payments roles. Show that you can think about scale and regions, not only your current system.

---

## 9. Do and Avoid

**✅ Pros**

- Do: say "I" for your decisions and name others for their parts.
- Do: mention every side of the marketplace your work touched.
- Do: pair every bold bet with its safety net and stopping rule.
- Do: keep one integrity story where you chose the slower right path.

**❌ Cons**

- Avoid: "it was a team effort" as the answer to an ownership question.
- Avoid: risk stories that sound like luck with no rollback plan.
- Avoid: stories that only cover engineers and ignore users or partners.
- Avoid: quoting Uber's values word for word in your answers.

---

## 10. What Zoya Changed

Zoya did not look for new experiences. Over four weekends Zoya rewrote the old ones.

1. **Mapped six stories to the values:** the payout retry fix for ownership, a rider survey that changed the payout schedule for customer focus, and four more.
2. **Rewrote every story with "I" for decisions** and named teammates for their parts.
3. **Rebuilt the Kafka story as a bold bet** with its pilot on one city, the lag metric watched and the rollback plan.
4. **Practised the scale follow up** for each story: what would change at ten times the riders or across regions.

Five months later Zoya interviewed for a payments team at Uber in Bengaluru. The hiring manager asked about ownership and a time Zoya disagreed with a senior engineer. Zoya used the payout retry story and the Kafka decision. The manager spent 15 minutes on the retry fix alone, asking why Zoya asked for review instead of merging. The offer came at SDE II, with feedback mentioning "clear ownership across team boundaries".

---

## 11. Try This Today

Take your best project story and test it against Uber's lens. It takes about 20 minutes.

- **Count your pronouns:** write the story out and underline every "we". Change each one that hides a decision you made.
- **List every side:** riders, drivers, merchants, support, other teams. Who did your work affect?
- **Find the risk:** what could have gone wrong, and what safety net did you use?
- **Add one number:** before and after, for the people affected.
- **Answer the scale question:** what would change if this ran in 70 countries?

---

## 12. Key Takeaways

- Uber's behavioral round checks your actions against its values, mainly in the hiring manager round.
- The 2017 culture reset explains why Uber wants ambition together with integrity.
- Ownership answers need "I" for your decisions, not "it was a team effort".
- Bold bet stories must show the safety net, the metric and the stopping rule.
- Show every side of the marketplace your work touched and be ready for the scale follow up.
- Next up is **Netflix Culture Questions**, which covers how Netflix's culture memo shapes its interviews.

