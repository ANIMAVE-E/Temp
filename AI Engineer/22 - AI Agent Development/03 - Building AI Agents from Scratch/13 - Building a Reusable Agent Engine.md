# Building a Reusable Agent Engine

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-a-reusable-agent-engine

Over this module you built every piece an agent needs. A loop that handles stop reasons. Goals with checks. Clean state. Safe steps. Limits on results and tokens. Stop conditions and a loop guard and sorted errors. Each piece was shown on its own. In real work you want all of them in one place that every new agent can use from day one. That place is an agent engine.

![A task and an agent spec go into the engine loop. The loop uses stop conditions for the goal and limits and the loop guard. It runs tools through a step executor that validates and retries. It cuts big results and writes events and a trace](../images/aad-building-a-reusable-agent-engine/overview.png)

*One engine holds every safety piece from this module. Agents only bring their spec and tools.*

In this final lesson you will put the pieces together into one small engine and run two different agents on it without changing a line of engine code.

---

## 1. Understanding an Agent Engine

An agent engine is a complete and tested runtime that you reuse for every agent you build.

### 1.1 Engine and Agent

The engine owns how agents run. The agent owns what it does. A library agent and a clinic agent have different tools and different goals. They should not have different loops or different retry rules or different ways of logging.

| The Engine Owns | Each Agent Brings |
|---|---|
| The loop and stop reasons | Its tools and their argument types |
| Validation and retries and timeouts | Its done check |
| Result size limits and the loop guard | Its step and token limits |
| Events and the trace | Its instructions |

> 💡 **Think of It Like This**
> 
> Think of the pressure cooker in a kitchen in Bhubaneswar. One day it cooks dalma and the next day it cooks rice or mutton curry. The dishes change every day.
> 
> The cooker does not change. Its lid and its gasket and its whistle and its safety valve work the same way for every dish. Nobody builds a new cooker for each recipe and nobody removes the safety valve to save time.
> 
> **The cooker is the agent engine. Each recipe is an agent spec with its own ingredients which are its tools. The safety valve and the whistle are the limits and the stop conditions built into the engine.**

---

## 2. A Real Story: Three Weeks per Client

Small software agencies feel the cost of copied code more than anyone because every client is a new project.

### 2.1 The Setup

Subhashree runs a small software agency in Bhubaneswar. Local clients want agents. A public library wants one that finds and reserves books. A dental clinic wants one that books appointments.

### 2.2 What Went Wrong

Each new project started by copying the last one and changing it. A new agent took about three weeks. When the team fixed a retry bug for one client the fix never reached the others. Every agent logged its steps in a different way so support was slow.

### 2.3 One Engine

Subhashree's team pulled the loop and the safety pieces into one engine. Each client project now holds only an agent spec and its tools and a done check. A new agent takes about two days and every engine fix reaches all clients at once.

![Comparison of copying and changing code per client which took three weeks per agent and lost fixes against one shared engine where each client brings a spec and tools and fixes reach everyone](../images/aad-building-a-reusable-agent-engine/engine-compare.png)

*The tools stayed different for each client. Everything else became one engine.*

Here is how the two client agents sit on top of the same engine.

![A library agent with find_book and reserve_book and a clinic agent with check_slots and book_slot both run on one agent engine that talks to the model client](../images/aad-building-a-reusable-agent-engine/two-agents.png)

*Two agents and one engine. Neither agent contains any loop or retry code.*

> 💡 **Step by Step**
> 
> - A member asks the library agent to reserve Wings of Fire. The engine runs `find_book` and then `reserve_book`.
> - The done check sees a reservation in the history so the engine stops with goal met.
> - A patient asks the clinic agent for a cleaning. The calendar is busy on the first try so the engine retries and gets two free slots.
> - The clinic agent books 10:30 and the done check passes.
> - Another member asks for a book that is not in the catalogue. The agent searches the same title twice.
> - The loop guard blocks the third identical search and the engine hands the request to the library staff.

---

## 3. What Goes Into the Engine

Each part of the engine comes from a lesson in this module. Together they make every agent safe from its very first run.

