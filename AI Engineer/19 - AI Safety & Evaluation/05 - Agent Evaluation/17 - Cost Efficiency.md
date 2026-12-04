# Cost Efficiency

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/cost-efficiency

Workflow Success Rate covered in the previous lesson measured how often a complete process finishes. This lesson closes the Agent Evaluation module with Cost Efficiency. It asks what each successful outcome costs once every model call and retry and failed attempt is counted and whether that cost is worth the value delivered.

![An agent genuinely completing real tasks but at a real compute cost cost efficiency measuring how much real value it delivers per unit of that real cost a clear number showing whether an agent is genuinely worth what it actually costs](../images/cost-efficiency/1785966187608-476636866.png)

*This is exactly what cost efficiency measures: whether an agent's real delivered value genuinely justifies what it actually costs to run.*

---

## 1. Introduction

### 1.1 What is it?

Cost Efficiency measures how much an agent spends to produce each successful outcome and compares it with the value of that outcome. The main number is cost per successful task. It is total spend on all attempts divided by the number of successes. Failed attempts still burn tokens so they are included in the spend.

### 1.2 Why does it exist?

Task Success Rate covered earlier tells you whether an agent works. It says nothing about whether it is affordable. Two agents can both reach 90 percent success while one costs ten times more per task because it uses a bigger model or more turns or more retries. Cost Efficiency exists so that accuracy and cost are judged together.

### 1.3 Why should you learn it?

Agent bills grow fast because each turn resends the growing conversation and every tool result. A design that is fine for 100 test tasks can be unaffordable at 100000 real tasks a day. This lesson closes the Agent Evaluation module and links it to Cost Evaluation covered earlier in RAG Evaluation and Cost Monitoring covered earlier in Deployment and LLMOps.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A courier company could send every parcel by air. Almost all would arrive on time but most of the money would be wasted on parcels that a truck would have delivered just as well. Smart couriers pick the cheapest option that still meets the promise. Cost efficiency asks an agent team to make the same choice for each task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team in Hyderabad launched an agent on the largest available model. It resolved 92 percent of tickets. At launch volume the monthly API bill was higher than the salary cost of the agents it replaced. Measuring cost per resolved ticket showed that two thirds of tickets were simple and a small model could solve them. Routing those to the small model cut the cost per resolution sharply while overall success went up.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Accuracy alone pushes teams toward bigger models and longer agent loops. Cost alone pushes toward cheap and unreliable agents. Cost efficiency is needed to find the configurations that give the most success for the money. Researchers call these the Pareto frontier.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cost per attempt | Average spend on one run including all model calls and tool calls |
| Cost per successful task | Total spend on all attempts divided by the number of successes |
| Value per success | What a successful task is worth such as minutes of human work saved or revenue protected |
| Net value | Successes multiplied by value per success minus total spend |
| Pareto frontier | The set of configurations where you cannot get higher success without paying more |
| Model routing | Sending easy tasks to a cheap model and hard or failed ones to a stronger model |

### 3.2 Fundamental principles

Measure cost per success and not cost per call. A cheap model that needs three retries can cost more per success than a pricier model that gets it right first time. Always report success rate and cost together. A cost number without a success number or a success number without a cost number can make almost any agent look good.

![Task Success Rate covered earlier checking whether tasks actually get completed at all compared with Cost Efficiency checking how much real value that completion delivers relative to its real cost](../images/cost-efficiency/1785966189772-370642653.png)

*This comparison shows exactly why cost efficiency matters alongside not instead of genuine task success.*

### 3.3 Important components

- Token usage per call read from the API response usage fields for input and output and cached tokens.
- Tool and infrastructure costs such as search API fees and sandbox time.
- Success labels from the task or workflow evaluation covered earlier in this module.
- A value estimate per success agreed with the business.
- A comparison across configurations to find the cheapest one that meets the success target.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the agent on a fixed task set and record tokens and tool fees for every attempt.
> - Convert usage to money using the provider's current price sheet.
> - Divide total spend by the number of successful tasks.
> - Repeat for each candidate configuration and compare success and cost per success side by side.

### 4.2 Internal processing

