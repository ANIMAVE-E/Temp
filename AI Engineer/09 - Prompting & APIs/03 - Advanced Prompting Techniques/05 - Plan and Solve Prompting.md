# Plan and Solve Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/plan-and-solve-prompting

The previous lesson covered ReAct interleaving reasoning with real actions. This lesson covers plan and solve prompting a technique that separates planning from execution: writing out a full plan before doing any of the actual work.

![A complex task given directly compared with a full plan written out before any execution resulting in the plan executed step by step to completion](../images/plan-and-solve-prompting/1785879999208-652814682.png)

*This is exactly what plan and solve prompting does: writing out a complete plan first then executing it step by step to completion.*

---

## 1. Introduction

### 1.1 What is it?

Plan and solve prompting means asking a model to first write out a plan for a task and only then carry out that plan step by step. The name comes from the 2023 paper "Plan-and-Solve Prompting: Improving Zero-Shot Chain-of-Thought Reasoning by Large Language Models" by Wang and colleagues. It replaces the plain "Let's think step by step" trigger with one that asks for a plan first.

### 1.2 Why does it exist?

Plan and solve prompting exists because zero-shot chain of thought still makes three common kinds of mistakes. It makes calculation errors. It skips steps. It misreads the question. The paper found that asking for a plan first cut the missing step errors in particular. The same idea scales up to long tasks like reports where a section can easily be forgotten when the model writes everything in one pass.

### 1.3 Why should you learn it?

This separation of planning from execution is a valuable technique for reducing missed steps on genuinely complex multi-part tasks.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone planning a big move writes out a full checklist before starting rather than figuring out each next step only as they go. Plan and solve prompting has a model work the same way on a complex task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's report generation tool sometimes skipped required sections on complex requests. Prompting it to first write a plan listing every required section then fill them in fixed the missed sections.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Planning prompts covered later in this category under agent prompting build directly on this same idea applied specifically to AI agents managing multi-step tasks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Plan and solve | Writing a complete plan before executing any part of a task |
| Planning phase | The stage where the full approach gets laid out before any real work happens |
| Execution phase | The stage where each planned step actually gets carried out |

### 3.2 Fundamental principles

Chain of thought reasons and solves in one continuous pass. Plan and solve instead plans the whole approach first then executes it.

![Chain of thought reasoning and solving in one continuous pass compared with plan and solve planning the whole approach first then executing it](../images/plan-and-solve-prompting/1785880001283-538984729.png)

*This comparison shows exactly what plan and solve adds over plain chain of thought: a distinct planning phase before any execution begins.*

### 3.3 Important components

- An explicit plan listing out every step needed before any work starts.
- A clear separation between planning and execution phases.
- Sequential execution following the plan's steps in the order laid out.

### 3.4 The PS and PS+ triggers

The paper tested two zero-shot trigger sentences. Both go after the question in the same place where you would put "Let's think step by step".

| Name | Trigger text | What it adds |
|---|---|---|
| PS | Let's first understand the problem and devise a plan to solve the problem. Then let's carry out the plan and solve the problem step by step. | A plan before the reasoning |
| PS+ | Adds instructions to extract relevant variables and their numbers calculate intermediate variables and pay attention to correct calculation and common sense | Fewer calculation and missing variable errors |

On arithmetic benchmarks PS+ beat zero-shot CoT by a clear margin and came close to few-shot CoT without needing any worked examples.

### 3.5 Plan and execute in agents

In agent systems the same idea becomes two separate calls. A planner call returns a numbered list of steps. An executor then runs each step one at a time often using tools and can ask the planner to revise the plan when a step fails. This differs from ReAct where the model decides only the next step each turn. Planning ahead costs one extra call but makes long tasks easier to track and review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Understand the full task.
> - Write out a complete plan before solving.
> - Execute each planned step in order.
> - A final result gets assembled from every completed step.

### 4.2 Internal processing

Why does a plan help? When the model writes a plan first every later token is generated with that plan already in the context. Each step of the solution can look back at the plan and see what comes next. Without a plan the model decides the next step only from the reasoning so far which makes it easier to drift or to forget a part of the question. A written plan also gives your code something concrete to check against.

![Understanding the full task writing out a complete plan before solving executing each planned step in order final result assembled from every completed step](../images/plan-and-solve-prompting/1785880003602-20052573.png)

*This flow is exactly the discipline behind plan and solve prompting separating the thinking about what to do from actually doing it.*

### 4.3 Data flow

Plan and solve helps most for tasks with many dependent sub-steps tasks prone to missing a step and long complex multi-part requests. In a two call setup the data flows from the task to the planner which returns a numbered plan. The plan is stored and passed to the executor with each step. A final check compares the steps that were carried out with the steps that were planned.