| Engine Part | What It Does | Where You Learned It |
|---|---|---|
| Loop | Calls the model and runs tool calls and reads stop reasons | Implementing the Agent Loop |
| Done check | Confirms the goal before stopping | Defining Agent Goals |
| Step executor | Validates arguments and retries temporary errors | Implementing Execution Steps |
| Result limit | Cuts results that are too big for the context | Handling Intermediate Results |
| Stop conditions | Ends runs with a named reason | Defining Stop Conditions |
| Loop guard | Blocks a third identical call | Preventing Infinite Agent Loops |
| Budget | Caps steps and tokens for each run | Limiting Execution Steps and Tokens |
| Error kinds | Retries only what can recover | Handling Agent Errors |
| Events | Reports every step to a trace | Designing an Agent Runtime |

> **Golden Rule**
> 
> Make the safe choice the default inside the engine. An agent should have to switch a safety feature off on purpose and never switch it on.

---

## 4. Designing the Engine's Interface

An engine is only reusable if it is easy to use. Keep its interface to four small pieces.

- **Agent spec:** A name and the tools and an optional done check and the limits.
- **Tools with argument types:** Plain functions plus the type of each argument so the engine can validate calls.
- **Model client:** Any object with one reply method. Claude or a test script both work.
- **Event hook:** One function the engine calls for every tool call and retry and stop. Use it for printing or logging or tracing.

---

## 5. Build the Engine in Python

Here is Subhashree's engine with the library agent and the clinic agent. A scripted model stands in for the real one. The three tasks show a normal run and a retry and the loop guard.

### 5.1 The Full Code

