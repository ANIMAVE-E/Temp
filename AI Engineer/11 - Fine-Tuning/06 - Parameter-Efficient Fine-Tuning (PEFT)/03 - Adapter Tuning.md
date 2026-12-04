# Adapter Tuning

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/adapter-tuning

The previous lesson showed why PEFT matters: far less memory, cheap storage and easy swapping. This lesson covers adapter tuning, one of the earliest PEFT methods. Houlsby et al. at Google introduced it in 2019 in the paper Parameter-Efficient Transfer Learning for NLP. The idea is simple: keep the pretrained transformer frozen and insert small trainable bottleneck layers, called adapters, inside every block.

![A frozen base model layer with a small adapter module inserted between layers with only the adapter actually trained](../images/adapter-tuning/1785862267102-425300458.png)

*This is exactly what adapter tuning does: it inserts small trainable modules between existing frozen layers training only those small additions.*

---

## 1. Introduction

### 1.1 What is it?

Adapter tuning adds a small neural network module inside each transformer layer and trains only those modules. Each adapter squeezes the hidden vector down to a small size, applies a nonlinearity, expands it back and adds the result to its input through a residual connection. The original weights never change.

### 1.2 Why does it exist?

Before 2019 the standard way to adapt BERT to a new task was to fine-tune all 110 million parameters and save a full copy per task. Houlsby et al. wanted one shared model for many tasks. On the GLUE benchmark their adapters came within 0.4% of full fine-tuning while adding only about 3.6% new parameters per task.

### 1.3 Why should you learn it?

Adapters introduced ideas that later PEFT methods reuse: freeze the base, add a small bottleneck, start the new module so it changes nothing, and store one small file per task. LoRA, which you will study in the next module, can be seen as a refinement of this idea that removes the extra inference latency adapters add. Adapters also power adapter composition methods such as Adapter Fusion later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a travel plug adapter. Your laptop charger stays the same. You only carry a small adapter for each country. Adapter tuning works the same way: the big model stays the same and you carry one small adapter per task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian edtech company runs one language model for many jobs: grading Hindi answers, tagging question difficulty and detecting doubt types. Fine-tuning a full copy for each job means many full checkpoints to store, test and serve. With adapters the company keeps one frozen model and trains a few MB of adapter weights per job.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The earlier lessons gave the general PEFT idea and its benefits. Adapter tuning is a concrete design that shows how to add capacity to a frozen transformer without breaking what it already knows. The near identity start and the bottleneck are the two tricks that make it work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Adapter module | A small bottleneck network inserted inside a frozen transformer layer |
| Bottleneck size (m) | The small inner dimension of the adapter, for example 64 when the hidden size d is 768 |
| Down projection | A linear layer from d to m |
| Up projection | A linear layer from m back to d |
| Residual connection | The adapter adds its output to its own input so it can start as an identity function |
| Houlsby adapter | The original design with two adapters per layer, after attention and after the feed forward network |
| Pfeiffer adapter | A lighter design with one adapter per layer after the feed forward network |

### 3.2 Fundamental principles

An adapter computes h + W_up(f(W_down h)), where f is a nonlinearity such as GELU. It adds about 2 x d x m parameters (plus small biases) per adapter. For d = 768 and m = 64 that is about 99,000 parameters. The up projection starts at or near zero, so at the start of training the adapter returns its input unchanged and the model behaves exactly like the pretrained one. Training then moves it away from identity only as much as the task needs. Unlike LoRA, which adds low rank matrices beside existing weights, an adapter is a new layer in the data path.

![Adapters as small modules inserted between existing layers compared with LoRA adding low rank matrices alongside existing weights](../images/adapter-tuning/1785862269422-437635042.png)

*This comparison is exactly how adapter tuning differs from other PEFT approaches even though both share the same underlying goal of training far fewer parameters.*

### 3.3 Important components

