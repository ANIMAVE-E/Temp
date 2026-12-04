# User Feedback

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/user-feedback

Approval Workflow covered a yes or no decision. User feedback is a different case. The person gives open-ended input such as specific comments on a draft and a node uses that input to improve the output instead of only deciding whether to proceed.

It uses the same interrupt and Command mechanism from the earlier topics. What changes is the shape of the data and the shape of the graph. The resume value carries free text and the graph usually loops through draft then feedback then revision more than once.

![A draft output paused for open-ended feedback free-form text not just yes or no](../images/user-feedback/1786086833407-80423543.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A marketing copy agent wrote a tagline and paused for the marketing lead's comments. The lead typed make it punchier and mention the Diwali discount. The agent used that exact comment to produce a revised tagline. A plain approve or reject could never have carried that instruction.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A yes or no answer cannot express this is close but change one thing. Without a feedback step the person either rejects and starts again or edits the output by hand outside the system and the agent never learns what was wanted.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> User feedback lets a person steer the agent in plain language. The agent improves its output in a few short rounds and the person stays in control of the final result.

---

## 2. Core Concepts

### 2.1 Pausing with the current draft for context

The interrupt payload should include the current draft itself so the person has something concrete to react to. Add the round number too so the UI can show how many revisions have happened.

### 2.2 Resuming with free-form input

Approval resumes with approve or reject. User feedback resumes with open text such as a comment or a correction or a specific request. Decide up front what an empty answer or the word done means. In this lesson both mean the person is happy and the loop should stop.

### 2.3 Generate in one node and ask in another

This is the most important design rule in this topic. A node re-runs from its first line when it is resumed. If the same node calls the LLM and then calls interrupt the LLM runs again on resume and writes a brand new draft. The feedback then gets applied to a draft the person never saw. Put the LLM call in a write node and the interrupt in a separate feedback node. The draft is saved in state before the pause so the revision works on exactly what the person read.

### 2.4 Iterating potentially multiple rounds

Feedback often loops through draft then feedback then revised draft and then more feedback. This is the Loop Edge pattern from Module 4 applied to a human in the loop. Every loop needs two exits. One exit is when the person says done and the other is a maximum number of rounds.

| Pattern | Resume value shape | What the graph does with it |
|---|---|---|
| Approval workflow | A fixed value like approve or reject | Branches to one of two paths |
| User feedback | Open-ended free text | Feeds it into an LLM to revise the output |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow gathering and using user feedback**
> 
> - A write node generates the first draft and saves it in state.
> - A feedback node calls interrupt with the draft and the round number.
> - Resume with Command carrying the person's comment.
> - If the comment is done or empty go to END. Otherwise a revise node uses the comment to produce a new draft.
> - Loop back to the feedback node until the person is done or the round limit is reached.

![A draft feedback on it a revised draft potentially looping back for more feedback](../images/user-feedback/1786086835886-893020668.png)

---

## 4. Architecture & System Design

### 4.1 User feedback versus approval workflow

Approval gathers a fixed decision and branches on it. User feedback gathers free text and feeds it into generation. Many real workflows use both. First a few rounds of feedback improve the draft and then a final approval gate publishes it.

![Approval workflow being binary versus user feedback being open-ended free-form input](../images/user-feedback/1786086838166-302825301.png)

---

## 5. Examples

### 5.1 A simple example

One round of draft then feedback then revision with the LLM call and the interrupt in separate nodes. The code is in section 6.

### 5.2 A slightly bigger example

A loop that allows several rounds of feedback and stops when the person says done or after three revisions. The code is in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A resume writing assistant generated a profile summary and paused for the job seeker's comments. Each comment such as highlight my Python work or make it less formal produced a new version. The loop stopped when the job seeker clicked Done or after five rounds and the last version was saved.

---

## 6. Code Implementation

One feedback round. This block needs langchain-openai and an OPENAI_API_KEY. The LLM text changes every run so no fixed output is shown.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

model = ChatOpenAI(model="gpt-4o-mini")


class State(TypedDict):
    topic: str
    draft: str
    feedback: str


def write_draft(state: State) -> dict:
    response = model.invoke(f"Write a one-sentence tagline about {state['topic']}")
    return {"draft": response.content}


def get_feedback(state: State) -> dict:
    feedback = interrupt({"draft": state["draft"], "question": "Any feedback to improve this?"})
    return {"feedback": feedback}


def revise_draft(state: State) -> dict:
    if not state["feedback"].strip():
        return {}
    prompt = (
        "Revise this tagline based on the feedback. Reply with the tagline only.\n"
        f"Tagline: {state['draft']}\nFeedback: {state['feedback']}"
    )
    return {"draft": model.invoke(prompt).content}


builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_node("get_feedback", get_feedback)
builder.add_node("revise_draft", revise_draft)
builder.add_edge(START, "write_draft")
builder.add_edge("write_draft", "get_feedback")
builder.add_edge("get_feedback", "revise_draft")
builder.add_edge("revise_draft", END)

graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "tagline-1"}}
paused = graph.invoke({"topic": "a filter coffee brand from Chikmagalur", "draft": "", "feedback": ""}, config=config)
print("Draft shown to the user:", paused["__interrupt__"][0].value["draft"])

result = graph.invoke(Command(resume="make it shorter and more energetic"), config=config)
print("Revised draft:", result["draft"])

