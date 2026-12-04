# What is an Agent?

*AI Engineer › AI Agents & Tool Calling › Agent Fundamentals* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/what-is-an-agent

Every lesson before this one called a model or ran a library to produce one answer: you send a prompt and get back text and the exchange ends there. This lesson starts a new category built on a different idea. Instead of a model that only answers you build a system that can look at a goal decide what to do about it take an action in the real world check what happened and decide again. That system is called an agent and it is the foundation every other lesson in this category builds on.

![A loop showing an agent perceiving its environment reasoning about what to do taking an action through a tool and observing the result before reasoning again](../images/what-is-an-agent/1785913797815-631263289.png)

*An agent is not a single question and answer. It is a loop that keeps running until the goal is actually reached.*

---

## 1. Introduction

### 1.1 What is it?

An agent is a system built around a language model that can decide its own next step take an action observe the result of that action and repeat this process until it reaches a goal. The key difference from a plain chatbot is that an agent does not just produce text. It can call tools read the results and change its plan based on what it learns along the way.

A simple way to picture this: a chatbot answers the question you ask. An agent figures out what needs to happen to actually solve your problem that might mean searching the web running a calculation calling an API or asking a follow up question all before it gives you a final answer.

### 1.2 Why does it exist?

A plain language model call is a single fixed exchange. You give it a prompt it gives you an answer based only on what it already knows or what you put in the prompt. Many real tasks cannot be solved this way because the answer depends on information the model does not have yet like the current weather a row in your database or the result of a calculation it needs to run first.

- Some tasks need fresh external information like checking a live flight price or a stock quote.
- Some tasks need multiple steps where each step depends on the result of the one before it.
- Some tasks need the system to try something notice it failed and try a different approach on its own.

### 1.3 Why should you learn it?

Agents are how most serious AI products are actually built today from coding assistants that edit real files to customer support systems that look up your order before replying. Every pattern covered later in this category tool calling planning reflection multi-agent teams is a variation on the same basic agent loop introduced in this lesson.

Understanding this loop well means you will be able to reason about why an agent got stuck why it called the wrong tool or why it looped forever instead of treating the whole system as an unpredictable black box.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ask a plain chatbot "what is my order status" and it can only guess because it has no way to actually look up your order. Ask a support agent built on the agent pattern the same question and it calls an internal order lookup tool with your account ID reads the real result and replies with the actual status.
> 
> GitHub Copilot's coding agent works the same way when you assign it an issue. It does not just describe a fix in text. It reads the files in your repository decides which lines to change applies the edit runs the tests and reacts if the tests fail. It then opens a pull request for a human to review. All of that is an agent loop rather than one text reply.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Companies want AI systems that can actually complete a task not just describe how a human would complete it. A model that can only produce text is limited to advice. A model wired into an agent loop with real tools can look up a customer record issue a refund or update a database that is what turns a chat interface into something that replaces real manual work.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The agent pattern is needed because real tasks are rarely one step. Booking a trip means checking flight prices checking hotel availability and comparing options in whatever order actually makes sense given what is found along the way. A fixed script cannot adapt to that. An agent that perceives reasons and acts in a loop can.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent | A system that decides its own actions to reach a goal using a language model as its reasoning core |
| Tool | A function or API the agent can call to do something outside plain text generation |
| Observation | The result the agent gets back after taking an action |
| Agent loop | The repeating cycle of perceive reason act observe |
| Autonomy | How much of the decision making the agent does without a human choosing each step |
| Goal | The end state the agent is trying to reach given by the user or another system |

### 3.2 Fundamental principles

![A comparison showing a fixed script that follows the same steps every time versus an agent that decides a different path based on the situation](../images/what-is-an-agent/1785913800001-63831620.png)

*A script executes fixed steps. An agent decides which steps to take.*

The core principle behind an agent is that control flow moves from the developer to the model. In normal software the developer writes the exact sequence of steps the program follows. In an agent the developer defines the available tools and the goal and the language model decides at each step what to do next based on what it has learned so far.

