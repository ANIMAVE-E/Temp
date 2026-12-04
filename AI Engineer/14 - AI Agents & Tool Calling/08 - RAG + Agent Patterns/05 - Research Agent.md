# Research Agent

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/research-agent

The previous lesson covered retrieval routing sending each query to the right knowledge source. This lesson covers research agent an agent dedicated specifically to gathering and synthesizing information toward a broader research goal combining several of the patterns covered earlier in this module.

![A broad research goal like understanding a topic handled by a research agent gathering and synthesizing information toward it resulting in a coherent well-grounded research summary produced](../images/research-agent/1785918193885-900134126.png)

*This is exactly what a research agent does: gathering and synthesizing information across many searches into one coherent research summary.*

---

## 1. Introduction

### 1.1 What is it?

A research agent is an agent built to gather and synthesize information toward a broad goal such as summarise the EV market in India. It plans many searches and reads the results. It follows up on new leads and then writes a report where every claim points to a source. It differs from a RAG chatbot in scope. A chatbot answers one question in seconds while a research agent may run dozens of searches over several minutes.

### 1.2 Why does it exist?

Research agents exist because a real research task needs far more than one search and one answer. The useful facts are spread across many sources. Some leads only appear after reading the first results and the final output has to be organised and cited. Doing that by hand takes an analyst hours. An agent can do a first draft in minutes and leave the human to check and refine it.

### 1.3 Why should you learn it?

This lesson combines query planning and multi-step retrieval and retrieval routing from earlier in this module into one purpose-built agent. Deep research features in ChatGPT and Gemini and Perplexity are research agents so knowing how they work helps you build your own for internal data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher who reads many sources cross-references them and writes a coherent summary produces something far more useful than someone who reads one article and stops. A research agent performs that same thorough process automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed thorough market research on a new topic but couldn't manually search and synthesize dozens of sources for every request. A research agent automated that entire process from planning searches to producing a coherent summary.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrieval routing covered in the previous lesson sends a query to the right source. A research agent goes further combining routing planning and multi-step retrieval into one agent dedicated to thorough research.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Research goal | A broad objective like understanding a topic thoroughly |
| Search iteration | One round of searching as part of a larger research process |
| Synthesis | Combining findings from many searches into one coherent summary |
| Research plan | The list of sub-questions the agent intends to cover before it starts searching |
| Note | A short extracted finding stored together with the source it came from |
| Reflection step | A check after each round that asks what is still missing and adds follow-up searches |
| Search budget | The maximum number of searches or tokens or minutes one research run may use |
| Citation | A marker in the final report that links a claim to the note and source behind it |

### 3.2 Fundamental principles

A single search runs one query and answers from one set of results. A research agent runs a loop of plan and search and read and reflect until the plan is covered or the budget runs out. Then it writes. The key design choice is to keep notes and not raw pages. Each search result is reduced to a few short findings with the source attached. The writer works only from these notes. This keeps the context small and makes every claim traceable.

![Single search running one query getting one set of results and giving an answer directly compared with a research agent running repeated searches and synthesis toward a complete understanding](../images/research-agent/1785918195825-330301467.png)

*This comparison shows exactly what makes a research agent thorough: repeated searching and synthesis not a single quick answer.*

### 3.3 Important components

- A planner that turns the broad goal into sub-questions (query planning).
- Search tools for the web and internal sources picked by retrieval routing.
- A reader that extracts short notes with their source from each result.
- A reflection step that finds gaps and adds follow-up searches (multi-step retrieval).
- A writer that turns the notes into a structured report with citations.
- A budget that caps searches and time and cost.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Agent given a broad research goal.
> - Agent plans and runs several searches over time.
> - Agent synthesizes findings across all the searches run.
> - Agent produces a coherent well-grounded research summary.

### 4.2 Internal processing

Internally the agent keeps a queue of searches and a list of notes. Each loop takes the next search from the queue and runs it. It skips sources it has already read and turns new results into notes. After the planned searches are done the reflection step reads the notes and may push a few follow-up searches onto the queue. When the queue is empty or the budget is used up the writer produces the report. Larger systems run several searcher sub-agents in parallel and a lead agent merges their notes.

![Agent given a broad research goal agent planning and running several searches over time agent synthesizing findings across all the searches run agent producing a coherent well-grounded research summary](../images/research-agent/1785918197530-170910549.png)

*This flow is exactly the practical process behind a research agent thoroughly investigating a broad topic.*

### 4.3 Data flow

