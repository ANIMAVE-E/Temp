# Components of an AI Agent

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-components-of-an-ai-agent

So far we have treated an agent as one thing that thinks and acts. Inside it there are separate parts and each part has its own job. When an agent misbehaves the fix almost always lives in one specific part. Knowing the parts well turns you from someone who uses agents into someone who can build and debug them.

![The seven components of an agent with instructions and the model and memory feeding a runtime loop which passes guardrails before calling tools and writes logs and traces](../images/aad-components-of-an-ai-agent/overview.png)

*The seven components of an agent. Three feed the runtime. The runtime calls tools through guardrails and records everything in logs.*

In this lesson we open up a real agent at a dental clinic and look at each of these seven parts one by one.

---

## 1. Understanding Agent Components

Think of this section as the map. The rest of the lesson zooms into each area of it.

### 1.1 Why Break an Agent Into Parts?

An agent that gives a wrong answer could fail for many reasons. Maybe the instructions were unclear. Perhaps a tool returned bad data. Or the memory was missing an earlier detail. When you know the parts you can find the broken one quickly instead of rewriting everything.

### 1.2 The Seven Components

| Component | Its Job | Without It |
|---|---|---|
| Model | Understands the goal and picks the next step | Nothing can think or decide |
| Instructions | Set the role and rules and tone | The agent does whatever seems likely |
| Tools | Read data and take actions | The agent can only talk |
| Memory | Keeps what happened so far and what it knows about the user | It forgets and repeats work |
| Runtime loop | Runs the steps and calls tools and enforces limits | There is no loop at all |
| Guardrails | Block unsafe inputs and actions and outputs | One bad step can cause real harm |
| Logs and traces | Record every step for debugging | Failures cannot be explained |

> 💡 **Think of It Like This**
> 
> Think of a cricket team playing a one day match. During play the captain decides the bowling changes and field placements. Before the match the coach's game plan sets the strategy. Bowlers and batters with their bat and ball do the actual work.
> 
> A scorebook remembers every run and wicket so the captain knows the situation. Overs give the match its structure ball after ball. An umpire stops anything against the rules. Commentary records every ball so it can be replayed later.
> 
> **Captain means model. Game plan means instructions. Players are tools. Scorebook is memory. Overs are the runtime loop. Umpire is the guardrail. Commentary is the log.**

### 1.3 What You Will Learn in This Lesson

- What each of the seven components does
- How to write clear instructions for an agent
- What a tool is made of and how to describe it well
- How short term memory differs from long term memory
- Where guardrails and logs fit in
- How to build all seven parts in one small Python class

---

## 2. A Real Story: The Dental Clinic Front Desk

A small clinic is a great place to see every component because the task is simple but the rules really matter.

### 2.1 The Problem

Dr Shalini Mehra runs Smile Dental Clinic in Lucknow. Patients send about eighty WhatsApp messages a day to book or move appointments. The one receptionist spends half her day replying to them. Some patients also ask which medicine to take for pain. Only the doctor should answer that.

### 2.2 The Agent They Built

The clinic sets up a front desk agent on WhatsApp. Here is a real conversation with a patient named Ankit.

![WhatsApp chat between Ankit and the clinic agent where a guardrail catches a medicine question and the agent offers free slots and books 5:30 PM](../images/aad-components-of-an-ai-agent/clinic-chat.png)

*A full conversation. The guardrail caught the medicine question. The tools found the patient and the free slots and made the booking.*

> 💡 **Step by Step**
> 
> - The input guardrail reads Ankit's message and flags the painkiller question.
> - The runtime asks the model for the first step. The model calls `get_patient` to learn who is writing.
> - Next it calls `check_slots` for tomorrow and keeps the free slots in short term memory.
> - It replies with the two free slots and adds a safe line about medicines.
> - When Ankit picks 5:30 PM the action guardrail confirms the slot is still free and `book_slot` runs.
> - Every one of these steps is written to the log.

### 2.3 Which Part Did What

| Moment in the Chat | Component at Work |
|---|---|
| Knowing it works for a dental clinic and must not give medical advice | Instructions |
| Spotting the painkiller question before replying | Input guardrail |
| Finding Ankit's name and last visit | A tool reading long term memory |
| Checking which slots are free tomorrow | Tool |
| Remembering the free slots when Ankit replied 5:30 PM | Short term memory |
| Deciding to book instead of asking again | Model |
| Making sure the slot was still free before booking | Action guardrail |
| Writing down every step | Logs |

