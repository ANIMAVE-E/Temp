# Taking Responsibility

*Behavioural Interview › Ownership & Accountability*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/taking-responsibility

Bhavna had five years of experience and was an SDE 2 at a digital lending company in Pune. The app served about 9 lakh borrowers. One Thursday evening Bhavna changed the query that decided who gets an EMI overdue reminder, to fix a timezone bug. The change missed one join. At 9 AM the next morning, 48,000 borrowers who had already paid received a message saying their EMI was overdue and a late fee of ₹500 would apply.

By lunch the support team had 2,300 tickets. In the incident call with the engineering head, Bhavna's first words were, "The staging data didn't have paid loans, so QA couldn't have caught this." It was true, and it was also the wrong first sentence. A year later, interviewing at a product company in Bengaluru, Bhavna was asked to describe a mistake. Bhavna told this story the same way, starting with staging data. The feedback said: *"Explained the incident well, but did not take clear personal ownership."*

This topic is about that gap. Taking responsibility is not about feeling bad or apologising more. It is about the order of your words, the speed of your actions and what you leave behind. Bhavna's story runs through the whole lesson, including how it ended.

![Map of this topic. At the top is the black header, taking responsibility. Below it are six parts in two rows. What it means, I did it and here is the fix. Two answers, deflect versus own. Why they probe, trust and self awareness. Saying it in the room, to your team and leadership. Deflection patterns, phrases that give it away. And Bhavna's next loop, what changed.](../images/taking-responsibility/1796017143222-702139078.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Taking Responsibility Means

> 💡 **In one line**
> 
> Taking responsibility means saying clearly that your action caused the problem, before anyone has to find it out, and then doing the work to limit the damage and make sure it cannot happen the same way again.

There are three parts here, and interviewers listen for all three. The **admission**: you say "I" and name what you did. The **repair**: you act to contain the impact on users and teammates. The **prevention**: you change something in the system, not just your own carefulness.

Context still matters. Bhavna was right that staging lacked paid loans. But context belongs after the admission, as part of the root cause, never as the opening line. The order is the whole difference between owning and deflecting.

---

## 2. Why Interviewers Push on Mistakes

Every engineer makes mistakes. Companies are not checking whether you have made one. They are checking what you do in the first hour after you realise it, because that decides how much damage a mistake does to the team.

| Company | What it is publicly known to value | How the question often sounds |
|---|---|---|
| Amazon | **Earn Trust**, which asks leaders to be vocally self critical even when it is awkward or embarrassing | "Tell me about a time you made a mistake. How did you handle it?" |
| Netflix | Candour and taking responsibility, described in its public culture memo | "Tell me about feedback you gave yourself after something went wrong." |
| Google | Googleyness, which includes humility and owning your errors | "Describe a time you were wrong about something important." |
| Indian product companies | People who raise problems early instead of hiding them | "What is the biggest production issue you caused?" |

> **Note**
> 
> A candidate who says "I can't think of a real mistake" usually scores lower than one with a serious mistake owned well. No mistakes reads as either low self awareness or very little responsibility.

---

## 3. Phrases That Give Deflection Away

Most candidates do not lie. They deflect through small word choices without noticing. Interviewers are trained to hear these.

| What candidates say | What the interviewer hears | A better way to say it |
|---|---|---|
| "Mistakes were made in the release." | Nobody did anything, it just happened | "I shipped a query change without testing paid loans." |
| "We missed a case." | Hiding inside the team | "I missed a case, and my reviewer and I both did not catch it." |
| "QA should have caught it." | Blame passed to another team | "Our staging data was thin, and I did not check that before shipping." |
| "My only mistake is that I work too hard." | Rehearsed and dodging the question | Any real mistake with a real cost |
| "I felt terrible, I couldn't sleep." | Focus on feelings, not repair | "I rolled it back in 20 minutes, then called support." |

The fix is simple to describe and hard to do under pressure: start with **I**, name the action, then give context.

---

## 4. The Same Question, Two Answers

The question Bhavna was asked: *"Tell me about a time you made a mistake that affected users."*

#### Bhavna's first answer

> We had an incident where reminder messages went to the wrong borrowers. The root cause was that our staging environment did not have realistic data, so QA could not catch the issue. Also the change was reviewed and approved. Once we found out, the team fixed it quickly and we improved our staging data after that.

Count the people in this answer. Staging, QA, the reviewer and "the team" all appear. Bhavna does not. The interviewer cannot tell who wrote the change, who noticed, who fixed it or what Bhavna learned. Every true fact is arranged to point away from the speaker.

#### The answer Bhavna gave in the next loop

> Last June I changed the query that picks borrowers for EMI overdue reminders. I missed a join on the payments table, and at 9 AM the next day about 48,000 people who had already paid got an overdue message with a ₹500 late fee warning. I saw the support spike at 9:40, confirmed it was my change and paused the job by 10. I told my manager and the support lead in the same message: this was my query, here is what went out, here is a correction SMS ready to send. We sent the correction by 11:30. Our staging data had no paid loans, but I had not checked that before shipping, so I added a dry run step that shows the count of recipients and blocks the job if it jumps by more than 20%. That check has stopped two bad runs since.

Both answers describe the same incident and both mention staging data. The difference is where it sits. In the strong answer, staging data is a cause Bhavna found and fixed, not a shield. The answer also has a time line, a number and a system change that outlived the incident.

> 💡 **Why the second answer wins**
> 
> It answers the three things an interviewer scores on this question: did you admit it clearly, did you limit the damage fast and did you prevent a repeat with a real change? The first answer leaves all three open, so the interviewer has to dig, and digging usually exposes the deflection.

---

## 5. The Six Moves of Owning a Mistake

Strong ownership stories follow a pattern. The order matters as much as the content.

![Six moves of owning a mistake in two rows. First row: say it early, I caused this, shown in yellow. Contain the damage with a rollback, pause or warning. Tell those affected, such as support, users and leads. Second row: find the real cause beyond the trigger. Fix the system with a check, not a promise, shown in yellow. Share the learning, written and blameless, shown as the final outcome.](../images/taking-responsibility/1796017143863-232663206.png)

*Admit first, repair next, prevent last. Skipping the first move weakens everything after it.*

Two of these moves deserve extra attention. **Say it early** means within minutes or hours, not after you have a perfect explanation. Leaders forgive mistakes far more easily than they forgive surprises. **Fix the system** means a check, an alert or a process change. "I will be more careful" is not a fix, and interviewers know it.

---

## 6. Owning It in the Room

The description of this topic says *in front of your team or leadership*. Each audience needs something slightly different, and interviewers often ask how you handled each one.

| Audience | What they need from you | A sample first line |
|---|---|---|
| Your team | Facts, what to stop doing and how they can help | "The reminder spike is from my query change last night. I have paused the job." |
| Your manager | Impact, status and what you need | "My change caused this. 48,000 users affected, job paused, correction ready." |
| Support or ops | What to tell customers right now | "Paid users got a wrong overdue SMS. No fee will apply. Correction goes at 11:30." |
| Senior leadership | Short, calm summary and the prevention step | "I caused it, it is contained, and this check stops it repeating." |

Notice that every line starts with the admission and moves straight to action. None of them begins with an apology speech or an explanation of staging data. You can apologise, briefly, once the facts are out.

---

## 7. Deflecting Versus Owning Over Time

Candidates sometimes deflect because they think owning a mistake will hurt their review. In practice the opposite is usually true, and a good answer can show why.

![Two paths after you find your mistake, shown in black at the top. The grey path is deflect, blame tools or others. It leads to trust dropping, people double checking your work, and then the real cause staying hidden, so it happens again. The yellow path is own it, say I, then fix. It leads to trust growing, people bringing you problems early, and then the system getting fixed, so it does not repeat.](../images/taking-responsibility/1796017144710-890191128.png)

*Deflection protects you for a day. Ownership protects you, and the team, for much longer.*

Interviewers sometimes ask, "How did this affect how people saw you?" A great answer points to something concrete. In Bhavna's case, the engineering head later asked Bhavna to run the review for two other incidents, because the reminder write up had become the team's example.

---

## 8. Follow Ups You Should Expect

| Follow up | What they are really checking |
|---|---|
| "How did you find out?" | Whether you noticed it or someone else had to tell you |
| "Who did you tell first, and when?" | Speed and transparency, before or after you had a fix |
| "Was anyone else at fault?" | Whether you can share causes without shifting blame |
| "What did you change so it can't happen again?" | A system fix rather than a promise to be careful |
| "What did your manager say?" | Whether ownership was visible to others, and how you took feedback |
| "Have you made a similar mistake since?" | Whether the learning actually stuck |

For "Was anyone else at fault?", the best answers are honest and generous: "My reviewer approved it too, but I wrote it and I knew the staging gap existed. That one is on me."

---

## 9. Myths About Owning Mistakes

**✅ Pros**

- Reality: a serious mistake owned well often scores higher than a tiny one.
- Reality: context is fine after the admission, as part of the root cause.
- Reality: saying "I" when you caused it shows confidence, not weakness.
- Reality: one short apology is enough, the rest of the answer should be action.
- Reality: a system fix is the strongest proof that you learned something.

**❌ Cons**

- Myth: pick a small, safe mistake so it does not look bad.
- Myth: explain all the reasons first so they understand it was not really your fault.
- Myth: always say "we" so you sound like a team player.
- Myth: showing how guilty you felt proves that you care.
- Myth: promising to be more careful is a good enough lesson.

---

## 10. What Bhavna Changed

After the rejection, Bhavna reread the incident write up and the old answer side by side. The facts were the same. The order was not.

1. **Moved the admission to the first sentence.** "I changed the query" now came before any mention of staging or review.
2. **Built a time line** from the incident channel: 9:00 messages out, 9:40 spike noticed, 10:00 job paused, 11:30 correction sent.
3. **Turned the staging gap into a cause, not an excuse,** by adding "and I did not check that before shipping".
4. **Led with the system fix** at the end: the dry run count check, and the two bad runs it had blocked since.
5. **Practised the hard follow up** "Was anyone else at fault?" until the answer was calm, honest and did not drag the reviewer in.

Two months later Bhavna interviewed at a fintech product company in Bengaluru. In the bar raiser round the first question was about a mistake. Bhavna told the reminder story in under three minutes, started with "I" and handled five follow ups. The written feedback that the recruiter shared said: *"Takes ownership quickly and fixes root causes, not symptoms."* The offer came a week later.

---

## 11. Try This Today

This takes about 20 minutes. Do it with a real mistake, not a safe one.

- **Pick the mistake:** one where your action had a real cost to users, teammates or money.
- **Write the first sentence:** it must start with "I" and name what you did, with no context yet.
- **Build the time line:** when it happened, when you noticed, when you told someone, when it was contained.
- **Name the system fix:** a check, alert, test or process change that still exists. If there is none, say what you would add now.
- **Read it for deflection:** circle every "we", "mistakes were made" and mention of another team. Keep only the ones that are true and needed.

If your answer survives "Was anyone else at fault?" without blaming anyone, it is ready.

---

## 12. Key Takeaways

- Taking responsibility means admission first, then repair, then a system fix.
- Companies like Amazon test this directly through Earn Trust, which asks people to be vocally self critical.
- Deflection hides in small words: "we", "mistakes were made" and "QA should have caught it".
- Context is fine, but only after you have said "I" and named your action.
- Tell your team, manager, support and leadership quickly, each with what they need.
- Next up is **Handling Failures**, which looks at telling the story of something bigger that failed and what you did after it.

