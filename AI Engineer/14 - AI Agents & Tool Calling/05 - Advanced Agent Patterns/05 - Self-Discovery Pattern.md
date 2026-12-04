# Self-Discovery Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/self-discovery-pattern

The previous lesson covered the critic pattern having a separate agent evaluate another's output. This lesson covers the self-discovery pattern where an agent works out its own reasoning strategy for a task rather than following one fixed predefined approach.

![A new unfamiliar task handled by the self-discovery pattern having the agent work out its own approach first resulting in the agent solving the task using a strategy it composed itself](../images/self-discovery-pattern/1785917288018-102416782.png)

*This is exactly what the self-discovery pattern does: having an agent work out and compose its own strategy before solving an unfamiliar task.*

---

## 1. Introduction

### 1.1 What is it?

The self-discovery pattern has an agent select and compose its own reasoning strategy from general building blocks tailored to the specific task at hand rather than following one fixed approach.

The pattern comes from the 2024 paper SELF-DISCOVER: Large Language Models Self-Compose Reasoning Structures by researchers at Google DeepMind and the University of Southern California. The model starts from a list of general reasoning modules such as break the problem into parts or question the assumptions. It picks the useful ones and rewrites them for the task. It then turns them into a step by step reasoning structure in JSON. That structure is built once for a type of task and then reused to solve every instance of it.

### 1.2 Why does it exist?

The self-discovery pattern exists because a single fixed strategy does not fit every task well. Chain of thought tells the model to think step by step but does not say which steps. A maths word problem needs careful arithmetic tracking. A planning question needs options compared against constraints. A causal question needs assumptions checked. Letting the model compose the right mix up front gives its reasoning a shape that suits the task.

### 1.3 Why should you learn it?

This builds on the plan-and-execute pattern from the Single-Agent Patterns module. There the agent plans what actions to take for one task. Here the agent plans how to reason for a whole family of tasks. It also gives you a cheap alternative to running many samples and voting because the extra work happens once per task type rather than once per question.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An experienced problem solver who picks the right combination of techniques for a new unfamiliar problem rather than always using the same method regardless of fit works the way the self-discovery pattern lets an agent work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent used the same fixed reasoning approach for every task performing poorly on unusual ones. Letting the agent compose its own strategy from general reasoning modules improved performance on varied unfamiliar tasks significantly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The critic pattern covered in the previous lesson evaluates output after the fact. The self-discovery pattern instead shapes how an agent approaches a task from the very start before any output is produced.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reasoning module | A general-purpose thinking instruction such as break the problem into parts or list the key assumptions. The paper used 39 of them |
| SELECT | The step where the model picks the modules that are useful for this kind of task |
| ADAPT | The step where the model rewrites each selected module in the language of the task |
| IMPLEMENT | The step where the model turns the adapted modules into a step by step plan in a key value JSON format |
| Reasoning structure | The JSON plan produced by IMPLEMENT. Its keys are steps and its values are filled in while solving |
| Stage 1 and Stage 2 | Stage 1 discovers the structure once per task type. Stage 2 follows it for each individual task instance |

### 3.2 Fundamental principles

A fixed prompt strategy always follows the same predefined approach. The self-discovery pattern instead composes a new approach suited to this specific kind of task.

Two ideas make it work. First the reasoning plan is written as JSON with empty values. Filling in named fields keeps the model from skipping steps in a way free text does not. Second discovery is separated from solving. The structure is built from a few example tasks and then reused so its cost is spread over many questions.

![Fixed prompt strategy always following the same predefined approach compared with the self-discovery pattern composing a new approach suited to this specific task](../images/self-discovery-pattern/1785917291271-923248113.png)

*This comparison shows exactly what makes the self-discovery pattern flexible: a custom strategy instead of one fixed approach applied everywhere.*

### 3.3 Important components

