# Shared State Between Graphs

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/shared-state-between-graphs

Most examples in this module used a parent and a child that share the same schema. Child Graph showed a first wrapper for a child with different fields. This final topic gives the full rules. It covers which keys flow between parent and child and how reducers behave at the boundary. It also covers when to add a subgraph directly and when to bridge it with a wrapper node.

This closes the Subgraphs module. A reusable subgraph usually has generic field names. A specific parent usually has its own names. Getting the boundary right is what lets the same subgraph work in many parents without bugs.

![Matching schemas using direct use with no transformation different schemas needing a wrapper function to bridge them](../images/shared-state-between-graphs/1786088389121-729015594.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team wanted to reuse a generic text_cleaning subgraph. It expected raw_input and returned cleaned_output. Their parent graph used customer_message and processed_message instead. A small wrapper node mapped the fields in and out. The subgraph stayed unchanged and fitted cleanly into the parent.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A reusable subgraph with generic field names will rarely match a specific parent's schema exactly. Forcing the names to match breaks every other parent that already uses the subgraph. Sharing keys carelessly causes a quieter bug. A list key with a reducer can end up with duplicated items after the subgraph returns.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> You need to know exactly which keys cross the boundary and how the parent merges them. Then you can choose between adding the subgraph directly and wrapping it. Both the subgraph and the parent stay clean.

---

## 2. Core Concepts

### 2.1 When schemas match directly

When you add a compiled subgraph with add_node LangGraph passes the parent's state into it. Keys that exist in both schemas flow in and flow back out. Keys that only the child has stay private to the child and never appear in the parent's state. Keys that only the parent has are simply not visible inside the child. The schemas do not need to be identical. They only need to share the keys the child reads and writes.

### 2.2 When schemas genuinely differ

When the child needs different names or a different shape you do not add it directly. You write a plain wrapper node in the parent. It builds the child's input from the parent's state and calls the child's invoke method. Then it turns the result into an update for the parent.

### 2.3 The wrapper is just a regular node

The wrapper is an ordinary node like the ones from Module 3. It just happens to call subgraph.invoke inside. Config and the checkpointer still reach the child through the wrapper. An interrupt inside the child still pauses the whole run.

### 2.4 Keeping the subgraph itself unchanged

The point of this pattern is that the reusable subgraph never changes. All mapping lives in the wrapper and each parent writes its own wrapper.

### 2.5 Reducers at the boundary

When a child added directly finishes LangGraph sends its final values for the shared keys back to the parent as one update. The parent then applies its own reducer to that update. For a key with no reducer the child's value simply replaces the parent's value. For a list key with operator.add the child returns the whole list including the items it received. The parent then appends all of them again and you get duplicates. Message lists with add_messages do not have this problem because add_messages matches messages by id and skips ones it already has.

| Schema Relationship | Integration Approach |
|---|---|
| Same keys or the child only uses a subset of parent keys | Add the subgraph directly as a node |
| Shared messages key with add_messages | Add directly. Messages are matched by id so nothing is duplicated |
| Shared list key with operator.add | Use a wrapper that returns only the new items or rename the key |
| Different field names or shapes | A wrapper node maps fields in and out |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow bridging different state schemas**
> 
> - List the keys the child reads and writes.
> - If all of them exist in the parent with the same meaning and no append style reducer then add the child directly with add_node.
> - Otherwise write a wrapper node.
> - In the wrapper build the child's input from the parent's state and call subgraph.invoke.
> - Return only the parent keys that should change. Register the wrapper as the node instead of the subgraph.

![Parent state going into a wrapper node translated into the subgraph's own shape then translated back to parent state](../images/shared-state-between-graphs/1786088391491-671164984.png)

---

## 4. Architecture & System Design

### 4.1 Isolation of translation logic

All mapping logic lives in the wrapper. The reusable subgraph and the parent's state design stay independent of each other. When the subgraph is added directly the shared keys are the contract between the two. Then a change to one of those keys in either graph is a breaking change.

### 4.2 Direct add versus wrapper with a list reducer

Below a parent and a research subgraph share question and notes. notes uses operator.add in both. The subgraph also has a private search_hits key. The script runs the parent twice. The first run adds the subgraph directly. The second run calls it through a wrapper that starts the child with an empty notes list.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class ParentState(TypedDict):
    question: str
    notes: Annotated[list[str], operator.add]
    answer: str

class ResearchState(TypedDict):
    question: str
    notes: Annotated[list[str], operator.add]
    search_hits: list[str]

def search(state: ResearchState) -> dict:
    hits = [f"doc about {state['question']}", "doc about caching basics"]
    return {"search_hits": hits}

def take_notes(state: ResearchState) -> dict:
    return {"notes": [f"found {len(state['search_hits'])} docs"]}

research_builder = StateGraph(ResearchState)
research_builder.add_node("search", search)
research_builder.add_node("take_notes", take_notes)
research_builder.add_edge(START, "search")
research_builder.add_edge("search", "take_notes")
research_builder.add_edge("take_notes", END)
research_subgraph = research_builder.compile()

def plan(state: ParentState) -> dict:
    return {"notes": ["plan: research first"]}

def write_answer(state: ParentState) -> dict:
    return {"answer": " | ".join(state["notes"])}

def research_wrapper(state: ParentState) -> dict:
    out = research_subgraph.invoke({"question": state["question"], "notes": [], "search_hits": []})
    return {"notes": out["notes"]}

def build_parent(research_node):
    builder = StateGraph(ParentState)
    builder.add_node("plan", plan)
    builder.add_node("research", research_node)
    builder.add_node("write_answer", write_answer)
    builder.add_edge(START, "plan")
    builder.add_edge("plan", "research")
    builder.add_edge("research", "write_answer")
    builder.add_edge("write_answer", END)
    return builder.compile()

start = {"question": "Redis TTL", "notes": [], "answer": ""}

direct = build_parent(research_subgraph).invoke(start)
print("Direct:", direct["notes"])
print("search_hits in parent state:", "search_hits" in direct)

wrapped = build_parent(research_wrapper).invoke(start)
print("Wrapped:", wrapped["notes"])

```

Output:

```python
Direct: ['plan: research first', 'plan: research first', 'found 2 docs']
search_hits in parent state: False
Wrapped: ['plan: research first', 'found 2 docs']
```

The direct run duplicated the plan note. The child received the plan note and kept it in its own notes list. On return the parent appended the child's whole list. The private search_hits key never reached the parent in either run. The wrapper fixed the duplicate because the child only returned what it added.

### 4.3 Sharing a messages key

Agent subgraphs usually share only a messages key with the parent. This works well because add_messages updates messages by id. Messages the child received come back with the same ids and are not added again.

```python
from typing import Annotated, TypedDict
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

class ParentState(TypedDict):
    messages: Annotated[list, add_messages]

class AgentState(TypedDict):
    messages: Annotated[list, add_messages]
    draft: str

def think(state: AgentState) -> dict:
    return {"draft": "Use a TTL of 300 seconds"}

def reply(state: AgentState) -> dict:
    return {"messages": [AIMessage(content=state["draft"])]}

agent_builder = StateGraph(AgentState)
agent_builder.add_node("think", think)
agent_builder.add_node("reply", reply)
agent_builder.add_edge(START, "think")
agent_builder.add_edge("think", "reply")
agent_builder.add_edge("reply", END)
agent_subgraph = agent_builder.compile()

parent_builder = StateGraph(ParentState)
parent_builder.add_node("agent", agent_subgraph)
parent_builder.add_edge(START, "agent")
parent_builder.add_edge("agent", END)
graph = parent_builder.compile()

result = graph.invoke({"messages": [HumanMessage(content="What TTL should I use?")]})
for m in result["messages"]:
    print(type(m).__name__, "->", m.content)

```

Output:

```python
HumanMessage -> What TTL should I use?
AIMessage -> Use a TTL of 300 seconds
```

The child's private draft key stayed inside the child. Only the new AIMessage was added to the parent's history. This is the shape the next module uses for agents.

---

## 5. Examples

### 5.1 A simple example

A generic cleaning subgraph with raw_input and cleaned_output is wrapped to fit a parent that uses customer_message and processed_message. Section 6 shows the code.

### 5.2 A slightly bigger example

The same cleaning subgraph is reused in a ticket graph and a document graph. Each parent has its own small wrapper. Section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A shared PII redaction subgraph uses generic raw_text and redacted_text fields. A customer support parent stores customer_message. A document processing parent stores document_content. Each parent has a small wrapper that maps its own field into raw_text and copies redacted_text back. The redaction rules live in one place and every parent gets fixes at the same time.

---

## 6. Code Implementation

A generic subgraph wrapped to fit a parent graph with completely different field names.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class CleaningState(TypedDict):
    raw_input: str
    cleaned_output: str

def strip_and_lower(state: CleaningState) -> dict:
    return {"cleaned_output": state["raw_input"].strip().lower()}

cleaning_builder = StateGraph(CleaningState)
cleaning_builder.add_node("strip_and_lower", strip_and_lower)
cleaning_builder.add_edge(START, "strip_and_lower")
cleaning_builder.add_edge("strip_and_lower", END)
text_cleaning_subgraph = cleaning_builder.compile()

class ParentState(TypedDict):
    customer_message: str
    processed_message: str

def cleaning_wrapper(state: ParentState) -> dict:
    sub_result = text_cleaning_subgraph.invoke({
        "raw_input": state["customer_message"],
        "cleaned_output": "",
    })
    return {"processed_message": sub_result["cleaned_output"]}

parent_builder = StateGraph(ParentState)
parent_builder.add_node("cleaning_wrapper", cleaning_wrapper)
parent_builder.add_edge(START, "cleaning_wrapper")
parent_builder.add_edge("cleaning_wrapper", END)

graph = parent_builder.compile()
result = graph.invoke({"customer_message": "  I NEED Help URGENTLY  ", "processed_message": ""})
print(result["processed_message"])
```

Output:

```python
i need help urgently
```

The parent never sees raw_input or cleaned_output. The wrapper is the only place that knows both sets of names.

---

## 7. Libraries & Ecosystem

- A compiled subgraph's invoke method called from inside a plain wrapper node.
- add_node with a compiled subgraph for the direct case where keys are shared.
- Reducers from Module 2 such as operator.add and add_messages which decide how the child's returned values merge into the parent.
- input_schema and output_schema on StateGraph to limit which keys a subgraph accepts and returns.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A generic reusable subgraph fits into any parent whatever that parent calls its fields.
- The reusable subgraph stays unchanged across many parents.
- All mapping logic sits in one small wrapper per parent.
- A wrapper can return only new items and so avoids duplicate entries from append style reducers.

### 8.2 Limitations

- A wrapper adds one more node to read compared to a direct add.
- Each wrapper must be updated if the subgraph's input or output keys change.
- When a subgraph is called from a wrapper the parent's stream shows the wrapper as one node. Pass subgraphs=True when streaming to see the child's own steps.

### 8.3 Alternatives to consider

If you control both graphs from the start you can design them to share a small set of keys such as messages. Then a direct add is simpler than a wrapper. Choose the wrapper when the subgraph is shared across teams or the names truly differ.

---

## 9. Best Practices

- Design a reusable subgraph's schema to be generic first and add wrappers for specific parents.
- Keep a wrapper focused on mapping and do not add unrelated logic to it.
- Check every shared list key for an append reducer before adding a subgraph directly.
- Test each wrapper on its own for both directions of the mapping.

---

## 10. Real Company Usage

The LangGraph documentation describes both ways to use a subgraph. You add it directly when it shares keys with the parent. You invoke it from a node function when the schemas differ. Teams with a shared library of subgraphs mostly use the second way so the library never depends on any one parent's field names.

Multi-agent setups in LangGraph usually share only a messages key between the parent and each agent subgraph. That keeps the boundary small and relies on add_messages to merge safely.

Code reviews of wrapper nodes look at both directions of the mapping. A wrong key name in a wrapper does not crash. It just drops data silently so tests for each wrapper matter.

---

## 11. Hands-on Project

Here is a working example that reuses the same generic subgraph inside two different parents. Each parent has its own wrapper.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class CleaningState(TypedDict):
    raw_input: str
    cleaned_output: str

def strip_and_lower(state: CleaningState) -> dict:
    return {"cleaned_output": state["raw_input"].strip().lower()}

cleaning_builder = StateGraph(CleaningState)
cleaning_builder.add_node("strip_and_lower", strip_and_lower)
cleaning_builder.add_edge(START, "strip_and_lower")
cleaning_builder.add_edge("strip_and_lower", END)
text_cleaning_subgraph = cleaning_builder.compile()

# Parent one: a support ticket graph
class TicketState(TypedDict):
    ticket_body: str
    normalized_body: str

def ticket_wrapper(state: TicketState) -> dict:
    result = text_cleaning_subgraph.invoke({"raw_input": state["ticket_body"], "cleaned_output": ""})
    return {"normalized_body": result["cleaned_output"]}

ticket_builder = StateGraph(TicketState)
ticket_builder.add_node("clean", ticket_wrapper)
ticket_builder.add_edge(START, "clean")
ticket_builder.add_edge("clean", END)
ticket_graph = ticket_builder.compile()

# Parent two: a document graph, with different field names entirely
class DocumentState(TypedDict):
    document_text: str
    normalized_text: str

def document_wrapper(state: DocumentState) -> dict:
    result = text_cleaning_subgraph.invoke({"raw_input": state["document_text"], "cleaned_output": ""})
    return {"normalized_text": result["cleaned_output"]}

document_builder = StateGraph(DocumentState)
document_builder.add_node("clean", document_wrapper)
document_builder.add_edge(START, "clean")
document_builder.add_edge("clean", END)
document_graph = document_builder.compile()

ticket_result = ticket_graph.invoke({"ticket_body": "  HELP MY ORDER  ", "normalized_body": ""})
document_result = document_graph.invoke({"document_text": "  IMPORTANT NOTICE  ", "normalized_text": ""})

print("Ticket graph:", ticket_result["normalized_body"])
print("Document graph:", document_result["normalized_text"])
```

Output:

```python
Ticket graph: help my order
Document graph: important notice
```

The text_cleaning_subgraph did not change at all. Two parents with different field names used it through their own wrappers. As an exercise add a third parent whose state already uses raw_input and cleaned_output and add the subgraph to it directly with no wrapper.

---

## 12. Production Tips & Debugging

- Test each wrapper on its own for both directions of the mapping.
- If a list in the parent's state suddenly has repeated items look for a subgraph added directly on a key with operator.add.
- Keep the reusable subgraph unchanged and do not bend its schema for one parent.
- Document the subgraph's input and output keys as in the Reusable Graphs topic so any new parent can write a correct wrapper quickly.

> **Common mistake**
> 
> Renaming a reusable subgraph's fields to suit one parent. Every other parent that used the old names breaks. Write a small wrapper for that one parent instead.

---

## 13. Summary

Shared keys flow between parent and child when the child is added directly. Private keys stay inside the child. When names or shapes differ a plain wrapper node maps between them and the subgraph stays unchanged.

- The parent applies its own reducer to the child's returned values. Watch out for duplicates on append style list keys.
- add_messages is safe to share because it matches messages by id.
- A wrapper is just an ordinary node that calls the subgraph's invoke method.
- This completes the Subgraphs module. The next module Multi-Agent Systems builds teams of agents on top of these ideas.

