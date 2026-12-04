# Adapter Fusion

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/adapter-fusion

Earlier in this module you trained one adapter per task with Adapter Tuning and saw other small PEFT methods such as IA3. This lesson covers Adapter Fusion (AdapterFusion), introduced by Pfeiffer et al. in 2021 in the paper AdapterFusion: Non-Destructive Task Composition for Transfer Learning. It takes several adapters that were already trained on different tasks, keeps them frozen, and learns a small attention layer that decides how much to use each one for a new target task.

![A frozen base model with multiple trained adapters combined by a fusion layer](../images/adapter-fusion/1785862528896-749774691.png)

*This is exactly what adapter fusion does: it takes several already-trained adapters and learns how to combine their outputs rather than training one adapter alone.*

---

## 1. Introduction

### 1.1 What is it?

Adapter Fusion is a two stage method. In stage one you train a separate bottleneck adapter for each source task, for example sentiment, natural language inference and question answering. In stage two you freeze the base model and all these adapters, add a fusion layer in every transformer layer, and train only the fusion layers (and a task head) on the target task. The fusion layer is a small attention mechanism over the adapter outputs.

### 1.2 Why does it exist?

Tasks share useful knowledge, and the usual way to share it was multi task learning: train one model on all tasks at once. That suffers from task interference (tasks fight over the same weights), needs all datasets at the same time and must be retrained when a task is added. Sequential fine-tuning causes catastrophic forgetting. Adapter Fusion separates knowledge extraction (one adapter per task) from knowledge composition (fusion), so nothing learned earlier is overwritten. That is why the paper calls it non destructive.

### 1.3 Why should you learn it?

Adapter Fusion shows how modular PEFT pieces can be reused instead of retrained. The same idea appears today in methods that combine or route between many LoRA adapters, such as weighted adapter merging and mixture of LoRA experts. Understanding the learned attention over adapters makes those newer methods easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital in Pune has specialists for the heart, the lungs and the kidneys. For a new patient the head doctor does not train a new specialist. She listens to all three and decides, for this patient, whose opinion to weigh most. The specialists are the frozen adapters. The head doctor is the fusion layer, and she learns whom to trust for which kind of case.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce company already has adapters for product sentiment, return reason classification and FAQ matching. It now needs a model for detecting fraud complaints, with only a few hundred labelled examples. Training a fresh adapter on so little data gives weak results. Fusing the existing adapters lets the new task borrow what they already learned, while the existing tasks keep working exactly as before.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adapter Tuning, earlier in this module, gives one adapter per task but no way to share knowledge between them. Adapter Fusion adds that sharing step without retraining or changing any existing adapter.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source adapters | Adapters already trained on individual tasks; frozen during fusion |
| Target task | The new task the fusion is trained for |
| Fusion layer | Per layer attention with query, key and value matrices over the adapter outputs |
| Knowledge extraction | Stage one: training the source adapters |
| Knowledge composition | Stage two: training the fusion layers |
| ST-A and MT-A | Single task adapters trained separately, or multi task adapters trained jointly, as the source adapters |
| Task interference | When jointly trained tasks hurt each other by competing for the same weights |

### 3.2 Fundamental principles

A single adapter is trained for one task. Adapter Fusion combines many adapters, each already trained on a different task, into one model for a new task. The combination is not a fixed average. The fusion layer computes attention weights for every token in every layer, so one token can lean on the sentiment adapter while another leans on the inference adapter.

![A single adapter trained for one task compared with adapter fusion combining many adapters for one model](../images/adapter-fusion/1785862531061-615262773.png)

*This comparison is exactly how adapter fusion builds on top of the simpler single-adapter idea covered earlier in this module.*

### 3.3 Important components

- Query matrix Q: applied to the layer's hidden state (the input that every adapter receives).
- Key matrix K: applied to each adapter's output; the dot product of query and key gives a score per adapter.
- Softmax: turns the scores into weights that add up to 1 across adapters.
- Value matrix V: applied to each adapter's output before the weighted sum; the paper initialises it close to identity so training starts from a plain average.
- Frozen base model and frozen adapters: nothing learned earlier changes, so source tasks keep their accuracy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train one adapter for each source task, or reuse adapters from AdapterHub.
> - Load the base model with all source adapters and freeze everything.
> - Add a fusion layer after the adapters in every transformer layer.
> - For each token, run the hidden state through every adapter in parallel.
> - The fusion layer scores each adapter output against the hidden state and takes a softmax weighted sum.
> - Train only the fusion layers and the target task head.
> - At inference run all adapters and the fusion layer for each layer.

