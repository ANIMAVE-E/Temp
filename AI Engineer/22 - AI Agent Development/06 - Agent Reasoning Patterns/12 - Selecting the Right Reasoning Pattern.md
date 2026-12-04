# Selecting the Right Reasoning Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-selecting-the-right-reasoning-pattern

By now you have seen many reasoning patterns. Each one solves a real problem. Each one also adds model calls and code and new ways to fail. A common mistake is to fall in love with one pattern and use it everywhere. Another is to stack every pattern into one agent to feel safe. Choosing well means starting simple and adding a pattern only when the task truly needs it.

![Start with one model call and ask what goes wrong. Wrong numbers or old facts lead to Tool Augmented reasoning. An unclear next step leads to ReAct. A long task that loses track leads to Plan and Execute. Missed rules lead to Reflection or a Critic. Quality below target leads to Evaluator Optimizer. Mixed kinds of requests lead to Routing. Changing choices lead to Structured Decisions. Too slow or costly leads to a Cascade](../images/aad-selecting-the-right-reasoning-pattern/overview.png)

*Begin with the simplest thing. Let each real problem point to the pattern that fixes it.*

This lesson gives you a practical way to pick patterns for a task and to combine them. You will see the signals that point to each pattern and the order in which patterns stack inside one agent. You will also build a small selector in Python that maps task needs to patterns.

---

## 1. Understanding Pattern Selection

Selecting a pattern is an engineering decision like choosing a database. A few ideas guide it.

- **Task needs:** The features of a task that matter. Does each step depend on the last one? Must the output meet rules?
- **Starting point:** One model call with good instructions. Many tasks never need more.
- **Failure signal:** A problem you actually see in testing such as wrong numbers or inconsistent choices.
- **Pattern cost:** The extra model calls and time and code that a pattern brings.
- **Combination:** Several patterns working together in one agent. Each one handles a different need.

> 💡 **Think of It Like This**
> 
> Think of a cook in a Karimnagar home preparing lunch. Dal goes in the pressure cooker. Rotis go on the tawa and pakoras go in the kadai. Cucumber salad needs no cooking at all.
> 
> A new cook who uses the pressure cooker for everything ends up with soggy rotis and burnt pakoras. Using every vessel for every dish would be just as silly.
> 
> **The dishes are the tasks. The vessels are the reasoning patterns. The salad is the task that needs only one plain model call. A good cook looks at each dish and picks the vessel it needs.**

---

## 2. A Real Story: One Pattern for Eight Agents

Cooperative banks in Telangana serve lakhs of farmers and small traders. Many are now adding agents to help their small teams.

### 2.1 The Setup

Swapna Rao leads a small technology team at a district cooperative bank in Karimnagar. In one year they built eight agents. The list included a member helpline and a monthly overdue report and a gold loan document checker. There was also an insurer choice helper and an EMI explainer. The last three were an SMS writer for the annual meeting and a plain question to SQL tool and a branch timings reply.

### 2.2 What Went Wrong

The team had learned ReAct first and used it for every agent with the same large model. The helpline took six seconds even for branch timings. The overdue report for forty branches crashed halfway and began again from the first branch. The gold loan checker approved documents with mistakes it had made itself. The insurer helper gave different answers on different days.

### 2.3 Matching Each Agent to Its Needs

Swapna listed what each task really needed. She then picked the pattern that answers each need and kept the simplest option where nothing more was needed.

![Comparison of using ReAct for all eight agents with slow helpline replies and a report that restarted and a checker that approved its own mistakes against choosing a pattern for each agent such as routing for the helpline and a separate critic for gold loan documents and a plain model call where nothing more is needed](../images/aad-selecting-the-right-reasoning-pattern/bank-compare.png)

*ReAct is a good pattern. It was simply the wrong one for most of these jobs.*

> 💡 **Step by Step**
> 
> - List the needs of each task in plain words.
> - The helpline gets many kinds of requests under a tight deadline. Routing and a cascade fit.
> - The overdue report has many known steps and needs exact sums. Plan and Execute with tools fits.
> - Gold loan checks have strict rules with real money at stake. A separate critic fits.
> - The insurer choice must come out the same every time. A structured decision fits.
> - The EMI question depends on what each lookup finds and needs exact maths. ReAct with tools fits.
> - The annual meeting SMS must fit one message and its quality can be scored. Evaluator Optimizer fits.
> - The SQL tool gets real error messages back from the database. ReAct with Self Correction fits.
> - Branch timings need nothing special. One model call with the timings in the prompt is enough.

---

## 3. Start Simple

The safest way to choose is to begin with a single call to the model and watch what goes wrong. Each kind of failure points to a pattern.

This is also the advice in public guides from model providers. Anthropic's Building Effective Agents guide recommends finding the simplest solution first and adding agentic patterns only when they clearly improve results. Its list of workflows includes routing and evaluator optimizer which you met earlier in this module.

