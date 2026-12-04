# Tool Chaining

*AI Engineer › Orchestration Frameworks › Tool Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/tool-chaining

The previous lesson covered multi-tool orchestration which coordinates several independent tools for one request. This lesson covers tool chaining. Here the output of one tool call becomes the input to the next and together they form a multi-step pipeline.

![A user request flowing through a search tool into a result that result flowing into an extract tool and that result flowing into a summarize tool producing the final response](../images/tool-chaining/1785915334311-848413431.png)

*This is exactly what tool chaining does: each tool's output feeds directly into the next tool's input.*

---

## 1. Introduction

### 1.1 What is it?

Tool chaining is the pattern where the result of one tool call becomes an input to the next tool call. The calls form a sequential pipeline. Chains come in two styles. In a fixed chain your code decides the order of steps ahead of time. In a model driven chain the model sees the result of one tool call and then asks for the next tool using a value from that result. An example is reading a customer id and then requesting that customer's orders. Both styles share the same rule. A step cannot start until the step before it has produced valid output.

### 1.2 Why does it exist?

It exists because some tasks cannot be done in one call. Finding information then extracting a specific detail from it then summarizing that detail are naturally sequential steps.

### 1.3 Why should you learn it?

This extends multi-tool orchestration from the previous lesson. That lesson handled independent calls that can run in parallel. This one handles calls that depend on one another and must run in order.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Looking up a recipe then checking which ingredients are already in the fridge then writing a shopping list for what is missing is a chain: each step depends on the one before it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research assistant tried to answer complex questions with a single tool call and kept falling short. Chaining a search tool into an extraction tool into a summarization tool let it handle genuinely multi-step questions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-tool orchestration in the previous lesson coordinates independent tools. Tool chaining is needed once one tool's output is required before the next tool can even run.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chain | A sequence of tool calls where each depends on the previous one's output |
| Pipeline step | One tool call within a chain |
| Intermediate result | The output of one step passed as input to the next |
| Fixed chain | A chain whose order of steps is written in code ahead of time |
| Model driven chain | A chain where the model picks the next tool after reading the previous result |
| Early exit | Stopping the chain with a clear message as soon as a step returns unusable output |

### 3.2 Fundamental principles

Independent multi-tool calls can run in any order or in parallel. Tool chaining is different: each step genuinely needs the previous step's output before it can run at all.

![Independent multi-tool calls to tool A and tool B merged directly compared with tool chaining where tool A output feeds tool B which feeds tool C to produce the final result](../images/tool-chaining/1785915336316-810585010.png)

*This comparison shows exactly what sets chaining apart: real dependency between steps not just several tools used together.*

### 3.3 Important components

- An ordered sequence of tool calls each depending on the one before it.
- The intermediate result passed from one step to the next.
- A final step that produces the answer from the last intermediate result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Call the first tool in the chain.
> - Pass its output as input to the next tool.
> - Repeat until the chain reaches its last step.
> - Compose the final answer from the last tool's output.

### 4.2 Internal processing

The agent calls tool A and checks output A. If it is valid it calls tool B with output A as input and checks output B. Then it calls tool C with output B and composes the answer from output C. If any check fails the chain stops at that step and reports which step failed and why. It does not pass bad data forward.

![Start of multi-step request calling tool A producing output A calling tool B with output A producing output B calling tool C with output B composing the final answer](../images/tool-chaining/1785915338465-854469871.png)

*This is the practical sequence a chain follows each step feeding directly into the next.*

### 4.3 Data flow

Three things define a chain: dependency where each step needs the previous step's output; ordering where steps must run in the right sequence; and traceability where every intermediate result stays inspectable.

