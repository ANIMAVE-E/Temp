# Workflow vs Agent

*AI Engineer › Orchestration Frameworks › Orchestration Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/workflow-vs-agent

The previous lesson Why Orchestration listed the problems that coordination solves: ordering steps and passing data and handling failures. This lesson covers the first big design choice you make when you coordinate an LLM system. Will the code decide the path in advance (a workflow) or will the model decide the path while it runs (an agent)?

![A task needing coordination workflow vs agent being the fundamental choice between two different coordination styles a fixed predictable path or a flexible reasoning-driven one](../images/workflow-vs-agent/1785998028172-748884882.png)

*This is exactly the fundamental choice this lesson covers: a fixed predictable workflow path or a flexible reasoning-driven agent path.*

---

## 1. Introduction

### 1.1 What is it?

A workflow is a system where LLM calls and tools run along code paths that you wrote in advance. The steps and their order are fixed even if each step uses a model. An agent is a system where the model decides at run time which tool to call next and when the task is finished. Anthropic's guide Building effective agents uses exactly this split and most frameworks now follow it.

### 1.2 Why does it exist?

Both styles exist because tasks differ in how well you can predict them. Processing an invoice always needs the same steps. Answering an open research question does not: the next search depends on what the last one found. Fixed code is cheap and easy to test but cannot adapt. A model driven loop can adapt but costs more and is harder to test. You need a clear way to pick between them.

### 1.3 Why should you learn it?

This choice shapes everything that follows in the Orchestration Frameworks category. Module 2 covers workflow patterns such as sequential and parallel and conditional flows. Module 3 covers agent orchestration. Teams that pick an agent for a predictable task pay more for slower and less reliable results. Teams that force an open ended task into a fixed workflow end up with a long chain of if statements that still misses cases.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Compare a Rajdhani Express with an Ola driver. The train runs on a fixed track with fixed stations and a fixed timetable. It is predictable and easy to plan around but it cannot take a detour. The cab driver picks the route while driving: they check traffic and take a side lane when the main road is jammed. A workflow is the train. An agent is the cab driver.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team built an agent that could call any of twelve tools to process loan documents. It sometimes skipped the PAN check and sometimes called the bank statement parser twice. Costs were high and audits failed. The task was actually the same every time: extract then verify then score. The team rebuilt it as a fixed workflow with an LLM only inside the extract step. Errors dropped and every run followed the same audit trail. A separate customer chat feature with open ended questions stayed as an agent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Why Orchestration showed that a multi step LLM system needs coordination. It did not say who should hold the steering wheel. This lesson answers that: your code or the model. Getting this right early avoids a costly rewrite later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Workflow | LLM calls and tools arranged along code paths written in advance. The path is known before the run starts |
| Agent | A loop where the model chooses the next tool call from what it has seen so far and decides when to stop |
| Control flow | The logic that decides which step runs next. In a workflow it is your code and in an agent it is the model |
| Predictability | How well the correct sequence of steps can be known before the task starts |
| Hybrid | A workflow with one or more agent steps inside it or an agent that calls fixed workflows as tools |

### 3.2 Fundamental principles

The real question is who owns the control flow. In a workflow an LLM can still do a lot of work inside a step such as extracting fields or writing a summary. But your code decides which step comes next. In an agent the model owns that decision: it reads the goal and the tool results and picks the next action. Moving control to the model buys flexibility and costs predictability and money. So start with the simplest option that works and move toward an agent only when the task needs it.

![Why Orchestration covered in the previous lesson naming the problems coordination solves compared with Workflow vs Agent choosing between two fundamentally different ways to actually coordinate](../images/workflow-vs-agent/1785998030101-691722339.png)

*This comparison shows exactly how this lesson moves from naming the problem to choosing the right implementation style.*

### 3.3 Important components

- Workflow parts: a fixed list or graph of steps and code that passes data between them and fixed branch rules.
- Agent parts: a model that can call tools and a set of tool definitions and a loop that runs until the model says it is done.
- Guard rails for agents: a step limit and a cost limit and checks on tool inputs.
- A predictability check that you run before choosing a style.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the task and list the steps a human would follow.
> - Ask whether those steps are the same for almost every input. If yes a workflow fits.
> - If the steps change based on what is found along the way ask whether a few fixed branches can cover the cases. If yes use a workflow with routing.
> - If the number and order of steps truly cannot be known in advance use an agent with a step limit.
> - Look for a hybrid: keep the predictable parts as fixed steps and give the model control only where it is needed.