- A library of seed reasoning modules written in general language.
- A SELECT prompt that chooses the modules that fit the task type.
- An ADAPT prompt that rewrites the chosen modules for the task.
- An IMPLEMENT prompt that outputs the reasoning structure as JSON.
- A cache that stores one structure per task type so it is not rebuilt for every question.
- A solve prompt that gives the model the structure and the task and asks it to fill every field before answering.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Stage 1 starts with a few example tasks of one type and the list of seed reasoning modules.
> - SELECT: the model picks the modules useful for this task type.
> - ADAPT: the model rewrites each picked module so it speaks the language of the task.
> - IMPLEMENT: the model turns the adapted modules into a JSON reasoning structure with empty values.
> - The structure is stored for this task type.
> - Stage 2 runs for each new task: the model receives the structure and the task fills every field and gives the final answer.

### 4.2 Internal processing

Stage 1 is three short LLM calls and each one feeds the next. The output of SELECT is a short list of module texts. ADAPT turns that list into task specific instructions. IMPLEMENT turns those instructions into a JSON skeleton. Stage 2 is one LLM call per task instance. The model is told to follow the structure and fill in each value. So after the first discovery each question costs about the same as a single chain of thought call.

![Agent reviewing a library of general reasoning modules agent selecting the modules best suited to this specific task agent composing those modules into a custom strategy agent following that self-composed strategy to solve the task](../images/self-discovery-pattern/1785917293069-440330687.png)

*This flow is exactly the practical process behind an agent composing and following its own reasoning strategy.*

### 4.3 Data flow

Data flows from generic to specific. Seed modules plus example tasks go into SELECT. The selected module texts go into ADAPT. The adapted instructions go into IMPLEMENT which returns the JSON structure. In Stage 2 the structure plus one concrete task goes in and a filled structure plus the final answer comes out. Logging the structure alongside the answer lets you see exactly how the model reasoned.

![Core components of self-discovery pattern including reasoning modules general-purpose building blocks like break down or compare selection step choosing which modules fit this task and composition step arranging selected modules into a working strategy](../images/self-discovery-pattern/1785917294957-811407724.png)

*Recognizing these components together is exactly what a developer needs to implement the self-discovery pattern.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent facing a genuinely novel or unfamiliar task selects and composes reasoning modules into a custom strategy. It follows that self-composed strategy step by step solving the task using an approach suited specifically to its own demands.

![An agent facing a genuinely novel or unfamiliar task agent selecting and composing reasoning modules into a custom strategy agent following its self-composed strategy step by step task solved using an approach suited specifically to its own demands](../images/self-discovery-pattern/1785917296787-767949996.png)

*This end-to-end view is exactly how the self-discovery pattern fits into a real agent facing a genuinely novel task.*

### 5.2 Component interaction

- A task classifier or router decides the task type of an incoming question.
- The controller looks up the reasoning structure for that type in the cache. On a miss it runs SELECT ADAPT and IMPLEMENT on a few stored examples of that type.
- The solver call receives the structure and the question and returns the filled structure and answer.
- A validator checks the output is valid JSON with every key filled before the answer is used.
- Structures are versioned so a structure that performs badly in evaluation can be rebuilt without touching the rest of the system.

### 5.3 Scalability considerations

Because Stage 1 runs once per task type the pattern is cheap at scale. The SELF-DISCOVER paper reported that it beat chain of thought with self-consistency on several benchmarks while needing 10 to 40 times fewer inference calls. The main scaling work is keeping the set of task types and their cached structures tidy as new kinds of questions appear.

### 5.4 Where it fits in production

Production applications use the self-discovery pattern for genuinely varied or unpredictable tasks where one fixed reasoning approach would perform inconsistently.

---

## 6. Examples

### 6.1 Beginner example

An agent choosing between a break-it-down module and a compare-options module based on the type of question asked. A keyword rule stands in for the SELECT call.

```python
MODULES = {
    "break_down": "Split the problem into smaller steps and solve them in order.",
    "compare_options": "List the options and compare them on the same criteria.",
}

def select_module(question):
    q = question.lower()
    if " or " in q or "which" in q or "better" in q:
        return "compare_options"
    return "break_down"

for question in ["Which is better for a startup, Postgres or MongoDB?",
                 "How many minutes are there in 3 weeks?"]:
    module = select_module(question)
    print(f"{question}\n  -> {module}: {MODULES[module]}")
```

