# Research Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/research-agent-2

Planner Agent covered breaking work into steps. A research agent is one of the most common worker specialties. It applies the Worker Agents design rules to one job. That job is to gather information with search tools and turn it into a sourced answer.

It combines Module 9's tool calling with Module 4's Loop Edge. Real research means searching and reading the results. Then the agent decides whether it needs another search and loops until it has enough. A good research agent also cites where each fact came from so the supervisor and the user can check it.

![A question a research agent search tools producing gathered findings](../images/research-agent-2/1786088674057-550179622.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A market analysis system needed current competitor prices. No model's training data could give reliable current prices. A research agent with a search tool looked them up and searched again when a result was missing. It then cited each price with its source. Its answers were far more accurate than a plain model answering from memory and reviewers could check every number.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A question that needs current or specific or checkable facts cannot be answered reliably from training data. The model may give an old number or invent one. The system needs to gather real information at run time and show where it came from.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A research agent gathers information through search tools and builds the answer only from what it found. It is the specialist a supervisor sends any question that needs fresh or verifiable facts.

---

## 2. Core Concepts

### 2.1 Search as the core tool

A research agent's defining capability is a search tool built with Module 9's External APIs pattern. It can wrap a web search API or an internal knowledge base or a vector store. The tool should return short passages with a source id or URL. Then the agent can cite them.

### 2.2 Search evaluate loop

A good research agent does not stop after one search. The model reads the results and decides whether they answer the question. If not it calls search again with a different query. In LangGraph this is the normal tool calling loop. The model node and the tool node keep alternating until the model replies without a tool call.

### 2.3 Synthesizing findings into a coherent answer

Once it has enough information the agent turns scattered results into one organised answer. It should not dump raw search output. Ask it in the system prompt to use only search results and to cite the source id after each fact. Citations let the supervisor and the user check the answer. They also make made-up facts easier to spot.

### 2.4 Knowing when to stop searching

The loop needs two ways to stop as in Module 4's Loop Edge guidance. The normal stop is the model deciding it has enough and replying with no tool call. The safety stop is a maximum number of searches. When the cap is hit the agent should answer from what it has and say what is missing. Keep recursion_limit as a last guard.

| Step | Purpose |
|---|---|
| Search | Gather current specific passages with source ids |
| Evaluate | The model decides whether the results answer the question |
| Search again | Try a different query if something is missing |
| Synthesize | Write one answer with a citation after each fact |
| Stop | Model finishes or the search cap forces an answer |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a research agent**
> 
> - Give the agent a search tool that returns passages with source ids.
> - Write a system prompt that says search first and cite sources and search again if something is missing.
> - Run the model and tool loop with a router.
> - Count searches in the router and force a final answer when the cap is reached.
> - Return the final cited answer to the supervisor.

![Searching reading results checking if there is enough info looping or synthesizing an answer](../images/research-agent-2/1786088678935-796895514.png)

---

## 4. Architecture & System Design

### 4.1 A genuinely iterative process

Real research is rarely a single lookup. A good research agent expects several rounds of search and read. Your graph should allow that loop and also bound it.

### 4.2 Ending the loop safely

When the search cap is reached the model's last message still contains a tool call that was never answered. Chat APIs reject a history where a tool call has no matching tool result. So the force_answer node in section 6 removes that dangling message with RemoveMessage and then asks the model to answer from the results it already has. This keeps the thread valid if the conversation continues later.

### 4.3 Research agents in a team

Inside a multi-agent system the research agent is a worker. The supervisor sends it a question. It returns the cited answer and keeps its raw search results to itself. For broad questions a lead agent can start several research agents in parallel with Send from Module 14. Each one covers one sub question and the lead combines their answers.

---

## 5. Examples

### 5.1 A simple example

A research agent with one search tool and a search cap answers a question that needs two facts. Section 6 shows the code.

### 5.2 A slightly bigger example

A company research agent with two tools. It calls both in one turn and combines the results with citations. Section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A due diligence research agent searches a company's recent news and its financial filings and its legal history in separate calls. It loops until each area has results or the search cap is reached. It then writes one risk summary with a source after each point. An analyst checks the sources before the summary goes to the client.

---

## 6. Code Implementation

A research agent with a small offline knowledge base standing in for a real search API. The router counts searches and sends the run to force_answer after three. You need an OPENAI_API_KEY to run it.

```python
from typing import Annotated, TypedDict
from langchain_core.messages import AIMessage, HumanMessage, RemoveMessage, SystemMessage
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode

DOCS = {
    "upi-2024": "NPCI data: UPI handled about 172 billion transactions in calendar year 2024.",
    "upi-2023": "NPCI data: UPI handled about 118 billion transactions in calendar year 2023.",
    "upi-intl": "UPI payments are accepted in several countries including Singapore, UAE and France.",
}

@tool
def search(query: str) -> str:
    """Search the knowledge base. Returns matching passages with their source ids."""
    words = query.lower().split()
    hits = [f"[{doc_id}] {text}" for doc_id, text in DOCS.items()
            if any(word in text.lower() for word in words)]
    return "\n".join(hits[:2]) or "No results."

MAX_SEARCHES = 3
tools = [search]
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)
model = llm.bind_tools(tools)

SYSTEM = SystemMessage(content=(
    "You are a research agent. Search before answering. If the results do not fully answer "
    "the question, search again with a different query. Answer only from search results and "
    "cite the source id in square brackets after each fact."
))

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    return {"messages": [model.invoke([SYSTEM] + state["messages"])]}

def route(state: State) -> str:
    last = state["messages"][-1]
    if not getattr(last, "tool_calls", None):
        return END
    searches = sum(1 for m in state["messages"] if isinstance(m, AIMessage) and m.tool_calls)
    return "tools" if searches <= MAX_SEARCHES else "force_answer"

def force_answer(state: State) -> dict:
    dangling = state["messages"][-1]
    history = state["messages"][:-1]
    note = HumanMessage(content="Search limit reached. Answer now from the results above and say what is missing.")
    answer = llm.invoke([SYSTEM] + history + [note])
    return {"messages": [RemoveMessage(id=dangling.id), answer]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_node("force_answer", force_answer)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", route, ["tools", "force_answer", END])
builder.add_edge("tools", "call_model")
builder.add_edge("force_answer", END)
research_agent = builder.compile()

result = research_agent.invoke({"messages": [HumanMessage(content="How much did UPI transaction volume grow from 2023 to 2024?")]})
for m in result["messages"]:
    if isinstance(m, AIMessage) and m.tool_calls:
        print("searched:", [c["args"]["query"] for c in m.tool_calls])
print(result["messages"][-1].content)

```

A typical run prints something like this. The queries and wording will differ.

```python
searched: ['UPI transactions 2024']
searched: ['UPI 2023']
UPI handled about 118 billion transactions in 2023 [upi-2023] and about 172 billion in 2024 [upi-2024]. That is growth of roughly 46 percent.
```

The model searched once and then searched again for the missing year. It then answered with a citation after each fact. 172 divided by 118 is about 1.46 so the growth figure is right. If the model kept searching past three calls the router would send it to force_answer instead of looping until the recursion limit.

---

## 7. Libraries & Ecosystem

- Module 9's External APIs and Custom Tools patterns for building a search tool.
- ToolNode from langgraph.prebuilt to run the tool calls and tools_condition for a simple loop without a cap.
- add_messages and RemoveMessage from Module 6 to keep the history valid when the loop is cut short.
- Web search APIs such as Tavily or Brave Search or an internal knowledge base or vector store behind the search tool in production.
- Send from Module 14 to run several research agents in parallel on sub questions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Provides current and specific information that training data cannot.
- The loop handles questions that need more than one lookup.
- Cited answers can be checked by the supervisor and the user.

### 8.2 Limitations

- Search quality limits research quality. A poor search tool gives a poor research agent whatever the graph looks like.
- Every extra search adds latency and model tokens.
- The model can still misread or over-generalise a passage. Citations make that easier to catch but do not prevent it.
- Without a search cap the loop can run until it hits recursion_limit.

### 8.3 Alternatives to consider

If the facts already sit in your own documents a RAG pipeline may be enough without an agent loop. Module 18 covers RAG Integration. For a worker that writes or changes code instead of gathering information see Coding Agent the next topic in this module.

---

## 9. Best Practices

- Invest in the search tool first because it limits everything else.
- Return short passages with source ids from the tool and ask for citations in the answer.
- Cap the number of searches and force a final answer when the cap is reached.
- Tell the agent to say what is missing instead of guessing.

---

## 10. Real Company Usage

Deep research products such as OpenAI's deep research in ChatGPT and Google's Gemini Deep Research and Perplexity all follow this loop. They search and read and search again for several minutes. Then they return a report with citations.

Anthropic's 2025 post on its multi-agent research system describes a lead agent that starts several research subagents in parallel. Each subagent searches on its own and returns condensed findings. A separate step adds citations to the final report.

LangChain publishes an open source deep research agent built on LangGraph. Teams often start from it and swap in their own search tools and prompts.

---

## 11. Hands-on Project

Here is a company research agent with two tools. The model can call both in one turn as covered in Module 9's Parallel Tool Calling topic. The tool data is fixed so you can focus on the flow. You need an OPENAI_API_KEY to run it.

```python
from typing import Annotated, TypedDict
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition

NEWS = {"acme corp": "[news-1] Acme Corp launched a new line of solar water heaters in October."}
FINANCIALS = {"acme corp": "[fin-1] Acme Corp revenue grew 12% year on year last quarter to 480 crore rupees."}

@tool
def search_company_news(company: str) -> str:
    """Search recent news about one company. Returns passages with source ids."""
    return NEWS.get(company.lower(), "No news found.")

@tool
def search_company_financials(company: str) -> str:
    """Search recent financial results for one company. Returns passages with source ids."""
    return FINANCIALS.get(company.lower(), "No financial data found.")

tools = [search_company_news, search_company_financials]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0).bind_tools(tools)

SYSTEM = SystemMessage(content=(
    "You are a company research agent. Use the tools to gather facts before answering. "
    "Write a short overview using only tool results and cite the source id after each fact. "
    "If a tool finds nothing, say so instead of guessing."
))

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    return {"messages": [model.invoke([SYSTEM] + state["messages"])]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
research_agent = builder.compile()

result = research_agent.invoke(
    {"messages": [HumanMessage(content="Give me a brief overview of Acme Corp's recent news and financial performance")]},
    config={"recursion_limit": 10},
)
for m in result["messages"]:
    if isinstance(m, AIMessage) and m.tool_calls:
        print("tools called:", sorted(c["name"] for c in m.tool_calls))
print(result["messages"][-1].content)

```

A typical run prints something like this. The wording will differ.

```python
tools called: ['search_company_financials', 'search_company_news']
Acme Corp launched a new line of solar water heaters in October [news-1]. Its revenue grew 12% year on year last quarter to 480 crore rupees [fin-1].
```

The model asked for news and financials in the same turn. ToolNode ran both. The model then wrote an overview with a citation after each fact. Try asking about a company that is not in the data and check that the agent says it found nothing instead of inventing numbers.

---

## 12. Production Tips & Debugging

- Test the search tool on its own first and check that it returns useful passages with sources.
- Track how many searches real requests need and tune the cap from that data.
- Spot check citations against the sources. A citation that does not support the sentence is a sign of a weak prompt or weak search results.
- Watch for the agent repeating the same query. That usually means the tool returned nothing useful and the prompt does not say what to do next.

> **Common mistake**
> 
> Building a research agent that stops after one search or that has no cap at all. The first fails on questions that need several facts. The second can burn tokens until it hits the recursion limit.

---

## 13. Summary

A research agent gathers current facts through search tools. It loops until it has enough and then writes one answer with sources.

- Search quality limits the whole agent.
- Ask for citations and cap the number of searches.
- When the cap is hit remove the dangling tool call and answer from what was found.
- The next topic Coding Agent covers a worker that writes and changes code.

