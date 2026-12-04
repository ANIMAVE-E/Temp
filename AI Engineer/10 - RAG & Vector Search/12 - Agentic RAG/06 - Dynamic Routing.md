# Dynamic Routing

*AI Engineer › RAG & Vector Search › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/dynamic-routing

The previous lesson covered multi-agent systems where several specialised agents work together. This lesson covers dynamic routing. A router looks at each incoming request and decides which agent or tool or pipeline should handle it. Good routing is what lets each specialist see only the requests it is built for.

![An incoming request routed to the best strategy or agent with different requests handled differently](../images/dynamic-routing/1785845289111-756038522.png)

*This is exactly what dynamic routing does: it sends each request to whichever strategy or agent actually fits it best.*

---

## 1. Introduction

### 1.1 What is it?

Dynamic routing is choosing a handler for each request at run time based on what the request is about. The router can be a set of rules or a similarity match against example messages or a language model classifier or a mix of these. Its output is one route name from a fixed list plus ideally a confidence.

Routing appears at several levels. A support bot routes between an order agent and a refund agent. A RAG system routes between a vector index and a SQL database and web search. Some systems also route between a small cheap model and a large expensive model depending on how hard the question looks.

### 1.2 Why does it exist?

Specialised agents only help if the right requests reach them. A refund agent with access to the returns policy is useless if refund questions go to the product catalogue agent. Sending every request to one general agent with every tool also works poorly because more tools and longer prompts make the model pick the wrong tool more often.

### 1.3 Why should you learn it?

Every multi-agent or multi-index system has a router somewhere even if it is hidden inside a framework. Routing errors are also one of the most common causes of bad answers that look like retrieval or generation bugs. Knowing how to build and measure a router saves a lot of debugging time.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Call a bank's customer care number and the IVR asks you to press 1 for card services and 2 for loans. Some banks now let you just say what you need and the system sends you to the right desk. If it cannot understand you it sends you to a general agent. Dynamic routing in an AI system works the same way with a fallback for anything unclear.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online shop has an order tracking agent and a refund agent and a product question agent built on catalogue RAG. Today every chat goes to one big agent with all tools. It often searches the catalogue when someone asks about a refund and its prompt keeps growing. A router in front sends each message to the right specialist and sends unclear messages to a general agent or a human.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a router you either give one agent every tool and accept more mistakes or make the user pick a department themselves. A router makes the choice automatically and cheaply and can be measured and improved separately from the agents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dynamic routing | Choosing a handler for each request at run time based on its content |
| Router | The component that makes the choice. It can be rules or similarity or a model |
| Route | One named destination such as refund or order_status |
| Semantic routing | Comparing the request embedding with example messages for each route and picking the closest |
| Confidence threshold | The minimum score needed to trust a route. Below it the request goes to the fallback |
| Fallback handler | A general agent or a human that receives requests no route matches well |

### 3.2 Fundamental principles

A router maps each request to exactly one route from a fixed list. In this lesson's shop example the routes are order_status and refund and product_question and general. Keeping the list fixed and small makes the router easy to test. Each route has a clear description and a few example messages.

![A router directing requests to Research Agent for fact-finding Writing Agent for drafting and Calculator Tool for math requests](../images/dynamic-routing/1785795523142-350713497.png)

*This classification-based direction is exactly what defines dynamic routing matching each request type to its best-suited handler.*

### 3.3 Important components

- A list of routes with a one line description and example messages for each.
- One or more deciders. Cheap rules first and then semantic similarity or an LLM classifier.
- A confidence threshold and a fallback handler for low confidence requests.
- A labelled test set of real messages for measuring routing accuracy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check cheap rules first such as an order id pattern.
> - If no rule fires compare the message with route examples using embeddings or ask an LLM classifier for a route and confidence.
> - If the confidence is below the threshold send the request to the fallback handler.
> - Otherwise call the handler for the chosen route.
> - Log the route and the confidence and the method used.

### 4.2 Internal processing

A common design is a cascade. Rules handle the obvious cases in microseconds. Semantic similarity handles most of the rest in a few milliseconds. An LLM classifier is called only for the uncertain remainder. Each stage passes on what it cannot decide confidently.

![An incoming request being classified by type routed to matching agent or tool handled by the right specialist](../images/dynamic-routing/1785795524567-368268751.png)

*This classify-then-route sequence is exactly the mechanism that connects incoming requests to the specialized agents covered in the previous lesson.*

### 4.3 Data flow

With one fixed entry point every request takes the same path and uses the same prompt and tools. With routing each request takes a short path to a specialist that has only the tools and documents it needs. The router adds a small cost to every request so it must be fast.

