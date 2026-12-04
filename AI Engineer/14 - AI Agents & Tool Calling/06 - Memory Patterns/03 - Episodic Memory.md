# Episodic Memory

*AI Engineer › AI Agents & Tool Calling › Memory Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/episodic-memory

The previous lesson covered long-term memory the durable store that lets an agent retain information across sessions. This lesson covers episodic memory a specific way of organizing that store around individual past events rather than general facts.

![Two past deployment episodes one failed and one succeeded are stored and a new similar task triggers a search that recalls what happened last time](../images/episodic-memory/1785915441600-774025458.png)

*Episodic memory recalls specific past events not general facts*

---

## 1. Introduction

### 1.1 What is it?

Episodic memory stores specific past events an agent experienced: the situation it faced the action it took and what happened as a result. Each entry is tied to a particular moment unlike a general fact that holds true regardless of when it was learned.

### 1.2 Why does it exist?

Long-term memory covered in the previous lesson can hold any kind of durable information but it does not say how to organize that information. Episodic memory exists because agents that repeat similar tasks benefit specifically from recalling what happened the last time a similar situation came up not just isolated facts.

### 1.3 Why should you learn it?

Episodic memory is what lets an agent learn from its own history of attempts successes and failures. It matters most for agents that repeat tasks over time like coding agents automation agents and anything that benefits from not repeating the same mistake twice.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A coding agent that kept repeating the same failed deploy**
> 
> A coding agent tried the same deployment configuration three separate times across different sessions and it failed the same way each time because a required environment variable was missing. The agent had general knowledge about deployments but nothing recorded the specific fact that this exact configuration had already failed before for this exact reason.

### 2.2 Business problem

> 💡 **Repeated mistakes waste time and erode trust**
> 
> Every time an agent redoes a failed approach without recalling that it already failed it burns compute wastes the user's time and looks less capable than a human who would remember the earlier attempt. Teams need agents that improve across attempts not agents that reset their experience every time.

### 2.3 Why this concept is needed

> 💡 **General facts are not the same as specific experience**
> 
> Knowing a general fact about deployments does not help an agent recall that this specific configuration for this specific project already failed last Tuesday. Episodic memory is needed because some of the most useful information an agent can have is tied to a specific event not a generalized rule.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Episode | One recorded past event: a situation an action and an outcome |
| Event record | The stored structure representing a single episode |
| Timestamp | When the episode occurred used for recency and ordering |
| Outcome | What resulted from the action taken during the episode |
| Trajectory | The sequence of steps an agent took during one episode |
| Episodic index | The searchable store that makes past episodes retrievable |

### 3.2 Fundamental principles

Episodic memory stores what happened tied to a specific time and situation. This is different from semantic memory covered in the next lesson that distills general timeless facts out of many episodes. An episode says this exact approach failed last time for this exact reason while a semantic fact says this general class of approach tends to fail under these conditions.

![Episodic memory holds specific dated events with context and outcome while semantic memory holds general facts distilled from many episodes](../images/episodic-memory/1785915444547-582816003.png)

*Episodic memory versus semantic memory*

### 3.3 Important components

- An event log capturing episodes as they happen
- A record schema covering the situation the action taken and the outcome
- An episodic store or index that makes past episodes searchable
- A similarity or recency mechanism for finding relevant past episodes
- A retrieval step that injects relevant episodes into the current context

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How an episode gets recorded and later recalled**
> 
> - The agent completes a task or interaction reaching some outcome.
> - The system records an episode covering the situation the action taken and the outcome.
> - The episode is stored with a timestamp and usually an embedding of the situation description.
> - Later the agent faces a new situation.
> - The system searches the episodic store for past episodes with a similar situation.
> - Relevant past episodes are retrieved and injected into the agent's context before it acts again.

### 4.2 Internal processing

Internally each episode's situation is usually converted into an embedding so it can be compared against new situations using similarity search rather than exact keyword matching. This lets the agent recognize that a new task is similar to a past one even when the wording is different.

![A completed task is recorded as an episode and stored and a new similar situation triggers a similarity search that retrieves and injects relevant past episodes](../images/episodic-memory/1785915446972-550992354.png)

*Step by step flow of recording and recalling an episode*

### 4.3 Data flow

An episode record is built from three parts that together capture the full story of what happened.

![An episode record breaks into the situation or context the action taken and the outcome or result](../images/episodic-memory/1785915449267-52937995.png)

*The three parts that make up an episode record*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production an episode logger records what the agent did after every task writing to a vector-indexed episodic store. When a new situation arises a similarity search step queries that store and feeds relevant past episodes back into the agent. This builds directly on long-term memory from the previous lesson and sits alongside semantic memory covered next.

