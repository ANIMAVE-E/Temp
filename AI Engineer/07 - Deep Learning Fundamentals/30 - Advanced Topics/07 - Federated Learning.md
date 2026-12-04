# Federated Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/federated-learning

The previous lesson covered meta-learning learning how to learn new tasks quickly. This lesson covers federated learning training a shared model across data that stays private on individual devices rather than being collected centrally.

![Devices training locally sharing only model updates rather than raw data combined into a shared global model](../images/federated-learning/1785844424199-793007847.png)

*This is exactly what federated learning does: it trains a shared model across many devices without ever collecting their raw data centrally.*

---

## 1. Introduction

### 1.1 What is it?

Federated learning (FL) trains one shared model across many clients (phones, hospitals or bank branches) while each client's raw data stays where it is. A server sends the current model to a group of clients. Each client trains it for a few steps on its own data and sends back only the updated weights. The server averages those updates into a new global model and the cycle repeats.

### 1.2 Why does it exist?

Some of the most useful data cannot be moved. Typing history on phones is personal. Hospitals often cannot share patient records across institutions. Laws such as the EU GDPR and India's Digital Personal Data Protection Act 2023 make collecting personal data harder and riskier. FL lets a model learn from such data without copying it to a central server. It also saves bandwidth because weights are usually far smaller than the raw data.

### 1.3 Why should you learn it?

FL is in production in phone keyboards and in medical and finance collaborations. It also teaches an important lesson for AI engineers: keeping data local is not the same as perfect privacy. Model updates can still leak information so real systems combine FL with secure aggregation and differential privacy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A group of doctors at different hospitals can share general medical insights they have learned without sharing individual patient records directly. Federated learning lets models learn in this same way sharing learned updates without sharing the underlying private data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to train a model using data spread across many users' devices but privacy regulations prevent collecting that data centrally. Federated learning solves this by training directly on each device sharing only model updates rather than raw data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without federated learning training a shared model from privacy-sensitive distributed data would require centralizing that data potentially violating privacy expectations or regulations.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Federated learning | Training a shared model across clients without collecting their raw data centrally |
| Client | A device or organisation that holds private data and trains locally |
| Round | One cycle of send model, train locally, send back updates and aggregate |
| FedAvg | Federated Averaging (McMahan and others 2017): average client weights weighted by their number of examples |
| Non-IID data | Client data that is not identically distributed, for example each phone sees a different user's language |
| Cross-device vs cross-silo | Millions of small unreliable devices versus a few large reliable organisations like hospitals |
| Secure aggregation | A cryptographic protocol that lets the server see only the sum of updates, not any single client's update |
| Differential privacy (DP) | Clipping each update and adding calibrated noise so no single client's data can be inferred |

### 3.2 Fundamental principles

A device trains on its own local data. Only model updates get shared not raw data. These updates then combine into one improved shared model.

![A device training on its own local data sharing only model updates rather than raw data and these updates combining into one improved shared model](../images/federated-learning/1785784003197-200340574.png)

*This sharing of updates instead of raw data is exactly what allows federated learning to preserve privacy while still improving a shared model.*

### 3.3 Important components

- Clients each holding private local data and enough compute to train for a few steps.
- A coordinating server that selects clients for each round and sends them the current model.
- Local training code that runs on the client (for phones usually only when charging and on Wi-Fi).
- An aggregation rule such as FedAvg, optionally protected by secure aggregation.
- Privacy protections such as update clipping and differential privacy noise.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Distribute a shared starting model to many participating devices.
> - Each device trains this model briefly using its own local private data.
> - Devices send back only their model updates not their raw data to a central server.
> - The central server combines these updates into an improved shared model and repeats the process.

### 4.2 Internal processing

FedAvg is the standard algorithm. In each round the server picks a fraction of clients. Each client runs E local epochs of SGD starting from the global weights. The server sets the new global weights to Σ (n_k / n) × w_k where n_k is the number of examples on client k and n is the total over the selected clients. Running several local epochs before averaging cuts the number of communication rounds compared with sending a gradient after every batch. The catch is client drift: when client data is very different the local models pull in different directions and the average converges more slowly. Methods such as FedProx and SCAFFOLD were designed to reduce this.

