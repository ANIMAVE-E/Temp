# Manual Review

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/manual-review

User Feedback covered refining output toward what a person wants. Manual review has a different purpose. It is a quality assurance checkpoint where a person looks for errors or made up facts or policy violations in automated output before it goes any further. It is not about style or direction.

It still uses interrupt and Command underneath but the mindset differs. A feedback loop assumes the output is roughly right and needs polish. A manual review assumes the output might be wrong and needs checking. That changes what goes into the payload and what the reviewer sends back and what happens to failed items.

![Automated output a reviewer checking for errors flagged issues corrected before anything ships](../images/manual-review/1786086896249-703042105.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team generating product descriptions found the model sometimes invented a feature the product did not have such as dishwasher safe for a hand wash only bottle. Prompt changes reduced this but did not remove it. They added a review step where a person compared each description against the product's fact sheet before publishing and the invented claims stopped reaching customers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Even a well designed LLM system sometimes produces a wrong answer. In some domains such as health advice or loan terms or legal text one wrong claim reaching a customer is costly or even unlawful.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Manual review puts a person between the model and the outside world exactly where an error would cause harm. It also produces labelled examples of failures that you can use to improve prompts and automated checks.

---

## 2. Core Concepts

### 2.1 Checking for correctness not preference

Manual review asks whether the output is correct and safe. User feedback asks whether it is the style and direction you want. Give the reviewer what they need to judge correctness such as the source facts or the retrieved documents and not just the generated text.

### 2.2 Reviewing everything versus sampling

When output volume is high reviewing every item may be impossible. Reviewing a sample catches systemic problems at a fraction of the cost. A common rule is to always review high risk categories and review a fixed percentage of the rest. Choose the sample with a hash of the item id rather than random.random(). The node re-runs on resume and a random draw would give a different answer the second time while a hash gives the same answer every time.

### 2.3 Flagging specific issues not just approve or reject

A useful review returns structured findings such as {"verdict": "fail", "issues": ["mutual funds cannot guarantee returns"]} rather than a bare pass or fail. The issues list tells the system exactly what to correct and gives you data to analyse later.

### 2.4 Feeding review findings back into the system

Beyond fixing one flagged item look for patterns across many reviews. If the same issue appears again and again fix the prompt or add an automated check such as an LLM as judge or a rule. Over time the human reviews fewer items because the system catches the common mistakes itself.

### 2.5 Keep generation and review in separate nodes

A paused node re-runs from its first line on resume. If one node calls the LLM and then calls interrupt the LLM writes a new answer on resume and the reviewer's verdict gets attached to text they never saw. Generate in one node and review in the next node so the reviewed text is saved in state before the pause.

| Review style | When to use | How to choose items |
|---|---|---|
| Review every item | Low volume or high stakes per item | All items go to the reviewer |
| Review a sample | High volume and lower stakes | Hash of item id below a set percentage |
| Risk based plus sample | Mixed content | Always review high risk categories and sample the rest |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a manual review checkpoint**
> 
> - Generate the output in its own node and save it in state.
> - Route the item to review if it is high risk or falls in the sample. Otherwise auto approve it.
> - In the review node call interrupt with the output and the source facts.
> - Resume with a structured verdict holding pass or fail and a list of issues.
> - Publish passed items. Block or send failed items to correction and record the issues.

---

## 4. Architecture & System Design

### 4.1 Full review versus sampled review

Reviewing everything is thorough but slow and expensive. Reviewing a sample catches most systemic issues at far lower cost. Most high-volume systems mix the two with full review for risky categories and sampling for the rest.

![Reviewing everything being expensive and slow versus reviewing a sample catching most issues far more cheaply](../images/manual-review/1786086899143-437991066.png)

---

## 5. Examples

### 5.1 A simple example

A product description is generated in one node and checked against its fact sheet in a separate review node. The code is in section 6.

### 5.2 A slightly bigger example

Risk based review combined with a stable 20 percent hash sample across six items. The code is in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial report summarisation tool sent every generated summary to a reviewer who checked each number against the source report. A small numeric error in a financial summary can mislead an investor so the team chose full review over sampling for this content.

---

## 6. Code Implementation

A review checkpoint that checks a generated description against its source facts. This block needs langchain-openai and an OPENAI_API_KEY.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

model = ChatOpenAI(model="gpt-4o-mini")


class State(TypedDict):
    product_name: str
    facts: str
    description: str
    review_status: str


def generate_description(state: State) -> dict:
    prompt = (
        f"Write a one-sentence product description for {state['product_name']}. "
        f"Use only these facts: {state['facts']}"
    )
    return {"description": model.invoke(prompt).content}


def review_description(state: State) -> dict:
    review = interrupt({
        "description": state["description"],
        "facts": state["facts"],
        "question": "Is every claim backed by the facts? Reply 'pass' or describe the issue.",
    })
    if review.strip().lower() == "pass":
        return {"review_status": "approved"}
    return {"review_status": f"flagged: {review}"}


builder = StateGraph(State)
builder.add_node("generate_description", generate_description)
builder.add_node("review_description", review_description)
builder.add_edge(START, "generate_description")
builder.add_edge("generate_description", "review_description")
builder.add_edge("review_description", END)

graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "review-1"}}
graph.invoke({
    "product_name": "EcoBottle 500ml",
    "facts": "steel body, keeps drinks cold 12 hours, hand wash only",
    "description": "",
    "review_status": "",
}, config=config)