Core research agent capabilities include query planning breaking the goal into searchable questions multi-step retrieval following up on what earlier searches revealed and synthesis combining findings into one coherent summary.

![Core research agent capabilities including query planning breaking the goal into searchable questions multi-step retrieval following up on what earlier searches revealed and synthesis combining findings into one coherent summary](../images/research-agent/1785918199365-183070340.png)

*Recognizing these capabilities together is exactly what a developer needs to build a genuinely thorough research agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing thorough research on a broad topic has the research agent plan and run several searches over that topic. Findings are synthesized across every search into one coherent understanding and the application receives a well-grounded complete research summary.

![An application needing thorough research on a broad topic research agent planning and running several searches over the topic findings synthesized across every search into one coherent understanding application receiving a well-grounded complete research summary](../images/research-agent/1785918201140-286925113.png)

*This end-to-end view is exactly how a research agent fits into a real application needing thorough research on a broad topic.*

### 5.2 Component interaction

- The next lesson covers knowledge agent which answers questions from a maintained knowledge base instead of researching a broad goal.
- This combines multi-step retrieval and query planning and retrieval routing from earlier in this module.
- It also connects to the research assistant lesson in the RAG & Vector Search course and the research agent lesson in the LangGraph course which build the same idea with those tools.

### 5.3 Scalability considerations

Research runs are long and expensive compared to a chat answer. Cap searches and wall clock time and tokens for every run. Run independent searches in parallel. Store notes rather than full pages so the context does not grow with every round. Long runs should save state between steps so a crash does not lose ten minutes of work.

### 5.4 Where it fits in production

Production applications use research agents for tasks like market research competitive analysis and any broad topic genuinely requiring thorough multi-source investigation.

---

## 6. Examples

### 6.1 Beginner example

The beginner habit that matters most is to store every finding with its source from the very first search. Then the final summary can cite each line.

```python
findings = []


def add_finding(text, source):
    findings.append({"text": text, "source": source})


add_finding("UPI handled over 1,000 crore transactions in a single month in 2025.", "npci.org.in")
add_finding("Person to merchant payments are a large share of UPI transactions by count.", "npci.org.in")

for number, f in enumerate(findings, 1):
    print(f"[{number}] {f['text']} (source: {f['source']})")
```

Output:

```text
[1] UPI handled over 1,000 crore transactions in a single month in 2025. (source: npci.org.in)
[2] Person to merchant payments are a large share of UPI transactions by count. (source: npci.org.in)
```

### 6.2 Intermediate example

The intermediate version is a LangGraph loop. A plan node fills the queue. A search node takes one query at a time. A reflect node adds a follow-up when a note mentions something worth checking (here the PM Surya Ghar scheme). A conditional edge either loops back to search or goes to write. The search is a dictionary so the graph runs offline.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph

FAKE_WEB = {
    "solar rooftop subsidy India": "PM Surya Ghar gives a central subsidy for rooftop solar on homes.",
    "solar rooftop payback period": "Payback depends on the tariff and system size and is often several years.",
    "PM Surya Ghar subsidy amount": "The subsidy is capped per household and depends on system capacity.",
}


class ResearchState(TypedDict):
    goal: str
    queue: list[str]
    notes: Annotated[list[str], operator.add]
    rounds: int


def plan(state: ResearchState):
    return {"queue": [f"{state['goal']} subsidy India", f"{state['goal']} payback period"], "rounds": 0}


def search(state: ResearchState):
    query, rest = state["queue"][0], state["queue"][1:]
    found = FAKE_WEB.get(query, "nothing found")
    return {"queue": rest, "notes": [f"{query}: {found}"], "rounds": state["rounds"] + 1}


def reflect(state: ResearchState):
    if not state["queue"] and state["rounds"] < 3 and any("PM Surya Ghar" in n for n in state["notes"]):
        return {"queue": ["PM Surya Ghar subsidy amount"]}
    return {}


def next_step(state: ResearchState):
    return "search" if state["queue"] and state["rounds"] < 4 else "write"


def write(state: ResearchState):
    print(f"Brief on {state['goal']} after {state['rounds']} searches:")
    for note in state["notes"]:
        print(" -", note)
    return {}


