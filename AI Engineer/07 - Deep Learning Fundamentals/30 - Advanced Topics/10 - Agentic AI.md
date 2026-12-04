# Agentic AI

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/agentic-ai

The previous lesson covered retrieval-augmented generation giving a model outside knowledge. This final lesson of the deep learning course covers agentic AI models that go a step further taking actions and using tools on their own to accomplish a goal.

![A given goal with a system that plans uses tools and acts autonomously working toward the goal with minimal guidance](../images/agentic-ai/1785844428718-553469916.png)

*This is exactly what agentic AI is: a system that can plan use tools and act on its own toward a given goal.*

---

## 1. Introduction

### 1.1 What is it?

Agentic AI describes a model that can take actions and use external tools on its own working step by step toward a given goal rather than just producing a single text response.

### 1.2 Why does it exist?

Agentic AI exists because many real tasks require more than a single answer. They need a series of actions like searching calculating or calling an external service chained together to reach a final result.

### 1.3 Why should you learn it?

Most AI products being built today are agents in some form: coding assistants that edit and test code or support bots that look up an order and raise a refund. Agentic AI pulls together everything in this course. Neural networks give the language model. Prompting steers it. RAG gives it knowledge. Tools let it act. Knowing the agent loop is now a core skill for an AI engineer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A capable assistant does not just answer a question with words. They look things up make phone calls and take real steps to actually get something done. Agentic AI gives a model this same ability to act not just respond.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a system that can complete a multi-step task like researching a topic calculating results and compiling a report rather than just answering one question at a time. Agentic AI solves this by letting the model plan and execute a sequence of actions toward the goal.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without agentic AI a language model would remain limited to producing text responses unable to actually interact with external tools services or data to complete real multi-step tasks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent | A model that can plan and take actions toward a goal often using tools |
| Tool | An external function or service an agent can call like a search engine or calculator |
| Agent loop | The repeating cycle of deciding an action taking it and observing the result |

### 3.2 Fundamental principles

A goal gets given to the model. The model decides which tool to use. The tool runs and returns a result. The model decides the next step repeating this cycle until the goal is done.

![A goal being given to the model the model deciding which tool to use the tool running and returning a result and the model deciding the next step repeating until done](../images/agentic-ai/1785784280854-558360322.png)

*This repeating loop deciding acting and observing is exactly what defines an agentic AI system.*

### 3.3 Important components

- A goal describing what the agent needs to accomplish.
- A set of available tools giving the agent ways to take real actions.
- A loop letting the agent repeat deciding and acting until the goal is reached.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Give the agent a goal to accomplish.
> - The model decides which available tool if any would help make progress.
> - The chosen tool runs and its result gets returned to the model.
> - The model uses this result to decide its next action repeating until the goal is reached.

### 4.2 Internal processing

Internally an agent relies on the same next-token prediction and prompting covered in an earlier module. The difference is structure. The model is shown a list of tools with a name and a JSON schema for the inputs. When it wants a tool it outputs a structured tool call such as the tool name plus JSON arguments instead of plain text. Your code runs the tool and appends the result to the conversation. The model then reads the updated conversation and decides again. This pattern is often called ReAct (reason plus act) after a 2022 research paper by Yao and others that interleaved reasoning steps with actions.

### 4.3 Data flow

At every step the model receives the goal plus the full history of earlier tool calls and their results. This history is the agent's short term memory and it lives inside the context window. The model's output flows out either as another tool call or as a final answer. Because the history grows with each step long tasks can fill the context window and raise cost which is why real agents trim or summarise old steps.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A plain chat model only produces text responses. Agentic AI extends this capability since it can call tools and take real actions instead of just responding with text.

![A plain chat model only producing text responses and agentic AI extending this capability to call tools and take real actions](../images/agentic-ai/1785784282364-155332603.png)

*This extension from pure text response to real action is exactly what distinguishes agentic AI from the simpler chat-based interactions covered in earlier modules.*

### 5.2 Component interaction

- Agentic AI builds on next-token prediction and prompting both covered in an earlier module.
- It often incorporates retrieval-augmented generation covered in the previous lesson as one of its available tools.
- It represents a natural extension of everything covered throughout this entire deep learning course from basic neural networks through large language models.

### 5.3 Scalability considerations

Agentic systems can require many model calls to complete a single task since each step in the loop needs its own inference. A task that takes 8 steps costs roughly 8 times the tokens of a single answer and usually more since the history is resent every time. Latency adds up the same way. Teams control this with step limits and smaller models for simple steps and by running independent tool calls in parallel.