### 4.3 Data flow

Raw data stays entirely local to each device. Only model updates flow out to a central aggregation step that produces an improved shared model that flows back to devices for the next round.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Centralized training collects all raw data in one place. Federated learning changes this approach keeping raw data on each device instead.

![Centralized training collecting all raw data in one place and federated learning keeping raw data on each device instead](../images/federated-learning/1785784005180-441180689.png)

*This fundamental shift keeping data local rather than centralizing it is exactly what makes federated learning valuable for privacy-sensitive applications.*

### 5.2 Component interaction

- Local training on each client is the same SGD you have used throughout this course.
- It resembles the distributed training lesson in the MLOps module but there all data sits in one data centre with fast links and identical shards. In FL the data is private, uneven and spread over slow and unreliable clients.
- The averaging step looks like the Reptile update from the meta-learning lesson and some personalised FL methods use meta-learning directly.
- Continual learning in the next lesson deals with models that keep learning from new data without forgetting old knowledge.

### 5.3 Scalability considerations

Communication is the bottleneck. Phones have slow uploads and drop out often so cross-device systems sample only a few hundred or thousand clients per round, use update compression and tolerate stragglers. Cross-silo systems have few clients but large models and strict security reviews.

### 5.4 Where it fits in production

Production systems use federated learning for applications like mobile keyboard prediction where user data is highly sensitive and should stay on their own device.

---

## 6. Examples

### 6.1 Beginner example

FedAvg is a weighted average, not a plain mean. A client with more examples has more influence on the global model.

```python
import torch

client_weights = [torch.tensor([1.0, 2.0]), torch.tensor([3.0, 4.0]), torch.tensor([5.0, 0.0])]
client_examples = [100, 300, 600]

total = sum(client_examples)
plain_mean = sum(client_weights) / len(client_weights)
fedavg = sum(w * (n / total) for w, n in zip(client_weights, client_examples))

print("plain mean   :", plain_mean)
print("FedAvg result:", fedavg)
```

Output:

```text
plain mean   : tensor([3., 2.])
FedAvg result: tensor([4.0000, 1.4000])
```

The third client holds 600 of the 1,000 examples so the result moves towards its weights.

### 6.2 Intermediate example

Differential privacy in FL clips every client update to a maximum norm and adds Gaussian noise to the aggregate. Clipping limits how much one client can change the model. The noise hides whether any one client took part.

```python
import torch

torch.manual_seed(0)
updates = [torch.tensor([0.2, -0.1, 0.05]), torch.tensor([0.1, 0.3, -0.2]), torch.tensor([4.0, -3.0, 2.5])]
clip_norm = 0.5
noise_multiplier = 1.0

clipped = []
for u in updates:
    scale = min(1.0, clip_norm / u.norm().item())
    clipped.append(u * scale)
    print(f"update norm {u.norm():.3f} -> {(u * scale).norm():.3f}")

mean_update = torch.stack(clipped).mean(dim=0)
noise = torch.randn(3) * noise_multiplier * clip_norm / len(updates)
print("mean of clipped updates:", mean_update)
print("noisy aggregate        :", mean_update + noise)
```

Output:

```text
update norm 0.229 -> 0.229
update norm 0.374 -> 0.374
update norm 5.590 -> 0.500
mean of clipped updates: tensor([ 0.2193, -0.0228,  0.0245])
noisy aggregate        : tensor([ 0.4761, -0.0717, -0.3386])
```

The third update was huge and got clipped to norm 0.5. With only three clients the noise swamps the signal. The noise added to the average shrinks as the number of clients per round grows which is why DP works well for millions of phones and poorly for a handful of clients.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's Gboard keyboard trains next word prediction models with federated learning. Phones that are idle, charging and on Wi-Fi download the current model, train on the user's typing and send back an update. Google has published that these models are trained with FL and in later work with differential privacy guarantees. The typed text itself never leaves the phone.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete FedAvg simulation in PyTorch. The digits dataset is split across four clients in a non-IID way: each client only has two or three of the ten digits. We compare the federated model with a client training alone and with centralised training on all data.

