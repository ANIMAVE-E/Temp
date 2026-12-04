# Static vs Adaptive Agents

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-static-vs-adaptive-agents

Most agents ship as fixed programs. The prompt and the model and the rules stay the same until a developer changes them. Such an agent behaves the same on its thousandth day as on its first. That is safe and easy to test but the world around it moves. Users change what they want and seasons change and new kinds of questions arrive. **A static agent** never learns from what happens after it acts. **An adaptive agent** records outcomes such as a purchase or a thumbs up and uses them to change later choices. Adaptation can be as light as remembering which answer worked or as heavy as retraining the model. It brings gains and also new risks so it must be measured and limited.

![The agent acts. The outcome is recorded. The agent updates what it prefers. Checks keep the change safe. The next choice is better](../images/aad-static-vs-adaptive-agents/overview.png)

*Learning from what happened.*

This lesson compares static and adaptive agents and the levels of adaptation. It also covers the risks that come with learning in production. A Python example then runs a craft shop helper for a whole season both ways.

---

## 1. Understanding Adaptation

These words come up throughout this module.

- **Static agent:** An agent whose behaviour stays fixed until people change it.
- **Adaptive agent:** An agent that changes its behaviour using outcomes it observes.
- **Outcome signal:** Something that shows whether an action worked such as a purchase.
- **Exploration:** Trying a less favoured option now and then to keep learning.
- **Drift:** A slow change in users or data that makes old behaviour worse.
- **Guardrail:** A limit that stops learning from going in a harmful direction.

> 💡 **Think of It Like This**
> 
> Think of two stall keepers at the Saturday craft market near Bolpur. One always puts leather bags at the front because that is how his father set up the stall. Another watches what sells each week and moves the best sellers forward.
> 
> She still keeps a few new items at the side to see if tastes are changing. She never removes the items her regular buyers ask for by name.
> 
> **The first keeper is a static agent. Moving best sellers forward is adaptation. Keeping new items at the side is exploration and keeping the regulars' items is a guardrail.**

---

## 2. A Real Story: The Same Bag Every Time

Bolpur is a town in Birbhum district of West Bengal next to Santiniketan. Its markets sell kantha embroidery and leather goods and dokra metal craft.

### 2.1 The Setup

A craft cooperative in Bolpur ran an online shop with a chat helper that suggested a product to each visitor. Secretary Ananya Mondal wanted more sales from visitors who were not sure what to buy. Developer Subhankar Bagdi wrote a fixed rule to suggest leather bags because they sold well the previous spring.

### 2.2 What Went Wrong

By November tourists were coming for the winter fair and asked for kantha stoles. The helper kept suggesting leather bags. Few visitors bought them and the helper had no way to notice.

Sales through the helper fell to a few a day while the stoles in the warehouse sold only to walk in buyers.

![The agent always suggested leather bags. Buyers wanted kantha stoles. The agent never noticed. Sales fell all winter](../images/aad-static-vs-adaptive-agents/stuck.png)

*Fixed behaviour in a changing world.*

### 2.3 Letting It Learn

Subhankar changed the helper so it could learn from sales.

> 💡 **Step by Step**
> 
> - Each suggestion and whether it sold was recorded.
> - The helper kept a recent sales rate for each product.
> - It suggested the product with the best recent rate most of the time.
> - One visitor in ten saw a random product so learning never stopped.
> - Only the last 200 results per product counted so old seasons faded.
> - Ananya checked the weekly numbers before any rule change went live.

---

## 3. Levels of Adaptation

Agents can adapt at different depths with different costs.

![An agent can adapt through memory of past outcomes or better prompts or rules learned from feedback or fine tuned model weights](../images/aad-static-vs-adaptive-agents/ways.png)

*From light to heavy.*

| Level | What Changes | Speed and Risk |
|---|---|---|
| Memory | Stored facts and past results | Fast and easy to undo |
| Prompt | Instructions and examples | Fast and needs testing |
| Rules and ranking | Which option is chosen | Fast and needs limits |
| Fine tuning | The model weights | Slow and costly to undo |

> **Golden Rule**
> 
> Start with the lightest kind of adaptation that solves the problem. Memory and ranking changes are easy to watch and easy to roll back.

---

## 4. When Static Is Better

Learning is not always welcome.

| Situation | Better Choice |
|---|---|
| Rules set by law or policy | Static |
| Very few outcomes to learn from | Static |
| Tastes change often | Adaptive |
| Many users with clear signals | Adaptive |
| High harm from a wrong change | Static with human review |

---

## 5. Risks of Adapting

An agent that learns can also learn the wrong thing.

- **Feedback loops:** Items shown more get more sales and look better than they are.
- **Bad signals:** Clicks may reward catchy answers and not correct ones.
- **Manipulation:** Users can push the agent with fake feedback.
- **Uneven harm:** A change that lifts the average can quietly hurt one group of users. Check results per group and not only in total.
- **Hard to test:** Behaviour keeps moving so old test results expire.

---

## 6. Static and Adaptive in Python

This example sends 1200 visitors to a craft shop helper. Each product has a hidden chance of selling and the chances shift toward kantha stoles after visitor 600 when winter starts. The static helper always suggests leather bags. The adaptive helper tracks recent sales per product and explores one time in ten.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed so the numbers repeat.

