# Bayesian Networks

*AI Engineer › Machine Learning Fundamentals › Probability-Based Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/bayesian-networks

The previous module was about tuning models. This module moves to probability-based models that describe uncertainty explicitly. It opens with Bayesian Networks which model how variables influence each other through a graph of conditional probabilities.

![Weather and traffic connected in a directed graph of probabilistic dependencies leading to being late to work](../images/bayesian-networks/1785842424756-159740715.png)

*This is exactly what a Bayesian network represents: how different variables probabilistically influence each other through a directed graph.*

---

## 1. Introduction

### 1.1 What is it?

A Bayesian Network is a graph-based model that represents variables and the probabilistic relationships between them showing how some variables influence others.

Formally it is a directed acyclic graph (DAG). Every node is a random variable and an arrow from A to B means B's probability is written directly in terms of A. Acyclic means you can never follow the arrows and come back to where you started. The whole joint distribution then factorises into small pieces: P(X1 ... Xn) = Π P(Xi | parents of Xi).

### 1.2 Why does it exist?

Real-world situations involve many interconnected causes and effects. Storing a full joint probability table for 20 yes or no variables needs 2^20 (over a million) numbers. A Bayesian network only needs one small table per variable given its parents. That makes the model compact enough to write down and to reason with.

### 1.3 Why should you learn it?

Bayesian networks are used wherever reasoning under uncertainty must be explainable such as medical diagnosis fault finding and risk assessment. They also teach the ideas of conditional independence and inference that reappear in Hidden Markov Models and probabilistic programming.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor reasoning about whether a patient has a certain disease based on several symptoms each influenced by different underlying causes is doing exactly what a Bayesian network models mathematically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A risk management team wants to understand how several interconnected factors like weather supply delays and demand spikes jointly affect the chance of a shipping delay. A Bayesian network captures exactly these interconnected relationships.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Bayesian networks reasoning about many interconnected uncertain causes and effects would require tracking an unmanageable number of separate probability calculations by hand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Node | A random variable in the network like Rain or WetGrass |
| Edge | A directed arrow showing that one variable's probability depends directly on another |
| Parent | A node with an arrow pointing into the current node |
| Conditional probability table (CPT) | A table giving the probability of each value of a variable for every combination of its parents' values |
| Evidence | Variables whose values you have observed |
| Inference | Computing the probability of unobserved variables given the evidence |

### 3.2 Fundamental principles

Each variable depends directly only on its parents. Once the parents are known it is independent of every other variable that is not one of its descendants. Arrows are often drawn from cause to effect because that makes the tables easy to fill in. Strictly though an edge only encodes probabilistic dependence. A network learned from data alone does not prove causation.

![Rain and sprinkler both pointing to wet grass and wet grass pointing to slippery sidewalk](../images/bayesian-networks/1785752753072-416812507.png)

*This simple graph structure captures a chain of cause and effect that would be much harder to reason about without a visual model.*

### 3.3 Important components

- Nodes representing each random variable in the network.
- Directed edges that together form a graph with no cycles.
- Conditional probability tables that quantify how strongly each variable depends on its parents.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the relevant variables and how they influence each other.
> - Draw directed edges connecting causes to their effects.
> - Define a conditional probability table for each variable based on its parents.
> - Use the network to calculate probabilities for new questions in either direction.

### 4.2 Internal processing

To answer a query such as P(Rain | WetGrass = yes) the network multiplies the relevant table entries to get the joint probability of every combination consistent with the evidence. It then adds up (marginalises) over the variables you do not care about and divides by the total. Variable elimination does the same thing but sums variables out in a clever order so it does not have to list every combination.

### 4.3 Data flow

Observed evidence enters at some nodes. Its effect spreads through the graph in both directions. It goes down to children (prediction) and up to parents (diagnosis). An interesting case is explaining away. When two causes share an effect learning that one cause is true makes the other less likely.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Bayesian network supports reasoning in both directions: forward predicting an effect from a known cause and backward inferring a likely cause from an observed effect. The same network handles both.

