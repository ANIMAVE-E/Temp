# Influencing Decisions

*Behavioural Interview › Managerial & Senior Engineer Questions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/influencing-decisions

Isha had nine years of backend experience and was a senior engineer at a travel booking company in Gurugram with 14 backend teams. Over the years the teams had picked three different message queues. Two engineers spent most of their week keeping all three alive, the company paid about ₹18 lakh a year in extra infrastructure and support, and queue problems caused about seven incidents a quarter. Isha wanted the company to standardise on one platform for new event streams.

The first attempt failed. Isha posted a long message in the architecture channel and presented a slide deck at the monthly architecture review. The payments lead objected in the meeting, worried about migrating a system that moved money, and the decision was deferred. Two months passed with nothing. Around the same time, at a staff engineer loop for a product company in Bengaluru, Isha was asked, *"Tell me about a time you influenced a technical decision beyond your team."* Isha told a story about convincing the team to adopt a stricter linter. The feedback: *"Thoughtful, but the scope of influence looked team level."*

That feedback made the gap clear. Org level influence is a different skill from convincing your own team. This topic explains how interviewers judge it and how Isha got the queue decision made the second time.

![Map of this topic. At the top is the black header node, influencing decisions. Below it, inside a dashed box, are six parts in two rows. Top row: org level influence, beyond your own team. How decisions get made, through a doc, pre wiring and a review. Doors and risk, whether a change is reversible. Bottom row: two answers, team scope versus org scope. When it goes against you, disagree and commit. And Isha's queue decision, what changed.](../images/influencing-decisions/1796017422139-303280263.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Org Level Influence Means

> 💡 **In one line**
> 
> Influencing a decision at the org level means getting several teams, who do not report to you and have their own priorities, to agree on a technical direction, and then making sure that direction actually happens.

Two parts of that line matter. The first is **several teams**. Convincing your own team is useful, but it is a mid level skill. The second is **actually happens**. A decision that is approved in a meeting and then ignored is not influence. Interviewers at senior and staff loops listen for both.

---

## 2. Team Level Versus Org Level

The same question can be answered with stories of very different scope. Interviewers notice the scope before anything else.

|  | Team level story | Org level story |
|---|---|---|
| Who you convinced | Your own teammates and lead | Leads and managers of other teams |
| What was at stake | How your team writes or ships code | A shared platform, standard or architecture |
| Main tools | A conversation, a quick demo | A written proposal, one to one meetings, a review forum |
| Main resistance | Habit and taste | Competing roadmaps, risk, ownership |
| Proof it worked | Your team adopted it | Other teams adopted it and a metric moved |

Isha's linter story sat in the left column. The queue story, once it worked, sat firmly in the right one.

---

## 3. The Questions You Will Hear

- "Tell me about a time you influenced a technical decision beyond your team."
- "Describe a time you changed the direction of a project you did not own."
- "Tell me about a proposal of yours that was rejected. What did you do next?"
- "How do you get buy in for a change that costs other teams effort?"
- "Tell me about a time you disagreed with a decision made above you."

At Amazon these often map to Leadership Principles such as **Have Backbone; Disagree and Commit** and **Think Big**. At other companies they usually appear in the hiring manager round or a cross team interview at senior and staff levels.

---

## 4. How Org Decisions Actually Get Made

Big technical decisions are rarely made in the meeting where they are announced. They are shaped before it. A strong story shows that you understand this path.

![The path of an org level decision, in two rows. Top row: name the decision and who owns it. Then, in yellow, write the options doc with three options and real costs. Then, in yellow, pre wire one to one to hear objections early. Bottom row: the review forum, with no surprises in the room. Then a decision record of what, why and who agreed. Finally the black node, follow through, measure and report.](../images/influencing-decisions/1796017422808-828363170.png)

*The review meeting is the middle of the process, not the start.*

Many companies use a written proposal for this, often called an RFC or a design doc, and record the result in an architecture decision record. The names vary. What interviewers want to hear is that you wrote the options down with honest trade offs, spoke to the people most affected before the meeting and stayed with the decision after it was made.

| Step | What Isha did the first time | What Isha did the second time |
|---|---|---|
| Proposal | A slide deck saying one queue is better | A doc with three options, costs and risks |
| Before the meeting | Nothing | One to one calls with five team leads |
| Biggest objector | Heard the payments concern live in the room | Met the payments lead first and changed the plan |
| After the meeting | Waited for someone to act | Wrote the decision record and a migration tracker |

---

## 5. One Way Doors and Two Way Doors

In the 2015 letter to Amazon shareholders, Jeff Bezos described two types of decisions: ones that are almost impossible to reverse, like walking through a one way door, and ones that can be undone, like a two way door. The idea is now common in engineering teams, and it is very useful for influence.

![Decision flow for a change across many teams. The black node, proposed change across many teams, leads to a grey question: can it be undone cheaply later? If yes, it is a two way door, shown in yellow, handled with a time boxed trial, so you decide fast and review after one quarter. If no, it is a one way door that needs a deeper doc and a prototype, so you decide slowly with a wider review and an exit plan. Both paths lead to the final black node, shrink the door, for example by starting with new services first.](../images/influencing-decisions/1796017423458-834125077.png)

*People agree faster when the door is smaller and easier to walk back through.*

Isha's first proposal sounded like a one way door: every team would migrate. The second version made it a two way door. Only new event streams would use the chosen platform, existing systems could stay, and payments was exempt for two quarters. The objection disappeared because the risk did.

> 💡 **The key move**
> 
> When people resist a big change, ask what would make it smaller and reversible. A trial on new services, an opt out for the riskiest team or a review date often turns a firm no into a yes.

---

## 6. The Same Question, Two Answers

The question: *"Tell me about a time you influenced a technical decision beyond your team."*

#### Isha's first answer

> I strongly believe in good engineering practices, so I convinced my team to adopt a stricter linter. Some people were not happy at first, but I explained the benefits and showed them examples. In the end everyone agreed and our code quality improved a lot.

It is honest, but the scope is one team, there is no number, and "I explained the benefits" says nothing about how the resistance was handled.

#### Isha's answer at the next loop

> Last year our 14 backend teams were running three different message queues, which cost us about ₹18 lakh a year extra and around seven incidents a quarter. My first proposal at the architecture review failed because the payments lead, rightly, did not want to migrate money flows. So I rewrote it as a doc with three options and their costs, and met five team leads one to one before the next review. With payments, I agreed they were exempt for two quarters and that only new event streams would move. The proposal was approved in three weeks. I wrote the decision record and ran a monthly migration tracker. Nine months later, 9 of the 14 teams were on the one platform, and queue incidents were down to two a quarter.

The strong answer shows org scope, a real failure, a changed approach, a concession to the biggest objector and follow through with numbers. Each part invites a good follow up.

---

## 7. Follow Ups and What They Check

| Follow up | What they are checking |
|---|---|
| "Who actually owned the decision?" | Whether you understood how decisions are made at your company |
| "What was the strongest argument against you?" | Whether you understood the other side fairly |
| "What did you give up to get agreement?" | Whether you can trade, not just push |
| "How did you make sure teams actually moved?" | Follow through after the approval |
| "What would have happened if it was rejected again?" | Maturity and willingness to commit to another path |

The second follow up is where many candidates slip. If you cannot state the other side's case in a way they would agree with, the interviewer assumes you won by pressure or luck.

---

## 8. When the Decision Goes Against You

Not every influence story ends with a yes, and interviewers know that. A story where the org chose another path can still score well if you argued with data, accepted the call and then helped it succeed. That is the spirit of disagree and commit.

What scores badly is quiet resistance: agreeing in the meeting and then slowing the work down, or telling the story years later as proof that everyone else was wrong.

---

## 9. Do vs Avoid

**✅ Pros**

- Do pick a story where several teams or a shared platform were affected.
- Do name the decision owner and the strongest objector.
- Do show what you changed in the proposal to earn agreement.
- Do describe the written doc, the one to one meetings and the review.
- Do end with adoption numbers and a metric that moved.

**❌ Cons**

- Avoid team level stories when the role is senior or staff.
- Avoid making the objector sound foolish or political.
- Avoid stories that end at the approval meeting.
- Avoid claiming you alone changed the whole company.
- Avoid influence by escalation as your main lever.

---

## 10. What Isha Changed

After the staff loop feedback, Isha took the queue proposal up again and changed five things.

1. **Found the real decision owner:** the head of platform, not the architecture review itself.
2. **Rewrote the deck as a doc** with three options, the ₹18 lakh cost, incident data and the risks of each choice.
3. **Met five team leads one to one** before the review, starting with the payments lead.
4. **Shrank the door:** new event streams only, payments exempt for two quarters, review after one quarter.
5. **Owned the follow through** with a decision record and a monthly tracker shared with all 14 teams.

The proposal was approved within three weeks. A few months later, at a staff engineer loop with a SaaS product company in Bengaluru, Isha told the full story, including the first failure. The interviewer spent ten minutes on follow ups about the payments concession. The offer came through, and the feedback called out *"org level influence with clear follow through"*.

---

## 11. Try This Today

Spend 20 minutes on one org level decision story.

- **Pick a decision:** one that touched at least two teams, a shared service or a common standard.
- **Write the people:** the decision owner, two key supporters and the strongest objector.
- **Write the turn:** what you changed in the proposal to get agreement.
- **Write the proof:** how many teams adopted it and one metric that moved.
- **Practise the hard follow up:** state the objector's argument in one sentence they would accept.

---

## 12. Key Takeaways

- Org level influence means several teams agreed and the decision actually happened.
- Decisions are shaped before the meeting, through a written doc and one to one conversations.
- Making a change smaller and reversible often turns a firm no into a yes.
- Strong answers name the objector fairly and show what you gave up.
- Next up is **Driving Technical Vision**, which moves from winning one decision to setting a direction that guides many decisions over years.

