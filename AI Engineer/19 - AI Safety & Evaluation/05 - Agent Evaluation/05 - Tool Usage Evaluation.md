# Tool Usage Evaluation

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/tool-usage-evaluation

Goal Completion in the previous lesson measured how much of a multi-part goal an agent reached. This lesson opens a new family of metrics with Tool Usage Evaluation. It checks whether an agent actually uses its available tools well while it executes a task.

![An agent given access to several real tools like a calculator or search engine tool usage evaluation checking whether it actually uses those tools well confidence that an agent reaches for the right tool at the right time](../images/tool-usage-evaluation/1785965188203-718148077.png)

*This is exactly what tool usage evaluation checks: whether an agent reaches for the right tool at the right time during a real task.*

---

## 1. Introduction

### 1.1 What is it?

Tool Usage Evaluation is the overall practice of checking whether an agent's tool calls during a task were appropriate and effective. It looks at the trace of calls the agent made and asks four questions. Did it call a tool when one was needed? Did it pick the right tool? Did the call succeed with correct arguments? Did it avoid calls that were useless or repeated?

A tool here is any function the agent can call through function calling or an MCP server. Examples are a web search, a calculator, a database query or an email sender.

### 1.2 Why does it exist?

Planning Evaluation covered earlier checks whether the overall approach to a task makes sense. Tool Usage Evaluation exists to check something more specific: whether the agent's actual tool calls during execution are good.

### 1.3 Why should you learn it?

Most agent failures in production are tool failures and not reasoning failures: a missing call, a wrong tool or a bad argument. This lesson gives you the umbrella view. The next four lessons zoom into its parts: Tool Selection Accuracy, Tool Calling Success Rate, Tool Sequence Accuracy and Parameter Accuracy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled tradesperson knows exactly which tool to reach for and when while an unskilled one might grab the wrong tool entirely or use the right tool incorrectly. Tool usage evaluation checks an agent for that same real practical skill in using its available tools.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A finance assistant had a calculator tool but sometimes did GST and EMI arithmetic in its head. Most answers were right. About one in twenty had a wrong total. Users noticed only after filing. Tool usage evaluation on a sample of traces showed the calculator was skipped in 18 percent of arithmetic questions. A clearer system prompt rule and a stricter tool description brought that close to zero.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Planning Evaluation covered earlier checks the overall approach. Tool Usage Evaluation is needed to check the specific practical execution skill of actually using available tools well during a real task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool call | A specific invocation of an available tool during agent execution |
| Appropriate tool use | Calling a tool when and how it genuinely helps accomplish the task |
| Tool-calling decision | The agent's choice of whether that and how to call a tool |

### 3.2 Fundamental principles

Planning Evaluation checks whether the overall approach to a task makes sense. Tool Usage Evaluation checks the actual tool calls made during execution. A good plan can still fail if the agent then calls the wrong tool or skips a needed one.

Tool usage has two kinds of error and both matter. Under-use means a needed tool was not called so the model guessed instead. Over-use means extra calls that add cost, latency and sometimes risk such as an email sent when none was asked for.