result = graph.invoke(Command(resume="incorrectly claims it is dishwasher safe"), config=config)
print(result["review_status"])

```

The script prints flagged: incorrectly claims it is dishwasher safe. Because generation and review are separate nodes the description the reviewer judged is the same one saved in state. A reply of pass would print approved.

---

## 7. Libraries & Ecosystem

- langgraph.types.interrupt and Command for the pause and the verdict.
- Conditional edges for routing items to review or auto approval.
- Python's hashlib for a stable sample that gives the same answer when a node re-runs.
- Evaluation tools such as LangSmith annotation queues where reviewers label runs and the labels become datasets for later testing.
- A table or log of flagged issues for pattern analysis and prompt fixes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches errors before they have real consequences which matters most in high stakes domains.
- Structured issues give concrete detail for correction.
- Review findings become labelled data for improving prompts and automated checks.

### 8.2 Limitations

- Reviewing every item does not scale to high volume.
- Each review adds latency of minutes or hours which only high stakes justify.
- Reviewers get tired and miss errors. Rotate reviewers and keep each review small.

### 8.3 Alternatives to consider

Automated checks such as rules or an LLM as judge can screen items first and send only doubtful ones to a person. When the reviewer should fix the content directly rather than describe the problem read Editable State which is the next topic in this module.

---

## 9. Best Practices

- Keep generation and review in separate nodes.
- Use full review for high stakes content and a stable hash sample for high-volume lower stakes content.
- Show the reviewer the source facts next to the output.
- Capture structured issues and not just pass or fail.
- Track flagged issues over time and fix recurring ones in the prompt or with automated checks.

---

## 10. Real Company Usage

Medical and financial and legal content teams commonly require a qualified person to review generated text before it is used because the law and their own liability demand it.

LangSmith provides annotation queues where people review sampled production runs and score them. The scored runs then become evaluation datasets. This is the same sample then review then learn loop described in this topic.

Teams feed recurring flagged issues back into prompt changes and automated evaluators so the share of items that need a human goes down over time.

---

## 11. Hands-on Project

Here is a working review queue that always reviews medical and financial and legal items and reviews a stable 20 percent sample of everything else. It runs without any API key. The texts stand in for output that an earlier generation step produced.

```python
import hashlib
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

