# LangChain vs LangGraph

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/langchain-vs-langgraph

The last two topics mentioned LangChain many times. This topic settles a question every beginner asks. Should you learn LangChain or LangGraph? The short answer is that they solve different problems and most real projects use both.

LangChain gives you the parts. These are prompt templates and chat model wrappers and output parsers and retrievers. LangGraph gives you the control flow. It decides which step runs next and it can loop and branch and pause. Both are open source projects from the same company LangChain Inc.

![LangChain providing building blocks like prompts and chains LangGraph providing genuine control flow like loops and branches](../images/langchain-vs-langgraph/1786062693626-777245165.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A three person team in Pune wanted to build a support bot for their ed tech app. Half the team started learning LangChain and the other half started learning LangGraph because each group thought it had picked the better framework. After a week they noticed something. The LangGraph group was still writing prompts by hand and the LangChain group could not make the bot retry when an answer was weak. Once they saw that LangChain supplies the pieces and LangGraph wires those pieces into a flow they merged the two halves of the code in a single afternoon.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a team thinks two tools compete it either picks one and rebuilds what the other already offers or it maintains two parallel prototypes. Both waste weeks. Knowing where each library fits lets a team reuse ready parts and spend its time on the workflow that makes the product useful.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Every later module in this LangGraph track uses LangChain parts inside LangGraph nodes. Chat models in the LLM Integration module and tools in the Tool Calling module are LangChain objects. If you know which library owns which job you will always know where to look in the docs.

---

## 2. Core Concepts

### 2.1 LangChain gives you building blocks

LangChain is a library of reusable components with one shared interface. A prompt template fills variables into a message. A chat model wrapper such as ChatOpenAI or ChatAnthropic talks to a provider. An output parser turns the reply into a string or a Pydantic object. Every one of these is a Runnable so each has the same invoke and stream and batch methods. The common base classes live in the langchain_core package.

You can join Runnables with the pipe operator. The line prompt | llm | parser is called a chain and it runs the three parts in a straight line. This style is known as LCEL which stands for LangChain Expression Language.

### 2.2 LangGraph gives you control flow

LangGraph models your app as a graph. Each node is a Python function. Edges decide which node runs next. A shared state object carries data between nodes. Because edges can point backwards and can depend on the state a graph can loop until a check passes or branch to different paths. LangGraph also adds checkpointing and human approval steps and streaming which later modules cover one by one.

### 2.3 Using them together

The two meet inside a node. A node function can call a LangChain chain or a chat model and then return the result as a state update. LangGraph does not care what happens inside the function. It only cares about the dict the node returns. So you get LangChain parts for each step and LangGraph rules for the order of the steps.

The link also runs the other way. In LangChain 1.x the ready made agent helper create_agent is built on top of the LangGraph runtime. So even a team that only writes LangChain code is running LangGraph underneath when it builds an agent.

### 2.4 When LangChain alone is enough

If your task is a straight line with no loops and no decisions then a plain LCEL chain is enough. Summarising a review or translating a sentence or pulling fields out of an invoice are good examples. Add LangGraph once you need a retry loop or a branch or memory across turns or a step where a human approves the output.

| Library | Main job | Typical objects |
|---|---|---|
| LangChain | Reusable parts with one interface | Prompt templates and chat models and parsers and tools |
| LangGraph | Control flow and runtime for multi step apps | StateGraph and nodes and edges and checkpointers |
| langchain_core | Shared base that both build on | Runnable and messages and base model classes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using LangChain and LangGraph together**
> 
> - Build the parts with LangChain. Write a prompt template and pick a chat model and a parser.
> - Join them into a small chain with the pipe operator if a step needs more than one part.
> - Wrap each chain or model call in a LangGraph node function that reads from state and returns an update.
> - Connect the nodes with edges and add conditional edges where the app must loop or branch.
> - Keep a plain LangChain chain for any task that is a single straight line.

![A LangGraph node genuinely calling a LangChain component inside it](../images/langchain-vs-langgraph/1786062695504-452123097.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Think of it in layers. At the bottom sits langchain_core with the shared interfaces. LangChain integrations such as langchain_openai sit on top of it and give you model wrappers. LangGraph sits beside them as the runtime that decides the order of work. A straight chain needs only the LangChain layers. Loops and branches and retries need the LangGraph layer too.

![A simple linear chain fitting LangChain alone loops branches and retries genuinely needing LangGraph](../images/langchain-vs-langgraph/1786062697174-680529369.png)

---

## 5. Examples

### 5.1 A simple example

A straight line task needs only LangChain. This chain fills a prompt and calls a model and returns plain text. FakeListChatModel is a test model from langchain_core that returns fixed replies so the code runs without an API key. In a real app you would swap it for ChatOpenAI or ChatAnthropic and nothing else changes.

```python
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import StrOutputParser

prompt = ChatPromptTemplate.from_template("Summarise this review in one line: {review}")
llm = FakeListChatModel(responses=["Fast delivery but the packaging was damaged."])
chain = prompt | llm | StrOutputParser()

print(chain.invoke({"review": "Order came in 2 days. Box was torn and wet."}))

# Output:
# Fast delivery but the packaging was damaged.
```

### 5.2 A slightly bigger example

Now put that same kind of chain inside a LangGraph node. The node reads topic from state and runs the chain and returns only the draft field. This is the code in section 6 below. It is the smallest program that shows both libraries working together.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Picture a content tool for a marketing agency. It has three LangGraph nodes called draft and review and polish. Each node uses its own LangChain prompt template and the same chat model wrapper. A conditional edge after review sends weak drafts back to the draft node and lets good ones move on to polish. The prompts are LangChain objects. The retry loop is a LangGraph edge. Neither library could do the whole job alone as cleanly.

---

## 6. Code Implementation

A LangGraph node that runs a LangChain chain inside it. The node returns a partial update with only the field it changed and LangGraph merges it into the state.

```python
from typing import TypedDict
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import StrOutputParser
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    topic: str
    draft: str

prompt = ChatPromptTemplate.from_template("Write a short paragraph about {topic}.")
llm = FakeListChatModel(responses=["India added record solar capacity this year."])
chain = prompt | llm | StrOutputParser()

def write_draft(state: State) -> dict:
    return {"draft": chain.invoke({"topic": state["topic"]})}

builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_edge(START, "write_draft")
builder.add_edge("write_draft", END)

graph = builder.compile()
result = graph.invoke({"topic": "renewable energy"})
print(result["draft"])

# Output:
# India added record solar capacity this year.
```

---

## 7. Libraries & Ecosystem

- langchain_core holds the Runnable interface plus messages and the base prompt and model classes. Both libraries depend on it.
- langchain holds the high level helpers such as create_agent. Older classes like LLMChain moved to the langchain_classic package in LangChain 1.x.
- Provider packages such as langchain_openai and langchain_anthropic give you chat model wrappers that work inside any LangGraph node.
- langgraph holds StateGraph and START and END plus checkpointers. LangSmith is the separate tracing and evaluation service that works with both.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- You reuse tested prompt and model and parser code from LangChain instead of writing your own wrappers.
- Switching providers is a one line change because every chat model shares the same interface.
- The split is clean. Parts live in LangChain and flow lives in LangGraph so each file has one job.

### 8.2 Limitations

- Two libraries mean more concepts and more pages of docs to learn.
- For a tiny script that makes one model call both libraries can be more than you need.
- Both projects move fast. Pin versions in requirements.txt and read release notes before an upgrade.

### 8.3 Alternatives to consider

For a single model call you can use the provider SDK directly such as the openai or anthropic Python package. LangGraph also works without LangChain at all because a node can call any SDK. Other agent frameworks such as LlamaIndex Workflows and CrewAI exist too. This track uses LangGraph because it gives you full control over the graph.

---

## 9. Best Practices

- Ask one question first. Is this a reusable part or is it a decision about what runs next? Parts go to LangChain and decisions go to LangGraph.
- Build chains and prompts at module level once and call them inside nodes. Do not rebuild them on every node call.
- Keep each node small. One node should run one chain or one model call or one tool.
- Use a fake chat model in tests so your graph logic runs without network calls.

---

## 10. Real Company Usage

LangChain Inc publishes case studies on its website where companies such as Klarna and LinkedIn and Replit describe agents built with LangGraph. In those write ups the model calls and tools inside the nodes are usually LangChain components.

Many teams follow the same learning path you are on. They start with LangChain chains for simple features and move a feature to LangGraph once it needs loops or memory or a human approval step.

Because create_agent in LangChain 1.x runs on LangGraph any team using that helper is already using both libraries together.

---

## 11. Hands-on Project

Here is a small writer and reviewer loop. Two LangChain chains do the writing and reviewing. LangGraph sends the draft back for another attempt until the reviewer says OK or three attempts are used. The fake models return their replies in order so the first review asks for a fix and the second one approves.

```python
from typing import TypedDict
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import StrOutputParser
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    topic: str
    draft: str
    feedback: str
    attempts: int

write_prompt = ChatPromptTemplate.from_template("Write about {topic}. Feedback so far: {feedback}")
review_prompt = ChatPromptTemplate.from_template("Reply OK or give one fix for: {draft}")

writer = write_prompt | FakeListChatModel(responses=["Draft one", "Draft two"]) | StrOutputParser()
reviewer = review_prompt | FakeListChatModel(responses=["Add one number", "OK"]) | StrOutputParser()

def write(state: State) -> dict:
    draft = writer.invoke({"topic": state["topic"], "feedback": state["feedback"]})
    return {"draft": draft, "attempts": state["attempts"] + 1}

def review(state: State) -> dict:
    return {"feedback": reviewer.invoke({"draft": state["draft"]})}

def next_step(state: State) -> str:
    if state["feedback"] == "OK" or state["attempts"] >= 3:
        return END
    return "write"

builder = StateGraph(State)
builder.add_node("write", write)
builder.add_node("review", review)
builder.add_edge(START, "write")
builder.add_edge("write", "review")
builder.add_conditional_edges("review", next_step)

graph = builder.compile()
result = graph.invoke({"topic": "UPI growth", "draft": "", "feedback": "", "attempts": 0})
print(result["draft"], "|", result["feedback"], "|", result["attempts"])

# Output:
# Draft two | OK | 2
```

Try changing the reviewer replies so it never says OK. The loop will stop after three attempts because of the attempts check. That stopping rule is LangGraph control flow. The prompts are pure LangChain.

---

## 12. Production Tips & Debugging

- If a node fails check whether the error comes from the LangChain part inside it or from the graph wiring. Call the chain directly with a sample input first.
- Pin langchain_core and langgraph versions that are known to work together. Upgrade them together.
- Look out for old import paths in blog posts such as langchain.chains.LLMChain. In LangChain 1.x use LCEL chains or import old classes from langchain_classic.
- Turn on LangSmith tracing to see each node and the LangChain calls inside it in one trace.

> **Common mistake**
> 
> Treating LangChain and LangGraph as rivals and picking only one. Teams that pick only LangGraph often rewrite prompt and parser code that LangChain already has. Teams that pick only LangChain end up forcing loops and retries into long chains that are hard to read.

---

## 13. Summary

LangChain and LangGraph work together. LangChain gives you the parts and LangGraph gives you the flow that connects them.

- LangChain supplies prompts and chat models and parsers and tools that all share the Runnable interface.
- LangGraph supplies the graph with nodes and edges and shared state so an app can loop and branch.
- A LangGraph node can run any LangChain chain inside it and return the result as a state update.
- The next topic covers Graph-based AI Applications and shows how to think about any AI workflow as a graph before you write code.