Every model response returns usage counts. The harness multiplies input tokens by the input price and output tokens by the output price and adds tool fees. It sums this over every attempt including failures. Dividing by the number of successes gives cost per success. Subtracting total spend from total value gives net value.

![An agent completing many real tasks each consuming real compute and API usage the real cost of each completed task tracked directly the value delivered per task compared against that real actual cost cost efficiency reflecting whether the agent genuinely delivers worthwhile value for its real spend](../images/cost-efficiency/1785966191464-532233915.png)

*This flow is exactly the practical process behind measuring whether an agent's real delivered value genuinely justifies its real cost.*

### 4.3 Data flow

Usage counts flow from each API response into the trace. A cost job joins them with the price table and with the success label from evaluation. The output is one row per configuration with success rate and spend and cost per success and net value. That table goes into the decision on which model and prompt and loop design to ship.

![Why cost efficiency matters for a genuinely sustainable agent including an agent being able to genuinely succeed at tasks yet still be too expensive to run at real scale revealing whether a more expensive agent configuration actually delivers proportionally more real value and directly connecting to Cost Evaluation covered earlier in RAG Evaluation applied to agents specifically](../images/cost-efficiency/1785966193198-352112359.png)

*Recognizing these benefits together is exactly why cost efficiency matters alongside reliability for a genuinely sustainable real agent deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture adds a cost layer to the evaluation harness from earlier lessons. A tracer records token usage per call. A price table maps model names to prices. An aggregator combines cost with success labels per configuration and per task type. In production the same tracer feeds Cost Monitoring dashboards so evaluation numbers and real bills can be compared.

![An agent handling real production task volume continuously real compute and API cost tracked for every completed task individually value delivered per task compared against that real cost to compute a genuine efficiency ratio cost efficiency confirming whether the agent is genuinely sustainable at real production scale](../images/cost-efficiency/1785966195394-728598405.png)

*This end-to-end view is exactly how cost efficiency confirms whether an agent is genuinely sustainable not just reliable at real production scale.*

### 5.2 Component interaction

- The next module covers Prompt Evaluation and starts with Prompt A/B Testing.
- Cost Evaluation covered earlier in RAG Evaluation applied the same idea to a retrieval pipeline. Agents add multi-turn loops and retries that make cost far less predictable.
- Cost efficiency depends on Task Success Rate and Workflow Success Rate covered earlier because only successes deliver value.

### 5.3 Scalability considerations

Multiply cost per attempt by expected daily volume before launch. Remember that agent cost grows faster than linearly with turns because each turn resends the history. Cap the number of turns and tool calls per task so a single confused run cannot cost a hundred times the average.

### 5.4 Where it fits in production

Cost efficiency is measured offline when choosing a configuration and tracked online per task type after launch. A rise in cost per success with steady traffic usually means the agent is looping or retrying more than before.

---

## 6. Examples

### 6.1 Beginner example

An agent attempts 100 tasks. Spend is Rs 300 and 80 tasks succeed. Cost per attempt is Rs 3 but cost per success is Rs 300 divided by 80 which is Rs 3.75. If each success saves Rs 40 of support staff time the net value is 80 times 40 minus 300 which is Rs 2900.

### 6.2 Intermediate example

The code below compares three configurations on the same 100 tasks. The large model succeeds most often alone. The small model is far cheaper but succeeds less often. A router that tries the small model first and sends its 16 failures to the large model gets the highest success rate at a fraction of the large model's spend.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many teams use this routing pattern. They first measure cost per success for each model on a labelled task set. They then send easy task types to a small model and keep a stronger model for hard cases or as a fallback. The measurement is repeated whenever prices change or a new model is released.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code estimates per run cost from token counts that grow each turn. It then compares three configurations on success rate and total spend and cost per success and net value. Prices are illustrative rupee prices per million tokens and not any provider's real price list.