| What You See | Pattern That Fixes It | Lesson |
|---|---|---|
| Wrong sums or dates or old facts | Tool Augmented | **Tool-Augmented Reasoning** |
| The agent cannot know the next step in advance | ReAct | **ReAct: Reasoning and Acting** |
| Long runs lose track or restart from zero | Plan and Execute | **Plan-and-Execute Pattern** |
| Outputs miss required items | Reflection | **Reflection Pattern** |
| Errors from real systems go unfixed | Self Correction | **Self-Correction** |
| Self checks are too kind | Generator and Critic | **Generator and Critic Pattern** |
| Quality could be measurably better | Evaluator Optimizer | **Evaluator-Optimizer Pattern** |
| Very different requests share one prompt | Routing | **Routing Pattern** |
| The same choice comes out differently | Structured Decision | **Structured Decision-Making** |
| Replies are too slow or too costly | Cascade | **Reasoning Under Constraints** |

> **Golden Rule**
> 
> Add a pattern only to fix a problem you have actually seen. Every pattern has a cost in calls and time and code.

---

## 4. Combining Patterns

Real agents often need more than one pattern. They stack in a natural order from the outside in.

![A member message goes to routing which picks the handler. The handler runs a ReAct loop with tools. Reflection then checks the reply before it goes out](../images/aad-selecting-the-right-reasoning-pattern/stack.png)

*Routing on the outside. Reasoning with tools in the middle. Checks at the end.*

- **Outside layer:** Routing and the cascade decide where a request goes and how much reasoning it gets.
- **Middle layer:** ReAct or Plan and Execute does the main work. Tools supply exact numbers and facts inside it.
- **Final layer:** Reflection or a critic or an evaluator checks the output before it leaves.
- **Decisions inside any layer:** A structured decision can sit wherever the agent must choose between options.

Each layer must earn its place. If removing a layer changes nothing in your tests then remove it. Fewer layers mean faster replies and fewer things to debug.

To judge whether a layer is worth it you need a rough idea of what each pattern costs. The numbers below are typical model calls per request. Your own logs will give the real figures.

| Pattern | Extra Model Calls | Main Cost to Watch |
|---|---|---|
| One model call | None | Nothing extra |
| Routing | One small call or none with rules | A misroute sends work to the wrong handler |
| Cascade | Zero to the full ladder | Worst case is the sum of all levels |
| Tool Augmented | One call per tool round | Tool latency and tool errors |
| ReAct | One call per step and no fixed end | Needs a step limit or it can loop |
| Plan and Execute | One planning call plus one per step | Replanning when a step fails |
| Reflection | One or two review calls | Self review misses its own blind spots |
| Generator and Critic | One critic call per round | Rounds multiply cost and time |
| Evaluator Optimizer | Two calls per round for several rounds | The most expensive loop here |
| Structured Decision | One extraction call per option | Scoring itself is free code |

---

## 5. Questions to Ask About Any Task

Before writing any code ask these questions about the task. The answers point to the patterns.

- **Can I list the steps now?** Yes and many steps points to Plan and Execute. No points to ReAct.
- **Does the answer need exact numbers or current facts?** Yes points to tools.
- **Must the output meet rules?** Yes points to Reflection and a separate critic if the stakes are high.
- **Is there a real error signal?** Yes points to Self Correction.
- **Can quality be scored?** Yes points to Evaluator Optimizer.
- **Do very different requests arrive together?** Yes points to Routing.
- **Is the agent choosing between options?** Yes points to a Structured Decision.
- **Are time or money tight?** Yes points to a Cascade.

---

## 6. Build a Pattern Selector in Python

This example lists the needs of the eight bank tasks. A small set of rules maps each need to a pattern. It also counts how many needs ReAct alone would leave open.

### 6.1 The Full Code

