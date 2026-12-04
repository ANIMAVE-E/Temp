# Population-Based Training

*AI Engineer › Deep Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/population-based-training

The previous lesson covered Bayesian optimization which uses the results of earlier trials to choose the next hyperparameters to try. Each trial still runs with fixed settings from start to finish. Population-based training takes a different approach. It evolves a whole population of models together while they are actually training.

![A population of models training in parallel with weak ones copying and perturbing strong ones over time](../images/population-based-training/1785843324410-139751590.png)

*This is exactly what population based training does: it lets a population of models evolve together with weaker ones learning from stronger ones.*

---

## 1. Introduction

### 1.1 What is it?

Population-based training or PBT trains many models in parallel. Every so often the weaker models stop and copy both the weights and the hyperparameters of a stronger model. They then tweak those hyperparameters slightly at random and continue training.

Copying the weights is the key detail. A weak model does not restart from scratch with better settings. It jumps straight to the stronger model's progress and carries on from there with slightly different settings. PBT was introduced by DeepMind in the 2017 paper Population Based Training of Neural Networks by Jaderberg and colleagues.

### 1.2 Why does it exist?

Population-based training exists because the ideal hyperparameter values such as the learning rate from an earlier module can change over the course of training. A high learning rate helps early while a lower one helps later. Grid search and random search and Bayesian optimization pick one value per trial and keep it fixed. PBT can discover a changing schedule automatically.

### 1.3 Why should you learn it?

PBT gives you hyperparameter search and a learning rate schedule in roughly the compute of one parallel batch of training runs. It is a standard scheduler in tools like Ray Tune. It is especially popular in reinforcement learning where good settings often shift as the agent improves.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a coaching institute in Kota with several study groups preparing for the same exam. Every few weeks the teachers compare mock test results. The weakest groups adopt the notes and study plan of the best group and then try small changes of their own such as more practice tests or longer revision. Over time every group ends up on a strong plan. Population-based training applies this same idea of copying and adapting to a population of models training together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team suspects the best learning rate early in training is different from the best learning rate later in training something a single fixed value cannot capture. Population-based training solves this by adapting settings throughout the process.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without population-based training teams would be stuck with hyperparameter values chosen once before training unable to adapt if the ideal values change partway through.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Population | A set of models training in parallel each with its own hyperparameters |
| Member | One model in the population along with its weights and hyperparameters |
| Ready interval | How many training steps a member runs before it is compared with others. Ray Tune calls this the perturbation interval |
| Exploit | Replacing a weak member's weights and hyperparameters with a copy of a stronger member's |
| Explore | Randomly perturbing the copied hyperparameters such as multiplying the learning rate by 0.8 or 1.2 |
| Hyperparameter schedule | The sequence of values a hyperparameter takes over training which PBT discovers as a side effect |

### 3.2 Fundamental principles

Grid search and random search and Bayesian optimization from the earlier lessons pick hyperparameter settings before each training run starts and keep them fixed for the entire run. A trial with a poor learning rate wastes its whole compute budget. These methods also cannot find a schedule where the value should change mid-training.

![Grid random and Bayesian search all picking settings before training starts settings staying fixed for the entire training run and this missing chances to adapt mid-training](../images/population-based-training/1785764819934-872264690.png)

*This exact limitation is what population-based training was specifically designed to overcome.*

### 3.3 Important components

- The population which is a set of models training simultaneously with different hyperparameters.
- The exploit step which periodically copies weights and settings from strong to weak performers. A common rule replaces the bottom 25 percent with copies of the top 25 percent.
- The explore step which randomly perturbs the copied settings to keep searching for better values.
- Checkpointing which saves and loads model weights so that members can be copied.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start a population of models each with randomly chosen hyperparameters.
> - Train all models in parallel for a fixed number of steps.
> - Evaluate every member on validation data and rank them.
> - Members in the bottom group copy the weights and hyperparameters of a member from the top group.
> - Perturb the copied hyperparameters slightly then continue training and repeat.