### 4.2 Internal processing

For a hidden vector h in layer l and adapter outputs a_1 to a_N, the fusion layer computes scores s_i = (Q h) · (K a_i), weights w = softmax(s) and output o = sum of w_i x (V a_i). This is ordinary dot product attention where the adapters play the role of the tokens being attended to. Gradients flow only into Q, K, V and the head.

![Input processed separately by each trained adapter a fusion layer combining their outputs combined result sent forward](../images/adapter-fusion/1785862532772-599591462.png)

*This flow is exactly how adapter fusion turns several individually trained adapters into one combined more capable component.*

### 4.3 Data flow

A fusion setup might combine, for example, a sentiment adapter, a summarisation adapter and a translation adapter, as in the figure. In the paper the source adapters came from 16 language understanding tasks such as MNLI, QQP, SST-2 and CommonsenseQA, and each target task was fused from the adapters of all 16 tasks, including its own.

![Adapters trained on sentiment summarization and translation tasks being combined through fusion](../images/adapter-fusion/1785862534594-879070985.png)

*This is exactly the kind of mix adapter fusion is built for combining knowledge from several distinct already-trained tasks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Input to a layer passes through the frozen original sublayer. Several adapters run in parallel on its output. The fusion layer attends over their outputs and produces one combined output, which goes through the residual add and LayerNorm to the next layer.

![Input passing through a frozen layer multiple adapters running in parallel a fusion layer combining outputs final output produced](../images/adapter-fusion/1785862536181-817198832.png)

*This end-to-end view is exactly how adapter fusion fits within the broader parameter efficient fine-tuning covered throughout this module.*

### 5.2 Component interaction

- Adapter Tuning, earlier in this module, produces the source adapters that fusion reuses.
- IA3 and P-tuning, earlier in this module, are single task methods; fusion is about composing several tasks.
- Multi task fine-tuning is the main alternative for sharing knowledge; fusion avoids its task interference.
- The LoRA and QLoRA module comes next in the course. There, combining LoRA adapters is done by weighted merging rather than a learned attention layer.

### 5.3 Scalability considerations

Inference cost grows with the number of fused adapters, because every adapter runs in every layer for every token, plus the attention over them. The fusion layer itself has about 3 x d x d parameters per layer (for BERT base about 1.8 million per layer), which is much larger than one adapter. Most setups therefore fuse a small set of relevant adapters rather than every adapter available.

### 5.4 Where it fits in production

Adapter Fusion fits encoder models that already have a library of task adapters and a new task with little data. For large generative LLMs, teams more often combine LoRA adapters by merging them or route between them, because running many adapters in every layer is costly at scale.

---

## 6. Examples

### 6.1 Beginner example

This example builds three frozen adapters and a fusion layer in PyTorch. The target is the output of adapter 1, so a working fusion layer should learn to put almost all its attention on that adapter.

```python
import torch
import torch.nn as nn


class Adapter(nn.Module):
    def __init__(self, d, m):
        super().__init__()
        self.down = nn.Linear(d, m)
        self.up = nn.Linear(m, d)

    def forward(self, h):
        return h + self.up(torch.relu(self.down(h)))


class AdapterFusion(nn.Module):
    def __init__(self, d):
        super().__init__()
        self.query = nn.Linear(d, d)
        self.key = nn.Linear(d, d)
        self.value = nn.Linear(d, d)
        nn.init.eye_(self.value.weight)
        nn.init.zeros_(self.value.bias)

    def forward(self, h, adapter_outputs):
        stacked = torch.stack(adapter_outputs, dim=-2)
        q = self.query(h).unsqueeze(-2)
        k = self.key(stacked)
        scores = (q * k).sum(-1)
        weights = torch.softmax(scores, dim=-1)
        fused = (weights.unsqueeze(-1) * self.value(stacked)).sum(-2)
        return fused, weights


torch.manual_seed(0)
d = 32
adapters = nn.ModuleList([Adapter(d, 8) for _ in range(3)])
for p in adapters.parameters():
    p.requires_grad = False
fusion = AdapterFusion(d)

h = torch.randn(256, d)
target = adapters[1](h)

opt = torch.optim.Adam(fusion.parameters(), lr=1e-2)
for step in range(301):
    fused, weights = fusion(h, [a(h) for a in adapters])
    loss = nn.functional.mse_loss(fused, target)
    opt.zero_grad()
    loss.backward()
    opt.step()
    if step % 100 == 0:
        mean_w = weights.mean(0).tolist()
        print(f"step {step:3d} loss {loss.item():.4f} attention {[round(w, 2) for w in mean_w]}")

# Output:
# step   0 loss 0.0698 attention [0.34, 0.33, 0.33]
# step 100 loss 0.0000 attention [0.01, 0.97, 0.01]
# step 200 loss 0.0000 attention [0.01, 0.99, 0.01]
# step 300 loss 0.0000 attention [0.0, 0.99, 0.0]

```