### 5.4 Where it fits in production

Production agentic systems power applications like automated research assistants coding assistants and multi-step task automation tools.

---

## 6. Examples

### 6.1 Beginner example

Building a simple agent that uses a calculator tool to work out a price with GST step by step. The model is faked with a small function so you can see the loop without an API key. The full code is in section 7.

### 6.2 Intermediate example

A real model chooses tools through function calling. You describe each tool with a JSON schema and the API returns a tool call when the model wants one. Your code runs the tool and sends the result back with the matching tool call id. The loop stops when the model replies with plain text. This example uses the OpenAI Python SDK and needs an API key to run.

```python
import json
from openai import OpenAI

client = OpenAI()

def get_weather(city):
    return {"city": city, "temp_c": 31, "sky": "clear"}

tools = [{
    "type": "function",
    "function": {
        "name": "get_weather",
        "description": "Get the current weather for a city",
        "parameters": {
            "type": "object",
            "properties": {"city": {"type": "string"}},
            "required": ["city"],
        },
    },
}]

messages = [{"role": "user", "content": "Should I carry an umbrella in Pune today?"}]

for _ in range(5):
    response = client.chat.completions.create(
        model="gpt-4.1-mini", messages=messages, tools=tools
    )
    msg = response.choices[0].message
    if not msg.tool_calls:
        print(msg.content)
        break
    messages.append(msg)
    for call in msg.tool_calls:
        args = json.loads(call.function.arguments)
        result = get_weather(**args)
        messages.append({
            "role": "tool",
            "tool_call_id": call.id,
            "content": json.dumps(result),
        })

```

Anthropic Claude and Google Gemini expose the same idea with slightly different field names. The loop shape stays the same everywhere: send tools and messages then run any tool calls then send results back.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Coding agents such as GitHub Copilot agent mode and Claude Code read files and run tests and fix errors in a loop. Each small action is a tool call and the test output is the observation that decides the next step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable agent loop. A small fake model stands in for the LLM so you can run it without an API key. The calculator tool parses the expression safely instead of using eval.

```python
import ast
import operator

OPS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
}

def calculator_tool(expression):
    def walk(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](walk(node.left), walk(node.right))
        raise ValueError("Only numbers and + - * / are allowed")
    return walk(ast.parse(expression, mode="eval").body)

TOOLS = {"calculator": calculator_tool}

def fake_model(goal, history):
    if not history:
        return {"type": "tool_call", "tool": "calculator", "input": "1200 * 18 / 100"}
    if len(history) == 1:
        gst = history[-1]["result"]
        return {"type": "tool_call", "tool": "calculator", "input": f"1200 + {gst}"}
    total = history[-1]["result"]
    return {"type": "final_answer", "answer": f"Total with 18% GST is Rs {total:.0f}"}

def run_agent(goal, decide, max_steps=5):
    history = []
    for step in range(1, max_steps + 1):
        action = decide(goal, history)
        if action["type"] == "final_answer":
            return action["answer"]
        result = TOOLS[action["tool"]](action["input"])
        print(f"Step {step}: {action['tool']}({action['input']}) -> {result}")
        history.append({"action": action, "result": result})
    return "Stopped: step limit reached"

print(run_agent("Price is Rs 1200. Add 18% GST.", fake_model))

```

Output:

```text
Step 1: calculator(1200 * 18 / 100) -> 216.0
Step 2: calculator(1200 + 216.0) -> 1416.0
Total with 18% GST is Rs 1416

```

### 7.2 Code explanation

- calculator_tool walks the parsed expression and allows only numbers and the four basic operators so a bad tool input cannot run arbitrary code.
- fake_model plays the role of the LLM. It looks at the history and returns either a tool call or a final answer exactly like a real model would.
- run_agent is the agent loop. It asks for an action then runs the tool then stores the result in history so the next decision can use it.
- max_steps stops the loop if the model never reaches a final answer.

### 7.3 Best coding practices

- Set a maximum number of steps for the agent loop preventing it from running indefinitely.
- Carefully validate tool inputs and outputs since an agent acting on bad information can compound errors.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building agents as graphs with state and loops and LangChain for tool and model integrations. Both are covered later in this course.
- OpenAI Agents SDK and Google Agent Development Kit (ADK) give a ready made agent loop with tool calling.
- LlamaIndex for agents that work over your own documents.
- Hugging Face smolagents and Transformers for agents built on open models.

### 8.2 Frameworks

