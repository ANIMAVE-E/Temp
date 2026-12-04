# Designing an Agent Runtime

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-an-agent-runtime

The loop from the last lesson ran one agent. Real teams soon have many agents and each one needs the same loop and the same safety checks. Copying the loop into every agent works for a week. Then each copy drifts and gets its own bugs. The fix is a runtime. A runtime is the shared code that runs any agent so that each agent becomes a short definition of what it does.

![Three agent definitions for fees and bus and homework all running on one shared runtime that talks to the model client and the tool executor and writes to one trace](../images/aad-designing-an-agent-runtime/overview.png)

*Many agent definitions and one runtime. The definitions say what to do and the runtime knows how to run them.*

In this lesson you will design that runtime and build a small working version that runs three different agents.

---

## 1. Understanding the Agent Runtime

The word runtime is used a lot in agent tools. Here is what it means in this course.

### 1.1 What Is an Agent Runtime?

An agent runtime is the code that takes an agent definition and a user message and runs the loop until there is an answer. It calls the model and runs tools and applies limits and records what happened. It knows nothing about fees or buses or homework.

### 1.2 Definition and Runtime Are Different Things

The agent definition is data. It holds the instructions and the tools and the limits for one agent. The runtime is code that every agent shares. Keeping the two apart is the main design idea of this lesson.

| Agent Definition Holds | Runtime Holds |
|---|---|
| Instructions for this agent | The loop that calls the model |
| The tools this agent may use | Safe running of any tool |
| Its own step limit | Checking limits for every agent |
| Nothing about logging | One trace of every step |

> 💡 **Think of It Like This**
> 
> Think of a big wedding caterer in Bhopal. The menu has dal bafla and poha and biryani and gulab jamun. Each dish has its own recipe with its own ingredients and timings.
> 
> All the dishes are cooked in the same kitchen. The stoves and the cooks and the hygiene rules and the head cook who checks every plate are shared. A new dish needs only a new recipe and not a new kitchen.
> 
> **Each recipe is an agent definition. The kitchen with its rules and head cook is the runtime.**

---

## 2. A Real Story: Three Agents and Three Loops

Schools are a good example because parents and students ask about very different things.

### 2.1 The Setup

Sneha leads a small tech team for Lakeview Public School in Bhopal. Three interns built three agents. One answers fee questions from parents. One tells parents where the school bus is. One helps students with homework using the school notes. Each intern copied the loop from a tutorial and changed it a little.

### 2.2 What Went Wrong

In the first month three different problems appeared. The homework agent had no step limit and once ran forty rounds on a single history question late at night. The bus agent showed parents an internal error when the GPS service went down. When a parent complained about a wrong fee reply nobody could see what the fee agent had done because it kept no record.

### 2.3 One Runtime for All

Sneha moved the loop into one shared runtime. Step limits and tool error handling and a trace now live there. Each agent shrank to a few lines that name its instructions and its tools and its limit.

![Comparison of three copied loops with a missing step limit and a crash and no records against one shared runtime that gives every agent limits and safe tools and a trace](../images/aad-designing-an-agent-runtime/runtime-compare.png)

*The agents stayed the same. Only the code around them became shared.*

---

## 3. The Parts of a Runtime

A small runtime has six parts. Each one has a single clear job.

![Inside the runtime an agent spec feeds the loop runner which talks to the model client and the tool executor and checks the limits and writes every step to the trace](../images/aad-designing-an-agent-runtime/inside.png)

*The loop runner sits in the middle. Everything else is a helper it calls.*

Here is what each part does.

- **Agent spec:** The definition of one agent with its name and instructions and tools and step limit.
- **Model client:** One method that takes the spec and the messages and returns text or tool calls.
- **Loop runner:** Calls the model and hands tool calls to the executor and adds results to the history.
- **Tool executor:** Finds the tool by name and runs it. Any error becomes a result the model can read instead of a crash.
- **Limits:** Stop the run when the step limit is reached and return a polite message.
- **Trace:** A record of every tool call and every answer and every stop so people can see what happened.

> **Golden Rule**
> 
> Put every safety rule in the runtime and not in individual agents. A rule that lives in the runtime protects every agent including the ones written next year.

---

## 4. Designing the Interfaces

A runtime is only shareable if the pieces meet at clear boundaries. Three interfaces matter most.

### 4.1 The Agent Spec

| Field | Example From the Fees Agent |
|---|---|
| name | fees |
| instructions | Answer fee questions for Lakeview School parents |
| tools | get_fee_due |
| max_steps | 4 which is the default in AgentSpec |

### 4.2 The Model Interface