### 4.2 Internal processing

Internally a scheduler tracks the latest validation score of every member. When a member reaches its next ready interval the scheduler checks its rank. If it is in the bottom group the scheduler loads a checkpoint of a top member into it and changes its hyperparameters. Members that are already doing well simply keep training unchanged.

### 4.3 Data flow

Validation metrics from every member flow into the scheduler. Checkpoints of strong members flow back out to replace weak ones along with the perturbed hyperparameters. The final output is the best model and the history of hyperparameter values it went through which is its schedule.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A population of models trains in parallel. Periodically settings are copied from strong models to weak ones then randomly tweaked slightly before the cycle repeats.

![A population of models training in parallel settings being periodically copied from strong models to weak ones and those settings being randomly tweaked before the cycle repeats](../images/population-based-training/1785764821414-870030684.png)

*This repeating cycle of copying and tweaking is what lets population-based training adapt hyperparameters continuously throughout training.*

### 5.2 Component interaction

- PBT starts like random search from an earlier lesson by sampling initial settings at random and then adds an evolving adaptive process.
- Hyperband covered next also stops weak trials early but it simply discards them instead of letting them copy stronger ones.
- It relies on the same training loop and validation metrics from earlier modules plus regular checkpointing so that weights can be copied.

### 5.3 Scalability considerations

PBT needs enough compute to train the whole population in parallel. Populations of 10 to 80 members are common in published work. With fewer GPUs members can take turns but the total compute is still roughly population size times one training run. The upside is that this one batch replaces many sequential tuning rounds.

### 5.4 Where it fits in production

PBT is used in large training setups where the compute is available and adaptive hyperparameters give a clear gain. Reinforcement learning and GAN training are common examples. It is less common for fine-tuning a single small model where a fixed schedule usually works well.

---

## 6. Examples

### 6.1 Beginner example

One exploit and explore round on four members. Member D has the worst validation accuracy so it takes a copy of the best member's weights and a perturbed copy of its learning rate. Strings stand in for real weight tensors to keep it short.

```python
import copy
import random

random.seed(0)
population = [
    {"name": "A", "lr": 0.1000, "val_acc": 0.62, "weights": "weights of A"},
    {"name": "B", "lr": 0.0100, "val_acc": 0.81, "weights": "weights of B"},
    {"name": "C", "lr": 0.0010, "val_acc": 0.74, "weights": "weights of C"},
    {"name": "D", "lr": 0.0001, "val_acc": 0.55, "weights": "weights of D"},
]

population.sort(key=lambda m: m["val_acc"], reverse=True)
best, worst = population[0], population[-1]

worst["weights"] = copy.deepcopy(best["weights"])
worst["lr"] = best["lr"] * random.choice([0.8, 1.2])

for m in population:
    print(m["name"], round(m["lr"], 4), m["weights"])
```

```text
B 0.01 weights of B
C 0.001 weights of C
A 0.1 weights of A
D 0.012 weights of B
```

D now carries B's weights and a learning rate of 0.012 which is B's 0.01 multiplied by 1.2. Members B and C and A are untouched. In a real run this happens again after every ready interval.

### 6.2 Intermediate example

Comparing PBT against random search with the same 8 starting learning rates and the same training budget. Random search keeps each learning rate fixed. PBT replaces the bottom 2 members after every generation.

