# Cross Team Collaboration

*Behavioural Interview › Teamwork & Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/cross-team-collaboration

Aditi had five years as a backend engineer at a health insurance tech company in Pune. The payments team, where Aditi worked, was asked to launch UPI AutoPay for monthly premiums before the renewal season. About 1.2 lakh policies would renew in that window, and 22 percent of manual renewals were failing because people forgot or their payment timed out.

The backend was the easy part. Aditi also needed the mobile app team to add a mandate screen, the risk team to approve mandate limits and the partner integration team to get a slot with the bank. None of them reported to Aditi's manager, and all of them had their own quarter planned. In an interview at a large e-commerce company a year later, Aditi was asked, *"Tell me about a time you needed something from a team with different priorities."* Aditi answered, "The mobile team was not cooperating, so I escalated to my director and it got done." The feedback: *"Relied on escalation. Little evidence of influencing without authority."*

The worst part was that Aditi had done far more than escalate. This topic shows how to collaborate across teams that do not share your goals, and how to tell that story so the interviewer sees the influence and not just the outcome.

![Map of this topic. At the top is Cross-Team Collaboration. Below it are six parts: what it means, getting results without authority. Why it is harder, different goals and different bosses. Two answers compared, escalated versus influenced. The playbook, covering goals, the ask, the plan and credit. When to escalate, together and with options. And Aditi's AutoPay launch, what changed.](../images/cross-team-collaboration/1796017219276-966148968.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cross-Team Collaboration Means

> 💡 **In one line**
> 
> Cross-team collaboration is getting work delivered with teams you do not control, whose priorities differ from yours, by finding shared goals and making it easy for them to help instead of relying on authority.

Inside your own team, you share a manager, a sprint and a goal. Across teams, none of that is true. The other team is not being difficult when it says no. It is doing exactly what its own manager asked. Your job is to find where your need and its goals overlap.

This is why interviewers love the question. As engineers become more senior, more of their work depends on other teams. Many interviewers describe the skill as **influence without authority**, and it shows up in senior level rubrics at most large product companies. Amazon's public Leadership Principles include **Earn Trust** and **Have Backbone; Disagree and Commit**, both of which come up in these stories.

> Escalation gets you a decision. Influence gets you a partner who still wants to work with you next quarter.

---

## 2. Why It Is Harder Than Working in Your Own Team

|  | Inside your team | Across teams |
|---|---|---|
| Manager | Shared, can settle disputes | Different, each defends their own plan |
| Goals | Same sprint goal | Different targets and metrics |
| Trust | Built every day | Often starts from zero |
| Context | Everyone knows the codebase | They do not know your system or your deadline |
| Cost of a no | A quick talk in standup | Weeks of delay if handled badly |

Each row is a reason why the tools you use inside your team, like pinging someone or adding a ticket to the sprint, do not work across teams. You need a different approach.

---

## 3. Questions That Test This Skill

| Question you hear | What they really want |
|---|---|
| "Tell me about a time you needed something from a team with different priorities." | How you influence without authority |
| "Describe a project that depended on several teams." | Planning, communication and follow through |
| "Tell me about a time another team blocked you." | Whether you blame or solve |
| "Have you ever had to say no to another team's request?" | Respect for their needs while protecting your own |
| "When did you last escalate something, and how?" | Judgement on when and how to escalate |

---

## 4. The Same Question, Two Answers

The question Aditi got: *"Tell me about a time you needed something from a team with different priorities."*

#### Aditi's first answer

> We were launching UPI AutoPay and the mobile team kept saying they had no bandwidth. They were not cooperating at all. After two weeks I escalated to my director, the director spoke to their director and then it got prioritised. We launched on time.

The interviewer hears one move: escalation. Worse, the other team is described as "not cooperating", which sounds like blame. There is nothing about what the mobile team cared about, what Aditi offered or how the teams worked together once things moved.

#### Aditi's rebuilt answer

> In early 2024 I led the backend for UPI AutoPay on monthly premiums, which needed the mobile, risk and partner teams. The mobile team was mid redesign and said no. Before pushing, I asked their lead what they were measured on. It was app rating and support complaints. I pulled our data: payment failure screens were behind about 30 percent of our one star reviews. So I framed AutoPay as a fix for their rating, and offered to build the API, a mock server and half of the mandate screen myself in a shared pull request. They agreed to one sprint. For the risk team, I proposed a ₹15,000 mandate limit and a weekly fraud report, which answered their worry. I kept one shared plan with owners and dates and a 15 minute sync every Thursday. The only escalation was a joint one, with the mobile lead and me together, to get the bank slot moved up. We launched in seven weeks. In two months, 41 percent of renewals moved to AutoPay and failed renewals fell from 22 to 9 percent. In the launch note, I listed every team and what they built.

Same project and same deadline. The rebuilt answer shows Aditi learning each team's goals, framing the ask around them, doing extra work to lower the cost of saying yes and escalating only once, together, with a clear option.

> 💡 **Why the rebuilt answer wins**
> 
> It proves influence without authority. The mobile team said yes because the ask helped their own metric and cost them less, not because a director told them to. An interviewer can imagine Aditi joining any org and getting cross-team work moving without burning bridges.

---

## 5. The Cross-Team Playbook

Most strong cross-team stories follow the same six moves. You do not need all six in every answer, but the more you can show, the stronger the story.

![The cross-team playbook in two rows. First row: map the teams, who you need and why. Learn their goals, what they are measured on. Frame the ask in their terms, highlighted in yellow. Second row: make it easy by doing part of the work. One shared plan with owners and dates. And finally, in black, deliver and give credit by naming every team.](../images/cross-team-collaboration/1796017219892-967018723.png)

*Learning what the other team is measured on is the step most engineers skip, and the one that changes the answer from no to yes.*

1. **Map the teams.** List every team you depend on and exactly what you need from each.
2. **Learn their goals.** Ask their lead what they are measured on this quarter.
3. **Frame the ask in their terms.** Show how your work helps their metric, with data.
4. **Make it easy.** Offer to write the design, the mock, the tests or even part of their code.
5. **Keep one shared plan.** One page, owners, dates and a short weekly sync.
6. **Deliver and give credit.** Name every team in the launch note and the demo.

---

## 6. Speak to Each Team's Incentives

The same project can be pitched in different ways. Here is how Aditi framed AutoPay for each team.

| Team | What they were measured on | How Aditi framed the ask | What Aditi offered |
|---|---|---|---|
| Mobile app | App rating and support complaints | Fewer payment failure screens, fewer one star reviews | API, mock server, half the screen |
| Risk | Fraud loss | Capped mandates with full visibility | ₹15,000 limit, weekly fraud report |
| Partner integration | Partner launches per quarter | A ready integration that counts as a launch | Test cases and sandbox results |
| Support | Ticket volume | Fewer renewal failure tickets | A one page FAQ before launch |

> **Note**
> 
> If you cannot fill the second column for a team in your story, you probably did not understand their side. Interviewers often ask exactly this: "Why were they saying no?"

---

## 7. When and How to Escalate

Escalation is not bad. Some conflicts can only be settled by leaders who own both roadmaps. What interviewers watch is whether you escalated as a first move or a last one, and whether you did it alone or together.

![Decision flow when another team blocks you. Start: blocked by another team. Grey decision: have you talked to their lead with data? If no, talk first about their goals and your ask, then move on. Next grey decision: is this a priority clash that only leaders can settle? If no, shrink the ask or offer to build it yourself. If yes, escalate together, with both leads and clear options, highlighted in yellow. Both paths end in black: a decision is made and everyone commits.](../images/cross-team-collaboration/1796017220516-311767972.png)

*Escalate after talking, and escalate together with the other team, bringing options rather than complaints.*

A good joint escalation sounds like this: "We both agree AutoPay matters. We have two options, delay the redesign by one sprint or delay AutoPay past renewal season. Here is the cost of each. Can you decide?" Once the decision is made, both teams commit, even the one that lost.

---

## 8. Follow Ups You Should Expect

| Follow up | What they are checking | A strong reply includes |
|---|---|---|
| "Why was the other team saying no?" | Empathy for their side | Their real goal and constraint |
| "What did you give up or offer?" | Whether you made it easy | Specific work you took on |
| "Did you escalate? How?" | Judgement | When, with whom and what options |
| "How did you keep everyone aligned?" | Execution | One shared plan and a regular sync |
| "How is your relationship with that team now?" | Long term trust | A later example of working together again |

---

## 9. Do vs Avoid

**✅ Pros**

- Do: describe the other team's goals and constraints fairly.
- Do: show what you offered to lower their cost of saying yes.
- Do: escalate together, with options, after talking directly.
- Do: end with credit for every team and the relationship afterwards.

**❌ Cons**

- Avoid: calling another team uncooperative or lazy.
- Avoid: stories where your only move was to escalate.
- Avoid: going over someone's head without telling them first.
- Avoid: claiming the launch as only your team's win.

---

## 10. What Aditi Changed

After the rejection, Aditi went back through the AutoPay project and found that the real story had been there all along.

1. **Listed every team** the project touched and what Aditi had needed from each.
2. **Filled the incentives table** for each team, checking old meeting notes to confirm what they were measured on.
3. **Removed the word "uncooperative"** and replaced it with the mobile team's real constraint, a redesign deadline.
4. **Moved escalation to the end** of the story and described it as a joint step with clear options.
5. **Added the relationship payoff:** the mobile team later asked Aditi to review their payment screens.

Six months later Aditi interviewed for a senior role at a fintech company in Bengaluru. The bar was clearly higher, and two of the four behavioral questions were about other teams. Aditi told the AutoPay story and a smaller one about saying no to a data team's request with an alternative. The offer came through, and the feedback said *"strong influence across teams, escalates with judgement"*.

---

## 11. Try This Today

This takes about 20 minutes.

- **Pick one project:** that needed at least one team outside your own.
- **Fill the incentives table:** team, what they were measured on, how you framed the ask, what you offered.
- **Find your escalation moment:** if there was one, rewrite it as a joint step with options.
- **Add the result:** a number for the project and one line about the relationship afterwards.
- **Practise one follow up out loud:** "Why was the other team saying no?"

---

## 12. Key Takeaways

- Cross-team work means getting results from teams you do not control, with different goals.
- Learn what the other team is measured on and frame your ask in those terms.
- Make saying yes cheap by offering to do part of the work.
- Escalate late, together and with clear options, never as your only move.
- Give every team credit and show the relationship stayed strong afterwards.
- Next up is **Helping Team Members**, which covers mentoring and unblocking teammates in a way interviewers can see and trust.

