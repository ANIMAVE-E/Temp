# Common Mistakes

*Behavioural Interview › Introduction to Behavioral Interviews*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/common-mistakes-behavioral

Kabir had seven years as a backend engineer at an e-commerce company in Gurugram and led a pod of five that owned checkout, which handled about 12 lakh orders on a normal day. In six months Kabir went through three senior engineer loops at product companies. Each time the coding and system design rounds went well. Each time the answer was no.

The feedback came in small pieces. One recruiter said the panel found Kabir's "personal contribution unclear". Another mentioned answers that were "long and hard to follow". The third said the panel felt Kabir "seemed to blame the product team" in one story. Kabir put it down to bad luck and tough interviewers.

Then a friend suggested something simple: record one practice answer on the phone and listen to it. The answer to "Tell me about a disagreement with a product manager" ran 9 minutes and 40 seconds. Kabir said "we" 31 times and "I" 4 times, and the first 6 minutes were background. None of this was bad luck. These were the most common mistakes in behavioral rounds, and every one of them can be fixed.

![Map of this topic. At the top is the header: common mistakes. Below it are six parts: hiding behind we, where your part goes missing. Too much context, six minutes of background. Vague or hypothetical answers that use usually and would. Blame and negativity, the fastest red flag. Too polished, where scripts break on follow ups. And Kabir's fourth loop, what changed.](../images/common-mistakes-behavioral/1796017302555-533187069.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Strong Engineers Still Fail

> 💡 **In one line**
> 
> Most behavioral rejections come from a small set of repeatable mistakes in how a story is told, not from a lack of good experience.

This is good news. Kabir did not need a better career. The checkout pod had real outages, real disagreements and real wins. The stories existed. What failed was the telling: who did what was hidden, the point came too late, and one teammate came across as the villain.

Experienced engineers make these mistakes more often than freshers, not less. They have more context to explain, more people involved and more habits from daily stand ups, where "we" is the right word. Interviews reward a different style.

---

## 2. The Mistakes at a Glance

| Mistake | What it sounds like | What the interviewer writes |
|---|---|---|
| Hiding behind "we" | "We decided to move to Kafka." | Contribution unclear |
| Too much context | Six minutes on the architecture before the problem | Rambling, hard to follow |
| Vague or hypothetical | "Usually I try to..." or "I would..." | No concrete example |
| Blame and negativity | "The PM kept changing requirements." | Low ownership, possible conflict risk |
| No result | The story stops at "so we shipped it" | Impact unclear |
| Too polished | A perfect story that breaks on the second follow up | Rehearsed, low credibility |
| Wrong story | A small bug fix for a senior level question | Scope below level |

Kabir's three rejections map cleanly to the first, second and fourth rows. Let us take the big ones one at a time.

---

## 3. Hiding Behind "We"

In daily work "we" is a good habit. It shares credit and keeps a team together. In an interview it hides you. The interviewer is hiring one person, and every "we" forces them to guess which parts were yours. When they cannot tell, they assume the smaller version.

The fix is not to grab credit. Say what the team did, then say clearly what you did inside it: "The team agreed to move to a queue. I wrote the design doc, ran the load test at 3x Diwali traffic and handled the migration for the payments service." Credit is shared and your part is visible.

> **Note**
> 
> A quick check: in a three minute answer, the word "I" should appear at least as often as "we" in the action part of the story.

---

## 4. Too Much Context, Too Little Action

Engineers love context because context makes the problem feel real. But the interviewer only needs enough to follow the story. Every extra minute of background is a minute not spent on your actions, which is the only part that gets scored.

![Two ways to spend a three to ten minute answer, in two rows. Top row, the rambling version: context for six minutes shown in grey, then action for two minutes said mostly as we, then result for thirty seconds with no number. A dotted arrow marked rebuilt as leads to the bottom row, the strong version: context for thirty seconds, your actions for about two minutes said with I, highlighted in yellow, and result and lesson for thirty seconds with numbers, shown in black.](../images/common-mistakes-behavioral/1796017303247-293349007.png)

*The same story, rebuilt. Context shrinks, your actions grow and the result gets a number.*

| Part of the answer | Kabir's first version | Target |
|---|---|---|
| Background and context | 6 min | 20 to 40 sec |
| What you did and why | 2 min | About 2 min |
| Result and what you learnt | 30 sec | 20 to 40 sec |
| Total | 9 min 40 sec | About 3 min |

If the interviewer needs more context, they will ask. A short answer invites follow ups. A long one uses up the time for them, and with it your chance to show depth.

---

## 5. Vague, General and Hypothetical Answers

Two words give away a weak answer: *usually* and *would*. "Usually I try to understand the other side" describes a habit, not an event. "I would set up a meeting" describes a plan, not an action. The question asked for a time something happened.

Here is the question Kabir kept failing: *"Tell me about a time you disagreed with a product manager."*

#### Kabir's original answer, shortened

> So this happens quite often in checkout. Our PM at the time kept changing requirements every sprint, which was frustrating for the whole team. Usually in such cases I try to explain the technical side and we find some middle ground. In the end we managed to deliver, though the timeline slipped a bit because of the changes.

This answer packs four mistakes into four sentences. It is general ("this happens quite often"), it blames the PM, it uses "usually" and "we", and the result is a slipped timeline with no number and no lesson.

#### Kabir's rebuilt answer

> Last October our PM wanted one click reorder live before the festive sale, which was 12 days away. I thought it was risky because reorder touched the payment retry logic, and we had a freeze starting in 8 days. I asked for 30 minutes with the PM and brought two options: ship the full feature after the sale, or ship reorder for prepaid orders only before the freeze, which avoided the retry path. I walked through the risk with last year's failed payment numbers. The PM picked the smaller version. It went live in 7 days, about 18,000 customers used it during the sale with no payment incidents, and we shipped the full version in November. Since then I bring options with numbers to every scope discussion instead of just saying no.

> 💡 **Why the rebuilt answer wins**
> 
> It is one specific event with a date and a deadline. The disagreement is described fairly, without making the PM the villain. Kabir's own actions are clear: asked for time, built options, used data. And it ends with a measurable result and a habit that changed. Every line gives the interviewer something to write down.

---

## 6. Blame and Negativity

Blame is the fastest way to lose a behavioral round, because it hits two signals at once. It suggests low ownership, and it suggests you will be hard to work with. Interviewers also notice that the person being blamed is not in the room to explain their side.

Watch for these phrases in your stories: "the other team was useless", "my manager did not understand", "QA missed it", "the PM kept changing things". Even when they are true, they cost you. Describe the other person's view fairly, then focus on what you did. "The PM had a hard sales deadline" says the same thing as "the PM kept changing things", but without the blame.

The same applies when you talk about your current employer. "Why are you leaving?" is not an invitation to list complaints. Talk about what you want next, not about what you are running from.

---

## 7. Stories That Are Too Polished

Some candidates go the other way and over prepare. They memorise a script, pick stories where everything went perfectly, and give a fake weakness such as "I work too hard". It sounds smooth for two minutes. Then the follow ups start.

![What happens when a prepared answer meets a follow up. The prepared answer, first two minutes go fine, leads to a follow up: why not the other option? Then the key check: did you really live this story? If yes, detail comes easily with names, numbers and reasons, and trust goes up as strong evidence. If no and it is a script, there is a pause and then a general line, so the interviewer digs deeper and the story falls apart.](../images/common-mistakes-behavioral/1796017304099-234389781.png)

*A script survives the first two minutes. Only a real story survives the follow ups.*

- **Perfect stories:** a story with no setback teaches the interviewer nothing about how you handle trouble.
- **Fake weaknesses:** "I am a perfectionist" is heard so often that it reads as dodging the question.
- **Memorised scripts:** word for word answers sound flat and fall apart when the interviewer asks something you did not plan for.

Prepare the facts of each story, not the sentences. Know the dates, numbers, options and people well enough to tell it in a different order if asked.

---

## 8. The Wrong Story for the Question or Level

Two smaller mistakes cost many candidates. The first is answering a different question than the one asked: a conflict question answered with a technical challenge story, because that is the story you know best. The second is picking a story too small for the level.

| Level | A story that fits | A story that is too small |
|---|---|---|
| SDE 1 | Owning a feature end to end, fixing a tricky bug under pressure | Completing an assigned ticket on time |
| SDE 2 | Driving a design change across your team | Fixing one bug in your own module |
| Senior | Aligning two teams, changing how incidents are handled | Leading your own feature with no cross team work |

Also avoid using one story for every question. If the checkout outage answers the failure question, the conflict question and the leadership question, the interviewer learns about one week of your career. Spread your evidence across different stories.

---

## 9. Do vs Avoid

**✅ Pros**

- Do say what the team did, then what you did inside it.
- Do keep context under 40 seconds and let follow ups add more.
- Do pick one specific event with a month and a number.
- Do describe the other person's view fairly.
- Do end with a result and a habit that changed.
- Do prepare facts, not word for word scripts.

**❌ Cons**

- Avoid "we" for every action.
- Avoid six minutes of architecture before the problem.
- Avoid "usually" and "I would" for a past question.
- Avoid blaming PMs, QA, managers or past employers.
- Avoid stopping at "so we shipped it".
- Avoid perfect stories and fake weaknesses.

---

## 10. How Kabir Fixed It

Kabir spent four weekends on a simple routine.

1. **Recorded every story** on the phone and wrote down three numbers for each: total time, count of "we" and count of "I".
2. **Cut context to two sentences** and moved extra detail into notes for follow ups.
3. **Rewrote every blame line** into a fair description of the other person's goal.
4. **Added a result and a lesson** to every story, pulling numbers from old dashboards and incident notes.
5. **Did two mock rounds** with a friend whose only job was to ask "why" and "what exactly did you do" until a story broke.

By the end, the disagreement answer took 3 minutes 10 seconds and the "I" count was higher than the "we" count in the action part. On the fourth loop, at a fintech company in Bengaluru, the behavioral feedback said "crisp answers, clear personal ownership, fair when describing others". Kabir joined as a senior engineer two months later.

---

## 11. Try This Today

This takes 15 minutes and shows you exactly which mistakes you make.

- **Record one answer:** "Tell me about a time you disagreed with someone at work." Use your phone and do not stop.
- **Time it:** write down the total time and how long the background took.
- **Count the words:** count "we", "I", "usually" and "would".
- **Spot the blame:** mark any line that makes another person look bad.
- **Record again:** fix the worst problem and record a second version. Compare the two.

---

## 12. Key Takeaways

- Most behavioral rejections come from how a story is told, not from a lack of experience.
- Say what the team did, then make your own part clear with "I".
- Keep context short. About three minutes in total, with most of it on your actions.
- Avoid "usually" and "would". Tell one real event with a month and a number.
- Never blame. Describe the other side fairly and focus on what you did.
- Next up is **STAR Method**, which gives you a simple structure that prevents most of these mistakes by design.

