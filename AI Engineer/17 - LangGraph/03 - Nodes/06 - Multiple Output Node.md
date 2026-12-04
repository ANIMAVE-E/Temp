# Multiple Output Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/multiple-output-node

Every node example so far returned just one changed field. A node can return several fields at once in a single return statement. This fits whenever one unit of work naturally produces more than one result.

This is not a special feature that needs extra setup. A node always returns a dict and a dict can hold as many keys as you need. Returning several fields is simply using the same mechanism fully.

![One node running returning several fields at once all updated together](../images/multiple-output-node/1786064342339-509182031.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a text analysis graph had one node that computed both a sentiment score and a category label from the same input text. Splitting this into two nodes would have meant reading and cleaning the text twice. So they returned both fields from one node.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing every field update into its own node means repeating the same underlying computation several times. That wastes time and money when the work involves a model call or a slow lookup.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Returning several fields from one node avoids repeated work when the results come from the same computation.

---

## 2. Core Concepts

### 2.1 A dict can hold any number of keys

A node's return value is just a Python dict. Adding a second or third or fourth key works exactly like adding the first.

### 2.2 When multiple outputs make sense

Multiple outputs fit when one computation produces several related results. They do not fit when unrelated work is squeezed into one node just to have fewer nodes.

### 2.3 Each field still merges independently

Every returned field goes through the same key by key merge from the State Merge topic. A field with a reducer such as operator.add is appended to. A field without one is replaced. Fields the node does not return keep their old values.

### 2.4 Avoid overloading a single node

Multiple outputs should still come from one coherent unit of work. A node returning many unrelated fields is usually a sign it should be split into focused nodes.

### 2.5 Returned keys must match the state schema

LangGraph only merges keys that exist in the state schema. A key with a spelling mistake such as wordcount instead of word_count is silently dropped. The graph keeps running and the real field keeps its old value. With several outputs in one dict this is the most common bug.

| Situation | Recommended Approach |
|---|---|
| Two results from the same analysis | One node with multiple outputs |
| Two results from unrelated work | Two separate focused nodes |
| Several fields extracted by one model call | One node with multiple outputs using structured output from Module 19 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow returning multiple fields**
> 
> - Do the node's core computation once.
> - Pick out every result value this computation produces.
> - Build one dict containing all of these result fields.
> - Return that dict and let LangGraph merge each field on its own.

![A return statement holding multiple fields field_one and field_two in one dict](../images/multiple-output-node/1786064344405-10338672.png)

---

## 4. Architecture & System Design

### 4.1 One field or many same mechanism

Whether a node returns one field or several the mechanism is the same. A single dict is merged key by key into state.

![Choosing one field or many both handled through the same single dict return mechanism](../images/multiple-output-node/1786064345991-225812998.png)

---

## 5. Examples

### 5.1 A simple example

A node that computes the highest and lowest and average marks from one list and returns all three in one dict.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    marks: list
    highest: int
    lowest: int
    average: float

def score_stats(state: State) -> dict:
    marks = state["marks"]
    return {
        "highest": max(marks),
        "lowest": min(marks),
        "average": round(sum(marks) / len(marks), 1),
    }

builder = StateGraph(State)
builder.add_node("score_stats", score_stats)
builder.add_edge(START, "score_stats")
builder.add_edge("score_stats", END)

graph = builder.compile()
print(graph.invoke({"marks": [72, 88, 95, 64], "highest": 0, "lowest": 0, "average": 0.0}))
```

```text
{'marks': [72, 88, 95, 64], 'highest': 95, 'lowest': 64, 'average': 79.8}
```

### 5.2 A slightly bigger example

A node that reads a review once and returns a sentiment label and a confidence score and a category. Three related fields come from one pass over the text. Simple keyword rules keep it runnable without a model.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

POSITIVE = {"great", "fast", "love", "good"}
NEGATIVE = {"late", "broken", "bad", "refund"}
CATEGORIES = {"delivery": "logistics", "late": "logistics", "refund": "payments", "upi": "payments"}

class State(TypedDict):
    review: str
    sentiment: str
    confidence: float
    category: str

def analyse_review(state: State) -> dict:
    words = state["review"].lower().replace(".", "").split()
    pos = sum(word in POSITIVE for word in words)
    neg = sum(word in NEGATIVE for word in words)
    total = pos + neg
    sentiment = "positive" if pos > neg else "negative" if neg > pos else "neutral"
    confidence = round(max(pos, neg) / total, 2) if total else 0.0
    category = next((CATEGORIES[word] for word in words if word in CATEGORIES), "general")
    return {"sentiment": sentiment, "confidence": confidence, "category": category}

builder = StateGraph(State)
builder.add_node("analyse_review", analyse_review)
builder.add_edge(START, "analyse_review")
builder.add_edge("analyse_review", END)

graph = builder.compile()
result = graph.invoke({
    "review": "Delivery was late and the box was broken. Good product though.",
    "sentiment": "", "confidence": 0.0, "category": "",
})
print(result["sentiment"], result["confidence"], result["category"])
```

```text
negative 0.67 logistics
```

Two negative words and one positive word give a negative label with confidence 2 out of 3. The first category word found is delivery so the category is logistics.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A resume screening graph had one node that parsed the resume text once. It extracted the candidate's years of experience and main skill area and education level and returned all three as one multi field update.

---

## 6. Code Implementation

A node computing both the character count and the word count from the same input and returning both together.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    char_count: int
    word_count: int

def analyze_text(state: State) -> dict:
    text = state["text"]
    return {
        "char_count": len(text),
        "word_count": len(text.split()),
    }

builder = StateGraph(State)
builder.add_node("analyze_text", analyze_text)
builder.add_edge(START, "analyze_text")
builder.add_edge("analyze_text", END)

graph = builder.compile()
result = graph.invoke({"text": "LangGraph handles complex workflows", "char_count": 0, "word_count": 0})
print(result)
```

```text
{'text': 'LangGraph handles complex workflows', 'char_count': 35, 'word_count': 4}
```

---

## 7. Libraries & Ecosystem

- Standard Python dict literals are the only mechanism needed for multiple outputs.
- LangGraph StateGraph merges every returned key on its own however many there are.
- TypedDict or Pydantic define all the fields a multi output node can fill.
- A chat model's with_structured_output method returns several typed fields from one model call. Module 19 covers it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids running the same underlying computation again in separate nodes.
- Keeps related results grouped together in the graph's structure.
- Needs no extra syntax. It is just a dict with more than one key.

### 8.2 Limitations

- Using this pattern for unrelated fields makes a node harder to understand and test.
- A multi output node can grow into a large unfocused function if it is not kept disciplined.
- A misspelt key is silently ignored as shown in section 12. More keys means more chances for this mistake.

### 8.3 Alternatives to consider

When outputs come from unrelated computations split them into separate simple nodes as covered earlier in this module. Each node then stays focused and easy to test.

---

## 9. Best Practices

- Only return multiple fields when they come from the same underlying computation.
- Keep the number of fields one node returns reasonable. Split the node if it loses focus.
- Name each returned field exactly as it appears in the state schema because a misspelt key is dropped without any error.

---

## 10. Real Company Usage

Extraction steps are the most common place for this pattern. Parsing a document or a form once and returning every extracted field together is cheaper than parsing it again for each field.

When a step calls a model it is especially worth returning everything that one call produced. A second node asking the model for a related field would double the cost and latency.

In code review a multi output node is usually checked for one thing. Are all its returned fields really related or has the node grown to do too much.

---

## 11. Hands-on Project

Here is a working graph with a node that extracts three related fields from one parsing step. It reads quantities and looks up prices from a small price list in rupees.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

PRICES = {"mug": 249, "plate": 199, "bowl": 149}

class State(TypedDict):
    order_text: str
    item_count: int
    total_price: int
    is_rush: bool

def parse_order(state: State) -> dict:
    text = state["order_text"].lower()
    item_count = 0
    total_price = 0
    for part in text.split(","):
        words = part.split()
        if len(words) >= 2 and words[0].isdigit():
            quantity = int(words[0])
            item = words[1].rstrip("s")
            item_count += quantity
            total_price += quantity * PRICES.get(item, 0)
    is_rush = "urgent" in text or "rush" in text
    return {
        "item_count": item_count,
        "total_price": total_price,
        "is_rush": is_rush,
    }

builder = StateGraph(State)
builder.add_node("parse_order", parse_order)
builder.add_edge(START, "parse_order")
builder.add_edge("parse_order", END)

graph = builder.compile()
result = graph.invoke({
    "order_text": "2 mugs, 1 plate, rush delivery please",
    "item_count": 0,
    "total_price": 0,
    "is_rush": False,
})
print(result)
```

Run this script and check the printed result. The node found 2 mugs and 1 plate so item_count is 3 and total_price is 2 x 249 + 199 = 697 rupees. The word rush set is_rush to True. All three fields came from parsing the same text once which is exactly where a multi output node fits.

```text
{'order_text': '2 mugs, 1 plate, rush delivery please', 'item_count': 3, 'total_price': 697, 'is_rush': True}
```

---

## 12. Production Tips & Debugging

- If the fields of a multi output node stop feeling related split it into separate nodes.
- Print the full returned dict during development to confirm every expected field is present.
- LangGraph ignores a returned key that is not in the state schema. It does not raise an error. Check key names carefully as the example below shows.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    word_count: int

def count_words(state: State) -> dict:
    return {"wordcount": len(state["text"].split())}

builder = StateGraph(State)
builder.add_node("count_words", count_words)
builder.add_edge(START, "count_words")
builder.add_edge("count_words", END)

graph = builder.compile()
print(graph.invoke({"text": "one two three", "word_count": 0}))
```

```text
{'text': 'one two three', 'word_count': 0}
```

The node returned wordcount but the schema field is word_count. No error was raised and word_count stayed 0.

> **Common mistake**
> 
> Bundling unrelated fields into one node's return value just to reduce the node count. Split them into focused single purpose nodes as the Simple Node topic recommends.

---

## 13. Summary

A node can return multiple fields in one dict whenever they come from the same underlying computation. This avoids repeated work.

- Each returned field still merges on its own following the rules from State Merge.
- Keep multi output nodes focused on one coherent unit of work and not a dumping ground for unrelated fields.
- The next topic Error Handling Node covers what to do when a node's work fails partway through.