![Tasks where plan and solve helps most including tasks with many dependent sub-steps tasks prone to missing a step and long complex multi-part requests](../images/plan-and-solve-prompting/1785880006083-587805641.png)

*Recognizing these situations is exactly what tells you when an explicit upfront plan is worth the extra structure.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application facing a complex multi-part task uses a planning step to produce an explicit ordered plan. An execution step then follows the plan in order producing a complete well-organized final result.

![An application facing a complex multi-part task planning step producing an explicit ordered plan execution step following the plan in order complete well-organized final result produced](../images/plan-and-solve-prompting/1785880008150-118379182.png)

*This end-to-end view is exactly how plan and solve prompting structures a complex task into two clear manageable phases.*

### 5.2 Component interaction

- The next lesson covers step-by-step prompting a lighter-weight way to encourage ordered execution.
- This connects directly to ReAct covered in the previous lesson since a ReAct loop can be guided by a plan produced this way.
- It also connects to planning prompts covered later in this category as the agent-specific application of this same technique.

### 5.3 Scalability considerations

The extra planning step adds some upfront cost but can save cost overall by reducing the need to backtrack and fix missed or misordered steps.

### 5.4 Where it fits in production

Production systems handling genuinely complex multi-part generation tasks like full reports or long documents commonly rely on an explicit planning phase.

---

## 6. Examples

### 6.1 Beginner example

Adding the PS trigger to a word problem such as "Riya buys 3 notebooks at 45 rupees each and 2 pens at 20 rupees each and pays with 500 rupees. How much change does she get?" The model first lists the steps cost of notebooks cost of pens total and change and then works through them to get 325 rupees.

### 6.2 Intermediate example

Asking a model to plan the sections of a monthly sales report first and then write each section in a separate call. Your code checks that every planned section heading appears in the final report before it is sent.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A document generation tool first produces an explicit outline plan for a long report then writes each section according to that plan meaningfully reducing missing sections compared to writing the whole report in one pass.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds a PS+ prompt for a word problem. It then parses a numbered plan and checks an execution against it. In the sample execution the model skipped step 3 and so its answer of 365 rupees is wrong. The correct answer is 500 - (135 + 40) = 325 rupees. The checker spots the skipped step automatically.

```python
import re

PS_TRIGGER = (
    "Let's first understand the problem and devise a plan to solve the problem. "
    "Then, let's carry out the plan and solve the problem step by step."
)

PS_PLUS_TRIGGER = (
    "Let's first understand the problem, extract relevant variables and their "
    "corresponding numerals, and devise a complete plan. Then, let's carry out the "
    "plan, calculate intermediate variables (pay attention to correct numerical "
    "calculation and commonsense), solve the problem step by step, and show the answer."
)


def build_prompt(question, plus=False):
    trigger = PS_PLUS_TRIGGER if plus else PS_TRIGGER
    return f"Q: {question}\nA: {trigger}"


def parse_plan(text):
    return re.findall(r"^Step (\d+):", text, re.MULTILINE)


def missing_steps(plan_text, execution_text):
    planned = parse_plan(plan_text)
    done = set(parse_plan(execution_text))
    return [n for n in planned if n not in done]


if __name__ == "__main__":
    question = (
        "Riya buys 3 notebooks at 45 rupees each and 2 pens at 20 rupees each. "
        "She pays with a 500 rupee note. How much change does she get?"
    )
    print(build_prompt(question, plus=True))
    print()

    plan = """Step 1: Find the cost of the notebooks.
Step 2: Find the cost of the pens.
Step 3: Add the two costs.
Step 4: Subtract the total from 500."""

    execution = """Step 1: 3 x 45 = 135 rupees.
Step 2: 2 x 20 = 40 rupees.
Step 4: 500 - 135 = 365 rupees."""

    print("Planned steps:", parse_plan(plan))
    print("Missing in execution:", missing_steps(plan, execution))

```

Running it prints the following output.

```text
Q: Riya buys 3 notebooks at 45 rupees each and 2 pens at 20 rupees each. She pays with a 500 rupee note. How much change does she get?
A: Let's first understand the problem, extract relevant variables and their corresponding numerals, and devise a complete plan. Then, let's carry out the plan, calculate intermediate variables (pay attention to correct numerical calculation and commonsense), solve the problem step by step, and show the answer.

Planned steps: ['1', '2', '3', '4']
Missing in execution: ['3']
```

### 7.2 Code explanation

- PS_TRIGGER and PS_PLUS_TRIGGER hold the two trigger sentences from the paper. build_prompt puts the chosen one after the question.
- parse_plan finds every line that starts with "Step n:" and returns the step numbers.
- missing_steps compares the planned step numbers with the ones that appear in the execution.
- Step 3 was planned but never carried out so the checker reports it. This is exactly the missing step error the technique is meant to reduce and it shows why you should still verify the output.

