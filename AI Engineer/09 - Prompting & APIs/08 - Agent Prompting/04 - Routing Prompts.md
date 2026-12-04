# Routing Prompts

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/routing-prompts

The previous lesson covered tool selection which is choosing the right tool within one agent. This lesson covers routing prompts. They apply a related idea at a higher level by sending an incoming request to the right specialised agent or handler in the first place.

![An incoming request of unknown type given a routing prompt that classifies it and directs it resulting in the request handled by the right specialized agent](../images/routing-prompts/1785884462374-229768966.png)

*This is exactly what routing prompts do: classifying an incoming request and directing it to the specialized agent best suited to handle it.*

---

## 1. Introduction

### 1.1 What is it?

A routing prompt asks a model to classify an incoming request into one of a fixed set of routes. Code then sends the request to the handler for that route. The router does not answer the user. Its only output is a route name and sometimes a confidence or a short reason.

A handler can be a specialised agent with its own system prompt and tools. It can also be a cheaper model or a fixed workflow or a human queue.

### 1.2 Why does it exist?

One general agent that handles billing and tech support and account security needs every tool and every policy in one giant prompt. That prompt gets long and expensive. Instructions for one area start to interfere with another. Routing splits the problem so each handler gets a short focused prompt and only the tools it needs.

### 1.3 Why should you learn it?

Routing is one of the simplest and most common agent patterns. It also improves cost and safety. Easy questions can go to a small cheap model and risky ones such as account takeover can go to a stricter handler or a human.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital's front desk directs a patient to the right specialist based on their symptoms rather than having every patient see the same generalist. Routing prompts direct a request to the right specialized agent the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech app's single support agent had 14 tools and a 3,000 word system prompt covering payments and KYC and app bugs. It sometimes offered refund steps to users reporting a hacked account. The team added a router that sends each message to billing or technical or account security or general handlers. The security handler has no refund tool and escalates to a human. Each handler's prompt shrank to a few hundred words.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Role definition in Module 5 scopes what one assistant does. Routing applies that scoping across a whole system so each specialised agent can keep a tight role.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Routing | Classifying a request and directing it to the appropriate handler |
| Router | The model call or code that makes the routing decision |
| Route category | A distinct type of request that maps to a specific specialised handler |
| Fallback route | A default handler for requests that do not clearly match any specific category |
| Rule override | A code rule that forces a route for certain inputs before the model is asked |
| Handoff | Passing the conversation from one agent to another as in the OpenAI Agents SDK |

### 3.2 Fundamental principles

A one size fits all agent uses the same handler for every request type. Routing sends each request type to a specialised handler. A good router is narrow. It sees a short list of routes with clear descriptions and returns a value from a fixed set that code can check.

![A one-size-fits-all agent using the same handler for every request type compared with routing sending each request type to a specialized handler](../images/routing-prompts/1785884464329-509537629.png)

*This comparison shows exactly why routing produces better results than expecting one general-purpose agent to handle every kind of request equally well.*

### 3.3 Important components

- Clear route categories each with a one line description of what belongs there.
- A classification prompt that returns only a route name in a fixed format.
- Validation in code that rejects any route name not in the list.
- A fallback route for unclear or invalid results.
- Rule overrides for high risk cases that must never be misrouted.
- A labelled test set to measure routing accuracy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Classify the incoming request type.
> - Match it against known routing categories.
> - Direct it to the matching specialized agent or handler.
> - The request is handled by the agent best suited for it.

### 4.2 Internal processing

Routing is a classification task done by generation. The router model reads the route descriptions and the message and generates a route name. Because it only produces a few tokens it is fast. A small cheap model often routes well enough while larger models do the actual work in the handlers.

Some systems ask the router for a confidence score. Treat it with care because a model's self reported confidence is often poorly calibrated. Use it as one signal and back it with rule overrides and a measured accuracy on your own test set.

![Classifying the incoming request type matching it against known routing categories directing it to the matching specialized agent request handled by the best suited agent](../images/routing-prompts/1785884466040-880356473.png)

*This flow is exactly the practical process behind routing connecting an incoming request to the specialized agent that can handle it best.*

### 4.3 Data flow

