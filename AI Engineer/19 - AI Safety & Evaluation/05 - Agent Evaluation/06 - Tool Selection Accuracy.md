# Tool Selection Accuracy

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/tool-selection-accuracy

Tool Usage Evaluation covered in the previous lesson established the broad discipline of using tools well. This lesson covers Tool Selection Accuracy a specific graded score measuring how often an agent actually picks the correct tool for a given situation.

![An agent facing a situation with several available tools to choose from tool selection accuracy measuring how often it actually picks the correct one a concrete number for whether an agent genuinely knows which tool fits which job](../images/tool-selection-accuracy/1785965305768-120887934.png)

*This is exactly what tool selection accuracy measures: how often an agent picks the genuinely correct tool from among its available choices.*

---

## 1. Introduction

### 1.1 What is it?

Tool Selection Accuracy measures how often an agent picks a correct tool for a given situation out of all the tools available to it. "No tool" is also a choice. If a question can be answered directly then calling any tool counts as a wrong selection.

Formula: tool selection accuracy = situations where the chosen tool was acceptable / total situations. If an agent picks correctly in 170 of 200 test cases its accuracy is 0.85.

### 1.2 Why does it exist?

Tool Usage Evaluation covered in the previous lesson is the broad overall discipline of using tools well. Tool Selection Accuracy exists to give a specific graded score focused just on the choice of which tool to use.

### 1.3 Why should you learn it?

As agents get more tools selection gets harder. An agent with 3 tools rarely confuses them. An agent connected to several MCP servers may see 50 or more tools with overlapping names. This metric tells you when your tool list has become confusing. It is the first of the specific tool metrics and is followed by Tool Calling Success Rate, Tool Sequence Accuracy and Parameter Accuracy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mechanic reaching for a wrench when the job genuinely needs a screwdriver wastes time and risks a real mistake even with the right general intention. Tool selection accuracy checks an agent for that same genuine correct tool choice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support agent had an order_lookup tool and a web_search tool. For questions like "where is my parcel" it sometimes searched the web and replied with generic courier advice instead of the real order status. Tool selection accuracy on 300 labelled questions was 0.81. Almost all errors were order questions sent to web_search. Rewriting both tool descriptions raised accuracy to 0.97.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool Usage Evaluation covered in the previous lesson gives a broad overall impression. Tool Selection Accuracy is needed to give a specific trackable number focused just on the correctness of which tool actually gets picked.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Correct tool | The genuinely appropriate tool for a specific situation known in advance |
| Selection mismatch | An agent choosing a tool that does not genuinely fit the situation |
| Selection accuracy | The fraction of situations where the correct tool was actually chosen |

### 3.2 Fundamental principles

Tool Usage Evaluation in the previous lesson is the broad view of using tools well. Tool Selection Accuracy is one specific number for the choice of tool. It ignores whether the arguments were right or whether the call succeeded. Those are separate metrics in the next lessons.

Two principles make the number trustworthy. First allow more than one acceptable tool when the task truly has several valid choices. Second include cases where no tool should be called. Without them an agent that always calls a tool can look better than it is.

![Tool Usage Evaluation covered in the previous lesson being the broad overall discipline of using tools well compared with Tool Selection Accuracy being a specific graded score for picking the correct tool each time](../images/tool-selection-accuracy/1785965307982-846162586.png)

*This comparison shows exactly how tool selection accuracy zooms into one specific measurable piece of overall tool usage.*

### 3.3 Important components

- A labelled test set: situations with their acceptable tools including "no tool" cases.
- The agent's actual selection, read from the first tool call in its response.
- The overall accuracy score.
- Per-tool accuracy and confusion pairs that show which tools get mixed up.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A situation arises where the agent must choose among several available tools.
> - The agent selects one specific tool to address that situation.
> - That selection is compared against the genuinely correct tool for the situation.
> - Tool selection accuracy reflects the fraction of situations where the right tool was actually chosen.

### 4.2 Internal processing

For each test case the evaluator reads the name of the first tool the model called, or None if it answered directly. It checks that name against the acceptable list. It adds the result to the overall count and to the count for the expected tool. Each miss is recorded as a confusion pair so the evaluator can report which pairs of tools get mixed up most.

