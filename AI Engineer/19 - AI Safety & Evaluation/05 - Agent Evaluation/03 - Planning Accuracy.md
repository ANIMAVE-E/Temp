# Planning Accuracy

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/planning-accuracy

Task Success Rate covered in the previous lesson gave the headline outcome number. This lesson covers Planning Accuracy a graded score that compares an agent's proposed plan with an expert or known ideal plan for the same task.

![An agent's proposed plan compared against what an expert would actually propose planning accuracy measuring how closely the two genuinely match a concrete comparable number for how good an agent's planning actually is](../images/planning-accuracy/1785964963035-365522708.png)

*This is exactly what planning accuracy measures: how closely an agent's proposed plan matches a known ideal approach for the same task.*

---

## 1. Introduction

### 1.1 What is it?

Planning Accuracy measures how closely an agent's proposed plan matches a known verified ideal approach for the same task giving a concrete comparable score.

The plan is usually a list of steps or tool calls which is often called a trajectory. Planning Accuracy asks three things. Did the agent include the steps the ideal plan needs which is recall. Did it avoid extra steps which is precision. And were the shared steps in the right order. Precision and recall work the same way they did in the Evaluation Metrics lessons and the ROUGE lessons of this course.

### 1.2 Why does it exist?

Planning Evaluation covered earlier gives a yes-or-no judgment of whether a plan would work. Planning Accuracy exists to give a graded score for how closely a plan matches an ideal approach capturing more nuance.

### 1.3 Why should you learn it?

This gives a concrete trackable metric for comparing planning quality across different agent versions complementing the yes-or-no Planning Evaluation covered earlier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing a junior employee's approach to a task against how a seasoned expert would handle it reveals not just whether the approach would work but exactly how close it comes to genuine best practice. Planning accuracy gives an agent's plan that same graded expert comparison.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanted a concrete number to track whether their agent's planning was genuinely improving version over version beyond just a yes-or-no pass from Planning Evaluation covered earlier. Planning Accuracy gave them that graded trackable comparison against a known ideal approach.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Planning Evaluation covered earlier only gives a pass or fail verdict. Planning Accuracy is needed to give a graded comparable number revealing a partial weakness even in a plan that technically passes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ideal plan | A known verified best-practice approach to a specific task |
| Step-level comparison | Checking each individual step of a plan against the ideal approach |
| Planning accuracy score | A graded measure of how closely a plan matches that ideal |

### 3.2 Fundamental principles

Planning Evaluation covered earlier gives a yes-or-no judgment of whether a plan would work. Planning Accuracy gives a graded score for how closely a plan matches an ideal approach.

![Planning Evaluation covered earlier giving a yes-or-no judgment of whether a plan would work compared with Planning Accuracy giving a graded score for how closely a plan matches an ideal approach](../images/planning-accuracy/1785964965059-609608496.png)

*This comparison shows exactly how planning accuracy adds nuance beyond a simple pass-fail planning check.*

### 3.3 Important components

- The ideal plan a known verified best-practice approach for comparison.
- Step-level comparison checking individual steps against that ideal.
- The planning accuracy score reflecting how closely the two genuinely match.

| Matching mode | Rule | When to use it |
|---|---|---|
| Exact match | Same steps in the same order with nothing extra | Strict workflows such as compliance checks |
| In-order match | Ideal steps appear in order and extra steps are allowed | When extra harmless steps like a lookup are fine |
| Any-order match | Ideal steps all appear in any order | Independent steps such as fetching three reports |
| Precision and recall | Share of agent steps that are ideal and share of ideal steps the agent included | A graded score for comparing agent versions |

A positional check that compares step 1 with step 1 and step 2 with step 2 is a common trap. One missing step early in the plan shifts every later step so a nearly perfect plan scores close to zero. Using the longest common subsequence from the ROUGE-L lesson avoids this because it counts shared steps in order while allowing gaps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A task with a known verified ideal planning approach is chosen.
> - An agent proposes its own plan for the same task.
> - The agent's plan is compared step by step against the known ideal approach.
> - A planning accuracy score reflects how closely the two genuinely match.

### 4.2 Internal processing

A task with a known ideal approach gets chosen an agent proposes its own plan that plan gets compared step by step and a score reflects how closely they match.

