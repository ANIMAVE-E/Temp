# Tool Calling Success Rate

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/tool-calling-success-rate

Tool Selection Accuracy in the previous lesson checked whether an agent picks the right tool. This lesson covers Tool Calling Success Rate. It checks whether the chosen tool's call actually executes and returns a usable result.

![An agent picking the correct tool and then actually calling it tool calling success rate measuring whether that call actually returns a usable result confidence that the right choice also translates into a genuine working outcome](../images/tool-calling-success-rate/1785965415460-485672171.png)

*This is exactly what tool calling success rate measures: whether a correctly chosen tool's actual call executes and returns a genuinely usable result.*

---

## 1. Introduction

### 1.1 What is it?

Tool Calling Success Rate is the fraction of an agent's tool calls that execute without error and return a usable result.

Formula: success rate = successful calls / total calls attempted. If an agent makes 1,000 tool calls in a day and 940 return usable results the success rate is 0.94. Like most metrics it is far more useful per tool and per failure reason than as one number.

### 1.2 Why does it exist?

Tool Selection Accuracy covered in the previous lesson checks whether the right tool was chosen. Tool Calling Success Rate exists to check the next step: whether that chosen tool's call actually works.

### 1.3 Why should you learn it?

A call can fail for two very different reasons. The agent may have sent bad arguments, which is a model or prompt problem. Or the tool itself may have timed out or crashed, which is an engineering problem. This lesson teaches you to separate the two so the right team fixes the right thing. Parameter Accuracy later in this module looks closely at the first cause.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Picking exactly the right tool for a job does not help if it is used incorrectly and the job still fails. Tool calling success rate checks an agent for that same real execution-level outcome beyond just the correct initial choice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel agent bot chose the PNR status tool correctly almost every time. Users still got "something went wrong" in about 1 in 12 chats. Tracking success rate per tool and per failure reason showed two separate issues. The model sometimes passed the PNR with spaces, which the tool rejected as invalid arguments. The railway status API also timed out at peak hours. One prompt fix and one retry with backoff took success rate from 0.91 to 0.99.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool Selection Accuracy covered in the previous lesson only checks the choice. Tool Calling Success Rate is needed to check whether that correct choice actually translates into a genuine working result.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Successful call | A tool call that executes correctly and returns a usable result |
| Failed call | A tool call that errors out or returns an unusable malformed result |
| Calling success rate | The fraction of tool calls that genuinely succeed |

### 3.2 Fundamental principles

Tool Selection Accuracy checks the choice. Tool Calling Success Rate checks the execution of that choice. A perfect choice with a broken call still fails the user.

Define "usable" for each tool in advance. For a weather tool an empty response is a failure. For a search tool zero results may be a valid answer. Also measure success before retries as well as after. Retries can hide a tool that fails 20 percent of the time while doubling latency and cost.