### 7.3 Best coding practices

- Ask for the plan to be clearly separated from the execution making it easy to verify completeness afterward.
- Validate that every planned step actually appears in the final execution before treating the task as complete.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph which has a well known plan and execute pattern with a planner node an executor node and a replanner node.
- LangChain prompt templates for keeping the PS and PS+ trigger text in one place and reusing it across tasks.

### 8.2 Frameworks

DSPy lets you write the planner and the executor as two separate modules each with its own signature so they can be tested and tuned separately.

### 8.3 Tools

Prompt evaluation tools covered later in this category help measure whether plan and solve actually reduces missed steps compared to a direct approach.

### 8.4 When to use each

Use plan and solve for genuinely complex multi-part tasks. Use plain chain of thought for simpler tasks where an explicit plan adds unnecessary overhead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An explicit plan reduces the risk of missing a required step on complex multi-part tasks.
- The separated plan is easier for a human to review and verify before execution proceeds.

### 9.2 Drawbacks

- The extra planning step adds tokens and time compared to a direct approach.
- A flawed initial plan can still lead execution astray even if every planned step gets completed.

### 9.3 Trade-offs

Plan and solve trades some extra upfront cost for meaningfully better completeness and organization on genuinely complex tasks.

### 9.4 Common mistakes

- Applying plan and solve to simple single-step tasks where it adds unnecessary overhead.
- Not verifying that execution actually followed every step laid out in the plan.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves plan and solve for genuinely complex multi-part tasks where completeness matters most.

### 10.2 Optimization techniques

Ask for a numbered plan making it straightforward to programmatically verify every step got addressed during execution.

### 10.3 Performance recommendations

Review the quality of generated plans themselves since a flawed plan undermines the benefit of this technique even with perfect execution.

---

## 11. Real Company Usage

### 11.1 Google

Google's research on least to most prompting which you will see in a later lesson in this module also splits a problem into parts before solving them which is a close cousin of plan and solve.

### 11.2 OpenAI

OpenAI's guide on building agents describes breaking complex work into smaller steps and many agent examples ask the model for a plan before acting.

### 11.3 Meta

Plan and solve prompts work with open models such as Llama since they need no special API. Only the trigger text changes.

### 11.4 Research

The original plan and solve paper was published at ACL 2023 and its code and prompts are public on GitHub so you can reproduce the benchmark results yourself.

### 11.5 Amazon

On Amazon Bedrock planning is done in application code or by the Bedrock Agents orchestration which breaks a request into steps before calling actions.

### 11.6 Microsoft

Microsoft's Semantic Kernel has had planner components that turn a goal into a sequence of function calls which is the plan and execute idea applied to tools.

### 11.7 Production architecture

A typical production architecture separates a planning stage from an execution stage for any genuinely complex multi-part generation task.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small report generator that first produces an explicit plan of sections then generates content for each section according to that plan.

### 12.2 Step-by-step implementation

1. Write a prompt asking for a plan listing report sections.
2. Write a second step generating content for each planned section.
3. Compare completeness against a version that skips the planning step.
4. Verify every planned section actually appears in the final result.

### 12.3 Production-ready approach

A production-ready approach separates planning from execution for complex tasks verifies plan completeness programmatically and validates execution against the plan.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is execution silently skipping a step from the plan producing an incomplete final result despite a good plan.

### 13.2 Debugging techniques

When a final result is missing something compare it against the original plan to check whether a specific planned step was skipped during execution.

### 13.3 Monitoring

Monitor how often generated plans are actually followed completely since a rising rate of skipped steps signals a problem worth investigating.

### 13.4 Logging

Log both the generated plan and the final execution making it easy to verify completeness after the fact.

### 13.5 Security

Review generated plans for tasks involving real actions since a flawed plan could lead to unintended or unsafe steps being executed.

### 13.6 Cost optimization

Weigh the extra cost of the planning step against the value of avoiding missed steps especially for high-value complex tasks.

---

## 14. Summary

### 14.1 Key takeaways

- Plan and solve prompting separates writing a full plan from actually executing it.
- It reduces the risk of missing steps on genuinely complex multi-part tasks.
- The extra planning step adds some cost so it should be reserved for tasks that genuinely benefit.

### 14.2 Important points to remember

- Ask for a numbered explicit plan before execution begins.
- Verify execution actually followed every step in the plan.
- The next lesson covers step-by-step prompting a lighter-weight way to encourage ordered execution.

### 14.3 Quick revision

Plan and solve prompting writes a complete plan before executing any of it reducing missed steps on genuinely complex multi-part tasks. The next lesson covers step-by-step prompting a lighter-weight way to encourage ordered execution.