graph = StateGraph(ResearchState)
graph.add_node("plan", plan)
graph.add_node("search", search)
graph.add_node("reflect", reflect)
graph.add_node("write", write)
graph.add_edge(START, "plan")
graph.add_edge("plan", "search")
graph.add_edge("search", "reflect")
graph.add_conditional_edges("reflect", next_step, ["search", "write"])
graph.add_edge("write", END)
app = graph.compile()
app.invoke({"goal": "solar rooftop", "queue": [], "notes": [], "rounds": 0})
```

Output:

```text
Brief on solar rooftop after 3 searches:
 - solar rooftop subsidy India: PM Surya Ghar gives a central subsidy for rooftop solar on homes.
 - solar rooftop payback period: Payback depends on the tariff and system size and is often several years.
 - PM Surya Ghar subsidy amount: The subsidy is capped per household and depends on system capacity.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A market research tool uses a research agent to plan searches across industry reports competitor sites and news sources synthesizing everything into one coherent market overview for a business team.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete small research agent over a local corpus. It plans three searches and runs them while skipping sources it has already read. It reflects once to add a follow-up search and then writes a brief with numbered citations. The budget caps it at five searches.

```python
import re

CORPUS = [
    {"url": "kb/ev-sales-2025", "text": "EV sales overview: electric two wheelers made up most EV sales in India in 2025."},
    {"url": "kb/ev-charging", "text": "Charging overview: public charging stations are concentrated in metro cities."},
    {"url": "kb/ev-battery-cost", "text": "Battery cost challenge: battery packs are the largest single cost in an electric scooter."},
    {"url": "kb/ev-subsidy", "text": "Subsidy update: the PM E-DRIVE scheme replaced FAME II subsidies for electric two wheelers."},
]


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower()))


def search(query, seen):
    q = words(query)
    hits = [(len(q & words(doc["text"])), doc) for doc in CORPUS if doc["url"] not in seen]
    hits = [h for h in hits if h[0] >= 2]
    hits.sort(key=lambda h: -h[0])
    return [doc for _, doc in hits[:1]]


def plan(goal):
    return [f"{goal} sales overview", f"{goal} charging overview", f"{goal} cost challenge"]


def follow_ups(notes):
    """Reflection step: look for a lead worth one more search."""
    for note in notes:
        if "subsid" in note["text"].lower() or "cost" in note["text"].lower():
            return ["electric two wheelers subsidy update"]
    return []


def research(goal, max_searches=5):
    queue, notes, seen, searches = plan(goal), [], set(), 0
    followed_up = False
    while queue and searches < max_searches:
        query = queue.pop(0)
        searches += 1
        for doc in search(query, seen):
            seen.add(doc["url"])
            notes.append(doc)
        if not queue and not followed_up:
            queue += follow_ups(notes)
            followed_up = True
    return notes, searches


def synthesize(goal, notes):
    lines = [f"Research brief: {goal}"]
    for i, note in enumerate(notes, 1):
        finding = note['text'].split(': ', 1)[1]
        lines.append(f"- {finding[0].upper() + finding[1:]} [{i}]")
    lines.append("Sources: " + ", ".join(f"[{i}] {n['url']}" for i, n in enumerate(notes, 1)))
    return "\n".join(lines)


notes, used = research("EV")
print(f"Searches used: {used}")
print(synthesize("EV market in India", notes))
```

Running the file prints:

```text
Searches used: 4
Research brief: EV market in India
- Electric two wheelers made up most EV sales in India in 2025. [1]
- Public charging stations are concentrated in metro cities. [2]
- Battery packs are the largest single cost in an electric scooter. [3]
- The PM E-DRIVE scheme replaced FAME II subsidies for electric two wheelers. [4]
Sources: [1] kb/ev-sales-2025, [2] kb/ev-charging, [3] kb/ev-battery-cost, [4] kb/ev-subsidy
```

### 7.2 Code explanation

- plan turns the goal into three sub-questions. In a real agent an LLM writes these.
- search returns the best unseen document with at least two matching words so the same source is never read twice.
- follow_ups is the reflection step. The battery cost note mentions cost so it adds one search about subsidies.
- research runs the queue until it is empty or max_searches is reached and only reflects once to keep the run bounded.
- synthesize writes one line per note with a numbered citation and lists the sources at the end.

### 7.3 Best coding practices

- Set a maximum number of searches keeping the research process bounded and cost-effective.
- Cite or reference which finding came from which search supporting transparency and verification of the final summary.
- Store short notes with their source instead of whole pages so the writer's context stays small.
- Make the writer use only the notes and require a citation for every claim.
- Save state after each step so a long run can resume after a failure.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph (taught fully in the LangGraph course) for the plan search reflect loop and checkpointing. LangChain's open source open_deep_research project is a ready example built on it.
- Web search APIs designed for agents such as Tavily and Exa and the Brave Search API.
- Built in web search tools in provider APIs such as the OpenAI Responses API web search tool and Anthropic's web search tool.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK and CrewAI provide the loop and tool calling and state. OpenAI also offers deep research models in its API for teams that want a hosted research agent instead of building one.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse record every search and note so you can see why a report says what it says. Evaluation sets of research questions with known answers help check that new prompts do not reduce accuracy.