This is why agents are useful for tasks where you cannot predict the exact sequence of steps in advance. It is also why agents can fail in ways a fixed script cannot: an agent can pick the wrong tool misread a result or loop without making progress that is why later lessons in this category cover reflection retries and guardrails.

### 3.3 Important components

- A reasoning core almost always a large language model that decides what to do at each step.
- A set of tools the agent is allowed to call each with a clear input and output.
- A memory of what has happened so far in this run so the agent does not repeat itself or forget earlier results.
- A stopping condition so the agent knows when the goal has actually been reached and it can stop looping.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent receives a goal either directly from a user or from another system.
> - The agent reasons about the goal and its current knowledge deciding what it needs to do next.
> - If it needs more information or needs to change something it calls a tool with specific inputs.
> - The agent reads the result of that tool call its observation and updates its understanding.
> - The agent repeats reasoning and acting until it decides the goal is reached then it returns a final answer.

### 4.2 Internal processing

Internally most agents are built as a loop around a single language model call. Each turn through the loop the model is given the original goal plus a running history of every action it has taken and every result it has seen and it is asked to produce either another action or a final answer.

![A flowchart showing the agent reading the goal and context choosing the next action executing a tool if needed observing the result and looping back until it composes a final answer](../images/what-is-an-agent/1785913801468-744684703.png)

*Each pass through this loop is one reasoning step. The agent keeps looping until it decides it has enough to answer.*

### 4.3 Data flow

![A diagram showing a user goal flowing into the agent core that uses memory and tool calls and produces either an action or a final answer as output](../images/what-is-an-agent/1785913803048-288061965.png)

*Three things always sit around the agent core: what came in what it remembers and what it sends out.*

Data flows into the agent as a goal and any relevant context. It flows through the agent core that combines that input with memory of the current run and any tool results it has already collected. It flows out as either another tool call or a final user facing answer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An architecture diagram showing a user query going to an agent orchestrator that uses an LLM reasoning core to plan the next step calls tools against external APIs reads from and writes to a memory store and returns a final response](../images/what-is-an-agent/1785913804683-909640923.png)

*A production agent is more than a model. It is an orchestrator wrapped around the model its tools and its memory.*

### 5.2 Component interaction

- The next lesson in this module Agent Architecture breaks down each of these components orchestrator reasoning core tools and memory in much more depth.
- The Prompting and APIs category earlier in this course covers how to call a language model directly that is exactly the reasoning core sitting inside this architecture.
- The Tool Usage Patterns module later in this category covers in detail how an agent picks the right tool out of many available options.

### 5.3 Scalability considerations

An agent that works fine for one user asking one question needs real engineering to handle many concurrent users. Each running agent loop needs its own isolated memory and state tool calls need rate limiting so one agent cannot exhaust a shared API quota and long running agent loops need a timeout so a stuck agent does not run forever.

### 5.4 Where it fits in production

In a production system the agent loop sits behind an API endpoint or a background job runner. It is rarely the only thing running: it is usually paired with logging monitoring and guardrails covered later in the Reliability Patterns module of this category so a team can trust the agent enough to let it act on real data.

---

## 6. Examples

### 6.1 Beginner example

The simplest possible agent can call a single calculator tool when the user asks a maths question it should not just guess at. The decision here is a hand written rule and not a model yet. Notice that the calculator parses the expression safely instead of using eval because a tool must never run arbitrary text as code.

```python
import ast
import operator

OPS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
}


def calculator(expression):
    def evaluate(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](evaluate(node.left), evaluate(node.right))
        raise ValueError("Only numbers and + - * / are allowed")

    return evaluate(ast.parse(expression, mode="eval").body)


def simple_agent(user_goal):
    if any(ch.isdigit() for ch in user_goal):
        result = calculator(user_goal)
        return f"The answer is {result}"
    return "I can only help with math right now."


print(simple_agent("12 * 7"))
print(simple_agent("What is the weather?"))
```