![A single fixed entry point meaning every request handled the same way and dynamic routing meaning each request reaches its best-fit handler](../images/dynamic-routing/1785795526144-741573659.png)

*This targeted handling is exactly the practical advantage dynamic routing provides over a single undifferentiated entry point.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The fallback is not an afterthought. Requests that match nothing well should go to a general agent or a human rather than being forced into the closest wrong route. A wrong confident answer from the wrong specialist is worse than a careful general answer.

![No clear match found falling back to a general handler](../images/dynamic-routing/1785795527642-770865578.png)

*This fallback safety net is exactly what keeps dynamic routing robust against requests that do not fit neatly into any specific category.*

### 5.2 Component interaction

- Routing sends requests to the specialised agents from the previous lesson on multi-agent systems. In supervisor designs the supervisor is the router.
- It builds on adaptive RAG from the previous module which classified questions to choose a retrieval strategy.
- Retrieval planning in the next lesson happens inside a routed agent. Once a request reaches the right agent it decides what to retrieve and in which order.

### 5.3 Scalability considerations

Rules and embedding similarity cost almost nothing per request. An LLM router adds one model call so use a small fast model and short outputs. Cache route decisions for repeated messages. When routes grow beyond a handful consider a two level router (department first then specific task).

### 5.4 Where it fits in production

Routing fits any system with more than one agent or index or model. Customer support and internal helpdesks and RAG over mixed sources (documents plus SQL plus web) are the most common cases.

---

## 6. Examples

### 6.1 Beginner example

The simplest router is a list of rules. Rules are fast and predictable and great for patterns such as order ids. Anything that matches no rule goes to general.

```python
import re

RULES = [
    ("order_status", re.compile(r"\b(?:OD|ORD)\d{6,}\b|where is my order|track", re.I)),
    ("refund", re.compile(r"\brefund|money back|return\b", re.I)),
]


def rule_route(message):
    for route, pattern in RULES:
        if pattern.search(message):
            return route
    return "general"


for message in ["Where is my order OD1234567?", "I want my money back for the shoes", "Do you deliver to Shillong?"]:
    print(f"{rule_route(message):<13} <- {message}")
```

Output:

```text
order_status  <- Where is my order OD1234567?
refund        <- I want my money back for the shoes
general       <- Do you deliver to Shillong?
```

Rules break quickly on real language. Customers say parcel and delivery and kab aayega. That is why rules are usually only the first stage.

### 6.2 Intermediate example

An LLM classifier understands paraphrases and mixed language. Using structured output with a Literal type means the model can only return one of the allowed route names so there is no free text to parse. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-nano"


class Route(BaseModel):
    route: Literal["order_status", "refund", "product_question", "general"]
    confidence: float
    reason: str


ROUTE_GUIDE = """order_status: tracking, delivery date, where is my order
refund: returns, refunds, cancellations, money back
product_question: sizes, specs, stock, comparisons between products
general: anything else including greetings and complaints"""


def llm_route(message):
    response = client.responses.parse(
        model=MODEL,
        instructions="Pick the single best route for the customer message.\n" + ROUTE_GUIDE
        + "\nconfidence is between 0 and 1. Use general if unsure.",
        input=message,
        text_format=Route,
    )
    return response.output_parsed


decision = llm_route("Is the 128 GB variant back in stock or should I cancel my order?")
print(decision.route, decision.confidence, decision.reason)
```

The test message mixes a product question and a possible cancellation. A good router either picks the main intent or sends such messages to a handler that can do both. Write down which behaviour you want and test it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The OpenAI Agents SDK implements routing through handoffs. A triage agent is given the specialist agents as handoff targets and the model chooses which one should take over the conversation. LangGraph implements the same idea with conditional edges or a supervisor node that returns the next node name.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable cascade router. It checks a rule first and then compares the message with example messages for each route. If the best score is below the threshold the message goes to the general handler. Then it measures accuracy on a small labelled test set. TF-IDF keeps it runnable offline. In production use a real embedding model and add the LLM classifier from 6.2 as a third stage for low confidence messages.

```python
import re
from collections import Counter

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

RULES = [("order_status", re.compile(r"\b(?:OD|ORD)\d{6,}\b", re.I))]

