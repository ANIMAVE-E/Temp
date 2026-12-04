# Router Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/router-pattern

The previous module covered multi-agent patterns: supervisor manager-worker planner-executor specialist agents agent handoff and collaborative agents. This module covers advanced agent patterns more sophisticated techniques for improving agent reliability and output quality. We start with the Router Pattern the simplest and most common way to send each request to the part of the system best equipped to handle it.

![A router agent classifies an incoming request and sends it to a billing agent a technical agent or a general agent](../images/router-pattern/1785915039763-351063135.png)

*The router pattern sends each request to the right specialist*

---

## 1. Introduction

### 1.1 What is it?

The router pattern uses a classifier often an LLM itself to look at an incoming request and decide which downstream agent prompt or tool should handle it. Instead of one agent trying to do everything a lightweight router sits at the front and dispatches work to the handler best suited for that specific request.

### 1.2 Why does it exist?

Teams building single do-it-all agents ran into a common problem: a system prompt trying to cover billing questions technical troubleshooting and general chit chat performs worse at all three than three separate focused prompts would. The router pattern exists to split that giant prompt into small specialized handlers and add a cheap first step that picks the right one.

### 1.3 Why should you learn it?

Routing is usually the first advanced pattern teams reach for once a simple agent starts handling more than one type of request. It is cheap to build easy to reason about and it is the foundation that later patterns in this module like evaluator-optimizer and reflection often sit behind.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A support inbox with three kinds of tickets**
> 
> A company had one AI agent answering every support ticket with a single giant prompt covering billing technical issues and account questions. Answers were mediocre across the board because the prompt tried to be an expert in everything at once. They added a small router step that first classified each ticket then sent it to a focused billing agent a focused technical agent or a focused account agent. Quality on each category improved immediately.

### 2.2 Business problem

> 💡 **Cost and quality both suffer from one-size-fits-all agents**
> 
> Sending every request through the most capable most expensive model with a huge prompt wastes money on simple requests and still underperforms on hard ones. A router lets simple requests go to a cheap fast handler while complex requests go to a stronger model controlling cost without sacrificing quality where it matters.

### 2.3 Why this concept is needed

> 💡 **Specialization beats generalization for LLM prompts**
> 
> A prompt written to handle one narrow task can include detailed instructions examples and constraints specific to that task. A prompt trying to cover ten tasks has to stay generic that means worse instructions for every single case. The router pattern lets you keep prompts narrow and specific while still presenting users with one unified entry point.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Router | The component often an LLM call that decides which handler processes a request |
| Intent | The category or purpose the router assigns to an incoming request |
| Route table | The mapping between intents and the handlers that serve them |
| Handler | A specialized agent prompt or function that processes one type of request |
| Confidence threshold | The minimum certainty the router needs before committing to a route |
| Fallback route | The default handler used when the router cannot confidently classify a request |

### 3.2 Fundamental principles

The router pattern separates the decision of what to do from the work of actually doing it. The router itself should be small fast and cheap its only job is classification. The real work happens in the handlers it dispatches to. Keeping the router simple means it stays fast even as you add more handlers and each handler can be developed tested and improved independently of the others.

![A single monolithic agent compared with a router dispatching to focused specialist agents](../images/router-pattern/1785915041954-70707864.png)

*One giant agent versus a router with focused specialists*

### 3.3 Important components

- A classifier that reads the request and outputs an intent label
- A route table that maps each intent to a specific handler
- One or more specialized handlers each focused on a narrow task
- A fallback handler for requests the router cannot confidently classify
- A confidence score or threshold that decides when to use the fallback
- A response layer that returns the handler's output to the caller in a consistent format

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a routed request actually flows**
> 
> - A request arrives at the system's entry point.
> - The router reads the request and produces an intent label usually with a short LLM call or a lightweight classifier.
> - The router checks its confidence in that classification against a threshold.
> - If confidence is high enough the router looks up the matching handler in its route table.
> - If confidence is too low the router sends the request to a default fallback handler instead.
> - The selected handler processes the request using its own focused prompt or logic.
> - The handler's output is returned to the caller in a consistent response format.