Output:

```text
Which is better for a startup, Postgres or MongoDB?
  -> compare_options: List the options and compare them on the same criteria.
How many minutes are there in 3 weeks?
  -> break_down: Split the problem into smaller steps and solve them in order.
```

### 6.2 Intermediate example

An agent following an adapted reasoning plan for a cost estimation task. The three generic modules have already been adapted. The JSON structure has one key per step and the solver fills each value for a concrete instance. Here plain arithmetic does what the Stage 2 LLM call would do. The prices are example numbers.

```python
import json

ADAPTED = [
    "List assumptions: chats per day, turns per chat, tokens per turn, price per million tokens.",
    "Split the bill into input tokens and output tokens and cost each separately.",
    "Compute monthly tokens first, then cost, writing each number down.",
]

STRUCTURE = {
    "assumptions": "",
    "input_tokens_per_month": "",
    "output_tokens_per_month": "",
    "input_cost_usd": "",
    "output_cost_usd": "",
    "total_cost_usd": "",
}


def solve(instance, structure):
    filled = dict(structure)
    filled["assumptions"] = instance
    turns = instance["chats_per_day"] * instance["turns_per_chat"] * 30
    filled["input_tokens_per_month"] = turns * instance["input_tokens_per_turn"]
    filled["output_tokens_per_month"] = turns * instance["output_tokens_per_turn"]
    filled["input_cost_usd"] = filled["input_tokens_per_month"] / 1e6 * instance["usd_per_m_input"]
    filled["output_cost_usd"] = filled["output_tokens_per_month"] / 1e6 * instance["usd_per_m_output"]
    filled["total_cost_usd"] = filled["input_cost_usd"] + filled["output_cost_usd"]
    return filled


instance = {
    "chats_per_day": 2000,
    "turns_per_chat": 4,
    "input_tokens_per_turn": 1200,
    "output_tokens_per_turn": 200,
    "usd_per_m_input": 0.25,
    "usd_per_m_output": 2.00,
}

print("Plan:", *ADAPTED, sep="\n- ")
print(json.dumps(solve(instance, STRUCTURE), indent=2))
```

Output:

```text
Plan:
- List assumptions: chats per day, turns per chat, tokens per turn, price per million tokens.
- Split the bill into input tokens and output tokens and cost each separately.
- Compute monthly tokens first, then cost, writing each number down.
{
  "assumptions": {
    "chats_per_day": 2000,
    "turns_per_chat": 4,
    "input_tokens_per_turn": 1200,
    "output_tokens_per_turn": 200,
    "usd_per_m_input": 0.25,
    "usd_per_m_output": 2.0
  },
  "input_tokens_per_month": 288000000,
  "output_tokens_per_month": 48000000,
  "input_cost_usd": 72.0,
  "output_cost_usd": 96.0,
  "total_cost_usd": 168.0
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant agent composes a different reasoning strategy for each new type of question it encounters selecting from a library of general reasoning modules rather than following one fixed research process.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete SELF-DISCOVER implementation using the OpenAI Python SDK and the Responses API. Stage 1 runs SELECT ADAPT and IMPLEMENT and caches the structure per task type. Stage 2 solves each task with that structure. The seed list is a short sample in the style of the paper's 39 modules. It needs an OPENAI_API_KEY to run so no output is shown.

```python
import json

from openai import OpenAI

client = OpenAI()
MODEL = "gpt-5-mini"

SEED_MODULES = [
    "How could I devise an experiment to help solve this problem?",
    "How can I break down this problem into smaller, more manageable parts?",
    "What are the key assumptions underlying this problem?",
    "Critical thinking: look at the problem from different angles and question assumptions.",
    "What are the alternative ways to solve this, and how do they compare?",
    "Let's make a step by step plan and keep track of intermediate results.",
    "Is there a similar problem I already know how to solve?",
    "What is the core issue that has to be addressed?",
]