### 4.2 Internal processing

At run time the two styles behave very differently. A workflow runs the same graph every time. You can count its LLM calls in advance and its cost per request is almost constant. An agent runs a loop: call the model then run the chosen tool then add the result to the context then call the model again. The number of loops changes per request. One question may need one tool call and the next one may need eight. So agent latency and cost vary and you need limits and tracing to keep them under control.

![A task needs to be broken into coordinated steps the task getting assessed for whether its path can be fully predicted in advance checking if the correct sequence of steps is fully known and predictable upfront a workflow fitting best following a fixed defined path reliably if yes predictable an agent fitting best deciding its own path dynamically as it goes if no needs reasoning](../images/workflow-vs-agent/1785998031842-163863200.png)

*This flow is exactly the practical process behind choosing the right coordination style for a given task.*

### 4.3 Data flow

Use these signals to choose. Pick a workflow when steps are known and the output must be consistent and audits matter: invoice processing and KYC checks and report generation. Pick an agent when the path depends on results such as open research and debugging code and support chats with many possible tools. Remember the costs on both sides. A dynamic task forced into a workflow breaks on cases you did not plan for. A predictable task given to an agent costs more and fails in surprising ways.

![Why choosing correctly between these two styles matters directly including forcing a genuinely dynamic task into a fixed workflow breaking down quickly forcing a genuinely predictable task into an agent adding needless cost and unpredictability and setting up every later pattern covered in this category which builds on one style or the other](../images/workflow-vs-agent/1785998033471-53976367.png)

*Recognizing these benefits together is exactly why this foundational choice matters before diving into specific coordination patterns.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A common production shape is a workflow on the outside and agents inside. A request first passes through fixed steps such as authentication and input checks and routing. The router sends predictable requests to fixed pipelines. Open ended requests go to an agent loop that has a tool list and a step limit. Both paths end in the same output checks and logging so the rest of the system does not care which style answered.

![A new task arriving needing real coordination its predictability getting assessed against known requirements upfront a predictable task getting built as a fixed defined workflow an unpredictable task getting built as a reasoning-driven agent instead](../images/workflow-vs-agent/1785998034982-637995902.png)

*This end-to-end view is exactly how assessing predictability upfront determines which coordination style actually fits a task.*

### 5.2 Component interaction

- The previous lesson Why Orchestration explained what coordination solves. This lesson picks how to coordinate.
- The next lesson covers State Management: how data moves between steps in either style.
- Execution Flow follows after that and explains how steps actually run in order at run time.
- Module 2 covers workflow patterns and Module 3 covers agent orchestration in depth.

### 5.3 Scalability considerations

Workflows scale like normal backend code. Each request uses a known number of model calls so you can plan capacity and rate limits. Agents need more care at scale. A small share of requests can loop many times and use most of your token budget. Set a step limit and a token limit per run and watch the spread of steps per request and not only the average.

### 5.4 Where it fits in production

Make this choice early in system design for each feature and not once for the whole product. A single product often has both: a fixed pipeline for nightly report generation and an agent for the in app assistant.

---

## 6. Examples

### 6.1 Beginner example

A fixed invoice workflow. The same three steps run for every document in the same order. No model decides anything so the run is easy to test.

```python
import re


def extract(text):
    number = re.search(r"Invoice No: (\S+)", text).group(1)
    amount = float(re.search(r"Total: Rs ([\d.]+)", text).group(1))
    vendor = re.search(r"From: (.+)", text).group(1).strip()
    return {"number": number, "amount": amount, "vendor": vendor}


def validate(invoice):
    invoice["needs_review"] = invoice["amount"] > 50000
    return invoice


def categorise(invoice):
    rules = {"Airtel": "telecom", "Swiggy": "food", "AWS": "cloud"}
    invoice["category"] = next((c for k, c in rules.items() if k in invoice["vendor"]), "other")
    return invoice


PIPELINE = [extract, validate, categorise]


def run_workflow(text):
    result = text
    for step in PIPELINE:
        result = step(result)
        print(f"  ran {step.__name__}")
    return result


doc = "Invoice No: INV-2291\nFrom: AWS India\nTotal: Rs 64250.00"
print(run_workflow(doc))
```