### 4.2 Internal processing

Internally the router is usually just another LLM call but with a very constrained job: read the input and output one of a fixed set of labels. Because the output space is small this call can use a cheaper or smaller model than the handlers themselves. Use structured output with an enum or Literal type so the label is always one of the allowed values. Be careful with confidence. A number the LLM writes about itself is often poorly calibrated. More reliable signals are token log probabilities when the API exposes them or the similarity margin between the best and second best intent in an embedding router.

![A request is classified checked against a confidence threshold dispatched to a handler or fallback and the result returned](../images/router-pattern/1785915043657-172476102.png)

*Step by step flow through a routed request*

### 4.3 Data flow

Data in the router pattern moves through three layers. The classifier turns raw input into a structured intent. The route table turns that intent into a concrete handler to call. The handler turns the original request now known to belong to a specific category into a final response.

![The router pattern breaks down into a classifier a route table and a fallback handler](../images/router-pattern/1785915045765-633460594.png)

*The three core building blocks of the router pattern*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production a client request comes through an API gateway to a router agent. The router assigns an intent and dispatches to one of several specialist agents similar to the specialist agents pattern from the Multi-Agent Patterns module. Each specialist may call external tools using the tool calling ideas from the Single-Agent Patterns module and covered in more depth in the Tool Usage Patterns module later in this category. The final response gets logged for later review.

![A client request passes through an API gateway to a router that dispatches to billing refund or fallback specialists that call tools and log results](../images/router-pattern/1785915047329-671335596.png)

*End to end architecture of a router-based agent system*

### 5.2 Component interaction

- Next lesson the Evaluator-Optimizer Pattern often sits behind a router's handler to improve the quality of that handler's output
- The specialist handlers here reuse the specialist agents idea from Module 4 Multi-Agent Patterns but add a routing layer in front of them
- Handlers frequently rely on tool calling which the Tool Usage Patterns module later in this category covers in depth
- The Conditional Routing lesson in the Workflow Patterns module showed branching inside one workflow. The router pattern applies the same idea at the entry point of a whole agent system

### 5.3 Scalability considerations

Because the router itself is a small fast call adding new handlers rarely slows the system down you just add a new entry to the route table. The real scaling concern is keeping the route table accurate as the number of intents grows and monitoring for intents that get misclassified as request patterns shift over time.

### 5.4 Where it fits in production

The router pattern sits right at the entry point of a multi-capability agent system before any specialized logic runs. It is the layer that turns a single ambiguous inbound request into a specific well-defined task that a focused handler can execute confidently.

---

## 6. Examples

### 6.1 Beginner example

A beginner example routes between two intents: a question and a command. If the input is phrased as a question it goes to a question-answering handler. If it looks like an instruction it goes to a task-execution handler. Just two branches is enough to see the pattern working end to end.

### 6.2 Intermediate example

An intermediate example adds a confidence threshold and a fallback. The router classifies requests into five support categories but if its confidence is below eighty percent the request goes to a general handler instead of risking a wrong specialist assignment.

### 6.3 Real-world production example

> 💡 **Multi-department support router**
> 
> A company routes every incoming support message across billing technical sales and account security categories. Each category has its own specialist agent with domain-specific tools and knowledge. A small embedding or classifier router adds only tens of milliseconds while an LLM router call usually adds a few hundred milliseconds. In return accuracy improves on every downstream response because each specialist only ever sees requests it is actually good at handling.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal router pattern implementation. In production the classify_intent
# function would call an LLM with a constrained set of labels; here we simulate
# it with simple keyword matching so the example runs without an API key.