def ask(instructions, prompt, json_mode=False):
    extra = {"text": {"format": {"type": "json_object"}}} if json_mode else {}
    response = client.responses.create(model=MODEL, instructions=instructions, input=prompt, **extra)
    return response.output_text


def discover_structure(task_examples):
    examples = "\n".join(f"- {e}" for e in task_examples)
    modules = "\n".join(f"- {m}" for m in SEED_MODULES)
    selected = ask(
        "SELECT: pick the reasoning modules that are useful for solving tasks like these. Return them as a list.",
        f"Example tasks:\n{examples}\n\nReasoning modules:\n{modules}",
    )
    adapted = ask(
        "ADAPT: rephrase each selected module so it is specific to these tasks.",
        f"Example tasks:\n{examples}\n\nSelected modules:\n{selected}",
    )
    structure = ask(
        "IMPLEMENT: turn the adapted modules into a step by step reasoning plan in JSON. "
        "Keys are step descriptions and values are empty strings to be filled in later. Return only JSON.",
        f"Example tasks:\n{examples}\n\nAdapted modules:\n{adapted}",
        json_mode=True,
    )
    return json.loads(structure)


STRUCTURE_CACHE = {}


def solve(task_type, task_examples, task):
    if task_type not in STRUCTURE_CACHE:
        STRUCTURE_CACHE[task_type] = discover_structure(task_examples)
    structure = json.dumps(STRUCTURE_CACHE[task_type], indent=2)
    return ask(
        "Follow the reasoning structure step by step. Fill in every value, then give the final answer.",
        f"Reasoning structure:\n{structure}\n\nTask:\n{task}",
    )


if __name__ == "__main__":
    examples = [
        "Estimate the monthly LLM bill for a support bot with 2000 chats a day.",
        "Estimate GPU hours needed to embed 10 million documents.",
    ]
    print(solve("cost_estimate", examples, "Estimate the monthly cost of transcribing 500 hours of calls."))
