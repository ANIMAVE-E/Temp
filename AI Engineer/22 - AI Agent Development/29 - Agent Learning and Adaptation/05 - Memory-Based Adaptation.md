# Memory-Based Adaptation

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-memory-based-adaptation

The cheapest way for an agent to adapt is to remember. No new prompt or model is needed. The agent stores what it learned about a user such as their language and preferred channel. It stores lessons from past tasks such as which lookup method worked. Next time it recalls these before acting so it asks fewer questions and avoids repeating slow paths. **Memory-based adaptation** changes behaviour through stored knowledge while the model stays the same. It is fast and easy to inspect and easy to undo. It also needs care because memories go stale and can be wrong and may hold personal data.

![A task arrives. The agent recalls facts about the user and lessons from past tasks. It acts and saves the outcome. Stale memories expire](../images/aad-memory-based-adaptation/overview.png)

*Adapt by remembering.*

This lesson covers what to remember and how lessons are learned across tasks. It also covers expiry and privacy. A Python example then runs a cooperative bank helper with and without memory over six visits.

---

## 1. Understanding Memory-Based Adaptation

These words describe learning through memory.

- **User memory:** Facts about one user such as language or branch.
- **Lesson memory:** Notes about what worked across many tasks.
- **Recall:** Looking up relevant memories before acting.
- **Time to live:** How long a memory stays valid before it expires.
- **Promotion:** Turning a pattern into a lesson after it works several times.
- **Right to forget:** Deleting a user's memories when they ask.

> 💡 **Think of It Like This**
> 
> Think of a clerk at a cooperative bank in Nalbari. She remembers that Rina likes to talk in Assamese and wants news by SMS. From experience she also knows that the loan ledger at the branch is faster than the app.
> 
> Which counter a member used last month fades from her mind because counters change. She never writes members' private details on the notice board.
> 
> **Remembering Rina's language is user memory. Knowing the ledger is faster is a lesson. Letting counter details fade is expiry.**

---

## 2. A Real Story: The Same Questions

Nalbari is a district in lower Assam north of the Brahmaputra. It is known for its temples and its farming villages and busy weekly markets.

### 2.1 The Setup

A cooperative bank in Nalbari ran a phone chat agent for members asking about loans and passbooks. Manager Hemanta Kalita wanted members served without a trip to the branch. Developer Rupjyoti Deka kept each chat separate with no memory between them.

### 2.2 What Went Wrong

Every chat began with the same three questions about language and channel and branch. For loan status the agent first tried the app lookup which often failed and only then asked the branch. Members who called every week went through the same steps every time.

Many gave up and walked to the branch instead.

![A member called again. The agent asked language and branch again. The same slow lookup was tried again. Members gave up and visited the bank](../images/aad-memory-based-adaptation/repeat.png)

*Every chat started from zero.*

### 2.3 Remembering Carefully

Rupjyoti added two kinds of memory.

> 💡 **Step by Step**
> 
> - Facts about each member were saved after they were given.
> - Language was kept until changed but branch and channel expired after 30 days.
> - The path that worked for loan status was saved as a lesson.
> - A lesson was used only after it had worked at least twice.
> - Members could ask the agent to forget them.
> - Hemanta reviewed shared lessons once a month.

---

## 3. Kinds of Adaptive Memory

Two kinds of memory help in different ways.

![Adaptive memory holds facts about one user and lessons that worked before with expiry for each fact and deletion on request](../images/aad-memory-based-adaptation/kinds.png)

*Remember with limits.*

| Kind | Example | Shared |
|---|---|---|
| User fact | Rina prefers SMS | Only for that user |
| Lesson | Ask the branch ledger for loan status | Across all users |
| Correction | Branch moved to Barama | Replaces the old fact |

> **Golden Rule**
> 
> Keep personal details separate from lessons shared across users. A lesson must never carry another member's personal details.

---

## 4. Keeping Memory Healthy

Memories grow old and can be wrong.

- **Expire by kind:** Stable facts last longer than ones that change often.
- **Prefer fresh facts:** A new statement replaces an old one.
- **Promote slowly:** Turn a pattern into a lesson after several wins.
- **Show and edit:** Let users see and correct what is stored.
- **Delete on request:** Remove a user's memories when asked.

Agent frameworks give you these pieces ready made. In LangGraph the long term store saves each memory under a namespace such as `("rina", "facts")` for one member and `("lessons",)` for shared lessons. That keeps personal facts and shared lessons apart by design. `store.put` also takes a `ttl` in minutes so each kind of fact can expire on its own schedule. The rules for what to save and when to promote a lesson are still yours to write.

---

## 5. Memory or Other Changes

Memory solves some problems better than others.

| Problem | Best Fix |
|---|---|
| Repeated questions to the same user | User memory |
| A method that works better | Lesson memory |
| Wrong instructions for everyone | Prompt change |
| A skill the model lacks | Fine tuning |

---

## 6. Memory-Based Adaptation in Python

This example runs six visits by two members over forty one days. Without memory the agent asks every question every time and tries the slow lookup first. With memory it saves member facts and a lesson about loan status. The lesson is used only after two wins. Branch and channel expire after 30 days while language stays.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
VISITS = [
    (1, "Rina", "loan status"),
    (2, "Rina", "loan status"),
    (3, "Dipen", "loan status"),
    (4, "Rina", "passbook"),
    (40, "Rina", "loan status"),
    (41, "Dipen", "passbook"),
]

USER_TRUTH = {
    "Rina": {"language": "Assamese", "channel": "SMS", "branch": "Nalbari town"},
    "Dipen": {"language": "Bodo", "channel": "call", "branch": "Barama"},
}
TTL_DAYS = {"language": None, "channel": 30, "branch": 30}


