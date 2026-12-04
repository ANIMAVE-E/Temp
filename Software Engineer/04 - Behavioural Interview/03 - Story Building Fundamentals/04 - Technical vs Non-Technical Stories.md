# Technical vs Non-Technical Stories

*Behavioural Interview › Story Building Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/technical-vs-non-technical-stories

Karan had six years at a logistics SaaS company in Gurugram and was interviewing for a senior backend role at a large product company. Karan's favourite story was the move from a homegrown job queue to Kafka, which cut delivery update lag from 12 minutes to under 30 seconds for 1,800 business customers. Karan knew every detail of it.

In the behavioral round the first question was, *"Tell me about a time you disagreed with a teammate."* Karan picked the Kafka story, because there had been a disagreement about it, and then spent four minutes on partitions, consumer groups and retention settings. The teammate appeared in exactly one sentence. The second question was, *"What is the most technically complex thing you have built?"* Karan, worried about repeating Kafka, talked about mentoring two juniors through an on call rotation. The interviewer looked confused both times.

The feedback said: *"Strong engineer, but answers did not address what was asked."* Karan had good stories. Karan just kept handing over the wrong kind. This topic is about telling the two kinds apart, reading which one a question wants, and reshaping one event to fit either.

![Map of this topic. A black header node reads Technical vs Non-Technical and points to six parts. Two kinds of story, a system problem or a people problem. Reading the question, signal words to listen for. Picking the right one, a quick decision flow. One event, two lenses, hybrid stories. Depth by level, how much tech to show. And Karan's fix, tagging every story.](../images/technical-vs-non-technical-stories/1796017081914-601278361.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Kinds of Story

> 💡 **In one line**
> 
> A technical story is one where the main obstacle was a system, a bug or a design choice; a non-technical story is one where the main obstacle was people, priorities or process, even if code was involved.

The test is simple: **what made the situation hard?** If the hard part was finding a memory leak, it is technical. If the hard part was convincing a product manager to delay a launch to fix that leak, it is non-technical, even though the leak is in the story.

|  | Technical story | Non-technical story |
|---|---|---|
| Main obstacle | Latency, bugs, scale, data, architecture | Disagreement, unclear ownership, deadlines, morale |
| The hero moment | A diagnosis, a design or a trade off | A conversation, a decision or a change in how people work |
| Typical evidence | p95 numbers, error rates, cost | Timelines met, tickets reduced, people who grew |
| Interviewer's main question | "Why that design?" | "How did you handle them?" |

Both kinds are equally valuable. Senior engineers are judged as much on the second kind as the first, because at that level most problems that block a team are not purely technical.

---

## 2. Reading the Question

Most questions tell you which kind they want if you listen for the key noun. Here are common ones and what they usually ask for.

| Question | Usually wants | Why |
|---|---|---|
| "The most complex system you have built" | Technical | It names a system and asks for depth |
| "A technical decision you regret" | Technical, with reflection | It names a decision and tests judgement |
| "A time you disagreed with a teammate" | People | The teammate is the subject, not the tech |
| "A time you missed a deadline" | Process | It tests planning, honesty and communication |
| "A time you improved how your team works" | Process | It asks about habits, not code |
| "A time you disagreed on a technical approach" | Hybrid | It wants both the trade off and how you handled the person |
| "Tell me about a failure" | Either | Pick the one with the clearest lesson |

> **Note**
> 
> Amazon's Leadership Principles make this split visible. Principles like Dive Deep and Invent and Simplify often invite technical stories, while Earn Trust and Have Backbone; Disagree and Commit usually want people stories. Knowing which principle a question targets tells you which kind to bring.

---

## 3. When a Technical Story Is the Right Call

Reach for a technical story when the question names a system, a problem to solve or a design, or when the interviewer is a senior engineer who clearly wants to go deep.

- **It shows judgement:** the best technical stories are about choosing between two reasonable options, not about using a fancy tool.
- **It still needs a person:** keep one people beat, such as who reviewed the design or who you had to convince, so the story does not sound like a solo hackathon.
- **It should be explainable:** if the interviewer is from another team, you must describe the system in two sentences without jargon.

A good technical story spends about 60% on the problem and decision, 20% on the result and 20% on what you learned. Karan's Kafka story spent 90% on configuration, which is why it felt like a design review instead of an answer.

---

## 4. When a People or Process Story Is the Right Call

Reach for a people or process story when the question names a teammate, a manager, a deadline, feedback, a mistake in how work was planned or a change to how the team operates.

- **Keep the tech short:** one or two sentences of context so the listener understands the stakes, then move on.
- **Show the conversation:** what you said, how they reacted and what you changed in response.
- **End with the relationship:** a strong people story often ends with how you worked together afterwards, not just the outcome.

Google's interview guides talk about assessing leadership and "Googleyness" alongside role related knowledge. Questions aimed at those areas are often answered best with a people or process story where you led without being anyone's manager.

---

## 5. One Event, Two Lenses

Here is the trick that saves a story bank from running short. Most real incidents have both a technical side and a people side. You can tell the same event through either lens depending on the question.

![One real event, a checkout outage on sale day, shown in black at the top. It splits into two yellow lenses. The technical lens covers the root cause and the fix, and fits questions like the hardest bug you solved. The people lens covers who you pulled in and why, and fits questions like leading under pressure.](../images/technical-vs-non-technical-stories/1796017082584-261984695.png)

*The same event can answer two very different questions if you change what you put at the centre.*

For the outage, the technical version centres on the lock contention you found in the order table and the fix you shipped. The people version centres on how you split the war room, who you asked to talk to the payment partner and how you kept the business team updated every 15 minutes. Same facts, different hero moment.

> **Note**
> 
> Do not tell both versions of one event in the same interview. If you need it twice, say "I'll use a different part of an incident I mentioned earlier" and keep it short. Interviewers notice when one story is stretched to cover everything.

---

## 6. Picking the Right Story in Five Seconds

You do not need a long pause. Run through this quick check while you say "Let me think of a good example".

![Decision flow for picking a story type. Start in black: hear the question and ask what it is really testing. First check: does it name a system, a bug or a design? If yes, tell a technical story and keep one people beat. If no, check whether it names people, a priority or a process. If yes, tell a people or process story and keep one technical detail. If it is broad, pick by interviewer: technical for a peer engineer, people for a manager.](../images/technical-vs-non-technical-stories/1796017083188-39280988.png)

*Listen for the key noun in the question first, then fall back on who is asking.*

If you are truly unsure, it is fine to ask: *"Would you like a more technical example or one about working with the team?"* Good interviewers answer that happily, and it shows you have both kinds ready.

---

## 7. The Same Question, Two Answers

Karan's question: *"Tell me about a time you disagreed with a teammate."*

#### Karan's first answer

> We were moving off our old job queue and I wanted Kafka while a teammate preferred RabbitMQ. Kafka made more sense because of the throughput and replay. I set up 24 partitions keyed by customer ID, with consumer groups per service and seven days of retention, and tuned the batch size and linger settings. After the migration the lag went from 12 minutes to under 30 seconds.

#### The answer Karan gave two months later

> In 2024 our delivery updates lagged up to 12 minutes and I proposed moving to Kafka. Arjun, a senior teammate who had built the old queue, preferred RabbitMQ because the team already knew it, and in the design review it got tense. Instead of arguing in the meeting, I asked Arjun for an hour the next day and we listed what each of us was worried about. Arjun's real concern was on call load for a tool nobody knew. So we agreed on a one week spike with both options against our real traffic, and I wrote the runbook myself before asking for a decision. Kafka won on replay, but we adopted Arjun's idea of a single shared consumer library to keep things simple. Lag dropped to under 30 seconds, and Arjun ended up co owning the rollout with me.

The first answer is a good technical summary aimed at the wrong question. The second keeps two technical sentences for stakes and puts the disagreement at the centre: what Arjun cared about, what Karan did, what each side gave up and how the relationship ended.

> 💡 **Why the second answer wins**
> 
> The question was about a person, so the person is the subject. The interviewer can now follow up on the conversation, the spike and the compromise, which are exactly the signals a conflict question is designed to collect. The Kafka details are still available if they ask.

---

## 8. How Much Technical Depth to Show

The right mix changes with your level and with who is asking.

| Level | Expected mix | What they look for |
|---|---|---|
| Fresher or SDE 1 | Mostly technical, simple people stories | Learning speed, asking for help, finishing work |
| SDE 2 | Balanced | Owning a feature end to end, working across one or two teams |
| Senior | At least half people and process | Influence without authority, mentoring, unblocking others |
| Staff or engineering manager | Mostly people and process, with sharp technical judgement | Setting direction, resolving conflicts between teams, growing people |

Meta's public interview prep describes the behavioral round as checking things like resolving conflict, driving results and continuous growth, and expects more scope from senior candidates. If you are senior and every story is about your own code, the interviewer may doubt you have operated at that level.

---

## 9. Myth vs Reality

**✅ Pros**

- Reality: people stories are tested as strictly as technical ones, with the same follow ups.
- Reality: the best people stories have a small, clear technical anchor that shows the stakes.
- Reality: one incident can serve two questions through two different lenses.
- Reality: asking which kind of example they want is a sign of preparation, not weakness.

**❌ Cons**

- Myth: engineers should always tell technical stories to look strong.
- Myth: a people story should avoid all technical detail.
- Myth: each event in your career can only be used for one question.
- Myth: you must guess what the interviewer wants without asking.

---

## 10. What Karan Changed

Karan did not need new stories. Karan needed to sort the existing ones. Over one week Karan did four things.

1. **Listed nine stories** from six years and tagged each one T for technical, P for people or process, or H for hybrid.
2. **Found a gap.** Seven were T and only two were P. Karan dug up two more people stories: onboarding a new team in Pune and pushing back on a quarter's roadmap.
3. **Wrote two lenses** for the three hybrid stories, each a short paragraph with a different hero moment.
4. **Practised question matching** with a friend reading random questions aloud while Karan named the story and its lens within five seconds.

Two months later Karan interviewed for a senior role at a fintech company in Bengaluru. The conflict question got the Arjun version of the Kafka story. The complexity question got the technical lens of a ledger reconciliation project. Karan got the offer, and the feedback mentioned "answers were well chosen and showed both depth and influence".

---

## 11. Try This Today

This takes about 20 minutes.

- **List five stories:** one line each, any order.
- **Tag them:** T, P or H, using the question "what made it hard?"
- **Check the balance:** if you are SDE 2 or above and most are T, find one more P story this week.
- **Pick one H story:** write two opening sentences for it, one technical and one people centred.
- **Match three questions:** "most complex system", "disagreed with a teammate", "missed a deadline" and pick a story and lens for each.

---

## 12. Key Takeaways

- What made the situation hard decides the story type: a system means technical, people or priorities mean non-technical.
- The key noun in the question usually tells you which kind it wants.
- Technical stories still need one people beat, and people stories still need one technical anchor.
- Many real events can be told through either lens, which stretches a small story bank further.
- The more senior you are, the more of your stories should be about people and process.
- Next up is **Story Bank Creation**, which shows how to build a reusable bank of 8 to 10 stories that covers every common question type.

