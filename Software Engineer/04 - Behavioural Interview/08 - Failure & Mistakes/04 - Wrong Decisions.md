# Wrong Decisions

*Behavioural Interview › Failure & Mistakes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/wrong-decisions

Lavanya had five years of experience and was the senior engineer on the live classes team at an edtech startup in Chennai, serving about 2 lakh learners a day. The company paid a video vendor around ₹6 lakh a month. Lavanya made a strong case to build an in house live video stack on open source media servers, and the CTO agreed. Three engineers spent four months on it.

The new stack went live in January, just before board exam season. Dropped classes rose from about 1.5 percent to 7 percent, and support tickets about frozen video went from 40 a day to over 300. After three weeks of patches, Lavanya wrote a one page note recommending a move back to the vendor. The team switched back in ten days. The decision had cost roughly four months of engineering time and a lot of goodwill with learners.

Two years later, interviewing for a staff role, Lavanya was asked, *"Tell me about a decision you made that turned out to be wrong."* In a practice run Lavanya answered, "Probably that I trust my team too much and take on too much myself." The mentor running the practice smiled and said, "That is a compliment dressed as a mistake. Tell me about the video stack." This topic is about telling the real one.

![Map of this topic. At the top is the wrong decisions header. Below it are six parts: what they test, judgement and honesty. Decision or outcome, not every loss means the decision was wrong. Your reasoning then, the options and why you chose. Two answers, a humble brag versus a real call. Reversing it, speed and sunk cost. And Lavanya's rewrite, what changed.](../images/wrong-decisions/1796017217567-484493532.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Question Is Really Testing

> 💡 **In one line**
> 
> A wrong decision question asks you to own a technical or product call you made that turned out badly, so the interviewer can judge your reasoning at the time, how quickly you noticed and reversed it, and how you decide differently now.

This question is different from an incident or a missed deadline. Those are about execution. A wrong decision is about **judgement**: you looked at the options, picked one and it was the wrong one. Interviewers for senior roles care about this a lot, because senior engineers make calls that cost months when they go wrong.

- **Reasoning:** was the original call sensible with what you knew, or careless?
- **Detection:** did you notice the signals, or did someone else have to tell you?
- **Reversal:** did you change course quickly, or defend the decision too long?
- **Growth:** do you decide differently now, in a way you can show?

Amazon's public Leadership Principles include **Are Right, A Lot**, which says leaders seek diverse perspectives and work to disconfirm their beliefs. A wrong decision story is the natural place to show the second half of that sentence.

---

## 2. A Wrong Decision Is Not Just a Bad Outcome

Before you pick a story, separate the quality of the decision from the result. Some decisions were sound and still went badly because of luck. Some were poor and happened to work. Interviewers notice when candidates confuse the two.

|  | Good outcome | Bad outcome |
|---|---|---|
| Sound decision | Normal success story | Bad luck, so explain why you would choose it again |
| Poor decision | Got lucky, so admit what you missed | A true wrong decision, the best story for this question |

For this question you want the bottom right box: a call that was weak at the time and also went badly. That is where real learning lives. If your story turns out to be in the top right box, it can still work, but say clearly, "I would make the same call again, and here is why."

> **Note**
> 
> Lavanya's video stack sat in the bottom right. Lavanya had not tested the stack at exam season load, and had treated the vendor cost as the only factor while ignoring reliability. Those were real gaps in judgement, not bad luck.

---

## 3. Kinds of Wrong Decisions You Can Use

| Type | Example | What it shows when told well |
|---|---|---|
| Build versus buy | Built an in house tool when a vendor was cheaper overall | You now weigh total cost, not just the invoice |
| Architecture | Split a service into microservices too early | You match design to team size and stage |
| Technology choice | Picked a new database the team did not know | You count learning cost and on call risk |
| Product call | Shipped a feature without talking to users | You validate before building |
| People or process | Assigned a critical task to the wrong person | You match work to strengths and check in |

Pick a decision where you were the main decision maker or the strongest voice for it. A call your manager made that you merely carried out does not show your judgement.

---

## 4. The Same Question, Two Answers

The question: *"Tell me about a decision you made that turned out to be wrong."*

#### Lavanya's practice answer

> I think my biggest wrong decision is that I trust my team too much and take on too much myself. Sometimes I end up doing work that others could do, and that affects my own deadlines. I am now learning to delegate better.

This is a classic humble brag. It is a strength dressed as a weakness, there is no single decision in it and nothing can be checked. Interviewers hear it often, and it usually reads as evasive rather than modest.

#### The answer Lavanya gave in the real interview

> In mid 2023 I pushed our edtech company to replace a video vendor costing about ₹6 lakh a month with an in house stack on open source media servers. I made the case mainly on cost and I did not load test it at exam season traffic. We launched in January and dropped classes went from 1.5 percent to 7 percent, with support tickets about frozen video jumping from 40 to over 300 a day. I spent three weeks patching, then realised I was defending my own idea. I wrote a one page note to the CTO recommending we go back to the vendor, and we switched within ten days. It cost about four months of three engineers' time. Since then, for any build versus buy call, I write down the total cost including on call and reliability risk, and I run a load test at peak traffic before committing. Last year that process made me recommend buying a search service instead of building one, and it saved the team a quarter.

The real answer names a specific decision, the reasoning behind it, the gap in that reasoning, the hard numbers, the moment of reversal and a process change with later proof.

> 💡 **The sentence that carries the answer**
> 
> "I realised I was defending my own idea." Interviewers rarely hear a candidate admit to sunk cost thinking. That single line shows the self awareness that the question exists to find.

---

## 5. Show Your Reasoning at the Time

Strong wrong decision stories do not start with the failure. They start with the options on the table and why the choice made sense back then. This proves you were not careless, and it makes the gap you later found much clearer.

![The shape of a wrong decision story in two rows. First row: options then, what you could choose. Why you chose, your reasoning at the time. Signals, highlighted in yellow, the data that said the decision was wrong. Second row: reverse, how fast you changed course. Cost, the honest size of the damage. And now, how you decide differently, shown as the final outcome.](../images/wrong-decisions/1796017218262-912100489.png)

*Start with the options and your reasoning, then the signals, the reversal and what you do differently now.*

- Name at least two options you had, so the interviewer sees a real choice.
- Give the main reason you picked yours, even if it now looks weak.
- Name the specific thing you missed, such as load, team skills or user needs.
- Keep this part under 45 seconds so the reversal and learning get enough time.

---

## 6. Reversing It: Speed and Sunk Cost

How long you defended the wrong call matters as much as the call itself. Amazon's public shareholder letters describe decisions as one way doors, which are hard to undo, and two way doors, which can be reversed cheaply. Many engineering decisions are two way doors, and the mistake is treating them as permanent because a lot of effort has gone in.

![Decision flow once signals say a decision is wrong. Start: signals say the decision is wrong. First ask: is the data clear, not just one bad week? If no, set a checkpoint with a date and a metric. If yes, ask: would you choose it again today? If yes, stay the course and explain why openly. If no, reverse now and ignore the sunk cost, highlighted in yellow, then tell people early, owning the call and the plan.](../images/wrong-decisions/1796017219016-607725984.png)

*The key question is whether you would make the same choice today, not how much you have already spent on it.*

In your story, say how long it took from the first clear signal to the reversal, and what finally made you act. Three weeks of patching, as in Lavanya's case, is honest and acceptable when you also say what you would do sooner now. Six months of denial is a harder story to tell.

---

## 7. The Follow Ups You Will Get

| Follow up | What they are checking | A strong reply includes |
|---|---|---|
| "Who else agreed with the decision?" | Whether you hide behind others | "The CTO approved it, but I was the one pushing for it." |
| "Did anyone warn you?" | Openness to dissent | An honest yes or no and what you did with the warning |
| "Why did it take three weeks to reverse?" | Sunk cost awareness | What held you back and the signal you act on sooner now |
| "What would you have needed to know?" | Judgement | The specific missing data, such as peak load behaviour |
| "How did the team react?" | Leadership and trust | How you explained the reversal and kept morale up |
| "Have you made a similar call since?" | Real learning | A later decision where your new process changed the outcome |

The question "Did anyone warn you?" catches many candidates. If someone did, admit it and say what you learned about listening. Pretending nobody saw it coming rarely holds up.

---

## 8. Myths and Reality

**✅ Pros**

- Reality: a real, costly decision shows more maturity than a tiny safe one.
- Reality: interviewers expect senior people to have made wrong calls.
- Reality: reversing your own decision quickly is a strength they look for.
- Reality: you can name others involved and still own your part clearly.

**❌ Cons**

- Myth: pick a small, harmless decision so you do not look bad.
- Myth: admitting a wrong call will make them doubt your judgement.
- Myth: you should defend the decision as partly right to save face.
- Myth: if your manager approved it, it was not really your decision.

---

## 9. What Lavanya Changed

Lavanya dropped the humble brag and rebuilt the video stack story over a week.

1. **Wrote the options as they were in 2023**: stay with the vendor, negotiate the price down or build in house, with the reason for choosing to build.
2. **Named the two gaps**: no load test at exam season traffic and treating cost as the only factor.
3. **Gathered the numbers**: dropped class rate, daily tickets, time to reverse and engineering months spent.
4. **Found the proof of learning**: the later search service decision where the new build versus buy checklist led to buying.
5. **Practised the warning question**, because one engineer had in fact raised load concerns early, and Lavanya now says so plainly.

In the staff engineer loop at a product company in Bengaluru, a senior interviewer asked exactly this question and then followed up with, "Did anyone warn you?" Lavanya answered, "Yes, one engineer did, and I underweighted it. Now I ask the quietest person in the review to argue against my proposal." The interviewer wrote for a while before the next question. The feedback later described Lavanya as "self aware about trade offs and quick to correct course", and the offer followed.

---

## 10. Try This Today

Give this 20 minutes.

- **List three calls you drove:** a tool choice, a design, a product or process decision from the last few years.
- **Place each in the two by two:** sound or poor decision, good or bad outcome. Pick one from the poor and bad box.
- **Write the options you had:** and the reason you chose yours at the time.
- **Name the gap and the reversal:** what you missed, when you noticed and what you did.
- **Find a later decision:** where your new way of deciding gave a better result.

---

## 11. Key Takeaways

- Wrong decision questions test judgement, detection, reversal and growth.
- Separate a poor decision from a bad outcome, and pick a story that was truly a weak call.
- Avoid humble brags; use one real decision with numbers and a clear cost.
- Show your reasoning at the time, then the signal, the reversal and what you do differently now.
- Owning sunk cost thinking and quick course correction are strong signals.
- Next up is **Lessons Learned**, which shows how to turn any failure story into a clear, believable takeaway.