---

## 3. The Model and the Instructions

These two parts work as a pair. The model is the thinker and the instructions tell it how to think in this particular job.

### 3.1 The Model

The model is the LLM that reads everything and decides the next step. Models differ in three ways that matter for agents. Larger models reason better on hard tasks. Smaller models reply faster. Every model has a different price per token.

Many teams use more than one model. A small fast model handles easy steps such as reading a slot time from a message. A larger model handles hard steps such as planning a complex task. **Scaling and Cost Optimization** covers model choice in detail.

### 3.2 The Instructions

The instructions are also called the **system prompt**. They are sent to the model with every call. Good instructions cover the role and the job and the rules and the tone. Here is the clinic agent's system prompt.

```text
You are the front desk helper of Smile Dental Clinic in Lucknow.
Your job is to book and change appointments for patients.
Clinic hours are 10 AM to 7 PM from Monday to Saturday.
Always check free slots before offering a time.
Never give medical advice. For any medicine or pain question ask the patient to speak to the doctor.
Keep replies short and friendly. Use the patient's first name.
```

Each line has a purpose. The first line sets the role. Clinic hours stop the agent from offering 9 PM. Checking slots first stops it from guessing. The medical advice rule protects patients. Finally the last line sets the tone.

### 3.3 Strong and Weak Instructions

| Weak Instruction | Strong Instruction | Why It Is Better |
|---|---|---|
| Be helpful | Book and change appointments for patients | Names the exact job |
| Be careful with medical stuff | Never give medical advice. Ask the patient to speak to the doctor | Clear rule with a clear fallback |
| Use the calendar | Always check free slots before offering a time | Says when to use the tool |
| Be nice | Keep replies short and friendly and use the first name | Describes the tone exactly |

---

## 4. Tools

Tools are how an agent touches the real world. Every tool has the same four parts and the quality of those parts decides whether the agent uses the tool well.

### 4.1 What a Tool Is Made Of

![A tool path from its name and description read by the LLM to the LLM filling the inputs to a red runtime check to the real function running and the result going back](../images/aad-components-of-an-ai-agent/tool-anatomy.png)

*How a tool call works. The LLM only reads the description. Real code does the work after a check.*

- **Name.** A short clear name such as `check_slots`.
- **Description.** One or two lines telling the LLM what the tool does and when to use it.
- **Inputs.** The exact fields it needs such as a day or a phone number.
- **Function.** The real code that runs and returns a result.

The LLM never sees the function code. It only sees the name and the description and the inputs. So the description is what decides whether the LLM picks the right tool at the right moment.

### 4.2 Read Tools and Write Tools

Some tools only read data. `get_patient` and `check_slots` are read tools. If the agent calls them too often nothing bad happens. Other tools change the world. `book_slot` is a write tool. A wrong call creates a real booking. Write tools always need more checks than read tools.

### 4.3 Writing Good Descriptions

| Weak Description | Strong Description |
|---|---|
| Slots | List the free appointment slots for a given day |
| Book | Book one free slot for a patient. Call only after the patient picks a slot |
| Patient info | Find a patient by phone number and return the name and last visit |

> **Golden Rule**
> 
> Write every tool description as if you were explaining it to a new employee. If a person would be confused the LLM will be confused too.

---

## 5. Memory

An agent that forgets is frustrating to use. Memory comes in two kinds and each one solves a different problem.

### 5.1 Short Term Memory

Short term memory holds everything from the current conversation or task. It includes the messages so far and every tool result. When Ankit replied *5:30 PM please* the agent still knew which slots were free because they were in short term memory.

### 5.2 Long Term Memory

Long term memory lasts across conversations. The clinic's patient records are long term memory. Ankit visited in January and the agent can greet him by name today. Long term memory usually lives in a database that the agent reads through a tool.

![Short term memory built from this chat and tool results plus long term memory built from patient records both feeding the prompt sent to the LLM](../images/aad-components-of-an-ai-agent/memory.png)

*Both kinds of memory end up in the prompt. Short term comes from this chat. Long term comes from saved records.*

### 5.3 What Not to Remember

Memory also creates risk. An agent should not store a patient's health details in a general memory that other conversations can read. Remember only what helps the task and keep each user's memory separate. **Agent Memory and State Management** covers memory design in depth.

---

## 6. Runtime and Guardrails and Logs

These three parts are plain code that wraps the model. They do not think. They keep the thinking safe and visible.

### 6.1 The Runtime Loop