![Forward reasoning going from a known cause to predict the effect backward reasoning going from an observed effect to infer the likely cause and the same network supporting both directions](../images/bayesian-networks/1785752754266-366213124.png)

*This bidirectional reasoning is one of the most powerful and distinctive features of Bayesian networks.*

### 5.2 Component interaction

- Bayesian networks build on the same probability rules as Naive Bayes from Module 11. Naive Bayes is actually a tiny Bayesian network where the class points to every feature and features have no arrows between them.
- Bayes' theorem conditional probability and independence from the Statistics and Probability sub course are the maths underneath every query.
- Hidden Markov Models covered next are a special Bayesian network repeated over time steps.

### 5.3 Scalability considerations

Exact inference is cheap for tree shaped networks but in general it is NP-hard. Its cost grows exponentially with how tangled the graph is (its treewidth). Large networks therefore use approximate inference such as sampling (likelihood weighting or Gibbs sampling) or loopy belief propagation.

### 5.4 Where it fits in production

Bayesian networks are used in production for diagnostic systems fault troubleshooting and risk assessment tools. In these settings the structure is designed with domain experts and the probabilities are estimated from data.

---

## 6. Examples

### 6.1 Beginner example

Take the classic network where Rain and Sprinkler both point to WetGrass. Rain has a prior of 0.2 and the sprinkler is on 40 percent of the time. The code below answers queries by enumerating all eight combinations of the three variables. This is exact inference in its simplest form.

```python
from itertools import product

p_rain = {1: 0.2, 0: 0.8}
p_sprinkler = {1: 0.4, 0: 0.6}
p_wet_given = {(0, 0): 0.0, (0, 1): 0.9, (1, 0): 0.9, (1, 1): 0.99}

def joint(rain, sprinkler, wet):
    p_wet = p_wet_given[(rain, sprinkler)]
    return p_rain[rain] * p_sprinkler[sprinkler] * (p_wet if wet == 1 else 1 - p_wet)

def query(target, evidence):
    totals = {0: 0.0, 1: 0.0}
    for rain, sprinkler, wet in product([0, 1], repeat=3):
        world = {"Rain": rain, "Sprinkler": sprinkler, "WetGrass": wet}
        if all(world[k] == v for k, v in evidence.items()):
            totals[world[target]] += joint(rain, sprinkler, wet)
    return totals[1] / (totals[0] + totals[1])

print("P(Rain) before any evidence:", p_rain[1])
print("P(WetGrass | Rain):", round(query("WetGrass", {"Rain": 1}), 4))
print("P(Rain | WetGrass):", round(query("Rain", {"WetGrass": 1}), 4))
print("P(Rain | WetGrass, Sprinkler on):", round(query("Rain", {"WetGrass": 1, "Sprinkler": 1}), 4))
```

```text
P(Rain) before any evidence: 0.2
P(WetGrass | Rain): 0.936
P(Rain | WetGrass): 0.3939
P(Rain | WetGrass, Sprinkler on): 0.2157
```

Seeing wet grass raises the chance of rain from 0.2 to about 0.39. That is backward reasoning from effect to cause. Learning that the sprinkler was on drops it back to about 0.22 because the sprinkler already explains the wet grass. That is explaining away.

### 6.2 Intermediate example

In practice the tables are learned from data. When every variable is observed this is just counting. P(WetGrass | Rain Sprinkler) is the fraction of rows with wet grass inside each Rain and Sprinkler group. The code simulates 20,000 days from the network and recovers the tables.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
n = 20000
rain = rng.random(n) < 0.2
sprinkler = rng.random(n) < 0.4
p_wet = np.select([rain & sprinkler, rain | sprinkler], [0.99, 0.9], default=0.0)
wet = rng.random(n) < p_wet