Data flows from the user message into rule checks first. If no rule fires the message goes to the router prompt. The router's JSON reply is validated. Then the message and any conversation context go to the chosen handler and the handler's answer goes back to the user. Log the route with every request.

Routing helps most when a system has several specialised agents and requests fall into clearly distinct categories and each agent should stay focused and simple.

![Where routing prompts help most including systems with several specialized agents requests falling into clearly distinct categories and keeping each agent focused and simple](../images/routing-prompts/1785884467848-610424041.png)

*Recognizing these situations is exactly what tells you when a routing layer is worth adding to a multi-agent system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A system with multiple specialized agents uses a router to classify each incoming request. The request gets directed to the matching specialized agent that handles it with focused expertise.

![A system with multiple specialized agents router classifying each incoming request request directed to the matching specialized agent agent handling it with focused expertise](../images/routing-prompts/1785884469446-329270621.png)

*This end-to-end view is exactly how routing prompts fit into a real multi-agent system connecting requests to the right specialized handler.*

### 5.2 Component interaction

- The next lesson covers memory prompts which manage what an agent remembers across a task.
- This connects directly to role definition in Module 5 since each specialised agent needs a clearly scoped role for routing to work well.
- It also connects to multi-agent prompting in Module 3 since routing is one simple way to organise several agents.
- Tool selection from the previous lesson happens inside each handler after routing.

### 5.3 Scalability considerations

Routing scales well to systems with many specialized agents since adding a new category typically just means adding a new route rather than complicating a single monolithic agent.

### 5.4 Where it fits in production

Production multi-agent systems commonly use a routing layer as the entry point directing every request to the right specialized agent before any real work begins.

---

## 6. Examples

### 6.1 Beginner example

Route a customer message to billing or technical or general based on its topic.

```python
ROUTES = {
    "billing": "payments, refunds, invoices, double charges",
    "technical": "app crashes, login errors, bugs, slow loading",
    "general": "anything else",
}

route_lines = "\n".join(f"- {name}: {desc}" for name, desc in ROUTES.items())
prompt = (
    f"Pick the route for the customer message.\nRoutes:\n{route_lines}\n\n"
    "Message: The app crashes every time I open my cart.\n"
    "Reply with the route name only."
)
print(prompt)
```

```text
Pick the route for the customer message.
Routes:
- billing: payments, refunds, invoices, double charges
- technical: app crashes, login errors, bugs, slow loading
- general: anything else

Message: The app crashes every time I open my cart.
Reply with the route name only.
```

The expected reply is just "technical". The short fixed reply makes it easy for code to use.

### 6.2 Intermediate example

Measure a router before trusting it. This harness runs a simple keyword router on a small labelled set and counts which routes get confused. Swap keyword_router for your model call and the harness stays the same.

```python
from collections import Counter


def keyword_router(message):
    text = message.lower()
    if any(w in text for w in ["charged", "refund", "invoice", "payment"]):
        return "billing"
    if any(w in text for w in ["crash", "error", "bug", "login"]):
        return "technical"
    return "general"


test_set = [
    ("I was charged twice for one order", "billing"),
    ("App crashes on the payment screen", "technical"),
    ("Login error after the update", "technical"),
    ("Where can I get my GST invoice?", "billing"),
    ("Do you deliver to Nagpur?", "general"),
    ("Refund not received and the app shows an error", "billing"),
]

mistakes = Counter()
correct = 0
for message, expected in test_set:
    got = keyword_router(message)
    if got == expected:
        correct += 1
    else:
        mistakes[(expected, got)] += 1

print(f"accuracy: {correct}/{len(test_set)}")
print("confusions:", dict(mistakes))
```

```text
accuracy: 5/6
confusions: {('technical', 'billing'): 1}
```

"App crashes on the payment screen" contains the word payment so the keyword router sends it to billing. A crash is a technical issue. This is exactly the kind of overlap that model based routing with clear descriptions handles better.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform routes messages among billing and technical and account security agents with a general agent as the fallback. Any message containing words like hacked or fraud skips the model and goes straight to account security. Weekly review of logged routes finds new confusions and updates the route descriptions.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a router with route descriptions and a rule override for security. The model must reply with JSON that is validated with Pydantic and there is a fallback for low confidence or invalid replies. The model replies are passed in as strings so the file runs without an API key.

