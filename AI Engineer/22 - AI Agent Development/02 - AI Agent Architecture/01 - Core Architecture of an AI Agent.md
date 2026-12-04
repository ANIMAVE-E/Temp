# Core Architecture of an AI Agent

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-core-architecture-of-an-ai-agent

**Introduction to AI Agents** showed you what an agent is and what it is made of. **AI Agent Architecture** is about how those parts are arranged so that the agent stays easy to change and easy to trust. That arrangement is called the architecture. This first lesson gives you the full map and every later lesson in this module zooms into one part of it.

![Agent architecture where user input passes through an input layer to a controller that talks to the brain and the state store and passes a policy check before the tool layer and sends replies through an output layer](../images/aad-core-architecture-of-an-ai-agent/overview.png)

*The core architecture at a glance. A controller in the middle coordinates five other layers.*

Read this picture from left to right. A message comes in and gets checked. The controller asks the brain what to do and keeps the state up to date. Tools act only after a policy check. Finally the output layer writes the reply.

---

## 1. Understanding Agent Architecture

Every working agent has some architecture even when nobody planned one. The question is whether it is a clean design or a tangle that grows harder to change every week.

### 1.1 What Is Agent Architecture?

Agent architecture is the way an agent's parts are divided and connected. It decides which part reads input and which part thinks and which part acts and how data moves between them. A good architecture gives each part one job and a clear way to talk to its neighbours.

### 1.2 Why It Matters

An agent changes often. You add a new channel or swap the model or add a tool. In a tangled design each change touches everything and breaks something. In a layered design a change stays inside one layer. That is the whole point of architecture. It keeps change cheap.

> 💡 **Think of It Like This**
> 
> Think of a hospital in Pune. The reception desk takes your details and checks your ID. The doctor examines you and decides the treatment. Your patient file records everything that has happened so far. The lab and the pharmacy carry out tests and hand out medicine. Hospital rules decide what needs a senior doctor's signature. The discharge desk writes a clear summary for you to take home.
> 
> A ward manager coordinates all of them so things happen in the right order. If the pharmacy changes its software the doctor does not need retraining. Each desk does one job well.
> 
> **Reception is the input layer. The doctor is the brain. The file is the state store. The lab is the tool layer. The rules are policies. The discharge desk is the output layer. The ward manager is the controller.**

### 1.3 What You Will Learn in This Module

This lesson gives the full picture. The next lessons go deep into one part each.

- How agents read and clean their input
- How they reason and plan and carry out tasks
- How state and context and memory are managed
- How tools connect to real systems
- How control flow and the execution lifecycle work
- Stateless and stateful designs and deterministic and probabilistic behaviour
- How to design a full architecture from scratch

---

## 2. The Story: The Parcel Agent That Grew Too Big

Architecture problems rarely show up in the first week. They show up the first time someone asks for a change.

### 2.1 Version One

Dhruv works at a small logistics startup in Ahmedabad that delivers parcels across Gujarat. He builds a WhatsApp agent that answers questions like *where is my parcel*. Version one is a single function. It reads the message and calls the model and calls the tracking API and writes the reply all in one place. It works well for a month.

### 2.2 What Went Wrong

Then the requests arrive. Business wants the same agent on email. The team wants to try a cheaper model. A new tool for delivery rescheduling is needed. Every change means editing the same 400 line function. Adding email means copying the whole thing. Switching the model breaks the way tool calls are read. Nobody can test the reply format without calling the real tracking API.

### 2.3 The Layered Rewrite

Dhruv splits the agent into six layers with one job each. The rewrite takes two days. After that adding the email channel takes just one hour.

![Comparison of the single function version one with its mixed responsibilities and the layered version where email needed only a new output layer](../images/aad-core-architecture-of-an-ai-agent/rewrite-compare.png)

*Same job and same model. The layered version was simply easier to change and trust.*

---

## 3. The Six Layers

Here are the six layers of the core architecture. Learn their names well because the rest of this module uses them all the time.

- **Input Layer:** The input layer receives the raw message and turns it into clean structured data. In the parcel agent it pulls the AWB number out of the customer's message. It also rejects input that is empty or too long or unsafe. The next lesson covers this layer in detail.
- **Brain:** The brain is where reasoning and planning happen. Usually this is an LLM with a prompt. It looks at the request and the current state and decides the next step. It never calls tools directly. It only says which tool it wants. Real LLM APIs work exactly this way. With tool calling the model returns a tool name and its arguments as JSON and your own code decides whether to run it.
- **State Store:** The state store holds everything the agent knows during a task. Tool results and earlier messages and facts about the user all live here. The brain reads from it and the controller writes to it.
- **Tool Layer:** The tool layer holds every tool the agent can use. It runs a tool by name and returns a clean result. It also handles timeouts and retries so the brain never has to worry about a slow API.
- **Controller and Policies:** The controller runs the loop. It asks the brain for a decision and runs tools and updates the state and stops at the step limit. Before any action it runs the policy checks. These are the guardrails and approval rules from **Introduction to AI Agents**.
- **Output Layer:** The output layer turns the brain's final decision into a reply for the channel. On WhatsApp that is a short message. On email it can be longer with a greeting. The brain decides what to say and the output layer decides how to say it.