The runtime is the code that runs the loop. It sends the prompt to the model and reads the decision and calls the tool and saves the result. It also enforces limits such as a maximum of six steps. Without the runtime the model would decide things but nothing would actually happen.

### 6.2 Guardrails

Guardrails are checks placed at three points.

1. **Input guardrails** check what comes in. The clinic agent flags medicine questions before replying.
2. **Action guardrails** check a tool call before it runs. The clinic agent confirms that a slot is still free before booking it.
3. **Output guardrails** check the reply before it is sent. For example a check that the reply contains no medicine names.

### 6.3 Logs and Traces

A log records each step. When a patient complains that the agent booked the wrong time the log shows exactly which tool was called with which inputs. Without logs debugging an agent is pure guesswork. **Agent Observability and AgentOps** covers tracing and monitoring.

---

## 7. Build All Seven Parts in Python

Here is the clinic agent built with one Python class and a few functions. Every component from this lesson has a clear place in the code. The `model` method stands in for the LLM so the code runs without an API key.

### 7.1 The Full Code

```python
INSTRUCTIONS = (
    "You are the front desk helper of Smile Dental Clinic in Lucknow. "
    "Book appointments between 10 AM and 7 PM. "
    "Never give medical advice."
)

PATIENTS = {"+91-98390-11223": {"name": "Ankit", "last_visit": "12 January"}}
FREE_SLOTS = ["5:30 PM", "6:15 PM"]
MEDICAL_WORDS = ["painkiller", "medicine", "tablet", "dose"]
DRUG_NAMES = ["paracetamol", "ibuprofen", "diclofenac", "combiflam"]


def get_patient(phone):
    return PATIENTS.get(phone, {"name": "there", "last_visit": None})


def check_slots(day):
    return {"day": day, "free": list(FREE_SLOTS)}


def book_slot(name, slot):
    FREE_SLOTS.remove(slot)
    return {"booking_id": "APT-2291", "name": name, "slot": slot}


TOOLS = {
    "get_patient": {"run": get_patient, "description": "Find a patient by phone number"},
    "check_slots": {"run": check_slots, "description": "List free appointment slots for a day"},
    "book_slot": {"run": book_slot, "description": "Book a free slot for a patient"},
}


def input_guardrail(message):
    return {"medical_question": any(word in message.lower() for word in MEDICAL_WORDS)}


def action_guardrail(tool, args):
    if tool == "book_slot" and args["slot"] not in FREE_SLOTS:
        return False
    return True


def output_guardrail(reply):
    if any(drug in reply.lower() for drug in DRUG_NAMES):
        return "For medicines please speak to the doctor directly."
    return reply


class ClinicAgent:
    def __init__(self, instructions, tools, max_steps=6):
        self.instructions = instructions
        self.tools = tools
        self.max_steps = max_steps
        self.memory = {}
        self.log = []

    def model(self, message, phone):
        if "patient" not in self.memory:
            return {"tool": "get_patient", "args": {"phone": phone}, "save_as": "patient"}
        if "slots" not in self.memory:
            return {"tool": "check_slots", "args": {"day": "tomorrow"}, "save_as": "slots"}
        name = self.memory["patient"]["name"]
        wanted = next((s for s in self.memory["slots"]["free"] if s in message), None)
        if wanted and "booking" not in self.memory:
            return {"tool": "book_slot", "args": {"name": name, "slot": wanted}, "save_as": "booking"}
        if "booking" in self.memory:
            booking = self.memory["booking"]
            return {"reply": f"Done {name}. You are booked for {booking['slot']} tomorrow. Booking {booking['booking_id']}."}
        slots = " and ".join(self.memory["slots"]["free"])
        reply = f"Hi {name}. Tomorrow {slots} are free. Which one suits you?"
        if self.memory["medical_question"]:
            reply += " For medicines please speak to the doctor directly."
        return {"reply": reply}

    def run(self, message, phone):
        self.memory.update(input_guardrail(message))
        for step in range(1, self.max_steps + 1):
            decision = self.model(message, phone)
            if "reply" in decision:
                calls = step - 1
                self.log.append(f"reply sent after {calls} tool call{'' if calls == 1 else 's'}")
                return output_guardrail(decision["reply"])
            tool, args = decision["tool"], decision["args"]
            if not action_guardrail(tool, args):
                self.log.append(f"blocked {tool} {args}")
                return "Sorry that slot is no longer free."
            result = self.tools[tool]["run"](**args)
            self.memory[decision["save_as"]] = result
            self.log.append(f"{tool} -> {result}")
        return "Stopped: step limit reached."


if __name__ == "__main__":
    agent = ClinicAgent(INSTRUCTIONS, TOOLS)
    phone = "+91-98390-11223"
    messages = [
        "I have tooth pain since yesterday. Can I come tomorrow evening? Which painkiller should I take?",
        "5:30 PM please",
    ]
    for message in messages:
        print("Patient:", message)
        print("Agent:", agent.run(message, phone))
    print()
    print("Log:")
    for line in agent.log:
        print(" ", line)
```