HIGH_RISK = {"medical", "financial", "legal"}
SAMPLE_PERCENT = 20


class State(TypedDict):
    item_id: str
    category: str
    text: str
    review_status: str
    issues: list


def in_sample(item_id: str) -> bool:
    bucket = int(hashlib.sha256(item_id.encode()).hexdigest(), 16) % 100
    return bucket < SAMPLE_PERCENT


def route_item(state: State) -> str:
    if state["category"] in HIGH_RISK or in_sample(state["item_id"]):
        return "manual_review"
    return "auto_approve"


def auto_approve(state: State) -> dict:
    return {"review_status": "auto-approved", "issues": []}


def manual_review(state: State) -> dict:
    verdict = interrupt({"item_id": state["item_id"], "text": state["text"]})
    if verdict["verdict"] == "pass":
        return {"review_status": "approved by reviewer", "issues": []}
    return {"review_status": "blocked", "issues": verdict["issues"]}


builder = StateGraph(State)
builder.add_node("auto_approve", auto_approve)
builder.add_node("manual_review", manual_review)
builder.add_conditional_edges(START, route_item, ["manual_review", "auto_approve"])
builder.add_edge("auto_approve", END)
builder.add_edge("manual_review", END)
graph = builder.compile(checkpointer=InMemorySaver())

items = [
    ("post-101", "recipe", "Poha cooks in 15 minutes."),
    ("post-102", "financial", "This fund guarantees 18 percent returns."),
    ("post-103", "travel", "Ooty is a hill station in Tamil Nadu."),
    ("post-104", "medical", "Paracetamol has no side effects at any dose."),
    ("post-105", "recipe", "Dosa batter needs overnight fermentation."),
    ("post-119", "travel", "Goa has beaches."),
]

reviewer_answers = {
    "post-102": {"verdict": "fail", "issues": ["mutual funds cannot guarantee returns"]},
    "post-104": {"verdict": "fail", "issues": ["overdose harms the liver"]},
}

for item_id, category, text in items:
    config = {"configurable": {"thread_id": item_id}}
    result = graph.invoke(
        {"item_id": item_id, "category": category, "text": text, "review_status": "", "issues": []},
        config,
    )
    if "__interrupt__" in result:
        answer = reviewer_answers.get(item_id, {"verdict": "pass", "issues": []})
        result = graph.invoke(Command(resume=answer), config)
    print(f"{item_id} ({category}): {result['review_status']} {result['issues']}")

# Output:
# post-101 (recipe): auto-approved []
# post-102 (financial): blocked ['mutual funds cannot guarantee returns']
# post-103 (travel): auto-approved []
# post-104 (medical): blocked ['overdose harms the liver']
# post-105 (recipe): auto-approved []
# post-119 (travel): approved by reviewer []
```

The two high risk items went to the reviewer and were blocked with specific issues. post-119 is a low risk travel item but its hash bucket falls under 20 so it was sampled and passed by the reviewer. The other three low risk items were auto approved. Run the script again and the same items are sampled because the hash does not change.

---

## 12. Production Tips & Debugging

- Write down clear criteria for which items get full review and which can be sampled.
- If a reviewer's verdict seems attached to the wrong text check for an LLM call before interrupt in the same node.
- If sampling picks different items on resume replace random draws with a hash of a stable id.
- Measure how long items wait for review and add reviewers or tighten the sample when the queue grows.

> **Common mistake**
> 
> Applying the same review effort to every item whatever its risk. That wastes reviewer time on harmless content or under-reviews dangerous content. Route by risk first and sample the rest.

---

## 13. Summary

Manual review is a quality assurance checkpoint where a person checks automated output for errors before it has real consequences.

- It checks correctness rather than style which is what user feedback shapes.
- Keep generation and review in separate nodes and return structured issues.
- Risk based routing plus a stable hash sample balances safety and cost.
- The next topic Editable State lets a reviewer edit the flagged content directly.