```python
import copy
import torch
import torch.nn as nn
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
digits = load_digits()
X = torch.tensor(digits.data, dtype=torch.float32) / 16.0
y = torch.tensor(digits.target)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=0)

client_digits = [[0, 1, 2], [3, 4, 5], [6, 7], [8, 9]]
clients = [(X_train[torch.isin(y_train, torch.tensor(d))], y_train[torch.isin(y_train, torch.tensor(d))]) for d in client_digits]

def make_model():
    return nn.Sequential(nn.Linear(64, 32), nn.ReLU(), nn.Linear(32, 10))

def local_train(model, X, y, epochs=1, lr=0.1):
    opt = torch.optim.SGD(model.parameters(), lr=lr)
    for _ in range(epochs):
        for i in range(0, len(X), 32):
            loss = nn.functional.cross_entropy(model(X[i:i + 32]), y[i:i + 32])
            opt.zero_grad()
            loss.backward()
            opt.step()
    return model

def accuracy(model):
    with torch.no_grad():
        return (model(X_test).argmax(dim=1) == y_test).float().mean().item()

def fedavg(states, sizes):
    total = sum(sizes)
    return {key: sum(state[key] * (n / total) for state, n in zip(states, sizes)) for key in states[0]}

global_model = make_model()
for round_ in range(1, 31):
    states, sizes = [], []
    for X_c, y_c in clients:
        local = local_train(copy.deepcopy(global_model), X_c, y_c, epochs=2)
        states.append(local.state_dict())
        sizes.append(len(X_c))
    global_model.load_state_dict(fedavg(states, sizes))
    if round_ in (1, 5, 30):
        print(f"round {round_:2d}: federated model test accuracy {accuracy(global_model):.3f}")

best_local = max(accuracy(local_train(make_model(), X_c, y_c, epochs=60)) for X_c, y_c in clients)
central = local_train(make_model(), X_train, y_train, epochs=60)
print(f"best single client trained alone: {best_local:.3f}")
print(f"centralised training on all data: {accuracy(central):.3f}")
```

Output:

```text
round  1: federated model test accuracy 0.120
round  5: federated model test accuracy 0.515
round 30: federated model test accuracy 0.850
best single client trained alone: 0.293
centralised training on all data: 0.965
```

### 7.2 Code explanation

- client_digits gives each client only some digit classes. This mimics real non-IID data where each user or hospital sees a different slice of the world.
- Each round every client starts from a copy of the global model and trains 2 local epochs on its own data only.
- fedavg averages every parameter tensor weighted by each client's number of examples which is the FedAvg rule.
- A client training alone can never exceed about 30 percent because it never sees most digits. The federated model reaches 85 percent without any client sharing raw images.
- Centralised training still wins at 96.5 percent. The gap comes from client drift on non-IID data and is the price paid for keeping data local.

### 7.3 Best coding practices

- Weight the average by the number of local examples as FedAvg does.
- Clip client updates and add differential privacy noise when clients are individuals.
- Use secure aggregation so the server never sees a single client's update in the clear.
- Test with realistic non-IID splits. An IID split makes FL look much better than it will be in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Flower: a framework-agnostic open source FL framework that works with PyTorch, TensorFlow and others.
- TensorFlow Federated from Google for research and simulation of FL algorithms.
- NVIDIA FLARE for cross-silo FL, widely used in healthcare.
- Opacus from Meta for differentially private training in PyTorch.
- PySyft from OpenMined for privacy preserving and remote data science.

### 8.2 Frameworks

Flower and NVIDIA FLARE handle client selection, communication, aggregation strategies (FedAvg, FedProx and others) and fault tolerance so you only write the local training function.

### 8.3 Tools

Privacy accounting tools in Opacus and TensorFlow Privacy compute the epsilon guarantee of a DP setup. Simulation modes in Flower let you test thousands of virtual clients on one machine before deploying.

### 8.4 When to use each

Use federated learning when training on privacy-sensitive data that cannot be centrally collected like personal device data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Preserves data privacy by keeping raw data on individual devices.
- Enables training a useful shared model from data that could not otherwise be centrally collected.

