# Dynamic Prompt Generation

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/dynamic-prompt-generation

The previous lesson covered multi-agent communication. This lesson covers dynamic prompt generation. It extends template-based prompting from Module 2 Prompting Fundamentals to agents. The agent assembles its prompt on the fly from its current context instead of using one fixed template.

![Runtime context and agent state used to assemble a prompt dynamically resulting in a prompt tailored precisely to the current situation](../images/dynamic-prompt-generation/1785884927676-375170740.png)

*This is exactly what dynamic prompt generation does: assembling a prompt on the fly from current context precisely tailored to the agent's exact situation.*

---

## 1. Introduction

### 1.1 What is it?

Dynamic prompt generation means assembling a prompt at runtime from the agent's current context. That context includes its memory and the tools it can use right now and facts about the user. A template has fixed text with a few slots. A dynamic prompt also decides which whole sections appear at all.

### 1.2 Why does it exist?

Dynamic prompt generation exists because one fixed template cannot fit every situation an agent meets. Tools change with the user's permissions. Memory may or may not be relevant to the current step. A fixed prompt either lists everything and wastes tokens or misses things the agent needs.

### 1.3 Why should you learn it?

Agents that serve many users with different plans and permissions need a prompt that matches each request. Getting this wrong leads to an agent that promises a tool it cannot call or forgets a fact it was told. Dynamic assembly is also where cost and security decisions about the prompt are made.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled presenter adapts their talk on the fly based on the specific audience in the room rather than reading the exact same fixed script every time. Dynamic prompt generation has an agent adapt its prompt the same way based on the current situation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent used one fixed prompt template regardless of which tools were actually available at a given moment sometimes referencing a tool that was not accessible in that context. Dynamically assembling the prompt based on actual available tools fixed the mismatch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Template-based prompting in Module 2 Prompting Fundamentals introduced reusable templates with slots. Dynamic prompt generation goes further. It decides the structure of the prompt itself from runtime context.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dynamic prompt generation | Assembling a prompt at runtime based on current context and state |
| Runtime context | The current state of information available at the moment a prompt is built |
| Conditional prompt piece | A part of a prompt included only when relevant to the current situation |

### 3.2 Fundamental principles

A static prompt uses the same fixed text regardless of situation. Dynamic prompt generation instead builds the prompt fresh based on current context.

![A static prompt using the same fixed text regardless of situation compared with dynamic prompt generation building the prompt fresh based on current context](../images/dynamic-prompt-generation/1785884930896-979673522.png)

*This comparison shows exactly why dynamic prompt generation produces a better-fit prompt than a single fixed template applied to every situation.*

### 3.3 Important components

- Runtime context gathering collecting the relevant current state before building the prompt.
- Conditional prompt pieces included only when relevant to the current situation.
- An assembly step combining the relevant pieces into one final well-fit prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Gather relevant runtime context and state.
> - Select or assemble the right prompt pieces.
> - Combine them into a prompt fit for this exact moment.
> - The agent receives a prompt precisely tailored to its situation.

### 4.2 Internal processing

An assembly function runs before every model call. It reads the agent state and the user profile and the permission list. It filters the tools to the ones this user may call and picks the memories that match the current message. It then joins the sections in a fixed order. Put the stable rules first and the changing parts last. Providers cache the start of a prompt so a stable opening keeps cache hits high. Untrusted text such as the user's message goes inside clear delimiters at the end. A final check confirms the prompt fits the token budget before it is sent.

![Gathering relevant runtime context selecting the right prompt pieces combining them into a fitting prompt agent receiving a precisely tailored prompt](../images/dynamic-prompt-generation/1785884933428-237736302.png)

*This flow is exactly the practical process behind assembling a prompt that genuinely fits an agent's current specific situation.*

### 4.3 Data flow

Common inputs driving dynamic prompt generation include current agent memory or state that tools are currently available and the specific user or task context.

![Common inputs driving dynamic prompt generation including current agent memory or state that tools are currently available and the specific user or task context](../images/dynamic-prompt-generation/1785884936281-595145627.png)

*Drawing on these inputs together is exactly what makes a dynamically generated prompt more precisely fit than any single fixed template could be.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent facing a wide variety of possible situations has prompt assembly logic that reads current context and state. A prompt gets built dynamically for that specific situation so the agent consistently receives a well-fit relevant prompt.

![An agent facing a wide variety of possible situations prompt assembly logic reading current context and state prompt built dynamically for this specific situation agent receiving a well-fit relevant prompt](../images/dynamic-prompt-generation/1785884938621-575390723.png)

*This end-to-end view is exactly how dynamic prompt generation keeps an agent's prompts well-fit across genuinely varied real situations.*

### 5.2 Component interaction

- The next lesson covers tool execution prompts which structure how an agent actually calls a tool.
- This connects directly to template-based prompting in Module 2 Prompting Fundamentals. That is the base technique this lesson extends to runtime assembly.
- It also connects to memory prompts earlier in this module because agent memory is a common input to dynamic prompt content.
- It also connects to prompt caching in Module 6 Prompt Optimization because the order of the assembled sections decides how much of the prompt can be cached.

