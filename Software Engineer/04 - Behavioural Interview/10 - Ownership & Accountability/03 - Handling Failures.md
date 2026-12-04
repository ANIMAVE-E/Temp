# Handling Failures

*Behavioural Interview › Ownership & Accountability*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/handling-failures-ownership

Vivek had five years at a logistics software company in Gurugram and was the senior engineer on the notifications team. One Tuesday in August, a change Vivek shipped to the SMS retry logic sent the same delivery update up to six times to about 3.4 lakh customers. The SMS bill for that single evening came to roughly ₹1.9 lakh, and the support team got over 2,000 angry tickets by the next morning.

A year later, in the final round at a product company in Bengaluru, the interviewer asked, *"Tell me about a time you failed."* Vivek knew the incident well and told it in detail: the retry setting, the queue, the vendor, the bill. Four minutes on the crash. About twenty seconds on what came after. The recruiter's feedback was polite and clear: *"Honest story, but the panel did not hear what you personally did about it."*

Vivek had done plenty about it. It just never made it into the answer. This topic is about that gap. In an ownership round, a failure story is judged less on what went wrong and much more on what you did next.

![Map of this topic. At the top is a black header node, Handling Failures. Below it, inside a dashed box, are six parts in two rows. What it means, the next move is the story. The four moves, contain, tell, fix and prevent. The 30 and 70 split, less crash and more recovery. Weak versus strong, the same failure told twice. Follow ups, the deflection test. And Vivek's second try, what changed.](../images/handling-failures-ownership/1796017012772-850768199.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Handling Failures Means Here

> 💡 **In one line**
> 
> In an ownership round, a failure story is evidence of how you behave after something breaks: how fast you stop the damage, how honestly you report it, and whether you change things so it cannot happen the same way again.

You already met failure stories earlier in this course, where the focus was self awareness and the lesson you learned. This topic looks at the same kind of story through a different lens. The interviewer here is asking a sharper question: **when things go wrong on your watch, do you act like an owner or like a spectator?**

An owner does not wait to be told. An owner contains the problem, says "this was mine" without being asked, and keeps working on it after the incident channel goes quiet. That behaviour is what the interviewer is trying to see.

---

## 2. Why Interviewers Care About the Next Step

Every engineer who ships real code breaks something sooner or later. So the fact that you failed tells the interviewer almost nothing. What separates candidates is the response.

Amazon makes this explicit. Its Leadership Principle **Ownership** says leaders never say "that's not my job", and **Earn Trust** says leaders are vocally self critical, even when it is awkward. A failure story is one of the few places where both principles can be tested at once. Other companies use different words, but most hiring rubrics have some version of ownership, accountability or driving results.

| What they ask | What they are really checking |
|---|---|
| "Tell me about a time you failed." | Do you choose a real failure or a disguised success? |
| "What did you do in the first hour?" | Do you act fast to limit damage? |
| "Who did you tell, and when?" | Do you surface bad news early or hide it? |
| "What changed after?" | Do you fix systems, or only the one bug? |
| "Has it happened again?" | Did your fix actually hold? |

---

## 3. The Four Moves After a Failure

Strong failure stories almost always show the same sequence. You do not need to label these moves out loud, but the interviewer should be able to spot each one in your answer.

![Six steps in two rows. Top row from left to right: notice, you spot the problem or hear of it. Contain, highlighted in yellow, stop the damage first. Tell, inform the right people early. The arrow then drops to the second row: fix the cause, not just the symptom. Prevent, highlighted in yellow, change the system. And finally, in black, check it held, weeks later.](../images/handling-failures-ownership/1796017013570-607938517.png)

*The four core moves are contain, tell, fix and prevent. Noticing starts them and checking later closes them.*

| Move | What it sounds like in an answer | What it proves |
|---|---|---|
| Contain | "I rolled back within 12 minutes and paused the queue." | You protect users before your reputation |
| Tell | "I posted in the incident channel and called the support lead myself." | You raise bad news early, in your own name |
| Fix the cause | "The real bug was a missing idempotency key, not the retry count." | You dig past the obvious symptom |
| Prevent | "I added a test that fails any retry change without a dedupe check." | You fix the system, not only the incident |

The last box in the diagram matters more than people expect. Saying "we added monitoring" is cheap. Saying "three months later the same alert fired, caught a similar issue in staging, and nothing reached customers" proves the fix was real.

---

## 4. The 30 and 70 Split

Vivek's first answer spent almost all its time on the crash. That is the most common shape for failure stories, because the crash is the dramatic part and the part you remember most clearly. For an ownership question, flip it.

| Part of the story | Rough share of time | In a 3 minute answer |
|---|---|---|
| Context and what went wrong | About 30 percent | 50 to 60 seconds |
| What you did in the first hours | About 25 percent | 45 seconds |
| Root cause and the lasting fix | About 30 percent | 50 to 60 seconds |
| Result and what has held since | About 15 percent | 20 to 30 seconds |

Keep the failure itself short but clear. The interviewer needs to understand that it was real and that it was yours. After that, every extra sentence about how bad things were is a sentence not spent on what you did.

> **Note**
> 
> Do not shrink the failure to almost nothing either. If the mistake sounds tiny, the recovery sounds small too. Say plainly what broke, how many people it hit and what it cost.

---

## 5. The Same Failure, Told Twice

Here is the question Vivek got: *"Tell me about a time you failed."*

#### Vivek's first answer

> We had a big issue with SMS notifications last year. The retry logic had a problem, and because of how the queue and the vendor interacted, customers got many duplicate messages. It was a really stressful night, the bill was very high and support was flooded. The team worked hard on it, we found the issue and fixed it. After that we were much more careful with notification changes.

The failure is real, but the owner is missing. "The retry logic had a problem" hides who changed it. "The team worked hard" hides what Vivek did. "More careful" is not a change anyone can check.

#### Vivek's answer a few months later

> In August last year I changed our SMS retry setting from two attempts to five without checking that the vendor treated each attempt as a new message. About 3.4 lakh customers got up to six copies of the same update, and it cost roughly ₹1.9 lakh in one evening. A support agent flagged it at 9:40 PM. By 9:52 I had rolled back my change and paused the queue. I posted in the incident channel that it was my change, then called the support lead so their team had a script for customers before the morning shift. The next day I found the real cause: we had no idempotency key on outgoing messages, so any retry was a fresh SMS. I added the key, wrote a contract test against the vendor sandbox, and made retry settings need a second reviewer. I also agreed a credit with the vendor that brought the bill down by about 40 percent. In the fourteen months since, we have changed retry settings six times with zero duplicate sends.

Both answers describe the same night. The second one has a time, a number for every claim, the words "my change" said early, and a chain of actions that goes all the way to a fix that is still holding.

> 💡 **Why the second answer wins**
> 
> It shows all four moves in order, uses "I" for every action Vivek actually took, and ends with proof that the system changed. An interviewer can pull on any thread, such as the vendor credit or the second reviewer rule, and a real story has more to say.

---

## 6. The Follow Ups That Test Ownership

A good interviewer will not stop at your first answer. In failure stories the follow ups often probe one thing: will you quietly push the blame somewhere else when given the chance?

![Decision flow for the follow up question whose fault was it. A grey diamond asks how much was in your control. If all of it, own it fully and name your mistake first. If part of it, own your part, then explain what you did beyond it. If none of it, own the response and describe what you drove afterwards. All three paths lead to a black node: strong signal, owner, not bystander.](../images/handling-failures-ownership/1796017014192-324587710.png)

*However the blame was really split, there is always a part you can own clearly.*

| Follow up | Weak reply | Owner reply |
|---|---|---|
| "Whose fault was it?" | "The vendor's API was badly documented." | "Mine. I changed it without testing against the vendor." |
| "Why didn't code review catch it?" | "The reviewer missed it." | "I didn't mention the vendor risk in the PR, so they had no reason to look." |
| "What would you do differently?" | "Be more careful." | "Test against the sandbox before any retry change, which is now a rule." |
| "How did your manager react?" | "They were upset." | "They asked for a written note by noon. I sent it at 10 with the fix plan." |

Notice that the owner replies are not harsh self criticism. They are calm, factual and short. Over apologising in an interview can sound as unconvincing as blaming.

---

## 7. Picking the Right Failure

Not every failure works for an ownership question. You want one where you had real responsibility and where your actions afterwards made a visible difference.

| Type of failure | Works for ownership? | Why |
|---|---|---|
| Your change caused a production issue | Very well | Clear ownership and a natural recovery arc |
| You missed a deadline you had committed to | Well | Shows how you reset expectations and recovered |
| A technical bet of yours did not pay off | Well | Shows judgement and how you unwind a decision |
| Someone else broke it and you helped | Only with care | Easy to sound like a bystander or a hero |
| A failure from college with no real stakes | Weak for experienced roles | Freshers can use it, others should pick work stories |
| A failure that was really a strength in disguise | Avoid | "I worked too hard" reads as dodging the question |

---

## 8. Do This, Avoid That

**✅ Pros**

- Do: say "my change" or "my decision" in the first 30 seconds.
- Do: give the time it took you to contain the damage.
- Do: describe one lasting change to a process, test or tool.
- Do: end with evidence that the fix held over weeks or months.
- Do: credit teammates by name for what they did, alongside your own part.

**❌ Cons**

- Avoid: "there was an issue" or "things went wrong" with no owner.
- Avoid: long detail about the chaos and little about your actions.
- Avoid: "we learned to be more careful" as the only outcome.
- Avoid: ending the story the night of the incident.
- Avoid: blaming a vendor, teammate or manager, even indirectly.

---

## 9. What Vivek Changed

After the rejection, Vivek went back to the incident and rebuilt the story over two weekends.

1. **Opened the old incident document** and the Slack thread to get the real timestamps: flagged at 9:40 PM, rolled back at 9:52 PM, note sent at 10 the next morning.
2. **Listed every action Vivek personally took** and every action others took, then removed the "we" sentences that hid the split.
3. **Found the proof of the fix:** six retry changes since, zero duplicate sends, and the vendor credit that cut the bill.
4. **Timed the answer** with a friend and cut the crash part down to under a minute.
5. **Practised the blame follow ups** until "it was my change" came out calmly, without extra apology.

Five months later Vivek interviewed at a fintech company in Bengaluru. The question was almost the same: *"Tell me about a mistake that affected customers."* This time the crash took 50 seconds and the recovery took two minutes. The interviewer spent the follow ups on the idempotency key and the review rule. The offer came through, and the written feedback said "took clear ownership and fixed the system, not just the bug".

---

## 10. Try This Today

This exercise takes about 20 minutes and works with any failure you have.

- **Pick one failure:** a time your work hurt users, a deadline or a team, even in a small way.
- **Write the four moves:** one line each for contain, tell, fix the cause and prevent.
- **Add the times:** when it was noticed, when you contained it, when you told people.
- **Find the proof:** one fact that shows the prevent step worked over the following weeks.
- **Run the blame test:** answer "Whose fault was it?" out loud in one sentence that starts with your part.

If any of the four moves is empty, that is the part of the story to work on first, or a sign to pick a different failure.

---

## 11. Key Takeaways

- In ownership rounds, a failure story is judged mostly on what you did after things broke.
- Show four moves: contain the damage, tell people early, fix the real cause and prevent a repeat.
- Spend about 30 percent of the answer on the failure and the rest on your response and the result.
- Say plainly which part was yours and answer blame follow ups calmly, without deflecting or over apologising.
- End with proof that the fix held, not with the night of the incident.
- Next up is **Delivering Results**, which shows how to prove you ship consistently, even when circumstances are against you.

