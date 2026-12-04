# Building the Same Agent with Different Frameworks

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-the-same-agent-with-different-frameworks

The fastest way to understand frameworks is to build the same small agent in each of them. When the task and the tool and the question are the same every difference you see belongs to the framework. You learn how each one expects you to describe an agent. You see how much setup it needs and where your own code goes. This lesson does exactly that for the five frameworks in **Agent Frameworks**. It also brings the whole module together on one page.

![One question and one get_wages tool go into five builds. LangGraph with nodes and edges and the OpenAI Agents SDK with an Agent and Runner. Google ADK with an LlmAgent and session and Microsoft Agent Framework with an Agent and client. CrewAI with an Agent and Task. All five give the same answer of Rs 1500 for 6 days](../images/aad-building-the-same-agent-with-different-frameworks/overview.png)

*One task in five frameworks. The answer is the same and only the shape of the code changes.*

You will build a tea garden wage agent five times with the same tool. You will compare the shapes of the five builds and learn what each comparison tells you. At the end you will run all five in one Python file with scripted models and check that they agree.

---

## 1. Understanding a Side by Side Build

These words describe a fair comparison between frameworks.

- **Reference task:** One small real task used for every build. Here a worker asks for this week's pay.
- **Shared tool:** The same plain function used by every build. Here get_wages.
- **Stand in model:** A scripted model class used in every build so results do not depend on a real model.
- **Build shape:** How a framework asks you to describe the agent. Graph or agent loop or roles and tasks.
- **Setup cost:** The lines and classes needed before the agent can answer anything.

> 💡 **Think of It Like This**
> 
> Think of a cooking competition in Silchar where five cooks are given the same fish and the same spices and asked to make the same curry. Because everything else is equal any difference in the result comes from each cook's method.
> 
> One cook follows a written step by step plan. Another tastes and adjusts as they go. A third splits the work between two helpers.
> 
> **The fish and spices are the shared task and tool. Each cook's method is a framework's build shape. Tasting the five curries side by side is the comparison.**

---

## 2. A Real Story: Three Weeks of Opinions

The Barak Valley around Silchar has many tea gardens. Workers often want to check their wages and days worked without walking to the garden office.

### 2.1 The Setup

A tea company in Silchar wanted a WhatsApp agent where workers could ask about their weekly pay. The IT team had five engineers and each one favoured a different framework.

### 2.2 What Went Wrong

The team spent three weeks in meetings comparing frameworks from blog posts and demo videos. Each engineer argued for the framework they already knew. No two options had ever been tried on the same task. The workers still had no way to check their pay.

![Comparison of two ways to decide. Arguing about frameworks took three weeks of opinions with each engineer backing their favourite and comparisons drawn from other demos while workers still waited. Building the same agent five ways used one task and one tool so every build gave the same answer and differences became visible and the choice was made in two days](../images/aad-building-the-same-agent-with-different-frameworks/five-compare.png)

*Opinions took three weeks and settled nothing. Five small builds settled it in two days.*

### 2.3 Five Small Builds

Garden IT manager Arup Nath asked each engineer to build the same tiny agent in one framework by the next day.

> 💡 **Step by Step**
> 
> - The task is fixed. A worker asks for this week's pay with worker ID TG-0451.
> - The tool is fixed. get_wages returns 6 days at Rs 250 a day.
> - Every build uses the same scripted model so no build gets an unfair advantage.
> - Each engineer builds the agent in one framework.
> - All five builds answer Rs 1500 for 6 days.
> - The team compares the shape and setup of each build and the needs of the project. They choose in two days.

---

## 3. Five Shapes for One Agent

The same agent looks quite different in each framework. The table shows what you write in each one.

| Framework | What You Write | Who Runs the Loop |
|---|---|---|
| LangGraph | A state and two nodes and edges with a conditional route | Your graph decides each step |
| OpenAI Agents SDK | An Agent with a function tool | Runner |
| Google ADK | An LlmAgent plus a session service and a Runner | Runner with session events |
| Microsoft Agent Framework | An Agent with a chat client and a tool | The agent's function calling layer |
| CrewAI | An Agent with a role and a Task and a Crew | The crew executor |