![Tool Selection Accuracy covered in the previous lesson checking whether the right tool was actually chosen compared with Tool Calling Success Rate checking whether that chosen tool's call actually works](../images/tool-calling-success-rate/1785965417537-15420186.png)

*This comparison shows exactly how tool calling success rate checks a distinct execution-level outcome from a correct initial choice.*

### 3.3 Important components

- The call record: tool name, arguments, status, result, latency and retry count.
- A classifier that turns each record into success or a named failure reason.
- The overall success rate plus success rate per tool.
- A split of failures into agent faults and tool faults.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent calls a tool it has correctly selected.
> - The tool call executes either returning a usable result or genuinely failing.
> - Calls that actually returned a usable correct result are counted directly.
> - Tool calling success rate divides that count by the total number of calls attempted.

### 4.2 Internal processing

The tool wrapper records a status for every call. Validation errors are caught before the real tool runs and marked invalid_arguments. Exceptions from the tool are marked by type such as timeout or server_error. A result that is empty when the tool should always return data is marked empty_result. The evaluator then counts these statuses.

![An agent calling a tool it has correctly selected the tool call executing either returning a usable result or genuinely failing calls that actually returned a usable correct result counted directly tool calling success rate dividing that count by the total number of calls attempted](../images/tool-calling-success-rate/1785965419163-538896914.png)

*This flow is exactly the practical process behind measuring whether an agent's tool calls actually work in real execution.*

### 4.3 Data flow

Tool wrappers write one record per call to logs or a tracing system. A job reads these records and computes success rates per tool, per failure reason and per model version. Rates feed a dashboard and alerts. Failed call records with their arguments are sampled into a debugging queue.

![Why tool calling success rate matters even after picking the right tool including selecting the correct tool not guaranteeing the actual call executes correctly catching a real execution-level problem distinct from a selection mistake and directly connecting to Parameter Accuracy covered later a common cause of a failed call](../images/tool-calling-success-rate/1785965421006-978475385.png)

*Recognizing these benefits together is exactly why tool calling success rate is checked as its own distinct execution metric.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent making many real tool calls across its assigned tasks has each individual tool call's real execution outcome recorded directly. A genuinely successful usable result is distinguished from a failed or unusable one revealing whether an agent's tool calls actually work in practice.

![An agent making many real tool calls across its assigned tasks each individual tool call's real execution outcome recorded directly a genuinely successful usable result distinguished from a failed or unusable one tool calling success rate revealing whether an agent's tool calls actually work in practice](../images/tool-calling-success-rate/1785965422747-390864502.png)

*This end-to-end view is exactly how tool calling success rate reveals real execution reliability across many tool calls.*

### 5.2 Component interaction

- The next lesson covers Tool Sequence Accuracy: whether multiple tool calls happen in the correct order.
- This builds on Tool Selection Accuracy from the previous lesson.
- Parameter Accuracy later in this module explains most agent-fault failures here.
- Retry patterns from the AI Agents and LangGraph modules decide what happens after a failed call. This metric tells you whether those retries are needed and whether they work.

### 5.3 Scalability considerations

Success rate is computed from logs so it costs almost nothing even at millions of calls. Keep the status field as a short fixed set of values so aggregation stays simple. It works like the Continuous Evaluation and Error Monitoring setups from the Deployment and LLMOps module.

### 5.4 Where it fits in production

Tool calling success rate runs continuously in production alongside Tool Selection Accuracy covered in the previous lesson for a full picture of real tool-use reliability.

---

## 6. Examples

### 6.1 Beginner example

An agent calls a calculator tool 20 times. 18 calls return a number. One call fails because the model sent "12 x 5" when the tool expected "12 * 5". One call times out. Success rate is 18 of 20 or 0.9. One failure is an agent fault and one is a tool fault.

### 6.2 Intermediate example

Agent faults are easiest to catch with argument validation in the tool wrapper. This example uses Pydantic to check arguments before the tool runs and returns a clear invalid_arguments status that the evaluator can count. The error message can also be sent back to the model so it can correct its call.

```python
from pydantic import BaseModel, ValidationError


class WeatherArgs(BaseModel):
    city: str
    days: int


def run_weather_tool(raw_args):
    try:
        args = WeatherArgs.model_validate(raw_args)
    except ValidationError as exc:
        return {"status": "invalid_arguments", "error": exc.errors()[0]["msg"]}
    return {"status": "ok", "result": f"{args.days} day forecast for {args.city}"}


print(run_weather_tool({"city": "Pune", "days": 3}))
print(run_weather_tool({"city": "Pune", "days": "next week"}))
# {'status': 'ok', 'result': '3 day forecast for Pune'}
# {'status': 'invalid_arguments', 'error': 'Input should be a valid integer, unable to parse string as an integer'}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running an MCP-based assistant tracks success rate per server and per tool. After a vendor API update one tool drops from 0.99 to 0.72 with all failures marked invalid_arguments. The vendor had renamed a required field. The team updates the tool's input schema and the rate recovers the same day. Without the per-tool view the overall rate had dropped by only 2 points and nobody noticed.

---

## 7. Code Implementation

### 7.1 Complete implementation

This report classifies each call by status, treats empty results as unusable for these tools and splits failures into agent faults and tool faults.

```python
from collections import defaultdict

AGENT_FAULTS = {"invalid_arguments", "unknown_tool"}
TOOL_FAULTS = {"timeout", "server_error", "rate_limited"}


def classify(call):
    if call["status"] == "ok":
        return "empty_result" if call["result"] in (None, [], "") else "success"
    return call["status"]


def success_report(calls):
    per_tool = defaultdict(lambda: {"ok": 0, "total": 0})
    reasons = defaultdict(int)
    for call in calls:
        outcome = classify(call)
        per_tool[call["tool"]]["total"] += 1
        if outcome == "success":
            per_tool[call["tool"]]["ok"] += 1
        else:
            reasons[outcome] += 1
    ok = sum(t["ok"] for t in per_tool.values())
    return {
        "success_rate": round(ok / len(calls), 2),
        "per_tool": {k: f"{v['ok']}/{v['total']}" for k, v in per_tool.items()},
        "agent_faults": sum(n for r, n in reasons.items() if r in AGENT_FAULTS),
        "tool_faults": sum(n for r, n in reasons.items() if r in TOOL_FAULTS),
        "reasons": dict(reasons),
    }


if __name__ == "__main__":
    calls = [
        {"tool": "weather", "status": "ok", "result": {"temp_c": 31}},
        {"tool": "weather", "status": "invalid_arguments", "result": None},
        {"tool": "pnr_status", "status": "ok", "result": {"status": "CNF"}},
        {"tool": "pnr_status", "status": "timeout", "result": None},
        {"tool": "pnr_status", "status": "ok", "result": {"status": "RAC"}},
        {"tool": "web_search", "status": "ok", "result": []},
    ]
    print(success_report(calls))
# {'success_rate': 0.5, 'per_tool': {'weather': '1/2', 'pnr_status': '2/3', 'web_search': '0/1'}, 'agent_faults': 1, 'tool_faults': 1, 'reasons': {'invalid_arguments': 1, 'timeout': 1, 'empty_result': 1}}
```

### 7.2 Code explanation

- classify returns success only when the status is ok and the result is not empty. An empty list from web_search is counted as empty_result here because this agent always needs data from it.
- per_tool shows weather at 1/2, pnr_status at 2/3 and web_search at 0/1, which is where to look first.
- agent_faults counts invalid_arguments and unknown_tool, which point to the prompt or Parameter Accuracy.
- tool_faults counts timeouts, server errors and rate limits, which point to the tool service.
- The overall success rate is 3 of 6 or 0.5. Checking a structured status is more reliable than searching result text for the word error.

### 7.3 Best coding practices

- Wrap every tool so it always returns a structured status and never raises raw exceptions into the agent loop.
- Validate arguments against the tool's schema before calling the real service.
- Record the retry count and report first-attempt success rate as well as final success rate.
- Track success rate per tool and per failure reason.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic validates tool arguments against a schema and gives clear error messages.
- Tracing tools such as LangSmith, Langfuse and Arize Phoenix and OpenTelemetry based setups record tool spans with their status.
- The MCP Python SDK lets a server report a tool error as a result with isError set to true so the client can count it as a failed call.

### 8.2 Frameworks

MCP separates two kinds of error. Protocol errors cover cases such as an unknown tool. Tool execution errors are returned as a normal result marked isError. Logging both lets you compute success rate consistently across all MCP servers an agent uses.

### 8.3 Tools

Error Monitoring from the Deployment and LLMOps module captures exceptions and stack traces from tool services. Combine it with this metric. The metric tells you which tool is failing and how often. Error monitoring tells you why the service failed.

### 8.4 When to use each

| Symptom | Where to look |
|---|---|
| Wrong tool chosen | Tool Selection Accuracy |
| Right tool but invalid_arguments | Tool Calling Success Rate then Parameter Accuracy |
| Right tool but timeouts or server errors | Tool Calling Success Rate then the tool service |
| Calls succeed but in the wrong order | Tool Sequence Accuracy |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Selecting the correct tool does not guarantee the actual call executes correctly.
- It catches a real execution-level problem distinct from a selection mistake.

### 9.2 Drawbacks

- A failed call does not automatically reveal its specific root cause requiring further investigation.
- An intermittent external tool failure can be genuinely difficult to reproduce and debug.

### 9.3 Trade-offs

Tool calling success rate trades some added monitoring overhead for genuine visibility into real execution reliability.

### 9.4 Common mistakes

- Tracking only tool selection without ever checking whether the actual call succeeds.
- Not logging the specific failure reason making root-cause debugging genuinely difficult later.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to treat each tool like any production dependency. Teams track its success rate and latency, set an alert threshold and review failures by reason. Agent-fault failures go to the prompt or model owners and tool-fault failures go to the service owners.

### 10.2 Optimization techniques

Return clear validation errors to the model so it can fix its own call on the next turn. Add retries with backoff only for tool faults such as timeouts. Retrying invalid arguments with the same input just fails again.

### 10.3 Performance recommendations

Investigate a tool with an unusually high failure rate promptly since it directly affects overall agent reliability.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public sources show how tool call success and failure are recorded and measured.

### 11.1 Model Context Protocol error handling

The MCP specification says tool execution errors should be returned inside the tool result with isError set to true. That lets the model see the error and lets the client count failed calls in a uniform way across servers.

### 11.2 OpenTelemetry generative AI conventions

OpenTelemetry has semantic conventions for generative AI that include spans for tool execution. Observability tools that follow them can chart tool call counts and error rates per tool name.

### 11.3 Function calling benchmarks

The Berkeley Function Calling Leaderboard includes executable test categories where generated calls are actually run and checked. That is the benchmark version of this metric: a call is only correct if it executes and returns the expected result.

### 11.4 Production architecture

A typical setup wraps every tool to return a structured status, sends one span per call to a tracing backend, and computes success rate per tool and failure reason. Alerts fire when a tool drops below its normal rate.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a tool calling success rate tracking process for an AI agent.

### 12.2 Step-by-step implementation

1. Instrument your agent to log the outcome of every tool call.
2. Define a clear standard for what counts as a genuinely successful call.
3. Calculate tool calling success rate overall and per tool.
4. Describe how you would investigate a tool with an unusually high failure rate.

### 12.3 Production-ready approach

A production-ready approach tracks calling success rate per tool continuously logging failure reasons for fast targeted debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a malformed request to a tool caused by an issue with parameter formatting connecting to Parameter Accuracy covered later.

### 13.2 Debugging techniques

When success rate drops for a tool, group failures by reason first. If most are invalid_arguments read a few failed argument payloads next to the tool schema. If most are timeouts or server errors check the service's own dashboards and recent deployments.

### 13.3 Monitoring

Alert on success rate per tool and not only overall. A tool used in 2 percent of calls can fail completely without moving the overall rate much. Watch first-attempt success too because rising retries show up there before they show up as failures.

### 13.4 Logging

Log the specific failure reason for every failed call supporting fast targeted debugging.

### 13.5 Security

A spike in invalid_arguments or unknown_tool failures can mean someone is trying to steer the agent through prompt injection into calls it should not make. Review those payloads. A spike in tool faults is more often an outage than an attack.

### 13.6 Cost optimization

Fixing a failing tool reduces wasted retries and repeated calls directly lowering real operational cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tool Calling Success Rate measures whether a called tool actually returns a usable result.
- Selecting the correct tool does not guarantee the actual call executes correctly.
- It directly connects to Parameter Accuracy covered later a common cause of a failed call.

### 14.2 Important points to remember

- Track calling success rate per tool for targeted debugging.
- Log the specific failure reason for every failed call.
- The next lesson covers Tool Sequence Accuracy checking whether multiple tool calls happen in the correct order.

### 14.3 Quick revision

Tool Calling Success Rate measures whether a correctly selected tool's actual call executes and returns a genuinely usable result catching a real execution-level problem distinct from a selection mistake. The next lesson covers Tool Sequence Accuracy checking whether multiple tool calls happen in the correct order.