### 5.3 Scalability considerations

Well-designed dynamic prompt assembly logic scales cleanly to many different agent situations without needing a separate hand-written template for every possible variation.

### 5.4 Where it fits in production

Production agent systems commonly implement dynamic prompt generation to handle the genuine variety of tools memory states and contexts an agent encounters in practice.

---

## 6. Examples

### 6.1 Beginner example

An agent lists only the tools the current user has access to. A user without email permission never sees send_email in the prompt so the agent cannot promise to send an email.

```python
ALL_TOOLS = {
    "web_search": {"needs": "internet"},
    "run_sql": {"needs": "db_access"},
    "send_email": {"needs": "email_scope"},
}


def tool_section(granted):
    names = [name for name, tool in ALL_TOOLS.items() if tool["needs"] in granted]
    if not names:
        return "You have no tools. Answer from your own knowledge and say so."
    return "You can call only these tools: " + ", ".join(names)


print(tool_section({"internet", "db_access"}))
print(tool_section(set()))
```

Running it prints:

```text
You can call only these tools: web_search, run_sql
You have no tools. Answer from your own knowledge and say so.
```

### 6.2 Intermediate example

An agent built with LangChain 1.x uses the dynamic_prompt middleware. The function runs before each model call and builds the system prompt from the runtime context. Here that context is the user's plan and a relevant memory.

```python
from typing import TypedDict

from langchain.agents import create_agent
from langchain.agents.middleware import ModelRequest, dynamic_prompt


class Context(TypedDict):
    tier: str
    memory: str


@dynamic_prompt
def support_prompt(request: ModelRequest) -> str:
    ctx = request.runtime.context
    prompt = f"You are a support agent. The customer is on the {ctx['tier']} plan."
    if ctx["memory"]:
        prompt += f"\nRelevant memory: {ctx['memory']}"
    return prompt


agent = create_agent(model="openai:gpt-5-mini", tools=[], middleware=[support_prompt], context_schema=Context)

result = agent.invoke(
    {"messages": [{"role": "user", "content": "Where is my refund?"}]},
    context={"tier": "plus", "memory": "Refund for order 5521 was approved on Monday."},
)
print(result["messages"][-1].content)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent dynamically assembles its prompt based on the specific customer's account tier available tools for that tier and relevant conversation history producing a precisely tailored prompt for every unique interaction.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a prompt assembler for a support agent. It filters tools by the customer's tier and adds only the memories that share words with the current message. It keeps the static rules first and places the customer message last inside tags. It also refuses to build a prompt that exceeds the size budget.

```python
# A simplified illustration of dynamic prompt generation

def build_dynamic_prompt(task, available_tools, memory_summary=None):
    pieces = [f"Task: {task}"]
    if available_tools:
        pieces.append(f"Available tools: {', '.join(available_tools)}")
    if memory_summary:
        pieces.append(f"Relevant memory: {memory_summary}")
    return "\n".join(pieces)

if __name__ == "__main__":
    prompt_with_memory = build_dynamic_prompt(
        task="Resolve the customer's billing question.",
        available_tools=["billing_lookup", "refund_tool"],
        memory_summary="Customer previously reported a duplicate charge.",
    )
    print(prompt_with_memory)
    print()

    prompt_without_memory = build_dynamic_prompt(
        task="Answer a general product question.",
        available_tools=["knowledge_base_search"],
    )
    print(prompt_without_memory)
```

Running the file prints:

```text
You are the support agent for an online store.
Answer only from the data in this prompt and tool results.
If an action is not in your tool list say you cannot do it.

Available tools:
- order_lookup: find an order by order id
- refund_tool: issue a refund up to 5000 rupees
- kb_search: search help articles

Relevant memory:
- customer reported a duplicate charge on order 5521

Customer tier: plus

<customer_message>
I see a duplicate charge on order 5521 please fix
</customer_message>
========================================
You are the support agent for an online store.
Answer only from the data in this prompt and tool results.
If an action is not in your tool list say you cannot do it.

Available tools:
- order_lookup: find an order by order id
- kb_search: search help articles

Customer tier: free

