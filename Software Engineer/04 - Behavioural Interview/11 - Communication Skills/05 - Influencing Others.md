# Influencing Others

*Behavioural Interview › Communication Skills*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/influencing-others

Payal had four years as a backend engineer at a food delivery company in Gurugram. The on call rotation was miserable. Across five services owned by four teams, the pager went off about 140 times a month, and Payal's own count showed that more than 100 of those pages needed no action at all. People slept badly, real alerts got ignored and two engineers had quit that year, both mentioning on call in their exit chats.

Payal had an idea: replace the noisy CPU and error count alerts with a small set of alerts tied to what customers actually felt, like failed orders and slow checkout. Payal was not a lead and did not manage any of the four teams. The first attempt was a twelve page document sent to the whole engineering group. It got three emoji reactions and one comment from a senior lead: *"Good thought, not this quarter."*

Six months later, the noisy pages were down to 38 a month and three of the four teams had moved to the new alerts. Nothing about Payal's title had changed. What changed was the approach. And when an interviewer later asked, *"Tell me about a time you convinced people to adopt an idea you had no authority to enforce,"* that change was the whole answer.

![Map of this topic. At the top is the black header node, influencing others. Below it are six parts. What influence means, buy in without authority. How it spreads, through data, an ally and a pilot. Who you convince, what each person needs. Weak versus strong answer, the same idea told twice. When people say no, reading the objection. And Payal's alert cleanup, what changed.](../images/influencing-others/1796017081518-410781756.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Interviewers Mean by Influence

> 💡 **In one line**
> 
> Influencing others means getting people who do not report to you to change what they do, because you made the change clearly worth it for them, not because anyone ordered it.

Almost every engineer above the junior level needs this skill. You will want a teammate to adopt a library, another team to change an API, a product manager to fund tech debt or a senior engineer to rethink a design. In none of these cases can you simply tell them to do it.

That is why interviewers ask about it even for individual contributor roles. A candidate who can only get things done through a manager's authority does not scale. A candidate who can win people over with evidence and patience does.

---

## 2. Influence Is Not Authority or Pressure

Some candidates tell influence stories that are really stories about pressure. Interviewers notice the difference quickly.

| Approach | What it looks like | How it scores |
|---|---|---|
| Authority | "My manager told the team to use my design." | Weak, because the manager did the influencing |
| Pressure | "I kept raising it in every meeting until they gave in." | Weak, because it costs trust |
| Going around people | "I went to their director directly." | Risky unless you tried with them first |
| Evidence | "I showed them three weeks of page data." | Strong |
| Shared goal | "I showed how it helped their own target." | Strong |
| Proof by pilot | "We tried it on my service first and shared the results." | Very strong |

The best stories use the last three together. Evidence opens the door, a shared goal gives the other person a reason to care, and a pilot removes the fear that the idea will break something.

---

## 3. Real Questions and the Follow Ups Behind Them

- "Tell me about a time you convinced a team to adopt something new."
- "Describe a time you had to get buy in from people more senior than you."
- "Tell me about an idea of yours that others initially rejected."
- "How did you get another team to prioritise work that mattered to you?"

| Follow up | What it is checking |
|---|---|
| "Who was the hardest person to convince, and why?" | Whether you understood the other side |
| "What did you change in your idea because of feedback?" | Whether you listen or just push |
| "How did you know they really bought in?" | Real adoption versus polite agreement |
| "What if they had still said no?" | Whether you can disagree and commit |
| "Who got credit?" | Whether you share wins |

> **Note**
> 
> Amazon's Leadership Principles include **Have Backbone; Disagree and Commit**, and Google publicly describes looking for **emergent leadership**, meaning stepping up to lead when needed without a formal role. Influence stories are how interviewers at both companies collect that evidence.

---

## 4. How an Idea Actually Spreads

Payal's first attempt skipped straight to the end: a big document asking everyone to change at once. The second attempt followed a slower path that works far more often.

![Six steps of influence in two rows. Top row: notice a problem you feel daily. Gather data, numbers not opinions. Find one ally and test the idea privately, highlighted in yellow. Bottom row: run a small pilot on your own team first, also highlighted in yellow. Share the results and credit everyone involved. Wider adoption, where others ask to join, shown in black as the outcome.](../images/influencing-others/1796017082122-681168474.png)

*Ideas rarely spread from one big pitch. They spread from data, one ally and a small pilot that others can see working.*

The two yellow steps matter most. A private conversation with one ally lets you find the weak spots in your idea before anyone senior hears it. A small pilot turns an argument into a result. Once a result exists, you are no longer asking people to trust you. You are asking them to look at a graph.

---

## 5. Know Who You Are Convincing

Different people say yes for different reasons. Before you pitch, ask what this person is measured on and what they are afraid of.

| Person | Usually cares about | What tends to move them |
|---|---|---|
| Peer engineer | Less toil, cleaner code, not extra work | A working example and an easy first step |
| Tech lead of another team | Their roadmap and reliability | Low risk, a rollback plan, your help with the change |
| Engineering manager | Delivery dates, attrition, on call health | Numbers on time saved or people retained |
| Product manager | User impact and launch dates | A link to a user metric they already track |
| Senior or principal engineer | Long term design soundness | A written proposal that answers hard questions |

In Payal's case, the senior lead who wrote "not this quarter" was not against the idea. That lead was measured on a migration deadline and could not spare anyone. Once Payal offered to make the alert changes personally for that team's first service, the objection disappeared.

---

## 6. The Same Idea, Two Answers

The question: *"Tell me about a time you got buy in for an idea without having authority."*

#### A weak answer

> I noticed our alerting was not great, so I proposed a better system. Initially people were resistant to change, which is natural. But I communicated the benefits clearly and kept following up, and eventually the teams adopted it. It improved our on call experience a lot. I think influencing is about patience and good communication.

There is no number, no person, no objection, no pilot and no result. "People were resistant" and "communicated the benefits" could describe any project at any company. The interviewer learns nothing about how this candidate actually influences anyone.

#### A strong answer

> Last year our on call got about 140 pages a month across five services, and I counted that over 100 needed no action. I wrote a long proposal to move to alerts based on failed orders and checkout latency, and it went nowhere. A senior lead said not this quarter. So I changed approach. I first asked one friend on the payments team to poke holes in the idea over lunch, and dropped two parts that did not hold up. Then I moved only my own service to the new alerts for four weeks. Noisy pages for it fell from 31 to 6 and we missed no real incident. I shared a one page summary with the graph and named the two engineers who helped. Payments asked to try it next. For the senior lead's team, I offered to do the alert changes myself because they were busy with a migration. Within six months three of four teams had moved, and total noisy pages dropped to 38 a month. The fourth team still uses the old setup for a legacy service, and I think that was a fair call.

The strong answer shows a failed first attempt, a changed method, a private ally, a pilot with numbers, shared credit, removed objections and an honest note about the team that did not switch. Every piece answers a follow up before it is asked.

> 💡 **Why the failed first attempt helps**
> 
> Interviewers trust influence stories more when the first try did not work. It proves the idea met real resistance and shows that you adjusted your method instead of pushing harder. A story where everyone agreed at once sounds like there was nothing to influence.

---

## 7. When People Still Say No

A strong candidate does not treat every no the same way. The skill is to find out what kind of no it is.

![Decision flow for handling a no. It starts with: they say no. Then ask, what is the real objection? If it is doubt, they are not convinced, so bring data or a pilot. If it is risk, they fear breakage, so shrink the change and add a rollback. If it is priority, they have no time now, so tie it to their goal. All three lead to a second question: still no after a fair hearing? If yes, disagree and commit and back their call fully. If no, you have buy in and move together.](../images/influencing-others/1796017082815-806846384.png)

*Most objections are about doubt, risk or priority. Each one needs a different response, and sometimes the right answer is to commit to their call.*

The last branch matters in interviews. If the answer is still no after you gave it a fair hearing, the mature move is to accept it and support the decision. Saying "I respected the call, and here is how I helped the chosen approach succeed" is a strong signal. Saying "they were wrong and later realised it" with a smug tone is not.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: quiet engineers with good data often influence more than loud ones.
- Reality: changing your idea after feedback makes it stronger and wins more people.
- Reality: a small pilot on your own work is often more persuasive than any slide deck.
- Reality: giving others credit makes them want to back your next idea too.

**❌ Cons**

- Myth: influence is about being confident and persuasive in meetings.
- Myth: if you change your idea, you have lost the argument.
- Myth: you need a perfect proposal before telling anyone.
- Myth: taking full credit shows leadership.

---

## 9. How Payal's Idea Spread

Looking back, Payal's second attempt had five clear moves.

1. **Counted the problem.** Three weeks of page logs, tagged by hand as action needed or not.
2. **Tested the idea with one ally** on the payments team, and cut the two weakest parts.
3. **Ran a pilot on Payal's own service** for four weeks, with a clear rule to switch back if a real incident was missed.
4. **Shared a one page result** with a single graph, and named the people who helped.
5. **Removed each team's specific blocker:** offering hands on help to the busy team and a rollback plan to the cautious one.

Noisy pages fell from about 140 to 38 a month. Nobody on the rotation quit over on call in the following year. The engineering manager asked Payal to present the approach at the quarterly engineering review.

In the interview at a product company in Bengaluru, the hardest follow up was: *"What about the fourth team?"* Payal answered honestly that the legacy service was being retired, so moving it was not worth their time, and that Payal agreed with that. The feedback later mentioned "influence through evidence, with good judgement about when to stop pushing". The offer followed.

---

## 10. Try This Today

This takes about 20 minutes.

- **Pick one idea you pushed:** a tool, a process, a design choice or a fix that needed other people to change.
- **Write the first reaction:** who said no or ignored it, and what they actually said.
- **Name the real objection:** was it doubt, risk or priority?
- **Write what you changed:** in the idea or in your approach, after that first reaction.
- **Add the result in numbers:** how many teams, people or services adopted it, and what improved.

If you cannot fill in the second line, your story may not involve real influence yet. Pick one where someone pushed back.

---

## 11. Influence Stories at Different Levels

| Level | A good scope for the story | Example |
|---|---|---|
| Fresher or 0 to 2 years | Your own team or project group | Getting teammates to adopt a test setup you built |
| 2 to 5 years | Across one or two teams | Getting another team to change an API contract |
| 5 plus years | Across an org or with senior leaders | Changing how several teams plan or measure reliability |

Match your story to the level you are interviewing for. A senior candidate with only a within team story will be asked for a bigger one.

---

## 12. Key Takeaways

- Influence means changing what people do without the power to order it.
- Evidence, a shared goal and a small pilot beat pressure and long proposals.
- Find out what each person is measured on and what they fear before you pitch.
- A failed first attempt and a changed approach make your story more believable.
- If the answer stays no after a fair hearing, disagree and commit.
- Next up is **Process Improvements**, which covers how to talk about changing the way a team works and proving it made things better.

