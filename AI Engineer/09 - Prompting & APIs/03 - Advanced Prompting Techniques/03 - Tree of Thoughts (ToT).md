# Tree of Thoughts (ToT)

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tree-of-thoughts-tot

The previous lesson covered self-consistency prompting comparing several complete reasoning paths. This lesson covers tree of thoughts often called ToT a related but different idea: exploring multiple reasoning branches along the way and choosing the most promising one to continue.

![A starting problem branching into branch A branch B and branch C with the best branch chosen as the answer](../images/tree-of-thoughts-tot/1785879771187-818912773.png)

*This is exactly what tree of thoughts does: branching out into multiple possible reasoning paths and choosing the most promising one to continue.*

---

## 1. Introduction

### 1.1 What is it?

Tree of thoughts is a technique where a model explores several different reasoning branches from a problem evaluates how promising each one is and keeps developing only the best branches. It was introduced in the 2023 paper "Tree of Thoughts: Deliberate Problem Solving with Large Language Models" by Yao and colleagues from Princeton and Google DeepMind. Unlike chain of thought it is usually not one prompt. It is a small search program that calls the model many times.

### 1.2 Why does it exist?

Tree of thoughts exists because some problems have multiple genuinely different approaches and committing to just one path early as in plain chain of thought can miss a better solution found down a different branch.

### 1.3 Why should you learn it?

Tree of thoughts is valuable for genuinely open-ended or exploratory problems where the best approach is not obvious from the start and worth actively comparing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone planning a route through a maze often benefits from exploring a few different paths a short distance seeing which one looks most promising and committing to that one rather than following the very first path all the way without checking. Tree of thoughts works the same way for a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's strategic planning tool using plain chain of thought often got stuck on its first idea even when a better one existed. Adding a tree of thoughts approach exploring a few strategies before committing produced noticeably better recommendations.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chain of thought and self-consistency both covered earlier in this module follow or compare complete linear paths. Tree of thoughts adds the ability to branch and evaluate mid-way useful for genuinely exploratory problems.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Branch | One possible reasoning path explored from a given point in a problem |
| Evaluation | Judging how promising a given branch's progress looks so far |
| Pruning | Dropping less promising branches to focus effort on better ones |

### 3.2 Fundamental principles

Chain of thought follows one linear path with no backtracking. Tree of thoughts explores several branches and chooses the best one.

![Chain of thought following one linear path with no backtracking compared with tree of thoughts exploring several branches and choosing the best one](../images/tree-of-thoughts-tot/1785879773383-454134793.png)

*This comparison shows exactly why tree of thoughts can outperform plain chain of thought on problems where the first approach is not always the best one.*

### 3.3 Important components

- Branch generation producing several different possible next steps from a given point.
- Branch evaluation judging how promising each one looks so far.
- Branch selection continuing the most promising path and dropping the rest.

### 3.4 Thoughts states and search

A thought is one intermediate step such as one line of an equation or one paragraph of a plan. A state is the problem plus all thoughts so far. Tree of thoughts needs two prompts. A propose prompt asks the model for a few possible next thoughts from a state. A value prompt asks the model to rate a state for example as sure likely or impossible to reach a solution.

A search algorithm then decides which states to expand. Breadth first search with a beam keeps the best few states at every level. Depth first search follows one branch deep and backtracks when the value prompt says it is a dead end. This ability to backtrack is what chain of thought and self-consistency do not have.

| Technique | Paths | Can drop a bad step midway? | Model calls |
|---|---|---|---|
| Chain of thought | One | No | 1 |
| Self-consistency | Several complete paths | No | N samples |
| Tree of thoughts | A tree of partial paths | Yes | Many propose and value calls |

In the paper GPT-4 with chain of thought solved only 4 percent of Game of 24 puzzles while tree of thoughts solved 74 percent. Game of 24 asks you to combine four numbers with + - * and / to make 24 and early wrong choices doom the whole attempt which is exactly where branching helps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from the initial problem.
> - Generate several different reasoning branches.
> - Evaluate each branch's progress.
> - Continue the most promising branch drop the rest.

### 4.2 Internal processing

Inside the loop the program keeps a frontier of states. For each state it calls the propose prompt and collects the child states. It calls the value prompt on each child and sorts them by score. It keeps the top few called the beam width and throws away the rest which is pruning. The loop stops when a state solves the problem or a depth limit is reached. The total number of model calls grows with beam width times branching factor times depth so these three numbers are your main cost controls.