```python
from typing import Literal
from pydantic import BaseModel, ValidationError

ROUTES = {
    "billing": "Payments, refunds, invoices, double charges, EMI questions.",
    "technical": "App crashes, login problems, bugs, slow pages, OTP not arriving.",
    "account_security": "Hacked account, unknown login alerts, password or phone number changed without consent.",
    "general": "Anything that does not clearly fit the routes above.",
}

SECURITY_WORDS = ("hacked", "someone logged in", "unauthorised", "unauthorized", "fraud")


class RouteDecision(BaseModel):
    route: Literal["billing", "technical", "account_security", "general"]
    confidence: float


def build_routing_prompt(message):
    lines = "\n".join(f"- {name}: {desc}" for name, desc in ROUTES.items())
    return (
        "You are a router. You never answer the customer. You only choose a route.\n"
        f"Routes:\n{lines}\n\n"
        "If the message fits two routes, pick the one about the more urgent risk.\n"
        'Reply only with JSON: {"route": "<name>", "confidence": <0 to 1>}\n\n'
        f"Message: {message}"
    )


def route(message, model_reply, min_confidence=0.6):
    if any(word in message.lower() for word in SECURITY_WORDS):
        return "account_security", "rule"
    try:
        decision = RouteDecision.model_validate_json(model_reply)
    except ValidationError:
        return "general", "invalid reply"
    if decision.confidence < min_confidence:
        return "general", f"low confidence {decision.confidence}"
    return decision.route, "model"


if __name__ == "__main__":
    print(build_routing_prompt("Why was I charged twice this month?"))
    print()
    cases = [
        ("Why was I charged twice this month?", '{"route": "billing", "confidence": 0.95}'),
        ("My account was hacked and an order was placed", '{"route": "billing", "confidence": 0.7}'),
        ("Hmm not sure, the thing is weird", '{"route": "technical", "confidence": 0.35}'),
        ("OTP never comes", '{"route": "otp_team", "confidence": 0.9}'),
    ]
    for message, reply in cases:
        print(f"{message!r} -> {route(message, reply)}")
```

Running it prints:

```text
You are a router. You never answer the customer. You only choose a route.
Routes:
- billing: Payments, refunds, invoices, double charges, EMI questions.
- technical: App crashes, login problems, bugs, slow pages, OTP not arriving.
- account_security: Hacked account, unknown login alerts, password or phone number changed without consent.
- general: Anything that does not clearly fit the routes above.

If the message fits two routes, pick the one about the more urgent risk.
Reply only with JSON: {"route": "<name>", "confidence": <0 to 1>}

Message: Why was I charged twice this month?

'Why was I charged twice this month?' -> ('billing', 'model')
'My account was hacked and an order was placed' -> ('account_security', 'rule')
'Hmm not sure, the thing is weird' -> ('general', 'low confidence 0.35')
'OTP never comes' -> ('general', 'invalid reply')
```

### 7.2 Code explanation

- ROUTES gives each route a description. The router prompt lists them so the model knows what belongs where.
- RouteDecision uses Literal so only the four known route names are accepted.
- route checks SECURITY_WORDS first. The hacked account message goes to account_security even though the model said billing.
- A confidence below 0.6 falls back to general. An invalid route such as otp_team also falls back to general instead of crashing.
- The second value in each result says why the route was chosen. Log it so you can see how often rules and fallbacks fire.

### 7.3 Best coding practices

- Always include a fallback category so ambiguous requests do not land in an ill-fitting specialised route.
- Validate the route name in code and never call a handler from an unchecked string.
- Put must not miss cases such as security in code rules as well as in the prompt.
- Test routing accuracy against a realistic mix of requests including deliberately ambiguous ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph conditional edges send state to different nodes based on a routing function. That makes a router node plus handler nodes easy to build.
- The OpenAI Agents SDK supports handoffs where a triage agent passes the conversation to a specialist agent.
- Semantic Router is an open source library that routes by embedding similarity to example utterances with no LLM call.

### 8.2 Frameworks

CrewAI and Microsoft AutoGen support manager or selector patterns where one agent decides which agent speaks or acts next. That is routing inside a multi-agent conversation.