Attention starts almost uniform at about one third each. After training it moves to about 0.99 on adapter 1, the adapter that matches the target task. On real tasks the weights are usually spread over several adapters and change per token and per layer.

### 6.2 Intermediate example

With the adapters library (AdapterHub) the workflow is: load a model with AutoAdapterModel, load or add the source adapters, then call add_adapter_fusion(Fuse('sentiment', 'nli', 'qa')) and train_adapter_fusion(Fuse('sentiment', 'nli', 'qa')). The second call freezes the base and the adapters so only the fusion layer and head train. Check the library documentation for the exact version you install.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support analytics team has adapters for intent, urgency and sentiment on one multilingual encoder. A new task, detecting escalation risk, has only 800 labelled tickets. They fuse the three adapters, train only the fusion layers and the new head, and keep serving the original three tasks unchanged from the same base model.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example in section 6.1 is a complete Adapter Fusion layer: frozen bottleneck adapters, query, key and value projections, a softmax over adapters, the value matrix initialised to identity, and a training loop that updates only the fusion parameters. To use it in a real transformer, place it after the adapters in each layer as in the Adapter Tuning lesson and pass the layer's hidden state as h.

### 7.2 Code explanation

- torch.stack(adapter_outputs, dim=-2) puts the N adapter outputs side by side so attention can run over them.
- self.query(h) and self.key(stacked) produce the query and keys; their dot product gives one score per adapter.
- torch.softmax over the adapter dimension turns scores into weights that sum to 1.
- nn.init.eye_ on the value matrix makes the fused output start as a plain weighted average of adapter outputs, as in the paper.
- Only fusion.parameters() go to the optimizer, so the source adapters never change.

### 7.3 Best coding practices

- Freeze both the base model and the source adapters, and verify it by counting trainable parameters.
- Include an adapter trained on the target task itself if you have enough data; the paper did this.
- Log the average attention weights per adapter and layer to see which adapters the task uses.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- adapters (AdapterHub): the reference implementation with Fuse, add_adapter_fusion and train_adapter_fusion.
- AdapterHub: a hub of pretrained task adapters that can be used as fusion sources.
- Hugging Face PEFT: does not implement AdapterFusion, but add_weighted_adapter can combine LoRA adapters with fixed weights, a simpler static alternative.

### 8.2 Frameworks

The adapters library builds on Hugging Face Transformers, so models, tokenizers and the Trainer work as usual. For LoRA based composition, research methods such as LoRAHub learn weights for combining LoRA adapters on a few examples.

### 8.3 Tools

Visualising the fusion attention weights per layer is the main diagnostic. If one adapter gets almost all the weight everywhere, fusion is acting like that single adapter and the others may not be needed.

### 8.4 When to use each

Use Adapter Fusion when you already have relevant task adapters and a new low data task on an encoder model. Use plain Adapter Tuning when the new task has plenty of data. Use LoRA merging or routing when working with large generative LLMs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Non destructive: source adapters and the base model never change, so earlier tasks keep their accuracy.
- No task interference, since each source adapter was trained on its own.
- Reuses existing work; the paper reported gains over single task adapters, especially on low resource target tasks.
- Learns per token and per layer how to combine adapters instead of using a fixed average.

### 9.2 Drawbacks

- Inference is slower because every source adapter runs in every layer.
- The fusion layer adds about 3 x d x d parameters per layer, much more than one adapter.
- Gains are modest on target tasks with plenty of data.
- Unrelated source adapters add cost and can add noise.

### 9.3 Trade-offs

Adapter Fusion trades extra inference compute and fusion parameters for reusing existing knowledge without forgetting. It pays off most when the target task is small and the source tasks are related.

### 9.4 Common mistakes

