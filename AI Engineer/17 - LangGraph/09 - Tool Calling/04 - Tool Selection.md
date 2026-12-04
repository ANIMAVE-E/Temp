# Tool Selection

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-selection

Module 5's Tool Selection Routing covered how a graph routes once the model has already decided to call a tool. This topic is about the decision itself. How does the model choose which tool fits a request when more than one looks reasonable? And how can you control or test that choice?

This becomes a real design problem as soon as a graph has several tools. Reliable selection depends mostly on how clearly the tools are described compared with each other. The tool_choice setting and a small test set of questions give you the rest of the control.

![Several available tools the model reasoning about which fits picking one or none at all](../images/tool-selection/1786085194597-523564383.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had two tools search_orders and search_products both described simply as "searches the catalog." The model frequently confused them calling the wrong one for a given question. Rewriting each docstring to be specific about exactly what it searches and when to use it resolved the confusion almost entirely.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Once an agent has several tools overlapping or vague descriptions make it hard for the model to pick the right one. A wrong pick wastes a call at best and triggers the wrong action at worst.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Reliable tool selection comes from clear descriptions that do not overlap plus measuring selection on real questions. Then you know it works instead of hoping it does.

---

## 2. Core Concepts

### 2.1 Selection happens through reasoning over descriptions

The model reads every bound tool's name and description and argument schema and decides which one if any matches the request. It is the same information covered in the Register Tools topic. The model never sees the function code so the text is all it has to go on.

### 2.2 Overlapping descriptions cause confusion

Two tools with similar or vague descriptions confuse the model because the text is its only signal. A good description says what the tool does and also when not to use it. For example use only for rail travel.

### 2.3 Choosing to call no tool at all

Selection includes the choice to call no tool at all. For a greeting or a general question the model should answer in plain text. A good test set always includes a few questions that need no tool.

### 2.4 Too many tools hurts selection quality

A very large number of bound tools makes selection harder. There are more options to compare and more chances of overlap and every tool schema adds tokens to every request. Many teams try to keep the tools bound to any one model call to a small focused set.

### 2.5 Controlling selection with tool_choice

Sometimes you do not want the model to decide. bind_tools accepts tool_choice. Use auto for normal agents. Use required when a step must always produce a tool call such as an extraction step. Use a specific tool name when the graph already knows which tool comes next. LangChain also accepts any as another word for required on OpenAI models. Forcing a tool is reliable but it removes the model's ability to answer in plain text so use it only in steps where that is what you want.

| Selection Quality Factor | Effect |
|---|---|
| Clear specific non-overlapping descriptions | Reliable selection |
| Vague or overlapping descriptions | Frequent wrong or unnecessary tool calls |
| Very large number of bound tools | Degraded selection accuracy overall |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow improving tool selection reliability**
> 
> - List every tool bound to the model together side by side.
> - Check for overlapping or vague descriptions between any two tools.
> - Rewrite each docstring to be specific about exactly when to use that one tool and not another.
> - Test selection directly against a range of realistic and edge-case questions.

![Two tools with similar descriptions causing the model to pick the wrong one](../images/tool-selection/1786085196491-407519238.png)

---

## 4. Architecture & System Design

### 4.1 Clear boundaries produce reliable selection

Clear non-overlapping docstrings each specifying exactly when to use that one tool are what actually produce reliable correct tool selection.

![Clear non-overlapping docstrings producing reliable correct selection](../images/tool-selection/1786085198091-209603531.png)

---

## 5. Examples

### 5.1 A simple example

The tool_choice argument of bind_tools controls selection directly. auto lets the model decide and is the default. required forces at least one tool call. A tool name forces that exact tool. none forbids tool calls. The code below binds the same two tools four ways and prints what is sent to the OpenAI API. It builds the request without calling the API.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def search_flights(origin: str, destination: str) -> str:
    """Search flights between two cities. Use only for air travel."""
    return f"Flights found from {origin} to {destination}"

@tool
def search_trains(origin: str, destination: str) -> str:
    """Search train routes between two cities. Use only for rail travel."""
    return f"Trains found from {origin} to {destination}"

tools = [search_flights, search_trains]
llm = ChatOpenAI(model="gpt-4o-mini", api_key="sk-offline-demo")

for choice in ["auto", "required", "search_trains", "none"]:
    bound = llm.bind_tools(tools, tool_choice=choice)
    print(f"{choice!r:16} -> {bound.kwargs['tool_choice']}")

```

```text
'auto'           -> auto
'required'       -> required
'search_trains'  -> {'type': 'function', 'function': {'name': 'search_trains'}}
'none'           -> none
```

### 5.2 A slightly bigger example

Section 11 builds a small selection test. Each question has an expected tool and one question expects no tool at all. The script prints every pick and a final accuracy score. Run it again after every docstring change.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel agent had separate tools for flights and trains that were both described as search transportation. Questions like Delhi to Jaipur tomorrow got random picks. After each docstring named its mode of transport and said when not to use it the picks became consistent on the team's test questions.

---

## 6. Code Implementation

Two tools with clear non-overlapping descriptions tested against a question that should unambiguously pick one over the other.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def search_flights(origin: str, destination: str) -> str:
    """Search for available flights between two cities.
    Use this only when the user specifically asks about air travel or flights."""
    return f"Flights found from {origin} to {destination}"

@tool
def search_trains(origin: str, destination: str) -> str:
    """Search for available train routes between two cities.
    Use this only when the user specifically asks about train travel."""
    return f"Trains found from {origin} to {destination}"

tools = [search_flights, search_trains]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

response = model.invoke("Find me a train from Delhi to Jaipur")
print(response.tool_calls)
```

```text
[{'name': 'search_trains', 'args': {'origin': 'Delhi', 'destination': 'Jaipur'}, 'id': 'call_...', 'type': 'tool_call'}]
```

The id is generated by the API and changes on every run. The important part is the name search_trains and the two arguments.

---

## 7. Libraries & Ecosystem

- The tool decorator from langchain_core.tools whose docstring drives selection quality.
- bind_tools on a chat model which sends the tool schemas and accepts tool_choice and for OpenAI models parallel_tool_calls.
- A small labelled set of test questions with expected tools which is the simplest way to measure selection accuracy. LangSmith can store such datasets and run them as evaluations.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clear well-designed tool descriptions produce genuinely reliable predictable selection behavior.
- The same underlying mechanism description quality is easy to iterate on without any code structure changes.
- Testing selection directly is straightforward just calling the model with varied sample questions.

### 8.2 Limitations

- Selection reliability degrades as the number of available tools grows very large.
- Even well-described tools can occasionally be selected incorrectly since this is fundamentally a model reasoning process not a deterministic lookup.

### 8.3 Alternatives to consider

For a graph with many tools you can route first and select second. A router picks a small group of relevant tools and only that group is bound for the next call. Module 16 Multi-Agent Systems covers the fuller version where each specialist agent owns its own short tool list.

---

## 9. Best Practices

- Review every pair of tools for overlapping descriptions whenever adding a new one to an existing set.
- Test tool selection directly against a range of realistic questions including ones deliberately close to a boundary between two tools.
- Keep the total number of tools bound to one model reasonably small splitting into a multi-agent structure if the list grows very large.

---

## 10. Real Company Usage

Anthropic's tool use docs and OpenAI's function calling guide both list clear detailed descriptions as the main way to improve tool choice. OpenAI's guide also suggests keeping the number of functions small for higher accuracy.

Teams with many tools usually set naming and description conventions early. A common one is a verb and noun name such as search_trains plus a docstring line saying when not to use the tool.

Splitting a large tool set across specialised sub-agents with smaller tool lists is a common pattern once selection quality starts to drop.

---

## 11. Hands-on Project

Here is a working comparison testing tool selection across three distinct clearly described tools.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def check_weather(city: str) -> str:
    """Check current weather conditions such as rain or temperature for a city.
    Use for questions about weather right now, not about time or money."""
    return f"Weather in {city}: sunny, 27C"

@tool
def check_time(city: str) -> str:
    """Check the current local time in a city.
    Use only when the user asks what time it is somewhere."""
    return f"Current time in {city}: 3:45 PM"

@tool
def check_currency(from_currency: str, to_currency: str) -> str:
    """Check the exchange rate between two currencies given as ISO codes like INR or USD.
    Use for any currency conversion question."""
    return f"Sample rate: 1 {from_currency} = 0.012 {to_currency}"

tools = [check_weather, check_time, check_currency]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

test_cases = [
    ("What time is it in Tokyo right now?", "check_time"),
    ("How much is 100 rupees in dollars?", "check_currency"),
    ("Is it raining in London today?", "check_weather"),
    ("Write a haiku about monsoon rain", "no tool called"),
]

correct = 0
for question, expected in test_cases:
    response = model.invoke(question)
    called = response.tool_calls[0]["name"] if response.tool_calls else "no tool called"
    correct += called == expected
    print(f"{question} -> {called} (expected {expected})")
print(f"Selection accuracy: {correct}/{len(test_cases)}")
```

Run this script and check the printed picks and the accuracy line. Each docstring says what the tool is for so each question should match its tool and the haiku request should call no tool. If a pick is wrong fix the docstrings and run the test again.

---

## 12. Production Tips & Debugging

- If two tools are frequently confused rewrite both docstrings to be more specific and less overlapping rather than assuming the model needs a smarter prompt elsewhere.
- Test tool selection with a batch of varied questions tracking accuracy as a concrete trackable metric over time.
- Consider splitting a very large tool set into smaller specialized groups if selection accuracy degrades noticeably.

> **Common mistake**
> 
> Adding more and more tools to a single model without ever revisiting existing docstrings for overlap letting selection accuracy silently degrade as the tool set grows larger over time.

---

## 13. Summary

Tool selection is the model's own reasoning process over available tool descriptions and its reliability depends almost entirely on how clear and non-overlapping those descriptions are.

- A model can and should choose to call no tool when a plain answer is more appropriate.
- Test selection directly against realistic and boundary-case questions treating accuracy as a measurable quality.
- The next topic Multiple Tools covers designing and managing a genuinely larger set of tools together.