Running the file prints this output.

```text
  ran extract
  ran validate
  ran categorise
{'number': 'INV-2291', 'amount': 64250.0, 'vendor': 'AWS India', 'needs_review': True, 'category': 'cloud'}
```

### 6.2 Intermediate example

A tiny agent loop. A scripted decide function stands in for the model. The tools it calls depend on the question and on what earlier tools returned. With a real model this function would be a chat call that has tool definitions.

```python
def search_orders(state):
    state["order"] = {"id": "A17", "status": "shipped", "days_ago": 2}
    return "order A17 shipped 2 days ago"


def check_refund_policy(state):
    state["refund_ok"] = state["order"]["days_ago"] <= 7
    return f"refund allowed: {state['refund_ok']}"


def check_courier(state):
    state["courier"] = "out for delivery today"
    return state["courier"]


TOOLS = {"search_orders": search_orders, "check_refund_policy": check_refund_policy, "check_courier": check_courier}


def fake_model_decide(question, state):
    if "order" not in state:
        return "search_orders"
    if "refund" in question and "refund_ok" not in state:
        return "check_refund_policy"
    if "where" in question and "courier" not in state:
        return "check_courier"
    return "finish"


def run_agent(question, max_steps=5):
    state = {}
    for step in range(1, max_steps + 1):
        action = fake_model_decide(question, state)
        if action == "finish":
            return f"done in {step - 1} tool calls"
        print(f"  step {step}: {action} -> {TOOLS[action](state)}")
    return "stopped at step limit"


for q in ["Can I get a refund for my last order?", "where is my parcel?"]:
    print(q)
    print(" ", run_agent(q))
```

Running the file prints this output.

```text
Can I get a refund for my last order?
  step 1: search_orders -> order A17 shipped 2 days ago
  step 2: check_refund_policy -> refund allowed: True
  done in 2 tool calls
where is my parcel?
  step 1: search_orders -> order A17 shipped 2 days ago
  step 2: check_courier -> out for delivery today
  done in 2 tool calls
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Coding assistants such as Claude Code and GitHub Copilot's coding agent work as agents: they read files and run tests and decide the next edit based on what failed. The same companies run fixed workflows for other jobs such as CI pipelines that always lint then test then build. One organisation uses both styles and picks per task.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below builds both styles with LangGraph so you can compare them side by side. The workflow graph has fixed edges. The agent graph has a conditional edge that picks the next node from the current state and loops back until it decides to stop. A rule based choose_next function stands in for the model so the example runs offline.

```python
from typing import TypedDict

from langgraph.graph import END, START, StateGraph


class State(TypedDict):
    question: str
    notes: list[str]
    steps: int


def classify(state):
    return {"notes": state["notes"] + ["classified"], "steps": state["steps"] + 1}


def retrieve(state):
    return {"notes": state["notes"] + ["retrieved docs"], "steps": state["steps"] + 1}


def answer(state):
    return {"notes": state["notes"] + ["answered"], "steps": state["steps"] + 1}


workflow = StateGraph(State)
workflow.add_node("classify", classify)
workflow.add_node("retrieve", retrieve)
workflow.add_node("answer", answer)
workflow.add_edge(START, "classify")
workflow.add_edge("classify", "retrieve")
workflow.add_edge("retrieve", "answer")
workflow.add_edge("answer", END)
workflow_app = workflow.compile()


def think(state):
    return {"steps": state["steps"] + 1}


def web_search(state):
    found = "found price list" if "price" in state["question"] else "found leave policy page"
    return {"notes": state["notes"] + [found], "steps": state["steps"] + 1}


def calculator(state):
    return {"notes": state["notes"] + ["computed total"], "steps": state["steps"] + 1}


def choose_next(state):
    if state["steps"] >= 8:
        return "stop"
    if not any(n.startswith("found") for n in state["notes"]):
        return "web_search"
    if "total" in state["question"] and "computed total" not in state["notes"]:
        return "calculator"
    return "stop"