```python
import random

ITEMS = ["leather bag", "kantha stole", "dokra figure", "terracotta lamp"]
TRUE_BUY = {
    "leather bag": 0.06,
    "kantha stole": 0.22,
    "dokra figure": 0.10,
    "terracotta lamp": 0.08,
}
SEASON_CHANGE = 600
WINTER_BUY = {"kantha stole": 0.30, "leather bag": 0.05, "dokra figure": 0.07, "terracotta lamp": 0.04}


def buy_chance(item, visitor):
    return (WINTER_BUY if visitor >= SEASON_CHANGE else TRUE_BUY)[item]


class StaticAgent:
    name = "static"

    def pick(self, rng):
        return "leather bag"

    def learn(self, item, bought):
        pass


class AdaptiveAgent:
    name = "adaptive"

    def __init__(self, explore=0.1, memory=200):
        self.explore = explore
        self.memory = memory
        self.history = {item: [] for item in ITEMS}

    def rate(self, item):
        h = self.history[item][-self.memory:]
        return (sum(h) + 1) / (len(h) + 2)

    def pick(self, rng):
        if rng.random() < self.explore:
            return rng.choice(ITEMS)
        return max(ITEMS, key=self.rate)

    def learn(self, item, bought):
        self.history[item].append(1 if bought else 0)


def simulate(agent, visitors=1200, seed=11):
    rng = random.Random(seed)
    sales = 0
    blocks = []
    block = 0
    for v in range(visitors):
        item = agent.pick(rng)
        bought = rng.random() < buy_chance(item, v)
        agent.learn(item, bought)
        sales += bought
        block += bought
        if (v + 1) % 300 == 0:
            blocks.append(block)
            block = 0
    return sales, blocks


def main():
    print("1200 visitors in blocks of 300 (season changes after visitor 600)")
    for agent in (StaticAgent(), AdaptiveAgent()):
        sales, blocks = simulate(agent)
        print(f"  {agent.name:<9} sales per block {blocks}  total {sales}")
        if isinstance(agent, AdaptiveAgent):
            best = max(ITEMS, key=agent.rate)
            rates = {i: round(agent.rate(i), 2) for i in ITEMS}
            print(f"  adaptive now leads with {best}  learned rates {rates}")


main()
```

### 6.2 What You Will See

Save the file as static_vs_adaptive.py and run `python static_vs_adaptive.py`.

```text
1200 visitors in blocks of 300 (season changes after visitor 600)
  static    sales per block [19, 16, 8, 13]  total 56
  adaptive  sales per block [52, 78, 90, 80]  total 300
  adaptive now leads with kantha stole  learned rates {'leather bag': 0.07, 'kantha stole': 0.29, 'dokra figure': 0.12, 'terracotta lamp': 0.19}
```

### 6.3 How the Code Works

1. **TRUE_BUY and WINTER_BUY.** Hidden sale chances before and after the season change.
2. **StaticAgent.** Always picks the same product and ignores results.
3. **AdaptiveAgent.rate.** Estimates a sale rate from the last 200 results. Adding 1 to sales and 2 to visits is called Laplace smoothing. It gives a new product a fair starting rate of 0.5 instead of zero.
4. **AdaptiveAgent.pick.** Picks the best rate nine times in ten and a random product otherwise. This is the epsilon greedy strategy from the multi armed bandit problem with epsilon set to 0.1.
5. **simulate.** Runs the visitors and counts sales in blocks of 300.

Look at the totals. The static helper made 56 sales and got worse in winter. The adaptive helper made 300 sales and its third block was its best because stoles sold even better in winter. Its learned rates put kantha stoles clearly on top.

### 6.4 Try These Changes Yourself

1. Set explore to zero and see if the helper still finds stoles.
2. Set memory to 5000 and see how slowly it reacts to winter.
3. Add a rule that leather bags must be shown to at least one visitor in twenty.

---

## 7. Common Mistakes

These mistakes make adaptation useless or harmful.

### 7.1 Mistakes Teams Make

- Learning from clicks when the goal is correct answers.
- No exploration so the agent stops learning early.
- Counting old results forever so seasons never fade.
- No limits on how far behaviour can move.
- No record of what the agent learned and when.
- Adapting in areas set by law or policy.

> **Golden Rule**
> 
> Measure an adaptive agent against a fixed version. Without that comparison you cannot tell learning from luck.

---

## 8. Interview Questions

These questions check whether you understand static and adaptive agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a static agent? | One whose behaviour stays fixed until people change it. |
| What does an adaptive agent need? | Outcome signals it can learn from. |
| Why explore? | So the agent keeps learning about options it rarely picks. |
| Name a light form of adaptation. | Remembering past outcomes or ranking choices. |
| When should an agent stay static? | When rules are fixed by policy or signals are rare. |
| What is a feedback loop risk? | Shown items look better only because they are shown more. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Static agents are safe but cannot follow change.
- Adaptive agents learn from outcome signals.
- Start with light adaptation like memory and ranking.
- Explore a little and let old results fade.
- Limit and measure every change.

### 9.2 What Comes Next

The richest signal comes from the people using the agent. The next lesson **Learning from User Feedback** covers how to turn what users say into better behaviour.