- Down projection: compresses the d dimensional hidden state to m dimensions. This is where most of the parameter saving comes from.
- Nonlinearity: GELU or ReLU between the two projections lets the adapter learn non linear changes, which a plain low rank matrix cannot.
- Up projection: maps back to d dimensions; initialised at zero so the adapter starts as identity.
- Residual connection: adds the adapter output to its input, keeping the pretrained signal intact.
- Placement: in the Houlsby design after the attention output and after the feed forward output, before each residual add and LayerNorm. Layer norm parameters are usually trained too.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained transformer and freeze all its weights.
> - Insert an adapter after the attention output and after the feed forward output of every layer.
> - Initialise each up projection to zero so the model output is unchanged at step 0.
> - Add a task head (for example a classifier) and train only the adapters, the head and usually the layer norms.
> - Save just the adapter and head weights for this task.
> - For another task, load the same base and a different adapter file.

### 4.2 Internal processing

During the forward pass each hidden vector goes through the frozen sublayer, then through the adapter, then through the usual residual add and LayerNorm. In the backward pass gradients still flow through the frozen layers to reach adapters in earlier layers, but only adapter, head and norm weights are updated. Because the adapter is a sequential step it cannot be folded into the existing weights after training, so it adds a little compute at inference.

![Frozen pretrained layers with small adapter modules inserted between them only adapter parameters updated few new parameters](../images/adapter-tuning/1785862271128-749805169.png)

*This flow is exactly the standard adapter tuning pattern achieving adaptation through small strategically placed additions.*

### 4.3 Data flow

Inside one adapter a vector of size d (for example 768) is projected down to m (for example 64), passed through GELU, projected back up to 768 and added to the original vector. The bottleneck size m is the main knob: Houlsby et al. tried sizes from 8 to 256 and picked per task.

![A typical adapter structure with down projection to a small dimension a nonlinearity applied and up projection back to original dimension](../images/adapter-tuning/1785862273780-322552516.png)

*This is exactly the classic adapter design a small bottleneck structure that keeps the number of new parameters minimal.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Input to a layer passes through the frozen original sublayer. The adapter takes that output, adds its own small correction through the residual path, and the combined result goes to the residual add, LayerNorm and the next layer.

![Input passing through a frozen original layer an adapter module adding its contribution combined into the output](../images/adapter-tuning/1785862275622-816771893.png)

*This end-to-end view is exactly how adapter tuning fits within the broader parameter efficient fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The previous lesson (Why PEFT?) explained the memory and storage benefits that adapters deliver.
- The next lesson covers Prefix Tuning, which leaves the layers alone and instead adds trainable vectors to the attention keys and values.
- Adapter Fusion, later in this module, combines several trained adapters with a learned attention layer.
- LoRA, in the next module, keeps the bottleneck idea but places it beside existing weights so it can be merged and adds no inference latency.

### 5.3 Scalability considerations

Adapter parameters grow linearly with layers, hidden size and bottleneck size. For BERT base with two adapters of size 64 in each of 12 layers you train about 2.4 million parameters, around 2% of the model. Inference cost also grows a little with every adapter because each one is an extra matrix multiply on the critical path. Rücklé et al. (AdapterDrop, 2021) measured adapters as roughly 4 to 6% slower at inference than the base model, depending on setup.

### 5.4 Where it fits in production

Adapters fit setups where one encoder model serves many classification or tagging tasks and where a few percent of extra latency is acceptable. For large generative LLMs most teams now choose LoRA because the weights can be merged before serving.

---

## 6. Examples

### 6.1 Beginner example

Build one adapter in PyTorch, attach it after a frozen feed forward layer and check two key properties: it starts as an identity function and only its weights train.