### 8.3 Tools

A golden dataset of labelled messages with their correct route lets you measure routing accuracy and confusions every time you change the prompt or the model.

### 8.4 When to use each

Use routing prompts whenever a system has multiple specialized agents handling distinct identifiable categories of requests.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Routing lets each specialized agent stay focused and simple improving quality within its own domain.
- It scales cleanly since adding a new specialized agent typically just means adding a new route.

### 9.2 Drawbacks

- A routing error sends a request to the wrong specialized agent that may handle it poorly.
- Genuinely ambiguous requests can be hard to classify reliably even with a fallback route.

### 9.3 Trade-offs

Routing trades some added system complexity for meaningfully better quality within each specialized agent's focused domain.

### 9.4 Common mistakes

- Not including a fallback route forcing every request into a specific category even when none genuinely fit.
- Defining route categories with unclear boundaries causing frequent misclassification.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines clear distinct route categories with a fallback testing classification accuracy against realistic and ambiguous cases.

### 10.2 Optimization techniques

Track routing accuracy over time refining category definitions based on real misclassification patterns.

### 10.3 Performance recommendations

Keep the number of route categories manageable since too many overlapping categories can hurt classification accuracy.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's "Building effective agents" article lists routing as a core workflow pattern. It gives examples such as sending different customer query types to different processes and sending easy questions to smaller models.

### 11.2 OpenAI

The OpenAI Agents SDK documents handoffs with a triage agent that routes a conversation to specialist agents such as a billing agent or a refund agent.

### 11.3 Amazon

Amazon Bedrock multi-agent collaboration offers a supervisor with routing mode. In it the supervisor sends simple requests directly to the right collaborator agent.

### 11.4 LMSYS

RouteLLM from the LMSYS team is an open source framework that routes each query to either a strong or a cheaper model to cut cost while keeping quality.

### 11.5 LangChain

LangGraph documentation and tutorials show routers built with conditional edges for multi-agent and RAG systems.

### 11.6 Production architecture

A typical production multi-agent architecture has rule checks and then a small model router at the entry point. Route names are validated and a fallback handler is defined. Routing decisions are logged for weekly accuracy review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small routing system that classifies requests into several categories and directs each to the appropriate specialized handler including a fallback route.

### 12.2 Step-by-step implementation

1. Define several distinct route categories with clear descriptions.
2. Build a routing prompt including a fallback category.
3. Test with several requests including a clearly ambiguous one.
4. Confirm each request routes to the appropriate handler.

### 12.3 Production-ready approach

A production-ready approach defines clear route categories with a fallback tests classification accuracy extensively and tracks routing errors over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a request that should have gone to the fallback route being forced into a poorly matching category. Another is code that trusts the raw model string. A reply like "Billing." with a capital letter and a full stop then fails a dictionary lookup and crashes the request.

### 13.2 Debugging techniques

When routing errors occur review whether the route category boundaries are clear enough or whether the fallback route needs to be triggered more readily.

### 13.3 Monitoring

Monitor routing accuracy over time tracking which categories get confused with each other most often.

### 13.4 Logging

Log both the classified category and the actual routing decision for every request supporting review and refinement of the routing logic.

### 13.5 Security

Ensure sensitive requests like account security issues are reliably routed to appropriately privileged handlers not accidentally sent to a general-purpose agent.

### 13.6 Cost optimization

Correct routing avoids the wasted cost of a specialized agent poorly handling a request or a general agent inefficiently handling something a specialist would resolve faster.

---

## 14. Summary

### 14.1 Key takeaways

- Routing prompts classify an incoming request and direct it to the right specialized agent.
- They let each agent stay focused and simple improving quality within its own domain.
- A clear fallback route handles genuinely ambiguous requests gracefully.

### 14.2 Important points to remember

- Define clear distinct route categories with a fallback.
- Track routing accuracy and refine categories based on real misclassification patterns.
- The next lesson covers memory prompts managing what an agent remembers across a task.

### 14.3 Quick revision

Routing prompts classify an incoming request and direct it to the right specialized agent letting each agent stay focused within its own domain. The next lesson covers memory prompts managing what an agent remembers across a task.