- Fusing adapters trained on a different base model or checkpoint than the one loaded.
- Leaving the source adapters trainable, which turns fusion into ordinary multi task training and loses the non destructive property.
- Fusing many unrelated adapters and paying their inference cost for no gain.
- Not comparing against a single adapter trained on the target task.

---

## 10. Best Practices

### 10.1 Industry standards

Use the adapters library implementation, fuse a small set of related adapters, and always report a single adapter baseline next to the fused result.

### 10.2 Optimization techniques

Try different subsets of source adapters and drop those that get near zero attention in most layers. Use a learning rate similar to adapter training and early stopping on the target validation set.

### 10.3 Performance recommendations

Measure latency with all fused adapters active at your real batch size. If it is too slow, remove low weight adapters or distil the fused model into one adapter.

---

## 11. Real Company Usage

### 11.1 TU Darmstadt and co-authors

Pfeiffer et al. (2021), from TU Darmstadt with New York University co-authors, introduced AdapterFusion and evaluated it on 16 language understanding tasks, published at EACL 2021.

### 11.2 AdapterHub

The AdapterHub framework from the same research community provides AdapterFusion in the open source adapters library, together with a hub of reusable task adapters.

### 11.3 MAD-X

MAD-X (Pfeiffer et al. 2020) used a related composition idea, stacking language adapters and task adapters, to transfer models such as XLM-R to languages with little labelled data.

### 11.4 LoRAHub

LoRAHub (Huang et al. 2023) applied the fusion idea to LoRA: it learns weights for combining many LoRA modules on a few examples of a new task.

### 11.5 Mixture of LoRA experts

Mixture of LoRA experts methods route tokens between several LoRA adapters with a learned gate, which is the same learn how to combine adapters idea used in AdapterFusion.

### 11.6 Hugging Face PEFT

Hugging Face PEFT offers add_weighted_adapter for combining trained LoRA adapters with chosen weights, a simple static form of adapter composition.

### 11.7 Production architecture

A typical setup stores a library of task adapters per base model version, picks a small related subset for a new task, trains a fusion layer, and serves the fused model while logging fusion weights for analysis.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fused classifier for a small target task, such as detecting sarcasm in product reviews, by fusing adapters for sentiment, natural language inference and topic classification on one encoder.

### 12.2 Step-by-step implementation

1. Train or download three source adapters for the same base model.
2. Train a single adapter on the target task as a baseline.
3. Add a fusion of the three source adapters plus the target adapter and train only the fusion layer and head.
4. Compare accuracy, trainable parameters and latency with the baseline.
5. Plot the average fusion weights per layer to see which adapters helped.

### 12.3 Production-ready approach

Version the fusion layer with the exact list and versions of its source adapters, add a latency budget check, and keep the single adapter baseline as a fallback if fusion does not beat it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading source adapters in a different order from training, so the fusion weights point at the wrong adapters. Another is forgetting to freeze the source adapters, which silently changes the source tasks.

### 13.2 Debugging techniques

Evaluate each source task after fusion training; if their scores changed, something was not frozen. When fusion underperforms, test each source adapter alone on the target task and look at the attention weights to find adapters that add noise.

### 13.3 Monitoring

Track target task accuracy, latency and the average fusion weights over time. A sudden change in weights after retraining shows the model is relying on different knowledge.

### 13.4 Logging

Log the names and versions of all source adapters, their order, the base model revision and the fusion training settings for every fused model.

### 13.5 Security

Check that every source adapter is allowed to be reused. An adapter trained on one customer's private data should not be fused into a model served to someone else.

### 13.6 Cost optimization

Limit the number of fused adapters, drop the ones with low attention weight, and consider distilling the fused model into a single adapter for high traffic serving.

---

## 14. Summary

### 14.1 Key takeaways

- Adapter Fusion trains source adapters first, then learns a per layer attention layer over their outputs for a new task.
- The base model and source adapters stay frozen, so the method is non destructive and avoids task interference.
- It helps most on low resource target tasks with related source adapters.
- It costs extra inference compute because every adapter runs in every layer.

### 14.2 Important points to remember

- The fusion layer uses query, key and value matrices with a softmax over adapters.
- Always compare with a single adapter trained on the target task.
- The LoRA and QLoRA module comes next, where the most widely used PEFT method is covered in depth.

### 14.3 Quick revision

Adapter Fusion composes several frozen task adapters through a learned attention layer in every transformer layer, so a new task can reuse their knowledge without changing them. The LoRA and QLoRA module comes next and covers the most widely used PEFT method in depth.