```python
RULES = [
    ("many_request_kinds", "Routing", "requests of very different kinds arrive in one place"),
    ("tight_deadline", "Cascade under constraints", "replies must be fast and cheap"),
    ("steps_known_and_many", "Plan and Execute", "the steps are known and there are many of them"),
    ("next_step_depends_on_result", "ReAct", "each step depends on what the last one found"),
    ("real_feedback", "Self Correction", "errors and checks from a real system say what is wrong"),
    ("high_stakes_rules", "Generator and Critic", "rules matter and a separate checker is needed"),
    ("rules_to_meet", "Reflection", "the output must meet a checklist"),
    ("quality_score", "Evaluator Optimizer", "quality can be scored and pushed to a target"),
    ("choose_between_options", "Structured Decision", "the same choice must come out the same every time"),
    ("exact_numbers", "Tool Augmented", "the answer needs exact sums or dates or fresh facts"),
]

TASKS = {
    "Member helpline": {"many_request_kinds", "tight_deadline"},
    "Overdue report for 40 branches": {"steps_known_and_many", "exact_numbers"},
    "Gold loan document check": {"high_stakes_rules", "rules_to_meet"},
    "Crop insurance partner choice": {"choose_between_options"},
    "Why did my EMI change": {"next_step_depends_on_result", "exact_numbers"},
    "AGM notice as one SMS": {"quality_score"},
    "Plain questions to SQL on loan data": {"next_step_depends_on_result", "real_feedback"},
    "Branch timings reply": set(),
}


def select(features):
    picks = []
    for feature, pattern, reason in RULES:
        if feature in features:
            if pattern == "Reflection" and "Generator and Critic" in [p for p, _ in picks]:
                continue
            picks.append((pattern, reason))
    return picks or [("One model call", "nothing about the task needs more")]


left_open = 0
for task, features in TASKS.items():
    print(task)
    for pattern, reason in select(features):
        print(f"    {pattern:<26} because {reason}")
    missed = sorted(features - {"next_step_depends_on_result"})
    left_open += len(missed)
    if not features:
        print("    ReAct alone would be far more than this task needs")
    elif missed:
        print(f"    ReAct alone leaves {len(missed)} need{'s' if len(missed) > 1 else ''} open")
print(f"\nReAct for every agent leaves {left_open} needs open across {len(TASKS)} tasks. The chosen patterns cover them all")
```

### 6.2 What You Will See

Save the file as `pattern_selector.py` and run `python pattern_selector.py`.

```text
Member helpline
    Routing                    because requests of very different kinds arrive in one place
    Cascade under constraints  because replies must be fast and cheap
    ReAct alone leaves 2 needs open
Overdue report for 40 branches
    Plan and Execute           because the steps are known and there are many of them
    Tool Augmented             because the answer needs exact sums or dates or fresh facts
    ReAct alone leaves 2 needs open
Gold loan document check
    Generator and Critic       because rules matter and a separate checker is needed
    ReAct alone leaves 2 needs open
Crop insurance partner choice
    Structured Decision        because the same choice must come out the same every time
    ReAct alone leaves 1 need open
Why did my EMI change
    ReAct                      because each step depends on what the last one found
    Tool Augmented             because the answer needs exact sums or dates or fresh facts
    ReAct alone leaves 1 need open
AGM notice as one SMS
    Evaluator Optimizer        because quality can be scored and pushed to a target
    ReAct alone leaves 1 need open
Plain questions to SQL on loan data
    ReAct                      because each step depends on what the last one found
    Self Correction            because errors and checks from a real system say what is wrong
    ReAct alone leaves 1 need open
Branch timings reply
    One model call             because nothing about the task needs more
    ReAct alone would be far more than this task needs

ReAct for every agent leaves 10 needs open across 8 tasks. The chosen patterns cover them all
```

### 6.3 How the Code Works

1. **RULES.** Pairs each task need with the pattern that answers it and a short reason.
2. **TASKS.** Lists the needs of each of the eight bank agents. Branch timings has none.
3. **select.** Picks every pattern whose need appears. It skips Reflection when a separate critic already covers the rules. With no needs it picks a single call.
4. **The main loop.** Prints the picks and counts the needs that ReAct by itself does not answer.

### 6.4 Try These Changes Yourself

1. Add `tight_deadline` to the EMI task and see the cascade join ReAct and tools.
2. Add a new task for reading land records that needs exact numbers and has rules to meet.
3. Remove the line that skips Reflection and decide whether the gold loan task needs both checks.

---

## 7. Common Mistakes

Pattern selection goes wrong in two opposite directions. Too little structure or far too much.

### 7.1 Mistakes Teams Make

- Using the first pattern the team learned for every agent.
- Stacking every pattern into one agent before any problem is seen.
- Adding a critic and a reflection step that check the same thing.
- Keeping a layer that tests show makes no difference.
- Choosing patterns from a blog post instead of from the task's own needs.
- Forgetting that a single call with good instructions is a valid choice.

> **Golden Rule**
> 
> Remove any pattern that your tests show is not helping. Simpler agents are faster and cheaper and easier to fix.

---

## 8. Interview Questions

Interviewers often describe a system and ask which patterns it needs. These answers show the thinking they expect.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you pick a reasoning pattern? | Begin with the simplest version and add the pattern that fixes each problem you see. |
| When is ReAct the right choice? | When each step depends on what the last one found. |
| When would you combine patterns? | When a task has several needs. Routing outside and reasoning inside and checks at the end. |
| What is the cost of adding a pattern? | More model calls and slower replies and more code to debug. |
| Is a single call ever enough? | Yes. Many simple tasks need nothing more. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Begin simple and add patterns only for problems you see.
- Each kind of failure points to a specific pattern.
- Patterns stack from routing outside to checks at the end.
- Every layer must earn its place in tests.
- The simplest option is valid and is often the best choice.

### 9.2 What Comes Next

Even with the right pattern reasoning still fails in familiar ways. The next lesson **Common Reasoning Failures** shows how to spot and catch them.

