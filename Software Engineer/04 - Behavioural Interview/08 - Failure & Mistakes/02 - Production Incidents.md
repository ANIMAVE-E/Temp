# Production Incidents

*Behavioural Interview › Failure & Mistakes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/production-incidents

Swati had four years at a food delivery company in Hyderabad, working on the checkout service. One Friday at 8:05 PM, right as dinner orders peaked, Swati merged a small change to the coupon validation code. By 8:12 PM checkout was failing for about one in three users. The outage lasted 38 minutes, around 9,400 orders failed and the support team took more than 2,000 tickets that night.

Swati was the one who spotted the error graph, rolled the change back and wrote the postmortem. A year later, preparing for interviews at product companies in Bengaluru, Swati did a mock round with a senior friend. The question was simple: *"Tell me about a production incident."* Swati said, "There was a coupon outage, a config issue slipped through review and QA missed it, we fixed it fast." The friend stopped the timer and said, "You just blamed two teams and never said what you did."

That mock is where this topic begins. Incident questions are some of the most common in the Failure and Mistakes part of a loop, and they are also where calm, honest engineers sound defensive without meaning to. This topic shows how to tell an outage story that earns trust instead of losing it.

![Map of this topic. At the top is the production incidents header. Below it are six parts: what they test, calm, ownership and learning. Caused or fixed, both make good stories. The incident arc, detect, fix and prevent. Two answers, vague versus owned. Blameless language, own it without finger pointing. And Swati's rewrite, what changed.](../images/production-incidents/1796017003277-993502805.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Incident Question Is Really Testing

> 💡 **In one line**
> 
> A production incident question asks you to walk through a real outage you caused or fixed, so the interviewer can see how you behave under pressure, how you own your part and what you changed afterwards.

Every engineer who has shipped real software has broken something. Interviewers know that. They are not checking whether you have ever caused an outage. They are checking three things.

- **Calm under pressure:** did you act in a clear order, or did you panic and change five things at once?
- **Ownership:** do you say what you did, including the part that was your mistake, without hiding behind the team?
- **Learning:** did the incident leave the system and the team better than before?

At Amazon this question maps neatly to Leadership Principles such as **Ownership**, **Dive Deep** and **Bias for Action**. At other companies the labels differ, but the signals are the same.

---

## 2. Caused It or Fixed It: Both Count

Many candidates only tell incidents where they were the hero who fixed someone else's mess. That is fine, but an incident you caused is often a stronger story, because it shows honesty and real learning. Pick the type that fits the question.

| Story type | Example | Best for questions like |
|---|---|---|
| You caused it | Your deploy broke checkout for 38 minutes | "Tell me about a mistake you made" |
| You fixed it | You were on call and found a full disk on the payments DB | "Tell me about a time you worked under pressure" |
| You led the response | You ran the incident call with five engineers | "Tell me about a time you took charge" |
| You prevented the next one | You built alerting after someone else's outage | "Tell me about improving reliability" |

Swati's coupon outage covers both of the first two types. Swati caused it and Swati fixed it. That combination is gold, as long as the story is told straight.

---

## 3. The Shape of a Good Incident Story

A good incident answer follows the same order a good incident response follows. If your story jumps straight from "it broke" to "we found the root cause", the interviewer will wonder what happened to the users in between.

![The incident arc in two rows. First row: detect, through an alert or a user report. Triage, how bad is it and who is hit. Stop the bleeding, highlighted in yellow, by rollback or failover. Second row: communicate with support, managers and users. Root cause, found after users are safe. And prevent, a lasting change, shown as the final outcome.](../images/production-incidents/1796017004038-522831890.png)

*Tell the story in the same order you would run the incident. Mitigation comes before root cause.*

Here is roughly how to split a three minute answer across that arc.

| Part | Time in your answer | What to say |
|---|---|---|
| Context | 15 seconds | System, scale and time of day |
| Detect and triage | 30 seconds | How you found out and how big it was, with numbers |
| Stop the bleeding | 40 seconds | The exact action you took and why that one first |
| Communicate | 20 seconds | Who you told and when |
| Root cause | 30 seconds | What actually went wrong, including your part |
| Prevent | 45 seconds | The lasting change and the evidence it worked |

> **Note**
> 
> Notice that prevention gets the most time. Interviewers remember the ending. An incident story that ends at "and then it was fixed" leaves out the part that gets scored highest.

---

## 4. The Same Question, Two Answers

The question in Swati's mock was: *"Tell me about a production incident you were involved in."*

#### Swati's first answer

> We had a coupon outage once on a Friday night. A config issue slipped through code review and QA also did not catch it, so checkout started failing. The whole team jumped on it and we fixed it quite fast. After that we did a postmortem and improved our processes.

This answer has three problems. It blames review and QA, it uses "we" for every action, and "improved our processes" tells the interviewer nothing. The obvious follow up, "What did you do?", has no answer in it.

#### The answer Swati practised afterwards

> Last March, at 8:05 on a Friday night, I merged a change to our coupon validation that assumed every coupon had an expiry date. Some old partner coupons did not, so the code threw an error and about a third of checkouts failed. I saw the error rate jump on our dashboard at 8:12. Rather than debug live, I rolled back my change first, and checkout recovered by 8:43. While the rollback ran, I posted in the incident channel so our support lead could pause the push notification campaign that was sending more users to a broken page. The root cause was my missing null check, and our test data had no coupons without expiry. I wrote the postmortem, added those coupon types to our test fixtures and proposed a canary step that sends new checkout code to 5 percent of traffic for ten minutes first. That canary has since caught two bad deploys before they reached most users.

Same person, same night. The second answer has a clock, a number, a mistake owned in the first person, a clear reason for rolling back before debugging, and a prevention step with proof that it worked.

> 💡 **Why the second answer wins**
> 
> It owns the mistake in one plain sentence and then moves on to actions. There is no defensiveness to dig into, so the interviewer spends the follow ups on your judgement, which is exactly where you want them.

---

## 5. Mitigate First, Root Cause Later

One of the strongest signals in an incident story is the order of your actions. Senior engineers stop the user impact first, even before they fully understand the problem. Rolling back a recent change, failing over to a healthy region or turning off a feature flag are all mitigation.

Candidates often say, "I spent 40 minutes finding the bug and then fixed it." To an experienced interviewer that sounds like 40 minutes of users suffering while someone read logs. If you did debug first, say why, for example when there was nothing safe to roll back to.

- Say what you did in the first five minutes, because that is what the interviewer is picturing.
- Name the mitigation option you chose and one you rejected, with the reason.
- Give the time to recovery if you know it, even roughly.

---

## 6. Talking About Blame Without Blaming

Many good engineering teams run **blameless postmortems**, an idea made widely known by the public Google SRE book chapter on postmortem culture. The point is to fix systems instead of punishing people. Interviewers who have run such reviews listen for whether you think the same way.

Blameless does not mean ownerless. You still say clearly what you did. You just do not push the blame onto a teammate, a reviewer or QA. If other people were involved, describe the gap in the system, not the person.

| Instead of saying | Say |
|---|---|
| "QA missed it." | "Our test data had no coupons without an expiry date, so no test covered that path." |
| "The reviewer approved it." | "The review did not have a checklist item for null fields, and I added one." |
| "The infra team's alert was late." | "Our alert fired after seven minutes, so I tightened it to two." |
| "It was not really my fault." | "My change triggered it, and here is what I changed so it cannot happen the same way." |

---

## 7. Choosing Which Incident to Tell

Not every outage makes a good interview story. Run your candidates through three quick checks before you pick one.

![Decision flow for choosing an incident story. Start with: which incident should I tell? Check 1: did I play a real role? If no, drop it because you were only watching. If yes, check 2: was the impact measurable? If no, it is too small, a bug and not an incident. If yes, check 3: did something change after? If no, it is a weak ending, so find the lasting fix. If yes, use this story because it is owned, measured and improved.](../images/production-incidents/1796017004807-979026854.png)

*Three checks: your role, the impact and the lasting change. A story that passes all three is worth preparing.*

Also avoid incidents that reveal confidential details, such as exact revenue lost or a client's name under contract. Use rounded numbers like "around 9,000 orders" or "a large banking client". Interviewers respect that discretion.

---

## 8. The Follow Ups You Will Get

Incident stories invite deep follow ups, especially from senior engineers and bar raisers. Prepare for these.

| Follow up | What they are checking | A strong reply includes |
|---|---|---|
| "How did you know it was your change?" | Debugging method | The signal you used, like the deploy time matching the error spike |
| "Why roll back instead of hotfix?" | Judgement under pressure | Rollback was known safe and faster than a new fix |
| "Who did you inform and when?" | Communication | Names of roles and the minute you told them |
| "What did the postmortem change?" | Learning | One concrete action and evidence it worked |
| "How did you feel?" | Self awareness | An honest line, then what you did with the feeling |
| "Would it happen again today?" | Lasting fix | Why the same class of bug is now caught early |

The emotional question surprises people. A short honest reply works best: "My stomach dropped when I saw the graph, and the first thing I did was open the rollback runbook."

---

## 9. Do and Avoid

**✅ Pros**

- Do: say "my change caused it" plainly in one sentence.
- Do: give times, user counts and recovery time.
- Do: explain why you mitigated before debugging.
- Do: end with a lasting fix and proof that it worked.
- Do: describe gaps in systems, not in people.

**❌ Cons**

- Avoid: blaming QA, reviewers or another team.
- Avoid: "it was a big issue and we fixed it fast" with no numbers.
- Avoid: hiding your own part behind "we".
- Avoid: ending at "and then it was fixed".
- Avoid: sharing confidential client names or exact revenue.

---

## 10. What Swati Changed

After the mock, Swati spent one weekend rebuilding the story instead of finding a new one.

1. **Pulled the real timeline** from the incident channel and the dashboard, so every time in the story was accurate to the minute.
2. **Rewrote the root cause** as a single sentence starting with "my change", and removed every mention of QA and review.
3. **Added the mitigation reason**: rollback first because the previous version had run for weeks without errors.
4. **Found proof for the ending**: the canary step had caught two bad deploys in the following six months.
5. **Practised the six follow ups** above with the same friend until none of them caused a pause.

Three weeks later, in a loop at a fintech company in Bengaluru, the hiring manager asked, "Tell me about a time something you shipped broke production." Swati told the coupon story in under three minutes. The follow ups went exactly where Swati had practised: why rollback, who was told, and what the canary had caught since. The offer came through, and the recruiter shared that the panel noted "clear ownership and calm judgement during incidents".

---

## 11. Try This Today

Spend 20 minutes on this exercise.

- **Pick one incident:** an outage, a bad deploy or a data bug that real users noticed.
- **Rebuild the timeline:** write the detect, mitigate, communicate, root cause and prevent steps with times.
- **Write your one ownership sentence:** start it with "I" or "my change", and make sure it blames no one else.
- **Find your proof:** one number showing the fix worked, such as fewer alerts or bad deploys caught.
- **Answer two follow ups out loud:** "Why that first action?" and "Would it happen again today?"

---

## 12. Key Takeaways

- Incident questions test calm, ownership and learning, not whether you have ever broken something.
- An incident you caused and then fixed is often your strongest story.
- Tell it in incident order: detect, triage, mitigate, communicate, root cause, prevent.
- Own your part in one plain sentence and describe system gaps instead of blaming people.
- End with a lasting change and proof that it worked.
- Next up is **Missed Deadlines**, which shows how to explain a slipped date without pointing at anyone else.