EXAMPLES = {
    "order_status": ["where is my order", "track my parcel", "when will my delivery arrive", "order not delivered yet"],
    "refund": ["I want a refund", "how do I return this item", "cancel my order and give money back", "refund not received in my bank"],
    "product_question": ["is this phone available in blue", "what is the battery size", "compare these two laptops", "is the shoe true to size"],
}
HANDLERS = {
    "order_status": lambda m: "order agent: looks up the tracking API",
    "refund": lambda m: "refund agent: searches the returns policy and order history",
    "product_question": lambda m: "product agent: runs RAG over the catalogue",
    "general": lambda m: "general agent: answers or hands over to a human",
}

texts = [t for examples in EXAMPLES.values() for t in examples]
labels = [route for route, examples in EXAMPLES.items() for _ in examples]
vectorizer = TfidfVectorizer(ngram_range=(1, 2)).fit(texts)
example_vectors = vectorizer.transform(texts)


def route(message, threshold=0.35):
    for name, pattern in RULES:
        if pattern.search(message):
            return name, 1.0, "rule"
    scores = cosine_similarity(vectorizer.transform([message]), example_vectors)[0]
    best = scores.argmax()
    if scores[best] < threshold:
        return "general", round(float(scores[best]), 2), "fallback"
    return labels[best], round(float(scores[best]), 2), "similarity"


for message in ["Track ORD8812345 please", "my refund is not received yet", "is this available in black", "Namaste, can I talk to someone?"]:
    name, score, how = route(message)
    print(f"{name:<16} {score:<5} {how:<10} -> {HANDLERS[name](message)}")

TEST_SET = [
    ("parcel still not delivered", "order_status"),
    ("give me my money back", "refund"),
    ("what is the screen size", "product_question"),
    ("return the shoes I bought", "refund"),
    ("are these earphones waterproof", "product_question"),
    ("hello", "general"),
]
results = Counter()
for message, expected in TEST_SET:
    got = route(message)[0]
    results["correct" if got == expected else f"{expected} sent to {got}"] += 1