data = pd.DataFrame({"Rain": rain.astype(int), "Sprinkler": sprinkler.astype(int), "WetGrass": wet.astype(int)})

cpt = data.groupby(["Rain", "Sprinkler"])["WetGrass"].mean().round(3)
print("Learned P(WetGrass = 1 | Rain, Sprinkler):")
print(cpt.to_string())
print("Learned P(Rain = 1):", round(data["Rain"].mean(), 3))
```

```text
Learned P(WetGrass = 1 | Rain, Sprinkler):
Rain  Sprinkler
0     0            0.000
      1            0.903
1     0            0.904
      1            0.991
Learned P(Rain = 1): 0.198
```

Learning the structure itself (which arrows exist) is a harder search problem handled by score based methods such as hill climbing with a BIC score or by constraint based methods such as the PC algorithm.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical decision support is the best known use. The QMR-DT network modelled around 600 diseases and 4,000 findings. The Pathfinder system helped pathologists diagnose lymph node diseases.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete enumeration code is in 6.1 and runs with plain Python. For real networks use a library. Here is the same network in pgmpy (pip install pgmpy). Its queries return the same probabilities as the enumeration above: 0.3939 for rain given wet grass and 0.2157 once the sprinkler is known to be on.

```python
from pgmpy.models import DiscreteBayesianNetwork
from pgmpy.factors.discrete import TabularCPD
from pgmpy.inference import VariableElimination

model = DiscreteBayesianNetwork([("Rain", "WetGrass"), ("Sprinkler", "WetGrass")])

cpd_rain = TabularCPD("Rain", 2, [[0.8], [0.2]])
cpd_sprinkler = TabularCPD("Sprinkler", 2, [[0.6], [0.4]])
cpd_wetgrass = TabularCPD(
    "WetGrass", 2,
    [[1.0, 0.1, 0.1, 0.01],
     [0.0, 0.9, 0.9, 0.99]],
    evidence=["Rain", "Sprinkler"], evidence_card=[2, 2],
)

model.add_cpds(cpd_rain, cpd_sprinkler, cpd_wetgrass)
assert model.check_model()