```python
PRICE_PER_MILLION = {"large": (200.0, 800.0), "small": (15.0, 60.0)}
VALUE_PER_SUCCESS = 40.0


def run_cost(model, turns, system=1500, user_and_tool=600, reply=250):
    input_tokens = sum(system + i * (user_and_tool + reply) + user_and_tool for i in range(turns))
    output_tokens = turns * reply
    price_in, price_out = PRICE_PER_MILLION[model]
    return (input_tokens * price_in + output_tokens * price_out) / 1_000_000


def summarise(name, attempts, successes, spend):
    rate = successes / attempts
    per_success = spend / successes
    net = successes * VALUE_PER_SUCCESS - spend
    print(f"{name:<13} success {rate:.0%} | spend Rs {spend:6.2f} | per success Rs {per_success:5.2f} | net value Rs {net:7.2f}")


if __name__ == "__main__":
    print("Input tokens per turn in a 6 turn run:",
          [1500 + i * 850 + 600 for i in range(6)])

    large_spend = 100 * run_cost("large", turns=6)
    small_spend = 100 * run_cost("small", turns=8)
    router_spend = 100 * run_cost("small", turns=8) + 16 * run_cost("large", turns=6)

    summarise("large only", 100, 92, large_spend)
    summarise("small only", 100, 84, small_spend)
    summarise("small + large", 100, 96, router_spend)

```

Running it prints:

```text
Input tokens per turn in a 6 turn run: [2100, 2950, 3800, 4650, 5500, 6350]
large only    success 92% | spend Rs 627.00 | per success Rs  6.82 | net value Rs 3053.00
small only    success 84% | spend Rs  72.90 | per success Rs  0.87 | net value Rs 3287.10
small + large success 96% | spend Rs 173.22 | per success Rs  1.80 | net value Rs 3666.78
```

### 7.2 Code explanation

- The first line shows why agents get expensive. Each turn resends the system prompt and all earlier turns so input tokens grow every turn.
- run_cost converts token counts to rupees with separate input and output prices because output tokens usually cost several times more.
- summarise divides total spend by successes so failed attempts are paid for by the successful ones.
- The router spends more than the small model alone but under a third of what the large model spends. Its 96 successes give it the highest net value of the three.
- In a real system read input and output and cached token counts from each API response usage field instead of estimating them.

### 7.3 Best coding practices

- Count tokens from the API response usage fields and keep a dated price table because prices change often.
- Include failed and retried attempts in spend.
- Report success rate and cost per success together for every configuration you compare.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI and Anthropic SDK responses include a usage object with input and output token counts and cached token counts. This is the raw data for any cost calculation.
- Langfuse and LangSmith record token usage and cost per trace. LiteLLM tracks spend per key and per model across many providers.

### 8.2 Frameworks

Cost Evaluation covered earlier in RAG Evaluation gave the base method. For agents add per turn context growth and retries and tool fees. Princeton's Holistic Agent Leaderboard reports cost next to accuracy for agent benchmarks so you can see the trade off.

### 8.3 Tools

Provider dashboards show total spend. Tracing tools break it down per trace and per user and per feature. A simple pandas table joined with your success labels is enough to compute cost per success.

### 8.4 When to use each

Use cost per success to choose between configurations. Use cost per attempt and token caps to stop runaway runs. Use net value to explain the result to the business.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows whether an agent that works is also affordable at real volume.
- Reveals when a bigger model or longer loop buys too little extra success for its price.
- Guides concrete savings such as routing and caching and turn limits.

### 9.2 Drawbacks

- Value per success is an estimate and different teams may disagree on it.
- Prices change often so old results need recalculating.
- Pushing cost down too hard can lower success and user trust.

### 9.3 Trade-offs

Cost and success usually trade against each other. The goal is not the cheapest agent. It is the configuration on the Pareto frontier that meets your success target at the lowest cost per success.

### 9.4 Common mistakes

- Reporting cost per call or per attempt instead of cost per success.
- Leaving out failed attempts and retries from spend.
- Cutting cost without rechecking Task Success Rate and Workflow Success Rate covered earlier.

---

## 10. Best Practices

### 10.1 Industry standards

Agent research increasingly reports cost next to accuracy. The 2024 paper AI Agents That Matter from Princeton argued that agent benchmarks must report cost and showed that simple baselines can match complex agents at much lower cost. Production teams follow the same rule when choosing models.

### 10.2 Optimization techniques

Common optimisations are routing easy tasks to small models and caching the stable prefix of prompts. Others are trimming tool results before they enter context and capping turns and using batch APIs for work that does not need an instant answer.