```python
import numpy as np


def make_data(seed=0):
    rng = np.random.default_rng(seed)
    X = rng.normal(size=(1000, 10))
    y = X @ rng.normal(size=10) + rng.normal(scale=0.5, size=1000)
    return X[:800], y[:800], X[800:], y[800:]


X_train, y_train, X_val, y_val = make_data()


def train_steps(w, lr, rng, steps=20, batch=32):
    for _ in range(steps):
        idx = rng.integers(0, len(X_train), batch)
        grad = 2 * X_train[idx].T @ (X_train[idx] @ w - y_train[idx]) / batch
        w = w - lr * grad
    return w


def val_loss(w):
    loss = np.mean((X_val @ w - y_val) ** 2)
    return float(loss) if np.isfinite(loss) else np.inf


def run(use_pbt, seed=1, size=8, generations=6):
    rng = np.random.default_rng(seed)
    pop = [{"w": np.zeros(10), "lr": 10 ** rng.uniform(-4, 0)} for _ in range(size)]
    for _ in range(generations):
        for m in pop:
            m["w"] = train_steps(m["w"], m["lr"], rng)
            m["loss"] = val_loss(m["w"])
        if use_pbt:
            pop.sort(key=lambda m: m["loss"])
            for loser in pop[-size // 4:]:
                winner = pop[rng.integers(0, size // 4)]
                loser["w"] = winner["w"].copy()
                loser["lr"] = winner["lr"] * rng.choice([0.8, 1.2])
                loser["loss"] = winner["loss"]
    losses = sorted(m["loss"] for m in pop)
    return losses[0], sum(l < 0.3 for l in losses)


with np.errstate(over="ignore", invalid="ignore"):
    for name, flag in [("random search", False), ("PBT", True)]:
        best, good = run(flag)
        print(f"{name:14s} best val loss {best:.4f}  members under 0.3: {good} of 8")
```

```text
random search  best val loss 0.2340  members under 0.3: 2 of 8
PBT            best val loss 0.2242  members under 0.3: 8 of 8
```

On this simple problem both methods find a similar best loss. The real difference is in the rest of the population. Random search wastes 6 of its 8 runs on learning rates that are too small or too large. PBT turns every member into a useful model. On harder problems where the best learning rate changes during training PBT can also beat the best fixed value.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind used PBT in its Capture the Flag agents for Quake III Arena and worked with Waymo to apply PBT to training the neural networks used in its self-driving cars. In both cases the ideal hyperparameters genuinely changed as training progressed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but real working example of PBT. Eight members train a linear model with mini-batch gradient descent. Each has its own learning rate drawn between 0.0001 and 1. After every 20 steps the bottom 2 copy the weights and learning rate of a top 2 member and then multiply the learning rate by 0.8 or 1.2.

```python
import numpy as np

rng = np.random.default_rng(0)
X = rng.normal(size=(1000, 10))
true_w = rng.normal(size=10)
y = X @ true_w + rng.normal(scale=0.5, size=1000)
X_train, y_train, X_val, y_val = X[:800], y[:800], X[800:], y[800:]


def train_steps(w, lr, steps=20, batch=32):
    for _ in range(steps):
        idx = rng.integers(0, len(X_train), batch)
        grad = 2 * X_train[idx].T @ (X_train[idx] @ w - y_train[idx]) / batch
        w = w - lr * grad
    return w


def val_loss(w):
    loss = np.mean((X_val @ w - y_val) ** 2)
    return loss if np.isfinite(loss) else np.inf


population = [{"id": i, "w": np.zeros(10), "lr": 10 ** rng.uniform(-4, 0)}
              for i in range(8)]
print("start learning rates:", sorted(round(float(m["lr"]), 4) for m in population))

with np.errstate(over="ignore", invalid="ignore"):
    for generation in range(6):
        for m in population:
            m["w"] = train_steps(m["w"], m["lr"])
            m["loss"] = val_loss(m["w"])

        population.sort(key=lambda m: m["loss"])
        top, bottom = population[:2], population[-2:]
        for loser in bottom:
            winner = top[rng.integers(0, len(top))]
            loser["w"] = winner["w"].copy()
            loser["lr"] = winner["lr"] * rng.choice([0.8, 1.2])

        best = population[0]
        print(f"gen {generation}  best member {best['id']}  "
              f"lr {best['lr']:.4f}  val loss {best['loss']:.4f}")

print("final learning rates:", sorted(round(float(m["lr"]), 4) for m in population))
```