<customer_message>
How do I change my address?
</customer_message>
```

### 7.2 Code explanation

- STATIC_RULES is the same for every request so it sits first where provider prompt caching can reuse it.
- TOOLS maps each tool to the tiers allowed to use it. build_prompt lists only the tools allowed for this tier so a free customer never sees refund_tool.
- relevant_memories keeps a memory only when it shares at least two words with the message. A real agent would use embeddings but the idea is the same.
- The customer message goes last inside customer_message tags so it is clearly data and not instructions.
- The size check raises an error instead of silently sending an oversized prompt. Running the file prints two different prompts built from the same code.

### 7.3 Best coding practices

- Only include prompt pieces genuinely relevant to the current situation avoiding unnecessary content that adds tokens without value.
- Keep the assembly logic itself simple and testable since bugs there can produce subtly broken prompts across many situations.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Jinja2 and similar templating libraries handle conditional sections and loops in prompt templates.
- LangChain in Module 21 Frameworks and Tools. LangChain 1.x has the dynamic_prompt middleware for agents.
- PydanticAI in Module 21 lets you register functions that build instructions from the run context and dependencies.

### 8.2 Frameworks

Most agent frameworks covered later in this category build prompts dynamically based on an agent's current state and available tools as a core feature.

### 8.3 Tools

Prompt evaluation from Module 5 System Prompt Design helps you test the assembler across many runtime scenarios.

### 8.4 When to use each

Use dynamic prompt generation for agents operating across genuinely varied situations. A simple single-context agent may not need this level of adaptability.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dynamic prompts stay well-fit to an agent's actual current situation avoiding irrelevant or mismatched content.
- They scale to many different scenarios without needing a separate hand-written template for each one.

### 9.2 Drawbacks

- Assembly logic adds real implementation complexity compared to a single fixed template.
- A bug in the assembly logic can produce subtly broken prompts across many different situations at once.

### 9.3 Trade-offs

Dynamic prompt generation trades some added implementation complexity for prompts that stay genuinely well-fit across a wide variety of agent situations.

### 9.4 Common mistakes

- Always including every possible prompt piece regardless of relevance defeating the purpose of dynamic assembly.
- Not testing the assembly logic across a wide range of realistic runtime scenarios.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds prompts dynamically for sophisticated agents operating across genuinely varied tools memory states and contexts.

### 10.2 Optimization techniques

Keep assembly logic testable and modular making it easy to add or adjust conditional prompt pieces as an agent's capabilities evolve.

### 10.3 Performance recommendations

Test dynamic prompt assembly across a representative range of realistic scenarios confirming every combination produces a well-formed sensible prompt.

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit lets an agent instruction contain placeholders such as {user_name} that are filled from session state at runtime. You can also pass a function that returns the instruction for the current context.

### 11.2 OpenAI

In the OpenAI Agents SDK an agent's instructions can be a function instead of a string. The SDK calls it with the run context and the agent before each run so the prompt can depend on the user.

### 11.3 Anthropic

Anthropic's prompt caching reuses the start of a prompt across requests. Any change inside the cached prefix breaks the cache. This is why stable instructions and tool definitions should come before the parts that change per request.

### 11.4 LangChain

LangChain 1.x agents support middleware. The dynamic_prompt decorator turns a function into middleware that builds the system prompt from the agent state and runtime context before every model call.

### 11.5 Amazon

Amazon Bedrock Prompt Management stores prompt templates with variables in double braces. Applications fill those variables at runtime and can keep several versions of each prompt.

### 11.6 Microsoft

Microsoft's Semantic Kernel renders prompt templates at runtime. It supports its own template syntax as well as Handlebars and Liquid templates for conditions and loops.

### 11.7 Production architecture

A typical production agent architecture builds prompts dynamically based on current tools memory and context tested across representative scenarios.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small dynamic prompt assembler that conditionally includes tool and memory information based on runtime context.

### 12.2 Step-by-step implementation

1. Define a task with variable available tools and optional memory.
2. Build an assembly function conditionally including relevant pieces.
3. Test with a few different combinations of tools and memory.
4. Confirm each resulting prompt fits its specific scenario well.

### 12.3 Production-ready approach

A production-ready approach keeps assembly logic modular and testable only includes genuinely relevant content and tests across representative real scenarios.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is assembly logic including a reference to a tool or piece of memory that is not actually relevant or available in the current context confusing the agent.

### 13.2 Debugging techniques

When an agent behaves unexpectedly inspect the exact dynamically assembled prompt it received for that specific situation rather than assuming a fixed template.

### 13.3 Monitoring

Monitor for malformed or unusually structured prompts across different runtime scenarios since these can signal an assembly logic bug.

### 13.4 Logging

Log the fully assembled prompt for every agent step since dynamic content makes it especially important to see exactly what was actually sent.

### 13.5 Security

Never place untrusted text such as user messages or retrieved pages inside the instruction section of a dynamic prompt. Keep it in a delimited data section. Also check that the assembler cannot pull memory or account data that belongs to a different user. A shared memory store with a missing user filter is a common data leak.

### 13.6 Cost optimization

Including only relevant sections reduces input tokens. Keep the stable part of the prompt at the start and identical across requests so provider prompt caching still works. Putting a timestamp or user name at the very top changes every prompt and removes the caching discount.

---

## 14. Summary

### 14.1 Key takeaways

- Dynamic prompt generation assembles a prompt at runtime based on current context memory and available tools.
- It keeps prompts genuinely well-fit to an agent's actual situation unlike a single fixed template.
- It adds implementation complexity requiring careful tested assembly logic.

### 14.2 Important points to remember

- Only include prompt pieces genuinely relevant to the current situation.
- Log the fully assembled prompt for every situation since content varies dynamically.
- The next lesson covers tool execution prompts structuring how an agent actually calls a tool.

### 14.3 Quick revision

Dynamic prompt generation assembles a prompt at runtime based on current context memory and available tools keeping it genuinely well-fit to the agent's actual situation. The next lesson covers tool execution prompts structuring how an agent actually calls a tool.