![Starting from the initial problem generating several reasoning branches evaluating each branch's progress continuing the most promising branch and dropping the rest](../images/tree-of-thoughts-tot/1785879775210-254193055.png)

*This flow is exactly the branching evaluating and pruning process behind tree of thoughts repeated as many times as the problem needs.*

### 4.3 Data flow

Tree of thoughts helps most for problems with multiple possible approaches planning and strategy tasks and problems prone to getting stuck on one path. The data that flows around the loop is a list of states. Each state carries the partial solution text and its score so the program can always explain why a branch was kept or dropped.

![Tasks where tree of thoughts helps most including problems with multiple possible approaches planning and strategy tasks and problems prone to getting stuck on one path](../images/tree-of-thoughts-tot/1785879777402-23806238.png)

*Recognizing these situations is exactly what helps decide when the extra complexity of branching reasoning is worth the effort.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application facing a genuinely open-ended problem generates multiple reasoning branches in parallel. Branches get evaluated and compared and the most promising branch gets extended to a final answer.

![An application facing a genuinely open-ended problem multiple reasoning branches generated in parallel branches evaluated and compared most promising branch extended to a final answer](../images/tree-of-thoughts-tot/1785879779538-639231431.png)

*This end-to-end view is exactly how tree of thoughts fits into a real system tackling a genuinely exploratory or strategic problem.*

### 5.2 Component interaction

- The next lesson covers ReAct combining reasoning with taking real actions.
- This connects directly to chain of thought covered earlier in this module as the linear reasoning technique tree of thoughts extends with branching.
- It also connects to plan and solve prompting covered later in this module as another technique for tackling complex multi-step problems.

### 5.3 Scalability considerations

Exploring multiple branches multiplies cost compared to a single linear reasoning path so tree of thoughts needs to be reserved for problems that genuinely benefit from it.

### 5.4 Where it fits in production

Production systems apply tree of thoughts selectively to complex planning or strategic tasks where the cost of exploring multiple branches is clearly justified.

---

## 6. Examples

### 6.1 Beginner example

Solving the Game of 24 with the numbers 4 9 10 and 13. The model proposes first steps such as 13 - 9 = 4 or 10 - 4 = 6. The value prompt rates which leftover numbers can still make 24 and only those branches are expanded.

### 6.2 Intermediate example

Writing a short story plan. The model drafts three different plot outlines. A value prompt compares them for coherence and the best outline is then expanded paragraph by paragraph. The paper used this creative writing task as one of its three benchmarks.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A strategic planning tool explores several different approaches to a complex business problem in parallel evaluates each one's early promise and develops only the most promising approach into a full recommendation.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below runs a breadth first tree of thoughts search on the Game of 24. To keep it runnable without an API key the propose step lists every legal arithmetic move and the value step uses a small brute force check. In a real system both of these would be model calls. The value call would ask the model whether the remaining numbers can still reach 24.

```python
from itertools import combinations


def propose(state):
    numbers, steps = state
    children = []
    for i, j in combinations(range(len(numbers)), 2):
        a, b = numbers[i], numbers[j]
        rest = [n for k, n in enumerate(numbers) if k not in (i, j)]
        options = [(a + b, f"{a} + {b}"), (a * b, f"{a} * {b}"),
                   (a - b, f"{a} - {b}"), (b - a, f"{b} - {a}")]
        if b != 0:
            options.append((a / b, f"{a} / {b}"))
        if a != 0:
            options.append((b / a, f"{b} / {a}"))
        for value, text in options:
            new_numbers = rest + [value]
            children.append((new_numbers, steps + [f"{text} = {value:g}"]))
    return children


def can_reach_24(numbers):
    if len(numbers) == 1:
        return abs(numbers[0] - 24) < 1e-6
    return any(can_reach_24(child) for child, _ in propose((numbers, [])))


def evaluate(state):
    numbers, _ = state
    if len(numbers) == 1:
        return 1.0 if abs(numbers[0] - 24) < 1e-6 else 0.0
    return 1.0 if can_reach_24(numbers) else 0.1


def tree_of_thoughts(start, beam_width=3):
    frontier = [(start, [])]
    level = 0
    while frontier and len(frontier[0][0]) > 1:
        level += 1
        candidates = [child for state in frontier for child in propose(state)]
        scored = sorted(candidates, key=evaluate, reverse=True)
        frontier = scored[:beam_width]
        print(f"Level {level}: {len(candidates)} thoughts proposed, kept {len(frontier)}")
    for numbers, steps in frontier:
        if abs(numbers[0] - 24) < 1e-6:
            return steps
    return None


if __name__ == "__main__":
    solution = tree_of_thoughts([4, 9, 10, 13])
    print("Solution path:")
    for step in solution:
        print(" ", step)

```

Running it prints the following output.

```text
Level 1: 36 thoughts proposed, kept 3
Level 2: 54 thoughts proposed, kept 3
Level 3: 18 thoughts proposed, kept 3
Solution path:
  4 - 10 = -6
  9 - 13 = -4
  -6 * -4 = 24
```

### 7.2 Code explanation

- propose takes a state and returns every child state made by combining two of the remaining numbers. Each child records the step that produced it.
- evaluate scores a state as 1.0 when 24 is still reachable and 0.1 when it is not. This plays the role of the value prompt that rates states as sure or impossible.
- tree_of_thoughts keeps a frontier of states. At each level it expands all of them sorts the children by score and keeps the best three which is the beam width.
- The printed levels show the pruning. 36 thoughts were proposed at level 1 but only 3 were kept so the search never wasted effort on hopeless branches.
- The final path is (4 - 10) * (9 - 13) = -6 * -4 = 24.

### 7.3 Best coding practices

- Make the value step cheap and reliable since it runs on every proposed thought. A short prompt that answers with one of a few fixed labels is easier to parse than a free text judgement.
- Cap beam width branching factor and depth in code since cost grows with all three.
- Cache value results for repeated states so the same partial solution is not judged twice.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph which lets you write the propose evaluate and prune loop as a graph with state and conditional edges.
- The official tree-of-thought-llm repository from the paper authors on GitHub which contains the prompts and search code for Game of 24 and creative writing.

### 8.2 Frameworks

DSPy can manage the propose and value prompts as modules but the search loop itself is usually plain Python that you write.

### 8.3 Tools

Prompt evaluation tools covered later in this category help measure whether tree of thoughts actually outperforms plain chain of thought for a specific task.

### 8.4 When to use each

Use tree of thoughts for genuinely open-ended multi-approach problems. Use plain chain of thought for problems with one clear well-understood reasoning path.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tree of thoughts can find better solutions than a single linear path on genuinely exploratory problems.
- It avoids committing early to a single approach that might not be the best available.

### 9.2 Drawbacks

- It costs meaningfully more than chain of thought since multiple branches must be generated and evaluated.
- Evaluating branch quality reliably can itself be a difficult problem especially for subjective tasks.

### 9.3 Trade-offs

Tree of thoughts trades significantly higher cost and complexity for the ability to explore and compare multiple genuinely different approaches.

### 9.4 Common mistakes

- Applying tree of thoughts to problems with one obvious approach adding unnecessary cost.
- Using a poor or overly simplistic branch evaluation criterion undermining the whole benefit of comparing branches.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves tree of thoughts for genuinely complex multi-approach problems where a well-designed evaluation step can meaningfully compare branches.

### 10.2 Optimization techniques

Limit the number of branches and the depth explored balancing the accuracy benefit against the multiplied cost of each additional branch.

### 10.3 Performance recommendations

Invest in a genuinely meaningful branch evaluation method since the quality of that evaluation determines how much value tree of thoughts actually adds.

---

## 11. Real Company Usage

### 11.1 Google

Google DeepMind researchers co-authored the original tree of thoughts paper with Princeton and the paper's code is public.

### 11.2 OpenAI

The paper's experiments used OpenAI's GPT-4 through the API which shows that tree of thoughts needs no special model. It is a program built around ordinary model calls.

### 11.3 Later research

Search over reasoning steps is also the idea behind many later research methods on open models such as Monte Carlo tree search over reasoning steps.

### 11.4 Princeton

Princeton NLP researchers led the paper and published the reference implementation which is the easiest place to read real propose and value prompts.

### 11.5 Amazon

On cloud platforms such as Amazon Bedrock tree of thoughts is built in application code that calls the model many times rather than offered as a single API feature.

### 11.6 Microsoft

The same is true on Microsoft Azure OpenAI where teams implement the search loop themselves or in an orchestration framework.

### 11.7 Production architecture

A typical production architecture reserves tree of thoughts for a small set of genuinely high-value exploratory planning tasks given its higher cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small planning tool that generates several different strategic approaches to a problem evaluates them and selects the most promising one.

### 12.2 Step-by-step implementation

1. Pick an open-ended problem like planning a marketing strategy.
2. Generate three different possible approaches.
3. Write a simple evaluation function scoring each approach.
4. Select and expand on the highest-scoring approach.

### 12.3 Production-ready approach

A production-ready approach reserves tree of thoughts for genuinely complex high-value problems invests in a meaningful evaluation function and limits branching depth to control cost.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a branch evaluation function that does not actually correlate with real solution quality undermining the whole selection process.

### 13.2 Debugging techniques

When tree of thoughts does not seem to outperform plain chain of thought review whether the branch evaluation criterion genuinely reflects solution quality.

### 13.3 Monitoring

Monitor the cost and latency impact of tree of thoughts closely given how quickly it multiplies compared to a single reasoning path.

### 13.4 Logging

Log every generated branch and its evaluation score supporting review of whether the selection process is working as intended.

### 13.5 Security

Every branch is a separate model output so each one needs the same output filtering as a normal response. Never let an unfiltered branch reach the user just because it was never selected as the final answer since it may still be logged or shown in a debugging view.

### 13.6 Cost optimization

Limit both the number of branches and how many steps each one explores since cost grows quickly with both dimensions.

---

## 14. Summary

### 14.1 Key takeaways

- Tree of thoughts explores multiple reasoning branches evaluates them and continues the most promising one.
- It works best for genuinely open-ended problems with multiple possible approaches.
- It costs meaningfully more than a single chain of thought path so it should be applied selectively.

### 14.2 Important points to remember

- Reserve tree of thoughts for genuinely exploratory multi-approach problems.
- Invest in a meaningful branch evaluation method since it determines the whole technique's value.
- The next lesson covers ReAct combining reasoning with taking real actions.

### 14.3 Quick revision

Tree of thoughts explores multiple reasoning branches evaluates their progress and continues the most promising one working best for genuinely open-ended problems. The next lesson covers ReAct combining reasoning with taking real actions.

