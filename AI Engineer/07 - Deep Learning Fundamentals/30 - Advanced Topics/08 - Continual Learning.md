# Continual Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/continual-learning

The previous lesson covered federated learning training across data that stays private. This lesson covers continual learning the challenge of learning new tasks over time without forgetting what was learned before.

![A model learning task one then task two with task one knowledge still retained rather than forgotten](../images/continual-learning/1785844425657-257158558.png)

*This is exactly what continual learning does: it lets a model keep learning new tasks over time without forgetting what it already knew.*

---

## 1. Introduction

### 1.1 What is it?

Continual learning trains a model to learn new tasks over time while retaining its ability to perform well on tasks it learned previously.

### 1.2 Why does it exist?

Continual learning exists because neural networks share the same weights across everything they learn. When you train on task B with plain gradient descent the optimiser happily moves weights that task A depended on. Nothing in the task B loss tells it to protect task A. This sudden loss of old skill is called catastrophic forgetting and it was described for neural networks as early as 1989 by McCloskey and Cohen.

### 1.3 Why should you learn it?

At this point in the course you know fine-tuning and transfer learning. Continual learning is the question that comes right after them: what happens to the old skill once you fine-tune again and again? Any team that updates a deployed model on fresh data meets this problem. Knowing the main fixes helps you decide between replaying old data and protecting weights. It also tells you when simply retraining from scratch on all data is the cheaper answer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person learning a new skill ideally does not forget everything they knew before unlike a model that can sometimes lose old knowledge entirely when learning something new. Continual learning helps a model retain its past knowledge the way a person naturally does.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's model needs to learn a new task periodically but they notice it loses its ability to perform well on earlier tasks each time. Continual learning solves this by using strategies specifically designed to prevent this kind of forgetting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without continual learning strategies a model updated repeatedly over time would risk losing valuable knowledge from earlier tasks undermining its overall usefulness.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continual learning | Learning new tasks over time while retaining previously learned ones |
| Catastrophic forgetting | A model losing previously learned knowledge when trained on something new |
| Replay | Revisiting some old examples while learning a new task to help prevent forgetting |
| Regularisation methods | Adding a penalty that discourages changes to weights that mattered for old tasks such as EWC |
| Parameter isolation | Giving each task its own weights such as separate heads or adapters so tasks cannot overwrite each other |
| Stability plasticity trade-off | The tension between keeping old knowledge stable and staying flexible enough to learn new things |

Research usually splits continual learning into three settings. In task-incremental learning the model is told which task each input belongs to. In domain-incremental learning the task stays the same but the input distribution shifts such as a speech model meeting new accents. In class-incremental learning new classes keep arriving and the model must choose among all classes seen so far without being told the task. Class-incremental is the hardest setting and the code later in this lesson uses it.

### 3.2 Fundamental principles

A model learns task A. It then learns task B. Without any special care the model forgets task A entirely a problem known as catastrophic forgetting.

![A model learning task A then learning task B and without care forgetting task A entirely](../images/continual-learning/1785784083585-456077427.png)

*This forgetting problem is exactly what continual learning techniques are designed to prevent.*

### 3.3 Important components

- A sequence of tasks learned one after another over time.
- A strategy for protecting important knowledge from earlier tasks.
- A way to balance learning new tasks against retaining old ones.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model on an initial task.
> - When a new task arrives apply a continual learning strategy like protecting important weights or replaying old examples.
> - Train the model on this new task using the chosen strategy.
> - Evaluate the model on both the new task and all previous tasks to confirm knowledge was retained.

### 4.2 Internal processing

Internally the strategies fall into three families. Replay methods keep a small memory of old examples and mix them into each new training batch so the loss itself keeps old tasks in view. Regularisation methods such as Elastic Weight Consolidation (EWC) estimate how important each weight was for the old task using the Fisher information. They then add a penalty of the form strength multiplied by importance multiplied by the squared change in that weight. Parameter isolation methods freeze shared weights and add new task-specific parts such as a new output head or a LoRA adapter.

### 4.3 Data flow

New task data flows into training together with either replayed old examples or a penalty term computed from a snapshot of the old weights. After the update the model is evaluated on a held-out set for every task seen so far. Three numbers summarise the result. Average accuracy is the mean accuracy over all tasks. Backward transfer measures how much old task accuracy changed after learning new tasks and a negative value means forgetting. Forward transfer measures whether earlier tasks helped the model learn later ones faster.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One strategy protects important weights from task A. Another strategy replays some old examples while learning task B. These represent common strategies to prevent forgetting.