class Memory:
    def __init__(self):
        self.user = {}
        self.lessons = {}

    def recall(self, name, day):
        facts = self.user.get(name, {})
        fresh = {k: v for k, (v, saved) in facts.items() if TTL_DAYS[k] is None or day - saved <= TTL_DAYS[k]}
        expired = sorted(set(facts) - set(fresh))
        return fresh, expired

    def remember(self, name, key, value, day):
        self.user.setdefault(name, {})[key] = (value, day)

    def learn(self, topic, tip):
        self.lessons.setdefault(topic, {"tip": tip, "wins": 0})
        self.lessons[topic]["wins"] += 1

    def tip(self, topic):
        lesson = self.lessons.get(topic)
        return lesson["tip"] if lesson and lesson["wins"] >= 2 else None


def handle(day, name, topic, memory):
    turns = 0
    asked = []
    known = {}
    expired = []
    if memory:
        known, expired = memory.recall(name, day)
    for key in ("language", "channel", "branch"):
        if key not in known:
            turns += 1
            asked.append(key)
            if memory:
                memory.remember(name, key, USER_TRUTH[name][key], day)
    tip = memory.tip(topic) if memory else None
    if topic == "loan status" and not tip:
        turns += 2
        asked.append("tried app lookup then branch")
    else:
        turns += 1
    if memory and topic == "loan status":
        memory.learn(topic, "ask the branch ledger directly")
    return turns, asked, expired, tip


def main():
    for label, memory in (("No memory", None), ("With memory", Memory())):
        print(label)
        total = 0
        for day, name, topic in VISITS:
            turns, asked, expired, tip = handle(day, name, topic, memory)
            total += turns
            extra = []
            if expired:
                extra.append(f"expired {expired}")
            if tip:
                extra.append(f"used lesson '{tip}'")
            print(f"  day {day:>2}  {name:<5}  {topic:<11}  turns {turns}  asked {asked} {' '.join(extra)}")
        print(f"  total turns {total}")
        print()


main()
```

### 6.2 What You Will See

Save the file as memory_adaptation.py and run `python memory_adaptation.py`.

```text
No memory
  day  1  Rina   loan status  turns 5  asked ['language', 'channel', 'branch', 'tried app lookup then branch'] 
  day  2  Rina   loan status  turns 5  asked ['language', 'channel', 'branch', 'tried app lookup then branch'] 
  day  3  Dipen  loan status  turns 5  asked ['language', 'channel', 'branch', 'tried app lookup then branch'] 
  day  4  Rina   passbook     turns 4  asked ['language', 'channel', 'branch'] 
  day 40  Rina   loan status  turns 5  asked ['language', 'channel', 'branch', 'tried app lookup then branch'] 
  day 41  Dipen  passbook     turns 4  asked ['language', 'channel', 'branch'] 
  total turns 28

With memory
  day  1  Rina   loan status  turns 5  asked ['language', 'channel', 'branch', 'tried app lookup then branch'] 
  day  2  Rina   loan status  turns 2  asked ['tried app lookup then branch'] 
  day  3  Dipen  loan status  turns 4  asked ['language', 'channel', 'branch'] used lesson 'ask the branch ledger directly'
  day  4  Rina   passbook     turns 1  asked [] 
  day 40  Rina   loan status  turns 3  asked ['channel', 'branch'] expired ['branch', 'channel'] used lesson 'ask the branch ledger directly'
  day 41  Dipen  passbook     turns 3  asked ['channel', 'branch'] expired ['branch', 'channel']
  total turns 18
```

### 6.3 How the Code Works

1. **Memory.recall.** Returns facts that have not expired and names the ones that have.
2. **Memory.remember.** Saves a fact with the day it was learned.
3. **Memory.learn and tip.** Count wins for a lesson and offer it after two.
4. **handle.** Asks only for missing facts and skips the slow path when a lesson exists.
5. **main.** Runs the same visits with and without memory.

Look at day four. With memory Rina needed one turn instead of four. On day three Dipen was new so his facts were asked but the loan lesson already saved one turn by skipping the failed app lookup. On day forty Rina's branch and channel had expired so only those were asked again. Total turns fell from 28 to 18.

### 6.4 Try These Changes Yourself

1. Add a forget request for Rina on day 5 and see day 40.
2. Make lessons need three wins and count the turns.
3. Change Rina's branch on day 40 and keep the new value.

---

## 7. Common Mistakes

These mistakes make memory a burden instead of a help.

### 7.1 Mistakes Teams Make

- Keeping every memory forever.
- Mixing personal facts into shared lessons.
- Promoting a lesson after one lucky result.
- No way for users to see or delete memories.
- Trusting an old fact over a new statement.
- Using memory to fix problems that need a prompt change.

> **Golden Rule**
> 
> Give each kind of memory its own expiry. A language rarely changes but a branch or phone number can change any month.

---

## 8. Interview Questions

These questions check whether you understand memory-based adaptation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What changes in memory-based adaptation? | Stored knowledge and not the model. |
| What is lesson memory? | Notes about what worked across many tasks. |
| Why expire memories? | Facts go stale and stale facts mislead. |
| When should a pattern become a lesson? | After it has worked several times. |
| What privacy rule applies? | Users can see and delete their memories. |
| Why is memory easy to undo? | Deleting a record reverses the change. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Remember user facts to skip repeat questions.
- Save lessons that worked several times.
- Expire memories by kind.
- Keep personal facts out of shared lessons.
- Let users see and delete memories.

### 9.2 What Comes Next

Some problems need a better prompt and not more memory. The next lesson **Prompt Optimization** covers improving prompts in a measured way.

