# Conditional Routing

*AI Engineer › Orchestration Frameworks › Workflow Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/conditional-routing

The previous lesson covered parallel workflow running every independent branch at the same time. This lesson covers conditional routing a pattern that examines the input and sends it down exactly one branch instead of running everything.

![An incoming request checked against a condition and routed to exactly one of three possible handling paths each ending in a result](../images/conditional-routing/1785915298881-143028029.png)

*This is conditional routing in one picture: a single check decides which one path the request actually travels.*

---

## 1. Introduction

### 1.1 What is it?

Conditional routing is a pattern where a workflow examines the input against one or more conditions and sends it down exactly one matching branch instead of running every branch or a fixed sequence of steps. The decision can come from plain rules such as keywords or amounts from a small trained classifier or from an LLM that reads the input and returns a category. A very common LLM use is model routing: easy questions go to a small cheap model and hard ones go to a larger model.

### 1.2 Why does it exist?

Conditional routing exists because not every input needs the same handling. A support ticket about a security issue needs a different path than a question about billing and running both paths for every ticket would be wasteful and wrong.

### 1.3 Why should you learn it?

Conditional routing is how a workflow makes decisions. Every real agent system eventually needs to branch based on what it sees and this pattern is the standard reliable way to do that branching.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital triage nurse looks at each incoming patient and sends them to the right department. A broken arm goes to orthopedics chest pain goes to cardiology. The nurse does not send every patient to every department only to the one that actually matches their condition.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support system receives tickets about billing questions technical bugs and account security. Handling all three with one generic process produces worse answers than routing each ticket to a specialized handler built for that exact category.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without conditional routing a system would either run every possible handler on every input wasting time and cost or use one generic handler for everything producing worse results for cases that need specialized handling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Condition | A check evaluated against the input such as a category a keyword or a classifier score. |
| Route | One possible branch the workflow can send the input down. |
| Router | The component that evaluates conditions and selects which route to take. |
| LLM router | A model call that reads the input and returns one label from a fixed list usually as structured output. |
| Confidence threshold | A minimum score below which the router does not trust its own choice and sends the input to a fallback or a human. |
| Fallback route | The default branch for inputs that match no condition or a low confidence decision. |

### 3.2 Fundamental principles

Conditional routing evaluates a condition once and runs exactly the one branch that matches leaving every other branch untouched. This is different from a parallel workflow that runs every branch regardless of what the input actually needs.

![A condition matching one branch and running only that branch compared to every branch running regardless of the condition](../images/conditional-routing/1785915300928-766593765.png)

*This is the core difference from parallel workflow: routing runs only the one branch that matches not all of them.*

### 3.3 Important components

- A router evaluating the input against defined conditions.
- A set of conditions rules or classifier outputs that determine which route applies.
- Multiple branches each built to handle one specific case well.
- A default or fallback branch catching any input that does not match a defined condition.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive the input the workflow needs to route.
> - Evaluate it against the first defined condition.
> - If it matches send the input down that condition's branch and run it.
> - If it does not match check the next condition continuing down the list.
> - If nothing matches send the input to a default or fallback branch.

### 4.2 Internal processing

Internally a router is often just a chain of checks evaluated in order or a classifier that outputs a category label. With an LLM router the label is returned as structured output limited to a fixed set of values so the code can never receive a category it has no handler for. Either way only the winning condition's branch actually executes.

![An incoming request checked against an urgency condition then a refund condition routing to the matching handler and skipping the others](../images/conditional-routing/1785915302708-665548240.png)

*Checking conditions one at a time until one matches is exactly how most conditional routers make their decision.*

### 4.3 Data flow

Data moves through three stages in conditional routing: the condition gets evaluated against the input a single route gets selected based on that evaluation and only that one branch actually executes.

![Condition evaluation leading to route selection that leads to branch execution](../images/conditional-routing/1785915304504-762137613.png)