class Router:
    """Classifies a request and dispatches it to the matching handler."""

    def __init__(self, route_table, fallback_handler, confidence_threshold=0.6):
        self.route_table = route_table
        self.fallback_handler = fallback_handler
        self.confidence_threshold = confidence_threshold

    def classify_intent(self, request_text):
        # Simulated classifier: in production this is an LLM call that
        # returns a label plus a confidence score.
        text = request_text.lower()
        if "refund" in text or "charge" in text:
            return "billing", 0.9
        if "error" in text or "bug" in text or "crash" in text:
            return "technical", 0.85
        return "unknown", 0.3

    def route(self, request_text):
        intent, confidence = self.classify_intent(request_text)
        if confidence < self.confidence_threshold or intent not in self.route_table:
            handler = self.fallback_handler
        else:
            handler = self.route_table[intent]
        return handler(request_text)


def billing_handler(request_text):
    return f"[Billing Specialist] Handling: {request_text}"


def technical_handler(request_text):
    return f"[Technical Specialist] Handling: {request_text}"


def fallback_handler(request_text):
    return f"[General Agent] Handling: {request_text}"


if __name__ == "__main__":
    router = Router(
        route_table={"billing": billing_handler, "technical": technical_handler},
        fallback_handler=fallback_handler
    )
    print(router.route("I was charged twice for my subscription"))
    print(router.route("The app crashes when I open settings"))
    print(router.route("What time zone are you in"))
    # Expected output:
    # [Billing Specialist] Handling: I was charged twice for my subscription
    # [Technical Specialist] Handling: The app crashes when I open settings
    # [General Agent] Handling: What time zone are you in
```

The expected output comments in the code match what the script prints when you run it.

### 7.2 Code explanation

- classify_intent stands in for an LLM call that would return a label and a confidence score
- route_table maps each recognized intent to the function that should handle it
- confidence_threshold controls how sure the router must be before trusting its own classification
- route falls back to the general handler whenever confidence is too low or the intent is not in the table
- Each handler function represents a focused specialist agent with its own narrow responsibility

### 7.3 Best coding practices

- Keep the router's classification prompt short and constrained to a fixed set of labels
- Always include a fallback handler never assume the router will classify everything correctly
- Log the intent and confidence for every request so misrouting is easy to spot later
- Version the route table separately from handler logic so new intents can be added without touching handlers
- Test the router with ambiguous and adversarial inputs not just clean examples

### 7.4 Embedding style routing and validated labels

Many production routers skip the LLM entirely. They compare the request with a few example sentences per intent and pick the closest intent. The example below uses TF-IDF from scikit-learn as a stand-in for a real embedding model so it runs offline. Confidence comes from two checks: the best score must be high enough and it must beat the second best intent by a margin. The last part shows the Pydantic model you would pass as the structured output schema for an LLM router. It rejects any label outside the allowed list.

```python
from typing import Literal
from pydantic import BaseModel, ValidationError
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


class RouteDecision(BaseModel):
    intent: Literal["billing", "technical", "general"]


EXAMPLES = {
    "billing": ["I was charged twice", "refund my payment", "my invoice amount is wrong", "cancel my subscription charge"],
    "technical": ["the app crashes on start", "login page shows an error", "upload is stuck", "bug when I open settings"],
}

texts = [text for intent in EXAMPLES for text in EXAMPLES[intent]]
labels = [intent for intent in EXAMPLES for _ in EXAMPLES[intent]]
vectorizer = TfidfVectorizer(stop_words="english").fit(texts)
example_vectors = vectorizer.transform(texts)


def similarity_route(request: str, min_score: float = 0.2, min_margin: float = 0.05) -> tuple[str, float]:
    scores = cosine_similarity(vectorizer.transform([request]), example_vectors)[0]
    best_per_intent = {intent: max(s for s, l in zip(scores, labels) if l == intent) for intent in EXAMPLES}
    ranked = sorted(best_per_intent.items(), key=lambda item: -item[1])
    (top_intent, top_score), (_, second_score) = ranked[0], ranked[1]
    if top_score < min_score or top_score - second_score < min_margin:
        return "general", round(float(top_score), 2)
    return top_intent, round(float(top_score), 2)


