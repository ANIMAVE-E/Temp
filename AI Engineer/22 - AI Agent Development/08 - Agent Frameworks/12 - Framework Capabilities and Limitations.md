# Framework Capabilities and Limitations

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-framework-capabilities-and-limitations

Comparing agent frameworks is hard because they change so fast. A feature that was missing six months ago may be there today. A class you read about may have been renamed. The default for a setting may have changed by a large amount. Teams that compare frameworks from old blog posts make choices on facts that have since changed. This lesson looks at what the five frameworks in this module can do today and where they fall short. It also shows how to check that for yourself.

![A claim about a framework is checked three ways. Check the package that is installed and run a tiny test of the feature and note the limits it brings. All three feed a decision made with evidence](../images/aad-framework-capabilities-and-limitations/overview.png)

*Never trust a feature list alone. Probe it and test it and note the limits it brings.*

You will see a capability table built from the installed packages used in this module. You will also learn the limits that every framework shares and the way out each one offers when you need plain code. At the end you will run a Python probe that checks the installed frameworks for six capabilities.

---

## 1. Understanding Capabilities and Limits

These words help when comparing frameworks.

- **Capability:** Something a framework does for you out of the box such as pausing for approval.
- **Limitation:** Something a framework makes hard or costly or leaves to you.
- **Primitive:** A building block the framework provides such as a graph or a handoff.
- **Escape hatch:** A way to write plain code inside the framework where its blocks do not fit.
- **Version drift:** The gap between what a framework did when an article was written and what it does now.
- **Probe:** A small script that checks the installed package for a feature.

> 💡 **Think of It Like This**
> 
> Think of buying a second hand car in Palakkad. A magazine review from last year says the model has no rear camera. The seller says this year's model has one. You would not decide from the review alone.
> 
> You would sit in the actual car and check the camera and take it for a short drive. Ask about the service cost and how often it needs repairs too.
> 
> **The old review is a dated comparison. Sitting in the car is probing the installed version. The short drive is a tiny test. Service cost and repairs are the limitations that a feature list never shows.**

---

## 2. A Real Story: The Comparison That Was a Year Old

Palakkad sits on the main road and rail link between Tamil Nadu and Kerala. Private bus operators there run busy routes every day.

### 2.1 The Setup

A bus operator in Palakkad wanted an agent to manage bookings and refunds. Refunds above a set amount need a manager's approval. Seat checks across several routes should run in parallel. The team compared frameworks using a popular blog table.

### 2.2 What Went Wrong

The blog said two of the frameworks had no approval pause and no parallel steps. The team rejected them and chose a third. They then spent five weeks writing approval and parallel code by hand. A new engineer later checked the installed versions. Both rejected frameworks now had both features. The blog had been written a year earlier. Worse the team had never looked at the limits that mattered to them most such as how often each framework changed its API.

![Comparison of two ways to review frameworks. Trusting an old comparison rejected two frameworks for features that had since been added and cost five weeks of hand built approvals while missing the real limits. Probing the installed versions checked each feature and ran tiny tests and noted limits and chose in a week](../images/aad-framework-capabilities-and-limitations/review-compare.png)

*Features change every few months. Only the installed version tells the truth.*

### 2.3 Probing Instead of Trusting

Engineer Anjali Menon wrote a probe script and a set of tiny tests.

> 💡 **Step by Step**
> 
> - Install each candidate framework in a clean environment and record its version.
> - For each needed capability write down the class or function that provides it.
> - Check that each of those exists in the installed package.
> - For the capabilities that matter most write a ten line test that runs offline.
> - List the limits of each framework including how often it changes and how much it hides.
> - Decide with the probe results and the limits side by side.

---

## 3. What the Five Frameworks Offer

The table below comes from the probe in this lesson run against the versions used in this module. Every yes is a class or function that exists in that installed package.

| Capability | LangGraph | OpenAI Agents SDK | Google ADK | MS Agent Framework | CrewAI |
|---|---|---|---|---|---|
| Pause for human approval | interrupt | ToolApprovalItem | request_confirmation | approval_mode on tools | human_input on tasks |
| Fixed multi step workflow | StateGraph | Write it in Python | SequentialAgent | WorkflowBuilder | Flows |
| Parallel steps | Send and fan out | Write it in Python | ParallelAgent | Fan out edges | Async tasks |
| Pass work to another agent | Command and edges | Handoffs | Sub agents | Workflow agents | Delegation |
| Saved conversation or state | Checkpointers | Sessions | Session services | Agent sessions | Crew memory |
| Checks around calls | Plain code in nodes | Guardrails | Callbacks | Middleware | Task guardrails |