*These three stages evaluation selection and execution are what let a router run one branch instead of every branch.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full agent system an orchestrator hands a request to a conditional router that decides between an automated branch for simple cases and an escalation path for sensitive cases a path that connects directly into the human in the loop pattern the next lesson covers.

![A user request going through an orchestrator and a conditional router that splits between an automated branch and an escalation toward human review](../images/conditional-routing/1785915306107-659483881.png)

*This end-to-end shape shows how routing decisions connect an automated branch to the human escalation path covered in the next lesson.*

### 5.2 Component interaction

- The next lesson covers human in the loop often the exact branch a conditional router escalates sensitive cases toward.
- This pattern builds on parallel workflow from the previous lesson replacing running every branch with running only the one that matches.
- The state machine workflow covered later in this module generalizes conditional routing into a full set of states with routed transitions between them.

### 5.3 Scalability considerations

Conditional routing scales well since only one branch runs per input keeping resource usage proportional to actual traffic rather than to the number of branches defined.

### 5.4 Where it fits in production

Conditional routing fits production systems handling varied input types such as support ticket triage content moderation escalation and any agent that needs to specialize its handling by category.

---

## 6. Examples

### 6.1 Beginner example

Routing an incoming message to a formal or casual response template based on a simple keyword check.

In LangGraph a router is a plain function passed to add_conditional_edges. It returns the name of the next node and only that node runs. This example uses keyword rules so it runs without any API key.

```python
from typing import TypedDict

from langgraph.graph import END, START, StateGraph


class TicketState(TypedDict, total=False):
    text: str
    reply: str


def triage(state: TicketState) -> str:
    text = state["text"].lower()
    if "refund" in text or "charged" in text:
        return "billing"
    if "error" in text or "crash" in text:
        return "technical"
    return "general"


def billing(state: TicketState) -> dict:
    return {"reply": "Billing: refund request logged"}


def technical(state: TicketState) -> dict:
    return {"reply": "Technical: please share the error screenshot"}


def general(state: TicketState) -> dict:
    return {"reply": "General: an agent will reply soon"}


builder = StateGraph(TicketState)
builder.add_node("billing", billing)
builder.add_node("technical", technical)
builder.add_node("general", general)
builder.add_conditional_edges(START, triage, ["billing", "technical", "general"])
for name in ["billing", "technical", "general"]:
    builder.add_edge(name, END)
graph = builder.compile()

for text in ["I was charged twice", "App shows error 500", "Do you have a Hindi app?"]:
    print(graph.invoke({"text": text})["reply"])

```

Running it prints Billing: refund request logged then Technical: please share the error screenshot then General: an agent will reply soon. Each ticket visited exactly one handler node.

### 6.2 Intermediate example

A support ticket router that classifies a ticket as billing technical or account related and sends it to a specialized handler for that category.

Keyword rules break as soon as customers phrase things differently. An LLM router reads the meaning instead. The Literal type limits the category to four allowed values and the confidence field lets the code send unsure cases to a person. You need an OPENAI_API_KEY to run it.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()


class Route(BaseModel):
    category: Literal["billing", "technical", "account_security", "other"]
    confidence: float
    reason: str


def classify(ticket: str) -> Route:
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=(
            "Classify the support ticket into one category. "
            "Use account_security for login, OTP, hacking or locked accounts. "
            "Give a confidence between 0 and 1."
        ),
        input=ticket,
        text_format=Route,
    )
    return response.output_parsed


HANDLERS = {
    "billing": lambda t: f"Billing team will check the charge: {t}",
    "technical": lambda t: f"Tech support bot is debugging: {t}",
    "account_security": lambda t: f"Security desk locked the session: {t}",
    "other": lambda t: f"General queue: {t}",
}


def route(ticket: str) -> str:
    decision = classify(ticket)
    if decision.confidence < 0.6:
        return f"Low confidence ({decision.confidence:.2f}) so sent to a human: {ticket}"
    return HANDLERS[decision.category](ticket)


if __name__ == "__main__":
    print(route("I got an OTP I never asked for and now I cannot log in"))