![Protecting important weights from task A and replaying some old examples while learning task B as strategies to prevent forgetting](../images/continual-learning/1785784085023-969600225.png)

*These strategies are exactly the practical tools continual learning uses to balance learning new tasks against retaining old knowledge.*

### 5.2 Component interaction

- Continual learning addresses a challenge that can arise whenever a model gets retrained covered in an earlier module.
- It relates to the fine-tuning and transfer learning covered in earlier modules since both involve adapting a model to new tasks.
- Retrieval-augmented generation covered in the next lesson offers an alternative way to add new knowledge without retraining the model at all.

### 5.3 Scalability considerations

Continual learning strategies like replay require storing or accessing some old data that can add memory and storage overhead as the number of past tasks grows.

### 5.4 Where it fits in production

Production systems facing an ongoing sequence of new tasks or evolving data use continual learning strategies to avoid losing previously learned capabilities.

---

## 6. Examples

### 6.1 Beginner example

Train a small classifier on task A then train it on task B with no protection. In the code in section 7 the naive run reaches 1.00 accuracy on task A first and drops to 0.00 on task A after learning task B. That is catastrophic forgetting in its clearest form.

### 6.2 Intermediate example

Keep a fixed size replay memory that stays fair to every task even though data arrives as a stream. Reservoir sampling does this: each new example replaces a random slot with a probability that shrinks as more data is seen. So every example seen so far has the same chance of being in memory.

```python
import random


class ReservoirBuffer:
    def __init__(self, capacity, seed=0):
        self.capacity = capacity
        self.items = []
        self.seen = 0
        self.rng = random.Random(seed)

    def add(self, example):
        self.seen += 1
        if len(self.items) < self.capacity:
            self.items.append(example)
            return
        slot = self.rng.randrange(self.seen)
        if slot < self.capacity:
            self.items[slot] = example

    def sample(self, k):
        return self.rng.sample(self.items, min(k, len(self.items)))


buffer = ReservoirBuffer(capacity=100)
for task in ["A", "B", "C"]:
    for i in range(1000):
        buffer.add((task, i))
    counts = {t: sum(1 for x in buffer.items if x[0] == t) for t in "ABC"}
    print(f"after task {task}: seen={buffer.seen} stored={len(buffer.items)} per task={counts}")
```

```text
after task A: seen=1000 stored=100 per task={'A': 100, 'B': 0, 'C': 0}
after task B: seen=2000 stored=100 per task={'A': 38, 'B': 62, 'C': 0}
after task C: seen=3000 stored=100 per task={'A': 23, 'B': 41, 'C': 36}
```

With 100 slots and three tasks of 1000 examples each the buffer ends up holding roughly a third from each task. The exact counts vary a little because the slots are chosen at random.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection model at a payments company is updated every week with newly labelled fraud patterns. If the team fine-tunes only on the latest week the model gets good at the new scam but quietly misses older scams that still happen. The usual fix is to keep a stored sample of older labelled cases and mix it into every weekly update. The team also re-runs an evaluation suite that covers old and new fraud types before each release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable experiment that you can run on a laptop CPU in a few seconds. Task A has classes 0 and 1. Task B later adds classes 2 and 3. The same small network is trained three ways: naively on task B then with replay of 100 stored task A examples and then with an EWC penalty.