Output:

```text
The answer is 84
I can only help with math right now.
```

### 6.2 Intermediate example

A slightly more realistic agent lets a language model decide whether a tool is needed at all instead of a hand written keyword check. Here fake_llm stands in for the model so the code runs without an API key. In a real agent it would be a call to a provider such as OpenAI Anthropic or Gemini.

```python
def fake_llm(prompt):
    goal = prompt.splitlines()[0].lower()
    if "population" in goal:
        return "search_tool"
    if any(ch.isdigit() for ch in goal):
        return "calculator_tool"
    return "answer_directly"


def decide_action(goal, model_call):
    return model_call(
        f"Goal: {goal}\n"
        "Decide: call the search_tool, call the calculator_tool, "
        "or answer directly. Reply with one of those three options."
    )


for goal in ["What is the population of Japan divided by 3?", "What is 45 * 12?", "Say hello"]:
    print(goal, "->", decide_action(goal, model_call=fake_llm))
```

Output:

```text
What is the population of Japan divided by 3? -> search_tool
What is 45 * 12? -> calculator_tool
Say hello -> answer_directly
```

The branching code that follows does not change when the model changes. That is the key shift: the decision comes from the model and the code only carries it out.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic's Claude when used with tool use enabled follows this exact loop in production: it reads a user request decides whether it needs a tool calls that tool through the API receives the tool result back in the conversation and reasons again before producing a final answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a complete minimal agent loop in Python. It is deliberately simplified using a fake model function instead of a real API call so the shape of the loop itself perceive reason act observe is easy to see clearly.

```python
import ast
import operator

OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


def search_tool(query):
    """Pretend web search tool that returns a canned result."""
    return f"Top result for '{query}': the answer is 42."


def calculator_tool(expression):
    """A safe calculator that only understands numbers and + - * /."""
    def evaluate(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](evaluate(node.left), evaluate(node.right))
        raise ValueError("unsupported expression")

    return str(evaluate(ast.parse(expression, mode="eval").body))


TOOLS = {
    "search": search_tool,
    "calculator": calculator_tool,
}


def fake_model_decide(goal, history):
    """
    Stand-in for a real LLM call. In production this would send
    the goal and history to a model API and parse a structured reply.
    """
    if not history:
        return {"action": "search", "input": goal}
    return {"action": "final_answer", "input": f"Based on my research: {history[-1]}"}


def run_agent(goal, max_steps=5):
    history = []
    for step in range(max_steps):
        decision = fake_model_decide(goal, history)

        if decision["action"] == "final_answer":
            return decision["input"]

        tool_fn = TOOLS.get(decision["action"])
        if tool_fn is None:
            history.append(f"Error: unknown tool {decision['action']}")
            continue

        observation = tool_fn(decision["input"])
        history.append(observation)
        print(f"Step {step + 1}: called {decision['action']}, observed: {observation}")

    return "Agent stopped: reached max steps without a final answer."


if __name__ == "__main__":
    final = run_agent("What is the answer to life, the universe, and everything?")
    print("Final answer:", final)
```

Output:

```text
Step 1: called search, observed: Top result for 'What is the answer to life, the universe, and everything?': the answer is 42.
Final answer: Based on my research: Top result for 'What is the answer to life, the universe, and everything?': the answer is 42.
```

### 7.2 Code explanation

- TOOLS maps a simple string name to the actual function the agent can call keeping the loop generic instead of hard coded per tool.
- calculator_tool walks the parsed expression and allows only numbers and four operators. eval even with empty builtins can still be abused so it is never a safe tool.
- fake_model_decide stands in for a real model API call and returns a structured decision the loop can act on.
- The for loop is the agent loop itself: decide act observe repeat up to a fixed max_steps safety limit.
- max_steps exists so a confused agent cannot loop forever which is a real and common production bug covered later in this lesson.

### 7.3 Best coding practices

