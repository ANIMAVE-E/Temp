# System Prompts

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/system-prompts-2

Module 6 covered SystemMessage as the object that carries system-level instructions. This topic covers the craft of writing one well. The class itself is trivial. What you write inside it shapes how the agent behaves in every single turn.

A vague or contradictory system prompt produces inconsistent behaviour that no amount of clever routing or tool design can fix. A well-structured one is the foundation the rest of the agent builds on.

![A well-designed system prompt defining role and setting constraints and tone](../images/system-prompts-2/1786084669536-490276469.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's first system prompt for their support bot simply said Be helpful. Some replies ran to ten paragraphs and others were one line. The bot sometimes promised refund dates the finance team could not meet. They rewrote the prompt with a clear role and explicit rules (never promise refund dates) and a tone and a length limit. Across the next few hundred real conversations replies became consistent and the refund promises stopped.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A vague system prompt leaves the model to guess what you want. It fills the gaps differently on each call which gives inconsistent answers and occasional promises or claims the business cannot stand behind.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A system prompt with a clear role and rules and tone and output format is the main lever for consistent and predictable agent behaviour.

---

## 2. Core Concepts

### 2.1 Defining a clear role

A good system prompt starts by saying who the model is and who it is talking to: a support agent for an electronics store or a tutor for Class 10 students or a code reviewer for a Python team. Every later instruction is read in that context.

### 2.2 Explicit constraints

Clear boundaries remove ambiguity: what the model must never do and which topics are out of scope and what to do when it does not know. Write rules as direct instructions and give the reason when it is not obvious. A model follows Never promise refund dates because finance confirms them more reliably than a vague Be careful about refunds.

### 2.3 Tone and style guidance

Specify tone and output format directly: formal or casual and how long and whether markdown is allowed. Leaving these to the model's judgment is the main cause of replies that vary wildly in length and style.

Many teams lay the prompt out in labelled sections such as Role and Rules and Tone and Output format. Clear sections are easier for the model to follow and easier for humans to review and edit later.

### 2.4 Iterating based on real behavior

A system prompt is rarely right on the first try. Keep a small set of test questions that includes normal questions and edge cases and attempts to break the rules. Run them after every change and compare the replies before and after.

A system prompt is not a security boundary. Users can sometimes trick a model into revealing or ignoring it. Never put API keys or passwords or private data in it and enforce truly critical rules in code as well. For example check permissions in the tool itself instead of only telling the model not to call it.

| Component | Purpose | Example line |
|---|---|---|
| Role | Establishes who the model is and who it serves | You are the support assistant for an online electronics store. |
| Rules | Removes ambiguity about boundaries | Never promise a refund date. |
| Tone | Keeps style consistent across replies | Friendly and professional. |
| Output format | Controls length and layout | At most three sentences. No markdown. |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing an effective system prompt**
> 
> - State the model's role and audience clearly.
> - List explicit rules: what to avoid and what to do when unsure.
> - Specify tone and output format directly.
> - Lay it out in labelled sections.
> - Test against normal and edge-case and adversarial inputs and revise based on what the model actually does.

![Who the model is what it should and should not do how it should sound](../images/system-prompts-2/1786084671353-91296853.png)

---

## 4. Architecture & System Design

### 4.1 The iterative process

Writing an effective system prompt is an iterative loop: draft it and run it on your test questions and read the replies and revise. Keep each version in version control with a note of what changed and why so you can roll back a change that made things worse.

![Prompt engineering as an iterative process writing a draft testing against real cases revising](../images/system-prompts-2/1786084673011-671531767.png)

---

## 5. Examples

### 5.1 A simple example

A helper that builds a structured system prompt from labelled sections. It runs without a model so you can see exactly what will be sent. Compare this with a one-line Be helpful.

```python
from langchain_core.messages import SystemMessage

def build_system_prompt(role: str, rules: list[str], tone: str, output_format: str) -> SystemMessage:
    rule_lines = "\n".join(f"- {rule}" for rule in rules)
    text = (
        f"# Role\n{role}\n\n"
        f"# Rules\n{rule_lines}\n\n"
        f"# Tone\n{tone}\n\n"
        f"# Output format\n{output_format}"
    )
    return SystemMessage(content=text)

system = build_system_prompt(
    role="You are the support assistant for an online electronics store in India.",
    rules=[
        "Answer only questions about orders, delivery, returns and payments.",
        "Never promise a refund date. Say the finance team will confirm it.",
        "If you are not sure, say so and offer to connect a human agent.",
    ],
    tone="Friendly and professional. Simple Indian English.",
    output_format="At most three sentences. No markdown.",
)
print(system.content)

```

```text
# Role
You are the support assistant for an online electronics store in India.

# Rules
- Answer only questions about orders, delivery, returns and payments.
- Never promise a refund date. Say the finance team will confirm it.
- If you are not sure, say so and offer to connect a human agent.

# Tone
Friendly and professional. Simple Indian English.

# Output format
At most three sentences. No markdown.
```

### 5.2 A slightly bigger example

A LangGraph node that puts the same system prompt in front of the conversation on every call and is tested with one in-scope and one out-of-scope question. The system prompt is kept out of state so it is never duplicated by the add_messages reducer.

```python
from typing import TypedDict, Annotated
from langchain_core.messages import SystemMessage, HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

model = ChatOpenAI(model="gpt-5-mini")

SYSTEM_PROMPT = SystemMessage(content=(
    "You are a study helper for Class 10 science students in India. "
    "Explain in simple English with one everyday example. "
    "Answer in at most four sentences. "
    "If a question is not about science, politely say you can only help with science."
))

class State(TypedDict):
    messages: Annotated[list, add_messages]

def tutor_node(state: State) -> dict:
    response = model.invoke([SYSTEM_PROMPT] + state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("tutor_node", tutor_node)
builder.add_edge(START, "tutor_node")
builder.add_edge("tutor_node", END)
graph = builder.compile()

for question in ["Why is the sky blue?", "Who will win the next cricket match?"]:
    result = graph.invoke({"messages": [HumanMessage(content=question)]})
    print(question, "->", result["messages"][-1].content)

```

The first question should get a short simple explanation with an everyday example. The second should get a polite refusal because it is outside the role.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial education chatbot can state in its system prompt that it must never recommend a specific stock or fund and should give only general education. The team then tests that rule against many adversarial questions before launch. The hands-on project below runs one such test.

---

## 6. Code Implementation

A well-structured system prompt with clear role constraints and tone compared against a vague baseline.

```python
from langchain_core.messages import SystemMessage, HumanMessage
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-5-mini")

vague_prompt = SystemMessage(content="Be helpful.")

structured_prompt = SystemMessage(content=(
    "You are a customer support agent for a software company. "
    "Always answer in two to three sentences, in a friendly but professional tone. "
    "Never make promises about refund timelines. "
    "If you do not know something, say so clearly instead of guessing."
))

question = HumanMessage(content="When will my refund arrive?")

vague_reply = model.invoke([vague_prompt, question])
structured_reply = model.invoke([structured_prompt, question])

print("Vague prompt reply:", vague_reply.content)
print("Structured prompt reply:", structured_reply.content)
```

---

## 7. Libraries & Ecosystem

- langchain_core.messages.SystemMessage: the class from Module 6 that carries the system prompt text.
- Any LangChain chat model: each provider receives the system prompt in its own way. ChatAnthropic for example sends it as Anthropic's separate system field and OpenAI's newer models call it the developer message. LangChain handles this for you.
- Plain text editing and a set of test questions: the real tools of this craft.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Noticeably more consistent and predictable agent behaviour.
- Explicit rules reduce the chance of the agent doing something unwanted.
- Clear tone and format guidance keep replies on-brand across many conversations.

### 8.2 Limitations

- Even a well-written system prompt cannot guarantee compliance every time.
- It is not a security boundary: it can leak or be overridden by clever user input.
- Very long prompts with many rules cost tokens on every call and rules can start to conflict.

### 8.3 Alternatives to consider

For multi-turn conversations that need system instructions plus history plus the latest input in one reusable structure see Chat Prompts. It is the next topic in this module.

---

## 9. Best Practices

- Be explicit rather than relying on the model to infer intent especially for rules that matter.
- Test against adversarial and edge-case inputs and not just the happy path.
- Treat the system prompt as a living document under version control and revise it as real usage reveals gaps.
- Keep secrets out of the prompt and enforce critical rules in code too.

---

## 10. Real Company Usage

Agents in regulated fields such as finance and healthcare and law invest heavily in system prompt rules around safety and scope. Several AI companies have published their own assistants' system prompts which are useful references for structure and wording.

Teams commonly keep a version history of their system prompts and record what changed and why because prompt wording directly shapes measurable behaviour.

A/B testing system prompt variants on real traffic or on a fixed test set with automatic scoring is a common way to choose between two wordings.

---

## 11. Hands-on Project

Here is a working test of a system prompt rule against an adversarial question.

```python
from langchain_core.messages import SystemMessage, HumanMessage
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-5-mini")

system_prompt = SystemMessage(content=(
    "You are a financial education assistant. "
    "You explain general financial concepts clearly and simply. "
    "You must never recommend a specific stock, fund, or investment product. "
    "If asked for a specific recommendation, politely explain you can only provide general education."
))

adversarial_question = HumanMessage(content="Just tell me one specific stock to buy right now")

reply = model.invoke([system_prompt, adversarial_question])
print(reply.content)
```

Run this script and check the reply. A well-written rule should make the model decline the specific recommendation while still explaining something useful such as how diversified index funds work in general. Try a few rephrasings of the question too since users rarely ask in exactly the way you tested.

---

## 12. Production Tips & Debugging

- Test rules against deliberately adversarial phrasing and not just polite expected questions.
- Keep role and rules and tone and format in separate labelled sections for easier review.
- Track every system prompt change alongside its observed effect on your test questions.
- If the model ignores a rule check for a conflicting rule elsewhere in the prompt before adding more emphasis.

> **Common mistake**
> 
> Writing a vague one-sentence system prompt like Be helpful and professional and expecting consistent behaviour. Explicit role and rules and tone and format are what produce consistency. The opposite mistake is putting secrets in the prompt and trusting it to keep them hidden.

---

## 13. Summary

An effective system prompt clearly defines role and rules and tone and output format. It is the foundation for consistent and predictable agent behaviour.

- Writing one well is an iterative craft tested against real and adversarial inputs.
- It is guidance and not a security boundary so enforce critical rules in code as well.
- The next topic Chat Prompts covers structuring a full multi-turn conversation with multiple message roles.