Every framework covers most rows in some form. The real differences lie in how each one feels to use. LangGraph gives the most control over every step. The OpenAI Agents SDK is the smallest and leaves orchestration to your own Python. Google ADK has the strongest session model. Microsoft Agent Framework pairs agents with typed workflows. CrewAI is the quickest way to describe a small team of roles.

> **Golden Rule**
> 
> Check every capability against the version you will install. A feature list written months ago is likely wrong somewhere.

---

## 4. Where Frameworks Fall Short

Feature tables rarely show the limits that cost the most time later.

- **Fast changing APIs:** Class names and defaults change between versions. You saw ChatAgent become Agent and a step limit default rise from tens to thousands.
- **Hidden behaviour:** Prompts and retries happen inside the framework. Finding out why a run failed can mean reading framework code.
- **Provider lean:** Each framework works best with its maker's models even when others are supported.
- **Extra calls:** Handoffs and manager agents and guardrails add model calls and time to every run.
- **Language support:** Not every framework is available in every language your team uses.
- **Production pieces:** Durable storage and tracing and deployment often need extra packages or services.

---

## 5. Escape Hatches

A good framework lets you step out to plain code whenever you need to.

![LangGraph nodes are plain functions. With the OpenAI SDK you orchestrate in your own Python. Google ADK offers custom agents and callbacks. Microsoft Agent Framework offers custom executors and middleware. CrewAI offers Flows around the crew](../images/aad-framework-capabilities-and-limitations/escape.png)

*Each framework has a way back to plain code. Know it before you need it.*

Keep business rules and tools in your own modules so they can move between frameworks. **Framework Interoperability** shows how far that can go.

---

## 6. Probe the Installed Frameworks in Python

This example imports each framework and checks for one class or function per capability. It prints the installed versions and a yes or a dash for each cell. It then lists every symbol it could not find.

### 6.1 The Full Code

Install the five frameworks in one environment with `pip install langgraph openai-agents google-adk agent-framework crewai` on Python 3.10 or newer.

```python
import importlib
import importlib.metadata as meta
import os
import warnings

os.environ["CREWAI_DISABLE_TELEMETRY"] = "true"
os.environ["OTEL_SDK_DISABLED"] = "true"
warnings.filterwarnings("ignore")

PACKAGES = {"LangGraph": "langgraph", "OpenAI Agents SDK": "openai-agents", "Google ADK": "google-adk", "MS Agent Framework": "agent-framework", "CrewAI": "crewai"}

CHECKS = {
    "Pause for human approval": {
        "LangGraph": ("langgraph.types", "interrupt"),
        "OpenAI Agents SDK": ("agents", "ToolApprovalItem"),
        "Google ADK": ("google.adk.tools", "ToolContext.request_confirmation"),
        "MS Agent Framework": ("agent_framework", "ToolApprovalMiddleware"),
        "CrewAI": ("crewai", "Task.model_fields.human_input"),
    },
    "Fixed multi step workflow": {
        "LangGraph": ("langgraph.graph", "StateGraph"),
        "OpenAI Agents SDK": ("agents", "Workflow"),
        "Google ADK": ("google.adk.agents", "SequentialAgent"),
        "MS Agent Framework": ("agent_framework", "WorkflowBuilder"),
        "CrewAI": ("crewai.flow.flow", "Flow"),
    },
    "Parallel steps": {
        "LangGraph": ("langgraph.types", "Send"),
        "OpenAI Agents SDK": ("agents", "ParallelAgent"),
        "Google ADK": ("google.adk.agents", "ParallelAgent"),
        "MS Agent Framework": ("agent_framework", "WorkflowBuilder.add_fan_out_edges"),
        "CrewAI": ("crewai", "Task.model_fields.async_execution"),
    },
    "Pass work to another agent": {
        "LangGraph": ("langgraph.types", "Command"),
        "OpenAI Agents SDK": ("agents", "handoff"),
        "Google ADK": ("google.adk.agents", "LlmAgent.model_fields.sub_agents"),
        "MS Agent Framework": ("agent_framework", "WorkflowAgent"),
        "CrewAI": ("crewai", "Agent.model_fields.allow_delegation"),
    },
    "Saved conversation or state": {
        "LangGraph": ("langgraph.checkpoint.memory", "InMemorySaver"),
        "OpenAI Agents SDK": ("agents", "SQLiteSession"),
        "Google ADK": ("google.adk.sessions", "InMemorySessionService"),
        "MS Agent Framework": ("agent_framework", "AgentSession"),
        "CrewAI": ("crewai", "Crew.model_fields.memory"),
    },
    "Checks around model or tool calls": {
        "LangGraph": ("langgraph.graph", "StateGraph.add_node"),
        "OpenAI Agents SDK": ("agents", "input_guardrail"),
        "Google ADK": ("google.adk.agents", "LlmAgent.model_fields.before_tool_callback"),
        "MS Agent Framework": ("agent_framework", "FunctionMiddleware"),
        "CrewAI": ("crewai", "Task.model_fields.guardrail"),
    },
}


def found(module, path):
    try:
        obj = importlib.import_module(module)
    except Exception:
        return False
    for part in path.split("."):
        if isinstance(obj, dict):
            if part not in obj:
                return False
            obj = obj[part]
        elif hasattr(obj, part):
            obj = getattr(obj, part)
        else:
            return False
    return True


print("Installed versions")
for name, pkg in PACKAGES.items():
    print(f"  {name:<19} {meta.version(pkg)}")
print()
short = {"LangGraph": "LG", "OpenAI Agents SDK": "OA", "Google ADK": "ADK", "MS Agent Framework": "MAF", "CrewAI": "Crew"}
print(f"{'Capability':<35}" + "".join(f"{s:>6}" for s in short.values()))
for capability, by_fw in CHECKS.items():
    marks = "".join(f"{'yes' if found(*by_fw[fw]) else '-':>6}" for fw in PACKAGES)
    print(f"{capability:<35}{marks}")
print()
print("Symbols checked for the rows marked -")
for capability, by_fw in CHECKS.items():
    for fw, (module, path) in by_fw.items():
        if not found(module, path):
            print(f"  {fw}: {module}.{path} not found")
```