```

For the sample ticket a good model returns account_security with high confidence because it mentions an unexpected OTP and a failed login even though the words locked and hacked never appear. Self reported confidence from an LLM is only a rough signal so check it against labelled tickets before relying on the 0.6 threshold.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection system routes a transaction to an automated approval path a manual review path or an automatic decline path based on a risk score each path built to handle its specific level of risk correctly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a conditional router.

```python
# A minimal conditional router: it checks conditions in order and
# runs only the branch that matches, falling back to a default handler.

def handle_urgent(ticket):
    return f"[URGENT] Escalated immediately: {ticket['text']}"

def handle_refund(ticket):
    return f"[REFUND] Routed to billing team: {ticket['text']}"

def handle_general(ticket):
    return f"[GENERAL] Routed to general support: {ticket['text']}"

def route_ticket(ticket):
    """Evaluate conditions in order and run the first matching handler."""
    text_lower = ticket["text"].lower()
    if "urgent" in text_lower or "immediately" in text_lower:
        return handle_urgent(ticket)
    elif "refund" in text_lower or "charge" in text_lower:
        return handle_refund(ticket)
    else:
        return handle_general(ticket)


if __name__ == "__main__":
    tickets = [
        {"text": "This is urgent, my account is locked"},
        {"text": "I was charged twice, please refund"},
        {"text": "How do I change my display name"},
    ]
    for ticket in tickets:
        print(route_ticket(ticket))
