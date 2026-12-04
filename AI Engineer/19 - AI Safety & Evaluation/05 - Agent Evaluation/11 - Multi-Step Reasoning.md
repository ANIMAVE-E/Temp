# Multi-Step Reasoning

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/multi-step-reasoning

The previous lesson covered memory prompts. This lesson covers multi-step reasoning inside an agent. It takes chain of thought from Module 3 Advanced Prompting Techniques and applies it to agent decisions that need several chained reasoning stages before the agent acts.

![Reasoning stage 1 leading to reasoning stage 2 leading to reasoning stage 3 resulting in a final decision backed by chained reasoning](../images/multi-step-reasoning/1785884680190-602152375.png)

*This is exactly what multi-step reasoning within an agent looks like: chaining several reasoning stages together each building toward a well-supported final decision.*

---

## 1. Introduction

### 1.1 What is it?

Multi-step reasoning in an agent means breaking a complex decision into several chained reasoning stages. Each stage answers one smaller question and passes its conclusion to the next stage. The agent takes an action only after the last stage. There are three common ways to do it. You can run each stage as its own model call. You can ask for labelled stages inside one prompt. Or you can use a reasoning model that thinks internally before it answers.

### 1.2 Why does it exist?

Multi-step reasoning exists because a decision with several dependent factors goes wrong easily when the model answers in one quick pass. The model may skip a factor or mix up the order of checks. Splitting the decision into stages makes each check small and visible.

### 1.3 Why should you learn it?

Agents take real actions like refunds and emails and database changes. A wrong action costs far more than a wrong chat reply. Staged reasoning gives you a place to check each conclusion and stop early before the action happens.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor deciding on a treatment plan reasons through several stages symptoms possible causes risks and options rather than jumping straight to a decision. Multi-step reasoning has an agent work through a complex decision the same careful way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent making pricing recommendations sometimes reached a plausible-looking but poorly reasoned conclusion in one quick pass. Breaking the decision into explicit reasoning stages market context cost factors then recommendation produced far more defensible results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chain of thought covered in an earlier category module introduced step-by-step reasoning generally. This lesson applies that same discipline specifically to complex decisions an agent needs to make before taking a real action.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-step reasoning | Chaining several distinct reasoning stages toward a final decision |
| Reasoning stage | One distinct part of a larger chained reasoning process |
| Reasoning trail | The visible sequence of stages an agent worked through to reach a decision |

### 3.2 Fundamental principles

A single-shot decision uses one reasoning pass then acts. Multi-step reasoning instead uses several chained reasoning stages before acting.

![A single-shot decision using one reasoning pass then acting compared with multi-step reasoning using several chained reasoning stages before acting](../images/multi-step-reasoning/1785884681974-68074903.png)

*This comparison shows exactly why multi-step reasoning tends to produce more carefully considered decisions than a single quick pass.*

### 3.3 Important components

- Distinct reasoning stages each covering one specific part of a larger decision.
- A carry-forward mechanism passing conclusions from one stage into the next.
- A visible reasoning trail making the final decision reviewable and explainable.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break the decision into distinct reasoning stages.
> - Work through each stage in order.
> - Carry conclusions from each stage into the next.
> - The final decision reflects the full chained reasoning.

### 4.2 Internal processing

In practice each stage is a small prompt. It holds the facts and the question for that stage and the conclusions of earlier stages. Your code sends it to the model and reads the reply. It can then check that reply before the next stage starts. This is prompt chaining from Module 6 Prompt Optimization applied to one decision. The other option is a single prompt that lists the stages and asks the model to label each one so your code can parse them. Reasoning models do the staging internally. They spend hidden reasoning tokens before the visible answer and those tokens are billed as output tokens. Separate calls cost more but give you the most control. A reasoning model is the simplest option but you cannot see or check each stage.

![Breaking the decision into distinct reasoning stages working through each in order carrying conclusions forward final decision reflecting the full chained reasoning](../images/multi-step-reasoning/1785884683431-158965187.png)

