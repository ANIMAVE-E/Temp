# Supervisor Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/supervisor-agent

Module 15 covered how to compose graphs out of smaller graphs. Multi-agent systems use the same building blocks. The difference is that a model now decides at run time which agent works next instead of fixed wiring. This module starts with the supervisor pattern which is the most common way to organise several agents.

A supervisor agent is a model-driven router like Module 5's LLM-Based Routing. Instead of picking a plain function it picks which specialist agent should act next. Each specialist can be a full subgraph. After a specialist finishes control comes back to the supervisor. The supervisor then picks the next specialist or decides the job is done.

![A supervisor node deciding which specialist handles this routing to the right worker agent](../images/supervisor-agent/1786088489324-313477788.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built a general assistant that had to answer coding questions and research questions and writing requests. One big agent with one long prompt and every tool did all three badly. They split it into three specialists with short focused prompts. A supervisor read each request and sent it to the right specialist. When a request had two parts the supervisor sent it to one specialist and then the other before finishing.

### 1.2 The business problem

> 💡 **The business problem**
> 
> One agent that tries to handle every kind of task gets a long prompt and a long tool list. It confuses tools and mixes styles. Each kind of task works better with its own focused prompt and tools and checks.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A supervisor gives each part of a task to the specialist best suited for it. It also decides when the whole job is finished. You get focused specialists without losing a single point of control.

---

## 2. Core Concepts

### 2.1 The supervisor is a routing decision model-driven

The supervisor node calls a model to decide who acts next. Asking for free text such as one word is fragile because the model may add punctuation or a sentence. Use with_structured_output with a Pydantic model whose field is a Literal of the allowed names. The model then has to return one of those names. Module 19 covers structured output in depth.

### 2.2 Each worker is its own focused agent

Every specialist is its own focused agent. It is often a compiled subgraph from Module 15 with its own prompt and tools and internal steps. The supervisor only needs a one line description of what each specialist does.

### 2.3 The supervisor does not do the specialized work itself

The supervisor's job is to decide and delegate. It should not answer the request itself. Say this in its prompt. If the supervisor starts doing the work you lose the benefit of focused specialists.

### 2.4 Results return to the supervisor

After a specialist finishes an edge sends control back to the supervisor. The supervisor sees what has been done and picks the next specialist or FINISH. FINISH maps to END. This loop can run forever if the model never says FINISH. So always add a stopping rule such as a step counter in state. Also pass a recursion_limit in the config as a safety net.

| Layer | Responsibility |
|---|---|
| Supervisor | Decides who acts next or FINISH |
| Worker agents | Do the actual specialised work and record results in state |
| Shared state | Holds the request and the work done so far so the supervisor can decide |
| Stopping rules | Step counter and recursion_limit so the loop always ends |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a supervisor agent**
> 
> - Build each specialist as its own focused agent. Often this is a compiled subgraph.
> - Write a supervisor node that calls a model with structured output to pick the next specialist or FINISH.
> - Add conditional edges from the supervisor to each specialist and from FINISH to END.
> - Add an edge from every specialist back to the supervisor.
> - Add a step limit in the supervisor and a recursion_limit in the config.

![Module 5 tool selection choosing a function to call versus a supervisor agent choosing an entire agent to delegate to](../images/supervisor-agent/1786088491697-22738499.png)

---

## 4. Architecture & System Design

### 4.1 The supervisor as pure coordination

A clean supervisor design keeps coordination apart from specialised work. This is the same split that Module 15's Parent Graph topic set up for subgraphs. The supervisor is the parent that orchestrates and the specialists are the children that do the work.

### 4.2 What the supervisor needs to see

The supervisor can only decide well if state tells it what has happened. Keep a list of results or a message history that every specialist appends to. Then the supervisor's prompt can include the request and the work done so far. Keep this summary short. Passing every specialist's full output back into the supervisor on every turn adds tokens and cost quickly.

### 4.3 Routing with edges or with tool calls

This lesson routes with conditional edges because you know them from Module 5. A popular alternative gives the supervisor one handoff tool per specialist. The model calls a tool such as transfer_to_math_specialist and the graph moves to that agent. LangChain's langgraph-supervisor package builds this tool calling style for you with create_supervisor. Both styles give the same shape of system. Edges are easier to read and test. Tool handoffs fit naturally when the supervisor is already a tool calling agent.

---

## 5. Examples

### 5.1 A simple example

A supervisor routes a request to one of two specialists and then finishes. The code in section 6 shows this.

### 5.2 A slightly bigger example

A supervisor with three specialists and a step limit. It records the route it took so you can test it against different requests. Section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal developer assistant has a code review specialist and a documentation search specialist and a general chat specialist. A supervisor sends each message to one of them. When a user asks to review a function and point to the docs for a library it calls the review specialist and then the docs specialist before finishing. Each specialist keeps its own small prompt and tool list.

---

## 6. Code Implementation

A supervisor that routes between a coding specialist and a research specialist. It uses structured output for the decision and loops back after each specialist until it chooses FINISH. The specialists are stubs so you can focus on the routing. You need an OPENAI_API_KEY to run it.

```python
import operator
from typing import Annotated, Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class Route(BaseModel):
    next: Literal["coding_specialist", "research_specialist", "FINISH"] = Field(
        description="Who should act next, or FINISH if the request is fully handled"
    )

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
router = model.with_structured_output(Route)

class State(TypedDict):
    request: str
    work_log: Annotated[list[str], operator.add]
    next: str

SUPERVISOR_PROMPT = """You are a supervisor. Choose who acts next.
coding_specialist: writes or fixes code.
research_specialist: explains concepts and finds facts.
FINISH: every part of the request is already handled.

Request: {request}
Work done so far: {log}"""

def supervisor(state: State) -> dict:
    log = "; ".join(state["work_log"]) or "nothing yet"
    decision = router.invoke(SUPERVISOR_PROMPT.format(request=state["request"], log=log))
    return {"next": decision.next}

def coding_specialist(state: State) -> dict:
    return {"work_log": ["coding_specialist wrote the function"]}

def research_specialist(state: State) -> dict:
    return {"work_log": ["research_specialist explained the concept"]}

builder = StateGraph(State)
builder.add_node("supervisor", supervisor)
builder.add_node("coding_specialist", coding_specialist)
builder.add_node("research_specialist", research_specialist)
builder.add_edge(START, "supervisor")
builder.add_conditional_edges("supervisor", lambda s: s["next"], {
    "coding_specialist": "coding_specialist",
    "research_specialist": "research_specialist",
    "FINISH": END,
})
builder.add_edge("coding_specialist", "supervisor")
builder.add_edge("research_specialist", "supervisor")

graph = builder.compile()
result = graph.invoke(
    {"request": "Write a Python function to reverse a string", "work_log": [], "next": ""},
    config={"recursion_limit": 10},
)
print(result["work_log"])

```

Output:

```python
['coding_specialist wrote the function']
```

The supervisor picked coding_specialist. Control came back and it saw the work log and chose FINISH. The router can only return one of the three names in Route. So there is no need to clean up the model's text. The recursion_limit of 10 stops the run with an error if the model keeps looping.

---

## 7. Libraries & Ecosystem

- Any LangChain chat model with with_structured_output to make the supervisor's decision.
- Compiled subgraphs from Module 15 as the specialist agents.
- Conditional edges from Module 5 to route to the chosen specialist and to END on FINISH.
- The langgraph-supervisor package which builds a tool calling supervisor with create_supervisor.
- The recursion_limit config key which caps how many steps one run can take.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Each specialist stays narrow and does its job well.
- Adding a specialist means one new node and one more option in the supervisor's prompt and Literal.
- One node decides the flow so it is easy to log and debug.
- Multi-part requests are handled by visiting several specialists in turn.

### 8.2 Limitations

- The supervisor's routing accuracy limits the whole system. This is the same concern as tool selection in Module 9.
- Every hop through the supervisor is one more model call which adds latency and cost.
- Too many specialists make the decision harder. Past about seven or eight consider a hierarchy of supervisors.
- Without a step limit the loop can run until it hits recursion_limit.

### 8.3 Alternatives to consider

Worker Agents the next topic in this module covers how to design the specialists themselves. Later in the module you will meet planner and manager agents and the debate and collaboration patterns which organise agents in other ways.

---

## 9. Best Practices

- Keep the supervisor to deciding and delegating. Tell it in the prompt not to answer the request itself.
- Use structured output with a Literal of allowed names instead of parsing free text.
- Always add a step limit and pass recursion_limit in the config.
- Test routing accuracy on a set of real requests including mixed and unclear ones.
- Split into a hierarchy of supervisors if the number of specialists grows large.

---

## 10. Real Company Usage

LangChain ships the langgraph-supervisor package and documents the supervisor as one of the main multi-agent architectures in LangGraph. That tells you how often teams reach for it.

Anthropic described its Research feature in a 2025 engineering post as an orchestrator worker system. A lead agent plans the work and starts several subagents that search in parallel and report back. The lead agent then decides whether more research is needed. That is the supervisor idea at production scale.

Teams that run supervisors in production log every routing decision with its request. They review wrong routes the same way they review wrong tool calls and then fix the specialist descriptions in the supervisor's prompt.

---

## 11. Hands-on Project

Here is a supervisor with three specialists. Each specialist calls the model with its own system prompt. The supervisor stops after four specialist steps even if the model never says FINISH. The route is recorded in state. You need an OPENAI_API_KEY to run it.

```python
import operator
from typing import Annotated, Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

SPECIALISTS = {
    "coding_specialist": "You write clean, correct Python code. Reply with code and one line of explanation.",
    "writing_specialist": "You write clear, friendly prose for Indian readers. Keep it short.",
    "math_specialist": "You solve maths problems step by step and give the final number clearly.",
}
MAX_STEPS = 4

class Route(BaseModel):
    next: Literal["coding_specialist", "writing_specialist", "math_specialist", "FINISH"] = Field(
        description="The specialist who should act next, or FINISH when every part is done"
    )

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
router = model.with_structured_output(Route)

class State(TypedDict):
    request: str
    outputs: Annotated[list[str], operator.add]
    route: Annotated[list[str], operator.add]
    next: str

def supervisor(state: State) -> dict:
    if len(state["route"]) >= MAX_STEPS:
        return {"next": "FINISH"}
    options = "\n".join(f"{name}: {prompt}" for name, prompt in SPECIALISTS.items())
    done = "\n".join(state["outputs"]) or "nothing yet"
    decision = router.invoke(
        f"You are a supervisor. Do not answer the request yourself.\n"
        f"Specialists:\n{options}\nFINISH: every part of the request is handled.\n\n"
        f"Request: {state['request']}\nWork done so far:\n{done}"
    )
    return {"next": decision.next}

def make_specialist(name: str):
    def specialist(state: State) -> dict:
        reply = model.invoke([
            SystemMessage(content=SPECIALISTS[name]),
            HumanMessage(content=state["request"]),
        ])
        return {"outputs": [f"[{name}] {reply.content}"], "route": [name]}
    return specialist

builder = StateGraph(State)
builder.add_node("supervisor", supervisor)
for name in SPECIALISTS:
    builder.add_node(name, make_specialist(name))
    builder.add_edge(name, "supervisor")
builder.add_edge(START, "supervisor")
builder.add_conditional_edges(
    "supervisor",
    lambda s: s["next"],
    {**{name: name for name in SPECIALISTS}, "FINISH": END},
)
graph = builder.compile()

result = graph.invoke({"request": "What is 15% of 340?", "outputs": [], "route": [], "next": ""})
print("Route:", " -> ".join(result["route"] + ["FINISH"]))
print(result["outputs"][-1])

```

A typical run prints the following. The specialist's wording will differ from run to run.

```python
Route: math_specialist -> FINISH
[math_specialist] 15% of 340 = 0.15 x 340 = 51
```

The supervisor sent the maths question to the maths specialist and then finished. Now try a request with two parts such as Explain compound interest in two lines and write a Python function for it. The route should show two specialists before FINISH. Also try a vague request and see which specialist it picks.

---

## 12. Production Tips & Debugging

- Test routing on realistic and borderline requests as in Module 9's tool selection testing.
- Log every supervisor decision with the request and the work log so you can review wrong routes.
- Keep specialist descriptions clearly different. Overlapping descriptions are the main cause of wrong routes.
- If runs hit GraphRecursionError check whether the supervisor can see the work already done. A supervisor that cannot see results will keep sending work out.

> **Common mistake**
> 
> Letting the supervisor answer the request itself or skipping the loop back to the supervisor. The first removes the focused specialists. The second means a request with two parts is only half handled.

---

## 13. Summary

A supervisor agent uses a model to pick which specialist acts next. Control returns to it after each specialist until it chooses FINISH.

- The supervisor decides and delegates and never does the specialised work itself.
- Use structured output for the decision and always add a step limit.
- Its routing accuracy limits the whole system so test it on real requests.
- The next topic Worker Agents covers how to design the specialists.