### 10.3 Performance recommendations

Optimise one change at a time and rerun the success evaluation after each one. A cheaper configuration is only better if it still meets the success target.

---

## 11. Real Company Usage

### 11.1 AI Agents That Matter

This 2024 paper by Sayash Kapoor and Arvind Narayanan and colleagues at Princeton showed that many agent papers reported accuracy without cost. It plotted accuracy against cost and found that simple retry baselines sat on the Pareto frontier for HumanEval while some complex agent designs cost far more for no clear gain.

### 11.2 Holistic Agent Leaderboard

Princeton's Holistic Agent Leaderboard runs agents on public benchmarks and reports both accuracy and the dollar cost of each run. It makes cost efficiency visible in the same table as success.

### 11.3 Aider leaderboard

The open source coding assistant Aider publishes a coding benchmark leaderboard that lists the percent of tasks solved and the cost of running the benchmark for each model. Readers can pick a model by success per rupee instead of success alone.

### 11.4 RouteLLM

RouteLLM is an open source framework from LMSYS and UC Berkeley researchers released in 2024. It trains routers that decide per query whether a cheap model is good enough or a strong model is needed. Their paper reported large cost savings while keeping most of the strong model's quality.

### 11.5 Batch APIs

OpenAI and Anthropic both offer batch APIs that process requests asynchronously within about 24 hours at roughly half the normal price. Offline agent evaluation runs and other jobs that do not need instant answers are good candidates.

### 11.6 Prompt caching

OpenAI and Anthropic both offer prompt caching. Repeated prompt prefixes such as a long system prompt and tool definitions are billed at a large discount when reused. Agents resend the same prefix every turn so caching directly lowers cost per success.

### 11.7 Production architecture

A typical setup records token usage on every call. It computes cost per success per configuration in offline evaluation and tracks it per task type in production. It enforces turn and budget caps per task and uses routing and caching to stay on the cost efficient side of the frontier.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Measure cost efficiency for a small research agent that searches the web and writes a summary.

### 12.2 Step-by-step implementation

1. Create 20 research tasks with a clear pass rule for each summary.
2. Run the agent with a large model and then with a small model and log token usage from each response.
3. Compute success rate and total spend and cost per success for both.
4. Try a router that falls back to the large model when the small model fails and compare all three on net value.

### 12.3 Production-ready approach

A production ready approach logs usage per call and keeps a dated price table. It reports success and cost per success for every release and caps turns and spend per task. It reviews routing rules whenever prices or models change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent loop that keeps calling a tool after it already has the answer. Another is pasting full tool outputs such as whole web pages into context every turn. Both raise cost without raising success.

### 13.2 Debugging techniques

Sort tasks by cost and open the most expensive traces. Look for repeated tool calls and very long tool outputs and many retries. Then check whether a smaller model succeeds on those task types.

### 13.3 Monitoring

Track cost per success per task type daily as Cost Monitoring covered earlier describes. Alert when it rises sharply even if total spend still looks normal.

### 13.4 Logging

Log model name and input tokens and output tokens and cached tokens and tool fees with the task id and success label. Cost per success cannot be computed without the success label next to the spend.

### 13.5 Security

Set per user and per task spending caps. A sudden cost spike can mean abuse such as someone using your agent as a free general chatbot or a prompt injection that makes the agent loop.

### 13.6 Cost optimization

Cost efficiency is itself the cost optimisation tool. Measure it before and after each change and keep only the changes that lower cost per success without dropping success below target.

---

## 14. Summary

### 14.1 Key takeaways

- Cost Efficiency compares what an agent spends per successful task with the value of that task.
- Count failed attempts and retries in spend and divide by successes.
- Routing and caching and turn caps often cut cost while keeping success.

### 14.2 Important points to remember

- Always report success rate and cost per success together.
- Recheck results when prices or models change.
- The next module covers Prompt Evaluation and starts with Prompt A/B Testing.

### 14.3 Quick revision

Cost Efficiency measures cost per successful task by dividing all spend including failures by the number of successes and weighs it against the value each success brings. It completes the Agent Evaluation module. The next module covers Prompt Evaluation and starts with Prompt A/B Testing.

