# Failures (Self Assessment)

*Behavioural Interview › Self Assessment*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/failures-self-assessment

Divya had four years as a backend engineer at a logistics SaaS company in Hyderabad. The final round at a large e-commerce company in Bengaluru went well for 25 minutes. Then the interviewer leaned in and asked, *"Tell me about a time you failed."* Divya had read online that you should pick a failure that is secretly a strength, so the answer was ready: "I once missed a sprint deadline because I took on too much. I care a lot about quality, so I now say no more often."

The interviewer asked what the deadline was for. Divya could not remember. They asked what happened to the customer. Divya said nothing really happened. They asked what Divya would do differently. Divya repeated the line about saying no. A week later the feedback came through the recruiter: *"Good engineer, but the panel could not see much self awareness."*

The strange part is that Divya had a real failure, a painful one, from only eight months earlier. It cost 410 support tickets and an awkward call with the head of customer success. Divya hid it because it felt dangerous. This topic shows why that real story was the better answer, and how to tell it so it reads as maturity rather than a red flag.

![Map of this topic. At the top is talking about failure. Below it are six parts: what the question tests, self awareness rather than perfection. Picking the failure, one that is real, yours and mid sized. Answer shape, decision, fall, fix and lesson. Owning it, the words that show ownership. Follow ups, where weak answers break. And Divya's second try, what changed.](../images/failures-self-assessment/1796017029328-145424486.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Failure Question Really Tests

> 💡 **In one line**
> 
> A failure question checks whether you can see your own mistakes clearly, own them without excuses, and show that you changed how you work because of them.

The interviewer already assumes you have failed. Every engineer with a few years of experience has shipped a bug, misjudged an estimate or picked the wrong design. What they do not know is how you relate to those moments. Do you hide them, blame others, or learn from them?

So the question is not "Have you ever failed?". It is closer to "When you fail, do you get better?". A candidate who has no failure to share, or offers a fake one, answers that second question badly without realising it.

- **Self awareness:** can you name what you got wrong, precisely?
- **Ownership:** do you say *I* or do you say *they*?
- **Judgement:** was the mistake reasonable given what you knew then?
- **Growth:** is there proof that the lesson changed your later behaviour?

---

## 2. The Questions You Will Hear

The failure question comes in many wordings. They all probe the same thing, but each one leans a little differently, so it helps to recognise them.

| How it is asked | What it leans towards |
|---|---|
| "Tell me about a time you failed." | The plain version, any real failure works |
| "What is the biggest mistake you made at work?" | Scale and honesty, a tiny bug will feel evasive |
| "Tell me about a project that did not go as planned." | Planning, estimates and how you adjusted |
| "Describe a time you got critical feedback." | How you take input, closely linked to failure |
| "Tell me about a decision you regret." | Judgement, why the call looked right then |
| "When did you miss a commitment?" | Reliability and how you communicated the miss |

> **Note**
> 
> At Amazon, the Earn Trust leadership principle says leaders are vocally self critical, even when doing so is awkward or embarrassing. That is why failure and mistake questions come up so often there, and why a polished answer with no real mistake in it scores poorly.

---

## 3. Picking the Right Failure

Most of the work happens before the interview, when you choose which failure to tell. A good one passes four simple checks.

![Four checks for choosing a failure story, starting from a failure you might use. Check one: was it your own decision? If no, it is someone else's story. Check two: did it cost something real? If no, it reads as a fake failure. Check three: is it survivable for the role? If no, it is an ethics problem or repeated neglect. Check four: did you change something afterwards? If no, find the lesson first. A story that passes all four, highlighted in yellow, is one to use because it is real, owned and learned.](../images/failures-self-assessment/1796017030056-488145412.png)

*Four checks that separate a usable failure story from a risky or fake one.*

| Failure | Use it? | Why |
|---|---|---|
| Skipped a load test to hit a date, caused a 2 hour outage | Yes | Your call, real cost, clear lesson |
| Estimated a feature at 2 weeks, it took 6 | Yes | Common, honest, shows planning growth |
| "I work too hard" or "I am a perfectionist" | No | Interviewers have heard it thousands of times |
| A teammate's bug you happened to be near | No | Not your decision, so nothing to own |
| Took credit for someone's work, or leaked data | No | An integrity issue, not a learning story |
| A typo in a README | No | Too small, feels like dodging the question |

The sweet spot is a mid sized failure. Big enough that it hurt, small enough that a reasonable engineer could have made the same call. Freshers can use a failed college project or a hackathon demo that crashed, as long as the decision was theirs.

---

## 4. The Shape of a Strong Failure Answer

A failure story follows the usual situation, action, result idea, but with two extra beats at the end. The lesson matters, and the proof that the lesson stuck matters even more.

![Six steps of a strong failure answer in two rows. First row: context in about 15 seconds, then your decision, the call you made, highlighted in yellow, then what went wrong, with a number. Second row: what you did next, your recovery steps, then the lesson in one clear sentence, highlighted in yellow, and finally applied since, proof that the lesson stuck, in black.](../images/failures-self-assessment/1796017030686-505282383.png)

*The two yellow steps carry the most weight: the decision you own and the lesson you drew.*

| Part | Rough time | What to include |
|---|---|---|
| Context | 15 to 20 seconds | Team, project, why it mattered |
| Your decision | 20 seconds | The exact call you made and why it seemed right |
| What went wrong | 20 seconds | Users, minutes, tickets or rupees affected |
| What you did next | 30 seconds | Recovery steps you personally took |
| The lesson | 10 seconds | One sentence, about your behaviour, not the world |
| Applied since | 20 to 30 seconds | A later situation where you acted differently |

Keep the whole thing near two minutes. Notice where the time goes. Less than half is spent on the failure itself. The rest is recovery, learning and proof, which is where you earn the score.

---

## 5. The Same Question, Two Answers

Here is the question Divya faced again months later: *"What is the biggest mistake you have made at work?"*

#### The weak answer

> I would say my biggest weakness is that I am a perfectionist. Once I spent too long polishing a feature and we missed the sprint. Since then I have learned to balance quality with speed, and I make sure to communicate with my manager early.

#### The strong answer

> Last February I led the move of our shipment tracking from a polling job to webhooks. The sprint date was tight, so I decided to skip the load test and rely on our staging numbers. On launch morning, the 9 AM traffic spike backed up the webhook queue, and for 2 hours 40 minutes about 3,200 shippers saw stale tracking status. Support logged 410 tickets. I rolled back to polling myself, posted updates in the support channel every 20 minutes, and joined the call with our head of customer success to explain what happened. The mistake was mine. I treated the load test as optional because I was the one under date pressure. After that I added a load test step to our release checklist that nobody can skip without a written sign off. Two months later that step caught a similar backlog in our invoice service before it reached a single customer.

The first answer is a strength wearing a costume. It has no date, no cost and no real decision, so the interviewer learns nothing. The second answer names a specific call, puts a number on the damage, shows Divya acting in the middle of the problem and ends with a later event that proves the lesson worked.

> 💡 **Why the strong answer wins**
> 
> It contains a decision the interviewer can judge. Skipping a load test under date pressure is a mistake many engineers make, so it feels honest rather than reckless, and the invoice service example shows the change was real, not just words in an interview.

---

## 6. Owning It Without Sinking

There are two ways to get the tone wrong. One is blaming: the PM, the timeline, the legacy code. The other is over apologising, which makes the interviewer worry about how you handle pressure. Aim for calm, factual ownership.

| Sounds like blame | Sounds like ownership |
|---|---|
| "The PM pushed an unrealistic date." | "The date was tight, and I chose to cut the load test to meet it." |
| "QA should have caught it." | "I did not ask QA to test the spike case." |
| "The legacy code was a mess." | "I underestimated the old code and did not budget time to read it." |
| "We made a mistake." | "I made the call, and the team helped me fix it." |

You can still mention outside pressure. It is part of the context. The rule is simple: mention it once as a fact, then put the decision on yourself. Avoid long apologies too. One clear "the mistake was mine" is stronger than three sentences of regret.

---

## 7. Follow Ups and How to Handle Them

Failure stories attract hard follow ups, because this is where interviewers check whether the lesson is real or rehearsed.

| Follow up | What they are checking | A good direction |
|---|---|---|
| "Why did you skip it at the time?" | Whether the decision was reasonable | Explain the trade off you saw then, without excuses |
| "Who else was involved?" | Whether you are hiding behind a team | Name roles, keep the decision with you |
| "What would you do if the date was pushed again?" | Whether the lesson changes future action | Describe what you would say and do now |
| "How did your manager react?" | How you handle consequences | Be honest, including if it was uncomfortable |
| "Have you failed since then?" | Whether you are still learning | Yes, and name a smaller one briefly |

Answer follow ups in two or three sentences. If you do not remember a detail, say so plainly. "I do not remember the exact count, it was a few hundred" is far better than a confident number that falls apart.

---

## 8. Do This, Avoid That

**✅ Pros**

- Do pick a failure where the decision was clearly yours.
- Do put a number on the impact, even a rough one.
- Do spend more time on recovery and learning than on the mistake.
- Do end with a later event where the lesson changed what you did.
- Do keep a second, smaller failure ready for the "another one?" follow up.

**❌ Cons**

- Avoid fake failures like perfectionism or working too hard.
- Avoid stories where the real cause was another person.
- Avoid integrity failures, they raise flags that no lesson can fix.
- Avoid ending on "I learned to communicate better" with no proof.
- Avoid long apologies or visible discomfort, stay calm and factual.

---

## 9. What Divya Changed

After that rejection, Divya went back to the webhook incident and rebuilt the story properly. Over two weekends Divya did four things.

1. **Pulled the real numbers** from the incident note: 2 hours 40 minutes of stale status, about 3,200 shippers, 410 tickets.
2. **Rewrote the decision in first person.** The old notes said "the team decided to skip load testing". Divya changed it to "I decided", because that was the truth.
3. **Found the proof.** Divya remembered the invoice service backlog that the new checklist step caught, and added it as the ending.
4. **Practised the follow ups** with a friend who kept asking "why did you skip it?" until the answer sounded calm instead of defensive.

Six weeks later Divya interviewed at a fintech company in Bengaluru. The bar raiser style interviewer asked about the biggest mistake, then pushed: *"What would you do if your manager insisted on the date again?"* Divya said they would offer two options in writing, ship the polling version on time or ship webhooks four days later with a load test, and let the manager choose with the risk visible. The offer came through, and the feedback mentioned "high ownership and honest self assessment". The same failure that Divya had hidden became the story that got the job.

---

## 10. Try This Today

This takes about 20 minutes and gives you a failure story you can use next week.

- **List three failures:** from work, internships or college, where you made the key decision.
- **Run the four checks:** your decision, a real cost, survivable for the role, something changed after.
- **Write it in six lines:** context, decision, what went wrong, what you did, lesson, applied since.
- **Circle every "we":** and ask whether it should be "I". Change the ones that should.
- **Say it out loud with a timer:** and cut it until it fits in about two minutes.

---

## 11. Key Takeaways

- Failure questions test self awareness and growth, not whether you have failed.
- Pick a real, mid sized failure where the decision was yours and the cost was real.
- Spend most of your two minutes on recovery, the lesson and proof that it stuck.
- Mention pressure once as context, then own the decision with "I".
- Fake failures like perfectionism score worse than an honest mistake.
- Next up is **Career Goals**, which shows how to frame where you want to go so it fits the role and the company.