- Always cap the number of loop iterations so a stuck agent fails loudly instead of running forever.
- Keep each tool function small and single purpose so the model has a clear easy choice between them.
- Log every action and observation not just the final answer since debugging an agent means reading its whole trace.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

| Library | Best for |
|---|---|
| LangChain | General purpose agent and tool orchestration wide provider support |
| LangGraph | Building an agent loop as an explicit controllable state graph |
| LlamaIndex | Agents that are heavily focused on retrieving and reasoning over documents |
| CrewAI | Coordinating several agents that each play a defined role |

### 8.2 Frameworks

Provider SDKs give you the building blocks of the loop. OpenAI's Responses API and Anthropic's Messages API both let the model return structured tool calls but your code still runs the tool and sends the result back. Higher level kits such as the OpenAI Agents SDK the Claude Agent SDK and Google's Agent Development Kit run the loop for you so you mainly write the tool functions and instructions.

### 8.3 Tools

- LangSmith for tracing exactly what an agent did at every step of a run which is useful once an agent misbehaves.
- Langfuse an open source alternative for tracing and evaluating agent runs that you can self host.
- Weights and Biases Weave another tracing tool for inspecting agent runs in detail.
- A plain structured logger which is often enough for a small single agent system that does not need a dedicated tracing product yet.

### 8.4 When to use each

Reach for an agent SDK from your model provider when you want the loop handled for you and mainly need to define tools. Reach for LangGraph when you need explicit fine grained control over the loop itself like custom retry logic or branching. Reach for CrewAI when your task genuinely needs multiple agents with different roles working together which is covered in depth in the Multi-Agent Patterns module later in this category.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can complete multi step tasks that a single prompt and reply simply cannot handle.
- Adapts its plan based on real results instead of following a fixed sequence blindly.
- Can connect to real systems through tools turning a text model into something that gets real work done.

### 9.2 Drawbacks

- Slower and more expensive than a single model call since it often needs several reasoning steps.
- Can get stuck in a loop repeating the same failed action if it misreads an observation.
- Harder to test and debug than a fixed script since the exact sequence of steps is not fixed in advance.

### 9.3 Trade-offs

A more autonomous agent one given wide latitude and many tools can handle a broader range of tasks but is harder to predict and riskier to trust with real actions like sending money or deleting data. A more constrained agent with a small fixed tool set and tight guardrails is safer and easier to test but can only handle a narrower set of tasks.

### 9.4 Common mistakes

- Giving an agent too many tools at once that makes it more likely to pick the wrong one.
- Forgetting a maximum step limit letting a confused agent loop indefinitely and burn through API cost.
- Not logging the agent's intermediate steps making a failure impossible to actually debug afterward.

---

## 10. Best Practices

### 10.1 Industry standards

- Give every tool a clear narrow description since the model chooses a tool based on that description alone.
- Always set a maximum number of steps or a timeout on any agent loop before it runs against real users.
- Keep a full trace of every action and observation for every run for both debugging and later auditing.

### 10.2 Optimization techniques

- Cache a tool result when the same call is likely to repeat within one run avoiding a redundant costly call.
- Use a cheaper faster model for simple routing decisions saving the strongest model for the hardest reasoning step.
- Batch independent tool calls together where possible instead of always waiting for one before starting the next.

### 10.3 Performance recommendations

Measure how many steps an agent actually takes on real tasks before optimizing anything else. In most agent systems the number of reasoning and tool call round trips not any single step is what drives both latency and cost so reducing unnecessary steps usually matters more than speeding up any one step.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Responses API with function calling and its Agents SDK let a developer wire a model to real tools forming the agent loop this lesson describes. OpenAI has moved developers off its older Assistants API to these newer interfaces.

### 11.2 Anthropic

Anthropic's Claude supports tool use directly in its API and its computer use capability extends the same agent loop to actions like clicking and typing inside a real screen.

### 11.3 Google

Google's Gemini API supports function calling and its open source Agent Development Kit and Vertex AI Agent Builder give developers the same core building block: a model that can decide to call a tool read the result and continue reasoning.