| Layer | Job | In the Parcel Agent |
|---|---|---|
| Input | Parse and check the raw message | Finds AWB4471 in the text |
| Brain | Reason and pick the next step | Decides to track the shipment |
| State store | Hold what the agent knows | Keeps the tracking result |
| Tool layer | Act on real systems | Calls the tracking API |
| Controller | Run the loop with limits and policies | Stops after 4 steps at most |
| Output | Format the reply for the channel | Writes the WhatsApp message |

---

## 4. How One Request Flows

Seeing one request travel through every layer makes the design concrete. Follow the arrows from top to bottom.

### 4.1 The Journey of One Message

![Sequence of one parcel question moving from the customer through the input layer to the controller which asks the brain and calls the tracking tool and finally renders the reply through the output layer](../images/aad-core-architecture-of-an-ai-agent/request-flow.png)

*One message through all six layers. Notice that only the controller talks to everyone.*

> 💡 **Step by Step**
> 
> - The customer writes *Where is my parcel awb4471?* The input layer finds AWB4471 and passes clean data on.
> - The controller asks the brain for the next step. The brain sees no tracking result yet and asks for `track_shipment`.
> - The controller runs the tool through the tool layer and saves the result in the state store.
> - It asks the brain again. Now the result is known so the brain chooses the reply type *shipment update*.
> - The output layer converts that into the final WhatsApp text.

### 4.2 Why the Controller Sits in the Middle

Notice that the brain never talks to tools and the input layer never talks to the output layer. Everything passes through the controller. This makes it the single place to add limits and logging and policy checks. It also means each other layer can be tested on its own. Agent frameworks keep this same shape under other names. The OpenAI Agents SDK calls it the Runner and LangGraph runs it as a compiled graph. When you meet those tools later you will recognise the controller inside them.

---

## 5. Design Principles

Three simple principles keep an agent architecture healthy as it grows.

### 5.1 One Job per Layer

If you cannot describe a layer's job in one short sentence it is doing too much. Version one of the parcel agent failed this test badly.

### 5.2 Clear Contracts Between Layers

Each layer should pass data in a fixed shape. The input layer always returns text and an AWB field. The brain always returns either a tool request or a reply type. When the shapes are fixed you can change what happens inside a layer without breaking its neighbours.

### 5.3 Swap Without Rewriting

![The same brain and tools sending a decision to an output layer that is chosen by channel and produces WhatsApp text or email or a spoken sentence](../images/aad-core-architecture-of-an-ai-agent/swap.png)

*Swapping one layer. The brain and tools stay the same and only the output layer changes per channel.*

A good test of your architecture is to swap one part. Can you change the model without touching tools? Can you add a channel by adding one output layer? If yes the layers are well separated.

> **Golden Rule**
> 
> Keep the brain away from tools and formatting. The brain decides and the other layers carry out and present. This one rule prevents most architecture tangles.

---

## 6. Build the Six Layers in Python

Here is the parcel agent with each layer written as a small Python class of its own. The `Brain` stands in for an LLM as in earlier lessons. This agent only reads data so its policy check is simply the step limit in the controller.

### 6.1 The Full Code