```python
import torch
import torch.nn as nn


def make_task(centers, labels, n_per_class=300, seed=0):
    g = torch.Generator().manual_seed(seed)
    xs, ys = [], []
    for (cx, cy), label in zip(centers, labels):
        xs.append(torch.randn(n_per_class, 2, generator=g) * 0.6 + torch.tensor([cx, cy]))
        ys.append(torch.full((n_per_class,), label))
    return torch.cat(xs), torch.cat(ys)


def make_model():
    torch.manual_seed(0)
    return nn.Sequential(nn.Linear(2, 32), nn.ReLU(), nn.Linear(32, 4))


def accuracy(model, X, y):
    with torch.no_grad():
        return (model(X).argmax(dim=1) == y).float().mean().item()


def train(model, X, y, epochs=300, lr=0.01, penalty=None):
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    loss_fn = nn.CrossEntropyLoss()
    for _ in range(epochs):
        opt.zero_grad()
        loss = loss_fn(model(X), y)
        if penalty is not None:
            loss = loss + penalty(model)
        loss.backward()
        opt.step()


def fisher_diagonal(model, X, y):
    fisher = {n: torch.zeros_like(p) for n, p in model.named_parameters()}
    loss_fn = nn.CrossEntropyLoss()
    for i in range(len(X)):
        model.zero_grad()
        loss_fn(model(X[i:i + 1]), y[i:i + 1]).backward()
        for n, p in model.named_parameters():
            fisher[n] += p.grad.detach() ** 2 / len(X)
    return fisher


def ewc_penalty(fisher, old_params, strength):
    def penalty(model):
        total = 0.0
        for n, p in model.named_parameters():
            total = total + (fisher[n] * (p - old_params[n]) ** 2).sum()
        return strength * total
    return penalty


XA, yA = make_task([(-2, 2), (-2, -2)], [0, 1], seed=1)
XB, yB = make_task([(2, 2), (2, -2)], [2, 3], seed=2)

for strategy in ["naive", "replay", "ewc"]:
    model = make_model()
    train(model, XA, yA)
    before = accuracy(model, XA, yA)

    if strategy == "naive":
        train(model, XB, yB)
    elif strategy == "replay":
        memory = torch.randperm(len(XA), generator=torch.Generator().manual_seed(3))[:100]
        X_mix = torch.cat([XB, XA[memory]])
        y_mix = torch.cat([yB, yA[memory]])
        train(model, X_mix, y_mix)
    else:
        fisher = fisher_diagonal(model, XA, yA)
        old = {n: p.detach().clone() for n, p in model.named_parameters()}
        train(model, XB, yB, penalty=ewc_penalty(fisher, old, strength=1000.0))

    print(f"{strategy:7s} task A before {before:.2f} | task A after {accuracy(model, XA, yA):.2f} | task B {accuracy(model, XB, yB):.2f}")
```

```text
naive   task A before 1.00 | task A after 0.00 | task B 1.00
replay  task A before 1.00 | task A after 1.00 | task B 1.00
ewc     task A before 1.00 | task A after 0.81 | task B 1.00
```

### 7.2 Code explanation

- make_task builds two Gaussian blobs per task so task B introduces classes the model has never seen.
- The naive run trains only on task B data. The output layer learns that classes 2 and 3 are always the answer so task A accuracy falls to 0.00.
- The replay run mixes just 100 stored task A examples into the task B data. That is enough to keep task A at 1.00 while task B also reaches 1.00.
- fisher_diagonal averages squared per-example gradients to estimate how important each weight was for task A. ewc_penalty then charges the model for moving those weights.
- EWC recovers task A to 0.81 here. It helps but replay wins in this class-incremental setting which matches what published comparisons usually report.

### 7.3 Best coding practices

- Store a representative sample of old task data for replay rather than trying to keep every single example.
- Regularly evaluate the model on all previous tasks not just the most recent one to catch forgetting early.
- Compute the Fisher estimate from per-example gradients. Squaring a single averaged batch gradient underestimates importance badly.
- Tune the replay ratio or EWC strength on a validation set that contains every task seen so far.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Avalanche an open source PyTorch library from the ContinualAI community with ready benchmarks such as Split MNIST and strategies such as replay EWC LwF and GEM.
- PyTorch which provides the building blocks for writing replay buffers and penalty terms yourself as in section 7.
- PEFT from Hugging Face whose LoRA adapters let you add a small set of new weights per task while the base model stays frozen.

### 8.2 Frameworks

Avalanche groups its code into benchmarks that cut a dataset into a stream of experiences and strategies that wrap a normal training loop. Its evaluation plugins log accuracy on every past experience automatically so forgetting shows up without extra code.

### 8.3 Tools

The key tool is an accuracy matrix where row i holds accuracy on every task after training on task i. Average accuracy and backward transfer are computed straight from this matrix so log it after every update.

### 8.4 When to use each

Use replay when you are allowed to store some old data. Use regularisation such as EWC when old data cannot be kept for privacy or legal reasons. Use parameter isolation such as per-task adapters when tasks are known at prediction time. If compute is cheap and all data is still available then retraining from scratch on everything is often the simplest and strongest baseline.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents catastrophic forgetting when learning a sequence of new tasks.
- Enables a model to keep improving over time without losing past capabilities.

### 9.2 Drawbacks

- Requires additional strategies and sometimes stored data adding complexity compared to standard training.
- Perfectly balancing new learning against retaining old knowledge remains a difficult ongoing research challenge.

### 9.3 Trade-offs

Continual learning strategies help prevent forgetting but every family pays a price. Replay costs storage and raises data retention questions. Regularisation needs no stored data but becomes too stiff after many tasks. Parameter isolation avoids forgetting but the model keeps growing.

### 9.4 Common mistakes

