# Consensus and Disagreement

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-consensus-and-disagreement

Running several agents on the same task and taking a vote sounds like a safe way to reduce mistakes. It works only when the agents can make different mistakes. Three copies of one agent with one prompt will usually agree. They agree when they are right and when they are wrong. **Consensus and disagreement** is about building votes that mean something. Use agents that differ in prompt or model or method. Weight each by how often it has been right. Decide automatically only when agreement is strong. When agents split treat it as a sign that the case is hard and needs a person.

![Agents A and B and C with weights 0.70 and 0.85 and 0.90 feed a weighted vote. If the winning share is at least 0.7 the system decides automatically. If not the case goes to a person](../images/aad-consensus-and-disagreement/overview.png)

*Strong agreement decides. A split goes to a person.*

This lesson explains why agreement can mislead and the ways to combine votes. It also shows how to use disagreement well. A Python example then decides six scholarship applications with repeated runs of one agent and with three different agents.

---

## 1. Understanding Consensus

These words describe how several answers become one decision.

- **Consensus:** Agreement among agents that is strong enough to act on.
- **Vote:** One agent's answer counted toward the decision.
- **Correlated error:** Agents making the same mistake for the same reason.
- **Diversity:** Agents that differ in prompt or model or method so their errors differ.
- **Weighted vote:** A vote that counts more for an agent with a better record.
- **Quorum:** The share of weight the winning answer needs before it is used.
- **Agreement rate:** How often agents agree over many cases.

> 💡 **Think of It Like This**
> 
> Think of a wrestling bout at a district meet in Sonipat. Three judges from the same akhada trained together and tend to see a bout the same way. They share the same blind spots too.
> 
> Good organisers pick judges from different akhadas. A senior judge's call counts a little more. When the judges split the referee checks the video before giving the result.
> 
> **Judges from one akhada are copies with correlated errors. Judges from different akhadas give diversity. The senior judge's extra say is a weighted vote and the video check on a split is escalation.**

---

## 2. A Real Story: Three Votes That Were Really One

Sonipat has grown into an education hub with many colleges and coaching centres. Local trusts give scholarships to students from poorer families.

### 2.1 The Setup

A scholarship trust in Sonipat used an agent to check family income on each application. Secretary Rajbir Malik worried about mistakes. Developer Kiran Antil ran the agent three times on every application and took the majority answer.

### 2.2 What Went Wrong

The three runs used the same model and the same prompt. They read the forms the same way. When a form listed monthly salary in one box and annual income lower down all three took the first figure. Every such decision was unanimous.

An audit of 400 decisions found 31 wrong ones. Every one had three matching votes. Some eligible students were refused before the college fee deadline.

![Copy 1 and copy 2 and copy 3 all use the same prompt and give a unanimous wrong answer](../images/aad-consensus-and-disagreement/copies.png)

*Three runs of the same agent are one vote said three times.*

### 2.3 Building a Real Vote

Kiran replaced the copies with agents that worked differently.

> 💡 **Step by Step**
> 
> - Agent A read the first income figure while agent B looked for the box named annual income. A third agent added up the salary slips.
> - Each agent was weighted by its accuracy on 200 past forms.
> - A decision was made automatically only when the winning answer had at least 70 percent of the weight.
> - Every split case went to a trust volunteer with all three readings.
> - The agreement rate was tracked each week.

---

## 3. Why Agreement Can Mislead

Votes reduce mistakes only if the voters make different mistakes.

- **Same prompt and model:** Copies share every blind spot and agree on wrong answers.
- **Same input:** Agents that read the same messy field can all misread it.
- **Same training:** Different models trained on similar data can still share habits.
- **Sampling is not diversity:** Running one prompt several times at a higher temperature and taking the most common answer is called self-consistency. It helps with reasoning slips that change from run to run. It does not help when the mistake comes from the prompt or the input as with the Sonipat forms. At temperature 0 the copies usually return the very same answer.
- **Make them differ:** Change the method or the source or the model so errors spread out.

> **Golden Rule**
> 
> Treat a split vote as a signal and not a nuisance. The cases agents disagree on are the ones a person should see.

---

## 4. Ways to Reach Consensus

Choose the method by how much each mistake costs.

![Ways to combine votes include majority vote and weighting by past accuracy and a quorum before deciding and a short debate followed by a person](../images/aad-consensus-and-disagreement/methods.png)

*Each method trades speed for safety.*

| Method | How It Works | Best For |
|---|---|---|
| Majority vote | The most common answer wins | Cheap decisions with low cost of error |
| Weighted vote | Votes count by past accuracy | Agents with known different strengths |
| Quorum | Act only above a set share | Decisions where a wrong answer is costly |
| Debate | Agents see each other's reasons for one round | Open questions where reasons matter |

Debate should be short. After a round or two agents often just copy the most confident voice. If they still disagree send the case to a person.

Votes can only be counted when answers are comparable. Ask every agent for a fixed label such as eligible or not eligible or for a structured field such as annual income in rupees. Two paragraphs that say the same thing in different words will look like a split if you compare raw text.

> **Choosing Weights**
> 
> Using raw accuracy as the weight is a simple start. When the agents make roughly independent mistakes a stronger rule weights each agent by log(p / (1 - p)) where p is its accuracy. An agent at 90 percent then counts about 2.2 and an agent at 70 percent about 0.85. So one strong agent outweighs two weak ones that agree with each other. Re-measure p on reviewed cases because weights from a stale test set mislead.

---

## 5. Disagreement Is Information

A system that hides disagreement throws away its best warning.

