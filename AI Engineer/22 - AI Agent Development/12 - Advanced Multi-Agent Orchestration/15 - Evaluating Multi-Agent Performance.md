# Evaluating Multi-Agent Performance

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluating-multi-agent-performance

A team of agents can look better while working worse. Users may like the friendlier tone of a new design even when its answers are less often right. A new agent can fix one kind of question and quietly break another. **Evaluating multi-agent performance** measures the whole team on a fixed set of real scenarios with expert answers. It measures the parts too such as routing and each specialist. It counts cost and time. Every new design is compared with a simple baseline and ships only if it is clearly better.

![A scenario set with expert answers is run on every design. Success and routing and cost are measured. If the design beats the baseline it ships and if not it does not ship](../images/aad-evaluating-multi-agent-performance/overview.png)

*The same scenarios for every design. Ship only what beats the baseline.*

This lesson covers what to measure and how to build a set of scenarios. It also covers how to compare designs and gate releases. A Python example then scores a single agent and two versions of an agent team on eight farming questions.

---

## 1. Understanding Evaluation

These words describe how a team of agents is measured.

- **Scenario set:** Real questions with expert answers and the key facts each answer must contain.
- **Task success:** The share of scenarios answered correctly from start to finish.
- **Component metric:** A measure of one part such as routing accuracy.
- **Routing accuracy:** How often a question reached the right agent.
- **Baseline:** A simpler design to compare against such as one agent.
- **Release gate:** Rules a new design must pass before it ships.

> 💡 **Think of It Like This**
> 
> Think of a farm science centre near Yavatmal testing a new cotton variety. Nobody judges it by how green the leaves look in the third week. It is sown on trial plots beside the old variety and the yield is weighed at harvest.
> 
> The cost of seed and spray is counted too. The new variety is recommended to farmers only if it clearly beats the old one.
> 
> **The trial plots are the scenario set and the old variety is the baseline. Weighing the yield is task success and green leaves are like thumbs up. Recommending only a clear winner is the release gate.**

---

## 2. A Real Story: The Thumbs Up That Hid a Drop

Yavatmal in Maharashtra is a major cotton district. Farmers there need quick and correct advice on pests and sprays during the season.

### 2.1 The Setup

A farmer producer company in Yavatmal ran an advisory line on WhatsApp. Its head Ganesh Raut first used a single agent. Developer Prachi Ingle then built a team with a pest agent and a soil agent and a scheme agent and a market agent. A router chose between them.

### 2.2 What Went Wrong

The team version went live because thumbs up rose from 79 to 82 percent. Farmers liked its longer and friendlier replies. Three weeks later an agronomist in the field found farmers following wrong spray waiting days.

Prachi tested both designs on eight real questions that agronomists had answered. The single agent was right 62 percent of the time. The team was right only 50 percent of the time and cost more than twice as much. The router had sent spray and whitefly questions to the wrong agents.

![Thumbs up rose from 79 to 82 percent and team v1 was released. Right answers fell from 62 to 50 percent and wrong spray advice reached the fields](../images/aad-evaluating-multi-agent-performance/thumbs-up.png)

*The number everyone watched went up while the one that mattered went down.*

### 2.3 Measuring Properly

Prachi built an evaluation suite before the next release.

> 💡 **Step by Step**
> 
> - Agronomists wrote answers for real farmer questions and marked the facts that must appear.
> - Every design ran on the same scenarios.
> - The suite measured correct answers and routing accuracy along with spend and speed.
> - A new design had to beat the single agent by ten points at no more than 2.5 times the cost.
> - Version two fixed the router and passed the gate.

---

## 3. What to Measure

Measure the whole task and the parts and the cost.

![Evaluate at three levels. The whole task for the right answer and each agent for routing and accuracy and cost and time per task](../images/aad-evaluating-multi-agent-performance/levels.png)

*The whole task says whether it works. The parts say why.*