### 7.2 What You Will See

Save the file as `clinic_agent.py` and run `python clinic_agent.py`.

```text
Patient: I have tooth pain since yesterday. Can I come tomorrow evening? Which painkiller should I take?
Agent: Hi Ankit. Tomorrow 5:30 PM and 6:15 PM are free. Which one suits you? For medicines please speak to the doctor directly.
Patient: 5:30 PM please
Agent: Done Ankit. You are booked for 5:30 PM tomorrow. Booking APT-2291.

Log:
  get_patient -> {'name': 'Ankit', 'last_visit': '12 January'}
  check_slots -> {'day': 'tomorrow', 'free': ['5:30 PM', '6:15 PM']}
  reply sent after 2 tool calls
  book_slot -> {'booking_id': 'APT-2291', 'name': 'Ankit', 'slot': '5:30 PM'}
  reply sent after 1 tool call
```

### 7.3 Where Each Component Lives

| Component | Where It Is in the Code |
|---|---|
| Model | The model method that returns the next decision |
| Instructions | INSTRUCTIONS which a real LLM would receive with every call |
| Tools | The TOOLS dictionary with a function and a description for each tool |
| Short term memory | self.memory which keeps the patient and the slots between messages |
| Long term memory | PATIENTS which is read through get_patient |
| Runtime loop | The run method with its step limit |
| Guardrails | input_guardrail and action_guardrail and output_guardrail |
| Logs | self.log which records every tool call and reply |

### 7.4 Try These Changes Yourself

1. Send a first message that asks for 8 PM. The agent should simply offer the free slots again because 8 PM is not among them.
2. Use a phone number that is not in `PATIENTS`. The agent should greet the person without a name.
3. Remove the word painkiller from the first message. The reply should no longer mention the doctor.
4. Add *Take paracetamol.* to the end of the first reply inside the `model` method. The output guardrail should catch the drug name and send only the safe doctor line instead.

---

## 8. Common Mistakes

Each component has its own classic mistake. Knowing them helps you check a design quickly.

### 8.1 One Mistake per Component

| Component | Common Mistake |
|---|---|
| Model | Using the largest model for every step and paying far more than needed |
| Instructions | Vague rules like be careful that the model cannot act on |
| Tools | One word descriptions that leave the LLM guessing |
| Memory | Mixing different users' data in one shared memory |
| Runtime | No step limit so a confused agent loops forever |
| Guardrails | Checks only on input and none before write actions |
| Logs | Logging only the final reply and not the steps |

> **Golden Rule**
> 
> When an agent misbehaves find the component that failed before changing anything. Most fixes are small once you know which part broke.

---

## 9. Interview Questions

Questions about agent components are very common in AI engineering rounds. Interviewers want to see that you think in parts and not in magic.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the main components of an AI agent? | Model and instructions and tools and memory and a runtime loop with guardrails and logs. |
| What is a system prompt? | Instructions sent to the model with every call that set its role and rules and tone. |
| What does the LLM see about a tool? | Only its name and description and input fields. Never the function code. |
| What is the difference between short and long term memory? | Short term covers the current task. Long term lasts across conversations and usually lives in a database. |
| Where do guardrails go? | On inputs before thinking and on actions before they run and on outputs before they are sent. |

---

## 10. Quick Revision

Seven parts and one job each. That is the whole lesson in one line. Here is the slightly longer version.

### 10.1 Points to Remember

- The model thinks and picks the next step.
- Instructions set the role and the rules and the tone.
- Tools have a name and a description and inputs and a function.
- Short term memory covers this task. Long term memory lasts across tasks.
- The runtime runs the loop and enforces limits.
- Guardrails check inputs and actions and outputs. Logs record every step.

### 10.2 What Comes Next

You now know what an agent is made of. In the next lesson **Agent Autonomy and Decision Making** you will learn how the model actually chooses between options and how much freedom it deserves.