```text
start learning rates: [0.0001, 0.0001, 0.0003, 0.0006, 0.0079, 0.0084, 0.0235, 0.7566]
gen 0  best member 7  lr 0.0235  val loss 2.3097
gen 1  best member 7  lr 0.0235  val loss 0.5683
gen 2  best member 7  lr 0.0235  val loss 0.2638
gen 3  best member 5  lr 0.0283  val loss 0.2188
gen 4  best member 5  lr 0.0283  val loss 0.2136
gen 5  best member 3  lr 0.0339  val loss 0.2142
final learning rates: [0.0181, 0.0188, 0.0226, 0.0235, 0.0271, 0.0283, 0.0339, 0.0339]
```

### 7.2 Code explanation

- train_steps runs 20 mini-batch gradient steps. This is the ready interval between comparisons.
- The member with learning rate 0.7566 diverges and gets an infinite loss so it is replaced in the first round. Members with tiny learning rates barely move and are replaced soon after.
- The exploit step copies winner['w'] which is the weights and not only the learning rate. That is why a replaced member can immediately compete with the leader.
- The explore step multiplies the copied learning rate by 0.8 or 1.2. Members 5 and 3 started weak but became the best after copying and perturbing.
- By the end every learning rate sits between 0.018 and 0.034. The population has found the useful range on its own.

### 7.3 Best coding practices

- Use an established PBT scheduler such as Ray Tune's PopulationBasedTraining for real projects rather than building one from scratch.
- Save a checkpoint at every ready interval because exploit needs to load weights.
- Evaluate on validation data and never on training data or PBT will happily select overfitted members.
- Ensure enough compute is available to run a meaningful population or PBT loses much of its benefit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ray Tune provides ray.tune.schedulers.PopulationBasedTraining. You set perturbation_interval and hyperparam_mutations and your training function must save and load checkpoints.
- Ray Tune also provides PB2 which replaces the random explore step with a small Bayesian model so it works with smaller populations.
- The original DeepMind paper by Jaderberg and colleagues from 2017 describes the method and its results on reinforcement learning and GANs and machine translation.

### 8.2 Frameworks

Distributed tuning frameworks that can run many trials across GPUs and machines and move checkpoints between them are best suited to PBT. Ray Tune is the most common choice in open source.

### 8.3 Tools

Experiment tracking tools such as TensorBoard and MLflow and Weights and Biases can plot each member's hyperparameters over time. This shows the schedule PBT discovered and which members were copied.

### 8.4 When to use each

Use PBT when sufficient parallel compute is available and hyperparameters are suspected to need adjustment during training and not just before it. Use Bayesian optimization from the previous lesson when trials are cheap to run one after another and fixed settings are enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adapts hyperparameters continuously during training unlike static search methods.
- Can discover hyperparameter schedules that a fixed value could never represent.

### 9.2 Drawbacks

- Requires training many models in parallel which demands significant compute resources.
- More complex to set up and manage than grid or random search from earlier lessons because it needs checkpointing and a scheduler.
- Can be greedy. It favours settings that look good in the short term which may not be best at the end of training.
- Only works for hyperparameters that can change mid-training such as learning rate or dropout. It cannot easily change the number of layers.

### 9.3 Trade-offs

PBT trades significant compute and setup complexity for the ability to adapt hyperparameters continuously. That trade pays off most in large resource-rich settings with long training runs.

### 9.4 Common mistakes

- Using PBT without enough compute to run a meaningful population size in parallel.
- Copying only the hyperparameters and not the weights. This loses the main benefit of PBT.
- Setting the ready interval too short so that noisy early scores decide which members survive.
- Not tuning the exploit and explore settings themselves which also affect how well the method performs.

---

## 10. Best Practices