![A task with a known verified ideal planning approach chosen an agent proposing its own plan for the same task the agent's plan compared step by step against the known ideal approach a planning accuracy score reflecting how closely the two genuinely match](../images/planning-accuracy/1785964966717-435227237.png)

*This flow is exactly the practical process behind computing a graded comparable planning accuracy score.*

### 4.3 Data flow

Planning Accuracy matters as a graded comparable measure because it gives a concrete number for comparing planning quality across different agent versions reveals a partial planning weakness even when the overall plan passes Planning Evaluation and supports tracking genuine planning improvement over time as a real metric.

![Why planning accuracy matters as a graded comparable measure including giving a concrete number for comparing planning quality across different agent versions revealing a partial planning weakness even when the overall plan passes Planning Evaluation and supporting tracking genuine planning improvement over time as a real metric](../images/planning-accuracy/1785964968487-390745472.png)

*Recognizing these benefits together is exactly why planning accuracy complements the pass-fail Planning Evaluation covered earlier.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A set of test tasks with known verified ideal planning approaches has an agent's proposed plans compared step by step against those known ideal approaches. A planning accuracy score is calculated for every test task individually and aggregated planning accuracy reveals whether the agent's planning genuinely matches expert-level quality.

![A set of test tasks with known verified ideal planning approaches an agent's proposed plans compared step by step against those known ideal approaches a planning accuracy score calculated for every test task individually aggregated planning accuracy revealing whether the agent's planning genuinely matches expert-level quality](../images/planning-accuracy/1785964970241-740550961.png)

*This end-to-end view is exactly how planning accuracy reveals whether an agent's planning genuinely matches expert-level quality across many test tasks.*

### 5.2 Component interaction

- The next lesson covers Goal Completion measuring partial progress toward a goal even within a failed task.
- This complements Planning Evaluation covered earlier giving a graded rather than binary result.
- It also connects to Evaluation Datasets covered earlier that need known ideal plans specifically for this check.

### 5.3 Scalability considerations

Rule based trajectory matching is instant and free. An LLM used as a judge can compare free text plans with an ideal at scale when steps are not plain tool names.

### 5.4 Where it fits in production

Planning accuracy runs as a detailed benchmark for comparing agent versions during development complementing the ongoing Task Success Rate covered in the previous lesson.

---

## 6. Examples

### 6.1 Beginner example

The ideal plan for booking a flight has five steps: search flights then compare prices then select a flight then pay then send the ticket. The agent skips compare prices. Four of its four steps are in the ideal plan in the right order so precision is 1.0. It covered four of five ideal steps so recall is 0.8 and F1 is 0.889.

### 6.2 Intermediate example

Run the same check with a positional comparison. Only step 1 lines up and the score is 0.2 even though one step is missing. The code in section 7 prints both numbers. Then add a second valid ideal plan without the price comparison because comparing prices may be optional for a fixed fare. Scoring against the best matching ideal gives 1.0.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team keeps 150 test tasks each with one to three accepted ideal trajectories written by support experts. Every new agent version is scored with in-order precision and recall. A version that raises recall but drops precision is adding steps so it is checked for extra tool cost before release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a planning accuracy scorer that uses the longest common subsequence for in-order matching and compares it with a naive positional check.

```python
def lcs_length(a, b):
    dp = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(1, len(a) + 1):
        for j in range(1, len(b) + 1):
            if a[i - 1] == b[j - 1]:
                dp[i][j] = dp[i - 1][j - 1] + 1
            else:
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1])
    return dp[-1][-1]


def positional_accuracy(agent_plan, ideal_plan):
    matches = sum(1 for a, i in zip(agent_plan, ideal_plan) if a == i)
    return matches / len(ideal_plan)


def planning_accuracy(agent_plan, ideal_plan):
    in_order = lcs_length(agent_plan, ideal_plan)
    precision = in_order / len(agent_plan)
    recall = in_order / len(ideal_plan)
    f1 = 2 * precision * recall / (precision + recall) if in_order else 0.0
    return {"precision": round(precision, 3), "recall": round(recall, 3), "f1": round(f1, 3)}


def best_against(agent_plan, ideal_plans):
    return max((planning_accuracy(agent_plan, p) for p in ideal_plans), key=lambda s: s["f1"])


if __name__ == "__main__":
    ideal = ["search_flights", "compare_prices", "select_flight", "pay", "send_ticket"]
    agent = ["search_flights", "select_flight", "pay", "send_ticket"]
    print("Positional:", positional_accuracy(agent, ideal))
    print("LCS based: ", planning_accuracy(agent, ideal))

    ideal_plans = [ideal, ["search_flights", "select_flight", "pay", "send_ticket"]]
    print("Best of two ideals:", best_against(agent, ideal_plans))

```

Output:

```text
Positional: 0.2
LCS based:  {'precision': 1.0, 'recall': 0.8, 'f1': 0.889}
Best of two ideals: {'precision': 1.0, 'recall': 1.0, 'f1': 1.0}
```

### 7.2 Code explanation

- positional_accuracy shows the naive approach where one missing step shifts every later comparison.
- planning_accuracy counts ideal steps that appear in the same order in the agent plan using the longest common subsequence.
- best_against scores the plan against several accepted ideal plans and keeps the best result.
- Step names here are exact tool names. For free text steps map them to tool names first or use an LLM judge to decide which steps match.

### 7.3 Best coding practices

- Use semantic comparison not just exact string matching since a genuinely equivalent step can be phrased differently.
- Maintain a genuinely verified ideal plan for each test task since accuracy depends entirely on it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Google Vertex AI's Gen AI evaluation service offers trajectory metrics such as exact match in-order match any-order match precision and recall.
- LangChain's AgentEvals package provides trajectory match evaluators with strict unordered subset and superset modes and an LLM judge option.
- Ragas includes a tool call accuracy metric that compares an agent's tool calls with reference calls.

### 8.2 Frameworks

Evaluation Frameworks covered earlier can be extended to include planning accuracy alongside Task Success Rate covered in the previous lesson.

### 8.3 Tools

Evaluation Datasets covered earlier need known verified ideal plans specifically to support this check.

### 8.4 When to use each

Use Planning Accuracy for a detailed graded development-time benchmark and Task Success Rate covered in the previous lesson for ongoing production monitoring.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a concrete number for comparing planning quality across different agent versions.
- Reveals a partial planning weakness even when the overall plan passes Planning Evaluation covered earlier.

### 9.2 Drawbacks

- Requires a genuinely verified ideal plan for every test task that takes real upfront effort.
- A different but equally valid approach can be unfairly penalized against a single fixed ideal plan.

### 9.3 Trade-offs

Planning accuracy trades some added labeling effort for a genuinely graded comparable measure of planning quality.

### 9.4 Common mistakes

- Using an overly rigid ideal plan unfairly penalizing a genuinely valid alternative approach.
- Relying only on exact string matching missing a semantically equivalent but differently worded step.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks planning accuracy as a development-time benchmark comparing agent versions against a curated set of known ideal plans.

### 10.2 Optimization techniques

Use semantic step-level comparison correctly crediting a genuinely equivalent step phrased differently.

### 10.3 Performance recommendations

Allow for multiple genuinely valid ideal plans per task where appropriate avoiding unfairly penalizing a legitimate alternative approach.

---

## 11. Real Company Usage

### 11.1 Google Vertex AI

The Vertex AI Gen AI evaluation service documents trajectory exact match in-order match any-order match precision and recall metrics for agents.

### 11.2 LangChain AgentEvals

LangChain's open source AgentEvals package compares an agent's trajectory with a reference trajectory in several matching modes.

### 11.3 Ragas

Ragas provides agent metrics including tool call accuracy against reference tool calls for teams evaluating tool using agents.

### 11.4 PlanBench

PlanBench checks language model plans for classic planning domains against ground truth with an automatic validator.

### 11.5 Production architecture

A typical production setup stores accepted ideal trajectories with each test task scores every agent version with in-order precision and recall during development and keeps Task Success Rate as the production metric.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a planning accuracy benchmark for an AI agent.

### 12.2 Step-by-step implementation

1. Define a set of test tasks with known verified ideal planning approaches.
2. Have your agent propose its own plans for those same tasks.
3. Compare each agent plan step by step against its corresponding ideal plan.
4. Describe how you would use this score to compare two different agent versions.

### 12.3 Production-ready approach

A production-ready approach maintains a curated set of ideal plans uses semantic comparison and tracks planning accuracy across agent versions during development.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an overly rigid ideal plan unfairly penalizing a genuinely valid alternative approach an agent proposed.

### 13.2 Debugging techniques

When planning accuracy looks surprisingly low manually review whether the agent's plan is genuinely worse or just legitimately different.

### 13.3 Monitoring

Track planning accuracy across agent versions during development similar to Continuous Evaluation covered earlier.

### 13.4 Logging

Log every agent plan alongside its comparison to the ideal supporting later review of a specific weakness.

### 13.5 Security

Ensure the ideal plans used for comparison come from a trusted verified expert source.

### 13.6 Cost optimization

Catching a planning weakness through this detailed benchmark is cheaper than discovering it through repeated real task failures.

---

## 14. Summary

### 14.1 Key takeaways

- Planning Accuracy measures how closely an agent's plan matches a known verified ideal approach.
- It gives a graded comparable score complementing the pass-fail Planning Evaluation covered earlier.
- It supports tracking genuine planning improvement across agent versions over time.

### 14.2 Important points to remember

- Use semantic comparison not just exact matching when checking step-level alignment.
- Allow for multiple valid ideal plans where genuinely appropriate.
- The next lesson covers Goal Completion measuring partial progress toward a goal even within a failed task.

### 14.3 Quick revision

Planning Accuracy compares an agent's proposed plan against a known verified ideal approach giving a graded trackable score for planning quality. The next lesson covers Goal Completion measuring partial progress toward a goal even within a failed task.