- Not evaluating a model on earlier tasks after learning something new missing signs of forgetting.
- Using too small a replay sample providing insufficient protection against forgetting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice evaluates models across all previously learned tasks whenever a new task is introduced catching forgetting early.

### 10.2 Optimization techniques

Combine replay with a light regularisation penalty when forgetting is still visible. Start the replay ratio around 10 to 30 percent of each batch and adjust it based on the accuracy matrix rather than guessing.

### 10.3 Performance recommendations

Track performance across the full sequence of tasks over time not just the most recently learned one.

---

## 11. Real Company Usage

### 11.1 Google DeepMind

DeepMind researchers introduced Elastic Weight Consolidation in the 2017 PNAS paper Overcoming catastrophic forgetting in neural networks. It is the EWC penalty implemented in section 7 and it is still a standard baseline.

### 11.2 Meta

Researchers at Facebook AI Research published Gradient Episodic Memory (GEM) in 2017. GEM keeps a small memory per task and changes each gradient step so that loss on the stored examples does not go up.

### 11.3 Large language model labs

Labs that build large language models mostly avoid continual updates to one deployed model. They release new model versions trained with a newer knowledge cutoff and they use retrieval for fresh facts. This is why the next lesson on RAG matters for continual learning too.

### 11.4 ContinualAI

ContinualAI is a non-profit research community that maintains the Avalanche library. Many university and industry papers use Avalanche benchmarks so results can be compared fairly.

### 11.5 Microsoft

Microsoft researchers introduced LoRA in 2021. Keeping one small LoRA adapter per task on a frozen base model is now a common parameter isolation approach because training a new adapter cannot overwrite the base weights or other adapters.

### 11.6 Recommendation and fraud systems

Systems whose data changes daily such as recommendations ads and fraud detection retrain often on recent data. A common pattern is to train on a recent window mixed with a sample of older data and to gate every release on an evaluation set that covers older behaviour too.

### 11.7 Production architecture

A typical production continual learning system periodically updates a model with new data while applying strategies to preserve previously learned capabilities.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Reproduce the experiment from section 7 on a real dataset. Split MNIST into five tasks of two digits each and measure forgetting with no protection then with replay and then with EWC.

### 12.2 Step-by-step implementation

1. Load MNIST with torchvision and split it into five tasks of digits 0 and 1 then 2 and 3 and so on.
2. Train a small network on each task in turn with no protection. After each task record accuracy on every task so far to build the accuracy matrix.
3. Repeat the run with a reservoir replay buffer of 200 examples mixed into every batch.
4. Repeat the run with an EWC penalty and try strength values such as 100 and 1000 and 10000.
5. Compute average accuracy and backward transfer for all three runs and compare them in a small table.

### 12.3 Production-ready approach

A production-ready approach continuously monitors performance across all previously learned tasks applying continual learning strategies proactively as new tasks are introduced.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing the EWC Fisher estimate after the model has already started training on the new task. Take the snapshot of weights and the Fisher estimate right after finishing the old task. Another common bug is a replay buffer filled only from the first task because it was never updated with reservoir sampling.

### 13.2 Debugging techniques

If forgetting appears check the accuracy matrix row by row to see which task dropped first. Then check whether replayed examples actually reach each batch and whether the EWC penalty value is large enough to matter compared with the task loss.

### 13.3 Monitoring

Monitor performance across the full history of learned tasks whenever the model gets updated with new data.

### 13.4 Logging

Log which continual learning strategy and task sequence were used for each model update for reproducibility.

### 13.5 Security

Handle any stored replay data carefully applying the same privacy and security standards as the original training data.

### 13.6 Cost optimization

Store a representative but manageable sample of old task data for replay balancing forgetting prevention against storage cost.

---

## 14. Summary

### 14.1 Key takeaways

- Continual learning trains a model on new tasks over time without forgetting old ones.
- Catastrophic forgetting is the core problem continual learning strategies address.
- Strategies like replay and weight protection help balance new learning against retention.

### 14.2 Important points to remember

- Always evaluate a model across all previously learned tasks not just the newest one.
- Class-incremental learning is the hardest setting and replay is usually the strongest simple defence there.
- Continual learning strategies add complexity but are essential for systems that keep learning over time.
- The next lesson covers retrieval-augmented generation giving a model access to outside knowledge.

### 14.3 Quick revision

Continual learning trains a model on new tasks over time while preventing catastrophic forgetting through replay or weight protection such as EWC or separate per-task parameters. Measure success with an accuracy matrix across all tasks. The next lesson covers retrieval-augmented generation an alternative approach that gives a model access to outside knowledge without needing to retrain it at all.