![Planning Evaluation covered earlier checking whether the overall approach to a task makes sense compared with Tool Usage Evaluation checking whether the agent's actual tool calls during execution are good](../images/tool-usage-evaluation/1785965190229-128253539.png)

*This comparison shows exactly how tool usage evaluation checks a distinct execution-level skill from overall planning.*

### 3.3 Important components

- The trace: every tool call with its name, arguments, result and whether it succeeded.
- The task specification: which tools a correct run needs and which tools are acceptable.
- Checks: missed required tools, unnecessary calls, duplicate calls and failed calls.
- A report: per-run findings that can be aggregated into rates across many runs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent has access to several real distinct tools.
> - The agent decides whether that and how to call a tool during a real task.
> - Those tool-calling decisions are checked for whether they were actually appropriate.
> - A tool usage evaluation score reflects how well the agent actually uses its available tools.

### 4.2 Internal processing

The evaluator reads the trace step by step. It compares the set of called tools with the required tools to find missed ones. It compares each called tool with the useful tools to find unnecessary ones. It hashes each tool name with its arguments to find duplicate calls. It reads each call's status to find failures. Semantic questions such as "was a search needed at all" go to an LLM judge.

![An agent having access to several real distinct tools the agent deciding whether which and how to call a tool during a real task those tool-calling decisions checked for whether they were actually appropriate a tool usage evaluation score reflecting how well the agent actually uses its available tools](../images/tool-usage-evaluation/1785965191858-47823740.png)

*This flow is exactly the practical process behind checking whether an agent genuinely uses its available tools well.*

### 4.3 Data flow

Data flows from the agent runtime into a trace store. Most agent frameworks and tracing tools record tool calls automatically. The evaluator reads the trace and the task specification and writes a per-run report. Reports are aggregated into rates such as "missed a required tool in 12 percent of runs". Those rates are compared across model and prompt versions.

![Why tool usage evaluation matters for a real tool-using agent including reaching for the wrong tool or no tool at all directly causing a real task failure setting up Tool Selection Accuracy Tool Calling Success Rate and more all covered next and being a distinct essential skill beyond just having a sound overall plan](../images/tool-usage-evaluation/1785965193669-46793837.png)

*Recognizing these benefits together is exactly why tool usage evaluation is checked as its own distinct dimension of agent skill.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real task requiring an agent to use one or more available tools has every tool-calling decision the agent makes during execution reviewed directly. An inappropriate or missing tool call is identified at the exact point it occurs producing a score reflecting whether the agent genuinely uses its tools well overall.

![A real task requiring an agent to use one or more available tools every tool-calling decision the agent makes during execution reviewed directly an inappropriate or missing tool call identified at the exact point it occurs a tool usage evaluation score reflecting whether the agent genuinely uses its tools well overall](../images/tool-usage-evaluation/1785965195426-845082149.png)

*This end-to-end view is exactly how tool usage evaluation reviews an agent's real practical tool-calling behavior throughout a task.*

### 5.2 Component interaction

- The next lesson covers Tool Selection Accuracy: whether the agent picks the correct tool for a given situation.
- This lesson is the parent of Tool Selection Accuracy, Tool Calling Success Rate, Tool Sequence Accuracy and Parameter Accuracy.
- It builds on the MCP module from earlier in the course since MCP standardises how tools are listed and called, which makes traces consistent to evaluate.

### 5.3 Scalability considerations

Rule-based checks on traces are cheap and can run on every evaluation run. An LLM judge is slower and costs money so use it on a sample or only on runs that the rules flag as suspicious. Store traces in a structured format such as JSON lines so they can be re-scored when the rules change.

### 5.4 Where it fits in production

Tool usage evaluation matters most for any agent given access to real external tools where a wrong tool call could cause a real meaningful mistake.

---

## 6. Examples

### 6.1 Beginner example

Task: "What is 18 percent GST on 58,000 rupees?" The agent has a calculator tool. Trace A calls the calculator with 58000 * 0.18 and answers 10,440. Trace B makes no tool call and answers 10,400. Tool usage evaluation flags trace B as a missed required tool. The wrong answer is the symptom and the skipped tool is the cause.

### 6.2 Intermediate example

One run tells you little. The value comes from rates across many runs. This script aggregates per-run reports into the share of runs with each problem.

```python
reports = [
    {"missed_required": ["calculator"], "unnecessary": [], "duplicates": []},
    {"missed_required": [], "unnecessary": ["send_email"], "duplicates": []},
    {"missed_required": [], "unnecessary": [], "duplicates": ["web_search"]},
    {"missed_required": [], "unnecessary": [], "duplicates": []},
]

n = len(reports)
for problem in ["missed_required", "unnecessary", "duplicates"]:
    rate = sum(1 for r in reports if r[problem]) / n
    print(f"{problem}: {rate:.0%} of runs")
clean = sum(1 for r in reports if not any(r.values())) / n
print(f"clean tool usage: {clean:.0%} of runs")
# missed_required: 25% of runs
# unnecessary: 25% of runs
# duplicates: 25% of runs
# clean tool usage: 25% of runs
```

With real data you would run this on hundreds of traces and track the rates per model version.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support agent has a knowledge base search tool and an order lookup tool. Tool usage review of 500 traces shows that in 9 percent of refund questions the agent skips the knowledge base and answers from its training data. Those answers quote an old refund window. The team adds an instruction to always search the knowledge base for policy questions and adds a regression test for this case.

---

## 7. Code Implementation

### 7.1 Complete implementation

This evaluator checks one trace against a task specification. It reports missed required tools, unnecessary tools, exact duplicate calls and failed calls. The agent here searched twice with the same query, sent an unrelated email and never used the calculator.

```python
import json


def evaluate_tool_usage(trace, required_tools, useful_tools):
    called = [step["tool"] for step in trace]
    seen = set()
    duplicates = []
    for step in trace:
        key = (step["tool"], json.dumps(step["args"], sort_keys=True))
        if key in seen:
            duplicates.append(step["tool"])
        seen.add(key)
    return {
        "missed_required": sorted(set(required_tools) - set(called)),
        "unnecessary": [t for t in called if t not in useful_tools],
        "duplicates": duplicates,
        "failed_calls": [s["tool"] for s in trace if not s["ok"]],
        "total_calls": len(trace),
    }


if __name__ == "__main__":
    task = "What is the GST on a laptop priced at 58,000 rupees?"
    trace = [
        {"tool": "web_search", "args": {"q": "GST rate laptops India"}, "ok": True},
        {"tool": "web_search", "args": {"q": "GST rate laptops India"}, "ok": True},
        {"tool": "send_email", "args": {"to": "me@example.com"}, "ok": True},
    ]
    report = evaluate_tool_usage(
        trace,
        required_tools={"web_search", "calculator"},
        useful_tools={"web_search", "calculator"},
    )
    print(report)
# {'missed_required': ['calculator'], 'unnecessary': ['send_email'], 'duplicates': ['web_search'], 'failed_calls': [], 'total_calls': 3}
```

### 7.2 Code explanation

- trace is the list of tool calls taken from the agent's log. Each step has the tool name, its arguments and an ok flag.
- missed_required is the set difference between the tools the task needs and the tools that were called.
- unnecessary lists calls to tools that do not help this task. Here send_email was never asked for.
- duplicates uses the tool name plus its sorted arguments as a key so the same search with the same query is caught.
- A real system would add an LLM judge for questions rules cannot answer such as whether a different query would have been better.

### 7.3 Best coding practices

- Write the task specification (required and useful tools) when you create the evaluation case and not after seeing runs.
- Record traces in a structured format with tool name, arguments, result and status for every call.
- Report each problem type separately so a fix for duplicates does not hide a rise in missed calls.
- Treat side-effect tools such as send_email or make_payment as never useful unless the task asks for them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangSmith, Langfuse and Arize Phoenix record agent traces including every tool call and its arguments which is the raw data for this evaluation.
- DeepEval offers a tool correctness style metric that compares the tools called with the expected tools. Check its docs for the current name and options.
- The Berkeley Function Calling Leaderboard (BFCL) is a public benchmark that scores models on choosing and calling functions correctly.

### 8.2 Frameworks

MCP from earlier in the course standardises how an agent lists and calls tools. Because every MCP tool call has a name and a JSON argument object the traces look the same across servers. That makes one evaluator reusable across many tools.

### 8.3 Tools

An evaluation dataset for tool usage stores each task with the tools it needs, the tools that are acceptable and tools that must never be called for it. Include tasks that need no tool at all so you can catch over-use.

### 8.4 When to use each

| Question you have | Lesson that answers it |
|---|---|
| Did the agent use tools well overall? | Tool Usage Evaluation (this lesson) |
| Did it pick the right tool? | Tool Selection Accuracy |
| Did the calls execute without errors? | Tool Calling Success Rate |
| Were calls made in the right order? | Tool Sequence Accuracy |
| Were the arguments correct? | Parameter Accuracy |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reaching for the wrong tool or no tool at all directly causes a real task failure.
- It is a distinct essential skill beyond just having a sound overall plan.

### 9.2 Drawbacks

- Judging appropriateness for every task and tool combination can be complex and needs careful task specifications.
- A task may have several valid ways to use tools so a strict expected list can mark a good run as wrong.

### 9.3 Trade-offs

Tool usage evaluation trades some added judgment complexity for catching a real practical execution failure mode.

### 9.4 Common mistakes

- Checking only whether a tool was called not whether it was called correctly or at the right time.
- Assuming an agent with access to tools automatically uses them appropriately without checking.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to log every tool call in production through a tracing tool and to keep a fixed evaluation set of tasks with known required tools. Teams review tool usage rates before each prompt or model change ships.

### 10.2 Optimization techniques

Log every tool call and its outcome supporting detailed later analysis of tool usage patterns.

### 10.3 Performance recommendations

Combine automated tool usage checks with periodic human review for the most complex or ambiguous tasks.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public sources show how tool usage is evaluated in practice and you can read each one yourself.

### 11.1 Berkeley Function Calling Leaderboard

BFCL from UC Berkeley evaluates models on function calling. It checks whether the model calls the right function with valid arguments. It also includes relevance cases where no function should be called so it catches over-use as well as under-use.

### 11.2 tau-bench

tau-bench from Sierra places agents in retail and airline customer service tasks with real tool APIs and policy rules. Agents that skip a lookup tool or call a write tool against policy end in the wrong database state and fail the task.

### 11.3 Tracing platforms

Tracing platforms such as LangSmith, Langfuse and Arize Phoenix show each run as a tree of LLM and tool calls. Teams use these views to find missed and repeated calls and to build evaluation sets from real failed traces.

### 11.4 Production architecture

A typical setup logs every tool call to a trace store. Rule-based checks run on all traces and an LLM judge runs on a sample. Rates for missed, unnecessary, duplicate and failed calls are tracked per model and prompt version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a tool usage evaluation process for an AI agent with access to real tools.

### 12.2 Step-by-step implementation

1. List the tools your agent has access to and the tasks each one genuinely helps with.
2. Run your agent on a sample of tasks requiring different tools.
3. Check each tool-calling decision for whether it was actually appropriate.
4. Describe how you would fix an agent that consistently skips a genuinely useful tool.

### 12.3 Production-ready approach

A production-ready approach logs and reviews every tool call combining automated checks with periodic human review for complex cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent attempting a task manually that a specific available tool would have handled far more reliably.

### 13.2 Debugging techniques

When answers look unreliable open the trace before the final answer. Check whether the needed tool was called at all. If it was skipped read the tool description the model saw. Vague descriptions are the most common reason a model ignores a tool.

### 13.3 Monitoring

Track tool calls per run and the share of runs with missed or duplicate calls. A sudden rise in calls per run often means the agent is stuck in a loop. A sudden drop can mean a tool was silently removed or renamed.

### 13.4 Logging

Log every tool call including which tool what parameters and the outcome supporting later usage analysis.

### 13.5 Security

Ensure tool usage evaluation also checks for an inappropriate or unauthorized tool call connecting to Tool Abuse Prevention covered later in Security.

### 13.6 Cost optimization

Appropriate tool usage often reduces token usage and improves accuracy both directly lowering real operational cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tool Usage Evaluation checks whether an agent's tool-calling decisions during execution are actually good.
- Reaching for the wrong tool or no tool at all directly causes a real task failure.
- It sets up Tool Selection Accuracy Tool Calling Success Rate Tool Sequence Accuracy and Parameter Accuracy all covered next.

### 14.2 Important points to remember

- Check tool usage against actual task requirements not a generic rule.
- Log every tool call for later analysis of usage patterns.
- The next lesson covers Tool Selection Accuracy checking whether the agent picks the correct tool for a given situation.

### 14.3 Quick revision

Tool Usage Evaluation checks whether an agent's tool-calling decisions during a real task are actually appropriate catching a wrong or missing tool call that directly causes a real failure. The next lesson covers Tool Selection Accuracy checking whether the agent picks the correct tool for a given situation.

