# Microsoft

*Behavioural Interview › Interview Experiences*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/microsoft-interview-experience

Irfan had four years at a SaaS company in Hyderabad that built invoicing software for about 18,000 small businesses. Irfan's first Microsoft loop, for an SDE II role at the India Development Center, went well on paper. Four interviews, four coding problems, all solved. Irfan had prepared only for code, because a senior colleague had said Microsoft "does not really have a behavioral round".

The last interviewer was a principal engineering manager. The coding question took twenty minutes. The other twenty five minutes were about a failure, a piece of hard feedback and what Irfan had learned in the last year. Irfan talked about a delayed release and blamed an unclear spec from product. A week later the recruiter said the team had decided not to proceed. The note was short: *"Strong coder. We did not see enough learning from setbacks."*

Eleven months later Irfan interviewed with Microsoft again. This topic walks through both loops: how Microsoft really runs its behavioral questions, what the final senior interviewer listens for, and what Irfan said the second time.

![Map of this topic. At the top is the Microsoft behavioral interview. Below it are six parts: spread across the loop, there is no single behavioral round. Where it sits, the first 15 minutes of every round. Growth mindset, the lens on every answer. The AA round, the final senior check. Two failure answers, blame versus learning. And Irfan's second loop, what changed.](../images/microsoft-interview-experience/1796017541619-129840041.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. How Microsoft Runs the Behavioral Part

> 💡 **In one line**
> 
> At Microsoft the behavioral interview is usually not one separate round. Almost every interviewer in the loop spends part of the hour on your past projects and how you work, and the final senior interviewer leans on it most.

Irfan's colleague was half right. Many Microsoft loops do not have a slot named "Behavioral". But that does not mean the questions are missing. They are spread out, a few minutes at the start of each round, and then concentrated in the hiring manager round and the last one.

This spread is exactly why candidates underprepare. Nobody blocks out time for a round that does not appear on the schedule. Then four different people each ask two or three questions, and together that is more behavioral time than many companies spend in a dedicated round.

---

## 2. Where It Sits in the Loop

Microsoft loops vary by team and level, but most engineering loops in India follow a shape like Irfan's.

![The Microsoft interview loop in two rows. Top row: a 20 to 30 minute recruiter call, then a screen that is either an online test or a phone interview, then loop rounds one to three, each with project talk followed by coding. Bottom row: the hiring manager round with more stories and less code, highlighted in yellow, then the As Appropriate round, the senior final check, also in yellow, and finally the decision on the offer and level.](../images/microsoft-interview-experience/1796017542317-647651163.png)

*Behavioral questions appear in every round, but they grow heavier in the last two.*

| Round | Behavioral share | What Irfan was asked |
|---|---|---|
| Loop rounds 1 to 3 | First 10 to 15 minutes | "Walk me through a recent project", then one short question |
| Hiring manager | Roughly half the round | Conflict, prioritisation, why this team |
| As Appropriate | Half or more of the round | Failure, feedback, learning, a hard decision |
| Recruiter call | A few minutes | Why Microsoft, why now, notice period |

> **Note**
> 
> The exact number of rounds changes by team. Some teams run four interviews in one day, some split them across two days. The pattern of project talk at the start and heavier behavioral weight at the end is the part that stays the same.

---

## 3. Growth Mindset: The Lens on Every Answer

Since Satya Nadella became CEO in 2014, Microsoft has talked publicly and often about **growth mindset**, the idea from psychologist Carol Dweck that abilities grow through effort, feedback and learning. Microsoft's public culture pages also stress being customer obsessed, diverse and inclusive, and working as **One Microsoft** across team boundaries.

In the interview this turns into a simple test. Interviewers listen for whether you learn from what goes wrong, seek out feedback and grow, or whether you defend yourself and move on.

| Culture idea | Question you may hear | Strong signal |
|---|---|---|
| Growth mindset | "Tell me about a time you failed." | You own the gap and show what you changed |
| Learning | "What is something new you learned recently?" | A real skill, how you learned it, where you used it |
| Customer obsessed | "Tell me about a time you changed a plan for a user." | You used real user data, not just opinion |
| One Microsoft | "Describe working with a team that had other goals." | You found a shared goal instead of escalating |
| Feedback | "What is the hardest feedback you have received?" | You accepted it and can show the result |

Irfan's first loop failed on exactly the first row. The coding was fine. The failure story showed someone who explains setbacks instead of learning from them.

---

## 4. Irfan's Second Loop, Round by Round

The second loop was for SDE II on a different team, all on one day over video calls.

| Round | Behavioral part | Coding or design part |
|---|---|---|
| Round 1 | "Walk me through your invoicing export work", 12 minutes | A string parsing problem |
| Round 2 | "Tell me about something you learned quickly", 8 minutes | A graph problem |
| Round 3 | "Describe a disagreement on a design", 10 minutes | Low level design of a rate limiter |
| Hiring manager | Priorities, a conflict, why this team, 30 minutes | A short design discussion |
| As Appropriate | Failure, feedback, a hard call, 30 minutes | One medium coding problem |

Across five interviewers, Irfan answered nine behavioral questions. The invoicing export project came up in three of them from different angles, which is common. Interviewers do not coordinate their questions, so your best project will be pulled apart more than once.

---

## 5. The Project Deep Dive in Every Round

Nearly every round opened with "walk me through a project you are proud of". It sounds like a warm up. It is not. The interviewer uses it to judge your depth, your role and how clearly you explain.

| Follow up | What it was really checking |
|---|---|
| "What was the hardest technical part?" | Whether Irfan understood the system deeply |
| "What did you own, and what did others own?" | Personal scope at the SDE II level |
| "Why that approach and not a queue service?" | Trade offs, not just the final choice |
| "How did customers react?" | Customer focus and measurement |
| "What would you redo now?" | Learning and honesty about gaps |

Irfan prepared one project in depth this time: moving large invoice exports from a synchronous API call to background jobs. With numbers ready, Irfan could answer any of these follow ups in under a minute.

---

## 6. The As Appropriate Round

The last interview in many Microsoft loops is with the **As Appropriate** interviewer, often shortened to AA. Candidates and public prep guides describe this person as a senior manager or senior engineer, usually from outside the immediate team, who meets you only if the earlier rounds went well enough and whose view weighs heavily in the final decision.

The AA round tends to be broader than the others. Expect questions like:

- "Tell me about a time you failed. What did you do next?"
- "What is the hardest feedback you have received, and what changed?"
- "Tell me about a decision you made that turned out to be wrong."
- "Where do you want to be in three years, and why Microsoft for that?"

Reaching the AA round is a good sign, but it is not a formality. Irfan's first loop ended right here, after four clean coding rounds.

---

## 7. One Question, Two Answers

Both AA interviewers asked Irfan the same thing: *"Tell me about a time you failed."*

#### Irfan's answer in the first loop

> We had a release for bulk invoice exports that got delayed by three weeks. The main reason was that the product team kept changing the requirements, so we had to rework things multiple times. In the end we delivered it and customers were happy. I learned that requirements should be frozen early.

Look at where the failure sits. It belongs to the product team, and the lesson is about what other people should do. There is no gap Irfan admits, so there is nothing Irfan could have learned. To an interviewer listening for growth mindset, this sounds like someone who will repeat the same delay next year.

#### Irfan's answer in the second loop

> In March last year I built our bulk invoice export as a normal API call. I tested it with 500 invoices, but our larger customers had 40,000, so exports timed out and we got about 900 support tickets that month. The real gap was mine: I never asked support for the largest real account size. I moved exports to background jobs with an email link, which took me two weeks, and tickets dropped to about 60 a month. Since then I start every feature by asking support for the biggest real customer, and I have added that question to our team's design template.

> 💡 **Why the second answer wins**
> 
> Irfan names a specific gap as their own, shows what was learned, shows the fix with a number and then proves the learning lasted by pointing to a habit and a template change. That is exactly what a growth mindset answer looks like.

---

## 8. What a Growth Mindset Answer Looks Like

Every failure, feedback or wrong decision question at Microsoft can go one of two ways. The difference is not whether something went wrong. It is what the story shows afterwards.

![Flow of a failure question at Microsoft. The question is: tell me about a time you failed. The key check is what the story shows. If it shows excuses, such as blaming the team or the deadline, it leads to a fixed mindset signal, someone likely to repeat it. If it shows learning, a gap you admit, it leads to what you changed, such as a habit, a tool or a process, and then to proof it lasted, which is the growth mindset signal.](../images/microsoft-interview-experience/1796017542977-603186860.png)

*A failure story is scored on what came after the failure, not on how small the failure was.*

Notice the chain on the right side has three links. Most candidates stop at the first, "I learned to communicate better". Interviewers want the second and third: the concrete change and the proof that it stuck.

---

## 9. Myth vs Reality

**✅ Pros**

- Reality: behavioral questions appear in almost every round, just a few minutes at a time.
- Reality: the AA round can reject a candidate who cleared every coding round.
- Reality: an honest failure with a lasting change scores better than a safe, tiny one.
- Reality: your main project will be probed by several interviewers, so prepare it in depth.

**❌ Cons**

- Myth: Microsoft has no behavioral interview, so only coding matters.
- Myth: reaching the final round means the offer is nearly certain.
- Myth: pick a failure so small that it cannot hurt you.
- Myth: each interviewer will ask about a different project, so prepare many shallow ones.

---

## 10. What Irfan Changed

Between the two loops Irfan spent about six weekends on behavioral preparation, alongside regular coding practice.

1. **Rewrote every setback story** so the gap belonged to Irfan, with a clear lesson and a change that lasted.
2. **Prepared one main project in depth**: the hardest part, the trade offs, the numbers before and after, and what Irfan would redo.
3. **Built a short list of learning stories**, including teaching themselves background job design and asking a senior engineer for code review feedback every week.
4. **Practised the AA questions** with a friend at a product company, who asked "and what changed after that?" until every story had proof.

The second loop ended with an SDE II offer. The recruiter shared that the AA interviewer had written about "clear ownership of mistakes and real changes that followed". The same export project that had been a blame story in the first loop became the strongest answer in the second.

---

## 11. Try This Today

Spend 20 minutes on your own failure story, the way an AA interviewer would test it.

- **Write the failure:** one real setback, with a month, a number and who was affected.
- **Find your gap:** remove every sentence that blames someone else, then name what you personally missed.
- **Name the change:** a habit, a check, a tool or a process you added because of it.
- **Add the proof:** one line on how you know the change stuck, such as a later project or a team template.

If your story still has a strong ending after you remove all the blame, it is ready for a Microsoft loop.

---

## 12. Key Takeaways

- Microsoft usually spreads behavioral questions across the whole loop instead of one named round.
- The hiring manager and As Appropriate rounds carry the most behavioral weight.
- Growth mindset is the lens: interviewers listen for what you learned and changed, not for excuses.
- Prepare one main project deeply, because several interviewers will probe it from different angles.
- A strong failure answer names your own gap, a concrete change and proof that it lasted.
- Next up is **Uber**, which walks through a candidate's behavioral round there and what its interviewers focus on.

