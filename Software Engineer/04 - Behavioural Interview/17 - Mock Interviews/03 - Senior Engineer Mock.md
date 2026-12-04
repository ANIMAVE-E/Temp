# Senior Engineer Mock

*Behavioural Interview › Mock Interviews*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/senior-engineer-mock-interview

Sana had eight years of experience, the last four at a digital lending company in Bengaluru. Sana had led the move of 40 lakh loan accounts from an old monolith to a new ledger service, a nine month project that touched three teams and fourteen engineers. On paper it was a perfect senior story. Sana applied for a Senior Software Engineer role at a large product company in Hyderabad and cleared both coding rounds and the system design round.

Then came the email. The company liked Sana and wanted to make an offer, but one level lower. The recruiter shared the feedback in plain words: *"The behavioral answers showed strong execution, but the scope sounded like one team. We could not see the cross team leadership the senior level needs."* Sana had told the ledger story, but told it as a list of tickets: *"I wrote the migration scripts, I fixed the reconciliation bug, I did the cutover."*

Sana did not accept the lower offer. Instead Sana asked Kabir, a staff engineer and old college friend, to run a proper senior mock round every Saturday for a month. This topic is that mock: how it is set up, which questions it uses, how the interviewer probes and how you score it honestly.

![Map of this topic. At the top is the senior engineer mock. Below it are six parts: what changes at senior level, meaning scope, ambiguity and influence. The 60 minute format with five questions and deep probes. The question set and what each one tests. Two answers to the same question, team level versus org level. Scoring the mock as down level, at level or strong. And Sana's second loop, what changed.](../images/senior-engineer-mock-interview/1796017402612-533927452.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Senior Engineer Mock Is

> 💡 **In one line**
> 
> A senior engineer mock is a practice behavioral round where the questions, the follow ups and the scoring are set to the senior bar, so you find out whether your stories show cross team scope, sound judgement and influence, not just good execution.

A normal mock checks if your stories are clear. A senior mock checks something harder: **whether your stories prove the level you are applying for**. At senior level, behavioral rounds do a second job besides hire or no hire. They help decide the level of the offer.

That is exactly what happened to Sana. The answers were not bad. They were mid level answers given by a senior engineer, and the panel scored what it heard.

---

## 2. What Changes at Senior Level

The questions often sound the same as for a mid level engineer. What changes is what the interviewer is listening for. Use this table to set up the mock and to brief your mock interviewer.

| Signal | Mid level answer sounds like | Senior answer sounds like |
|---|---|---|
| Scope | My feature, my service, my sprint | A problem spanning teams, quarters or the whole product |
| Ambiguity | The task was clear, I delivered it well | Nobody had defined the problem, so I framed it |
| Influence | I convinced my teammate | I aligned two teams and a product head who disagreed |
| People | I helped a junior with a bug | I grew two engineers who now own parts of the system |
| Impact | The API got faster | Latency fell 40 percent and loan approvals rose 6 percent |
| Judgement | I chose the best tech | I chose a slower path on purpose and here is the trade off |

> **Note**
> 
> Many large companies publicly describe their levels in terms of scope and impact, and down leveling a candidate with a lower offer is a common, open practice. A senior mock exists to catch this before the real loop does.

---

## 3. The 60 Minute Mock Format

Run the senior mock as one hour, even if the real round is 45 minutes. The extra time goes into scoring and the debrief, which is where most of the learning happens.

![The senior mock format in two rows. First row: a 5 minute warm up, then five questions over 40 minutes highlighted in yellow, then 5 minutes of reverse questions. Second row: 5 minutes of silent scoring by the mock interviewer, then a 5 minute debrief shown in black as the final step.](../images/senior-engineer-mock-interview/1796017403289-914757121.png)

*The questions take 40 minutes. Scoring and the debrief take the last ten, and they matter just as much.*

| Block | Time | What the mock interviewer does |
|---|---|---|
| Warm up | 5 min | Asks for a 90 second career summary and checks it leads with scope |
| Questions | 40 min | Asks five questions, about 8 minutes each, probes at least three levels deep |
| Reverse questions | 5 min | Listens for questions a senior hire would ask about strategy and team health |
| Silent scoring | 5 min | Fills the score sheet alone, without discussion |
| Debrief | 5 min | Reads out scores with one quoted line as evidence for each |

Two rules make the mock realistic. The interviewer does not nod along or give hints. And the candidate cannot restart an answer. Real rounds do not have undo buttons.

---

## 4. The Senior Question Set

Kabir used these five questions with Sana. Each one targets a senior signal, and each has a follow up designed to find where the candidate's real part ends.

| Question | Senior signal tested | Hard follow up |
|---|---|---|
| Tell me about the most complex project you led end to end. | Scope and ownership | Which decision in it would have gone differently without you? |
| Describe a time you set technical direction for more than your own team. | Influence without authority | Who pushed back, and what did you give up to get agreement? |
| Tell me about a problem nobody had clearly defined. | Handling ambiguity | How did you decide what not to do? |
| Tell me about an engineer you helped grow. | Multiplying the team | What can that person do now that they could not do before? |
| Describe a decision you made that turned out wrong. | Judgement and honesty | When did you realise, and what did you change in the process? |

Notice that every follow up is about *decisions*, not tasks. Senior rounds rarely care how you wrote the code. They care why the work went in that direction and what part you played in choosing it.

---

## 5. The Same Question, Two Answers

This is the question that cost Sana the level the first time: *"Tell me about the most complex project you led end to end."*

#### Sana's first answer

> I led our ledger migration. I wrote most of the migration scripts in Python, built the reconciliation job that compared old and new balances, and fixed a tricky rounding bug that was causing mismatches of a few paise. I also handled the final cutover on a weekend. It went smoothly and we moved 40 lakh accounts.

Every sentence is true and every sentence is about Sana's hands on work. There is no problem framing, no disagreement, no other team and no business result. A panel hears a very good engineer working inside a plan someone else made.

#### The answer Sana gave after four mocks

> In early 2025 our monolith ledger was causing about 30 reconciliation tickets a week and blocking a new credit line product. I wrote the proposal to split it out, and the hard part was getting the payments team and the collections team to agree on one source of truth, since each owned half the data. I ran three design reviews, and when collections refused a dual write period, I offered to build the reconciliation tooling ourselves in exchange. I split the work across fourteen engineers in three teams and kept one decision for myself: a slower, account by account cutover instead of one big weekend switch. It took six weeks longer, but we moved 40 lakh accounts with zero customer facing errors, reconciliation tickets fell to two a week, and the credit line product launched that quarter.

The second answer still mentions the hands on work, but it is now evidence inside a bigger story. It shows Sana framing the problem, negotiating between teams, delegating and making one deliberate trade off.

> 💡 **Why the second answer reaches senior**
> 
> It answers the three questions every senior panel quietly asks: was the problem bigger than one team, did this person shape the direction, and did the outcome matter to the business? The first answer answers only whether the person can execute, which is the mid level bar.

---

## 6. How the Mock Interviewer Probes

The most useful thing Kabir did was keep asking questions after the story ended. A senior story should get wider as you dig, not narrower.

![Probe ladder for a senior story. The story is told in the first two minutes. Probe one asks who else was involved. Probe two asks what you decided alone. Probe three asks who disagreed and how it was resolved. Then the decision point: where does your part end? If it ends inside one team, it is a mid level signal of a strong executor. If it goes across teams, it is a senior signal of direction and influence, shown in yellow.](../images/senior-engineer-mock-interview/1796017403870-194826999.png)

*Three probes usually show the real edge of a candidate's scope.*

Tell your mock interviewer to use these probes in this order, and to stop only when the answer becomes vague:

- **Who else was involved?:** checks if other teams, managers or product people were part of the story.
- **What did you decide alone?:** separates your judgement from the team's plan.
- **Who disagreed, and how did it end?:** tests influence without authority.
- **What would have happened without you?:** tests whether you were the reason for the outcome.
- **What did the business get?:** tests whether you track impact beyond engineering metrics.

---

## 7. Scoring the Mock Honestly

A mock is only useful if the score is honest. Kabir scored each answer on a simple four point scale, using one quoted line as proof.

| Score | Label | What the answer showed |
|---|---|---|
| 1 | Not ready | Vague, team level "we", no clear personal role |
| 2 | Down level risk | Clear personal work, but scope stays inside one team |
| 3 | At senior level | Cross team scope, a real trade off, measurable result |
| 4 | Strong senior | Framed an unclear problem, aligned people, grew others, business impact |

Average the five scores. Below 2.5 means you would likely be down leveled. Between 2.5 and 3.2 is a borderline senior. Above 3.2 is a confident senior loop. Sana's first mock averaged 2.2, which matched the real feedback almost exactly.

> **Note**
> 
> This scale is a practice tool, not any company's internal rubric. The next topic covers how real evaluation rubrics are built and used.

---

## 8. Do vs Avoid in a Senior Mock

**✅ Pros**

- Do open each story with the problem and why it mattered to the business.
- Do name the other teams and people, and what each wanted.
- Do state one decision you owned and the trade off you accepted.
- Do end with a business number and one thing the team still uses.
- Do pick a mock interviewer at or above the level you want.

**❌ Cons**

- Avoid opening with the tech stack and the tickets you closed.
- Avoid hiding other teams behind a single "we".
- Avoid describing only tasks someone else had already planned.
- Avoid ending on "it went smoothly" with no measured result.
- Avoid practising only with friends at your own level who will be polite.

---

## 9. What Sana Changed

Over four Saturday mocks, Sana changed the preparation in five concrete ways.

1. **Rebuilt six stories from the top down.** Each now starts with the business problem, then the people, then the decision, and only then the technical work.
2. **Added the other side of every conflict.** For the ledger story, Sana wrote down exactly what the collections team wanted and why their concern was fair.
3. **Found the business numbers.** Sana went back to old dashboards for the ticket counts and asked a product manager for the credit line launch date.
4. **Prepared a growth story with proof.** A junior engineer Sana mentored had since led the reconciliation service on their own, which became the answer to the people question.
5. **Tracked the mock scores.** The average went from 2.2 to 2.8 to 3.1 and finally 3.4 in the fourth mock.

Two months later Sana interviewed at another product company in Bengaluru. The behavioral round asked about leading a complex project, influencing another team and a wrong call. The offer came at the senior level, and the written feedback said *"clear cross team ownership and thoughtful trade offs"*.

---

## 10. Try This Today

Run a 20 minute mini version of the senior mock on your own story.

- **Pick your biggest project:** the one you would use for "the most complex project you led".
- **Write three lines:** the business problem, the teams involved, the one decision you owned.
- **Answer the five probes:** out loud or in writing, without stopping to think for more than ten seconds.
- **Score yourself:** on the 1 to 4 scale above, and write the one line that justifies the score.
- **Fix the weakest link:** if you scored 2, find the cross team part of the story you have been leaving out.

If you cannot find any cross team part at all, that is useful too. It tells you which story to replace before a real senior loop.

---

## 11. Key Takeaways

- A senior mock tests whether your stories prove the senior level, not only whether they are clear.
- At senior level, behavioral rounds also decide the level of the offer, so mid level answers lead to down leveling.
- Run the mock as one hour: five questions in 40 minutes, then silent scoring and a debrief.
- Senior follow ups are about decisions, disagreements and scope, so stories must get wider as they are probed.
- Score each answer with a quoted line as proof and aim for an average above 3 before the real loop.
- Next up is **FAANG Mock**, which runs a mock in the exact format big tech companies use.