```python
import json
import time


class TemporaryError(Exception):
    pass


class Tool:
    def __init__(self, func, **schema):
        self.name = func.__name__
        self.func = func
        self.schema = schema


class AgentSpec:
    def __init__(self, name, tools, done_when=None, max_steps=6, max_tokens=20000):
        self.name = name
        self.tools = {tool.name: tool for tool in tools}
        self.done_when = done_when
        self.max_steps = max_steps
        self.max_tokens = max_tokens


class Engine:
    def __init__(self, model, max_retries=3, max_result_chars=300, on_event=None):
        self.model = model
        self.max_retries = max_retries
        self.max_result_chars = max_result_chars
        self.on_event = on_event or (lambda agent, kind, detail: None)

    def size(self, history):
        return len(json.dumps(history)) // 4

    def result(self, call, content):
        text = content if isinstance(content, str) else json.dumps(content)
        return {"type": "tool_result", "tool_use_id": call["id"], "content": text}

    def run(self, spec, task):
        state = {"history": [{"role": "user", "content": task}], "steps": 0, "tokens": 0, "signatures": [], "stop": None}
        while state["stop"] is None:
            if state["steps"] >= spec.max_steps:
                state["stop"] = "step_limit"
                break
            if state["tokens"] + self.size(state["history"]) > spec.max_tokens:
                state["stop"] = "token_budget"
                break
            reply = self.model.reply(spec.name, state["history"])
            state["steps"] += 1
            state["tokens"] += self.size(state["history"])
            if not reply["calls"]:
                if spec.done_when and not spec.done_when(state["history"]):
                    self.on_event(spec.name, "check", "goal not met yet so the model is asked to continue")
                    state["history"].append({"role": "user", "content": "The task is not finished yet."})
                    continue
                state["stop"], state["answer"] = "goal_met", reply["text"]
                break
            state["history"].append({"role": "assistant", "content": reply["calls"]})
            state["history"].append({"role": "user", "content": [self.execute(spec, c, state) for c in reply["calls"]]})
        self.on_event(spec.name, "stop", f"{state['stop']} after {state['steps']} model calls and about {state['tokens']} tokens")
        return state.get("answer", "I could not finish this. A staff member will follow up today.")

    def execute(self, spec, call, state):
        signature = call["name"] + json.dumps(call["input"], sort_keys=True)
        if state["signatures"].count(signature) >= 2:
            state["stop"] = "loop_detected"
            self.on_event(spec.name, "guard", f"blocked a third identical {call['name']} call")
            return self.result(call, {"error": "same call blocked after two tries"})
        state["signatures"].append(signature)
        tool = spec.tools.get(call["name"])
        if tool is None:
            return self.result(call, {"error": f"unknown tool {call['name']}"})
        bad = [key for key, kind in tool.schema.items() if not isinstance(call["input"].get(key), kind)]
        if bad:
            return self.result(call, {"error": "check the argument " + " and ".join(bad)})
        for attempt in range(1, self.max_retries + 1):
            try:
                output = tool.func(**call["input"])
                break
            except (TemporaryError, TimeoutError, ConnectionError) as error:
                self.on_event(spec.name, "retry", f"{call['name']} try {attempt} failed with {error}")
                output = {"error": f"{error} after {attempt} tries"}
                if attempt < self.max_retries:
                    time.sleep(0.05 * 2 ** attempt)
            except Exception as error:
                output = {"error": str(error)}
                break
        text = json.dumps(output)
        if len(text) > self.max_result_chars:
            text = text[: self.max_result_chars] + " [cut]"
        self.on_event(spec.name, "tool", f"{call['name']}({call['input']}) -> {text}")
        return self.result(call, text)


CATALOGUE = [{"id": "B-778", "title": "Wings of Fire", "copies": 2}]
slot_checks = {"count": 0}


def find_book(title):
    return [book for book in CATALOGUE if book["title"].lower() == title.lower()]


def reserve_book(book_id, member):
    return {"reserved": True, "book_id": book_id, "member": member, "pickup_by": "3 days"}


def check_slots(date):
    slot_checks["count"] += 1
    if slot_checks["count"] == 1:
        raise TemporaryError("clinic calendar busy")
    return {"date": date, "slots": ["10:30", "16:00"]}


def book_slot(date, time, patient):
    return {"booked": True, "date": date, "time": time, "patient": patient}


class ScriptedModel:
    def reply(self, agent, history):
        last = history[-1]["content"]
        result = json.loads(last[0]["content"]) if isinstance(last, list) else None
        task = history[0]["content"]
        n = len(history)
        if agent == "library":
            title = "Wings of Fire" if "Wings" in task else "Moonlight Tales"
            if not result:
                return self.call(n, "find_book", {"title": title})
            if isinstance(result, list):
                return self.call(n, "reserve_book", {"book_id": result[0]["id"], "member": "BPL-2231"})
            return self.say(f"{title} is reserved for you. Please collect it within {result['pickup_by']}.")
        if result is None:
            return self.call(n, "check_slots", {"date": "2026-11-20"})
        if "slots" in result:
            return self.call(n, "book_slot", {"date": "2026-11-20", "time": result["slots"][0], "patient": "Sanjay"})
        return self.say(f"Sanjay is booked for a cleaning on 20 November at {result['time']}.")

    def call(self, n, name, args):
        return {"text": "", "calls": [{"id": f"call_{n}", "name": name, "input": args}]}

    def say(self, text):
        return {"text": text, "calls": []}


def has(word):
    return lambda history: any(word in str(m["content"]) for m in history if m["role"] == "user")


if __name__ == "__main__":
    library = AgentSpec("library", [Tool(find_book, title=str), Tool(reserve_book, book_id=str, member=str)],
                        done_when=has('"reserved": true'))
    clinic = AgentSpec("clinic", [Tool(check_slots, date=str), Tool(book_slot, date=str, time=str, patient=str)],
                       done_when=has('"booked": true'))
    engine = Engine(ScriptedModel(), on_event=lambda agent, kind, detail: print(f"  [{agent}] {kind:5} {detail}"))

    for spec, task in [
        (library, "Reserve Wings of Fire for member BPL-2231"),
        (clinic, "Book a teeth cleaning for Sanjay on 20 November"),
        (library, "Reserve Moonlight Tales for member BPL-2231"),
    ]:
        print(f"Task: {task}")
        print(f"Agent: {engine.run(spec, task)}")
        print()
```

### 5.2 What You Will See

Save the file as `agent_engine.py` and run `python agent_engine.py`.

```text
Task: Reserve Wings of Fire for member BPL-2231
  [library] tool  find_book({'title': 'Wings of Fire'}) -> [{"id": "B-778", "title": "Wings of Fire", "copies": 2}]
  [library] tool  reserve_book({'book_id': 'B-778', 'member': 'BPL-2231'}) -> {"reserved": true, "book_id": "B-778", "member": "BPL-2231", "pickup_by": "3 days"}
  [library] stop  goal_met after 3 model calls and about 273 tokens
Agent: Wings of Fire is reserved for you. Please collect it within 3 days.

Task: Book a teeth cleaning for Sanjay on 20 November
  [clinic] retry check_slots try 1 failed with clinic calendar busy
  [clinic] tool  check_slots({'date': '2026-11-20'}) -> {"date": "2026-11-20", "slots": ["10:30", "16:00"]}
  [clinic] tool  book_slot({'date': '2026-11-20', 'time': '10:30', 'patient': 'Sanjay'}) -> {"booked": true, "date": "2026-11-20", "time": "10:30", "patient": "Sanjay"}
  [clinic] stop  goal_met after 3 model calls and about 275 tokens
Agent: Sanjay is booked for a cleaning on 20 November at 10:30.

Task: Reserve Moonlight Tales for member BPL-2231
  [library] tool  find_book({'title': 'Moonlight Tales'}) -> []
  [library] tool  find_book({'title': 'Moonlight Tales'}) -> []
  [library] guard blocked a third identical find_book call
  [library] stop  loop_detected after 3 model calls and about 216 tokens
Agent: I could not finish this. A staff member will follow up today.
```