- **Route splits to people:** They are the hard cases.
- **Show all answers:** The reviewer sees each agent's reading and reason.
- **Track the agreement rate:** A sudden drop often means the input format changed.
- **Update weights:** Re-measure each agent's accuracy as reviewed cases build up.

---

## 6. Compare Votes in Python

This example decides six scholarship applications three ways. First with three copies of agent A and then with a plain majority of three different agents. Last with a weighted vote that needs 70 percent before deciding. The votes are fixed data standing in for agent answers.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from collections import Counter

QUORUM = 0.7
WEIGHT = {"agent A": 0.70, "agent B": 0.85, "agent C": 0.90}
E, N = "eligible", "not eligible"

APPS = [
    ("S1", E, {"agent A": E, "agent B": E, "agent C": E}),
    ("S2", N, {"agent A": E, "agent B": N, "agent C": N}),
    ("S3", E, {"agent A": E, "agent B": E, "agent C": N}),
    ("S4", N, {"agent A": E, "agent B": E, "agent C": N}),
    ("S5", E, {"agent A": N, "agent B": E, "agent C": E}),
    ("S6", N, {"agent A": E, "agent B": N, "agent C": N}),
]


def copies_vote(votes):
    return [votes["agent A"]] * 3


def majority(labels):
    return Counter(labels).most_common(1)[0][0]


def weighted(votes):
    totals = {}
    for agent, label in votes.items():
        totals[label] = totals.get(label, 0) + WEIGHT[agent]
    best = max(totals, key=totals.get)
    share = totals[best] / sum(totals.values())
    return (best, share) if share >= QUORUM else ("person", share)


results = {"three copies of agent A": [0, 0, 0], "three different agents": [0, 0, 0], "weighted with a quorum": [0, 0, 0]}
print(f"{'app':<5} {'truth':<14} {'copies':<14} {'majority':<14} weighted")
for app, truth, votes in APPS:
    c = majority(copies_vote(votes))
    m = majority(list(votes.values()))
    w, share = weighted(votes)
    print(f"{app:<5} {truth:<14} {c:<14} {m:<14} {w} ({share:.2f})")
    for name, got in [("three copies of agent A", c), ("three different agents", m), ("weighted with a quorum", w)]:
        slot = 2 if got == "person" else (0 if got == truth else 1)
        results[name][slot] += 1
print()
print(f"{'setup':<26} right  wrong  to a person")
for name, (right, wrong, person) in results.items():
    print(f"{name:<26} {right:<6} {wrong:<6} {person}")
```

### 6.2 What You Will See

Save the file as scholarship_votes.py and run `python scholarship_votes.py`.

```text
app   truth          copies         majority       weighted
S1    eligible       eligible       eligible       eligible (1.00)
S2    not eligible   eligible       not eligible   not eligible (0.71)
S3    eligible       eligible       eligible       person (0.63)
S4    not eligible   eligible       eligible       person (0.63)
S5    eligible       not eligible   eligible       eligible (0.71)
S6    not eligible   eligible       not eligible   not eligible (0.71)

setup                      right  wrong  to a person
three copies of agent A    2      4      0
three different agents     5      1      0
weighted with a quorum     4      0      2
```

### 6.3 How the Code Works

1. **APPS.** Six applications with the true answer and each agent's vote.
2. **copies_vote.** Repeats agent A's answer three times like three runs of one prompt.
3. **majority.** Takes the most common answer with `Counter`. On a tie it keeps the answer seen first so the result is the same on every run.
4. **weighted.** Adds up weights per answer and sends the case to a person below QUORUM.
5. **The table.** Counts right and wrong and sent to a person for each setup.

Look at the last table. The copies were wrong four times out of six and never doubted themselves. Three different agents were wrong once. The weighted vote made no wrong automatic decision and sent the two split cases to a person.

### 6.4 Try These Changes Yourself

1. Lower QUORUM to 0.6 and see what happens to S3 and S4.
2. Raise agent A's weight to 0.95 and see which decisions change.
3. Add a fourth agent and see how the shares move.

---

## 7. Common Mistakes

Voting gives a feeling of safety that is not always earned.

### 7.1 Mistakes Teams Make

- Voting with repeated runs of a single prompt.
- Treating unanimous answers as certainly right.
- Giving every agent the same weight regardless of its record.
- Deciding automatically on a narrow split.
- Letting debates run until one agent gives in.
- Never measuring how often agents agree.
- Comparing free text answers without first turning them into a fixed label.

> **Golden Rule**
> 
> Vote only with agents that can be wrong in different ways. Repeated runs of the same agent add cost and give little protection against mistakes built into the prompt or the input.

---

## 8. Interview Questions

These questions check whether you can build a meaningful vote.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why can three runs of the same agent mislead? | They share the same blind spots so their errors are correlated. |
| When does sampling one agent many times help? | On random reasoning slips. Not on mistakes built into the prompt or the input. |
| How do you make agents diverse? | Vary the prompt or method or model or source. |
| What is a weighted vote? | Votes counted by each agent's past accuracy. |
| What is a quorum for? | To decide automatically only when agreement is strong. |
| What should happen to a split? | It goes to a person with every answer shown. |
| Why limit debate rounds? | Agents tend to copy the most confident voice. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Votes help only when agents make different mistakes.
- Weight agents by their measured accuracy.
- Decide automatically only above a quorum.
- Send splits to a person with every answer.
- Track the agreement rate over time.

### 9.2 What Comes Next

Agents do not only disagree. Sometimes they crash or time out or return nothing. The next lesson **Handling Agent Failures** covers what to do then.