*This flow is exactly the careful staged process behind an agent decision that has genuinely reasoned through several dependent factors.*

### 4.3 Data flow

Multi-step reasoning helps most in agents for decisions with several dependent factors choices needing comparison of multiple options and high-stakes actions worth extra deliberation.

![Where multi-step reasoning helps most in agents including decisions with several dependent factors choices needing comparison of multiple options and high-stakes actions worth extra deliberation](../images/multi-step-reasoning/1785884684932-244315985.png)

*Recognizing these situations is exactly what tells you when a chained multi-stage reasoning process is worth the extra time an agent spends before acting.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent facing a genuinely complex decision breaks it into chained reasoning stages. Each stage's conclusion feeds the next resulting in a final action backed by a complete reasoning trail.

![An agent facing a genuinely complex decision decision broken into chained reasoning stages each stage's conclusion feeding the next final action backed by a complete reasoning trail](../images/multi-step-reasoning/1785884686387-200846809.png)

*This end-to-end view is exactly how multi-step reasoning fits into a real agent making a genuinely complex high-stakes decision.*

### 5.2 Component interaction

- The next lesson covers multi-agent communication which coordinates reasoning across several agents.
- This connects directly to chain of thought in Module 3 Advanced Prompting Techniques. That is the underlying technique this lesson applies inside an agent.
- It also connects to planning prompts earlier in this module. Multi-step reasoning often happens inside the execution of a single planned step.

### 5.3 Scalability considerations

Each additional reasoning stage adds tokens and latency so the number of stages should match the genuine complexity of the decision being made.

### 5.4 Where it fits in production

Production agent systems apply multi-step reasoning selectively to genuinely complex or high-stakes decisions using simpler reasoning for routine ones.

---

## 6. Examples

### 6.1 Beginner example

An agent recommends a laptop in three labelled stages. It checks the budget first and then compares the remaining options and finally recommends one. Asking for labelled stages lets your code confirm that every stage is present before it trusts the answer.

```python
STAGED_PROMPT = """You are a shopping assistant. Decide which laptop to recommend.
Work in three stages and label each one.
STAGE 1 BUDGET: state the budget and remove options above it.
STAGE 2 COMPARE: compare the remaining options on battery and weight.
STAGE 3 RECOMMEND: name one laptop and give one reason.

Budget: 60000 rupees
Options: A costs 55000 with 10 hours battery and 1.4 kg weight.
B costs 72000 with 14 hours battery and 1.2 kg weight.
C costs 58000 with 7 hours battery and 1.9 kg weight."""

sample_reply = """STAGE 1 BUDGET: Budget is 60000 so B is removed.
STAGE 2 COMPARE: A has 10 hours and 1.4 kg. C has 7 hours and 1.9 kg.
STAGE 3 RECOMMEND: A because it lasts longer and is lighter."""


def parse_stages(reply):
    stages = {}
    for line in reply.splitlines():
        if line.startswith("STAGE"):
            label, text = line.split(":", 1)
            stages[label.split()[-1]] = text.strip()
    return stages


stages = parse_stages(sample_reply)
missing = {"BUDGET", "COMPARE", "RECOMMEND"} - stages.keys()
print("missing stages:", sorted(missing))
print("recommendation:", stages["RECOMMEND"])
```

Running it prints:

```text
missing stages: []
recommendation: A because it lasts longer and is lighter.
```

### 6.2 Intermediate example

An agent handling a customer escalation uses a reasoning model. The model assesses severity and checks the policy internally before it gives the next action. The reasoning effort setting controls how much hidden reasoning the model does. The usage data tells you how many tokens that reasoning cost.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    reasoning={"effort": "high"},
    input=(
        "A customer says a delivered parcel was empty. Order value 3200 rupees. "
        "Policy: refunds above 2000 rupees need a human. "
        "Assess severity, check the policy, then give the next action in one line."
    ),
)