```python
import torch
import torch.nn as nn


class Adapter(nn.Module):
    def __init__(self, hidden_size, bottleneck_size):
        super().__init__()
        self.down = nn.Linear(hidden_size, bottleneck_size)
        self.act = nn.GELU()
        self.up = nn.Linear(bottleneck_size, hidden_size)
        nn.init.zeros_(self.up.weight)
        nn.init.zeros_(self.up.bias)

    def forward(self, x):
        return x + self.up(self.act(self.down(x)))


class BlockWithAdapter(nn.Module):
    def __init__(self, hidden_size, bottleneck_size):
        super().__init__()
        self.ffn = nn.Sequential(
            nn.Linear(hidden_size, 4 * hidden_size),
            nn.GELU(),
            nn.Linear(4 * hidden_size, hidden_size),
        )
        self.adapter = Adapter(hidden_size, bottleneck_size)
        self.norm = nn.LayerNorm(hidden_size)

    def forward(self, x):
        return self.norm(x + self.adapter(self.ffn(x)))


torch.manual_seed(0)
block = BlockWithAdapter(hidden_size=768, bottleneck_size=64)

for name, param in block.named_parameters():
    param.requires_grad = name.startswith("adapter")

total = sum(p.numel() for p in block.parameters())
trainable = sum(p.numel() for p in block.parameters() if p.requires_grad)
print(f"total={total:,} trainable={trainable:,} ({100 * trainable / total:.2f}%)")

x = torch.randn(2, 10, 768)
ffn_out = block.ffn(x)
print("adapter starts as identity:", torch.allclose(block.adapter(ffn_out), ffn_out))

optimizer = torch.optim.AdamW([p for p in block.parameters() if p.requires_grad], lr=1e-3)
target = torch.randn(2, 10, 768)
for step in range(3):
    loss = nn.functional.mse_loss(block(x), target)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
    print(f"step {step} loss {loss.item():.4f}")
print("frozen FFN got no gradient:", block.ffn[0].weight.grad is None)

# Output:
# total=4,823,104 trainable=99,136 (2.06%)
# adapter starts as identity: True
# step 0 loss 2.0038
# step 1 loss 2.0022
# step 2 loss 2.0000
# frozen FFN got no gradient: True

```

Only about 2% of the parameters train. The identity check passes because the up projection starts at zero. The loss goes down while the frozen feed forward layer gets no gradient at all.

### 6.2 Intermediate example

Now insert Houlsby style adapters (after attention and after the feed forward network) into every layer of a small BERT model built locally from a config.

```python
import torch
import torch.nn as nn
from transformers import BertConfig, BertModel


class Adapter(nn.Module):
    def __init__(self, hidden_size, bottleneck_size):
        super().__init__()
        self.down = nn.Linear(hidden_size, bottleneck_size)
        self.act = nn.GELU()
        self.up = nn.Linear(bottleneck_size, hidden_size)
        nn.init.zeros_(self.up.weight)
        nn.init.zeros_(self.up.bias)

    def forward(self, x):
        return x + self.up(self.act(self.down(x)))


config = BertConfig(hidden_size=256, num_hidden_layers=4, num_attention_heads=4, intermediate_size=1024, vocab_size=8000)
model = BertModel(config)
for param in model.parameters():
    param.requires_grad = False

for layer in model.encoder.layer:
    layer.attention.output.dense = nn.Sequential(layer.attention.output.dense, Adapter(256, 32))
    layer.output.dense = nn.Sequential(layer.output.dense, Adapter(256, 32))

total = sum(p.numel() for p in model.parameters())
trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
print(f"adapters: {2 * len(model.encoder.layer)}")
print(f"trainable {trainable:,} of {total:,} ({100 * trainable / total:.2f}%)")

ids = torch.randint(0, 8000, (1, 12))
print(model(input_ids=ids).last_hidden_state.shape)

# Output:
# adapters: 8
# trainable 133,376 of 5,538,304 (2.41%)
# torch.Size([1, 12, 256])

```

Wrapping each output dense layer with nn.Sequential(dense, adapter) places the adapter before the residual add and LayerNorm, exactly where Houlsby et al. put it. The model output shape is unchanged.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform runs one frozen multilingual encoder. It has one adapter for intent detection, one for language identification and one for urgency scoring. Each adapter is a few MB. Requests for each task load the base once and route through the matching adapter, so adding a new task means training and shipping one small file instead of a new model.

