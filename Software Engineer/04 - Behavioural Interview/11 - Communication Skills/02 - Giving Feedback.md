# Giving Feedback

*Behavioural Interview › Communication Skills*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/giving-feedback

Rajat had five years of experience and had recently become the tech lead of a four person payments team at a food delivery company in Gurugram. One engineer on the team, Arjun, was fast and clever but kept merging pull requests without tests. In six weeks the team had three rollbacks, one of which left about 8,000 orders showing the wrong refund amount for 40 minutes on a Saturday night.

On the Monday after that incident, Rajat said it in the team standup, in front of everyone: *"We need to stop merging untested code. Arjun, this is the third time."* Arjun said nothing. For the next two weeks Arjun stopped speaking in design reviews and started sending updates only on chat. A month later Arjun asked the engineering manager about moving to another team.

Rajat had been right about the problem and completely wrong about the delivery. This topic is about the gap between those two things: how to tell a peer or a report something hard so the behavior changes and the relationship survives, and how to turn that skill into a strong interview answer.

![Map of this topic. At the top is the black header Giving Feedback, pointing to a dashed box with six parts. What it means, a hard truth with trust intact. The SBI model, situation, behavior and impact. Why they ask, courage plus care. Peer, report or senior, the same idea with a different tone. Two answers, weak versus strong. And Rajat's second try, what changed.](../images/giving-feedback/1796016996298-678376274.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Giving Feedback Really Means

> 💡 **In one line**
> 
> Giving feedback well means telling someone a specific, uncomfortable truth about their work, in a way that makes them want to change rather than defend themselves.

Two things have to happen at the same time. The message must be clear enough that the person cannot miss it. And the person must leave the conversation still trusting you. Most engineers can manage one of these. They are either so blunt that the other person shuts down, like Rajat in the standup, or so soft that the other person never realises there was a problem.

Interviewers know this. When they ask about feedback, they are not asking whether you have opinions. Everyone has opinions. They are asking whether you can move another person without damaging the team.

---

## 2. Why Interviewers Ask About It

Feedback questions show up in almost every behavioral loop, and in nearly every manager and senior engineer loop. Here are the common versions and what each one is quietly testing.

| Question you will hear | What they are really checking |
|---|---|
| "Tell me about a time you gave difficult feedback to a peer." | Courage to speak up without formal authority |
| "Describe a time you had to tell a report they were underperforming." | Fairness, clarity and follow through as a lead |
| "Have you ever given feedback to your manager?" | Whether you can disagree upward with respect |
| "Tell me about feedback you gave that did not land well." | Self awareness and whether you adjusted |
| "How do you handle a teammate whose code quality is low?" | Standards plus empathy in daily work |

Some companies name this directly. Amazon's Leadership Principles include **Earn Trust**, which asks leaders to listen attentively, speak candidly and treat others respectfully, and **Insist on the Highest Standards**, which covers not letting defects slide. A feedback story is often how a candidate proves both at once. Netflix's public culture memo describes candid, frequent feedback as part of everyday work, so a feedback story there is close to a core value question.

---

## 3. The SBI Model: A Simple Shape for Hard Feedback

The most widely taught shape is **Situation, Behavior, Impact**, developed by the Center for Creative Leadership. It works because it replaces judgement about the person with facts about one moment.

- **Situation:** anchor it to a specific time and place. "In Thursday's release of the refund service..."
- **Behavior:** describe what you saw or heard, not what you think it means. "...the PR was merged with no unit tests and no reviewer sign off."
- **Impact:** say what it caused, ideally with a number. "...8,000 orders showed the wrong refund for 40 minutes and support got 300 tickets."

Then add two steps that the model leaves implicit but interviewers love to hear: ask for their side, and agree a next step together.

![The feedback conversation as a flow in two rows. Top row from left to right: prepare with facts, not feelings, then the situation, when and where, then the behavior, what you saw. Bottom row: the impact, what it caused, highlighted in yellow, then listen to their side first, and finally agree a next step and a check in date, shown in black as the outcome.](../images/giving-feedback/1796016997101-39214787.png)

*SBI gives you the middle of the conversation. Preparing before and listening after are what protect the trust.*

> **Note**
> 
> Compare "You are careless with releases" with "In Thursday's release the PR went in without tests, and 8,000 orders showed the wrong refund." The first is an attack on character. The second is a fact the person can act on.

---

## 4. Before the Conversation

Most feedback goes wrong before a single word is said. A few minutes of preparation decide how it lands.

| Check | Good practice | What goes wrong without it |
|---|---|---|
| Where | Private, a 1:1 or a quiet call | Public feedback feels like humiliation, as Rajat learned |
| When | Within a few days of the event | Old feedback sounds like a stored up grudge |
| Evidence | One or two concrete examples | "You always" invites an argument about the word always |
| Intent | You genuinely want them to succeed | If you are venting, they will feel it |
| Your own part | Ask what you could have done better | Pure blame makes them defend, not reflect |

The last row is the one strong candidates mention and weak ones skip. In Rajat's case, the team had no rule that PRs needed tests, and nobody had told Arjun the standard. Part of the problem was Rajat's.

---

## 5. Peer, Report or Senior

The SBI shape stays the same, but the power in the room changes the tone. Interviewers notice when you adjust for it.

| Who | Your leverage | How to frame it | Sample opening line |
|---|---|---|---|
| Peer | Only trust, no authority | As a shared problem you both own | "Can I share something I noticed in the last release? I might be missing context." |
| Report | Formal authority | Clear expectation, plus support to meet it | "I want to talk about the last three releases, because I want you to be set up to succeed here." |
| Manager or senior | Very little | As information that helps them, with permission | "Would it help if I shared how the planning meeting came across to the team?" |

With a peer, the biggest risk is sounding like you are acting as their manager. With a report, it is being vague because you want to be liked. With a senior, it is not saying anything at all.

---

## 6. The Same Question, Two Answers

This is the question Rajat was asked a year later, in the behavioral round at a large product company in Bengaluru: *"Tell me about a time you had to give critical feedback to someone on your team."*

#### A weak answer

> I believe feedback should be direct. Once a teammate was not writing tests, so I told them clearly that this is not acceptable in our team. I always give feedback honestly and people appreciate it. After that the quality improved.

There is no time, no number and no listening. "I told them clearly that this is not acceptable" sounds a lot like the standup moment. The interviewer will wonder how the other person felt, and the answer gives no reason to believe the relationship survived.

#### A strong answer

> Last year, soon after I became tech lead, our team had three rollbacks in six weeks, and the worst one showed 8,000 customers the wrong refund for 40 minutes. All three came from PRs that one engineer, Arjun, had merged without tests. My first attempt was bad: I called it out in standup, and Arjun went silent for two weeks. So I asked for a 1:1, apologised for doing it in public, and then walked through the Saturday incident with the actual numbers. I asked what was getting in the way. Arjun said our deadlines felt impossible with tests and nobody had told them tests were required. That was fair, so I wrote a testing rule into our PR template and pushed our next deadline by three days. We agreed Arjun would add tests to every refund PR and I would review the first five within a day. Over the next quarter we had zero rollbacks, and six months later Arjun was the one running our testing guild.

The strong answer has a time, real numbers, a mistake Rajat owns, the other person's side, a change Rajat made to the system, a clear agreement and a measurable result. It also shows that the relationship got better, not just the code.

> 💡 **Why the strong answer wins**
> 
> Interviewers score feedback stories on two axes: did the behavior change, and did trust survive. The weak answer claims the first and ignores the second. The strong answer proves both, and admitting the failed first attempt makes the whole story more believable, not less.

---

## 7. When the Other Person Reacts

A good feedback story does not end when you finish talking. The reaction is where the real skill shows, and interviewers often ask, "How did they take it?"

![Decision flow after giving feedback. You share the feedback in private, with one example. Then a grey decision: how do they react? If they agree, agree on one small and specific change. If they push back, listen and check the facts, since you may be missing context. If they go quiet, give them time and follow up in one to two days. All three paths lead to a yellow step: check in after two weeks and notice the progress. That leads to the black outcome: the behavior changes and trust stays.](../images/giving-feedback/1796016998812-236541343.png)

*Every reaction path ends in the same place: a follow up where you notice the change.*

Pushback is not failure. It is often the most useful part of the conversation, because it shows you the context you did not have. In Rajat's story, Arjun's pushback about impossible deadlines turned a blame conversation into a process fix.

| Follow up the interviewer asks | What a strong answer includes |
|---|---|
| "How did they react?" | An honest description, including any discomfort |
| "What did you do if they disagreed?" | You listened, checked facts and changed your view where they were right |
| "How did you know it worked?" | A number or observable change weeks later |
| "What is your relationship like now?" | Evidence of trust, such as them coming to you with problems |
| "What would you do differently?" | A real lesson, such as giving it sooner or in private |

---

## 8. Do vs Avoid

**✅ Pros**

- Do give feedback in private, within a few days of the event.
- Do describe one specific behavior and its measurable impact.
- Do ask for their side before deciding what happens next.
- Do own any part of the problem that was yours.
- Do follow up and notice when things improve.

**❌ Cons**

- Avoid calling someone out in standup or a group channel.
- Avoid words about character, like careless or lazy.
- Avoid the praise sandwich that hides the real message.
- Avoid stories where you were the hero and they were the villain.
- Avoid ending the story at "I told them" with no result.

---

## 9. What Rajat Changed

After the standup mistake, Rajat did four things over the next two weeks. These are the same four beats that later became the interview answer.

1. **Repaired first.** Rajat asked Arjun for a 1:1 and opened with an apology for the public callout before saying anything about tests.
2. **Used SBI with real numbers.** The Saturday release, the untested PR, 8,000 wrong refunds and 300 support tickets. No adjectives about Arjun.
3. **Listened and fixed the system.** Arjun's point about deadlines and an unwritten rule was valid, so Rajat added the rule to the PR template and moved one deadline.
4. **Followed up.** Rajat reviewed Arjun's next five PRs within a day each and, two weeks later, said in standup that refund releases had been clean. Praise went public, the criticism had stayed private.

The team went a full quarter without a rollback. Arjun stayed, and later volunteered to run the testing guild. When Rajat told this story in the Bengaluru interview, the interviewer asked four follow ups and every one had a real answer. The written feedback in the offer debrief mentioned "strong ownership, including of a personal mistake".

---

## 10. Try This Today

Build your own feedback story in about 20 minutes.

- **Pick a real moment:** a time you told a peer, report or senior something they did not want to hear.
- **Write it in SBI:** one sentence each for the situation, the behavior and the impact, with a number in the impact.
- **Add their side:** what did they say back, and what did you learn from it?
- **Add the result:** what changed in the next few weeks, and how is the relationship now?
- **Test it:** ask a friend to ask "How did they take it?" and "What would you do differently?"

If you have never given hard feedback, that itself is a signal worth fixing at work before your interviews. Pick one small thing this week and say it, kindly and in private.

---

## 11. Key Takeaways

- Good feedback changes the behavior and keeps the trust. Interviewers score both.
- Use Situation, Behavior, Impact, then listen and agree a next step with a check in date.
- Deliver criticism in private, soon after the event, with one concrete example and a number.
- Adjust the tone for a peer, a report or a senior, but keep the facts the same.
- A story that includes your own first mistake and how you repaired it is often the strongest one you have.
- Next up is **Receiving Feedback**, which flips the seat and shows how to answer when the hard truth is about you.