![Three build shapes. An explicit flow in LangGraph means you draw every step. In the agent loop style of the OpenAI SDK and ADK and Agent Framework the runner loops. Roles and tasks in CrewAI mean you describe the job](../images/aad-building-the-same-agent-with-different-frameworks/shapes.png)

*Draw the steps or let a runner loop or describe roles. Same agent in three styles.*

In the code the line counts are close because each build also contains its stand in model. With a real model those classes disappear and the agent loop builds shrink to a handful of lines. LangGraph stays a little longer because you spell out the loop yourself. That is the price of seeing every step.

---

## 4. What the Comparison Tells You

Building five versions is useful only if you read them for the right signals.

- **Setup cost:** ADK needs a session service and a runner even for one question. That pays off when sessions matter.
- **Control:** LangGraph shows every step in your own code. That pays off for long flows with approvals.
- **Speed of start:** The OpenAI SDK and Microsoft Agent Framework get an agent with a tool running in very few lines.
- **Style:** CrewAI makes you think in roles and tasks. That pays off when the job splits into specialist steps.
- **Async needs:** CrewAI's kickoff had to become kickoff_async inside an async program. Small details like this show up only when you build.

> **Golden Rule**
> 
> Compare frameworks on one real task with one shared tool. Differences in results then come from the frameworks and not from the setup.

---

## 5. Making the Comparison Fair

A comparison can mislead if the builds differ in hidden ways.

- **Same tool code:** Import one function in every build. Never write it five times.
- **Same model:** Use the same scripted model or the same real model and settings everywhere.
- **Same task size:** Pick a task that touches a tool and gives a checkable answer.
- **Add your must haves:** If resume after restart matters add a second round that tests it in every build.
- **Record the versions:** The same comparison next year may come out differently.

---

## 6. One Agent in Five Frameworks in Python

This example builds the wage agent five times in one file. Each build uses the shared get_wages tool and its own scripted model. The program prints the answer from each build and the lines each build took.

### 6.1 The Full Code

Install all five with `pip install langgraph openai-agents google-adk agent-framework crewai` on Python 3.10 or newer.