```

The first invoke runs write_draft and pauses in get_feedback so the printed draft is exactly what was saved in state. On resume only get_feedback re-runs and it has no LLM call so the draft cannot change under the person's feet. revise_draft then uses the saved draft plus the comment. An empty comment keeps the draft as it is.

---

## 7. Libraries & Ecosystem

- langgraph.types.interrupt and Command applied here to open-ended input.
- Any LangChain chat model to revise the output from the person's feedback.
- Conditional edges for the Loop Edge pattern from Module 4 when feedback runs for several rounds.
- A checkpointer from Module 11 because people often take minutes or hours to reply.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Captures specific human input that approve or reject cannot express.
- Lets an agent improve its output toward what the person actually wants.
- Reuses the same interrupt and Command mechanism with richer data.

### 8.2 Limitations

- Free text is harder to validate than a fixed value. Vague feedback like make it better gives the LLM little to work with.
- A loop without a maximum round count can run for ever as Module 4's Loop Edge topic warned.
- Each round costs an LLM call so long loops add cost and latency.

### 8.3 Alternatives to consider

If the person prefers to fix the text themselves let them send the edited draft as the resume value and write it straight into state. Editable State later in this module covers that. For a review that checks output for errors rather than improving it read Manual Review which is the next topic in this module.

---

## 9. Best Practices

- Keep the LLM call and the interrupt call in different nodes.
- Include the current draft and round number in the interrupt payload.
- Cap feedback rounds with a maximum count and also stop on done or an empty reply.
- Keep a list of past feedback in state if later revisions should remember earlier comments.

---

## 10. Real Company Usage

Writing and design assistants commonly let users refine output with follow-up instructions. Interfaces like ChatGPT canvas and Claude's artifacts let a user ask for targeted changes to a draft and the same draft then feedback then revise loop underlies them.

Teams building these loops cap the number of rounds or show a clear Done button because a user who is never quite satisfied could otherwise request unlimited revisions and unlimited LLM calls.

User feedback is often followed by a final approval step. The draft is improved first and then formally approved before it is published or sent.

---

## 11. Hands-on Project

Here is a working loop that keeps asking for feedback until the person says done or three revisions have happened. It needs an OPENAI_API_KEY.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

model = ChatOpenAI(model="gpt-4o-mini")
MAX_ROUNDS = 3


class State(TypedDict):
    topic: str
    draft: str
    feedback: str
    rounds: int
    done: bool


def write_draft(state: State) -> dict:
    response = model.invoke(f"Write a one-sentence tagline about {state['topic']}")
    return {"draft": response.content, "rounds": 0, "done": False}


def get_feedback(state: State) -> dict:
    answer = interrupt({"draft": state["draft"], "round": state["rounds"] + 1})
    finished = answer.strip().lower() in ("", "done")
    return {"feedback": answer, "done": finished}


def revise_draft(state: State) -> dict:
    prompt = (
        "Revise this tagline based on the feedback. Reply with the tagline only.\n"
        f"Tagline: {state['draft']}\nFeedback: {state['feedback']}"
    )
    return {"draft": model.invoke(prompt).content, "rounds": state["rounds"] + 1}


def after_feedback(state: State) -> str:
    return "finish" if state["done"] else "revise"


def after_revision(state: State) -> str:
    return "finish" if state["rounds"] >= MAX_ROUNDS else "ask_again"


builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_node("get_feedback", get_feedback)
builder.add_node("revise_draft", revise_draft)
builder.add_edge(START, "write_draft")
builder.add_edge("write_draft", "get_feedback")
builder.add_conditional_edges("get_feedback", after_feedback, {"revise": "revise_draft", "finish": END})
builder.add_conditional_edges("revise_draft", after_revision, {"ask_again": "get_feedback", "finish": END})

graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "tagline-loop-1"}}
graph.invoke({"topic": "a steel water bottle for Mumbai commuters", "draft": "", "feedback": "", "rounds": 0, "done": False}, config=config)

for answer in ["make it more playful", "mention that it keeps water cold for 24 hours", "done"]:
    result = graph.invoke(Command(resume=answer), config=config)
    still_waiting = bool(graph.get_state(config).next)
    print(f"Sent: {answer!r} | rounds={result['rounds']} | waiting={still_waiting}")

print("Final draft:", result["draft"])

```

Run it and you should see three lines. After the first two comments rounds goes to 1 and then 2 and waiting is True because the graph paused again in get_feedback. After done rounds stays at 2 and waiting is False because the graph reached END. The final draft is the second revision. If you send three real comments instead of done the round limit ends the loop after the third revision.

---

## 12. Production Tips & Debugging

- Cap feedback rounds with a maximum count so a loop cannot run for ever.
- Treat an empty reply or done as a clear signal to stop.
- If the revised draft has nothing to do with the original check whether an LLM call sits before an interrupt in the same node.
- Log each round's draft and feedback together so you can see how an output evolved.

> **Common mistake**
> 
> Generating the draft and calling interrupt inside the same node. On resume the node re-runs and the LLM writes a new draft so the feedback is applied to text the person never saw. Generate in one node and ask for feedback in the next.

---

## 13. Summary

User feedback gathers open-ended input through interrupt and Command so an agent can improve its output over a few rounds.

- Generate in one node and call interrupt in another so the draft does not change on resume.
- Include the current draft in the payload and stop on done or a maximum round count.
- It often ends with an approval step before the final result is used.
- The next topic Manual Review covers reviews that catch errors rather than refine output.