![Dependency where each step needs the previous step's output ordering where steps must run in the right sequence traceability where every intermediate result is inspectable](../images/tool-chaining/1785915340346-92744590.png)

*These three properties are what separate a real chain from a loose set of tool calls.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The agent core runs a search tool feeds its output into an extract tool feeds that output into a summarize tool and uses the final output to respond to the user.

![User request reaching the agent core running a search tool an extract tool and a summarize tool in sequence connecting to the multi-tool orchestration lesson and responding to the user](../images/tool-chaining/1785915342239-757441765.png)

*This end-to-end view shows a chain of three tools sitting inside the same agent core covered in earlier lessons.*

### 5.2 Component interaction

- The next lesson covers tool fallback handling what happens when a step in a chain fails.
- This builds on multi-tool orchestration covered earlier in this module.
- It also connects to multi-step retrieval covered in the RAG + Agent Patterns module that chains retrieval steps the same way.

### 5.3 Scalability considerations

Chains grow slower as more steps are added since each step must wait for the one before it. Keep chains as short as the task genuinely requires.

### 5.4 Where it fits in production

Production agents use chaining for genuinely multi-step tasks such as research data extraction or any workflow with a natural sequence of steps.

---

## 6. Examples

### 6.1 Beginner example

A chain that looks up a stock symbol then uses that symbol to fetch its current price.

### 6.2 Intermediate example

A chain built with LangChain's pipe operator. Each RunnableLambda is one step and the | operator feeds each step's output into the next. It runs offline because the steps are plain functions.

```python
from langchain_core.runnables import RunnableLambda

find_customer = RunnableLambda(lambda email: {"riya@example.com": "C42"}[email])
latest_order = RunnableLambda(lambda customer_id: {"C42": "A7"}[customer_id])
order_status = RunnableLambda(lambda order_id: f"Order {order_id} is out for delivery")

chain = find_customer | latest_order | order_status
print(chain.invoke("riya@example.com"))
```

Running it prints:

```text
Order A7 is out for delivery
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research assistant chains a case search tool into a clause extraction tool into a summarization tool turning a broad question into a focused well-sourced answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fixed chain that answers "where is my order" from an email address. It takes three dependent tool calls. Each step validates its result and the chain exits early with a clear message when a step cannot continue. A trace records every intermediate result.

```python
CUSTOMERS = {"riya@example.com": "C42"}
ORDERS = {"C42": [{"order_id": "A7", "tracking_id": "TRK9"}]}
SHIPMENTS = {"TRK9": {"status": "Out for delivery", "city": "Pune"}}


class ChainError(Exception):
    pass


def find_customer(email):
    customer_id = CUSTOMERS.get(email)
    if customer_id is None:
        raise ChainError(f"no customer for {email}")
    return customer_id


def latest_order(customer_id):
    orders = ORDERS.get(customer_id, [])
    if not orders:
        raise ChainError(f"customer {customer_id} has no orders")
    return orders[-1]


def track_shipment(order):
    if "tracking_id" not in order:
        raise ChainError(f"order {order['order_id']} has no tracking id yet")
    return SHIPMENTS[order["tracking_id"]]


def run_chain(email):
    trace = []
    try:
        customer_id = find_customer(email)
        trace.append(("find_customer", customer_id))
        order = latest_order(customer_id)
        trace.append(("latest_order", order["order_id"]))
        shipment = track_shipment(order)
        trace.append(("track_shipment", shipment["status"]))
        answer = f"Order {order['order_id']} is {shipment['status']} in {shipment['city']}."
    except ChainError as err:
        answer = f"Stopped at step {len(trace) + 1}: {err}"
    return answer, trace


if __name__ == "__main__":
    for email in ["riya@example.com", "amit@example.com"]:
        answer, trace = run_chain(email)
        print(answer)
        print("  trace:", trace)
```

Running the file prints:

```text
Order A7 is Out for delivery in Pune.
  trace: [('find_customer', 'C42'), ('latest_order', 'A7'), ('track_shipment', 'Out for delivery')]
Stopped at step 1: no customer for amit@example.com
  trace: []
```

### 7.2 Code explanation

- run_chain calls find_customer then latest_order then track_shipment. Each one needs the previous step's output (customer id then order then tracking id).
- Each tool raises ChainError when its result cannot be used. The chain stops right there instead of passing None or an empty list to the next step.
- trace keeps every intermediate result. When an answer is wrong you can see exactly which step produced bad data.
- The second email has no customer record so the chain stops at step 1 with a useful message and an empty trace.

### 7.3 Best coding practices

- Keep each step focused on one clear transformation.
- Validate every intermediate result before passing it on and exit early with a message that names the failed step.
- Log the full trace of intermediate results and not just the final answer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain's runnables compose steps with the | operator and LangGraph connects nodes with edges for longer or branching chains.
- Pydantic is useful for checking that an intermediate result has the fields the next step needs.

### 8.2 Frameworks

Agent frameworks offer both chain styles. Fixed chains are written as pipelines or graph edges. Model driven chains come from the normal agent loop where the model calls one tool and reads the result and calls the next.

### 8.3 Tools

Workflow orchestration tools help define run and monitor multi-step chains in production.

### 8.4 When to use each

Use tool chaining when a task genuinely has sequential steps and use independent orchestration when the steps do not actually depend on each other.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles genuinely multi-step tasks that a single call or independent calls cannot.
- Keeps each step focused and easier to reason about individually.

### 9.2 Drawbacks

- Slower overall since each step must wait for the previous one to finish.
- A failure early in the chain blocks every step after it.

### 9.3 Trade-offs

Tool chaining trades speed for the ability to handle tasks with a genuine step-by-step dependency.

### 9.4 Common mistakes

- Chaining steps that were actually independent and could have run in parallel.
- Not validating an intermediate result letting a bad output silently break later steps.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps chains as short as the task requires and validates each intermediate result before moving on.

### 10.2 Optimization techniques

Cache the output of expensive early steps in a chain avoiding recomputation when only a later step changes.

### 10.3 Performance recommendations

Set a timeout for each step in a chain so one slow step does not stall the entire pipeline indefinitely.

---

## 11. Real Company Usage

### 11.1 OpenAI

With OpenAI's function calling a model driven chain happens across turns. The app returns one function_call_output and the model then issues the next function call using values from that output.

### 11.2 Anthropic

Anthropic's tool use works the same way. Claude reads a tool_result and then emits a new tool_use block whose input depends on that result.

### 11.3 Anthropic guidance

Anthropic's "Building effective agents" article describes prompt chaining as a core workflow. Each step processes the previous step's output and programmatic checks (gates) between steps keep the chain on track. This is the same early exit idea as the code above.

### 11.4 LangChain

LangChain's expression language builds chains with the | operator so the output of one runnable is the input of the next as shown in the intermediate example.

### 11.5 Zapier

Zapier's Zaps chain a trigger and a series of actions. Each action can use fields from the steps before it. It is a sequential pattern that many non engineers already use.

### 11.6 Unix pipes

The idea predates AI. A shell command such as cat log.txt | grep ERROR | wc -l passes each program's output to the next. Tool chains apply the same composition to API calls.

### 11.7 Production architecture

A typical production architecture defines an explicit ordered pipeline validates each intermediate result and logs the full chain for later review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small research assistant that chains a search step an extract step and a summarize step.

### 12.2 Step-by-step implementation

1. Write a search function returning a raw piece of text for a query.
2. Write an extract function pulling a specific detail out of that text.
3. Write a summarize function producing a short answer from that detail.
4. Chain the three functions together and test with a sample query.

### 12.3 Production-ready approach

A production-ready version validates each intermediate result applies a timeout per step and logs the full chain for debugging and audits.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an early step returning an unexpected format that silently breaks a later step in the chain.

### 13.2 Debugging techniques

When a chain produces a wrong final answer inspect each intermediate result in order to find exactly where it went wrong.

### 13.3 Monitoring

Monitor the latency of each step in a chain separately since the slowest step sets the pace for the whole pipeline.

### 13.4 Logging

Log every intermediate result in a chain not just the final answer making the full pipeline traceable.

### 13.5 Security

Validate intermediate results the same way you would validate any external input since a later step trusts an earlier tool's output.

### 13.6 Cost optimization

Cache expensive early steps in a chain when their output does not change often avoiding repeated work.

---

## 14. Summary

### 14.1 Key takeaways

- Tool chaining passes one tool's output as the next tool's input.
- It handles genuinely sequential multi-step tasks.
- Each step should be validated before the chain continues.

### 14.2 Important points to remember

- Keep chains as short as the task genuinely requires.
- Log every intermediate result not just the final answer.
- The next lesson covers tool fallback handling what happens when a step in a chain fails.

### 14.3 Quick revision

Tool chaining links tool calls in sequence passing each step's output into the next handling tasks that a single call cannot. The next lesson covers tool fallback handling what happens when a step in a chain fails.

![This lesson tool chaining leading to the next lesson tool fallback](../images/tool-chaining/1785915344243-881623413.png)

*Chaining links steps together. The next lesson covers what happens when one of those steps fails.*