### 8.4 When to use each

Use a research agent for broad topics genuinely requiring thorough multi-source investigation and a single retrieval call for simple narrow questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A research agent produces genuinely thorough well-grounded summaries a single search could never match.
- It automates a research process that would otherwise require significant manual effort.

### 9.2 Drawbacks

- Running many searches adds significant latency and cost compared to a single query.
- Poor synthesis can produce a summary that misrepresents or oversimplifies the underlying findings.

### 9.3 Trade-offs

A research agent trades meaningful added cost and latency for genuinely thorough well-grounded research summaries.

### 9.4 Common mistakes

- Not setting a search limit letting an open-ended research goal run indefinitely.
- Synthesizing findings without tracking their sources making the summary hard to verify.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets a clear search limit tracks sources for every finding and evaluates synthesis quality against the original research goal.

### 10.2 Optimization techniques

Run independent searches in parallel where possible reducing the overall time a thorough research process takes.

### 10.3 Performance recommendations

Test research agent output against a range of topics confirming synthesis remains accurate and well-grounded across different subject areas.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI launched deep research in ChatGPT in February 2025. It is an agent that searches and reads many web pages over several minutes and then writes a cited report. OpenAI later made deep research models available in its API.

### 11.2 Anthropic

Anthropic published an engineering write-up on how it built Claude's Research feature. A lead agent plans the work and starts several sub-agents that search in parallel and then a separate step adds citations. The post discusses token cost and evaluation in detail.

### 11.3 Google

Google offers Deep Research in the Gemini app. It shows the user a research plan to edit before it starts browsing and then produces a multi-page report with sources.

### 11.4 Perplexity

Perplexity offers a Deep Research mode that runs many searches and reads hundreds of sources before writing a report. It is built on the same plan search read write loop.

### 11.5 LangChain

LangChain maintains open_deep_research as an open source research agent on LangGraph. It is a good codebase to read after this lesson because it shows planning and parallel research and report writing with configurable models and search tools.

### 11.6 Production architecture

A typical production setup plans a bounded set of searches. It runs them in parallel through routed search tools and keeps short notes with sources. It reflects for gaps and then writes a cited report. Every step is traced and the run stops at its budget.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small research agent that plans runs and synthesizes a bounded set of searches for a sample goal.

### 12.2 Step-by-step implementation

1. Write a function planning a set of search queries from a broad research goal.
2. Write a function representing running one search and returning a finding.
3. Write a function synthesizing all findings into one coherent summary.
4. Discuss how you would track and cite the source of each finding.

### 12.3 Production-ready approach

A production-ready approach sets a bounded search limit tracks sources for verification and tests synthesis quality across a range of realistic research goals.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The report cites a source that does not support the claim because notes lost their source link along the way.
- The agent keeps re-reading the same pages because seen sources are not tracked.
- The run never stops because the reflection step always finds one more thing to check.
- The context overflows because whole pages are passed to the writer instead of notes.

### 13.2 Debugging techniques

When a summary seems inaccurate trace it back through the synthesis step to the original finding and search that produced it.

### 13.3 Monitoring

Monitor how many searches a research agent typically runs and how long the overall research process takes.

### 13.4 Logging

Log every planned search its finding and how it fed into the final synthesis supporting debugging of inaccurate summaries.

### 13.5 Security

Ensure a research agent only searches sources it has legitimate access to respecting the same access controls as any other retrieval.

### 13.6 Cost optimization

Set a sensible search limit since each additional search a research agent runs adds directly to overall cost.

---

## 14. Summary

### 14.1 Key takeaways

- A research agent gathers and synthesizes information across multiple searches toward a broad research goal.
- Query planning multi-step retrieval and synthesis together make thorough research possible.
- A clear search limit keeps the process bounded in cost and time.

### 14.2 Important points to remember

- Set a bounded search limit for every research goal.
- Track sources for every finding to keep summaries verifiable.
- The next lesson covers knowledge agent an agent dedicated to answering questions from a maintained knowledge base.

### 14.3 Quick revision

A research agent plans and runs multiple searches toward a broad goal synthesizing findings into one coherent well-grounded summary. The next lesson covers knowledge agent an agent dedicated to answering questions from a maintained knowledge base.