```

Running it prints one line per ticket: the first goes to [URGENT] the second to [REFUND] and the third falls through to [GENERAL]. Notice that a ticket saying urgent refund please would go to URGENT because that condition is checked first. Condition order is part of the routing logic.

### 7.2 Code explanation

- route_ticket checks conditions in a fixed order and stops at the first one that matches.
- Each handler function only runs when its own condition matches keeping the other branches untouched.
- The final else branch acts as the fallback for any ticket that matches none of the specific conditions.

### 7.3 Best coding practices

- Always include a default or fallback branch so an unmatched input still gets handled instead of silently dropped.
- Order conditions from most specific to least specific avoiding a broad early condition that accidentally swallows narrower cases.
- Keep the routing logic itself simple and testable separate from the logic inside each branch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph providing conditional edges through add_conditional_edges that route execution between graph nodes based on a function's output.
- LangChain's RunnableBranch or a RunnableLambda that returns a different runnable for each case. The older LLMRouterChain and MultiPromptChain are legacy and now live in langchain_classic.
- Pydantic with structured outputs from the OpenAI or Anthropic SDKs to force an LLM router to return one valid label.
- Standard classifier libraries such as scikit-learn or a small fine-tuned transformer when routing decisions are based on a trained model rather than fixed rules.

### 8.2 Frameworks

CrewAI's hierarchical process lets a manager agent decide which worker agent gets each task. The OpenAI Agents SDK uses handoffs where a triage agent passes the conversation to the specialist agent that fits. Both are routing with an LLM making the decision.

### 8.3 Tools

Rule engines and lightweight classifier services help centralize routing logic outside of individual application code.

### 8.4 When to use each

Use conditional routing whenever different inputs genuinely need different handling. If every input needs the same handling a router only adds unnecessary complexity.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs only the branch an input actually needs avoiding the wasted work of running every branch.
- Lets each branch specialize producing better results than one generic handler for every case.
- Makes the system's decision logic explicit and easy to review as a set of conditions.

### 9.2 Drawbacks

- A poorly written condition can misroute input to the wrong branch producing a subtly wrong result.
- Adding many conditions over time can turn a simple router into a hard to maintain tangle of rules.
- A missing fallback branch leaves unmatched input with nowhere defined to go.

### 9.3 Trade-offs

Conditional routing trades the simplicity of one path for the flexibility of many a good trade whenever inputs genuinely vary enough to need different handling.

### 9.4 Common mistakes

- Writing overlapping conditions where more than one could match creating unpredictable routing behavior.
- Forgetting a default branch leaving some inputs unhandled.
- Putting business logic inside the router itself instead of inside the branches it routes to.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice keeps routing conditions simple explicit and covered by a default branch with the actual handling logic kept inside each branch not the router.

### 10.2 Optimization techniques

Order conditions so the most common cases are checked first reducing the average number of checks a typical input has to pass through.

### 10.3 Performance recommendations

Keep condition checks themselves lightweight. A slow classifier used purely for routing can add latency before any real work has even started.

---

## 11. Real Company Usage

### 11.1 Stripe

Stripe Radar gives every payment a fraud risk score. Merchants can write Radar rules that allow block or send a payment to manual review based on that score and other attributes so one payment follows exactly one path.

### 11.2 OpenAI

When OpenAI launched GPT-5 in ChatGPT it described a real-time router that decides per message whether a fast model or a deeper reasoning model should answer. This is model routing at very large scale.

### 11.3 Zendesk

Zendesk triggers and omnichannel routing send incoming support tickets to different groups and agents based on conditions such as channel priority tags and required skills.

### 11.4 Twilio

Twilio Studio flows use a Split Based On widget that sends an incoming message or call down a different path depending on what the caller said or pressed.

### 11.5 Anthropic

Anthropic's Building Effective Agents guide lists routing as a core workflow. Its examples are sending different types of customer service queries to different prompts and tools and sending easy common questions to a smaller model like Claude Haiku while harder ones go to a more capable model.

### 11.6 Intercom

Intercom's Fin AI agent answers customer questions itself and hands the conversation to a human support team when it cannot resolve the issue or the customer asks for a person.

### 11.7 Production architecture

A typical production conditional router sits early in the pipeline evaluates a small set of clear conditions against the input and sends it to one of several specialized branches with a defined fallback for anything unmatched.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support ticket router that classifies incoming tickets and sends each one to the correct specialized handler.

### 12.2 Step-by-step implementation

1. Define three or more ticket categories the router needs to recognize.
2. Write a condition check for each category based on keywords or a simple classifier.
3. Write a specialized handler function for each category.
4. Chain the conditions and handlers together with a default fallback for unmatched tickets.
5. Test the router against a mixed batch of sample tickets and confirm each lands in the right branch.

### 12.3 Production-ready approach

A production-ready version replaces brittle keyword checks with a trained classifier where needed logs every routing decision and monitors how often tickets fall through to the default branch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is overlapping conditions where two branches could both match and the routing result depends on which condition happens to be checked first.

### 13.2 Debugging techniques

Log which condition matched and why for every routed input making it easy to trace a misrouted case back to the exact rule responsible.

### 13.3 Monitoring

Monitor how often each branch gets used and how often input falls through to the default branch since a growing default rate usually signals a missing condition.

### 13.4 Logging

Log the input the matched condition and the selected branch together as one structured record for every routing decision.

### 13.5 Security

Validate that routing decisions cannot be manipulated by crafted input designed to dodge a stricter branch such as a moderation or fraud review path.

### 13.6 Cost optimization

Route expensive branches such as a call to a large model only to the inputs that genuinely need them keeping simple cases on a cheaper path.

---

## 14. Summary

### 14.1 Key takeaways

- Conditional routing evaluates the input and sends it down exactly one matching branch.
- It lets each branch specialize instead of forcing one generic handler to cover every case.
- A clear default branch and non-overlapping conditions keep routing predictable.

### 14.2 Important points to remember

- Order conditions from most specific to least specific.
- Always define a fallback branch for unmatched input.
- The next lesson covers human in the loop a common destination for a router's escalation branch.

### 14.3 Quick revision

Conditional routing checks an input against defined conditions and sends it down the one branch that matches letting each branch specialize instead of forcing every input through the same generic path. The next lesson covers human in the loop showing how a workflow can route a case to a person instead of an automated branch.

![This lesson Conditional Routing leading into the next lesson Human in the Loop](../images/conditional-routing/1785915308115-491683970.png)

*With routing decisions now sending input down the right branch the next lesson looks at routing a case to a human reviewer instead.*