print(dict(results))
```

Output:

```text
order_status     1.0   rule       -> order agent: looks up the tracking API
refund           0.54  similarity -> refund agent: searches the returns policy and order history
product_question 0.7   similarity -> product agent: runs RAG over the catalogue
general          0.32  fallback   -> general agent: answers or hands over to a human
{'correct': 5, 'refund sent to general': 1}
```

### 7.2 Code explanation

- RULES catches order ids such as ORD8812345 with full confidence and no model call.
- EXAMPLES holds a few real looking messages per route. The router picks the route of the most similar example.
- threshold=0.35 sends weak matches to general. The Namaste message scored 0.32 and went to the fallback instead of being forced into product_question.
- HANDLERS maps each route to its agent. Here they return a description. In a real system each one is an agent with its own tools.
- The test set shows one miss. give me my money back scored below the threshold and went to general. Adding that phrasing as a refund example or passing low confidence messages to the LLM classifier fixes it. This is why you measure the router on its own.

### 7.3 Best coding practices

- Return only route names from a fixed list. Use structured output or an enum.
- Always have a fallback and a confidence threshold.
- Order the cascade from cheapest to most expensive.
- Keep a labelled test set of real messages and check accuracy per route.
- Log every decision with the score and the method.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- semantic-router from Aurelio AI for embedding based routing with example utterances.
- LangGraph conditional edges and the Command object and the langgraph-supervisor package for routing between agents.
- OpenAI Agents SDK handoffs for triage agents that pass the conversation to a specialist.
- LlamaIndex RouterQueryEngine and selectors for routing between indexes or query engines.
- RouteLLM and LiteLLM style gateways for routing between cheap and strong models.

### 8.2 Frameworks

The old LangChain router chains such as MultiPromptChain are legacy. Current LangChain and LangGraph code routes with a structured output classifier plus conditional edges or with tool calling where each specialist is exposed as a tool.

### 8.3 Tools

A confusion matrix from scikit-learn on your labelled set shows which routes get mixed up. Tracing tools such as LangSmith and Langfuse show the chosen route for each run so misroutes are easy to spot.

### 8.4 When to use each

Use rules for exact patterns such as ids and keywords. Use semantic routing when you have many example messages and want low latency. Use an LLM classifier for subtle or mixed language messages. Use handoffs when the specialist should take over the whole conversation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each specialist sees only the requests it was built for with a shorter prompt and fewer tools.
- Cheap routes can avoid calling large models at all.
- The router can be measured and improved separately from the agents.

### 9.2 Drawbacks

- A misroute sends the user to the wrong specialist and the answer looks confident but wrong.
- Messages with two intents do not fit one route.
- Routes and examples need upkeep as products and questions change.

### 9.3 Trade-offs

More routes give more specialised handling but make routing harder and errors more likely. Start with a few broad routes plus a fallback and split a route only when its handler is clearly struggling.

### 9.4 Common mistakes

- No fallback so every message is forced into some route.
- Parsing free text router output instead of using a fixed set of labels.
- Never measuring routing accuracy on real messages.
- Giving routes overlapping descriptions such as orders and deliveries as separate routes.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a cascade of rules then similarity then a small LLM with a threshold and a fallback to a general agent or a human. Teams track routing accuracy on a labelled set and review fallback messages every week to find missing routes.

### 10.2 Optimization techniques

Add real misrouted messages to the route examples. Use a small model for the LLM stage. Let the specialist hand the request back to the router when it realises the request is not for it.

### 10.3 Performance recommendations

Keep router latency to a small share of the total. Cache decisions for repeated messages. Batch embedding calls for high traffic.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI Agents SDK released in 2025 uses handoffs as its routing primitive. Its examples include a triage agent that sends the user to billing or refund or other specialist agents.

### 11.2 LangChain

LangGraph documents supervisor and router patterns for multi-agent systems where a router node returns the next agent's name and conditional edges move control there.

### 11.3 LlamaIndex

LlamaIndex offers a RouterQueryEngine that uses an LLM or embedding selector to choose between query engines such as a summary index and a vector index.

### 11.4 Aurelio AI

Aurelio AI open sourced semantic-router which routes with embeddings of example utterances instead of an LLM call. This makes routing decisions take milliseconds.

### 11.5 RouteLLM

RouteLLM from LMSYS (2024) trains routers that send easy questions to a cheaper model and hard ones to a stronger model. It reported large cost savings while keeping most of the strong model's quality on benchmarks.

### 11.6 Mixture of experts

Mixture of experts models such as Mixtral use a learned router inside the network to send each token to a few expert layers. It is routing at a much lower level but the idea of a cheap decider choosing a specialist is the same.

### 11.7 Production architecture

A typical production design puts a router at the entry point with rules and a semantic stage and an LLM stage. It routes to specialist agents with their own tools and indexes. Low confidence messages go to a general agent or a human and every decision is logged and reviewed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a routing layer for an online shop assistant with order tracking and refund and product question agents plus a general fallback.

### 12.2 Step-by-step implementation

1. Write a one line description and five example messages for each route.
2. Implement the rule stage and the similarity stage from section 7.
3. Add the LLM classifier from 6.2 for messages below the threshold.
4. Collect fifty real or realistic messages including Hinglish and mixed intent ones and label them.
5. Measure accuracy per route and print a confusion matrix.
6. Tune the threshold and the examples and measure again.

### 12.3 Production-ready approach

A production ready version keeps routes and examples in configuration not code. It logs every decision with its score and reviews fallback traffic regularly. It runs the labelled test set in CI so a change to the routes or the model cannot silently reduce accuracy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is overlapping routes so two specialists both seem right and the router flips between them. Another is a threshold set so low that the fallback is never used and unclear messages are forced into the wrong specialist.

### 13.2 Debugging techniques

When an answer is bad check the route first. If the route was wrong look at the score and the nearest examples. If the route was right the problem is in the specialist agent.

### 13.3 Monitoring

Monitor the share of traffic per route and the fallback rate and accuracy on the labelled set. A sudden change in the route mix often means a new product or a new kind of question has appeared.

### 13.4 Logging

Log the message id and the route and the score and which stage decided it. Use these logs to build new examples from real misroutes.

### 13.5 Security

Each handler must enforce its own access control. A user should not reach the refund agent's order data just by phrasing a message cleverly. Treat the router as a convenience and never as a security boundary.

### 13.6 Cost optimization

Decide most requests with rules and similarity and call the LLM only for the uncertain remainder. Use the smallest model that meets your accuracy target.

---

## 14. Summary

### 14.1 Key takeaways

- Dynamic routing chooses the right agent or tool or index for each request at run time.
- A cascade of rules then similarity then an LLM classifier keeps routing cheap and accurate.
- A confidence threshold with a fallback handles anything unclear.

### 14.2 Important points to remember

- Use a fixed list of route names and structured output.
- Measure routing accuracy separately from answer quality.
- Never treat the router as a security boundary.
- The next lesson covers retrieval planning where an agent decides what to retrieve and in which order.

### 14.3 Quick revision

Dynamic routing sends each request to the handler best suited for it using rules and semantic similarity and LLM classification with a threshold and a fallback. Measure it on its own with a labelled set. The next lesson covers retrieval planning where the routed agent decides exactly what and how to retrieve before acting.

