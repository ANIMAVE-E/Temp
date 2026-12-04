# Fan-Out

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/fan-out

Parallel Nodes showed why running independent work at the same time saves wall clock time. Fan-out is the name for the shape itself. One node finishes and the graph branches into several paths that run in the same step. You have already met both building blocks in Module 4 as Parallel Edge and Dynamic Edge. This lesson puts them side by side and shows when to pick each one.

Fan-out comes in two flavours. A fixed fan-out has a small number of branches that you know while writing the code and you wire them with plain edges. A dynamic fan-out uses Send when the number of branches is only known at runtime.

![One node branching out into branch one branch two and branch three](../images/fan-out/1786087660008-662471902.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An e-commerce support team in Bengaluru had to run the same sentiment check on every review attached to an order. Some orders had three reviews and some had thirty. A fixed fan-out with three hardcoded branches could not handle the bigger orders. A dynamic fan-out with Send created exactly one branch per review on every request.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A workflow that must process a number of independent items that is not known in advance cannot be written as a fixed set of hardcoded parallel edges. Running the items one after another in a loop works but makes the user wait for the sum of all the item times.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Fan-out in both its fixed and dynamic forms is how a LangGraph graph splits one node's completion into several parallel branches. The total time then becomes roughly the time of the slowest branch instead of the sum of all of them.

---

## 2. Core Concepts

### 2.1 Fixed fan-out with plain edges

When the number of parallel branches is small and known you call add_edge several times from the same source node. This is the Parallel Edge pattern from Module 4. Each target node runs in the same superstep and each one can do different work. A weather lookup and a traffic lookup can run side by side for example.

### 2.2 Dynamic fan-out with Send

When the number of branches depends on runtime data such as the length of a list you use Send from the Dynamic Edge topic in Module 4. A routing function returns a list of Send objects. Each Send names a target node and carries its own private input. LangGraph runs one task per Send in the same superstep.

### 2.3 Dynamic branches usually share one worker node

In a dynamic fan-out every branch usually runs the same worker node with a different input. Fixed fan-out is different. Its branches are often separate nodes that do different jobs on the same state. Both are fan-out because both split one point in the graph into parallel work.

### 2.4 Fan-out always needs a corresponding fan-in

Spreading work out almost always means you need to bring the results back together later. That step is fan-in and it is the next topic. Without a reducer on the shared key parallel branches that write to the same key in the same step raise an InvalidUpdateError.

| Fan-Out Style | How You Wire It | Best Fit |
|---|---|---|
| Fixed plain edges | Several add_edge calls from one source | A small known set of different jobs |
| Dynamic using Send | A routing function returning a list of Send objects | A variable number of similar items known only at runtime |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a fan-out style**
> 
> - Determine whether the number of parallel branches is fixed and known or variable at runtime.
> - For a fixed known count wire plain add_edge calls from the source node.
> - For a variable count write a router returning a list of Send objects.
> - Design the worker node to handle one unit of work run once per branch.

![Fixed fan-out a known small number of branches versus dynamic fan-out Send computing a runtime-determined number](../images/fan-out/1786087662328-338723117.png)

---

## 4. Architecture & System Design

### 4.1 The worker node's input and output

Whether fixed or dynamic a good fan-out worker processes exactly one unit of work. This follows the single responsibility advice from the Simple Node topic in Module 3. In a dynamic fan-out the worker receives the Send payload as its input and not the full graph state. So put every value the worker needs inside that payload.

---

## 5. Examples

### 5.1 A simple example

A fixed fan-out with three known lookups for a city. Each lookup is its own node and all three append to one facts list through an operator.add reducer.

```python
from typing import TypedDict, Annotated
import operator
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    city: str
    facts: Annotated[list, operator.add]

def get_weather(state: State) -> dict:
    return {"facts": [f"weather in {state['city']}: 31 C"]}

def get_traffic(state: State) -> dict:
    return {"facts": [f"traffic in {state['city']}: heavy"]}

def get_events(state: State) -> dict:
    return {"facts": [f"events in {state['city']}: 2 concerts"]}

builder = StateGraph(State)
builder.add_node("get_weather", get_weather)
builder.add_node("get_traffic", get_traffic)
builder.add_node("get_events", get_events)
for name in ["get_weather", "get_traffic", "get_events"]:
    builder.add_edge(START, name)
    builder.add_edge(name, END)

graph = builder.compile()
result = graph.invoke({"city": "Pune", "facts": []})
for fact in sorted(result["facts"]):
    print(fact)
```

Output:

```text
events in Pune: 2 concerts
traffic in Pune: heavy
weather in Pune: 31 C
```

### 5.2 A slightly bigger example

A dynamic fan-out that drafts one reply per support ticket. Each Send carries the ticket and the shared language setting because the worker cannot see the parent state. The max_concurrency setting in the config caps how many branches run at once.

```python
from typing import TypedDict, Annotated
import operator
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    language: str
    tickets: list
    replies: Annotated[list, operator.add]

class TicketTask(TypedDict):
    ticket: str
    language: str

def plan_replies(state: State) -> list[Send]:
    return [
        Send("draft_reply", {"ticket": t, "language": state["language"]})
        for t in state["tickets"]
    ]

def draft_reply(task: TicketTask) -> dict:
    reply = f"[{task['language']}] We are looking into: {task['ticket']}"
    return {"replies": [reply]}

builder = StateGraph(State)
builder.add_node("draft_reply", draft_reply)
builder.add_conditional_edges(START, plan_replies, ["draft_reply"])
builder.add_edge("draft_reply", END)
graph = builder.compile()

tickets = ["UPI payment failed", "Order not delivered", "Wrong size sent", "Refund status"]
result = graph.invoke(
    {"language": "en", "tickets": tickets, "replies": []},
    config={"max_concurrency": 2},
)
print(len(result["replies"]))
for r in result["replies"]:
    print(r)
```

Output:

```text
4
[en] We are looking into: UPI payment failed
[en] We are looking into: Order not delivered
[en] We are looking into: Wrong size sent
[en] We are looking into: Refund status
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A batch content moderation job can fan out with Send across every post in a batch. The same moderation node runs once per post so the graph code stays the same whether the batch has five posts or five hundred. A max_concurrency cap keeps the model provider's rate limit safe on the big batches.

---

## 6. Code Implementation

A dynamic fan-out using Send. It scores a runtime list of reviews with the same worker node and collects the results through an operator.add reducer.

```python
from typing import TypedDict, Annotated
import operator
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    reviews: list
    scores: Annotated[list, operator.add]

def fan_out_reviews(state: State) -> list[Send]:
    return [Send("score_review", {"review": r}) for r in state["reviews"]]

def score_review(state: dict) -> dict:
    score = len(state["review"]) % 5 + 1
    return {"scores": [{"review": state["review"], "score": score}]}

builder = StateGraph(State)
builder.add_node("score_review", score_review)
builder.add_conditional_edges(START, fan_out_reviews, ["score_review"])
builder.add_edge("score_review", END)

graph = builder.compile()
result = graph.invoke({
    "reviews": ["Great product", "Terrible experience overall", "Just okay, nothing special"],
    "scores": [],
})
for entry in result["scores"]:
    print(entry)
```

Output:

```text
{'review': 'Great product', 'score': 4}
{'review': 'Terrible experience overall', 'score': 3}
{'review': 'Just okay, nothing special', 'score': 2}
```

The score is a toy formula based on text length so the example runs without an API key. In a real graph score_review would call a model.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph supports both fixed fan-out with several add_edge calls and dynamic fan-out with Send.
- langgraph.types.Send is the object that creates one runtime branch. Older code imports it from langgraph.constants which is now deprecated.
- operator.add or a custom reducer collects results from every parallel branch into one key.
- The max_concurrency key in the run config limits how many branches execute at the same time.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fixed fan-out is simple and readable for a small known set of parallel jobs.
- Dynamic fan-out scales to whatever number of items a run needs to process.
- Dynamic fan-out reuses one worker node for every branch so there is no duplicated code.

### 8.2 Limitations

- A very large dynamic fan-out can start hundreds of branches at once. Cap it with max_concurrency to protect rate limits and memory.
- Picking fixed fan-out for work that is really variable forces awkward and rigid code.
- If one branch raises an error the whole superstep fails. Handle expected errors inside the worker if other branches should still count.

### 8.3 Alternatives to consider

If the items depend on each other a plain sequential loop or a chain of nodes is the right choice instead of fan-out. Whatever you choose fan-out needs a matching way to bring results back together. That is Fan-In the next topic in this module.

---

## 9. Best Practices

- Choose fixed fan-out for a small stable set of different jobs and dynamic fan-out for a variable list of similar items.
- Keep the worker focused on exactly one unit of work.
- Put every value a Send worker needs inside its payload.
- Set max_concurrency on runs that can fan out widely.

---

## 10. Real Company Usage

Batch processing jobs such as content moderation bulk data enrichment and research agents that split a question into sub-questions commonly use dynamic fan-out. The LangGraph documentation uses this exact map-reduce pattern with Send for generating one item per subject and then picking the best one.

Teams that fan out over large inputs usually add a concurrency cap so a single big request cannot open hundreds of simultaneous model calls.

Fixed fan-out stays common for graphs with a small stable set of independent checks or lookups that never change in count.

---

## 11. Hands-on Project

Here is a working fixed fan-out. Three independent checks run on the same text in parallel. Compare it with the dynamic example above where the number of branches came from the data.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    has_profanity: bool
    has_spam_link: bool
    is_too_short: bool

def check_profanity(state: State) -> dict:
    return {"has_profanity": "badword" in state["text"].lower()}

def check_spam_link(state: State) -> dict:
    return {"has_spam_link": "http://" in state["text"]}

def check_length(state: State) -> dict:
    return {"is_too_short": len(state["text"]) < 10}

builder = StateGraph(State)
builder.add_node("check_profanity", check_profanity)
builder.add_node("check_spam_link", check_spam_link)
builder.add_node("check_length", check_length)
builder.add_edge(START, "check_profanity")
builder.add_edge(START, "check_spam_link")
builder.add_edge(START, "check_length")
builder.add_edge("check_profanity", END)
builder.add_edge("check_spam_link", END)
builder.add_edge("check_length", END)

graph = builder.compile()
result = graph.invoke({
    "text": "Check out my site http://example.com",
    "has_profanity": False, "has_spam_link": False, "is_too_short": False,
})
print(result)
```

Output:

```text
{'text': 'Check out my site http://example.com', 'has_profanity': False, 'has_spam_link': True, 'is_too_short': False}
```

Three independent checks fan out from START and run in the same superstep. Each check writes to its own field so no reducer is needed. Only the spam link check is True because the text contains an http link and is longer than ten characters.

---

## 12. Production Tips & Debugging

- Use fixed fan-out for a known stable count and skip Send in that simple case.
- Set max_concurrency for runs that can fan out over large inputs.
- Test with the smallest and the largest realistic input sizes including an empty list which creates zero branches.
- If parallel branches write the same key without a reducer LangGraph raises InvalidUpdateError. Add a reducer or give each branch its own key.

> **Common mistake**
> 
> Using a fixed hardcoded fan-out for work that varies in count. The design either wastes unused branches or breaks when more items arrive than the hardcoded maximum. Dynamic fan-out with Send handles any count.

---

## 13. Summary

Fan-out splits one node's completion into several parallel branches. Use plain edges for a small known count and Send for a count decided at runtime.

- Dynamic fan-out reuses one worker node and passes each branch its own payload.
- Fixed fan-out branches can run different nodes on the same state.
- Use a reducer when branches write to the same key and cap wide runs with max_concurrency.
- The next topic Fan-In covers bringing the parallel branches back together.