inference = VariableElimination(model)
print(inference.query(variables=["Rain"], evidence={"WetGrass": 1}))
print(inference.query(variables=["Rain"], evidence={"WetGrass": 1, "Sprinkler": 1}))
```

### 7.2 Code explanation

- DiscreteBayesianNetwork takes the list of edges. pgmpy versions before 1.0 called this class BayesianNetwork.
- TabularCPD takes the variable its number of states and the table. Each column is one combination of parent values in the order (Rain 0 Sprinkler 0) (Rain 0 Sprinkler 1) (Rain 1 Sprinkler 0) (Rain 1 Sprinkler 1) and each column must sum to 1.
- check_model() verifies that every node has a table and every table is consistent with the graph.
- VariableElimination performs exact inference. query returns a table with the probability of each state of Rain given the evidence.

### 7.3 Best coding practices

- Keep the network structure as simple as possible while still capturing the real relationships.
- Check that every column of every CPT sums to 1.
- Prefer probabilities estimated from data and use expert estimates only where data is missing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pgmpy for building learning and querying discrete Bayesian networks in Python.
- PyMC and NumPyro for general probabilistic programming which can express Bayesian networks with continuous variables too.
- pomegranate for fast probabilistic models including Bayesian networks.

### 8.2 Frameworks

Probabilistic programming frameworks such as PyMC let you write a model as ordinary code and run inference automatically. Dedicated Bayesian network libraries are simpler when all variables are discrete.

### 8.3 Tools

Graphical tools such as GeNIe and Hugin let analysts draw networks and fill in tables without writing code. They are widely used in risk and reliability studies.

### 8.4 When to use each

Use Bayesian networks when you need to reason about several interconnected uncertain variables and explain the reasoning. Use Naive Bayes from Module 11 for fast classification when assuming independent features is acceptable. Use gradient boosting when you only need accurate predictions and not a model of how the variables relate.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Represents complex cause-and-effect relationships clearly and visually.
- Supports reasoning in both forward and backward directions.

### 9.2 Drawbacks

- Becomes computationally expensive as the network grows large.
- Requires carefully specified conditional probability tables that can be hard to obtain accurately.

### 9.3 Trade-offs

Bayesian networks give clear structured reasoning about cause and effect. But they trade away the simplicity and speed of simpler probabilistic models like Naive Bayes.

### 9.4 Common mistakes

- Designing an overly complex network structure that becomes difficult to query efficiently.
- Using inaccurate or poorly estimated conditional probability tables that distort every inference made from the network.
- Reading arrows learned from observational data as proof of causation.

---

## 10. Best Practices

### 10.1 Industry standards

Keep network structures as simple as the problem genuinely requires adding complexity only when it reflects real relationships.

### 10.2 Optimization techniques

Use approximate inference techniques for very large networks where exact calculation becomes too slow.

### 10.3 Performance recommendations

Validate the network's conditional probability tables against real data whenever possible rather than relying purely on expert guesses.

---

## 11. Real Company Usage

### 11.1 Microsoft Lumière

Microsoft Research's Lumière project used Bayesian networks to infer what help a user needed from their actions. Its ideas fed into the Office Assistant in Microsoft Office 97.

### 11.2 Medical diagnosis

QMR-DT and Pathfinder are well documented research systems that used Bayesian networks to reason from symptoms and test results to possible diseases.

### 11.3 ALARM network

The ALARM network with 37 variables was built for monitoring patients under anaesthesia. It is still a standard benchmark for structure learning algorithms and ships with pgmpy's example models.

### 11.4 Judea Pearl

Judea Pearl received the 2011 Turing Award for foundational work on probabilistic and causal reasoning including Bayesian networks.

### 11.5 Production architecture

Production diagnostic and risk systems commonly embed a Bayesian network as their core reasoning engine feeding it real-time observed evidence.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small Bayesian network modeling a simple diagnostic scenario and use it to reason both forward and backward.

### 12.2 Step-by-step implementation

1. Identify a simple scenario with a cause and an observable effect.
2. Define the network structure and conditional probability tables.
3. Query the network to predict an effect from a known cause.
4. Query the network again to infer a likely cause from an observed effect.

### 12.3 Production-ready approach

A production-ready approach validates conditional probability tables against real data and keeps the network structure as simple as the problem allows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is defining conditional probability table columns that do not sum to 1 or listing the columns in a different parent order than the library expects. Both silently give wrong answers or raise errors.

### 13.2 Debugging techniques

If inference results look wrong double check the network structure and conditional probability tables for errors first.

### 13.3 Monitoring

Periodically validate the network's conditional probability tables against fresh real-world data to catch drift over time.

### 13.4 Logging

Log every query and its result especially for production diagnostic systems to support later auditing.

### 13.5 Security

Bayesian networks used in medical or credit decisions often contain sensitive personal data in their training tables. Protect that data and keep a record of how each table was estimated because these decisions may need to be explained later.

### 13.6 Cost optimization

Use approximate inference methods for large networks to keep query costs manageable.

---

## 14. Summary

### 14.1 Key takeaways

- A Bayesian network is a directed acyclic graph of random variables with a conditional probability table per node.
- The joint probability is the product of each variable's probability given its parents.
- It supports prediction from causes and diagnosis from effects including explaining away.
- Exact inference gets expensive in large tangled networks so approximate inference is used.

### 14.2 Important points to remember

- Keep network structures as simple as the problem allows.
- Validate conditional probability tables carefully.
- Use approximate inference for very large networks.

### 14.3 Quick revision

Bayesian networks represent interconnected variables and their cause-and-effect relationships supporting flexible reasoning in either direction. The next lesson covers Hidden Markov Models that extend this same probabilistic thinking specifically to variables that unfold step by step over time.