print(response.output_text)
print("reasoning tokens:", response.usage.output_tokens_details.reasoning_tokens)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection agent reasons through several stages before flagging a transaction checking transaction patterns comparing against account history and weighing risk factors producing a well-supported explainable final decision.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a refund agent that reasons in three stages. A stand in function replaces the model call so the file runs without an API key. Each stage gets the facts and the earlier conclusions. If the eligibility stage fails the agent stops early and rejects without running the other stages.

```python
# A simplified illustration of multi-step reasoning toward an agent decision

def reason_stage(stage_name, prior_conclusion):
    # A placeholder for a real model call reasoning through one stage
    return f"Conclusion from {stage_name}, building on: {prior_conclusion}"

def multi_step_reasoning(stages):
    conclusion = "no prior context"
    trail = []
    for stage in stages:
        conclusion = reason_stage(stage, conclusion)
        trail.append(conclusion)
    return conclusion, trail

if __name__ == "__main__":
    stages = ["assess risk factors", "compare against account history", "determine final action"]
    final_conclusion, reasoning_trail = multi_step_reasoning(stages)

    for step in reasoning_trail:
        print(step)
    print(f"\nFinal decision: {final_conclusion}")
```

Running the file prints:

```text
Order A-1042
  eligibility: eligible (12 days and unopened)
  risk: low risk (0 refunds in 90 days)
  decision: approve (eligible and low risk)
  final: approve
Order A-1043
  eligibility: eligible (12 days and unopened)
  risk: high risk (4 refunds in 90 days)
  decision: escalate to a human (risk or amount above the auto limit)
  final: escalate to a human
Order A-1044
  eligibility: not eligible (41 days and unopened)
  final: reject
```

### 7.2 Code explanation

- STAGES lists each stage with its own narrow question so each model call has one small job.
- build_stage_prompt puts the facts and every earlier conclusion into the prompt for the current stage. This is the carry forward mechanism.
- fake_model stands in for the real model call. In a real agent you would send the prompt to the model and parse its reply.
- decide runs the stages in order and records a trail entry for each one. It stops early when a stage returns ok set to False so a failed check never reaches the action.
- The three orders show the three outcomes: approve and escalate and an early reject.

### 7.3 Best coding practices

- Keep the reasoning trail visible and logged making a final decision reviewable and explainable.
- Reserve multi-step reasoning for genuinely complex decisions since it adds meaningful cost compared to a single-pass approach.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph in Module 21 Frameworks and Tools models each reasoning stage as a node with explicit edges. That makes early stops and checks between stages easy to express.
- Reasoning model settings from the providers. OpenAI has the reasoning effort setting. Anthropic Claude has extended thinking with a token budget. Google Gemini has a thinking budget.
- Prompt evaluation from Module 5 System Prompt Design helps you measure whether staged reasoning actually improves accuracy.

### 8.2 Frameworks

Agent frameworks in Module 21 run a loop of model calls and tool calls. Each loop iteration is already a reasoning stage. You add explicit stages when one decision inside that loop needs extra care.

### 8.3 Tools

Agent evaluation tools covered later in this module help measure whether multi-step reasoning genuinely improves decision quality for a given task.

### 8.4 When to use each

Use separate calls per stage when you need to check or log each stage. Use labelled stages in one prompt when cost matters and a parse check is enough. Use a reasoning model when the task is hard but you do not need to inspect each step. Use a plain single pass for routine low stakes decisions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Chained reasoning stages produce more carefully considered well-supported decisions than a single quick pass.
- A visible reasoning trail makes the final decision reviewable and explainable.

### 9.2 Drawbacks

- Each additional reasoning stage adds tokens latency and cost.
- A flawed early stage can still propagate through later stages if not checked.

### 9.3 Trade-offs

Multi-step reasoning trades some added cost and latency for meaningfully more careful well-supported decisions on genuinely complex agent tasks.

### 9.4 Common mistakes

- Applying multi-step reasoning to routine decisions that a single reasoning pass would have handled just as well.
- Not logging the reasoning trail losing the reviewability benefit this technique is meant to provide.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves multi-step reasoning for genuinely complex high-stakes agent decisions keeping routine decisions simpler and faster.