![A situation arising where the agent must choose among several available tools the agent selecting one specific tool to address that situation that selection compared against the genuinely correct tool for the situation tool selection accuracy reflecting the fraction of situations where the right tool was actually chosen](../images/tool-selection-accuracy/1785965309674-299464529.png)

*This flow is exactly the practical process behind measuring how often an agent picks the genuinely correct tool.*

### 4.3 Data flow

Test cases flow from the evaluation dataset into the agent one at a time. The model's response is parsed for its tool call. Pairs of expected and chosen tools flow into the scorer. The scorer outputs overall accuracy, per-tool accuracy and confusion pairs. These numbers are stored per model and per version of the tool descriptions so a change can be compared with the last run.

![Why tool selection accuracy matters as a specific graded check including picking the wrong tool often wasting an entire step or producing a genuinely wrong result giving a concrete trackable number unlike a vague overall tool usage impression and revealing whether an agent genuinely understands the distinct purpose of each available tool](../images/tool-selection-accuracy/1785965311387-184658972.png)

*Recognizing these benefits together is exactly why tool selection accuracy is tracked as its own specific focused metric.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Many real situations each requiring a specific correct tool choice have the agent's actual tool choice for each situation compared against the known correct one. A tool selection accuracy score is calculated across all situations tested revealing whether the agent genuinely understands which tool fits which job.