### 5.3 How the Code Works

1. **Tool and AgentSpec.** All an agent needs. Tools carry their argument types and the spec carries the goal check and the limits.
2. **Engine.run.** The loop. It checks the step limit and the token budget before every model call and confirms the goal before stopping.
3. **Engine.size.** A rough token count of about four characters per token. A real engine would use a tokenizer and the usage numbers the provider returns.
4. **Engine.execute.** The step executor with the loop guard and argument checks and a cap on result size. It retries the same temporary errors as the last lesson with a doubling wait and does not sleep after the final try.
5. **on_event.** The single hook that prints each tool call and retry and stop. Swap it for a logger in production.
6. **The two agents.** Neither contains loop or retry code. Each is a spec and a few tool functions.

### 5.4 Try These Changes Yourself

1. Add a third agent for a bus pass office with its own tools. The engine code should not change.
2. Set the library agent's max_steps to 1 and watch it stop with the step limit.
3. Wrap a real model API in a class with the same `reply(agent, history)` method that returns text and calls in this shape. The engine code should not change.
4. Add a per tool timeout as in **Implementing Execution Steps**. Run the tool with `concurrent.futures.ThreadPoolExecutor` and treat a timeout as a temporary error.

---

## 6. Common Mistakes

Engines fail when they become either too thin or too clever.

### 6.1 Mistakes Teams Make

- Leaving safety pieces such as the loop guard out of the engine and inside each agent.
- Letting agents reach around the engine and call tools directly.
- Adding client specific logic to the engine for one customer.
- Making the engine's interface so large that a new agent needs a week to configure.
- Changing the engine without running every agent's tests.

> **Golden Rule**
> 
> Test the engine with several different agents before trusting it. A design that works for only one agent is not yet an engine.

---

## 7. Interview Questions

Engine design questions test whether you can turn one working agent into a platform.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent engine? | A complete tested runtime that any agent can reuse by bringing a spec and tools. |
| What should the engine own? | The loop and stop conditions and step execution and limits and error handling and events. |
| What does each agent bring? | Its tools with argument types plus its goal check and its limits and instructions. |
| Why keep safety features inside the engine? | So every agent gets them by default and a fix reaches all agents at once. |
| How do you know the engine is reusable? | A new agent needs only a spec and tools and no engine changes. |

---

## 8. Quick Revision

You have finished **Building AI Agents from Scratch**. Here is this lesson in short followed by all of its lessons on one page.

### 8.1 Points to Remember From This Lesson

- An engine owns how agents run and each agent owns its own job.
- Every safety piece from this module lives inside the engine.
- An agent is a spec with tools and a done check and limits.
- One event hook reports every step for tracing.
- A fix in the engine reaches every agent at once.
- A new agent should need no engine changes.

### 8.2 Building AI Agents from Scratch on One Page

| Lesson | Key Idea |
|---|---|
| Building an Agent Without a Framework | Model client and tool registry and history and a loop |
| Designing an Agent Runtime | Shared code runs many agent definitions |
| Implementing the Agent Loop | Read the stop reason and answer every tool call |
| Observe Decide Act and Evaluate | Check every result against the goal |
| Defining Agent Goals | Objective and done tests and constraints and limits and output |
| Managing Agent State | One state object changed only by named events |
| Implementing Execution Steps | Validate and time out and record every step |
| Handling Intermediate Results | Store big results and send a summary with a handle |
| Defining Stop Conditions | Hand over first and then the goal and then the limits |
| Preventing Infinite Agent Loops | Catch repeats and back and forth and no progress |
| Limiting Execution Steps and Tokens | Check the budget before every call |
| Handling Agent Errors | Sort errors by kind and retry only temporary ones |
| Building a Reusable Agent Engine | Put every piece into one engine |

### 8.3 What Comes Next

Next comes **Tool Calling and Function Execution**. It starts with **Introduction to Agent Tools** where you will design the tools that this engine runs.

