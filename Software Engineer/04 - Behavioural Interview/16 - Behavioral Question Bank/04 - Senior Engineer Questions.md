# Senior Engineer Questions

*Behavioural Interview › Behavioral Question Bank*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/senior-engineer-questions

Kiran had seven years of experience at a logistics SaaS company in Hyderabad, working on a platform that tracked about 40,000 shipments a day. Kiran applied for a Senior Software Engineer role at a fintech product company in Bengaluru, cleared both coding rounds and did well in system design. The behavioral round opened with a question that sounded easy: *"Tell me about a time you shaped the technical direction of your team."*

Kiran told the best story available, the one about rewriting the shipment tracking service in three weeks of late nights and cutting p95 latency from 900 ms to 180 ms. Every follow up got an honest answer. A week later the recruiter called with an offer, but one level lower than the role Kiran had applied for, and about ₹9 lakh a year below the senior band. The feedback line was short: *"Excellent executor. Stories were about individual delivery, not about leading others."*

Kiran had done senior work. The stories just did not show it. This topic covers the questions companies use to check senior scope, what the interviewer is really scoring, and how Kiran told the same three years of work very differently five months later.

![Map of this topic. At the top is a black header node, Senior Engineer Questions. Below it, inside a dashed box, are six parts: what senior scope means, beyond your own tickets. Five question families, what you will hear. Technical leadership, designs others adopt. Influence questions, changing minds you do not manage. Mentoring and the bar, growing other engineers. And Kiran's second loop, from down level to offer.](../images/senior-engineer-questions/1796017395736-462655838.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Senior Engineer Questions Are

> 💡 **In one line**
> 
> Senior engineer questions are behavioral questions designed to check whether your impact reaches beyond your own code: whether you lead technical decisions, influence people you do not manage and make the engineers around you better.

The words in these questions are often the same as in any behavioral round. "Tell me about a time you disagreed." "Tell me about a project you led." What changes is the bar. A mid level engineer can answer with a great feature they built. A senior engineer is expected to answer with a decision that changed how a team or a system works, and with the people who had to be convinced along the way.

This matters because levelling happens in this round. Many product companies decide your level after the loop, not before it. Strong coding with mid level stories often ends exactly the way it did for Kiran: an offer, but one rung down.

---

## 2. How Senior Scope Differs From Mid Level

The easiest way to see the bar is to put two answers to the same question side by side. Here is how interviewers tend to hear the difference.

| Dimension | Mid level answer sounds like | Senior answer sounds like |
|---|---|---|
| Scope | My feature, my module | A system or process several people depend on |
| Decisions | I implemented the agreed design | I wrote the design and got it agreed |
| People | I helped a teammate debug | I grew two engineers who now own the area |
| Time horizon | This sprint, this release | This quarter and the next year |
| Conflict | I disagreed in a code review | I aligned three teams with different goals |
| Result | The feature shipped on time | A metric moved and the approach spread |

The common thread is **leverage**: work that would not have happened without you, and that keeps paying off after you stop touching it.

> 💡 **The multiplier test**
> 
> For any senior story, ask two questions. Would this result have happened without me? Would it have happened if I had simply worked harder alone? If the answers are no and no, the story shows senior scope. If hard work alone explains it, it is a strong mid level story.

---

## 3. The Five Question Families

Senior behavioral questions fall into a few clear groups. Knowing the group tells you which story to reach for.

| Family | Typical question | Signal they want |
|---|---|---|
| Technical leadership | Tell me about a design you drove that others had to adopt. | Clear decisions, trade offs written down, buy in earned |
| Influence without authority | Tell me about a time you changed a decision you did not own. | Persuasion with data, not escalation |
| Mentoring and raising the bar | How have you made the engineers around you better? | Named people who grew, lasting standards |
| Ambiguity and scoping | Tell me about a vague problem you turned into a plan. | Framing, milestones, saying what not to do |
| Trade offs and tech debt | Tell me about a time you pushed back on a deadline or a shortcut. | Business sense, balanced judgement |

Company values map onto these families too. Amazon's Leadership Principles include **Think Big**, **Have Backbone; Disagree and Commit** and **Hire and Develop the Best**, and senior loops at Amazon lean on exactly these. Google lists leadership as one of the qualities its interviewers assess, and describes it as stepping up when needed even without a formal title. The labels differ, but the five families above cover most of what you will be asked.

---

## 4. Technical Leadership Questions

This is the exact question Kiran was asked in the first loop: *"Tell me about a time you shaped the technical direction of your team."*

#### Kiran's first answer

> Our tracking service was very slow during peak hours, so I took it up and rewrote it. I worked late for about three weeks, moved the heavy queries to a cache and cleaned up the old code. Latency came down from 900 ms to 180 ms. My manager was very happy and the team appreciated the effort.

For a mid level role this is a good answer. It has numbers and real ownership. But the question asked about *direction*, and the answer is only about Kiran's own keyboard. Nobody else changed anything. There is no decision that others had to accept, no disagreement and nothing that lasted beyond the code.

#### Kiran's answer five months later

> Last year our tracking service was timing out at peak, with p95 around 900 ms, and three teams were calling it directly. I wrote a six page design doc proposing that they move to a shipment events stream instead of polling us. The operations team lead pushed back because their dashboards depended on the old API. I sat with them for two sessions and built a small adapter so their dashboards kept working during the move. Then I agreed a four week migration plan with each team, took the riskiest migration myself and paired two junior engineers on the other two. By the end of the quarter p95 was 180 ms, tickets about late tracking dropped from about 60 a week to 8, and the two juniors now own the stream. New services on our team use the same pattern by default.

Same project, same latency numbers. The second answer adds a written proposal, a named objection, a compromise that removed the objection, a plan across teams and two engineers who grew. That is what turns an executor story into a leadership story.

---

## 5. Influence Questions

Influence questions check whether you can change outcomes you do not control. Typical versions:

- "Tell me about a time you convinced another team to change their roadmap."
- "Describe a decision by your manager or a senior leader that you disagreed with. What did you do?"
- "Tell me about a time you had to get buy in from people who were not obliged to help you."

Interviewers listen for the method. Escalating to your manager on day one scores low. Strong answers show you understood the other side's goal, brought evidence, offered something that made their life easier, and accepted the final call even when it went against you.

| Weak influence move | Strong influence move |
|---|---|
| Raised it with my manager to force a decision | Met the other team lead first to learn their constraint |
| Argued from opinion and experience | Ran a two day spike and shared the numbers |
| Asked them to do extra work for us | Built the adapter so the change cost them little |
| Kept arguing after the decision | Disagreed in writing, then committed fully |

> **Note**
> 
> A story where you lost the argument can still be a strong senior story. If you disagreed with data, the decision went the other way and you then helped it succeed, that is the Disagree and Commit pattern interviewers look for.

---

## 6. Mentoring and Raising the Bar

At senior level, "I helped my teammates" is not enough. Interviewers want to know whose growth you can point to and what standard you left behind.

- **Name the person:** "Sneha, a fresher who joined in June" is better than "some juniors".
- **Say what you did:** weekly design reviews, pairing on the first on call shift, letting them lead a migration.
- **Show the change:** they now own a service, review others' code or were promoted.
- **Show the standard:** a review checklist, an on call runbook or a design doc template others still use.

Kiran's strongest mentoring story came from the same project: the two juniors on the events stream. One of them presented the migration at the company's internal tech talk two months later. That single detail tells the interviewer more than any claim about being a good mentor.

---

## 7. How the Interviewer Levels Your Answer

You will not see a scoring sheet, but the reasoning behind a senior decision is fairly consistent. It follows three checks.

![Decision flow for levelling one answer. A black node, your story to one senior question, leads to three grey checks in order. Scope: was it bigger than your own work? Influence: did others change course? Durability: is it still in use months later? If all three are yes, the result is the yellow node, senior signal, scope, influence and lasting change. If any check is no, the result is the white node, mid level signal, solid individual delivery.](../images/senior-engineer-questions/1796017396483-68529364.png)

*A story has to pass all three checks to read as senior. Failing any one of them pulls the signal down.*

Kiran's first answer passed none of the three clearly. The rewrite was Kiran's own work, nobody else changed course, and the story ended when the code shipped. The second version passed all three: three teams, two objections handled and a pattern still in use.

---

## 8. The Follow Ups Senior Interviewers Use

Senior follow ups go deeper and stay longer on one story. Expect the interviewer to spend 15 minutes on a single project.

![A ladder of follow ups in two rows. First row: opening story of about three minutes, then what did you decide, your call and not the team's, then who pushed back, with names and reasons. Second row: how did you win them over, with data, pilots or compromise, then the yellow node, six months later, what still runs, and finally the black node, senior level confirmed in the written feedback.](../images/senior-engineer-questions/1796017397155-808366019.png)

*Senior follow ups climb from your decision, to the people involved, to what lasted.*

| Follow up | What they are really checking |
|---|---|
| "Which part of the design was your call?" | Whether you led or carried out someone else's plan |
| "Who disagreed, and why?" | Whether real people and real tension existed |
| "What did you give up to get agreement?" | Whether you can compromise without losing the goal |
| "What happened after you moved on?" | Whether the change was durable |
| "What would a staff engineer have done differently?" | Self awareness about the next level |

---

## 9. Do vs Avoid

**✅ Pros**

- Do describe decisions you made and the alternatives you rejected.
- Do name the people you influenced and what they cared about.
- Do give credit to the team while being exact about your part.
- Do end with what lasted: a pattern, a standard or a person who grew.

**❌ Cons**

- Avoid hero stories where you fixed everything alone over weekends.
- Avoid saying we for every action so your role disappears.
- Avoid escalation as your main way of winning disagreements.
- Avoid ending the story at the release date with nothing after it.

---

## 10. What Kiran Changed

Kiran did not need new projects. Kiran needed to retell old ones from the senior angle. Over four weekends Kiran did the following.

1. **Listed every project from the last three years** and marked the ones where other people or teams had to change something. Six of eleven made the cut.
2. **Found the decision in each one.** For every story Kiran wrote one line starting with "I proposed" or "I decided", plus the option that was rejected.
3. **Added the people.** Who pushed back, what they cared about and what Kiran did to bring them along.
4. **Added the after.** Kiran checked old dashboards and Slack threads to see what was still running six months later.
5. **Practised the 15 minute deep dive** with a former colleague who played the interviewer and kept asking "which part was your call?".

Five months after the first loop Kiran interviewed for a senior role at a different product company in Bengaluru. The behavioral round covered a design Kiran drove, a disagreement with a product manager and mentoring. Kiran used the events stream, a story about pushing back on a launch date with load test data, and the two juniors. The offer came at the senior level, and the feedback read: *"Clear technical leadership with influence across teams."*

---

## 11. Try This Today

Take 20 minutes and run your strongest project through the senior lens.

- **Pick one project:** the one you are proudest of from the last two years.
- **Write the decision line:** "I proposed ___ instead of ___ because ___."
- **Name two people:** one who disagreed and one who grew because of the work.
- **Find the after:** one thing that is still running or still used six months later, with a number.
- **Apply the multiplier test:** would it have happened without you, or with only harder solo work?

If you cannot fill the second and third lines, the story is a mid level story. Keep it for execution questions and look for another one for leadership questions.

---

## 12. Key Takeaways

- Senior questions check whether your impact reaches beyond your own code.
- Levelling often happens in the behavioral round, so mid level stories can cost you a full level.
- Prepare for five families: technical leadership, influence, mentoring, ambiguity and trade offs.
- A senior story needs a decision, the people you brought along and a change that lasted.
- Expect one story to be probed for 15 minutes, right down to which part was your call.
- Next up is **Staff Engineer Questions**, which raises the bar again to impact across teams and organisations and to long term technical vision.

