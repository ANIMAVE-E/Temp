# Ambiguous Problems

*Behavioural Interview › Problem Solving & Decision Making*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/ambiguous-problems

Akash was a backend engineer with three years at a logistics software company in Chennai. One Monday the engineering manager forwarded a message from the sales team with one line on top: *"Warehouse clients say the dashboard is slow. Can you take this?"* No ticket, no numbers, no names. Akash opened the slow query log, found three heavy queries and spent two weeks tuning them. Page load time dropped from 4.2 seconds to 1.1 seconds.

The clients kept complaining. Support was still getting about 38 tickets a month about slowness. When Akash finally got on a call with one warehouse manager, the problem turned out to be something else completely: the end of day report export, which timed out for any client with more than 50,000 shipments. Nobody had said "export". Everyone had said "dashboard".

A year later, in a behavioral round in Bengaluru, Akash was asked about a time the requirements were unclear and told the query tuning part as a clean success. The interviewer asked, *"How did you confirm that was what the clients meant by slow?"* Akash had no answer, and the feedback said "tends to jump to solutions". This topic shows how to tell an ambiguity story so that the interviewer sees how you created clarity, not just what you built.

![Map of this topic. At the top is the topic header, Ambiguous Problems. Below it are six parts in two rows. Top row: what ambiguity is, when goal, scope or users are unclear. Why it is tested, real work starts vague. The clarity loop, from vague ask to scope. Bottom row: ask, assume or explore, picking your first move. Questions that help, and follow ups to expect. And Akash's dashboard, what changed.](../images/ambiguous-problems/1796017236145-890574543.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Ambiguous Problem Story Is

> 💡 **In one line**
> 
> An ambiguous problem story shows how you took a vague or unclear ask, turned it into a clear problem that the right people agreed on, and then delivered against it while checking you were still solving the right thing.

The weight of this story sits in the first half. Interviewers already assume you can build things. What they want to see is the work you did **before** building: the questions, the conversations, the written assumptions and the moment the problem became clear.

You will hear this question in many forms: "Tell me about a time you had to work with unclear requirements", "Describe a project where the goal kept changing", "Tell me about a time you were given a problem with no clear owner". They all test the same skill.

---

## 2. The Kinds of Ambiguity

Not all ambiguity is the same. Naming which kind you faced makes your story sharper and shows you understand the problem.

| Kind | What it sounds like | A good first move |
|---|---|---|
| Unclear goal | "Make the dashboard better." | Ask what decision or pain the change should fix |
| Unclear scope | "Handle the warehouse use case." | List what is in and out, and get it agreed |
| Unclear users | "Clients are unhappy." | Find out which clients, and talk to two or three |
| Unclear success | "Make it faster." | Agree on a number, such as export under 30 seconds |
| Unclear owner | "Someone should look at this." | Say you will own it, and tell people you have |
| Changing ground | "Priorities shifted this quarter." | Write down what changed and re agree the goal |

Akash's case had three kinds at once: an unclear goal, unclear users and an unclear success measure. Saying that in one sentence in the interview instantly shows the interviewer you can read a messy situation.

---

## 3. Why Companies Test This

Real engineering work rarely arrives as a tidy ticket. The more senior you get, the vaguer your inputs become. A junior engineer is handed a bug. A senior engineer is handed a sentence like "retention is falling, figure out why".

- **Google:** publicly lists comfort with ambiguity as part of what it calls Googleyness, alongside traits like a bias to action and a collaborative nature.
- **Amazon:** questions here often map to **Dive Deep**, getting to the real problem, and **Bias for Action**, not waiting for perfect information.
- **Startups and mid size product companies:** ask it because they rarely have product managers for every team, so engineers have to shape problems themselves.

The signal they are looking for is the same everywhere: you neither freeze nor charge ahead. You reduce the ambiguity step by step and you keep moving.

---

## 4. The Clarity Loop

A strong ambiguity story follows a loop. You do not need to name it in the interview, but your story should clearly pass through each step.

![The clarity loop in two rows. Top row from left to right: vague ask, the dashboard is slow. Ask and listen, talk to real users. Problem statement, one page in writing, highlighted in yellow. Bottom row: agree scope, what is in and out. Small first step, ship then measure. Check and adjust, loop back if needed, shown as the final step.](../images/ambiguous-problems/1796017236821-287000605.png)

*The yellow step is where ambiguity ends. Before it you are guessing. After it you are executing.*

- **Ask and listen:** go to the source. Users, the person who raised it, support tickets, logs.
- **Problem statement:** write a few lines: who is affected, what hurts, how you will know it is fixed.
- **Agree scope:** share it with your manager or stakeholder and get a yes on what is in and out.
- **Small first step:** ship something narrow that tests your understanding.
- **Check and adjust:** measure it against the success number and be ready to loop back.

Akash skipped straight from the vague ask to building. That two week detour is exactly what the clarity loop prevents.

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you had to solve a problem where the requirements were unclear."*

#### Akash's first answer

> Our clients said the dashboard was slow, so I took ownership and analysed the slow query log. I optimised three heavy queries with better indexes and caching, and the page load went from 4.2 seconds to 1.1 seconds. The manager was very happy with the improvement.

This sounds like a success, but it answers a different question. There is no ambiguity in it at all, because Akash treated the vague ask as if it were clear. When the interviewer asks how Akash confirmed the real problem, the story collapses.

#### Akash's answer a few months later

> Last year my manager forwarded a one line message saying warehouse clients found the dashboard slow. I made a mistake at first. I assumed it meant page load, spent two weeks tuning queries, and got load time from 4.2 to 1.1 seconds, but support tickets did not move from about 38 a month. So I stopped and asked support for the five clients who complained most, and got on calls with three of them. All three meant the end of day export, which timed out above 50,000 shipments. I wrote a one page problem statement with that finding and a target of any export under 60 seconds, and agreed it with my manager and the sales lead the same week. I moved the export to a background job with an email link, shipped it to two clients first, then everyone. Slowness tickets fell to 6 a month. Now, for any vague complaint, I talk to at least two real users before I open the code.

This answer owns the misstep, shows the exact moment Akash went to the source, names the written problem statement, the agreed number and the staged rollout, and ends with the result and a changed habit. Every step of the clarity loop is visible.

> 💡 **Why the second answer wins**
> 
> It shows how clarity was created. Interviewers do not expect you to have understood the problem on day one. They want to see the specific actions that turned a vague sentence into a problem everyone agreed on, and the honesty to say when your first guess was wrong.

---

## 6. Ask, Assume or Explore

When something is unclear, you have three moves. Interviewers like candidates who can explain why they picked one.

![A decision flow for unclear problems. At the top: can you reach someone who knows the answer? If yes, ask with short, specific questions. If no, a second question in grey: is a wrong guess cheap to fix? If yes, assume and write the assumption down. If no, explore with a small spike or prototype. All three paths lead to the yellow final step: share in writing what you now believe.](../images/ambiguous-problems/1796017237399-964787049.png)

*Whichever move you choose, end by writing down what you now believe and sharing it.*

| Move | When it fits | How it sounds in a story |
|---|---|---|
| Ask | The person who knows is reachable this week | "I got on calls with three of the clients who complained most." |
| Assume | A wrong guess is cheap to undo | "I assumed the limit was 10,000 rows, wrote it in the ticket and moved on." |
| Explore | Nobody knows and a wrong guess is costly | "I built a two day spike to see if a background job would fit our queue." |

> **Note**
> 
> The written step matters more than people think. A short message saying "Here is what I now believe the problem is, please correct me by Thursday" turns silent disagreement into early feedback.

---

## 7. Questions That Cut Through Ambiguity

Part of a strong answer is quoting one or two of the actual questions you asked. These are the ones that tend to work.

| Question you asked | What it uncovers |
|---|---|
| "Can you show me the exact moment it feels slow?" | The real user action, not the label people use |
| "What will you do differently once this is fixed?" | The decision or goal behind the ask |
| "How will we know it is done?" | A success number everyone can agree on |
| "What is the one thing that must not break?" | Hidden constraints and scope limits |
| "Who else cares about this?" | Stakeholders you would otherwise surprise later |

---

## 8. Follow Ups You Should Expect

| Follow up | What they are really checking |
|---|---|
| "How did you know you were solving the right problem?" | Whether you checked with the source |
| "What did you assume, and was it right?" | Whether you made assumptions visible |
| "Who did you align with, and how?" | Whether you got agreement or just started |
| "What would you do on day one now?" | Whether you learned from the detour |
| "How did you decide when to stop asking and start building?" | Balance between analysis and action |

The last one is common at senior levels. A good answer names a trigger: "Once three clients described the same export problem, I had enough to write the statement and start."

---

## 9. Do This, Avoid That

**✅ Pros**

- Do say what was unclear in one sentence before anything else.
- Do quote one or two real questions you asked.
- Do mention the written problem statement and who agreed to it.
- Do admit a wrong first guess and show how you caught it.
- Do end with a result number and a changed habit.

**❌ Cons**

- Avoid treating a vague ask as clear and telling only the build.
- Avoid blaming the manager or product team for being vague.
- Avoid stories where you waited weeks for someone to clarify.
- Avoid skipping how you knew the problem was really solved.
- Avoid making the ambiguity sound bigger than it was.

---

## 10. What Akash Changed

After the rejection, Akash did not look for a new story. The dashboard story was a real ambiguity story. It had just been told as a performance story.

1. **Rewrote the opening** to state the ambiguity first: a one line complaint, no users named, no definition of slow.
2. **Kept the two week detour** in the story instead of hiding it, because it showed the cost of skipping the clarity loop.
3. **Added the exact questions** asked on the client calls, and the one page problem statement with the 60 second target.
4. **Found the real numbers** from the support dashboard: 38 tickets a month before, 6 after.
5. **Prepared a second story** about an unclear owner, for interviews that asked about ambiguity twice.

Four months later Akash interviewed at a supply chain product company in Bengaluru. The question was almost the same. Akash told the new version in under three minutes and handled the follow up "how did you decide when to start building?" with the three client trigger. The offer came through, and the feedback said "creates clarity in messy situations and owns course corrections".

---

## 11. Try This Today

Pick one project that started vague and spend 20 minutes on it.

- **Name the ambiguity:** which kinds from the table did you face? Write one sentence.
- **Find your clarity moment:** the conversation, data or test where the problem became clear.
- **Recall one real question:** the actual words you used with a user or stakeholder.
- **Write the problem statement:** who was affected, what hurt and the success number, as it was agreed.
- **Add the result:** a before and after number, and one habit you kept.

If you cannot find a clarity moment, that is worth knowing. It may mean you built the right thing by luck, and the interviewer will find that out with the first follow up.

---

## 12. Key Takeaways

- An ambiguity story is about how you created clarity, not just what you built afterwards.
- Name the kind of ambiguity: goal, scope, users, success, owner or changing ground.
- Show the clarity loop: ask, write the problem statement, agree scope, ship small, check.
- Choose between ask, assume and explore, and always share what you now believe in writing.
- Own a wrong first guess, and end with a number and a habit you kept.
- Next up is **Trade-Off Decisions**, which covers how to explain choosing between options that each give up something.