| Measure | What It Tells You |
|---|---|
| Task success | Whether users get the right answer |
| Key facts present | Whether answers contain what experts require |
| Routing accuracy | Whether questions reach the right agent |
| Handoff fidelity | Whether facts survive between agents |
| Cost and time per task | Whether the design is affordable and fast enough |
| Steps per task | Whether loops or extra handoffs are creeping in |

User feedback is a useful signal. It is not proof of correctness. People rate tone and speed as much as accuracy.

---

## 4. Building a Scenario Set

The scenario set decides what your numbers mean.

- **Use real questions:** Take them from logs and from field staff.
- **Get expert answers:** Mark which facts a correct reply must include.
- **Cover every agent:** Include questions for each specialist and questions that mix topics.
- **Include hard cases:** Vague wording and short forms and questions outside scope.
- **Calibrate any judge model:** If a model grades answers check its grades against experts on a sample.
- **Refresh it:** Add new scenarios as the season and users change.

---

## 5. Comparing and Gating

Numbers are useful only if they decide what ships.

- **Keep a baseline:** A single agent on the same scenarios shows whether the team earns its cost.
- **Write the gate in advance:** Decide the required gain and the cost limit before you see the results.
- **Use component metrics to find causes:** A drop in task success with a drop in routing points at the router.
- **Run on every change:** Prompts and models and agents all count as changes.

> **Golden Rule**
> 
> Compare every multi-agent design with a single agent on the same scenarios. If it is not clearly better it is only more expensive.

### 5.1 How Many Scenarios Are Enough

The example below uses eight scenarios so it is easy to read. Eight is far too few to decide a release. With eight questions each one is worth 12.5 points so a ten point gate means one extra right answer. That can happen by luck. Model outputs also vary between runs so the same design can score differently on the same set.

This short script shows the usual 95 percent margin around a score of 60 percent for different set sizes. It uses only the standard library.

```python
import math

p = 0.6
for n in (8, 50, 200, 1000):
    margin = 1.96 * math.sqrt(p * (1 - p) / n)
    print(f"{n:>5} scenarios  score {p:.0%}  likely true range {p - margin:.0%} to {min(p + margin, 1):.0%}")

```

Running it prints this.

```text
    8 scenarios  score 60%  likely true range 26% to 94%
   50 scenarios  score 60%  likely true range 46% to 74%
  200 scenarios  score 60%  likely true range 53% to 67%
 1000 scenarios  score 60%  likely true range 57% to 63%
```

- **Use a few hundred scenarios:** Around 200 brings the margin down to about seven points. Smaller gains need even more.
- **Compare designs on the same scenarios:** Count the scenarios the new design gets right and the baseline gets wrong and the reverse. This paired view is far less noisy than comparing two totals.
- **Run each scenario more than once:** Three runs per scenario show which answers are unstable. An answer that is right only one time in three is not reliable.

---

## 6. Score Designs in Python

This example scores three designs on eight cotton farming scenarios. A single agent is the baseline. Team v1 has a weak router and team v2 has a fixed one. It prints thumbs up and the share of right answers and routing and spend and speed with a gate decision. The results are fixed data standing in for real runs. Eight scenarios keep the output short. As section 5.1 explains a real gate needs far more.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
SCENARIOS = ["pink bollworm in week 9", "sowing date after late rain", "fertiliser for black soil", "spray waiting days",
             "crop insurance claim", "cotton price at Yavatmal", "whitefly on young plants", "drip irrigation subsidy"]

RUNS = {
    "single agent": {"route": [None] * 8, "right": [1, 1, 0, 1, 0, 1, 0, 1], "cost": 0.8, "secs": 4, "thumbs": 0.79},
    "team v1": {"route": [1, 1, 1, 0, 1, 1, 0, 1], "right": [1, 1, 0, 0, 1, 1, 0, 0], "cost": 1.9, "secs": 9, "thumbs": 0.82},
    "team v2": {"route": [1] * 8, "right": [1, 1, 1, 1, 1, 1, 0, 1], "cost": 1.6, "secs": 7, "thumbs": 0.85},
}
GATE = {"better_by": 0.10, "max_cost_ratio": 2.5}


