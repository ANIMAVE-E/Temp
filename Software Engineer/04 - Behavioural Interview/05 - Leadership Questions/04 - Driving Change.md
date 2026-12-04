# Driving Change

*Behavioural Interview › Leadership Questions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/driving-change

Varun had six years of experience at a logistics SaaS company in Chennai with about 40 engineers and 1,800 business customers. Releases happened once a month, on a Saturday night. The release call ran for about five hours, the last quarter had seen three rollbacks, and every release produced around 14 hotfix tickets in the following week. Everyone hated it. Nobody wanted to change it, because the monthly release was the only thing the QA team trusted.

Varun proposed smaller weekly releases behind feature flags, with automated checks in the pipeline. The QA lead, Meena, said it would flood the team with untested code. Two senior engineers said it was extra work for no clear gain. Instead of arguing, Varun asked to try it on one service, invoicing, for six weeks. Six releases went out, each took about 25 minutes, and none needed a rollback.

In an interview at a product company in Bengaluru, Varun was asked: *"Tell me about a time you drove a change that people resisted."* Varun said, "I introduced CI/CD in my company. People were hesitant at first but then they saw the value." The interviewer moved on quickly. This topic explains why that answer wasted a great story, and how to tell a change story that holds up.

![Map of this topic. At the top is the black header node, driving change. Below it, inside a dashed box, are six parts. What it means, changing how a team works. Why people resist, which is about risk, effort or trust. The change path, from pain to pilot to rollout. Two answers, a claim versus evidence. When change should lose, disagree and commit. And Varun's next interview, what changed.](../images/driving-change/1796017226297-670078741.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Driving Change Means

> 💡 **In one line**
> 
> Driving change means getting a group of people to stop doing something the old way and start doing it a better way, and making the new way stick after you stop pushing.

Change stories are different from normal project stories. In a project, people agree on the goal and you deliver it. In a change, some people actively prefer the current way, often for good reasons. The story is about how you moved them, not just what you built.

Technical changes count, such as a new framework, a migration or a testing approach. Process changes count too, such as a code review rule, an on call rotation or a release cadence. Even a small change, like getting a team to write design docs before big pull requests, is a valid story if people pushed back.

---

## 2. Why Interviewers Ask About It

Companies change constantly. New tools, new architectures, new ways of working. They want engineers who can spot what should change and move people towards it without breaking the team.

| Question you may hear | What it is really checking |
|---|---|
| "Tell me about a time you drove a change that people resisted." | How you handle disagreement while still moving forward |
| "Describe a process you improved on your team." | Whether you notice waste and act on it |
| "Tell me about a time you introduced a new technology." | Judgement about when new is actually better |
| "Have you ever pushed for something that did not get adopted?" | Honesty and how you handle losing |
| "How do you convince a sceptical senior engineer?" | Respect, evidence and patience |

Amazon's Leadership Principles include **Invent and Simplify**, which covers finding simpler ways of working, and **Have Backbone; Disagree and Commit**, which covers challenging decisions respectfully and then fully committing once a decision is made. A change story often shows both.

---

## 3. Why People Resist

Resistance is rarely stubbornness. Most objections fall into three groups, and each needs a different response. Naming the type in your answer shows the interviewer that you understood people, not just the technology.

| Type | What it sounds like | What usually helps |
|---|---|---|
| Risk | "This will break production." "Quality will drop." | A small pilot with a clear rollback plan and success numbers |
| Effort | "We do not have time for this." "Who will migrate everything?" | Doing the first part yourself, removing work instead of adding it |
| Trust | "This was decided without us." "We tried this before." | Bringing critics into the design and using their ideas |

In Varun's case, Meena's objection was about risk. The two seniors were worried about effort. The support team, who had not been asked at all, had a trust problem. One plan could not answer all three.

---

## 4. The Change Path

Strong change stories follow a clear sequence. You do not have to follow it perfectly, but if your story skips a step, the interviewer will probably ask about it.

![The change path in two rows. First row from left to right: feel the pain, what hurts today. Measure it, in hours, rollbacks and tickets. Write the proposal, one page that invites critics, highlighted in yellow. Second row from left to right: run a small pilot on one service with a clear exit, highlighted in yellow. Win early adopters and let results speak. And finally, in black, roll out and measure, comparing before and after.](../images/driving-change/1796017226922-615271180.png)

*A change moves from measured pain to a written proposal, then a small pilot, early adopters and a measured rollout.*

Here is how Varun's release change maps onto it:

1. **Feel the pain.** Five hour Saturday release calls and a tired team.
2. **Measure it.** Varun went through three months of release notes: three rollbacks and about 14 hotfix tickets per release.
3. **Write the proposal.** One page, shared with Meena and the two seniors first, with a section titled "What could go wrong".
4. **Run a small pilot.** Only the invoicing service, for six weeks, with a promise to return to monthly releases if quality dropped.
5. **Win early adopters.** After the pilot, the payments team lead asked to join, and that request did more than any slide.
6. **Roll out and measure.** Nine of twelve services moved over one quarter. Release related tickets fell from about 14 to 3 a month.

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you drove a change that people resisted."*

#### Varun's first answer

> I introduced CI/CD in my company. Earlier the release process was very manual and painful. People were hesitant at first because it was new, but I explained the benefits and once they saw the value everyone adopted it. Now releases are much faster.

This answer claims a big change but shows none of it. "People were hesitant" hides the most interesting part. Who resisted? Why? What did Varun do about it? "Much faster" has no number. It also sounds like Varun changed the whole company alone, which an experienced interviewer will doubt.

#### The answer Varun gave in the next loop

> At my company we released once a month on Saturday nights. The release call took about five hours, and the last quarter had three rollbacks and around 14 hotfix tickets after each release. I proposed weekly releases behind feature flags. Our QA lead was worried untested code would reach customers, and two senior engineers felt the migration effort was too high. Both were fair. So I asked for a six week pilot on just the invoicing service, wrote the flag setup and pipeline checks myself, and agreed that QA could stop the pilot if escaped bugs went up. We did six releases of about 25 minutes each with no rollback. The QA lead then helped design the test gates for the wider rollout. Over the next quarter nine of our twelve services moved, and release related tickets dropped from about 14 to 3 a month. Three services stayed monthly because their owners had good reasons, and I think that was the right call.

The strong answer names the real objections and treats them as fair. It shows the pilot as the answer to risk, Varun doing the setup as the answer to effort, and the QA lead helping design the rollout as the answer to trust. It ends with numbers and an honest partial result.

> 💡 **Why the honest partial result helps**
> 
> Saying that three services stayed on monthly releases makes the whole story more believable. Real change rarely reaches 100 percent. It also shows Varun respected other owners' judgement instead of forcing a single answer everywhere.

---

## 6. Match Your Response to the Objection

The biggest mistake in change stories is using one response, usually more explaining, for every kind of resistance. The flow below shows the better approach.

![Decision flow for handling resistance. At the top, in black, a decision: what is the objection really about? Three branches. Risk leads to a pilot with a rollback plan. Effort leads to doing the first part yourself. Trust leads to bringing them into the design. All three lead to a yellow node: agreement, or disagree and commit. Finally, in black, measure and share the honest result.](../images/driving-change/1796017227610-402422704.png)

*Diagnose the type of objection first, then pick the response that fits it.*

Notice where every branch ends. Sometimes you reach agreement. Sometimes the decision goes against you and you commit to it anyway. Both are fine endings for an interview story, as long as you measured what happened and shared it honestly.

> **Note**
> 
> "I explained the benefits again" is not a response to resistance. If people did not agree the first time, a second explanation of the same thing rarely helps. Interviewers notice when that is the only move in your story.

---

## 7. When the Change Should Lose

Not every change you push should win. Strong candidates have at least one story where they proposed something, listened, and then backed off or changed course. This answers the common follow up "Have you ever pushed for something that did not get adopted?"

Good reasons to drop or shrink a change include: the pilot data did not support it, the cost was higher than you estimated, the team had a bigger priority that quarter, or someone with more context showed you a risk you had missed. Saying "I was wrong about the timing, and here is what I learned" is a strong signal, not a weak one.

This is exactly what disagree and commit means in practice. You argue your case with evidence, the decision is made, and then you support it fully instead of quietly resisting it. If you ever said "I told you so" after a decision went against you, do not use that story.

---

## 8. Follow Ups You Should Expect

| Follow up | What a strong reply includes |
|---|---|
| "Who was the strongest critic, and why?" | Their real concern in fair words, not a caricature |
| "What would have made you stop?" | A clear exit condition you agreed before the pilot |
| "How did you make sure the change stuck?" | Docs, automation, owners, or a metric someone still watches |
| "What did it cost you or the team?" | Honest effort numbers, such as weeks of your time |
| "Would you do it the same way again?" | One thing you would change, for example involving a group earlier |

Varun's honest answer to the last one was that the support team should have been in the proposal from day one. They had to handle customer questions about features appearing mid month, and nobody had warned them.

---

## 9. Do vs Avoid

**✅ Pros**

- Do: measure the pain before proposing the fix.
- Do: name the people who resisted and treat their concerns as fair.
- Do: use a small pilot with an exit condition agreed in advance.
- Do: show how critics shaped the final plan.
- Do: share honest results, including what did not change.

**❌ Cons**

- Avoid: "people were hesitant but then saw the value" with no detail.
- Avoid: presenting critics as old fashioned or lazy.
- Avoid: big bang rollouts with no way back.
- Avoid: claiming you changed the whole company alone.
- Avoid: stories where you won but the team was unhappy for months.

---

## 10. What Varun Changed

After the first interview, Varun rebuilt the story around three missing pieces.

- **The critics came back in:** Varun named the QA lead's quality worry and the seniors' effort worry, and explained the specific answer to each.
- **The numbers got real:** Five hours to 25 minutes per release, three rollbacks to zero in the pilot, 14 tickets to 3 a month.
- **The ending got honest:** Nine of twelve services, not "everyone adopted it", plus the support team lesson.

At the next loop, a large e-commerce company in Bengaluru, the hiring manager asked about driving change and then pushed with "what would have made you stop?" Varun described the agreement that QA could stop the pilot if escaped bugs rose. The interviewer smiled and asked one more question about the feature flag cleanup. The offer came for a senior backend role, and the recruiter shared that the feedback called the change story "mature and well measured".

---

## 11. Try This Today

Build one change story in about 20 minutes.

- **Pick the change:** a tool, process or practice you pushed for, big or small.
- **Write the before number:** hours, incidents, tickets, build time or anything else that showed the pain.
- **List the critics:** for each one, write whether the worry was risk, effort or trust.
- **Write your move for each:** pilot, doing the work yourself, or bringing them into the design.
- **Write the honest after:** what changed, what did not, and what you would do differently.

If your story has no critics at all, it is a project story, not a change story. Keep it for a different question.

---

## 12. Key Takeaways

- Driving change means moving people from an old way of working to a better one, and making it stick.
- Resistance is usually about risk, effort or trust, and each needs a different response.
- Measure the pain first, then use a small pilot with an agreed exit condition.
- Show how critics shaped the plan, and share honest results, including partial ones.
- Keep one story where the change lost and you disagreed and committed.
- Next up is **Ownership Examples**, which shows how to tell stories where you took full responsibility for an outcome.