agent = StateGraph(State)
agent.add_node("think", think)
agent.add_node("web_search", web_search)
agent.add_node("calculator", calculator)
agent.add_edge(START, "think")
agent.add_conditional_edges("think", choose_next, {"web_search": "web_search", "calculator": "calculator", "stop": END})
agent.add_edge("web_search", "think")
agent.add_edge("calculator", "think")
agent_app = agent.compile()

for q in ["What is our leave policy?", "What is the total price of 3 laptops?"]:
    start = {"question": q, "notes": [], "steps": 0}
    print("workflow:", workflow_app.invoke(start)["notes"])
    print("agent:   ", agent_app.invoke(start)["notes"])
```

Running the file prints this output.

```text
workflow: ['classified', 'retrieved docs', 'answered']
agent:    ['found leave policy page']
workflow: ['classified', 'retrieved docs', 'answered']
agent:    ['found price list', 'computed total']
```

### 7.2 Code explanation

- The workflow graph uses only add_edge. It runs classify then retrieve then answer for every question.
- The agent graph uses add_conditional_edges. After every think step choose_next looks at the state and picks web_search or calculator or stop.
- Tool nodes route back to think. This loop is the core of every agent.
- The steps counter and the check steps >= 8 act as a step limit so a confused agent cannot loop forever.
- The output shows the difference: the workflow path is identical for both questions while the agent takes one tool call for the first question and two for the second.
- In a real agent choose_next is replaced by a model call that returns a tool call. LangChain's create_agent builds this loop for you on top of LangGraph.

### 7.3 Best coding practices

- Start with a workflow and move to an agent only when fixed paths cannot cover the task.
- Keep LLM calls inside workflow steps small and focused such as extract fields or summarise.
- Give every agent a step limit and a token budget.
- Write tests for workflows like normal code and use evaluation sets for agents since their paths vary.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph: builds both styles as graphs. Fixed edges give workflows and conditional edges with loops give agents.
- LangChain: create_agent gives a ready agent loop and its runnables chain fixed steps together.
- OpenAI Agents SDK and Anthropic's tool use APIs: provide the tool calling that agent loops are built on.
- Classic workflow engines such as Apache Airflow and Prefect and Temporal: run fixed DAGs and durable steps and are often used around LLM batch jobs.

### 8.2 Frameworks

LangGraph in Module 8 supports both styles in one library which makes hybrids easy. CrewAI and AutoGen lean toward agent style systems. Airflow and Prefect lean toward workflows. Pick the framework after you have picked the style and not the other way round.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show every step of a run. For workflows they confirm each step ran as planned. For agents they show which tools the model chose and why a run took eight steps instead of two.

### 8.4 When to use each

Use a workflow when the steps are known and the output must be consistent and auditable. Use an agent when the steps depend on what is found during the task. Use a hybrid when most of the task is fixed and only one part needs judgement.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Workflows give predictable cost and latency and easy testing and clear audit trails.
- Agents handle open ended tasks and new cases without new code for each case.
- Hybrids get most of the reliability of workflows with flexibility only where it pays off.

### 9.2 Drawbacks

- Workflows break on inputs that do not fit the planned path.
- Agents cost more per task and their behaviour can change when the model or prompt changes.
- Agents are harder to debug because two runs of the same input can take different paths.

### 9.3 Trade-offs

The trade is control versus flexibility. Each step you hand to the model adds flexibility and removes predictability. Good designs give the model only as much control as the task needs.

### 9.4 Common mistakes

- Using an agent for every task because it is fashionable even when the steps never change.
- Forcing an open ended task into a fixed chain and then adding more and more if statements.
- Running an agent with no step limit or cost limit.
- Giving an agent tools that it never needs which raises the chance of a wrong tool call.

---

## 10. Best Practices

### 10.1 Industry standards

Anthropic and OpenAI both advise in their public agent building guides to start with the simplest solution and add agent autonomy only when it clearly improves results. Measure before you add complexity.

### 10.2 Optimization techniques

Move predictable sub tasks out of an agent and into fixed tools. For example give the agent one generate_report tool that runs a fixed workflow instead of five small tools it must call in the right order.

### 10.3 Performance recommendations

Workflows are usually faster because steps that do not depend on each other can run in parallel and there is no planning call between steps. For agents keep the tool list short and the tool descriptions clear so the model needs fewer loops.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering post Building effective agents defines workflows as LLMs and tools orchestrated through predefined code paths and agents as systems where LLMs dynamically direct their own processes and tool usage. It lists workflow patterns such as prompt chaining and routing and parallelisation and recommends simple patterns first.

### 11.2 OpenAI

OpenAI's guide A practical guide to building agents describes agents as systems that run a loop of model calls and tool calls until an exit condition is met. It advises starting with a single agent and adding more structure only when needed.

### 11.3 LangChain

The LangGraph documentation has a page on workflows and agents that builds both styles in the same library. Workflows use fixed edges and agents use a model that picks tools in a loop.

### 11.4 Coding agents

Claude Code and GitHub Copilot's coding agent and OpenAI Codex work as agents. They read code and run commands and choose the next action based on results such as a failing test.

### 11.5 Zapier and n8n

Automation tools such as Zapier and n8n began as workflow builders with fixed triggers and actions. Both now offer AI steps and agent features that can sit inside a larger fixed workflow which is the hybrid design from this lesson.

### 11.6 Airflow and Prefect

Apache Airflow and Prefect run fixed DAGs of tasks. Data teams use them for scheduled LLM batch jobs such as nightly document summaries where the steps never change.

### 11.7 Production architecture

A typical production architecture uses a fixed outer workflow for authentication and input checks and routing. Predictable requests go to fixed pipelines. Open ended requests go to an agent with limits. Both paths share the same output checks and tracing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take one real feature from a product you use such as a food delivery support chat and design it twice: once as a workflow and once as an agent. Then decide which one you would ship.

### 12.2 Step-by-step implementation

1. List the requests users send. Mark which ones always need the same steps.
2. Build the predictable requests as a fixed LangGraph workflow with add_edge.
3. Build the open ended requests as an agent loop with a conditional edge and a step limit.
4. Run ten sample requests through both and compare steps taken and failures.
5. Write one paragraph explaining which style you would ship for each request type and why.

### 12.3 Production-ready approach

For production add a router in front so each request type goes to the right style. Add tracing to both paths and a step and token limit to the agent. Review agent traces every week and move any path that repeats often into a fixed workflow.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common workflow bug is a step that assumes a field is always present. The first unusual input crashes the run. A common agent bug is a loop where the model calls the same tool again and again because the tool result does not tell it the task is done.

### 13.2 Debugging techniques

For workflows log the input and output of each step and replay the failing input. For agents read the full trace of model decisions and tool results. If an agent repeats a tool call check whether the tool result is clear and whether the stop condition is described in the prompt.

### 13.3 Monitoring

For workflows watch failure rate per step. For agents watch steps per run and tokens per run and how often runs hit the step limit. A rising step count often means a prompt or model change confused the agent.

### 13.4 Logging

Log the path taken for every run: the list of steps for a workflow and the list of tool calls for an agent. This record shows whether the chosen style still fits the traffic you actually receive.

### 13.5 Security

A workflow can only call the tools you wired in. An agent can call any tool in its list with model chosen arguments. So agents need stricter tool permissions and input checks and human approval for risky actions such as refunds or deleting data. Prompt injection inside a web page or document can steer an agent toward a harmful tool call.

### 13.6 Cost optimization

A workflow with two small LLM calls usually costs a fixed and low amount per request. An agent may make five or ten model calls and each call resends the growing context. Choosing a workflow where the task allows it is one of the biggest cost savings in LLM systems.

---

## 14. Summary

### 14.1 Key takeaways

- A workflow follows code paths you wrote in advance. An agent lets the model choose the next step.
- The key question is who owns the control flow: your code or the model.
- Start simple with a workflow and move to an agent only when the task needs it.
- Hybrids are common: fixed outer steps with an agent only where judgement is needed.

### 14.2 Important points to remember

- Pick the style per feature and not once for the whole product.
- Every agent needs a step limit and a cost limit and tracing.
- Agents need stricter tool permissions than workflows.
- The next lesson covers State Management: how data is stored and passed between steps.

### 14.3 Quick revision

Workflow vs Agent is the choice of who controls the path: fixed code or the model. Workflows are predictable and cheap and agents are flexible and costly. The next lesson covers State Management: how a workflow or agent keeps and passes data between its steps.

