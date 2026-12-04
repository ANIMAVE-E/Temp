# Mentoring Engineers

*Behavioural Interview › Managerial & Senior Engineer Questions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/mentoring-engineers

Dev had eight years of backend experience and was the senior engineer on the dispatch team of a logistics software company in Hyderabad. The dispatch service assigned about 40,000 delivery slots a day for grocery and pharmacy clients. Three of the six engineers on the team had less than two years of experience, and all of them came to Dev for everything. Dev reviewed about 70 percent of the team's pull requests, was the only person who deployed the service and got paged at night 11 times in one quarter.

At a senior engineer loop for a product company in Bengaluru, the hiring manager asked, *"How have you grown the engineers around you?"* Dev answered with confidence: "I review all their code and they come to me with any problem, day or night." The manager asked one follow up. *"What happens when you go on leave?"* Dev paused, then admitted that releases usually waited. The feedback a week later said: *"Strong individual contributor. Mentoring signal is at a mid level, not senior."*

That sentence hurt, because Dev genuinely cared about the juniors. This topic explains what interviewers mean by mentoring at a senior level, why being the person everyone depends on can count against you, and how Dev turned the same team into a much better story.

![Map of this topic. At the top is the black header node, mentoring engineers. Below it, inside a dashed box, are six parts in two rows. Top row: the senior lens, independence and not answers. What each level shows, senior and staff signals. When to step in, depending on whether failing is safe. Bottom row: two answers, helper versus multiplier. Proof of growth, numbers that show it. And Dev's second loop, what changed.](../images/mentoring-engineers/1796017303674-174785089.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Senior Lens on Mentoring

> 💡 **In one line**
> 
> Mentoring at a senior level means growing engineers until they can own real work without you, so the team gets stronger and less dependent on any one person, including you.

A junior engineer who helps a new joiner set up their laptop is being kind. A senior engineer is expected to do something bigger: take an engineer who needs review on every change and turn them into someone who designs, ships and supports a part of the system alone.

The test is not how much help you gave. The test is how little help they need now. Dev's first answer described a lot of help and zero independence, which is exactly why it scored at a mid level.

> If the team stops when you go on leave, you have built a dependency, not a team.

---

## 2. What Each Level Is Expected to Show

Interviewers calibrate mentoring stories against the level you are interviewing for. The same story can be strong for one level and thin for another.

| Level | Typical mentoring scope | What a strong story proves |
|---|---|---|
| Mid level (2 to 4 years) | Onboard one new joiner, answer doubts, pair on tickets | You are patient and explain things clearly |
| Senior (5 to 8 years) | Grow 2 or 3 engineers into owners of real components | People became independent because of what you did |
| Staff and above | Build systems that grow engineers across teams | Growth continues without you in the loop |

Some companies say this in public. Amazon's Leadership Principles include **Hire and Develop the Best**, which asks leaders to coach others and take developing people seriously. Many companies publish engineering career ladders, and a common pattern in them is that senior and staff roles are judged on how they lift the people around them, not only on their own output.

---

## 3. The Questions You Will Hear

The wording changes, but the senior versions of this question all probe the same thing: did people become more independent because of you?

- "How have you grown the engineers around you?"
- "Tell me about someone you helped grow into a bigger role."
- "How do you decide how much to help a junior who is stuck?"
- "Tell me about a time you delegated something you could have done faster yourself."
- "Have you mentored someone and it did not work out?"

Notice the fourth one. It is a trap for engineers like Dev. Saying you did it yourself because it was faster sounds efficient, but at senior level it tells the interviewer you trade the team's growth for your own speed.

---

## 4. Deciding When to Step In

The hardest part of mentoring is not teaching. It is holding back. Interviewers love the question "How do you decide how much to help?" because a real mentor has a clear way to decide.

![Decision flow for helping a stuck mentee. It starts with the black node, the mentee is stuck on a real task. A grey decision asks whether failing here is safe and cheap. If yes, the yellow node says ask, do not tell, with one guiding question. If no, the white node says pair on it now, where they drive and you steer. Both paths lead to a debrief afterwards that asks what they would repeat. The final black node says next time, less help and more scope.](../images/mentoring-engineers/1796017304266-845388762.png)

*The question is not whether to help, but how much the mistake would cost.*

A slow query in a staging environment is a safe failure, so a good mentor asks a question like "What does the query plan say?" and waits. A migration on the production orders table at 6 PM on a sale day is not safe, so the mentor pairs, but lets the mentee type and make the calls while watching closely.

| Situation | Cost of failure | Better move |
|---|---|---|
| Wrong index on a staging table | A slow test run | Ask one question and let them find it |
| Design doc with a weak section | A rewrite before review | Leave comments as questions, not fixes |
| First solo production deploy | Real user impact | Pair once, then let them lead the next one |
| Incident during a big sale | Lost orders and money | Take the lead, then debrief together |

---

## 5. The Same Question, Two Answers

Here is the exact question Dev was asked: *"How have you grown the engineers around you?"*

#### Dev's first answer

> I am very approachable. I review all the code from the juniors and they can come to me with any problem, even late at night. I also share good articles in our team channel and I always explain the reasoning in my review comments.

Every line is about Dev. There is no named engineer, no starting point, no change in anyone and no result. Worse, "they come to me with any problem" tells the interviewer the team cannot work without Dev.

#### The answer Dev gave six months later

> Last year two engineers on my team, Meera and Arjun, both had about a year of experience, and I was the bottleneck on our dispatch service. I set a goal with my manager: in six months either of them should be able to own a release and an on call week alone. I wrote a deploy runbook and a review checklist, then gave Meera the slot booking redesign. I did not write the design; I asked questions on it in two rounds. For deploys, I paired on the first two and let Arjun lead the third while I only watched. By the end, my share of reviews dropped from about 70 percent to 25, my night pages went from 11 a quarter to 2, Meera led the redesign that cut slot conflicts by 30 percent, and Arjun onboarded our next new joiner using the runbook.

The second answer names people, sets a measurable goal, shows deliberate holding back and ends with a team that runs without Dev. It also includes something an interviewer can probe: why the design was left to Meera, how the third deploy went, what the runbook covered.

> 💡 **Why the second answer wins**
> 
> It proves independence with numbers that only change if the mentoring worked: fewer reviews by Dev, fewer night pages, a redesign led by someone else and a mentee now teaching others. Help is easy to claim. A team that no longer needs you is evidence.

---

## 6. From Helping One Person to Growing a Team

At a senior level, interviewers want to see that your mentoring scaled. Answering every doubt personally does not scale. Writing it down, handing over ownership and letting mentees teach others does.

![Five steps of scaling mentoring, in two rows. Top row: one to one help, where you answer each doubt. Then write it down, as runbooks and a review guide. Then, in yellow, hand over ownership of the service, on call and reviews. Bottom row: mentees teach the next new joiner, and the final black node, the team runs without you and leave is a non event.](../images/mentoring-engineers/1796017304889-395663090.png)

*Senior mentoring moves from personal help to systems that keep growing people.*

Dev's runbook took one weekend to write. It saved far more than that, because every new question from a junior went into the document instead of into Dev's chat.

---

## 7. Follow Ups and Proof of Growth

Senior mentoring stories get tough follow ups because the interviewer wants to separate a real result from a nice feeling. Prepare evidence before the loop.

| Follow up | What they are checking | Evidence that answers it |
|---|---|---|
| "How did you know they had grown?" | Whether you measured anything | Review rounds, solo releases, on call weeks handled |
| "What did you stop doing?" | Whether you actually let go | Reviews or deploys you handed over |
| "What did they do that you would not have?" | Whether you allowed their own ideas | A design choice of theirs that worked |
| "What did your manager say?" | Whether others saw the change | Promotion, new ownership, peer feedback |
| "What would you do differently?" | Self awareness as a mentor | A habit you changed, such as stepping back sooner |

Good numbers for this topic are ones that only move if the other person changed. Your own hours spent mentoring is a weak number. Their review rounds falling from six to two is a strong one.

---

## 8. When Mentoring Did Not Work

A common senior follow up is "Tell me about a mentee who did not grow as you hoped." Do not dodge it. An honest story here shows maturity.

Dev had one: a junior named Kunal who stayed stuck for three months despite weekly sessions. Dev eventually asked Kunal directly what was hard, and learned that Kunal wanted to move to the data platform team and had lost interest in dispatch. Dev worked with the manager to support an internal transfer, and Kunal did well there. Dev's learning was simple and specific: ask about goals in the first week, not the twelfth.

---

## 9. Do vs Avoid

**✅ Pros**

- Do name the engineer, their starting point and the goal you set together.
- Do show what you stopped doing so they could take over.
- Do use numbers that only change if they grew, like solo releases or review rounds.
- Do share one mentee story that did not go to plan and what you learned.
- Do mention the system you left behind, like a runbook or review guide.

**❌ Cons**

- Avoid saying you are approachable and always available.
- Avoid stories where you fixed the problem for them every time.
- Avoid counting your own hours as the result.
- Avoid claiming every mentee became a star because of you.
- Avoid making the team sound like it depends on you.

---

## 10. What Dev Changed

Dev did not rehearse a better script first. Dev changed the work, and the story followed. Over six months Dev did five things.

1. **Set a written goal with the manager:** Meera or Arjun should own a release and an on call week alone within six months.
2. **Wrote the deploy runbook and a one page review checklist** so questions went to a document, not to Dev.
3. **Handed over real scope:** the slot booking redesign to Meera and the release process to Arjun.
4. **Answered with questions** on design docs and only paired when failure would hurt users.
5. **Tracked three numbers every month:** Dev's share of reviews, Dev's night pages and solo releases by the juniors.

At the next senior loop, with a fintech product company in Bengaluru, the same question came up in the hiring manager round. Dev told the Meera and Arjun story, handled four follow ups with the monthly numbers and shared the Kunal story when asked about a mentee who struggled. The offer came for a Senior Engineer role, and the feedback said *"clear evidence of multiplying the team"*. Dev also took a two week holiday before joining. The dispatch team shipped three releases while Dev was away.

---

## 11. Try This Today

Take 20 minutes and build one senior level mentoring story.

- **Pick one engineer:** someone you worked with for at least two months who is more independent now than when you started.
- **Write the before:** what they needed help with and how often, with a number if you can find one.
- **Write what you did and what you stopped doing:** the runbook, the handed over scope, the questions instead of answers.
- **Write the after:** what they now own alone and one number that proves it.
- **Test it:** answer "What happens when you go on leave?" out loud. If the answer is good, your story is ready.

---

## 12. Key Takeaways

- Senior mentoring is judged by how independent people became, not by how much help you gave.
- Being the person everyone depends on can lower your mentoring signal.
- Decide how much to help by asking how costly the mistake would be.
- Scale mentoring with runbooks, handed over ownership and mentees who teach others.
- Prove growth with numbers that only move if the other person changed.
- Next up is **Influencing Decisions**, which shows how to shape a technical direction across the organisation, not just your own team.