---

## 7. Code Implementation

### 7.1 Complete implementation

The examples in section 6 are the complete implementation: a real Adapter module with zero initialised up projection, freezing of the base, insertion into every layer and a training loop that updates only adapter weights. Run 6.1 first to see one adapter train, then 6.2 to see adapters placed across a whole model.

### 7.2 Code explanation

- Adapter.forward returns x + up(act(down(x))), the bottleneck plus residual from the paper.
- nn.init.zeros_ on the up projection makes the adapter output equal its input at the start, so the pretrained behaviour is preserved.
- Setting requires_grad = False on every base parameter and passing only trainable parameters to AdamW keeps the optimizer state small.
- Wrapping attention.output.dense and output.dense in BERT puts the adapter in the Houlsby positions before the residual add and LayerNorm.

### 7.3 Best coding practices

- Always zero or near zero initialise the up projection; a random start disturbs the pretrained model and slows training.
- Check the trainable count before training; it should match 2 x d x m + d + m per adapter.
- For real projects use a maintained library such as AdapterHub's adapters package instead of hand patching modules.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- adapters (AdapterHub): the main library for bottleneck adapters, with Houlsby and Pfeiffer configs, adapter composition and Adapter Fusion. It replaced the older adapter-transformers package.
- AdapterHub: a hub for sharing trained adapters.
- Hugging Face PEFT: focuses on LoRA, IA3, prefix and prompt tuning and similar methods; it does not ship the classic Houlsby bottleneck adapter.

### 8.2 Frameworks

The adapters library works on top of Hugging Face Transformers models, so the usual Trainer and tokenizer code still applies. Plain PyTorch, as in section 6, is enough when you want full control.

### 8.3 Tools

Use named_parameters() to confirm which weights are trainable, and a simple latency benchmark (for example timing 100 forward passes with and without adapters) to measure the inference cost the adapters add.

### 8.4 When to use each

Use bottleneck adapters when you need non linear task adaptation on encoder models or want adapter composition such as Adapter Fusion. Use LoRA when serving latency matters or for large decoder LLMs, because LoRA weights can be merged into the base. Use prompt or prefix methods when you want even fewer parameters and can accept lower accuracy on small models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Strong accuracy with a few percent of new parameters: within 0.4% of full fine-tuning on GLUE in the original paper.
- The base model is untouched, so forgetting of the original skills is avoided.
- Adapters are modular: one file per task, easy to swap, share and combine.
- The nonlinearity lets an adapter learn changes that a purely linear low rank update cannot.

### 9.2 Drawbacks

- Adapters add extra layers to the forward pass, so inference is slower; the cost is larger at small batch sizes where GPU parallelism cannot hide it.
- They cannot be merged into the base weights the way LoRA can.
- Bottleneck size and placement need tuning for each task.

### 9.3 Trade-offs

Adapter tuning trades a few percent of inference speed for cheap training, tiny per task files and protection of the base model. A bigger bottleneck gives more capacity but more parameters and more latency.

### 9.4 Common mistakes

- Random initialisation of the up projection, which changes the model's output from the first step and hurts training.
- Forgetting to freeze the base so that the whole model trains anyway.
- A bottleneck that is too small for a hard task, or too large so most of the efficiency is lost.
- Forgetting to train the task head and layer norms, which the original method keeps trainable.

---

## 10. Best Practices

### 10.1 Industry standards

Use a maintained implementation, keep the near identity initialisation, start with the Pfeiffer (one adapter per layer) or Houlsby (two per layer) configuration and a bottleneck of 32 to 64 for base sized models.

### 10.2 Optimization techniques

Sweep the bottleneck size on a validation set. Try a higher learning rate than full fine-tuning (around 1e-4 to 1e-3 is common). AdapterDrop removes adapters from the lowest layers to cut inference time with little accuracy loss.

### 10.3 Performance recommendations