The runtime calls one method on the model client and gets back a reply with text and a list of tool calls. A real Claude client and a scripted test client both follow this shape. The runtime never needs to know which one it is talking to.

### 4.3 The Tool Interface

Every tool has a name and a description and a Python function. The function takes plain arguments and returns a dictionary. If it fails the executor catches the error and returns a dictionary with an error field instead.

---

## 5. Build the Runtime in Python

Here is Sneha's runtime with the three school agents. A scripted model plays each agent's model so you can see the fee answer and the GPS failure and the step limit in one run.

### 5.1 The Full Code

```python
import json


class Tool:
    def __init__(self, name, description, func):
        self.name = name
        self.description = description
        self.func = func


class AgentSpec:
    def __init__(self, name, instructions, tools, max_steps=4):
        self.name = name
        self.instructions = instructions
        self.tools = {tool.name: tool for tool in tools}
        self.max_steps = max_steps


class Runtime:
    def __init__(self, model):
        self.model = model
        self.trace = []

    def record(self, agent, kind, detail):
        self.trace.append((agent, kind, detail))

    def execute(self, spec, call):
        tool = spec.tools.get(call["name"])
        if tool is None:
            return {"error": f"Unknown tool {call['name']}"}
        try:
            return tool.func(**call["input"])
        except Exception as error:
            return {"error": f"{type(error).__name__}: {error}"}

    def run(self, spec, user_message):
        messages = [{"role": "user", "content": user_message}]
        for step in range(1, spec.max_steps + 1):
            reply = self.model.reply(spec, messages)
            if not reply["tool_calls"]:
                self.record(spec.name, "answer", f"finished at step {step}")
                return reply["text"]
            blocks = [{"type": "text", "text": reply["text"]}] if reply["text"] else []
            blocks += [{"type": "tool_use", **call} for call in reply["tool_calls"]]
            messages.append({"role": "assistant", "content": blocks})
            results = []
            for call in reply["tool_calls"]:
                output = self.execute(spec, call)
                kind = "tool_error" if "error" in output else "tool"
                self.record(spec.name, kind, f"{call['name']}({call['input']}) -> {output}")
                results.append({"type": "tool_result", "tool_use_id": call["id"], "content": json.dumps(output)})
            messages.append({"role": "user", "content": results})
        self.record(spec.name, "stopped", f"step limit of {spec.max_steps} reached")
        return "This is taking longer than expected. A teacher will reply to you soon."


FEES = {"Aarav Mishra": {"class": "6B", "due": 18500, "last_date": "15 July"}}
NOTES = {"photosynthesis": "Plants make food from sunlight and water and carbon dioxide."}


def get_fee_due(student):
    record = FEES.get(student)
    return record if record else {"error": f"No fee record for {student}"}


def get_bus_location(bus_no):
    raise ConnectionError(f"GPS tracker on bus {bus_no} is offline")


def search_notes(topic):
    return {"matches": [text for key, text in NOTES.items() if key in topic.lower()]}


class ScriptedModel:
    def reply(self, spec, messages):
        last = messages[-1]["content"]
        result = json.loads(last[0]["content"]) if isinstance(last, list) else None
        call_id = f"call_{len(messages)}"
        if spec.name == "fees":
            if result is None:
                return self.call(call_id, "get_fee_due", {"student": "Aarav Mishra"})
            if "error" in result:
                return self.say("I could not find that fee record. The school office will help you.")
            return self.say(f"Aarav's fee due is ₹{result['due']} for class {result['class']}. Please pay by {result['last_date']}.")
        if spec.name == "bus":
            if result is None:
                return self.call(call_id, "get_bus_location", {"bus_no": "12"})
            return self.say("The GPS on bus 12 is not responding right now. The transport desk will call you with an update.")
        topics = ["Mughal architecture", "Mughal buildings", "Taj Mahal"]
        return self.call(call_id, "search_notes", {"topic": topics[(len(messages) // 2) % 3]})

    def call(self, call_id, name, args):
        return {"text": "", "tool_calls": [{"id": call_id, "name": name, "input": args}]}

    def say(self, text):
        return {"text": text, "tool_calls": []}


if __name__ == "__main__":
    fees = AgentSpec("fees", "Answer fee questions for Lakeview School parents.",
                     [Tool("get_fee_due", "Fee due for one student", get_fee_due)])
    bus = AgentSpec("bus", "Answer questions about school buses.",
                    [Tool("get_bus_location", "Live location of a school bus", get_bus_location)])
    homework = AgentSpec("homework", "Help students using the school notes only.",
                         [Tool("search_notes", "Search the class notes by topic", search_notes)], max_steps=3)

    runtime = Runtime(ScriptedModel())
    for spec, message in [
        (fees, "How much fee is due for Aarav Mishra?"),
        (bus, "Where is bus 12 right now?"),
        (homework, "Explain Mughal architecture for class 7"),
    ]:
        print(f"[{spec.name}] User: {message}")
        print(f"[{spec.name}] Agent: {runtime.run(spec, message)}")
        print()

    print("Trace:")
    for agent, kind, detail in runtime.trace:
        print(f"  {agent:9} {kind:11} {detail}")
```