for request in ["Please refund the extra charge", "The app shows an error after update", "Do you have an office in Pune?"]:
    print(request, "->", similarity_route(request))

print(RouteDecision.model_validate_json('{"intent": "billing"}'))
try:
    RouteDecision.model_validate_json('{"intent": "delete_all_users"}')
except ValidationError:
    print("rejected an intent that is not in the allowed list")

```

Output:

```text
Please refund the extra charge -> ('billing', 0.5)
The app shows an error after update -> ('technical', 0.58)
Do you have an office in Pune? -> ('general', 0.0)
intent='billing'
rejected an intent that is not in the allowed list
```

With a real embedding model the same idea also matches requests that share meaning but not words such as money taken two times for I was charged twice.

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- LangChain's RunnableBranch and RunnableLambda in langchain_core for routing inside a chain. The older LLMRouterChain and MultiPromptChain are legacy classes that now live in langchain_classic
- LlamaIndex's RouterQueryEngine for routing queries across multiple data sources
- semantic-router an open source library from Aurelio AI that routes by embedding similarity without an LLM call
- RouteLLM an open source framework from LMSYS that routes each query to a cheaper or a stronger model to save cost

### 8.2 Frameworks

- LangGraph useful when routing decisions need to loop back or trigger multi-step workflows. Conditional edges are its built-in routing tool
- Instructor Pydantic AI or the native structured output features of the OpenAI and Anthropic SDKs for getting reliable intent labels from an LLM
- Semantic Kernel where function calling now does the job its older planners used to do

### 8.3 Tools

- Small fast models like distilled classifiers or lightweight LLMs for the router step itself
- Observability tools like LangSmith or Langfuse to track routing accuracy over time

### 8.4 When to use each

Use a plain keyword or embedding-based classifier when your intents are clearly distinguishable and speed matters most. Use an LLM-based router when intents are nuanced or overlap since an LLM can weigh context a simple classifier would miss. Add a workflow framework like LangGraph only once routing decisions start needing to trigger multi-step follow-up logic rather than a single handler call.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Each handler can be small focused and easier to prompt well
- Cheap or fast models can handle simple requests while expensive models handle hard ones
- New capabilities can be added by registering a new handler without touching existing ones
- Debugging is easier since you can inspect exactly which route a request took

### 9.2 Drawbacks

- Misclassification sends requests to the wrong handler producing a confidently wrong answer
- Adds an extra call and a small amount of latency before the real work even starts
- Overlapping intents can make the route table hard to maintain as the system grows

### 9.3 Trade-offs

A router trades a small amount of upfront latency and complexity for much better downstream answer quality and lower average cost. For systems with only one type of request a router adds nothing but overhead. For systems handling several distinct kinds of requests it usually pays for itself quickly.

### 9.4 Common mistakes

- Skipping the fallback handler and assuming the router will never be wrong
- Letting the route table grow without pruning intents that are no longer distinct
- Using an overly powerful slow model for the router step when a small model would do
- Not logging routing decisions making it hard to diagnose why a request got a bad answer

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically define a small stable set of intents keep the router prompt separate from handler prompts and monitor routing accuracy as a first-class metric alongside downstream answer quality.

### 10.2 Optimization techniques

- Cache the router's classification when the same request text recurs
- Use a smaller or distilled model for the router step to cut latency and cost
- Batch classification calls when processing requests in bulk rather than one at a time

### 10.3 Performance recommendations

- Keep the router's prompt short it only needs enough context to pick a label
- Set confidence thresholds based on measured accuracy not guesswork
- Periodically review misrouted requests and update the route table or prompt accordingly

---

## 11. Real Company Usage

### 11.1 Intercom

Intercom's Fin AI agent can follow different configured procedures depending on what the customer is asking about and hands the conversation to a human team when needed.

### 11.2 Zendesk

Zendesk's Intelligent Triage feature predicts the intent language and sentiment of each incoming ticket so triggers can route it to the right group or workflow before a human or AI agent picks it up.

### 11.3 Salesforce

Salesforce documents Einstein Case Classification which predicts fields such as case type and priority and Omni-Channel routing which uses those fields to send each case to the right queue.

### 11.4 OpenAI

When OpenAI launched GPT-5 in ChatGPT in 2025 it described a real-time router that decides for each message whether a fast model or a deeper reasoning model should answer. This is the router pattern used to balance cost speed and quality.

### 11.5 Anthropic

Anthropic's public guide Building Effective Agents lists routing as a core workflow. Its examples include sending different types of customer service queries to different prompts and tools and sending easy questions to a small model while hard ones go to a larger model.

### 11.6 Microsoft

Microsoft 365 Copilot uses an orchestrator that reads the descriptions of available plugins and agents and decides which one should handle a user's prompt.

### 11.7 Production architecture

Across these companies the pattern is consistent: an early lightweight classification step decides which specialized flow handles a request keeping each downstream flow narrow and well tuned for its specific task.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a router that sits in front of three handlers a coding question handler a general knowledge handler and a math handler. The router should classify each incoming question and dispatch it to the right handler falling back to the general handler when unsure.

### 12.2 Step-by-step implementation

1. Define the three intents and write a short prompt that asks an LLM to classify a question into one of them plus a confidence score
2. Build a route table mapping each intent to its handler function
3. Write each handler with a prompt tuned specifically for its domain
4. Add a fallback handler for low confidence classifications
5. Log every request with its assigned intent confidence and which handler responded
6. Test with ambiguous questions that could plausibly belong to more than one category

### 12.3 Production-ready approach

For production add caching on repeated classifications track routing accuracy against a labeled sample of real traffic alert when the fallback rate spikes unexpectedly and version your route table so you can roll back a bad routing change quickly.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Router confidently picking the wrong handler for edge-case phrasing it was never tested on
- Route table entries pointing to deprecated or renamed handler functions
- Confidence threshold set too low letting weak classifications through as if they were certain

### 13.2 Debugging techniques

- Replay misrouted requests through the classifier in isolation to see exactly where confidence dropped
- Compare router decisions against a labeled evaluation set on every prompt change
- Trace a single request end to end from classification through handler execution when investigating a bad answer

### 13.3 Monitoring

Track the distribution of intents over time the fallback rate and average confidence per intent. A sudden shift in these numbers usually means either user behavior changed or the classifier regressed after a prompt update.

### 13.4 Logging

Log the raw request the assigned intent the confidence score that handler ran and the final response for every routed request so any bad answer can be traced back to the routing decision that produced it.

### 13.5 Security

Treat the router's output as untrusted input to the next step validate that the returned intent is actually one of the allowed labels before looking it up in the route table to avoid a malformed or manipulated classification triggering unexpected code paths.

### 13.6 Cost optimization

Use the cheapest model that reliably classifies your intents for the router step since it runs on every single request and reserve larger models for the handlers that actually need deep reasoning.

---

## 14. Summary

### 14.1 Key takeaways

- The router pattern classifies each request and dispatches it to a focused specialized handler
- Narrow handlers with focused prompts consistently outperform one giant do-it-all prompt
- A confidence threshold and fallback handler protect against misclassification

### 14.2 Important points to remember

- Keep the router's classification prompt small and constrained
- Always log routing decisions so misrouted requests can be diagnosed
- Next up is the Evaluator-Optimizer Pattern that improves the quality of a single handler's output through iterative refinement

### 14.3 Quick revision

The router pattern solves the problem of one prompt trying to do too many jobs at once by adding a lightweight classification step that sends each request to the specialist best equipped to handle it. It is usually the first advanced pattern teams add once an agent needs to handle more than one type of task. Next we look at the Evaluator-Optimizer Pattern that focuses on improving the quality of a single handler's output through a cycle of generation and critique.

![This lesson was the Router Pattern the next lesson is the Evaluator-Optimizer Pattern](../images/router-pattern/1785915048854-281641991.png)

*Continue to the next lesson the Evaluator-Optimizer Pattern*