Benchmark latency at your real batch size with and without adapters. If the added latency is too high, use fewer adapters, the single adapter Pfeiffer layout, or move to LoRA.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers (Houlsby et al. 2019) introduced adapter tuning and showed near full fine-tuning accuracy on GLUE with about 3.6% new parameters per task.

### 11.2 AdapterHub

The AdapterHub project from TU Darmstadt and collaborators (Pfeiffer et al. 2020) built the open source framework and hub for sharing adapters, which became the reference implementation.

### 11.3 MAD-X for low resource languages

MAD-X (Pfeiffer et al. 2020) used language adapters and task adapters to transfer models such as XLM-R to low resource languages, which is directly relevant to Indian languages with little labelled data.

### 11.4 AdapterDrop

The AdapterDrop paper (Rücklé et al. 2021) measured the inference cost of adapters and showed that dropping adapters from lower layers speeds up inference with small accuracy loss.

### 11.5 Apple

Apple's 2024 foundation models report calls its on device task modules adapters, although they are LoRA style. This shows how the word adapter is now used for many PEFT methods, not only bottleneck layers.

### 11.6 Microsoft

The LoRA paper from Microsoft (Hu et al. 2021) compared against adapters and pointed out their added inference latency, which is a main reason LoRA became the default for large LLMs.

### 11.7 Production architecture

A typical adapter system keeps one frozen base model in memory, stores adapters per task in object storage, loads the right adapter on request and logs which adapter served each request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi task text classifier on one frozen encoder with a separate adapter and head for each task, then measure accuracy and latency against full fine-tuning.

### 12.2 Step-by-step implementation

1. Start from the Adapter class in example 6.1 and the insertion code in example 6.2.
2. Add a classification head per task and train two tasks, each with its own adapters.
3. Save only the adapter and head weights with torch.save on a filtered state_dict.
4. Reload the base once and switch adapters between tasks.
5. Time 100 forward passes with and without adapters to measure the latency cost.

### 12.3 Production-ready approach

Move to the adapters library for tested configs, track bottleneck size and placement for every run, version adapters against the exact base model checkpoint and keep a latency budget check in your evaluation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is placing the adapter after the LayerNorm instead of before the residual add, which changes the design and often hurts accuracy. Another is a randomly initialised up projection that makes the first evaluation much worse than the base model.

### 13.2 Debugging techniques

Check that the model with untrained adapters gives exactly the same output as the base model; if not, the initialisation or placement is wrong. If accuracy stays low, increase the bottleneck size or add the second adapter per layer before giving up on the method.

### 13.3 Monitoring

Track inference latency and throughput with adapters active, and per task accuracy so you notice when one adapter degrades.

### 13.4 Logging

Log adapter type (Houlsby or Pfeiffer), bottleneck size, which layers have adapters, the base model checkpoint and the learning rate for every training run.

### 13.5 Security

Keep adapters for different customers or tasks in separate storage paths and check the adapter ID on every request so one customer's adapter never serves another's traffic.

### 13.6 Cost optimization

Smaller bottlenecks and fewer adapter positions cut training memory, storage and inference cost. Measure the accuracy drop before choosing the smallest setting.

---

## 14. Summary

### 14.1 Key takeaways

- Adapter tuning inserts small bottleneck modules (down projection, nonlinearity, up projection, residual) inside a frozen transformer.
- Zero initialised up projections make each adapter start as identity.
- It reached near full fine-tuning accuracy on GLUE with about 3.6% new parameters per task.
- Adapters add inference latency and cannot be merged, which is why LoRA later became more popular for LLMs.

### 14.2 Important points to remember

- Parameters per adapter are about 2 x d x m.
- Houlsby uses two adapters per layer; Pfeiffer uses one.
- The next lesson covers Prefix Tuning, which adds trainable vectors to the attention keys and values instead of new layers.

### 14.3 Quick revision

Adapter tuning freezes the base model and trains small bottleneck modules with a residual connection inside each layer. It is cheap to train and store per task but adds some inference latency. The next lesson covers Prefix Tuning, which adds trainable vectors to the attention keys and values.

