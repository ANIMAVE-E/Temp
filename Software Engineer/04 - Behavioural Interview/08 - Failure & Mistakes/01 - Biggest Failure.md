# Biggest Failure

*Behavioural Interview › Failure & Mistakes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/biggest-failure

Kunal had five years at an edtech company in Noida and was known as the engineer who shipped fast. In 2024 Kunal led the move of the live class scheduler to a new message queue. A teammate asked for a load test before launch. Kunal said the deadline did not allow it. On the first day of the JEE crash course batch, about 40,000 students tried to join at 7 PM and class links failed for 35 minutes. The company refunded around 6 lakh rupees and support handled more than 2,000 tickets that week.

A year later, in the final round at a product company in Bengaluru, the hiring manager asked: *"What is your biggest failure?"* Kunal froze. The scheduler story felt too risky to tell, so Kunal said: "I take on too much and sometimes deliver a day late." The interviewer waited, then asked for a specific example. Kunal had none ready. The feedback was short: *"Answer felt rehearsed. We did not hear a real failure."*

This topic is about the question Kunal dodged. You will learn which failure to pick, how to tell it so it shows judgement instead of damage, and why the story Kunal was hiding was the right one all along.

![Map of this topic. At the top is the black header node, biggest failure. Below it a dashed box holds six parts in two rows of three. What they really ask: can you own a real miss. Why they ask: the self awareness signal. Picking the failure: real, sized and recovered. The answer shape: short setup, long learning. Owning it well: no blame and no drama. And Kunal's second attempt, shown in grey: what changed.](../images/biggest-failure/1796017258786-75331146.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Question Really Asks

> 💡 **In one line**
> 
> "What is your biggest failure?" asks you to describe a real mistake that you personally caused or could have prevented, own it without excuses, and prove that it changed how you work.

The question is not a trap to find a reason to reject you. Everyone who has shipped real software has failed. The interviewer already assumes you have. What they want to know is whether you can see your own failures clearly, and whether you get better after them.

That is why a fake failure hurts more than a real one. A candidate who cannot name a genuine miss after five years either has not done much, or does not notice when things go wrong. Neither is a good sign.

---

## 2. Why Interviewers Ask It

| Signal | Strong answer shows | Weak answer shows |
|---|---|---|
| Self awareness | You can name your exact mistake | You cannot see your own part |
| Ownership | You said "I" when it went wrong | The team, the deadline or the manager failed |
| Learning | A habit or system changed after | "I learned to be more careful" |
| Judgement | You understand why the call was wrong | It was just bad luck |
| Honesty | A failure that actually cost something | A strength dressed up as a weakness |

Several companies say this openly. Amazon's **Earn Trust** principle says leaders are vocally self critical, even when doing so is awkward or embarrassing. Failure questions are one of the most common ways that principle gets tested. Google interviewers often look for intellectual humility and learning from mistakes as part of how they judge whether someone works well on a team.

---

## 3. Picking the Right Failure

Most of the work happens before you speak. The right failure is real, sized correctly and recovered. Run each candidate story through three questions.

![Decision flow for choosing a failure story. Start with a black box: a failure you might use. First grey question: did it really hurt something? If no, it is too small and sounds like a humblebrag. If yes, the second question: does it involve ethics, honesty or a repeat pattern? If yes, it is too damaging, so pick another story. If no, the third question: can you show a lasting change? If no, it is not ready yet because the learning is missing. If yes, the yellow result: use this one, it is real, sized and recovered.](../images/biggest-failure/1796017259556-733345480.png)

*Three checks filter out stories that are too small, too damaging or not yet learned from.*

| Type of story | Example | Verdict |
|---|---|---|
| Disguised strength | "I work too hard" or "I am a perfectionist" | Avoid, it reads as a dodge |
| Tiny slip | A typo in a config caught in review | Too small, nothing was at stake |
| Real judgement miss | Skipping a load test under deadline pressure | Ideal, if you can show the change |
| Wrong bet you led | Building a feature users did not adopt | Good, shows ownership of outcomes |
| Ethics or honesty | Hiding a bug, misreporting a number | Never use |
| Core skill gap for the role | A backend engineer who cannot debug | Risky, it questions the hire itself |

> **Note**
> 
> Pick something from the last two or three years. A failure from college, told by someone with eight years of experience, suggests nothing has gone wrong since, which nobody believes.

---

## 4. The Shape of a Strong Answer

A failure answer is lopsided on purpose. The setup is short, the mistake is clear, and most of the time goes to what you did next and what changed.

![Answer shape in six parts across two rows. Top row in white: context, about 20 seconds. Your decision, the call you made. What went wrong, the impact in numbers. Bottom row: ownership and fix, what you did next, in yellow. Lasting change, a habit or system, in yellow. And proof it stuck, a later example, in black as the final outcome.](../images/biggest-failure/1796017260299-518629571.png)

*Spend about half your time on the bottom row. That is where the score comes from.*

1. **Context in two sentences.** The project, the scale and your role.
2. **Your decision.** The specific call you made that turned out wrong. This is what makes it your failure, not the team's.
3. **What went wrong, in numbers.** Users, minutes, rupees or tickets. Do not shrink it.
4. **Ownership and the fix.** What you did in the next hours and days.
5. **The lasting change.** A habit, check or process that exists because of this failure.
6. **Proof it stuck.** A later moment where the change paid off.

The last step is what most candidates miss. "I learned to test more" is a claim. "Six months later the load test caught a connection limit before the NEET batch launch" is evidence.

---

## 5. The Same Question, Two Answers

The question: *"What is your biggest failure?"*

#### Kunal's first answer

> I think my biggest failure is that I sometimes take on too much work because I want to help everyone. Because of this, I once delivered a feature a day late. Now I have learned to prioritise better and say no when needed.

This is a strength wearing a costume. Nothing real was lost, there is no decision Kunal regrets and the lesson could belong to anyone. Interviewers hear this answer many times a week and recognise it at once.

#### The answer Kunal gave eight months later

> In 2024 I led the move of our live class scheduler to a new queue. A teammate asked for a load test, and I said no because we were a week from the JEE batch launch. That was my call, and it was wrong. On launch day about 40,000 students joined at 7 PM, the queue hit a connection limit and class links failed for 35 minutes. We refunded around 6 lakh rupees. I joined the incident, rolled back to the old scheduler in 20 minutes, and the next morning wrote the incident note naming my decision as the root cause. I then added a load test stage to our release checklist for anything on the class joining path, and it cannot be skipped without a director's sign off. Six months later that test caught a similar limit two days before the NEET batch launch, and that launch went through cleanly.

> 💡 **Why the second answer wins**
> 
> It names one decision, says plainly that it was Kunal's, gives the real cost and spends most of its time on the fix and the change. The NEET example is proof that the learning stuck. An interviewer can push on any line and Kunal has an answer, because it all happened.

---

## 6. Owning It Without Sinking Yourself

Candidates usually fall into one of two traps: blaming the situation, or apologising so much that the interviewer starts to worry. The goal is plain, calm ownership.

| Too defensive | Balanced | Too harsh on yourself |
|---|---|---|
| "The deadline was unrealistic." | "I chose to skip the load test to hit the deadline." | "I am terrible at planning." |
| "QA should have caught it." | "I did not ask for a test plan on the queue path." | "I should never have been given that project." |
| "It was a rare edge case." | "I did not consider a 7 PM traffic spike." | "I still feel awful about it every day." |

The balanced column describes a decision, not your character. A bad decision can be fixed with a better process. A flaw in character cannot, so that is what the interviewer will worry about if you describe yourself that way.

---

## 7. Follow Ups and What They Check

| Follow up | What it checks | A good direction |
|---|---|---|
| "Why did you skip the test?" | Whether you understand your reasoning | Give the honest reason and why it was not good enough |
| "Who else was responsible?" | Whether you will shift blame now | Acknowledge others briefly, keep the focus on your call |
| "How did your manager react?" | Trust after failure | What you did to rebuild trust |
| "What would you do differently?" | Depth of learning | A specific different decision, not "be careful" |
| "Tell me about another failure." | Whether this was a one off story | Have a second, smaller one ready |

The last follow up catches many people. Prepare two failure stories, one big and one smaller, so you are not left empty handed.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: a real, well owned failure often scores higher than a safe one.
- Reality: interviewers expect a cost; shrinking it sounds dishonest.
- Reality: the change you made matters more than the size of the mistake.
- Reality: senior candidates are expected to have bigger failures, not none.

**❌ Cons**

- Myth: admitting a big failure will get you rejected.
- Myth: keep the impact vague so it does not sound bad.
- Myth: the failure itself is what gets scored.
- Myth: at senior levels you should present a clean record.

---

## 9. What Kunal Changed

After the Bengaluru rejection, Kunal spoke to a former manager who said something simple: "The scheduler incident is the most useful thing that happened to you here. Why are you hiding it?" Over the next few weeks Kunal did four things.

- **Wrote the honest version:** with the decision stated in one line: "I said no to the load test."
- **Found the real numbers:** 40,000 students, 35 minutes, about 6 lakh rupees, from the old incident note.
- **Cut the setup:** from a minute and a half to 20 seconds, so the change and the NEET proof got the time.
- **Prepared a second failure:** a smaller one about an estimate that slipped by two sprints, for the "another one" follow up.

Eight months later Kunal interviewed at a fintech company in Bengaluru. The final round was with a senior engineer from another team, who asked about a failure and then pushed four times on the load test decision. Kunal answered each one plainly. The offer came through, and the recruiter shared one line from the feedback: *"Owns mistakes without excuses and fixes the system, not just the bug."*

---

## 10. Try This Today

Give this 20 minutes with a notebook.

- **List three failures:** from the last three years where something real was lost.
- **Run each through the three checks:** did it hurt something, is it free of ethics issues, can you show a change?
- **Write your decision in one sentence:** starting with "I". If you cannot, it may not be your failure.
- **Write the proof:** one later moment where the change paid off.
- **Time it out loud:** setup under 30 seconds, whole answer under three minutes.

If none of your stories pass the third check yet, that tells you something useful too. Pick one and make the change at work now, so the story is complete by the time you interview.

---

## 11. Key Takeaways

- The biggest failure question tests self awareness and learning, not perfection.
- Pick a failure that is real, caused by your decision, free of ethics issues and recovered.
- Keep the setup short and spend half the answer on the fix, the change and the proof.
- Own the decision calmly; do not blame the situation or attack your own character.
- Keep a second, smaller failure ready for the follow up.
- Next up is **Production Incidents**, which covers how to tell the story of an outage you handled so it shows calm, ownership and real fixes.

