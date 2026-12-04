# Interrupts and Human Approval

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-interrupts-and-human-approval

Some steps should never happen without a person saying yes. Large discounts and refunds and payments and messages to many customers all fall in this group. Telling the model in a prompt to ask first is not enough because nothing forces it to stop. An agent needs a real pause in its code. The run should stop and wait as long as it takes and then carry on with what was decided. LangGraph builds this pause on top of checkpoints and calls it an interrupt.

![draft_quote leads to an approval node that checks whether the discount is above 5 percent. If not the quote is sent. If so an interrupt pauses the run. A Command with resume carries the manager's approve or edit or reject back into the approval node. A rejection ends the run](../images/aad-interrupts-and-human-approval/overview.png)

*Small discounts pass straight through. Large ones pause until a manager answers.*

This lesson shows how to pause a LangGraph run for human approval and resume it with the answer. You will learn how approve and edit and reject flow back into the graph. You will also learn the one surprising rule about interrupted nodes. At the end you will run a granite quote agent in Python with two quotes waiting overnight for a manager.

---

## 1. Understanding Interrupts

These words describe how a graph waits for a person.

- **Interrupt:** A call inside a node that pauses the run and sends a question to the outside world.
- **Interrupt payload:** The data shown to the person such as the question and the amounts.
- **Resume:** Calling the graph again with a Command that carries the person's answer.
- **Approve and edit and reject:** The three usual answers. Edit changes a value before the action goes ahead.
- **Static interrupt:** A pause set when compiling the graph before or after named nodes. Useful for debugging.

> 💡 **Think of It Like This**
> 
> Think of a granite yard in Khammam. A sales clerk prepares a quote. If the discount is small the clerk sends it straight away. If it is large the clerk puts the quote file on the owner's desk and moves on to other work.
> 
> The owner reads it next morning and writes approved or approved at 8 percent or rejected on the file. The clerk picks it up and carries on from that note.
> 
> **Putting the file on the owner's desk is the interrupt. The file waiting overnight is the paused run saved by a checkpoint. The owner's note is the resume value.**

---

## 2. A Real Story: The Discount Nobody Approved

Khammam district quarries black granite that is cut and polished for buyers in India and abroad. Export quotes are large and margins are thin.

### 2.1 The Setup

A granite exporter in Khammam runs a quote agent. Its prompt said that discounts above 5 percent need the owner's approval and that it should ask before sending such quotes.

### 2.2 What Went Wrong

A Dubai importer asked for 12,000 square feet with 12 percent off. The model decided the buyer was important and sent the quote at once. Nothing in the code made it stop. The owner Venkat Rao found out when the purchase order arrived. That discount cost the firm about Rs 1.5 lakh of margin on one order.

![A quote chat. A Dubai importer asks for 12,000 square feet of black galaxy granite at 12 percent off. The agent sends the quote at once. Alerts say no manager saw it though the limit without approval is 5 percent and the firm lost about Rs 1.5 lakh of margin](../images/aad-interrupts-and-human-approval/quote-chat.png)

*The approval rule was only a line in the prompt. Nothing made the agent stop.*

### 2.3 A Real Pause

The team rebuilt the approval step as a node that calls interrupt for large discounts.

> 💡 **Step by Step**
> 
> - draft_quote prepares the quote and approval checks the discount.
> - A 4 percent discount passes straight through and the quote is sent.
> - A 12 percent discount calls interrupt with a question for the owner. The run pauses and its state is saved.
> - The owner sees the waiting quotes in a dashboard the next morning.
> - For the Dubai quote he approves at 8 percent. The run resumes and sends the quote at 8 percent.
> - For a Chennai quote at 15 percent he rejects it. The run ends without sending anything.

---

## 3. How an Interrupt Works

An interrupt needs a checkpointer and a thread ID because the paused run has to be saved somewhere.

| Step | What You Write | What Happens |
|---|---|---|
| Pause | interrupt with a payload inside a node | The run stops and the payload is returned under __interrupt__ |
| Wait | Nothing | The state sits in the checkpointer for as long as needed |
| Show | Read the payload from the result or from get_state | Your app shows the question to a person |
| Resume | invoke with Command resume and the same thread ID | interrupt returns the person's answer inside the node |

The answer can be any value. A simple yes or no works. A dictionary with an action and edited values works better because it covers approve and edit and reject in one shape.

> **Golden Rule**
> 
> Put every risky action behind an interrupt in code. A prompt that asks the model to seek approval is not a control.

---

## 4. The Node Runs Again on Resume

One rule surprises almost everyone. When a run resumes the interrupted node starts again from its first line. The interrupt call then returns the answer instead of pausing.

![On the first call the node starts and reaches the interrupt. The run is paused and saved. On resume the node starts again from line one and the interrupt now returns the manager's answer](../images/aad-interrupts-and-human-approval/rerun.png)

*Everything before the interrupt in a node runs twice. Keep it free of side effects.*

- **Keep side effects after the interrupt:** Sending an email or charging money before the interrupt would happen twice.
- **Or move them to the next node:** The node with the interrupt only decides. The next node acts.
- **Keep the code before it cheap:** It will run again on every resume.
- **Keep interrupt calls in a fixed order:** If one node calls interrupt more than once LangGraph matches each resume value to the calls by their position. Adding or skipping a call between the pause and the resume gives an answer to the wrong question.
- **Do not catch the pause:** interrupt works by raising a special exception. A try block with a bare except around it swallows the pause so catch only the errors you expect.

In the code a counter shows the approval node started five times for three quotes. The two quotes that paused each started once before the pause and once on resume.

> **Golden Rule**
> 
> Treat every line before an interrupt as code that will run twice. Never send or charge or book there.

---

## 5. Designing the Approval Experience

The pause is only half the work. The person must be able to answer quickly and safely.

- **Show enough to decide:** The buyer and the quantity and the discount and the margin left.
- **Offer edit as well as yes and no:** Approving at 8 percent was the most useful answer in the story.
- **Record who decided:** Save the approver and the time with the answer.
- **Set a deadline:** A quote waiting too long should remind the owner or expire.
- **Tell the customer:** Let them know the quote is being reviewed so they are not left waiting in silence.

---

## 6. Build an Approval Graph in Python

This example runs three granite quotes. One passes straight through and two pause for the owner. The next morning one is approved with an edit and one is rejected.

### 6.1 The Full Code

Install LangGraph with `pip install langgraph` on Python 3.10 or newer.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt

AUTO_LIMIT = 5
STARTS = {"approval": 0}


def inr(n):
    s = str(n)
    head, tail = s[:-3], s[-3:]
    parts = []
    while len(head) > 2:
        parts.insert(0, head[-2:])
        head = head[:-2]
    return ",".join(([head] if head else []) + parts + [tail])


class Quote(TypedDict):
    buyer: str
    sq_ft: int
    rate: int
    discount: int
    status: str
    log: Annotated[list, operator.add]


def draft_quote(s):
    return {"log": [f"draft {s['sq_ft']} sq ft at Rs {s['rate']} with {s['discount']} percent off"]}


def approval(s):
    STARTS["approval"] += 1
    if s["discount"] <= AUTO_LIMIT:
        return {"status": "auto approved", "log": ["discount within limit so no approval needed"]}
    decision = interrupt({"question": f"Approve {s['discount']} percent off for {s['buyer']}?", "sq_ft": s["sq_ft"]})
    if decision["action"] == "reject":
        return {"status": "rejected", "log": [f"manager rejected: {decision['reason']}"]}
    new_discount = decision.get("discount", s["discount"])
    return {"discount": new_discount, "status": "approved", "log": [f"manager approved at {new_discount} percent"]}


def route(s):
    return "send_quote" if s["status"] != "rejected" else END


def send_quote(s):
    total = s["sq_ft"] * s["rate"] * (100 - s["discount"]) // 100
    return {"log": [f"quote sent for Rs {inr(total)}"]}


g = StateGraph(Quote)
g.add_node("draft_quote", draft_quote)
g.add_node("approval", approval)
g.add_node("send_quote", send_quote)
g.add_edge(START, "draft_quote")
g.add_edge("draft_quote", "approval")
g.add_conditional_edges("approval", route, ["send_quote", END])
g.add_edge("send_quote", END)
app = g.compile(checkpointer=InMemorySaver())


def start(thread, buyer, sq_ft, discount):
    cfg = {"configurable": {"thread_id": thread}}
    out = app.invoke({"buyer": buyer, "sq_ft": sq_ft, "rate": 180, "discount": discount, "status": "", "log": []}, cfg)
    print(f"{thread} {buyer}")
    if "__interrupt__" in out:
        print(f"  paused: {out['__interrupt__'][0].value['question']}")
    else:
        print(f"  {out['log']}")
    return cfg


def resume(cfg, decision):
    out = app.invoke(Command(resume=decision), cfg)
    print(f"  manager said {decision['action']} -> {out['log'][1:]}")


start("Q-101", "Hyderabad builder", 2000, 4)
q2 = start("Q-102", "Dubai importer", 12000, 12)
q3 = start("Q-103", "Chennai trader", 5000, 15)
print()
print("Next morning the manager answers both waiting quotes")
resume(q2, {"action": "approve", "discount": 8})
resume(q3, {"action": "reject", "reason": "rate already below cost"})
print()
print(f"The approval node started {STARTS['approval']} times for 3 quotes because a resumed node runs again from its first line")
```

### 6.2 What You Will See

Save the file as `quote_approval.py` and run `python quote_approval.py`.

```text
Q-101 Hyderabad builder
  ['draft 2000 sq ft at Rs 180 with 4 percent off', 'discount within limit so no approval needed', 'quote sent for Rs 3,45,600']
Q-102 Dubai importer
  paused: Approve 12 percent off for Dubai importer?
Q-103 Chennai trader
  paused: Approve 15 percent off for Chennai trader?

Next morning the manager answers both waiting quotes
  manager said approve -> ['manager approved at 8 percent', 'quote sent for Rs 19,87,200']
  manager said reject -> ['manager rejected: rate already below cost']

The approval node started 5 times for 3 quotes because a resumed node runs again from its first line
```

### 6.3 How the Code Works

1. **approval.** Passes small discounts. For large ones it calls interrupt with a question and waits for a decision.
2. **The decision.** A dictionary with an action. Approve may carry a new discount and reject carries a reason.
3. **route.** Sends approved quotes to send_quote and ends rejected ones.
4. **start.** Runs a quote on its own thread and prints either the result or the waiting question.
5. **resume.** Invokes the same thread with Command resume and the decision.
6. **STARTS.** Counts how many times the approval node began running.

### 6.4 Try These Changes Yourself

1. Move the counter line below the interrupt and see how the count changes.
2. Add the approver's name to the decision and write it into the log.
3. Use get_state on a waiting thread to read the question instead of the invoke result.

---

## 7. Common Mistakes

Approval flows fail in ways that cost money or annoy the approver.

### 7.1 Mistakes Teams Make

- Relying on a prompt to make the model ask for approval.
- Using interrupts with no checkpointer so the paused run is lost.
- Sending or charging before the interrupt so it happens twice.
- Wrapping interrupt in a try block with a bare except so the pause never reaches LangGraph.
- Offering only approve and reject with no way to edit.
- Showing the approver too little to decide.
- Letting waiting runs sit forever with no reminder.

> **Golden Rule**
> 
> Every risky action needs three things. An interrupt in code and a checkpointer to hold the pause and a record of who approved it.

---

## 8. Interview Questions

These questions check whether you can add real human approval to an agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does LangGraph pause for a person? | A node calls interrupt and the run stops with its state saved by the checkpointer. |
| How is the run resumed? | invoke with a Command that carries the answer and the same thread ID. |
| What happens to the interrupted node on resume? | It runs again from its first line and interrupt returns the answer. |
| Why not just tell the model to ask first? | Nothing forces it to stop. Only code can guarantee the pause. |
| What should an approval answer contain? | An action such as approve or edit or reject with any changed values. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Interrupts pause a run in code until a person answers.
- They need a checkpointer and a thread ID.
- Resume with a Command that carries the answer.
- The interrupted node runs again so keep side effects after the interrupt.
- Offer approve and edit and reject and record who decided.

### 9.2 What Comes Next

LangGraph is one way to build agents. The next lesson **OpenAI Agents SDK** shows a lighter framework built around agents and tools and handoffs.

