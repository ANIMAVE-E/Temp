# Tree of Thoughts

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tree-of-thoughts

Self-Correction fixed one attempt again and again. Tree of Thoughts takes a different route. It breaks a problem into small reasoning steps called thoughts. At each step it proposes several possible next thoughts and scores how promising each one looks. It keeps the best few and drops the rest. The result is a search over a tree of partial solutions instead of one straight line of reasoning.

The idea comes from the 2023 paper "Tree of Thoughts: Deliberate Problem Solving with Large Language Models" by Yao and others from Princeton and Google DeepMind. In LangGraph it is built from patterns you already know. Module 14's Fan-Out creates the branches. Module 16's Critic Agent idea scores them. Module 4's Loop Edge repeats the cycle one level deeper each time.

![One problem branching into approach one two and three](../images/tree-of-thoughts/1786089446692-352445915.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> In the Game of 24 you must combine four numbers with + − × ÷ to reach 24. A model reasoning in one straight line often makes a poor first move such as 4 + 9 = 13 and can never recover from it. The Tree of Thoughts paper tested this puzzle. GPT-4 with chain of thought prompting solved about 4% of the hard puzzles while Tree of Thoughts with five branches kept at each step solved about 74%. Keeping several partial paths alive is what made the difference.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single reasoning chain commits to its first step. Even with self-correction it only polishes the path it already chose. For problems where an early wrong choice ruins everything later this means confident but wrong answers.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Tree of Thoughts lets an agent look ahead and back out of bad paths. It explores several partial solutions at once and prunes the weak ones early before spending more tokens on them.

---

## 2. Core Concepts

### 2.1 Generating genuinely distinct candidates

A thought is one meaningful intermediate step. In Game of 24 it is one equation such as 13 − 9 = 4. In planning it might be one action. The thought generator proposes several different next thoughts from the current partial solution. This is Module 14's Fan-Out applied to reasoning.

### 2.2 Evaluating each candidate

The state evaluator judges each partial solution before it is finished. The paper used two styles. A value prompt asks the model to rate one state such as sure or likely or impossible. A vote prompt shows several states and asks which is most promising. This is Module 16's Critic Agent judging work in progress instead of a final draft.

### 2.3 Selecting the strongest

A search algorithm decides which states to keep. Breadth-first search with a beam keeps the top b states at every level. Depth-first search follows one promising path and backtracks when the evaluator says it is a dead end. Pruning is what keeps the tree from growing out of control.

### 2.4 Cost versus quality tradeoff

Tree of Thoughts costs much more than one reasoning chain. With 3 branches and a beam of 2 over 3 levels the hands-on project below makes about 20 model calls for one problem. Use it only when a wrong early choice is both likely and expensive.

| Component | What It Does | Reuses This Pattern From |
|---|---|---|
| Thought generator | Proposes several different next steps | Module 14 Fan-Out |
| State evaluator | Scores how promising each partial solution is | Module 16 Critic Agent |
| Search and pruning | Keeps the best few states and drops the rest | Module 14 Merge Results and Fan-In |
| Depth loop | Repeats expand and prune one level at a time | Module 4 Loop Edge |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow Tree of Thoughts**
> 
> - Start from the problem as the root state.
> - For every state in the frontier generate several different next thoughts.
> - Score each new partial solution with the evaluator.
> - Keep only the top b states (the beam) and drop the rest.
> - Repeat until the maximum depth is reached or a state is a complete solution. Return the best one.

![Several candidate approaches each evaluated the strongest one selected](../images/tree-of-thoughts/1786089448887-40874772.png)

---

## 4. Architecture & System Design

### 4.1 Breadth before depth

The architecture is a loop of two nodes. An expand node fans out each kept state into new thoughts. An evaluate and prune node scores them and keeps the beam. A conditional edge sends control back to expand until the depth limit is reached. The width of the beam and the number of branches are the two knobs that trade cost for quality.

| Approach | Paths Explored | Can Back Out of a Bad Step |
|---|---|---|
| Chain of thought | One | No |
| Best of N (sample N full answers then pick one) | N complete answers | No. Each answer is still one straight line |
| Tree of Thoughts | Many partial paths pruned level by level | Yes |

---

## 5. Examples

### 5.1 A simple example

A tiny Tree of Thoughts for the Game of 24 written in plain Python so it runs offline. The proposer lists every legal next equation. The evaluator plays the role of the LLM judge. It marks a two number state impossible when no single step reaches 24 and gives other states a rough promise score. Watch what happens with a beam of 1 which is a single greedy chain versus a beam of 5.

```python
from fractions import Fraction
from itertools import combinations

OPS = {"+": lambda a, b: a + b, "-": lambda a, b: a - b, "*": lambda a, b: a * b, "/": lambda a, b: a / b if b else None}


def propose(state):
    numbers, steps = state
    thoughts = []
    for i, j in combinations(range(len(numbers)), 2):
        rest = [n for k, n in enumerate(numbers) if k not in (i, j)]
        for a, b in ((numbers[i], numbers[j]), (numbers[j], numbers[i])):
            for symbol, fn in OPS.items():
                value = fn(a, b)
                if value is not None:
                    thoughts.append((rest + [value], steps + [f"{a} {symbol} {b} = {value}"]))
    return thoughts


def evaluate(state):
    numbers, _ = state
    if len(numbers) == 1:
        return 3 if numbers[0] == 24 else 0
    if len(numbers) == 2:
        reachable = any(n == [24] for n, _ in propose(state))
        return 3 if reachable else 0
    return sum(1 for n in numbers if n.denominator == 1 and 0 < n <= 24 and 24 % n == 0)


def tree_of_thoughts(numbers, beam_width):
    frontier = [([Fraction(n) for n in numbers], [])]
    for depth in range(len(numbers) - 1):
        candidates = [t for state in frontier for t in propose(state)]
        candidates.sort(key=evaluate, reverse=True)
        frontier = candidates[:beam_width]
        print(f"Depth {depth + 1}: {len(candidates)} thoughts proposed, kept {len(frontier)}")
    for numbers_left, steps in frontier:
        if numbers_left == [24]:
            return steps
    return None


for width in (1, 5):
    print(f"Beam width {width}")
    print("Solution:", tree_of_thoughts([4, 9, 10, 13], width))

```

Output:

```text
Beam width 1
Depth 1: 48 thoughts proposed, kept 1
Depth 2: 24 thoughts proposed, kept 1
Depth 3: 8 thoughts proposed, kept 1
Solution: None
Beam width 5
Depth 1: 48 thoughts proposed, kept 5
Depth 2: 120 thoughts proposed, kept 5
Depth 3: 40 thoughts proposed, kept 5
Solution: ['13 - 9 = 4', '10 - 4 = 6', '4 * 6 = 24']
```

The greedy chain picked a first step that looked good but led nowhere. Keeping five partial paths alive found (13 − 9) × (10 − 4) = 24. In a real agent an LLM writes the proposals and the evaluator verdicts but the search loop is exactly this.

### 5.2 A slightly bigger example

The simplest LLM version is one level deep. Three prompts with different strategies run in parallel and a judge picks the best full answer. Strictly this is best of N with a judge and not a full tree. It is still a useful first step and the code in section 6 shows it. The hands-on project in section 11 adds the missing depth loop and pruning.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A route planning tool for a delivery company can explore several orderings of the first few stops and score each partial route on distance and time windows. It prunes routes that already break a delivery window and keeps the best few to extend. Committing early to one ordering would have locked in a late delivery that no later step could fix.

---

## 6. Code Implementation

The one level version in LangGraph. Three candidates are generated in parallel using Module 14's Fan-Out. The judge returns a single letter which the code maps back to the candidate. Asking the judge to copy the full winning text back is unreliable because it may rewrite or merge the answers.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")


class State(TypedDict):
    problem: str
    candidate_a: str
    candidate_b: str
    candidate_c: str
    best_label: str
    best_solution: str


def generate_candidate_a(state: State) -> dict:
    response = model.invoke(f"Solve this using a straightforward approach: {state['problem']}")
    return {"candidate_a": response.content}


def generate_candidate_b(state: State) -> dict:
    response = model.invoke(f"Solve this using a creative, unconventional approach: {state['problem']}")
    return {"candidate_b": response.content}


def generate_candidate_c(state: State) -> dict:
    response = model.invoke(f"Solve this by breaking it into smaller sub-problems: {state['problem']}")
    return {"candidate_c": response.content}


def select_best(state: State) -> dict:
    prompt = (
        f"Problem: {state['problem']}\n"
        f"Solution A: {state['candidate_a']}\nSolution B: {state['candidate_b']}\nSolution C: {state['candidate_c']}\n"
        "Judge which solution best solves the problem. Reply with exactly one letter: A, B or C."
    )
    label = model.invoke(prompt).content.strip().upper()[:1]
    candidates = {"A": state["candidate_a"], "B": state["candidate_b"], "C": state["candidate_c"]}
    label = label if label in candidates else "A"
    return {"best_label": label, "best_solution": candidates[label]}


builder = StateGraph(State)
builder.add_node("generate_candidate_a", generate_candidate_a)
builder.add_node("generate_candidate_b", generate_candidate_b)
builder.add_node("generate_candidate_c", generate_candidate_c)
builder.add_node("select_best", select_best)
builder.add_edge(START, "generate_candidate_a")
builder.add_edge(START, "generate_candidate_b")
builder.add_edge(START, "generate_candidate_c")
builder.add_edge(["generate_candidate_a", "generate_candidate_b", "generate_candidate_c"], "select_best")
builder.add_edge("select_best", END)

graph = builder.compile()
result = graph.invoke({
    "problem": "Reduce customer support response time without hiring more staff",
    "candidate_a": "", "candidate_b": "", "candidate_c": "", "best_label": "", "best_solution": "",
})
print("Chosen:", result["best_label"])
print(result["best_solution"])

```

This needs an OPENAI_API_KEY. Passing a list of nodes to add_edge makes select_best wait until all three candidates are written to state.

---

## 7. Libraries & Ecosystem

- LangGraph conditional edges and loops for the expand and prune cycle. The LangGraph documentation also has a Tree of Thoughts tutorial and a Language Agent Tree Search (LATS) tutorial that adds Monte Carlo tree search.
- The paper's official code is public on GitHub as princeton-nlp/tree-of-thought-llm and includes the Game of 24 task.
- Module 14's Fan-Out and Fan-In patterns give the parallel branches and Module 16's Critic Agent gives the evaluator.
- Module 8's Prompt Engineering for writing proposal prompts that produce truly different directions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Can back out of a bad early step which a single chain or self-correction cannot do.
- Pruning spends tokens only on promising partial solutions.
- Works well for puzzles and planning and search problems where steps can be scored before the end.

### 8.2 Limitations

- Much more expensive than one chain. Calls grow with branches times beam width times depth.
- The evaluator's quality decides everything. A weak judge prunes the right path early.
- Needs a problem that splits into clear steps that can be scored. Open-ended writing tasks rarely fit.
- Newer reasoning models already explore alternatives internally so the gain over a single call from such a model is often smaller than the paper's numbers.

### 8.3 Alternatives to consider

For most questions a single well prompted reasoning call is enough. Chain of Thought is the next topic in this module. It is the lightweight technique that Tree of Thoughts builds on and it should usually be tried first.

---

## 9. Best Practices

- Start with a small tree such as 3 branches and a beam of 2. Grow it only if evaluation shows a real gain.
- Write proposal prompts that force different directions and drop near duplicate thoughts before scoring.
- Use a checker in the evaluator when you have one. In Game of 24 arithmetic can be verified exactly so do not ask an LLM.
- Set a hard limit on depth and total model calls.

---

## 10. Real Company Usage

Tree of Thoughts is mainly a research and advanced agent pattern. Its best known public results are on the paper's puzzle tasks such as Game of 24 and mini crosswords. Open source implementations exist in the authors' repository and in LangGraph's tutorials.

In production teams more often use cheaper relatives. Best of N sampling with a verifier and self-consistency voting are common. A full tree search is kept for tasks where partial steps can be checked well such as code search with tests or planning with hard constraints.

Search over reasoning steps also inspired later work such as Language Agent Tree Search. Today's reasoning models are trained to explore and backtrack inside their own hidden reasoning. That has reduced how often an explicit tree is needed for ordinary tasks.

---

## 11. Hands-on Project

Here is a real multi-level Tree of Thoughts loop in LangGraph. Each round expands every kept partial plan into three next steps and scores every new path from 1 to 10. Only the best two survive to the next round. After three rounds the best path is printed.

```python
import json
import re
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")
BRANCHES = 3
BEAM_WIDTH = 2
MAX_DEPTH = 3


class State(TypedDict):
    problem: str
    frontier: list
    candidates: list
    depth: int


def propose_next_steps(path: list, problem: str) -> list:
    so_far = "\n".join(f"{i + 1}. {step}" for i, step in enumerate(path)) or "(no steps yet)"
    prompt = (
        f"Problem: {problem}\nSteps so far:\n{so_far}\n"
        f"Propose {BRANCHES} different possible next steps. Each must take a clearly different direction. "
        "Respond with only a JSON array of short strings."
    )
    text = model.invoke(prompt).content.strip().removeprefix("```json").removesuffix("```").strip()
    try:
        steps = json.loads(text)
    except json.JSONDecodeError:
        return []
    return [str(step) for step in steps][:BRANCHES] if isinstance(steps, list) else []


def score_path(path: list, problem: str) -> int:
    plan = "\n".join(f"{i + 1}. {step}" for i, step in enumerate(path))
    prompt = (
        f"Problem: {problem}\nPartial plan:\n{plan}\n"
        "How likely is this partial plan to lead to a strong final solution? "
        "Reply with only an integer from 1 to 10."
    )
    match = re.search(r"\d+", model.invoke(prompt).content)
    return min(int(match.group()), 10) if match else 1


def expand(state: State) -> dict:
    candidates = []
    for item in state["frontier"]:
        for step in propose_next_steps(item["path"], state["problem"]):
            candidates.append({"path": item["path"] + [step], "score": 0})
    return {"candidates": candidates}


def evaluate_and_prune(state: State) -> dict:
    scored = [{"path": c["path"], "score": score_path(c["path"], state["problem"])} for c in state["candidates"]]
    scored.sort(key=lambda c: c["score"], reverse=True)
    return {"frontier": scored[:BEAM_WIDTH] or state["frontier"], "depth": state["depth"] + 1}


def should_continue(state: State) -> str:
    return "expand" if state["depth"] < MAX_DEPTH else "done"


builder = StateGraph(State)
builder.add_node("expand", expand)
builder.add_node("evaluate_and_prune", evaluate_and_prune)
builder.add_edge(START, "expand")
builder.add_edge("expand", "evaluate_and_prune")
builder.add_conditional_edges("evaluate_and_prune", should_continue, {"expand": "expand", "done": END})

graph = builder.compile()
result = graph.invoke({
    "problem": "Improve employee retention at a 300 person software company in Bengaluru",
    "frontier": [{"path": [], "score": 0}],
    "candidates": [],
    "depth": 0,
})
best = result["frontier"][0]
print("Best path score:", best["score"])
for number, step in enumerate(best["path"], start=1):
    print(f"{number}. {step}")

```

Run this with an OPENAI_API_KEY set. The printed plan and score change from run to run because the model writes the steps. Expect about 20 model calls in one run. Try BEAM_WIDTH = 1 to see the greedy single chain version and compare the quality of the plans it produces.

---

## 12. Production Tips & Debugging

- Log every level of the tree with its scores. Most bugs are an evaluator that gives every path the same score.
- Check that proposed thoughts are truly different. Near duplicates waste the beam.
- Measure success rate and cost against a plain chain of thought baseline before adopting the tree in production.
- Run independent scoring calls in parallel with Module 14's patterns or async calls to cut latency.

> **Common mistake**
> 
> Calling three parallel answers plus a judge a Tree of Thoughts and stopping there. Without intermediate scoring and pruning across several levels you only have best of N. You get its cost without the main benefit of backing out of bad early steps.

---

## 13. Summary

Tree of Thoughts searches over partial solutions. It proposes several next thoughts and scores them and keeps the best few at every level. That lets an agent recover from a bad early step at a much higher cost than a single chain.

- Its four parts are the thought generator and the state evaluator and the search algorithm and the depth limit.
- It reuses Module 14's Fan-Out and Fan-In and Module 4's Loop Edge.
- Reserve it for hard problems where steps can be scored and an early mistake is costly.
- The next topic Chain of Thought covers the lighter single-pass reasoning technique.