### 6.2 What You Will See

Save the file as `framework_probe.py` and run `python framework_probe.py`. Your versions and results may differ from these.

```text
Installed versions
  LangGraph           1.2.24
  OpenAI Agents SDK   0.26.0
  Google ADK          2.15.1
  MS Agent Framework  1.26.0
  CrewAI              1.15.45

Capability                             LG    OA   ADK   MAF  Crew
Pause for human approval              yes   yes   yes   yes   yes
Fixed multi step workflow             yes     -   yes   yes   yes
Parallel steps                        yes     -   yes   yes   yes
Pass work to another agent            yes   yes   yes   yes   yes
Saved conversation or state           yes   yes   yes   yes   yes
Checks around model or tool calls     yes   yes   yes   yes   yes

Symbols checked for the rows marked -
  OpenAI Agents SDK: agents.Workflow not found
  OpenAI Agents SDK: agents.ParallelAgent not found
```

### 6.3 How the Code Works

1. **PACKAGES.** The five frameworks and their package names for reading versions.
2. **CHECKS.** For each capability and framework the module and the symbol path to check.
3. **found.** Imports the module and walks the path through attributes and dictionary keys. It returns False if any part is missing.
4. **The table.** Prints yes or a dash for every cell.
5. **The last loop.** Names every symbol that was not found so a person can check whether the feature lives in another module.

### 6.4 Try These Changes Yourself

1. Add a row for streaming output and find the right symbol in each framework.
2. Install an older version of one framework and run the probe again.
3. Turn one row into a real ten line test instead of a symbol check.

---

## 7. Common Mistakes

Comparisons go wrong in predictable ways.

### 7.1 Mistakes Teams Make

- Comparing frameworks from articles instead of installed versions.
- Treating a missing symbol as proof that a feature is missing everywhere.
- Looking only at features and never at upgrade pace or hidden behaviour.
- Ignoring the extra model calls each convenience adds.
- Not knowing a framework's escape hatch until the day it is needed.
- Skipping a tiny test of the feature the whole project depends on.

> **Golden Rule**
> 
> Write a tiny offline test for the one capability your project cannot live without. Run it on every framework upgrade.

---

## 8. Interview Questions

These questions check whether you can compare frameworks with care.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why are old framework comparisons risky? | Features and names and defaults change every few months. |
| How do you check a capability? | Probe the installed version and run a tiny test of the feature. |
| Which framework leaves orchestration to your own code? | The OpenAI Agents SDK. You write workflows and parallel steps in Python. |
| What limits do feature tables hide? | Upgrade pace and hidden behaviour and extra calls and provider lean. |
| What is an escape hatch? | Plain code you can write inside the framework where its building blocks do not fit. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- All five frameworks cover most common capabilities in some form.
- They differ in control and size and session model and style.
- APIs and defaults change fast so probe the installed version.
- Look at limits such as upgrade pace and hidden behaviour.
- Know each framework's way back to plain code.

### 9.2 What Comes Next

Knowing what frameworks can do is half the decision. The next lesson **Framework Selection Criteria** turns it into a clear way to choose.