### 10.1 Industry standards

PBT is used as an advanced technique in industry. It is reserved for cases where its added compute cost is clearly justified by a better final model.

### 10.2 Optimization techniques

Start with a population of around 8 to 20 members and replace the bottom 25 percent with copies of the top 25 percent. Use perturbation factors like 0.8 and 1.2 and a ready interval long enough for scores to be reliable. Adjust from there based on observed results.

### 10.3 Performance recommendations

Reserve PBT for tasks where simpler methods like random search or Bayesian optimization have already shown clear room for improvement and where training runs are long enough for schedules to matter.

---

## 11. Real Company Usage

### 11.1 DeepMind

DeepMind introduced PBT in 2017 and showed gains on reinforcement learning agents and GAN training and machine translation. It later used PBT to train its Capture the Flag agents for Quake III Arena.

### 11.2 Waymo

Waymo and DeepMind publicly described using PBT to train neural networks for self-driving cars. They reported better models found with less compute than their earlier hand tuning approach.

### 11.3 Ray Tune users

Ray Tune ships PBT and PB2 as built-in schedulers. This makes the method available to any team that runs its hyperparameter search on Ray.

### 11.4 Production architecture

A PBT setup has a scheduler process and many worker processes on GPUs and a shared checkpoint store. Workers train and report scores. The scheduler decides who copies whom and the checkpoint store moves the weights.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Simulate a small PBT run on a real dataset and compare its final performance against random search with the same budget.

### 12.2 Step-by-step implementation

1. Set up a small population of models with randomly initialised learning rates.
2. Train them for several short intervals and apply the exploit and explore steps between intervals. Remember to copy weights.
3. Train the same starting learning rates with no PBT as a random search baseline.
4. Compare the best final validation score and how many members ended up useful in each approach.
5. Plot the learning rate of the best member over time to see the schedule PBT discovered.

### 12.3 Production-ready approach

A production-ready approach uses Ray Tune's PopulationBasedTraining scheduler with checkpointing on shared storage. It is reserved for tasks with sufficient parallel compute available.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is running PBT with too small a population which limits how much useful diversity the method can use. Another common bug is a training function that does not reload the checkpoint after exploit so the member silently keeps its old weights.

### 13.2 Debugging techniques

If PBT does not outperform simpler search methods check whether the population size and ready interval and perturbation range are reasonable for the task. Also check whether the whole population has collapsed onto one setting too early.

### 13.3 Monitoring

Monitor how hyperparameters evolve across the population over time to confirm the exploit and explore steps behave as expected. A healthy run keeps some diversity until late in training.

### 13.4 Logging

Log the hyperparameters and validation score of every member at each interval along with who copied whom. This lineage lets you rebuild the schedule of the final best model.

### 13.5 Security

PBT has no special security risk of its own. Many workers share a checkpoint store though so restrict who can write to it and load checkpoints only from your own storage because loading untrusted pickle files can run arbitrary code.

### 13.6 Cost optimization

Population-based training requires careful cost management since running many models in parallel multiplies compute cost compared to training a single model.

---

## 14. Summary

### 14.1 Key takeaways

- PBT evolves a population of models by copying weights and hyperparameters from strong members to weak ones during training.
- Random perturbation of the copied settings keeps the search going.
- It can discover hyperparameter schedules that a fixed value could never represent.
- It requires significant parallel compute and checkpointing to be effective.

### 14.2 Important points to remember

- Reserve population-based training for tasks with abundant parallel compute and a clear need for adaptive tuning.
- The exploit and explore steps together define how the population evolves.
- The next lesson covers Hyperband that stops weak trials early instead of adapting them.

### 14.3 Quick revision

Population-based training evolves a population of models together. Weak members copy the weights and settings of strong ones and then tweak the settings so hyperparameters adapt continuously during training. The next lesson covers Hyperband which takes a different approach and stops weak trials early instead of adapting them.

