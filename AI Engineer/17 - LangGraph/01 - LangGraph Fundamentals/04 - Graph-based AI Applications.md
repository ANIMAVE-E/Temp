# Graph-based AI Applications

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-based-ai-applications

The first three topics explained what LangGraph is and why it exists and how it relates to LangChain. This topic steps back to the idea underneath all of it. You can draw almost any AI workflow as a graph of boxes and arrows before you write a single line of code.

This is a change in how you think. Most of us write code top to bottom like a recipe. Real AI workflows rarely run like that. A support bot may need to look something up and then check the answer and then try again. Once you can sketch that as a graph the next topics on nodes and edges and state will feel like plain translation.

![A real workflow genuinely sketched on paper as a graph directly becoming genuine working code](../images/graph-based-ai-applications/1786062751065-533397873.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fintech team in Bengaluru was building a loan query assistant. Their first version was one long Python function full of if and while blocks. Every new rule broke an old one. Before the rewrite they drew the flow on a whiteboard. Read the question. Fetch the customer record. Check eligibility. If the data is missing ask the customer. If eligible explain the offer. If not eligible explain why. Each box became a node and each arrow became an edge. The rewrite took two days and new rules now mean adding one box and two arrows.

### 1.2 The business problem

> 💡 **The business problem**
> 
> AI workflows branch and loop because model outputs are uncertain. A plan written as a straight list hides those branches until they show up as bugs in production. Fixing a design flaw after launch costs far more than fixing it on a whiteboard.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LangGraph code is a direct copy of a graph drawing. If you can draw the graph you can write the code. If you cannot draw it no framework will save you. That is why this module teaches the picture first.

---

## 2. Core Concepts

### 2.1 Linear thinking breaks down

A straight script works for do A then B then C. It struggles with do A and if the result is poor do A again or else do B and stop after three tries. You end up with nested loops and flags that are hard to read and hard to test. Agents make this worse because the model itself decides the next step.

### 2.2 Boxes and arrows as the mental model

In a graph each box is a step that does work such as calling a model or searching documents or sending an email. Each arrow says what can happen next. Some arrows are fixed and always taken. Others carry a condition like if spam or if score is low. A loop is simply an arrow that points back to an earlier box.

### 2.3 Designing before coding

Sketching first is cheap. On paper you can spot a loop with no exit or a box that nothing points to or two paths that should merge. All three are real bugs that would otherwise surface while the graph runs. Mermaid flowcharts or any whiteboard tool work fine for the sketch.

### 2.4 The graph as documentation

A graph with clear node names explains itself. A new teammate can read classify then respond or end and understand the flow without reading every function. LangGraph can also draw the compiled graph for you with graph.get_graph().draw_mermaid() so the picture always matches the code.

| Sketch element | LangGraph equivalent | Covered in |
|---|---|---|
| A box | A node | Nodes topic |
| An arrow | An edge added with add_edge | Edges topic |
| A decision diamond | A conditional edge added with add_conditional_edges | Conditional Routing module |
| Data written on the arrows | Shared state | State topic |
| Start and finish dots | START and END | START Node and END Node topics |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a graph-based application**
> 
> - List the steps of the workflow as verbs such as classify or search or answer. Each one becomes a box.
> - Draw arrows for what happens after each step. Mark any arrow that depends on a condition.
> - Find every loop and write down what stops it such as a maximum number of tries.
> - Write down the data each step needs and produces. That list becomes your state.
> - Translate the sketch into LangGraph with one add_node per box and one edge per arrow.

![Linear step by step thinking genuinely breaking down for real branches graph thinking genuinely matching real non-linear workflows](../images/graph-based-ai-applications/1786062753058-402073719.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The whole model fits in one picture. Boxes are units of work. Arrows are decisions about what runs next. The state is the notebook every box can read and write. A graph based app is these three ideas and nothing more. Every advanced feature later in this track from memory to multi agent systems builds on top of them.

![Boxes representing genuine steps of work arrows representing genuine decisions about what happens next](../images/graph-based-ai-applications/1786062754834-671539577.png)

---

## 5. Examples

### 5.1 A simple example

The simplest sketch is one box between START and END. The code maps line for line onto the drawing in the first comment.

```python
# Sketch on paper:  START -> greet -> END

from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    reply: str

def greet(state: State) -> dict:
    return {"reply": f"Namaste {state['name']}"}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)

graph = builder.compile()
print(graph.invoke({"name": "Asha"}))

# Output:
# {'name': 'Asha', 'reply': 'Namaste Asha'}
```

### 5.2 A slightly bigger example

Add a decision diamond and the sketch gets two paths. A message is classified and spam ends straight away while other messages get a reply. That is the code in section 6. The hands-on project in section 11 adds a loop as well so together they cover every shape you will draw in this module.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Think of a document question answering bot. The sketch has search and grade and rewrite and answer boxes. If the grade is poor the arrow goes to rewrite and back to search. The whiteboard also shows the danger at once. Without a limit on tries that loop could run forever on a question the documents cannot answer. The team adds a tries counter to the state before any code is written. You will build a small version of this in section 11.

---

## 6. Code Implementation

The sketch in the comment becomes code. classify and respond are boxes. route is the decision diamond. Passing the list of possible targets to add_conditional_edges lets LangGraph draw both arrows correctly.

```python
# Sketch:  START -> classify -> spam?  yes -> END
#                                       no  -> respond -> END

from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    message: str
    is_spam: bool
    response: str

def classify(state: State) -> dict:
    return {"is_spam": "buy now" in state["message"].lower()}

def respond(state: State) -> dict:
    return {"response": f"Thanks for your message: {state['message']}"}

def route(state: State) -> str:
    return END if state["is_spam"] else "respond"

builder = StateGraph(State)
builder.add_node("classify", classify)
builder.add_node("respond", respond)
builder.add_edge(START, "classify")
builder.add_conditional_edges("classify", route, ["respond", END])
builder.add_edge("respond", END)

graph = builder.compile()
print(graph.invoke({"message": "Hello there"}))
print(graph.invoke({"message": "BUY NOW cheap phones"}))

# Output:
# {'message': 'Hello there', 'is_spam': False, 'response': 'Thanks for your message: Hello there'}
# {'message': 'BUY NOW cheap phones', 'is_spam': True}
```

Notice that the spam result has no response key. The run ended right after classify so respond never wrote that field.

---

## 7. Libraries & Ecosystem

- LangGraph turns the sketch into code with StateGraph and add_node and add_edge and add_conditional_edges.
- Mermaid is a text based diagram language. GitHub and many docs tools render it so you can keep the sketch next to the code.
- graph.get_graph().draw_mermaid() prints the compiled graph as Mermaid text. A later module on observability covers more visual tools.
- LangGraph Studio is a desktop and web tool from LangChain Inc that shows a running graph visually. It is covered in later modules.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Design flaws such as endless loops or dead boxes show up on paper before they cost time in code.
- The gap between design and code is tiny because each box and arrow maps to one line.
- Each box can be tested alone as a plain function.

### 8.2 Limitations

- A messy sketch becomes a messy graph. Graphs with dozens of boxes need grouping which the Subgraphs module covers.
- For a one step task the sketch adds ceremony with no payoff.
- A sketch cannot show runtime problems like slow model calls or bad outputs. You still need tests and tracing.

### 8.3 Alternatives to consider

For a single model call or a fixed straight chain a plain function or a LangChain LCEL chain is simpler. Graph thinking pays off once a workflow has at least one branch or one loop.

---

## 9. Best Practices

- Name boxes with verbs such as classify or fetch_order so the graph reads like a sentence.
- Give every loop an exit condition and write it on the arrow in your sketch.
- Keep the sketch in the repo as Mermaid text and compare it with draw_mermaid() output after changes.
- Match the effort to the workflow. Two minutes of sketching is enough for a three box graph.

---

## 10. Real Company Usage

The LangGraph docs themselves teach this approach. Their guide on thinking in LangGraph asks you to map the workflow as discrete steps before writing code.

Public engineering write ups from teams that use LangGraph usually include a diagram of the agent graph. The diagram is how they explain the system to readers and reviewers.

In design reviews a graph sketch is much easier to discuss than a long function. Reviewers can point at an arrow and ask what happens if this check fails.

---

## 11. Hands-on Project

Here is the document bot from section 5.3 with a loop. The first search fails because the question uses different words. The graph rewrites the query and searches again. The tries counter guarantees the loop ends. The last loop prints the arrows from the Mermaid diagram that LangGraph generates from the compiled graph. Solid arrows are fixed edges and dotted arrows are conditional edges.

```python
# Sketch:  START -> search -> grade -> good?  yes -> answer -> END
#                      ^                no  -> rewrite --+
#                      +---------------------------------+

from typing import TypedDict
from langgraph.graph import StateGraph, START, END

DOCS = {"refund window": "Refunds are allowed within 7 days of delivery."}

class State(TypedDict):
    query: str
    found: str
    tries: int
    good: bool
    answer: str

def search(state: State) -> dict:
    return {"found": DOCS.get(state["query"], ""), "tries": state["tries"] + 1}

def grade(state: State) -> dict:
    return {"good": "refund" in state["found"].lower()}

def rewrite(state: State) -> dict:
    return {"query": "refund window"}

def answer(state: State) -> dict:
    return {"answer": state["found"] or "Sorry, I could not find that."}

def after_grade(state: State) -> str:
    if state["good"] or state["tries"] >= 2:
        return "answer"
    return "rewrite"

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("grade", grade)
builder.add_node("rewrite", rewrite)
builder.add_node("answer", answer)
builder.add_edge(START, "search")
builder.add_edge("search", "grade")
builder.add_conditional_edges("grade", after_grade, ["answer", "rewrite"])
builder.add_edge("rewrite", "search")
builder.add_edge("answer", END)

graph = builder.compile()
result = graph.invoke({"query": "how many days to return", "tries": 0})
print(result["answer"], "| tries:", result["tries"])
for line in graph.get_graph().draw_mermaid().splitlines():
    if "->" in line:
        print(line.strip())

# Output:
# Refunds are allowed within 7 days of delivery. | tries: 2
# __start__ --> search;
# grade -.-> answer;
# grade -.-> rewrite;
# rewrite --> search;
# search --> grade;
# answer --> __end__;
```

Change the rewrite node to return a query that is not in DOCS and run it again. The graph will stop after two tries and print the sorry message. Then print the full draw_mermaid() output and paste it into any Mermaid viewer to compare it with the sketch at the top of the code.

---

## 12. Production Tips & Debugging

- If the code feels confusing go back to the sketch. Most confusing graphs come from a muddled design rather than a LangGraph problem.
- Any loop without a counter or a clear stop rule will run until LangGraph hits its recursion limit and raises GraphRecursionError.
- Print draw_mermaid() after big changes and check it against your sketch. Missing or extra arrows show up at once.
- Keep node names descriptive because they appear in traces and error messages.

> **Common mistake**
> 
> Jumping straight into code for a workflow with several branches. The result is usually extra flags in the state and edges added one by one as bugs appear. Ten minutes with a pen would have shown the right shape from the start.

---

## 13. Summary

Graph thinking means drawing your AI workflow as boxes and arrows before coding. It matches how real AI workflows branch and loop.

- Boxes become nodes. Arrows become edges. Decision diamonds become conditional edges. The data on the arrows becomes state.
- Sketch any workflow that has a branch or a loop and give every loop an exit.
- draw_mermaid() lets you check that the compiled graph matches your sketch.
- The next topic covers Nodes in detail. Nodes are the boxes of your sketch and they do the actual work.