### 9.2 Drawbacks

- Coordinating training across many devices adds significant infrastructure complexity.
- Uneven or unreliable device participation can complicate the training process.

### 9.3 Trade-offs

Federated learning preserves privacy effectively but at the cost of added coordination complexity compared to standard centralized training.

### 9.4 Common mistakes

- Accidentally allowing raw data or overly detailed updates to leak sensitive information.
- Not accounting for uneven data distribution or participation across different devices.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses federated learning specifically for applications where data privacy is a critical requirement.

### 10.2 Optimization techniques

Use efficient communication strategies minimizing how much data needs to be exchanged between devices and the central server.

### 10.3 Performance recommendations

Monitor model performance across diverse devices ensuring the shared model works well despite differences in each device's local data.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced the term federated learning and the FedAvg algorithm in 2016 to 2017 and published how Gboard trains next word prediction with FL.

### 11.2 Apple

Apple's machine learning research blog has described private federated learning combined with differential privacy for on-device features such as personalising "Hey Siri" speaker recognition.

### 11.3 Meta

Meta AI published Papaya (2022), a production scale asynchronous federated learning system, and maintains Opacus for differentially private training.

### 11.4 NVIDIA and hospitals

The EXAM study published in Nature Medicine in 2021 trained a COVID-19 oxygen need prediction model across 20 hospitals worldwide with NVIDIA's federated learning tools without moving patient data.

### 11.5 MELLODDY consortium

MELLODDY was a project in which ten pharmaceutical companies trained shared drug discovery models with federated learning while keeping their proprietary compound data private.

### 11.6 Microsoft

Microsoft Research released FLUTE, an open source framework for simulating federated learning at scale with privacy features.

### 11.7 Production architecture

A typical production federated learning system coordinates training across millions of user devices combining their updates into one continuously improving shared model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Simulate a simple federated learning system with a few separate private datasets and combine their updates into one shared model.

### 12.2 Step-by-step implementation

1. Create several separate small datasets each representing one device's private data.
2. Train a local copy of a model on each dataset independently.
3. Combine these locally trained models' updates into one shared model.
4. Evaluate the combined shared model against each individual local model.

### 12.3 Production-ready approach

A production-ready approach uses established federated learning frameworks along with privacy auditing to ensure the system genuinely protects sensitive data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a plain unweighted mean of client weights which lets tiny clients pull the model as hard as big ones. Another is training on an IID simulation and then being surprised in production. Logging raw client batches or per client gradients for debugging quietly breaks the privacy promise.

### 13.2 Debugging techniques

If the shared model performs poorly check whether device participation and data distribution are reasonably balanced.

### 13.3 Monitoring

Monitor shared model performance across a diverse range of participating devices watching for uneven results.

### 13.4 Logging

Log aggregation rounds and participation statistics avoiding logging any raw private data from individual devices.

### 13.5 Security

Gradient inversion attacks (for example Deep Leakage from Gradients 2019) showed that a single client's update can sometimes be used to reconstruct its training images or text. Malicious clients can also send poisoned updates to plant backdoors. Use secure aggregation, differential privacy and robust aggregation rules such as clipping or median based averaging.

### 13.6 Cost optimization

Minimize communication overhead between devices and the central server since this often dominates the cost of a federated learning system.

---

## 14. Summary

### 14.1 Key takeaways

- Federated learning trains a shared model across devices without collecting their raw data centrally.
- FedAvg averages locally trained weights weighted by each client's number of examples.
- It is valuable for training on privacy-sensitive distributed data.
- Keeping data local is not enough on its own. Updates can leak information so add secure aggregation and differential privacy.

### 14.2 Important points to remember

- Coordinating many devices adds infrastructure complexity compared to centralized training.
- Careful privacy auditing is important to ensure shared updates do not leak sensitive information.
- The next lesson covers continual learning learning new things without forgetting old ones.

### 14.3 Quick revision

Federated learning trains a shared model across many devices by combining their local model updates keeping raw private data on each device the entire time. The next lesson covers continual learning addressing the related challenge of learning new things over time without forgetting what was learned before.