### 11.4 Salesforce

Salesforce's Agentforce platform is built specifically to let a company deploy agents that can look up and update real customer records inside Salesforce rather than only chat about them.

### 11.5 Microsoft

Microsoft's Copilot products across Office and GitHub are agents in this same sense reading real files or documents deciding what action to take and applying that action rather than only describing it.

### 11.6 Amazon

Amazon Bedrock Agents lets a developer define tools backed by real AWS Lambda functions so an agent built on Bedrock can take real actions against a company's own backend systems.

### 11.7 Production architecture

Every one of these company products follows the same shape covered in section 5 of this lesson: an orchestrator around a reasoning model a defined set of tools some form of memory or conversation state and logging to make each run reviewable after the fact.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small research agent that can answer a factual question by deciding on its own whether it needs to call a search tool before answering using the same loop shape shown in the code implementation section above.

### 12.2 Step-by-step implementation

1. Define a search tool function that returns a short text snippet for a given query even a fake hard coded one at first.
2. Write a decision function that asks the model whether it needs to search or can answer directly.
3. Wrap the decision tool call and observation into a loop with a maximum step count.
4. Test the agent on a question that clearly needs a search and one that clearly does not checking it behaves differently for each.
5. Add logging that prints every action and observation so a teammate could read the trace and understand what happened.

### 12.3 Production-ready approach

A production version of this project would replace the fake search tool with a real search API replace the fake decision function with an actual model call add a timeout per step and store every full trace somewhere queryable so a support team can review any run a user reports as wrong.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- An agent calls the same tool repeatedly with the same input because it never actually reads the previous observation.
- An agent runs past its intended stopping point because the final answer format the model produced did not match what the code expects.
- A tool silently fails and returns an empty result and the agent reasons confidently on top of that missing data anyway.

### 13.2 Debugging techniques

When an agent behaves unexpectedly read its full trace every action and every observation in order rather than only looking at the final answer. Almost every strange final answer traces back to one bad decision or one misread observation somewhere earlier in the run.

### 13.3 Monitoring

Track the average number of steps per run the rate of runs that hit the maximum step limit and the rate of tool call failures since a sudden change in any of these is usually the first sign something upstream has broken.

### 13.4 Logging

Log the full goal every decision the model made every tool call and its input and every observation tagged with a single run ID so a full run can be reconstructed and reviewed later.

### 13.5 Security

Treat every tool as a real privileged action and not just a text function. A tool that can delete data or send money needs its own permission checks because an agent can be tricked through a crafted input into calling a tool in a way its designer never intended. The same goes for tools that evaluate text: never pass model output to eval exec or a shell.

### 13.6 Cost optimization

Cap the maximum steps per run tightly since a small number of runaway agent loops can quietly account for a large share of total API spend. Use a smaller model for simple decisions and reserve the most capable model for the step that genuinely needs it.

---

## 14. Summary

### 14.1 Key takeaways

- An agent is a system that perceives reasons acts and observes in a loop rather than replying once and stopping.
- Tools are what let an agent do real things beyond generating text like looking up data or calling an API.
- Control over the exact sequence of steps moves from the developer to the model that is powerful but needs guardrails.

### 14.2 Important points to remember

- Always cap the number of steps an agent can take before it runs against real users or real data.
- Log every step of an agent run not just the final answer since that trace is how you debug it later.
- The next lesson Agent Architecture breaks down the components introduced here the reasoning core tools and memory in far more depth.

### 14.3 Quick revision

An agent perceives reasons acts and observes in a loop until its goal is reached. Tools give it the ability to affect the real world not just produce text. The next lesson Agent Architecture looks closely at how these pieces the reasoning core tools and memory actually fit together inside a real agent system.

---

![A diagram pointing from this lesson What is an Agent to the next lesson Agent Architecture](../images/what-is-an-agent/1785913806211-810437015.png)

*Next up: a closer look at how an agent is actually built.*