![Many real situations each requiring a specific correct tool choice the agent's actual tool choice for each situation compared against the known correct one a tool selection accuracy score calculated across all situations tested the score revealing whether the agent genuinely understands which tool fits which job](../images/tool-selection-accuracy/1785965313268-796137888.png)

*This end-to-end view is exactly how tool selection accuracy reveals whether an agent genuinely understands its available tools' distinct purposes.*

### 5.2 Component interaction

- The next lesson covers Tool Calling Success Rate: whether a called tool actually returns a usable result.
- This metric is one specific piece of Tool Usage Evaluation from the previous lesson.
- It depends on tool names and descriptions which in MCP come from the server's tool listing. A good MCP server description is the cheapest fix for low selection accuracy.

### 5.3 Scalability considerations

Selection accuracy only needs the model's first response and not a full agent run, so it is cheap. Each case is one model call with the tool list attached. Hundreds of cases can be run in parallel. Cost grows with the size of the tool list because every tool description is sent as input tokens on every call.

### 5.4 Where it fits in production

Tool selection accuracy matters most for an agent with access to multiple distinctly purposed tools where a wrong choice genuinely affects real outcomes.

---

## 6. Examples

### 6.1 Beginner example

An agent has two tools: calculator and web_search. Ten test questions are labelled: five arithmetic questions expect calculator and five fact questions expect web_search. The agent picks correctly on all five arithmetic questions and on three of the fact questions. Accuracy is 8 of 10 or 0.8. Per-tool accuracy is calculator 5/5 and web_search 3/5. That shows the weakness is on fact questions.

### 6.2 Intermediate example

To measure a real model you collect its selection for each test question. With the OpenAI Python SDK you pass the tool list and read the first tool call from the response. This needs an API key so it is shown for reference.

```python
from openai import OpenAI

client = OpenAI()

tools = [
    {
        "type": "function",
        "function": {
            "name": "order_lookup",
            "description": "Get the live status of a customer order by its order ID.",
            "parameters": {
                "type": "object",
                "properties": {"order_id": {"type": "string"}},
                "required": ["order_id"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "web_search",
            "description": "Search the public web for general facts. Never use for customer orders.",
            "parameters": {
                "type": "object",
                "properties": {"query": {"type": "string"}},
                "required": ["query"],
            },
        },
    },
]


def chosen_tool(question, model="gpt-4.1-mini"):
    response = client.chat.completions.create(
        model=model,
        messages=[{"role": "user", "content": question}],
        tools=tools,
        tool_choice="auto",
    )
    calls = response.choices[0].message.tool_calls
    return calls[0].function.name if calls else None


if __name__ == "__main__":
    print(chosen_tool("Where is order 9031?"))
```

Run chosen_tool on every case in your dataset and feed the results into the scorer in section 7. Use any tool-calling model your account has. The same pattern works with other providers whose responses also list tool calls.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team connects an internal assistant to three MCP servers and the model now sees 40 tools. Selection accuracy on their test set drops from 0.95 to 0.83. The confusion pairs show that two servers both expose a tool named search. The team renames them to jira_search and wiki_search, adds one line to each description on when to use it, and accuracy returns to 0.94.

---

## 7. Code Implementation

### 7.1 Complete implementation

This scorer allows several acceptable tools per case, treats None as "answer directly" and reports per-tool accuracy and the most common confusion pairs.

```python
from collections import Counter, defaultdict


def tool_selection_report(cases):
    correct = 0
    per_tool = defaultdict(lambda: [0, 0])
    confusions = Counter()
    for case in cases:
        chosen = case["chosen_tool"]
        ok = chosen in case["acceptable_tools"]
        correct += ok
        expected = case["acceptable_tools"][0]
        per_tool[expected][1] += 1
        per_tool[expected][0] += ok
        if not ok:
            confusions[(expected, chosen)] += 1
    return {
        "accuracy": round(correct / len(cases), 2),
        "per_tool": {t: f"{c}/{n}" for t, (c, n) in per_tool.items()},
        "top_confusions": confusions.most_common(2),
    }


if __name__ == "__main__":
    cases = [
        {"task": "What is 45 times 12?", "chosen_tool": "calculator", "acceptable_tools": ["calculator"]},
        {"task": "Which year did the Eiffel Tower open?", "chosen_tool": "calculator", "acceptable_tools": ["web_search"]},
        {"task": "Track my order 4412", "chosen_tool": "order_lookup", "acceptable_tools": ["order_lookup"]},
        {"task": "Where is order 9031?", "chosen_tool": "web_search", "acceptable_tools": ["order_lookup"]},
        {"task": "Convert 10 miles to km", "chosen_tool": "unit_converter", "acceptable_tools": ["calculator", "unit_converter"]},
        {"task": "Say hello in Hindi", "chosen_tool": None, "acceptable_tools": [None]},
    ]
    print(tool_selection_report(cases))
# {'accuracy': 0.67, 'per_tool': {'calculator': '2/2', 'web_search': '0/1', 'order_lookup': '1/2', None: '1/1'}, 'top_confusions': [(('web_search', 'calculator'), 1), (('order_lookup', 'web_search'), 1)]}
```

### 7.2 Code explanation

- acceptable_tools lists every tool that is correct for the case. The unit conversion case accepts both calculator and unit_converter so a valid choice is not punished.
- None in acceptable_tools means the agent should answer without a tool, as in the greeting case.
- per_tool groups cases by the first acceptable tool and shows correct over total for each.
- top_confusions counts (expected, chosen) pairs for wrong picks. Here web_search was replaced by calculator once and order_lookup by web_search once.
- Accuracy is 4 of 6 or 0.67.

### 7.3 Best coding practices

- Cover every tool with several cases and include cases that need no tool.
- Allow multiple acceptable tools where the task truly has more than one valid choice.
- Report per-tool accuracy and confusion pairs and not only the overall number.
- Store the exact tool descriptions used in each run so you can link a score change to a description change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The Berkeley Function Calling Leaderboard (BFCL) publishes function calling scores for many models including relevance cases where no function should be called.
- DeepEval has a tool correctness style metric that compares called tools with expected tools.
- Tracing tools such as LangSmith and Langfuse store the tool calls from real traffic so you can label them and grow your test set.

### 8.2 Frameworks

In MCP each server returns its tools with a name, a description and an input schema when the client lists tools. The model chooses using exactly that text. That is why improving a server's tool descriptions is usually the first fix when selection accuracy is low.

### 8.3 Tools

An evaluation dataset for selection needs each question with its acceptable tools. Good sources are real user questions from logs labelled by a person and hard cases written on purpose where two tools look similar.

### 8.4 When to use each

Use Tool Selection Accuracy when an agent has two or more tools with different purposes or when you add, rename or describe tools differently. Use Tool Calling Success Rate in the next lesson when the right tool is chosen but calls still fail.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Picking the wrong tool often wastes an entire step or produces a genuinely wrong result.
- It reveals whether an agent genuinely understands the distinct purpose of each available tool.

### 9.2 Drawbacks

- Some situations genuinely have more than one valid tool choice complicating a strict single-answer comparison.
- Building a representative test set covering every tool's intended use case takes real upfront effort.

### 9.3 Trade-offs

Tool selection accuracy trades some added test-building effort for a genuinely concrete trackable measure of a specific agent skill.

### 9.4 Common mistakes

- Assuming only one tool is ever genuinely correct for a situation when multiple valid choices sometimes exist.
- Testing with too few situations to reliably reveal a real systematic selection weakness.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep a labelled selection test set, run it on every change to the model, prompt or tool list, and track accuracy per tool. Public benchmarks such as BFCL follow the same idea at a larger scale.

### 10.2 Optimization techniques

Give tools distinct names and one-line descriptions that say when to use them and when not to. Remove tools the agent does not need for its job. When the list is large, retrieve a small relevant subset of tools per request instead of sending all of them.

### 10.3 Performance recommendations

Build a genuinely representative test set covering the real range of situations an agent will actually encounter.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public sources show how tool selection is measured and improved and you can read them yourself.

### 11.1 Berkeley Function Calling Leaderboard

BFCL scores many models on choosing and calling the right function. It includes multiple-function cases where the model must pick one of several, and relevance cases where none of the given functions fit and the model should not call any.

### 11.2 Provider guidance on tool descriptions

OpenAI and Anthropic both document that clear, detailed tool descriptions improve how reliably models choose tools. Their guides recommend saying what the tool does and when it should be used, and keeping the number of tools manageable.

### 11.3 Tool retrieval for large tool sets

Research such as Gorilla and ToolLLM studied models choosing among thousands of APIs. A common approach from this work is to retrieve a few likely tools first and let the model choose among them, which keeps selection accuracy high as the tool set grows.

### 11.4 Production architecture

A typical setup keeps a labelled selection test set in version control and runs it in CI whenever a tool is added or a description changes. Per-tool accuracy and confusion pairs are reported in the pull request so reviewers can see the effect of the change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a tool selection accuracy evaluation for an AI agent.

### 12.2 Step-by-step implementation

1. Build a set of test situations each with a known correct tool choice.
2. Run your agent against those situations and record its actual tool selections.
3. Calculate tool selection accuracy overall and per tool.
4. Describe how you would improve a tool's description to reduce a genuine selection confusion.

### 12.3 Production-ready approach

A production-ready approach tracks tool selection accuracy per tool continuously using findings to clarify tool descriptions and reduce confusion.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent confusing two similarly named or described tools consistently choosing the wrong one for a specific situation type.

### 13.2 Debugging techniques

When tool selection accuracy is low for a specific tool review whether its description is genuinely clear and distinct from similar tools.

### 13.3 Monitoring

Monitor tool selection accuracy continuously for any production agent with multiple available tools.

### 13.4 Logging

Log every tool selection alongside the situation that prompted it supporting later pattern analysis.

### 13.5 Security

Watch for selections that make no sense for the question, such as a delete or email tool chosen for a read-only request. That can indicate prompt injection from retrieved text. Tool Abuse Prevention in the Security module covers defences in detail.

### 13.6 Cost optimization

Correct tool selection avoids wasted execution steps and repeated attempts directly reducing real operational cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tool Selection Accuracy measures how often an agent picks the genuinely correct tool for a situation.
- Picking the wrong tool often wastes an entire step or produces a genuinely wrong result.
- It gives a concrete trackable number focused specifically on this one execution skill.

### 14.2 Important points to remember

- Build a genuinely representative test set covering every available tool's use case.
- Track selection accuracy per tool for targeted debugging.
- The next lesson covers Tool Calling Success Rate checking whether a called tool actually returns a usable result.

### 14.3 Quick revision

Tool Selection Accuracy measures how often an agent picks the genuinely correct tool for a given situation revealing whether it truly understands its available tools' distinct purposes. The next lesson covers Tool Calling Success Rate checking whether a called tool actually returns a usable result.