![An agent's episode logger writes to an episodic store and a similarity search step retrieves relevant past episodes for new situations connecting to long-term memory and semantic memory](../images/episodic-memory/1785915451514-608511341.png)

*End to end architecture of episodic memory in a live agent*

### 5.2 Component interaction

- Next lesson Semantic Memory distills general facts out of many stored episodes rather than recalling individual events
- This specializes the long-term memory store from the previous lesson around discrete situation-tied events
- This connects to the Reflection-Retry Pattern from the Advanced Agent Patterns module that can use episodic memory to avoid retrying an approach that already failed

### 5.3 Scalability considerations

As the number of stored episodes grows into the thousands a vector index becomes necessary for fast similarity search since scanning every past episode for every new situation would not scale.

### 5.4 Where it fits in production

Episodic memory is especially common in coding agents workflow automation agents and any system that repeats similar tasks over time and benefits from recalling exactly what happened during a specific past attempt.

---

## 6. Examples

### 6.1 Beginner example

A beginner example stores each question and answer exchange as one dated episode. The question is the situation and the answer is the outcome. Even without embeddings the date lets the agent replay what happened about one topic in the order it happened.

```python
from datetime import date

episodes = []


def record(question, answer, day):
    episodes.append({"situation": question, "outcome": answer, "day": day})


record("What is my refund status for order 1182?", "Refund issued, 3 to 5 working days", date(2026, 11, 2))
record("Can I change my delivery address?", "Yes, until the order is shipped", date(2026, 11, 20))
record("Is my refund for order 1182 done?", "Refund credited to the UPI account", date(2026, 11, 7))

refund_episodes = [ep for ep in episodes if "refund" in ep["situation"].lower()]
refund_episodes.sort(key=lambda ep: ep["day"])
for ep in refund_episodes:
    print(ep["day"], "|", ep["situation"], "->", ep["outcome"])
```

Output:

```text
2026-11-02 | What is my refund status for order 1182? -> Refund issued, 3 to 5 working days
2026-11-07 | Is my refund for order 1182 done? -> Refund credited to the UPI account
```

### 6.2 Intermediate example

An intermediate example labels each task attempt as success or failure. Before a similar task runs it searches for past failures and adds a warning to the context the model will see. That way the agent does not repeat the same mistake.

```python
import re


def tokens(text):
    return set(re.findall(r"[a-z0-9_]+", text.lower()))


episodes = [
    {"task": "migrate users table to add a phone column", "action": "one ALTER TABLE adding a NOT NULL column with a default on 2 crore rows", "success": False, "lesson": "the table locked for 9 minutes"},
    {"task": "migrate orders table to add a status column", "action": "added a nullable column then backfilled in batches", "success": True, "lesson": "no lock and no downtime"},
]


def past_failures(task, min_overlap=2):
    found = []
    for ep in episodes:
        if not ep["success"] and len(tokens(task) & tokens(ep["task"])) >= min_overlap:
            found.append(ep)
    return found


def build_context(task):
    lines = [f"Task: {task}"]
    for ep in past_failures(task):
        lines.append(f"Warning from a past episode: '{ep['action']}' failed because {ep['lesson']}.")
    return "\n".join(lines)


print(build_context("migrate users table to add an email_verified column"))
```

Output:

```text
Task: migrate users table to add an email_verified column
Warning from a past episode: 'one ALTER TABLE adding a NOT NULL column with a default on 2 crore rows' failed because the table locked for 9 minutes.
```

### 6.3 Real-world production example

> 💡 **A coding agent that recalls specific past failures**
> 
> A production coding agent logs every deployment attempt as an episode including the configuration used and whether it succeeded. Before trying a similar deployment again it searches past episodes and when it finds a matching failure adjusts its approach instead of repeating the exact same mistake.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version keeps a timestamp and a success flag on every episode. It scores each past episode by word overlap with the new situation (a stand-in for embedding similarity) and adds a small recency bonus that halves every 30 days. Episodes below a minimum similarity are dropped so an unrelated task never gets recalled.

```python
import re
from datetime import datetime, timedelta


def tokens(text):
    return set(re.findall(r"[a-z0-9_]+", text.lower()))


class EpisodicMemory:
    """Records episodes and retrieves the ones most similar to a new situation."""

    def __init__(self, half_life_days=30):
        self.episodes = []
        self.half_life_days = half_life_days

    def record(self, situation, action, outcome, success, when):
        self.episodes.append({
            "situation": situation,
            "action": action,
            "outcome": outcome,
            "success": success,
            "when": when,
        })

    def _similarity(self, a, b):
        words_a, words_b = tokens(a), tokens(b)
        if not words_a or not words_b:
            return 0.0
        return len(words_a & words_b) / len(words_a | words_b)

    def _recency(self, when, now):
        age_days = (now - when).total_seconds() / 86400
        return 0.5 ** (age_days / self.half_life_days)

    def recall_similar(self, new_situation, now, top_k=2, min_similarity=0.2):
        scored = []
        for ep in self.episodes:
            sim = self._similarity(new_situation, ep["situation"])
            if sim < min_similarity:
                continue
            score = 0.8 * sim + 0.2 * self._recency(ep["when"], now)
            scored.append((round(score, 3), round(sim, 3), ep))
        scored.sort(key=lambda item: item[0], reverse=True)
        return scored[:top_k]


if __name__ == "__main__":
    now = datetime(2026, 11, 30, 10, 0)
    memory = EpisodicMemory()
    memory.record(
        situation="deploy payments service with DATABASE_URL env variable missing",
        action="ran deploy script without setting DATABASE_URL",
        outcome="failed: service crashed on startup with a KeyError",
        success=False,
        when=now - timedelta(days=3),
    )
    memory.record(
        situation="deploy payments service with all env variables set",
        action="ran deploy script with the full config",
        outcome="succeeded in 4 minutes",
        success=True,
        when=now - timedelta(days=40),
    )
    memory.record(
        situation="write unit tests for the invoice module",
        action="generated pytest tests",
        outcome="succeeded",
        success=True,
        when=now - timedelta(days=1),
    )

    new_situation = "deploy payments service, DATABASE_URL env variable not set yet"
    for score, sim, ep in memory.recall_similar(new_situation, now):
        label = "SUCCESS" if ep["success"] else "FAILURE"
        print(f"{score} (similarity {sim}) {label}: {ep['action']} -> {ep['outcome']}")
```

Running the file prints:

```text
0.623 (similarity 0.545) FAILURE: ran deploy script without setting DATABASE_URL -> failed: service crashed on startup with a KeyError
0.413 (similarity 0.417) SUCCESS: ran deploy script with the full config -> succeeded in 4 minutes
```

### 7.2 Code explanation

- tokens lowercases the text and keeps only words so punctuation does not break matching
- record stores the situation the action the outcome a success flag and the time of one episode
- _similarity is Jaccard overlap of words and stands in for cosine similarity between embeddings
- _recency halves an episode's weight every 30 days so fresh experience counts a little more
- recall_similar drops episodes below min_similarity. It blends 80 percent similarity with 20 percent recency and returns the top matches
- The unit test episode has 0 overlap with the deploy task and never shows up. The recent failed deploy ranks first

### 7.3 Best coding practices

- Use real embeddings for similarity search in production instead of keyword overlap
- Always store the outcome alongside the situation and action not just what was attempted
- Cap how many past episodes get retrieved and injected favoring the most relevant over the most recent
- Tag episodes with enough metadata like task type to filter before ranking by similarity

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- Mem0 which stores long term memories per user and agent and can hold episode style records next to facts
- LangMem from LangChain which saves and searches memories (including episodes) on top of a LangGraph store
- sentence-transformers for generating embeddings used in similarity search

### 8.2 Frameworks

- LangGraph whose store (InMemoryStore in development and PostgresStore in production) keeps episodes under a namespace such as user id and task type and supports semantic search
- Custom logging pipelines that capture task attempts and outcomes for later retrieval

### 8.3 Tools

- Vector databases like Pinecone Chroma or Weaviate for similarity search over episodes
- Observability platforms like LangSmith for reviewing past agent runs that double as an episode source

### 8.4 When to use each

Use a lightweight structured log when episodes only need to be filtered by exact metadata like task type or date. Reach for a vector database once you need to find past episodes similar in meaning to a new situation not just matching on exact fields.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Lets an agent avoid repeating a specific mistake it already made before
- Captures context general facts cannot like exactly what configuration failed and why
- Improves an agent's behavior over time as it accumulates more experience

### 9.2 Drawbacks

- Can grow very large quickly if every task attempt is recorded without filtering
- Similarity search can miss relevant episodes phrased very differently from the new situation
- Without decay outdated episodes from a since-fixed system can mislead future decisions

### 9.3 Trade-offs

Recording more episodes gives an agent richer experience to draw on but it also increases storage and retrieval cost and raises the odds of surfacing an episode that is no longer relevant because the underlying system has since changed.

### 9.4 Common mistakes

- Recording only successes and never failures losing the cases most worth learning from
- Treating episodic memory as a replacement for semantic memory instead of a complement to it
- Never expiring episodes tied to systems or conditions that no longer exist

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically log both successful and failed attempts store enough context to reconstruct why an outcome happened and retrieve past episodes based on similarity to the current situation rather than recency alone.

### 10.2 Optimization techniques

- Cluster similar episodes together to avoid retrieving many near-duplicate entries
- Weight retrieval by a mix of similarity and recency favoring recent episodes when relevance ties
- Summarize a large cluster of similar episodes into one representative record when they say the same thing

### 10.3 Performance recommendations

- Index episode embeddings for fast similarity search as the store grows
- Filter by structured metadata like task type before running similarity search to narrow the candidate set
- Cap the number of episodes injected into context favoring quality of match over quantity

---

## 11. Real Company Usage

### 11.1 Stanford and Google Generative Agents

The Generative Agents paper (Park et al. 2023) gave each simulated character a memory stream of timestamped observations. Retrieval scored every memory by recency and importance and relevance. That is the same mix of time and similarity used in section 7.

### 11.2 Reflexion

Reflexion (Shinn et al. 2023) lets an agent write a short verbal reflection after a failed attempt and keeps these in an episodic memory buffer. The next attempt reads those reflections first. This raised success on coding and reasoning benchmarks without any fine tuning.

### 11.3 Google DeepMind

DeepMind's Model-Free Episodic Control (2016) and Neural Episodic Control (2017) gave reinforcement learning agents a table of past states and the returns they led to. Looking up similar past states let these agents learn Atari games from far fewer frames than standard deep RL.

### 11.4 LangChain

The LangGraph memory documentation lists episodic memory as one of three memory types and describes it as remembering past agent actions. These are often stored as few shot examples of earlier runs. The LangMem library builds on the LangGraph store to save and search such records.

### 11.5 Princeton CoALA framework

The CoALA paper (Sumers et al. 2023 on Cognitive Architectures for Language Agents) splits agent memory into working memory and episodic memory and semantic memory and procedural memory. It is a common reference when teams decide what goes into an episode log versus a fact store.

### 11.6 Production architecture

Across these systems the pattern is the same: each attempt is stored as a discrete timestamped episode with its outcome. It is indexed for similarity search and read back before the agent tries something similar again.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a task-running agent that logs every attempt as an episode and checks past episodes for a similar failure before retrying a task.

### 12.2 Step-by-step implementation

1. Define an episode schema covering the situation the action taken and the outcome
2. Log an episode every time the agent completes a task attempt
3. Generate an embedding for each episode's situation text
4. Before starting a new task run a similarity search against past episodes
5. If a similar past failure is found adjust the plan instead of repeating the same action
6. Test by deliberately repeating a failing task and confirming the agent changes its approach

### 12.3 Production-ready approach

For production run similarity search against a proper vector index periodically cluster and summarize near-duplicate episodes and expire episodes tied to configurations or systems that have since changed.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Episodes recorded without a clear outcome field making later retrieval useless for learning
- Similarity search missing an obviously relevant past episode due to poor embedding quality
- Old episodes from a fixed bug still influencing new decisions long after the underlying issue was resolved

### 13.2 Debugging techniques

- Manually query the episodic store with a known situation to check whether retrieval surfaces the expected episode
- Review a sample of retrieved episodes for a recent agent run to confirm they were actually relevant
- Trace a bad decision back to which past episodes if any were injected into context beforehand

### 13.3 Monitoring

Track how often similarity search returns no relevant episode and how often retrieved episodes are actually useful since a low hit rate usually means the embedding or indexing approach needs improvement.

### 13.4 Logging

Log every recorded episode and every retrieval including which past episodes were surfaced and used so a decision can always be traced back to the experience that informed it.

### 13.5 Security

Episodes can contain sensitive task details so the store needs the same access controls as any other long-term memory especially when episodes span multiple users or projects.

### 13.6 Cost optimization

Avoid recording every trivial action as its own episode. Log at the level of a meaningful task attempt and periodically consolidate near-duplicate episodes to keep the store and the cost of searching it manageable.

---

## 14. Summary

### 14.1 Key takeaways

- Episodic memory records specific past events: a situation an action and an outcome
- It lets an agent avoid repeating a mistake it already made in a similar situation
- It differs from semantic memory covered next that stores general facts instead of specific events

### 14.2 Important points to remember

- Always store the outcome not just the situation and action since that is what makes an episode useful later
- Use similarity search not just recency to find genuinely relevant past episodes
- Next up is Semantic Memory that distills general timeless facts out of accumulated experience

### 14.3 Quick revision

Episodic memory captures what happened during specific past events so an agent can recall and learn from its own history instead of repeating the same mistakes. Next we look at Semantic Memory that focuses on distilling general facts and knowledge rather than recalling individual events.

![This lesson was Episodic Memory the next lesson is Semantic Memory](../images/episodic-memory/1785915453806-399083726.png)

*Continue to the next lesson Semantic Memory*