Specialized agent frameworks handle the loop structure tool integration and error handling that building a robust agentic system requires.

### 8.3 Tools

The Model Context Protocol (MCP) is an open standard for exposing tools to any agent. A tool written once as an MCP server can be used by many agent apps. You will build MCP servers in the MCP part of this course.

### 8.4 When to use each

Use agentic AI when a task requires multiple steps or real actions beyond what a single text response can accomplish.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables completing complex multi-step tasks that a single response could not handle.
- Extends a language model's capability from pure text generation to real-world action.

### 9.2 Drawbacks

- Errors early in an agent's loop can compound across later steps.
- Agentic systems can require significantly more compute than a single model call.

### 9.3 Trade-offs

Agentic AI unlocks the ability to complete complex multi-step tasks but at the cost of more compute more complexity and a higher risk of compounding errors.

### 9.4 Common mistakes

- Not setting a maximum step limit allowing an agent to loop indefinitely without reaching a conclusion.
- Giving an agent tools without clear enough instructions leading to incorrect or unsafe tool use.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice sets clear limits and validation checks on agent actions especially when tools can affect real systems or data.

### 10.2 Optimization techniques

Design clear well-scoped tools since a focused set of well-defined tools generally leads to more reliable agent behavior than a vague overly broad one.

### 10.3 Performance recommendations

Test an agentic system across a wide range of goals and edge cases before relying on it for critical real-world tasks.

---

## 11. Real Company Usage

### 11.1 Google

Google offers function calling in the Gemini API and an open source Agent Development Kit (ADK) for building agents.

### 11.2 OpenAI

OpenAI introduced function calling in its API in 2023 and later released the Agents SDK. Its ChatGPT agent can browse websites and complete tasks for the user.

### 11.3 Meta

Meta published Toolformer in 2023 which showed a language model teaching itself when to call tools like a calculator or search. Its Llama models support tool calling.

### 11.4 Anthropic

Anthropic supports tool use in the Claude API and created the Model Context Protocol. Claude Code is an agent that reads and edits code and runs commands in a terminal.

### 11.5 Amazon

Amazon Bedrock Agents and Bedrock AgentCore let AWS customers build and run agents that call their own APIs.

### 11.6 Microsoft

Microsoft ships agent mode in GitHub Copilot and open sourced AutoGen and Semantic Kernel for building multi agent systems.

### 11.7 Production architecture

A typical production agentic system gives a model access to a defined set of tools running it in a controlled loop with limits and monitoring to safely complete multi-step tasks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple agent that uses a search tool and a calculator tool together to answer a multi-step question.

### 12.2 Step-by-step implementation

1. Define a simple search tool and a calculator tool the agent can call.
2. Build an agent loop that lets the model choose between these tools or give a final answer.
3. Give the agent a multi-step question requiring both tools to answer correctly.
4. Trace through the agent's steps to confirm it reaches the correct final answer.

### 12.3 Production-ready approach

A production-ready approach adds input validation on every tool and a step limit and logging. Tools that change real data such as sending an email or making a payment should ask a human to approve before they run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not limiting the number of steps an agent can take allowing it to loop indefinitely on a difficult or ambiguous goal.

### 13.2 Debugging techniques

If an agent behaves unexpectedly trace through its full sequence of decisions and tool calls to find where it went off track.

### 13.3 Monitoring

Monitor the number of steps tool calls and final outcomes for agentic tasks running in production.

### 13.4 Logging

Log every action and tool result in an agent's loop making it possible to fully trace and debug its behavior later.

### 13.5 Security

Carefully restrict and validate what actions an agent's tools can actually perform especially for tools that can modify real systems or data.

### 13.6 Cost optimization

Limit unnecessary steps and tool calls since each step in an agent loop typically adds its own compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Agentic AI lets a model take actions and use tools on its own toward a goal.
- It works through a repeating loop of deciding acting and observing results.
- It extends a language model from pure text generation to real-world action.

### 14.2 Important points to remember

- This wraps up the deep learning course from foundational neural networks through advanced topics like agentic AI.
- Clear tool design and step limits are important for building reliable agentic systems.
- The next category is PyTorch where you will build and train neural networks in code. RAG and MCP and full agent building come later in the course.

### 14.3 Quick revision

Agentic AI lets a model plan and take real actions using tools repeating a loop of deciding and acting until it reaches a given goal. The model emits structured tool calls and your code runs them and feeds results back. This concludes the deep learning course. The journey continues next with PyTorch.