### 5.2 What You Will See

Save the file as `school_runtime.py` and run `python school_runtime.py`.

```text
[fees] User: How much fee is due for Aarav Mishra?
[fees] Agent: Aarav's fee due is ₹18500 for class 6B. Please pay by 15 July.

[bus] User: Where is bus 12 right now?
[bus] Agent: The GPS on bus 12 is not responding right now. The transport desk will call you with an update.

[homework] User: Explain Mughal architecture for class 7
[homework] Agent: This is taking longer than expected. A teacher will reply to you soon.

Trace:
  fees      tool        get_fee_due({'student': 'Aarav Mishra'}) -> {'class': '6B', 'due': 18500, 'last_date': '15 July'}
  fees      answer      finished at step 2
  bus       tool_error  get_bus_location({'bus_no': '12'}) -> {'error': 'ConnectionError: GPS tracker on bus 12 is offline'}
  bus       answer      finished at step 2
  homework  tool        search_notes({'topic': 'Mughal architecture'}) -> {'matches': []}
  homework  tool        search_notes({'topic': 'Mughal buildings'}) -> {'matches': []}
  homework  tool        search_notes({'topic': 'Taj Mahal'}) -> {'matches': []}
  homework  stopped     step limit of 3 reached
```

### 5.3 How the Code Works

1. **Tool and AgentSpec.** Plain data. An agent is just a name and instructions and a dictionary of tools and a step limit.
2. **Runtime.execute.** Looks up the tool and runs it. Any exception becomes an error dictionary so the bus agent can still reply politely.
3. **Runtime.run.** The shared loop. It stores the model's tool calls as tool use blocks in the same message format as the last lesson. It records every step and stops at the agent's own step limit.
4. **Runtime.trace.** One list that holds the steps of every agent. The printout at the end comes from it.
5. **ScriptedModel.** Stands in for the model. The homework part keeps searching so you can watch the limit stop it.

> 💡 **Step by Step: The Bus Question**
> 
> - A parent asks where bus 12 is and the runtime starts the bus agent.
> - Next the model asks for `get_bus_location` for bus 12.
> - Because the GPS tracker is offline the tool raises a connection error.
> - Instead of crashing the executor returns an error dictionary as the tool result.
> - Reading that error the model writes a calm reply for the parent.
> - In the trace this step is marked as a tool error so the team can see it the next morning.

### 5.4 Try These Changes Yourself

1. Add a fourth agent for library books with its own tool. Notice that the runtime code does not change.
2. Raise the homework agent's limit to 6 and watch the trace grow.
3. Make the fees agent ask for a tool that does not exist and see the unknown tool error in the trace.

---

## 6. Common Mistakes

These mistakes turn a runtime back into a pile of copied loops.

### 6.1 Mistakes Teams Make

- Letting agents call tools directly and skip the executor.
- Putting agent specific instructions inside the runtime code.
- Giving the runtime no default step limit.
- Letting a tool exception crash the run instead of turning it into a result.
- Keeping a separate log per agent instead of one trace format for all.

> **Golden Rule**
> 
> If adding a new agent needs a change to the runtime code the boundary is wrong. A new agent should only need a new definition.

---

## 7. Interview Questions

Runtime design questions test whether you can build agent systems that a whole team can share.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent runtime? | Common code that takes any agent definition and calls the model and runs tools and applies limits and records each step. |
| What goes in an agent definition? | The name and instructions and tools and limits of one agent. |
| Why should tool errors become results? | So the model can explain the problem or try another way instead of the whole run crashing. |
| Why keep one trace for all agents? | So every agent can be debugged and compared in the same way. |
| How do you know the runtime is well designed? | A new agent needs only a new definition and no runtime changes. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- One runtime serves every agent the team builds.
- An agent definition is data with instructions and tools and limits.
- The loop runner sits in the middle and calls every other part.
- The tool executor turns errors into results the model can read.
- Limits and the trace live in the runtime so every agent gets them.
- A new agent should need only a new definition.

### 8.2 What Comes Next

The loop runner is the heart of the runtime. In the next lesson **Implementing the Agent Loop** you will build it carefully and handle several tool calls in one reply.