```python
import asyncio
import inspect
import json
import logging
import os
import re

os.environ["CREWAI_DISABLE_TELEMETRY"] = "true"
os.environ["OTEL_SDK_DISABLED"] = "true"
logging.disable(logging.WARNING)

QUESTION = "What is my pay this week? My worker ID is TG-0451"
WAGES = {"TG-0451": {"days": 6, "daily_rate": 250}}


def get_wages(worker_id: str) -> str:
    """Return days worked this week and the daily rate for a tea garden worker."""
    w = WAGES[worker_id]
    return f"{w['days']} days at Rs {w['daily_rate']} so Rs {w['days'] * w['daily_rate']}"


def reply_from(result):
    return f"Your pay this week is {result.split(' so ')[1]} for {result.split(' at ')[0]}"


def build_langgraph():
    from typing import TypedDict
    from langgraph.graph import END, START, StateGraph

    class S(TypedDict):
        question: str
        result: str
        answer: str

    g = StateGraph(S)
    g.add_node("model", lambda s: {"answer": reply_from(s["result"])} if s.get("result") else {})
    g.add_node("tool", lambda s: {"result": get_wages("TG-0451")})
    g.add_edge(START, "model")
    g.add_conditional_edges("model", lambda s: END if s.get("answer") else "tool", ["tool", END])
    g.add_edge("tool", "model")
    return g.compile().invoke({"question": QUESTION, "result": "", "answer": ""})["answer"]


async def build_openai_sdk():
    from agents import Agent, Model, ModelResponse, Runner, Usage, function_tool, set_tracing_disabled
    from openai.types.responses import ResponseFunctionToolCall, ResponseOutputMessage, ResponseOutputText
    set_tracing_disabled(True)

    class Scripted(Model):
        async def get_response(self, system_instructions, input, *args, **kwargs):
            done = [i["output"] for i in input if isinstance(i, dict) and i.get("type") == "function_call_output"]
            if not done:
                return ModelResponse(output=[ResponseFunctionToolCall(type="function_call", name="get_wages", arguments=json.dumps({"worker_id": "TG-0451"}), call_id="c1", id="f1")], usage=Usage(), response_id=None)
            text = ResponseOutputText(type="output_text", text=reply_from(done[-1]), annotations=[])
            return ModelResponse(output=[ResponseOutputMessage(id="m1", type="message", role="assistant", status="completed", content=[text])], usage=Usage(), response_id=None)

        def stream_response(self, *args, **kwargs):
            raise NotImplementedError

    agent = Agent(name="wages", instructions="Answer wage questions", tools=[function_tool(get_wages)], model=Scripted())
    return (await Runner.run(agent, QUESTION)).final_output


async def build_google_adk():
    from google.adk.agents import LlmAgent
    from google.adk.models.base_llm import BaseLlm
    from google.adk.models.llm_response import LlmResponse
    from google.adk.runners import Runner
    from google.adk.sessions import InMemorySessionService
    from google.genai import types

    class Scripted(BaseLlm):
        model: str = "scripted"

        async def generate_content_async(self, llm_request, stream=False):
            last = llm_request.contents[-1].parts[-1]
            if last.function_response is None:
                part = types.Part(function_call=types.FunctionCall(name="get_wages", args={"worker_id": "TG-0451"}))
            else:
                part = types.Part(text=reply_from(last.function_response.response["result"]))
            yield LlmResponse(content=types.Content(role="model", parts=[part]))

    service = InMemorySessionService()
    runner = Runner(agent=LlmAgent(name="wages", model=Scripted(), instruction="Answer wage questions", tools=[get_wages]), app_name="w", session_service=service)
    session = await service.create_session(app_name="w", user_id="u")
    answer = ""
    async for event in runner.run_async(user_id="u", session_id=session.id, new_message=types.Content(role="user", parts=[types.Part(text=QUESTION)])):
        answer = next((p.text for p in event.content.parts if p.text), answer) if event.content else answer
    return answer


async def build_ms_agent_framework():
    from agent_framework import Agent, BaseChatClient, ChatResponse, Content, FunctionInvocationLayer, Message, tool

    class Scripted(FunctionInvocationLayer, BaseChatClient):
        def _inner_get_response(self, *, messages, stream, options, **kwargs):
            async def respond():
                done = [c for m in messages for c in m.contents if c.type == "function_result"]
                if not done:
                    return ChatResponse(messages=[Message(role="assistant", contents=[Content.from_function_call(call_id="c1", name="get_wages", arguments={"worker_id": "TG-0451"})])])
                return ChatResponse(messages=[Message(role="assistant", contents=[reply_from(str(done[-1].result))])])
            return respond()

    agent = Agent(client=Scripted(), name="wages", instructions="Answer wage questions", tools=[tool(get_wages)])
    return (await agent.run(QUESTION)).text


async def build_crewai():
    from crewai import Agent, Crew, Task
    from crewai.llms.base_llm import BaseLLM
    from crewai.tools import tool

    class Scripted(BaseLLM):
        def call(self, messages, tools=None, callbacks=None, available_functions=None, **kwargs):
            text = str(messages)
            if " so Rs " not in text:
                return 'Thought: I need the wages\nAction: get_wages\nAction Input: {"worker_id": "TG-0451"}'
            result = re.search(r"\d+ days at Rs \d+ so Rs \d+", text).group(0)
            return f"Thought: I have it\nFinal Answer: {reply_from(result)}"

        def supports_function_calling(self):
            return False

    clerk = Agent(role="Wage clerk", goal="Answer wage questions", backstory="Works at the garden office", tools=[tool("get_wages")(get_wages)], llm=Scripted(model="scripted"))
    task = Task(description=QUESTION, expected_output="One line with the pay", agent=clerk)
    return (await Crew(agents=[clerk], tasks=[task]).kickoff_async()).raw


async def main():
    builds = [("LangGraph", build_langgraph), ("OpenAI Agents SDK", build_openai_sdk), ("Google ADK", build_google_adk),
              ("MS Agent Framework", build_ms_agent_framework), ("CrewAI", build_crewai)]
    answers = set()
    print(f"Question: {QUESTION}")
    print()
    for name, fn in builds:
        result = fn()
        answer = await result if inspect.isawaitable(result) else result
        answers.add(answer)
        lines = len(inspect.getsource(fn).splitlines())
        print(f"{name:<19} {lines:>3} lines  {answer}")
    print()
    print(f"All five gave the same answer: {len(answers) == 1}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as `five_frameworks.py` and run `python five_frameworks.py`. The line counts come from `inspect.getsource` so they change if you edit a build. Recent CrewAI versions may also print a harmless warning about an approximate token count for the scripted model.

```text
Question: What is my pay this week? My worker ID is TG-0451