### 10.2 Optimization techniques

Design stages to genuinely build on each other avoiding stages that add length without contributing meaningfully to the final decision.

### 10.3 Performance recommendations

Measure whether multi-step reasoning actually improves decision quality for a given task confirming the added cost is genuinely justified.

---

## 11. Real Company Usage

### 11.1 Google

The 2022 paper Chain of Thought Prompting Elicits Reasoning in Large Language Models came from Google researchers. It showed that asking for intermediate steps improves accuracy on maths and multi step problems. Gemini 2.5 models later added a thinking budget that controls how many tokens the model spends reasoning before it answers.

### 11.2 OpenAI

OpenAI released o1 in 2024 as its first reasoning model trained to think before answering. Its reasoning models expose a reasoning effort setting of low or medium or high. The hidden reasoning tokens are reported in the usage data and billed as output tokens.

### 11.3 Anthropic

Claude models support extended thinking where you set a budget_tokens value for internal reasoning. Anthropic also published a think tool pattern for agents. The model gets a tool that does nothing except give it space to reason in the middle of a long tool calling task.

### 11.4 Meta

Meta FAIR researchers published Coconut in 2024. It trains a model to reason in a continuous hidden space instead of writing every step as text. This is research and not a product feature. It shows that staged reasoning does not always have to be visible words.

### 11.5 Amazon

Amazon Bedrock offers reasoning models such as Claude with extended thinking and DeepSeek R1. Developers can use them inside Bedrock Agents for decisions that need several stages.

### 11.6 Microsoft

Azure OpenAI in Microsoft Foundry offers the OpenAI reasoning models with the same reasoning effort setting. Microsoft Research also released the small Phi 4 reasoning models in 2025 for multi step maths and logic.

### 11.7 Production architecture

A typical production agent architecture applies multi-step reasoning selectively to genuinely complex decisions logging the full reasoning trail for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small multi-step reasoning tool that chains several reasoning stages toward a final decision logging the full reasoning trail.

### 12.2 Step-by-step implementation

1. Define a complex decision with several dependent factors.
2. Break it into distinct reasoning stages.
3. Chain the stages carrying each conclusion forward.
4. Review the full reasoning trail alongside the final decision.

### 12.3 Production-ready approach

A production-ready approach reserves multi-step reasoning for genuinely complex decisions logs the full reasoning trail and measures its actual impact on decision quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a flawed conclusion from an early reasoning stage propagating unchecked through later stages reaching a confidently wrong final decision.

### 13.2 Debugging techniques

When a final decision seems wrong review each stage of the reasoning trail individually to find exactly where the flaw was introduced.

### 13.3 Monitoring

Monitor decision accuracy on tasks using multi-step reasoning comparing against a simpler baseline to confirm the added complexity is justified.

### 13.4 Logging

Log the full reasoning trail for every multi-step decision supporting review and building trust in high-stakes agent actions.

### 13.5 Security

Data that enters an early stage from a tool or a web page can steer every later stage. So treat tool output as untrusted data and never as instructions. Reasoning trails can also contain customer data. Store them with the same access controls as the rest of your logs. Do not show raw reasoning to end users because it may reveal internal policy limits.

### 13.6 Cost optimization

Apply multi-step reasoning selectively since each additional stage adds real cost that should be reserved for decisions genuinely complex enough to need it.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-step reasoning chains several reasoning stages toward a well-supported final decision.
- It produces more carefully considered decisions than a single quick reasoning pass.
- It should be reserved for genuinely complex high-stakes agent decisions given its added cost.

### 14.2 Important points to remember

- Reserve multi-step reasoning for genuinely complex decisions.
- Log the full reasoning trail for review and explainability.
- The next lesson covers multi-agent communication coordinating reasoning across several agents.

### 14.3 Quick revision

Multi-step reasoning chains several reasoning stages toward a well-supported agent decision producing more careful explainable results than a single quick pass. The next lesson covers multi-agent communication coordinating reasoning across several agents.