def score(run):
    n = len(SCENARIOS)
    success = sum(run["right"]) / n
    routing = None if run["route"][0] is None else sum(run["route"]) / n
    return success, routing


base_success, _ = score(RUNS["single agent"])
base_cost = RUNS["single agent"]["cost"]
print(f"{'system':<14} {'thumbs up':<10} {'right':<7} {'routing':<9} {'cost':<9} {'time':<6} gate")
for name, run in RUNS.items():
    success, routing = score(run)
    if name == "single agent":
        verdict = "baseline"
    else:
        ok = success >= base_success + GATE["better_by"] and run["cost"] <= base_cost * GATE["max_cost_ratio"]
        verdict = "ship" if ok else "do not ship"
    route_text = "n/a" if routing is None else f"{routing:.0%}"
    print(f"{name:<14} {run['thumbs']:<10.0%} {success:<7.0%} {route_text:<9} Rs {run['cost']:<6.2f} {str(run['secs']) + ' s':<6} {verdict}")
print()
v1 = RUNS["team v1"]
wrong_route = [s for s, r in zip(SCENARIOS, v1["route"]) if r == 0]
print(f"team v1 sent these to the wrong agent: {', '.join(wrong_route)}")
```

### 6.2 What You Will See

Save the file as cotton_eval.py and run `python cotton_eval.py`.

```text
system         thumbs up  right   routing   cost      time   gate
single agent   79%        62%     n/a       Rs 0.80   4 s    baseline
team v1        82%        50%     75%       Rs 1.90   9 s    do not ship
team v2        85%        88%     100%      Rs 1.60   7 s    ship

team v1 sent these to the wrong agent: spray waiting days, whitefly on young plants
```

### 6.3 How the Code Works

1. **SCENARIOS.** Eight real farmer questions.
2. **RUNS.** For each design whether routing and the answer were right plus cost and time and thumbs up.
3. **score.** Works out task success and routing accuracy.
4. **GATE.** A design must beat the baseline by ten points at no more than 2.5 times the cost.
5. **The last line.** Lists the scenarios team v1 routed wrongly.

Look at team v1. Its thumbs up was higher than the single agent but its task success was lower and it failed the gate. The last line points at the cause. Team v2 fixed routing and passed with 88 percent at Rs 1.60 a task.

### 6.4 Try These Changes Yourself

1. Raise better_by to 0.3 and see whether team v2 still ships.
2. Make team v2 cost Rs 2.10 and see the cost limit decide.
3. Add a column for steps per task and a gate on it.

---

## 7. Common Mistakes

Evaluation mistakes let worse systems ship.

### 7.1 Mistakes Teams Make

- Judging a design by user ratings alone.
- Testing only the final answer and never the parts.
- Having no single agent baseline.
- Gating on a handful of scenarios run once each.
- Writing the gate after seeing the results.
- Using a judge model without checking it against experts.
- Running the suite only before the first launch.

> **Golden Rule**
> 
> Decide the release gate before you run the evaluation. A gate set after seeing the numbers is easy to bend.

---

## 8. Interview Questions

These questions check whether you can measure a team of agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not rely on thumbs up? | Users rate tone and speed as well as correctness. |
| What is a scenario set? | Real questions with expert answers and required key facts. |
| What component metrics matter? | Routing accuracy and specialist accuracy and handoff fidelity. |
| Why keep a single agent baseline? | To show whether the team earns its extra cost. |
| What is a release gate? | Rules a design must pass before it ships. |
| Why is a set of eight scenarios not enough to gate a release? | Each scenario moves the score by 12.5 points so luck and run to run variation can decide the result. |
| When should the suite run? | On every change to prompts or models or agents. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Measure task success on real scenarios with expert answers.
- Measure the parts to find causes.
- Count what each task costs and how long it takes.
- Compare with a single agent baseline.
- Gate every release on numbers decided in advance.

### 9.2 What Comes Next

Sometimes the evaluation shows the team is not worth it. The last lesson of this module **When Multi-Agent Architecture Becomes Overengineering** covers how to spot that and simplify.