LangGraph            16 lines  Your pay this week is Rs 1500 for 6 days
OpenAI Agents SDK    18 lines  Your pay this week is Rs 1500 for 6 days
Google ADK           26 lines  Your pay this week is Rs 1500 for 6 days
MS Agent Framework   14 lines  Your pay this week is Rs 1500 for 6 days
CrewAI               19 lines  Your pay this week is Rs 1500 for 6 days

All five gave the same answer: True
```

### 6.3 How the Code Works

1. **get_wages and reply_from.** The shared tool and the shared way to word the reply.
2. **build_langgraph.** A model node and a tool node with a conditional edge that loops once.
3. **build_openai_sdk.** A scripted Model subclass and an Agent with function_tool run by the Runner.
4. **build_google_adk.** A scripted BaseLlm and an LlmAgent run through a Runner with an in memory session.
5. **build_ms_agent_framework.** A scripted chat client and an Agent with the tool.
6. **build_crewai.** A scripted BaseLLM replying in Thought and Action lines and a one task crew run with kickoff_async.
7. **main.** Runs every build and counts its lines and checks that all answers match.

### 6.4 Try These Changes Yourself

1. Change the daily rate in WAGES and confirm all five answers change together.
2. Add a second tool for leave balance and add it to every build.
3. Add a restart test for the builds that support saved state.

---

## 7. Common Mistakes

Side by side builds go wrong when they stop being side by side.

### 7.1 Mistakes Teams Make

- Using a different tool or prompt in each build.
- Comparing a polished demo in one framework with a rough build in another.
- Judging only line counts and ignoring control and state and approvals.
- Testing a toy task that touches no tool at all.
- Forgetting to test the project's must haves in every build.
- Never writing down the versions and the result.

> **Golden Rule**
> 
> End every comparison with a written result. List the versions and the task and what each build showed.

---

## 8. Interview Questions

These questions check whether you can compare frameworks in practice.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why build the same agent in several frameworks? | So every difference you see comes from the framework and not the task. |
| What must stay the same across builds? | The task and the tool code and the model and its settings. |
| Why use a scripted model in comparisons? | So results do not change from run to run or depend on a paid API. |
| Which build shape gives the most control? | An explicit graph such as LangGraph where you draw every step. |
| What should a comparison end with? | A written result with the versions and the task and what each build showed. |

---

## 9. Quick Revision

You have finished **Agent Frameworks**. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Build the same small agent in each candidate framework.
- Keep the task and the tool and the model the same everywhere.
- Read the builds for setup cost and control and style.
- Test your must haves in every build.
- Write down the versions and the result.

### 9.2 Agent Frameworks on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agent Frameworks | Frameworks give the loop and state and approvals while you bring tools and rules |
| Building Custom Agents vs Using Frameworks | Decide agent by agent between plain code and a framework |
| LangGraph Fundamentals | Nodes and edges around one shared state with reducers |
| Nodes, Edges and State Graphs | Parallel rounds and joins and Send with reducers for parallel writes |
| Conditional Routing and Cycles | Routers pick paths and every loop needs a counter and an exit |
| Checkpointing in LangGraph | State saved per step under a thread and resumed with invoke None |
| Interrupts and Human Approval | interrupt pauses a run and Command resume carries the answer back |
| OpenAI Agents SDK | Agents with tools and handoffs and guardrails run by a Runner |
| Google Agent Development Kit | Sessions with state plus callbacks around model and tool calls |
| Microsoft Agent Framework | Agents with approval on risky tools plus typed workflows |
| CrewAI Fundamentals | Agents with roles doing tasks that pass results through context |
| Framework Capabilities and Limitations | Probe the installed version and weigh limits like upgrade pace |
| Framework Selection Criteria | Must haves first then weighted scores then a short pilot |
| Framework Interoperability | Shared core functions and MCP servers so every framework agrees |
| Building the Same Agent with Different Frameworks | One task and one tool in five builds to compare fairly |

### 9.3 What Comes Next

Next comes **Agentic Workflows and Orchestration**. It starts with **What Are Agentic Workflows?** where you will see how fixed workflows and autonomous agents combine to run real business processes.