```

### 7.2 Code explanation

- SEED_MODULES is the library of general reasoning modules. Keep them generic so they can serve many task types.
- discover_structure runs the three Stage 1 calls in order. Each call gets the example tasks plus the output of the previous call.
- The IMPLEMENT call uses JSON mode so the reply can be parsed with json.loads.
- STRUCTURE_CACHE stores one structure per task type. Only the first cost_estimate question pays for discovery.
- solve is Stage 2. It sends the structure and the task and asks the model to fill each value before answering.

### 7.3 Best coding practices

- Keep the reasoning module library general and reusable avoiding modules overly specific to one narrow task.
- Discover the structure from several varied examples of a task type and not from one question.
- Validate that the IMPLEMENT output parses as JSON and retry once if it does not.
- Log the selected modules and composed strategy making it easy to review why an agent approached a task the way it did.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The method needs nothing beyond an LLM SDK such as the OpenAI or Anthropic Python SDK because it is three prompts plus one solve prompt.
- Structured output support in these SDKs helps make the IMPLEMENT step return valid JSON every time.
- DSPy can be used to write each stage as a module and tune the prompts against a metric on your own examples.

### 8.2 Frameworks

LangGraph covered in the Prompting & APIs category can model Stage 1 and Stage 2 as nodes with a conditional edge that skips discovery when a cached structure exists.

### 8.3 Tools

Prompt versioning tools are commonly used to track and refine a library of reasoning modules over time.

### 8.4 When to use each

Use the self-discovery pattern for genuinely varied or unpredictable tasks and a fixed prompt strategy for consistent well-understood tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The self-discovery pattern adapts its approach to fit a genuinely varied range of tasks.
- It reduces the need for task-specific prompt engineering across every possible scenario.

### 9.2 Drawbacks

- The selection and composition steps add extra reasoning overhead before the actual task even begins.
- A poorly curated module library can lead to an ineffective composed strategy.

### 9.3 Trade-offs

The self-discovery pattern trades some added upfront reasoning cost for genuinely better-fitting strategies on varied unpredictable tasks.

### 9.4 Common mistakes

- Using this pattern for simple well-understood tasks where a fixed strategy would work just as well.
- Building an overly narrow reasoning module library limiting how well the agent can actually adapt.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice curates a broad genuinely reusable library of reasoning modules and reserves this pattern for tasks that benefit from adaptive strategy.

### 10.2 Optimization techniques

Cache or reuse a composed strategy for similar recurring tasks avoiding redundant selection and composition work.

### 10.3 Performance recommendations

Evaluate composed strategies against a range of task types refining the reasoning module library based on what actually performs well.

---

## 11. Real Company Usage

### 11.1 Google DeepMind and USC

The SELF-DISCOVER paper by Zhou and others from Google DeepMind and the University of Southern California was presented at NeurIPS 2024. It reported gains of up to 32 percent over chain of thought on hard reasoning benchmarks such as BIG-Bench Hard Thinking for Doing and MATH.

### 11.2 Transfer across models

The same paper tested GPT-4 and PaLM 2 and found that reasoning structures discovered by one model could be reused by another model and still help. This is useful in practice because you can discover structures with a strong model and solve with a cheaper one.

### 11.3 Plan-and-Solve prompting

Plan-and-Solve prompting by Wang and others in 2023 asks the model to first understand the problem and devise a plan and then carry it out. It is a fixed version of the same idea and a useful baseline when you evaluate self-discovery.

### 11.4 Meta-Prompting

Meta-Prompting by Suzgun and Kalai in 2024 has a conductor model break a task into subtasks and hand each to an expert instance of the same model. Like self-discovery it lets the model decide how to approach a task instead of following a fixed script.

### 11.5 Buffer of Thoughts

Buffer of Thoughts by Yang and others in 2024 stores reusable thought templates and retrieves the right one for each new problem. It is close in spirit to caching a discovered reasoning structure per task type.

### 11.6 How teams apply it

In practice teams use the pattern behind assistants that face a handful of recurring reasoning task types such as cost estimates root cause analysis or eligibility checks. They discover a structure per type offline review it like any prompt and ship it as part of the system prompt for that route.

### 11.7 Production architecture

A typical production architecture classifies the task type looks up a cached and versioned reasoning structure solves with it and logs the filled structure for review and refinement.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool selecting and composing reasoning modules for a few different sample tasks.

### 12.2 Step-by-step implementation

1. Define a small library of general reasoning modules.
2. Write a function selecting modules based on a task description.
3. Write a function composing selected modules into a strategy string.
4. Test the tool with a couple of different sample tasks and compare the composed strategies.

### 12.3 Production-ready approach

A production-ready approach maintains a well-curated reasoning module library logs composed strategies for review and refines the library based on observed performance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a poorly composed strategy caused by selecting modules that don't actually fit the task well.

### 13.2 Debugging techniques

When an agent performs poorly on a task review exactly which modules were selected and whether they genuinely fit that task.

### 13.3 Monitoring

Monitor which reasoning modules get selected most often and how well composed strategies perform across different task types.

### 13.4 Logging

Log the selected modules and composed strategy for every task supporting debugging and refinement of the module library.

### 13.5 Security

Validate that composed strategies don't inadvertently skip necessary safety or verification steps for sensitive tasks.

### 13.6 Cost optimization

Cache composed strategies for recurring similar task types avoiding repeated selection and composition overhead.

---

## 14. Summary

### 14.1 Key takeaways

- The self-discovery pattern has an agent select and compose its own reasoning strategy for a task.
- A library of general reasoning modules a selection step and a composition step make this possible.
- It adapts well to genuinely varied unpredictable tasks compared to a single fixed strategy.

### 14.2 Important points to remember

- Curate a broad genuinely reusable reasoning module library.
- Log selected modules and composed strategies for review.
- The next lesson covers reflection plus retry pattern combining self-evaluation with a fresh attempt.

### 14.3 Quick revision

The self-discovery pattern has an agent select and compose its own reasoning strategy from general modules adapting well to varied unpredictable tasks. The next lesson covers reflection plus retry pattern combining self-evaluation with a fresh attempt.