```python
import re

SHIPMENTS = {"AWB4471": {"status": "in transit", "city": "Surat", "eta": "Thursday"}}


class InputLayer:
    def parse(self, raw):
        text = raw.strip()
        match = re.search(r"AWB\d+", text.upper())
        return {"text": text, "awb": match.group(0) if match else None}


class StateStore:
    def __init__(self):
        self.facts = {}

    def save(self, key, value):
        self.facts[key] = value

    def get(self, key):
        return self.facts.get(key)


class ToolLayer:
    def __init__(self):
        self.tools = {"track_shipment": self.track_shipment}

    def track_shipment(self, awb):
        return SHIPMENTS.get(awb, {"status": "not found"})

    def run(self, name, **args):
        return self.tools[name](**args)


class Brain:
    def decide(self, request, state):
        if request["awb"] is None:
            return {"reply": "ask_for_awb"}
        if state.get("shipment") is None:
            return {"tool": "track_shipment", "args": {"awb": request["awb"]}, "save_as": "shipment"}
        return {"reply": "shipment_update"}


class OutputLayer:
    def render(self, kind, request, state):
        if kind == "ask_for_awb":
            return "Please share your AWB number. It starts with AWB."
        shipment = state.get("shipment")
        if shipment["status"] == "not found":
            return f"I could not find {request['awb']}. Please check the number."
        return f"{request['awb']} is {shipment['status']} near {shipment['city']}. Expected delivery {shipment['eta']}."


class Controller:
    def __init__(self, max_steps=4):
        self.input = InputLayer()
        self.brain = Brain()
        self.tools = ToolLayer()
        self.output = OutputLayer()
        self.max_steps = max_steps

    def handle(self, raw):
        state = StateStore()
        request = self.input.parse(raw)
        print(f"  input  -> {request}")
        for step in range(1, self.max_steps + 1):
            decision = self.brain.decide(request, state)
            print(f"  brain  -> {decision}")
            if "reply" in decision:
                return self.output.render(decision["reply"], request, state)
            result = self.tools.run(decision["tool"], **decision["args"])
            state.save(decision["save_as"], result)
            print(f"  tools  -> {result}")
        return "Sorry this is taking too long."


if __name__ == "__main__":
    agent = Controller()
    for message in ["Where is my parcel awb4471?", "Where is my parcel?"]:
        print("Customer:", message)
        print("Agent:", agent.handle(message))
        print()
```

### 6.2 What You Will See

Save the file as `parcel_agent.py` and run `python parcel_agent.py`.

```text
Customer: Where is my parcel awb4471?
  input  -> {'text': 'Where is my parcel awb4471?', 'awb': 'AWB4471'}
  brain  -> {'tool': 'track_shipment', 'args': {'awb': 'AWB4471'}, 'save_as': 'shipment'}
  tools  -> {'status': 'in transit', 'city': 'Surat', 'eta': 'Thursday'}
  brain  -> {'reply': 'shipment_update'}
Agent: AWB4471 is in transit near Surat. Expected delivery Thursday.

Customer: Where is my parcel?
  input  -> {'text': 'Where is my parcel?', 'awb': None}
  brain  -> {'reply': 'ask_for_awb'}
Agent: Please share your AWB number. It starts with AWB.
```

### 6.3 How the Code Works

1. **InputLayer.** `parse` uses a regular expression to find the AWB number and returns a fixed shape with text and awb.
2. **Brain.** `decide` returns either a tool request or a reply type. It never formats text and never calls a tool.
3. **ToolLayer.** `run` calls a tool by its name so the brain only needs to know names.
4. **StateStore.** A small dictionary that the controller writes to and the brain reads from.
5. **OutputLayer.** `render` turns a reply type into the final words for the customer.
6. **Controller.** `handle` wires everything together and stops after four steps.

### 6.4 Try These Changes Yourself

1. Ask about AWB9999. The agent should say it could not find that number.
2. Write an `EmailOutputLayer` with a greeting and a sign off and plug it into the controller. Nothing else should need to change.
3. Add a second tool called `reschedule_delivery` to the tool layer and see how little of the rest of the code you need to touch.

---

## 7. Common Mistakes

These mistakes turn a clean agent into version one of the parcel agent.

### 7.1 Mistakes Teams Make

- Letting the brain call APIs directly so tool errors leak into prompts.
- Formatting replies inside the prompt so every new channel needs a new prompt.
- Keeping state in global variables so two users can see each other's data.
- Skipping the controller and letting layers call each other freely.
- Changing the data shape between layers without updating every neighbour.

> **Golden Rule**
> 
> If a change in one layer forces edits in three others the boundaries are wrong. Fix the boundaries before adding features.

---

## 8. Interview Questions

Architecture questions show whether you can build agents that last. Draw the six layers when you answer.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the core layers of an agent architecture? | Input and brain and state store and tools and controller with policies and output. |
| Why should the brain not call tools directly? | So limits and policies and retries live in one place and the brain stays easy to swap. |
| What does the output layer do? | It turns the brain's decision into a reply that fits the channel. |
| What is a contract between layers? | A fixed data shape that one layer passes to the next. |
| How do you know your layers are well separated? | You can swap one part such as the model or a channel without changing the others. |

---

## 9. Quick Revision

Here is the core architecture in a few lines.

### 9.1 Points to Remember

- Architecture is how an agent's parts are divided and connected.
- The six layers are input and brain and state store and tools and controller and output.
- The controller sits in the middle and runs the loop with limits and policies.
- The brain decides and never calls tools or formats replies itself.
- Fixed data shapes between layers make each part easy to change.
- A good design lets you swap one part without rewriting the rest.

### 9.2 What Comes Next

The first layer any message meets is the input layer. In the next lesson **Agent Perception and Input Processing** you will learn how agents read and clean and check what comes in.

