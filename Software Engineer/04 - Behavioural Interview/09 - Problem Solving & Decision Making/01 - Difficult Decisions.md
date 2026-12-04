# Difficult Decisions

*Behavioural Interview › Problem Solving & Decision Making*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/difficult-decisions

Simran was a tech lead at a lending startup in Gurugram, five years into the job, running a team of six engineers. In the behavioral round at a large product company, the interviewer asked, *"Tell me about the most difficult decision you have made at work."* Simran described choosing PostgreSQL over MongoDB for a new loans ledger, with a clean list of reasons about transactions and joins.

The interviewer listened and then said, kindly but clearly, *"That sounds like it had a fairly obvious right answer. Was there a moment where you genuinely did not know what to do?"* Simran had one. But it was messy, it involved a choice that could have gone badly, and Simran had never practised telling it. The answer came out scattered, and the feedback later said "decision making signal unclear".

The story Simran should have told was about a launch two weeks away, a bug that might double approve loans, and ₹40 lakh of festival season business on the line. This topic shows how to structure a story around a hard call that had no clearly right answer, so the interviewer sees your judgement instead of your luck.

![Map of this topic. At the top is the topic header, Difficult Decisions. Below it are six parts in two rows. Top row: what makes it hard, no clearly right answer. What is scored, judgement not luck. Story shape, stakes, options, call and result. Bottom row: options laid out fairly, what each one costs. One way or two way, how reversible is it. And Simran's launch call, what changed.](../images/difficult-decisions/1796017085364-372834028.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Difficult Decision Story Is

> 💡 **In one line**
> 
> A difficult decision story shows a moment where every option had a real cost, and walks the interviewer through how you weighed those costs, made the call, limited the risk and lived with the result.

The key phrase is **every option had a real cost**. If one choice was clearly better, the decision may have been a lot of work, but it was not difficult. Interviewers want to see how you think when the data does not settle the question for you.

This question comes in many forms: "Tell me about a tough call you had to make", "Describe a decision you made without enough data", "Tell me about a time you had to choose between two good options". They all test the same thing.

---

## 2. What Makes a Decision Truly Difficult

Before picking a story, check that it is actually hard. Use this table as a filter.

| Sign | Looks hard but is not | Truly difficult |
|---|---|---|
| Options | One option was clearly better after research | Two or three options, each with a serious downside |
| Data | You gathered enough data and it pointed one way | Data was missing, late or contradictory |
| People | Everyone agreed after a meeting | Smart people disagreed, and someone was unhappy with the call |
| Stakes | Little would change either way | Money, users, deadlines or people's work depended on it |
| Time | You had weeks to decide calmly | You had to decide before you felt ready |

A good story usually has at least three of the five signs from the right column. Simran's database choice had none. The launch decision had all five.

---

## 3. What the Interviewer Is Scoring

Nobody expects you to have made the perfect call. Interviewers score the quality of your thinking, which is visible even when the outcome was mixed.

| Signal | What it sounds like in a strong answer |
|---|---|
| Clear framing | "The real question was whether a 1 in 20,000 risk was acceptable for a launch." |
| Fair view of options | "Delaying was the safer choice and our risk team preferred it, for good reasons." |
| Explicit criteria | "I ranked customer money first, the partner deadline second, team load third." |
| Owning the call | "I made the decision and told my manager I would answer for it." |
| Limiting the downside | "I capped volume so the worst case stayed small." |
| Honest review | "I would make the same call, but I would bring risk in two days earlier." |

Many companies say this out loud. Amazon's Leadership Principles include **Are Right, A Lot**, which talks about good judgement and seeking diverse views, and **Bias for Action**, which says many decisions are reversible and do not need extensive study. A good hard call story touches both: you thought carefully and you still acted.

---

## 4. The Shape of a Hard Call Story

STAR still works here, but the Action part needs more structure, because the decision itself is the action. Use this six step shape.

![Six steps of a difficult decision story in two rows. Top row from left to right: stakes, what was at risk. Options, two or three real choices. What you weighed, the criteria in order, highlighted in yellow. Bottom row: the call, what you chose and why, highlighted in yellow. Risk control, how you limited the downside. Result, and what you would revisit, shown as the final outcome.](../images/difficult-decisions/1796017086173-821496334.png)

*Most of the score comes from the two yellow steps: what you weighed and why you chose what you chose.*

- **Stakes:** one or two sentences. What would go wrong, for whom, and how much.
- **Options:** name each real option and its cost. Two or three is the right number.
- **What you weighed:** the criteria, in the order you ranked them. This is where judgement shows.
- **The call:** what you chose, said plainly, with the one main reason.
- **Risk control:** what you did to make the chosen path safer.
- **Result:** what happened, with numbers, and what you would revisit.

Keep the stakes and options short. Candidates often spend two minutes on background and twenty seconds on the decision, which is exactly backwards.

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you had to make a difficult decision with no clear right answer."*

#### A weak answer

> We were about to launch and found a bug. It was a tough situation because there was pressure from business. We discussed as a team and decided to go ahead with some precautions, and the launch went well. It taught me how to balance business and tech.

There is a decision somewhere in here, but nobody can see it. What was the bug? What were the options? Who decided? What precautions? "We discussed and decided" hides the one thing the interviewer wants to score.

#### Simran's strong answer

> Two weeks before we launched loans with a new bank partner last October, I found a race condition in our eligibility service. Under heavy load it could approve the same application twice, roughly once in 20,000 requests. Fixing it properly needed about three weeks. Delaying meant missing the Diwali window, around ₹40 lakh of expected disbursals, and our risk team preferred a delay. I ranked the options by worst case for customers first, then partner trust, then team load. I chose to launch on time but capped daily approvals at 5,000 behind a flag, so the expected number of double approvals was close to zero, and I wrote a nightly job that matched every approval against disbursals so any duplicate would be caught within 24 hours. I took the plan to my manager and the risk head myself and said I owned it. We launched on time, the job caught zero duplicates in 19 days, and the real fix shipped in week three. Looking back I would make the same call, but I would have involved risk on day one instead of day four.

This answer names the stakes in numbers, shows that the other side had a good point, ranks the criteria, owns the call and shows how the downside was limited. The last line is an honest review, which interviewers value a lot in this question.

> 💡 **Why the strong answer works**
> 
> It makes the interviewer feel the difficulty. When you admit that delaying was a reasonable choice and someone you respect preferred it, your decision stops sounding obvious and starts sounding like judgement.

---

## 6. Laying Out the Options Fairly

The fastest way to make a hard call sound easy is to describe the other options badly. Show each option at its best, then say why you still did not pick it. Here is how Simran laid them out while preparing.

| Option | Best case | Worst case | Why chosen or not |
|---|---|---|---|
| Delay three weeks | Zero risk of double approval | Miss Diwali, about ₹40 lakh, partner loses trust | Safe but expensive, the cost was certain |
| Launch fully on time | Full festival volume | Duplicate loans at scale, partner audit | Worst case was unacceptable |
| Launch capped with checks | Most of the festival volume | A handful of duplicates caught within a day | Chosen, it kept the worst case small and fixable |

You will not say this table out loud in the interview. But building it before the interview gives you a crisp sentence for each option and stops you from sounding one sided.

---

## 7. One Way Doors and Two Way Doors

A useful idea to bring into this answer comes from Amazon's public shareholder letters: some decisions are **one way doors**, hard or impossible to undo, and others are **two way doors**, which you can walk back through if they go wrong. Showing that you thought about reversibility is a strong signal at any company.

![A decision flow about reversibility. At the top is the question: can the decision be undone cheaply? If yes, it is a two way door: decide fast and set a check. If no, it is a one way door: slow down and gather data. If partly, highlighted in yellow, make it reversible: cap it, flag it or pilot it. All three paths lead to the same final step: commit and review on a date you set.](../images/difficult-decisions/1796017087037-479706998.png)

*The best hard calls often turn a one way door into a two way door before walking through it.*

Simran's real skill in that story was the yellow path. A full launch was a one way door, because duplicate loans cannot be quietly undone. By capping volume and adding a nightly check, Simran turned it into something much closer to a two way door. Saying this in one sentence during the interview shows you understand the mechanism behind good decisions, not just the outcome.

> **Note**
> 
> Do not drop the phrase "two way door" just to sound informed. Use the idea only if it truly shaped your decision, and explain it in your own words.

---

## 8. Follow Ups You Should Expect

| Follow up | What they are really checking |
|---|---|
| "Who disagreed with you, and what did you do about it?" | Whether you listened or just overruled |
| "What data did you wish you had?" | Whether you knew the limits of your information |
| "What would have made you change your mind?" | Whether you had a clear trigger to reverse |
| "Was this your call to make?" | Ownership and knowing your scope |
| "If it had gone wrong, what then?" | Whether you had a plan B ready |
| "Would you make the same call today?" | Honest reflection, not defensiveness |

The third one is the hardest. A strong answer has a concrete trigger: "If the nightly job had found even one duplicate in the first three days, I would have turned the flag off and taken the delay." That sentence tells the interviewer you decided with your eyes open.

---

## 9. Do This, Avoid That

**✅ Pros**

- Do pick a decision where at least two options were genuinely reasonable.
- Do say who disagreed and give their view a fair hearing.
- Do name your criteria and the order you ranked them in.
- Do say "I decided" when it was your call, and own it.
- Do share what you would revisit, even if the result was good.

**❌ Cons**

- Avoid stories where the right answer was obvious after a bit of research.
- Avoid "we discussed and decided" without showing your own part.
- Avoid painting the other option as foolish.
- Avoid judging the decision only by its outcome, luck is not judgement.
- Avoid spending more time on background than on the decision itself.

---

## 10. What Simran Changed

After the rejection, Simran treated decision stories as their own category instead of reusing technical stories.

1. **Listed every real dilemma** from five years of work and kept only the four that passed at least three signs in the difficulty table.
2. **Built an options table** for each one, with best case, worst case and the reason chosen or not.
3. **Wrote the ranked criteria** as one sentence per story, so the judgement part was always crisp.
4. **Added a change of mind trigger** for each decision, the condition that would have reversed it.
5. **Practised with a colleague** who played the risk head and argued for the other option every time.

Five months later Simran interviewed for an engineering manager role at a fintech company in Bengaluru. The hiring manager asked about a decision made without enough data. Simran told the launch story in under three minutes, then handled four follow ups, including "what would have made you change your mind?". The offer came a week later, and the feedback said "thoughtful, owns decisions, and balances risk with speed".

---

## 11. Try This Today

Spend 20 minutes on one decision from your own work.

- **Pass the filter:** check your decision against the five signs. Keep it only if at least three apply.
- **Fill the options table:** two or three options, each with a best case, worst case and reason.
- **Rank your criteria:** write one sentence: "I ranked X first, then Y, then Z."
- **Write your trigger:** what result would have made you reverse the call?
- **Say it out loud:** stakes in 20 seconds, options in 30, decision and risk control in 60, result in 30.

If you cannot fill the worst case for the option you rejected, you probably have not thought about it fairly yet. Fix that before the interview does it for you.

---

## 12. Key Takeaways

- A difficult decision is one where every option had a real cost, not one that just took effort.
- Interviewers score your framing, criteria, ownership and risk control, not whether you got lucky.
- Use the shape: stakes, options, what you weighed, the call, risk control, result.
- Describe the options you rejected at their best, and name who disagreed.
- Show how you made a one way door more reversible, and what would have made you change course.
- Next up is **Ambiguous Problems**, which covers stories where the requirements or scope were unclear from the start.

