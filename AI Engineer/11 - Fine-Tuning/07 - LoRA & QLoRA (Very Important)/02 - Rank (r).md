# Rank r

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/rank-r

The previous lesson covered low rank decomposition. A LoRA update is written as B times A where B is d x r and A is r x k. This lesson is about the one number in that formula you have to pick yourself: the rank r. It decides how many parameters you train and how much the update can express. It is also the most common setting people copy without understanding.

![A rank r dial controlling the size of low rank matrices representing a trade-off between size and capacity](../images/rank-r/1785862735514-128091682.png)

*This is exactly what choosing rank r means: turning a single dial that trades off parameter count against how much capacity the model has to adapt.*

---

## 1. Introduction

### 1.1 What is it?

Rank r is the shared inner dimension of the two LoRA matrices. A is r x k and B is d x r. So each adapted weight matrix gets r x (d + k) trainable numbers. Their product B A can never have rank above r. In Hugging Face PEFT it is the r argument of LoraConfig and its default is 8.

### 1.2 Why does it exist?

LoRA assumes the weight change needed for a task is low rank. But nobody knows in advance how low. A tone or format change may need only a handful of directions. Teaching a model a new programming language may need far more. Rank r is the knob that lets you set this capacity for each job instead of fixing it once for everyone.

### 1.3 Why should you learn it?

Rank r sets the adapter file size and part of the training memory. It also decides whether the update can fit the task at all. Too low and the model underfits no matter how long you train. Too high and you pay more memory for nothing and the run can become harder to tune. Knowing how r behaves lets you pick it with a reason and debug runs that do not learn.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a tailor altering a ready made shirt. Shortening the sleeves needs one or two changes. Turning it into a different style of shirt needs many more. Rank r is how many independent alterations the tailor is allowed to make. Give too few and the shirt never fits. Give too many for a simple job and you only pay more for the same result.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru support team fine tunes an 8B model to answer in their product's tone and JSON format. They also plan a second adapter that teaches the model their internal API docs. They have one 24 GB GPU and want to serve both adapters from one base model. They need to know which rank each adapter needs and what that costs in memory and file size.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson showed that a rank r product can approximate a matrix. It did not say which r is enough. That depends on the task and the data size and on how many matrices you adapt. This lesson turns the math into a practical choice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rank r | The inner dimension of A (r x k) and B (d x r). It is the maximum rank of the update B A |
| Trainable parameters per matrix | r x (d + k). They grow linearly with r |
| Underfitting from low rank | The update cannot express the change the task needs so training loss stalls above what full fine tuning reaches |
| Wasted rank | Rank beyond what the task needs. It adds parameters and memory without improving validation results |
| Scaling factor | PEFT multiplies B A by lora_alpha / r. Changing r with a fixed alpha changes the update size. The next lesson covers this |
| rank_pattern | A PEFT LoraConfig option that sets a different r for specific modules |

### 3.2 Fundamental principles

Three facts drive every rank decision. First the parameter count grows linearly with r. Doubling r doubles the adapter. Second capacity grows with r only up to the true rank of the change the task needs. Past that point extra rank fits nothing new. Third rank is per matrix. Spreading a small r across many matrices often beats a large r on a few. The original LoRA paper found this on GPT-3. Under the same parameter budget adapting both the query and value matrices at r = 4 beat adapting only the query matrix at r = 8.

![Small rank like 4 or 8 with fewer parameters and less capacity compared with large rank like 64 or 128 with more parameters and more capacity](../images/rank-r/1785862737601-564515102.png)

*This comparison is exactly the trade-off anyone configuring LoRA has to weigh when choosing rank r.*

### 3.3 Important components

- The r value: set once in LoraConfig for every targeted module unless rank_pattern overrides it.
- Target modules: which matrices get a pair. The same r on all linear layers costs far more than on q_proj and v_proj only. A later lesson in this module covers target modules.
- Task and data size: style and format changes need little rank. Large new knowledge such as a new domain or language needs much more.
- Validation metric: the only reliable signal for whether a given r is enough.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide the target modules first. All linear layers is the common modern choice.
> - Start with r = 8 or 16 and lora_alpha set to r or 2 x r.
> - Train on a small slice of data and record validation loss and a task metric.
> - Run a short sweep such as r = 4 then 16 then 64 with everything else fixed.
> - Pick the smallest r whose result is within noise of the best one.

### 4.2 Internal processing

Inside each adapted layer the input x is projected down to an r sized vector by A and back up by B. The r sized vector is the bottleneck. Every piece of new behaviour this layer learns must pass through those r numbers. If the task needs a change along 30 independent directions in that layer then r = 8 can capture only the 8 strongest. The rest is lost and training loss stops falling.

![Choosing a task and model picking a starting rank r training and measuring validation performance adjusting r based on results](../images/rank-r/1785862739335-461497518.png)

*This flow is exactly how rank r gets tuned in practice through iteration rather than a single fixed guess.*

### 4.3 Data flow

Three inputs feed the choice. Task complexity sets how much rank the update needs. Dataset size limits how much a large r can learn before it overfits. A few thousand examples rarely benefit from r = 128. GPU memory caps how far you can go. In practice memory is rarely the limit because the frozen base weights and activations dominate. The table in section 6.1 shows this.

![Factors affecting rank choice including task complexity dataset size and available memory](../images/rank-r/1785862741013-957774767.png)

*This is exactly what determines whether a small or large rank r makes sense for a specific fine-tuning job.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The frozen base model sits unchanged. Every targeted matrix gets its own A and B of inner size r. A larger r adds more trainable numbers and optimizer state and a larger adapter file. The frozen weights and their memory stay the same.

![A frozen base model with rank r low rank update matrices larger r using more memory and compute model adapted with chosen capacity](../images/rank-r/1785862742612-882809923.png)

*This end-to-end view is exactly how rank r shapes the memory and compute cost of a LoRA fine-tuning run.*

### 5.2 Component interaction

- The previous lesson on low rank decomposition explains why B A has rank at most r.
- The next lesson covers alpha. PEFT scales the update by lora_alpha / r so r and alpha must be read together.
- Target modules later in this module decide how many matrices each r is multiplied across.
- QLoRA later in this module keeps the base in 4 bit. That shrinks base memory so the adapter and optimizer state become a larger share of the total.

### 5.3 Scalability considerations

For a fixed r the adapter grows with the model's hidden size and layer count. Llama 3 8B with r = 16 on all linear layers trains about 42 million parameters. The same r on a 70B model trains a few hundred million. Bigger models usually need a smaller r relative to their size because the pretrained features already cover more of the task. Serving engines also care about r. vLLM has a max_lora_rank setting and every adapter it serves must fit under it.

### 5.4 Where it fits in production

Teams usually start at r = 8 or 16 on all linear layers. They move to 32 or 64 only when a sweep shows a real gain. Adapters that will be served together on one base model are often kept at the same rank so the serving config stays simple.

---

## 6. Examples

### 6.1 Beginner example

This script counts LoRA parameters for Llama 3 8B at different ranks. It uses the real layer shapes: hidden size 4096 and 32 layers. Key and value projections output 1024 because of grouped query attention and the MLP size is 14336. It compares adapting only q_proj and v_proj with adapting all seven linear layers. It also estimates the memory for LoRA weights plus gradients plus Adam state at 16 bytes per parameter in fp32.

```python
LLAMA_3_8B = {
    "q_proj": (4096, 4096),
    "k_proj": (4096, 1024),
    "v_proj": (4096, 1024),
    "o_proj": (4096, 4096),
    "gate_proj": (4096, 14336),
    "up_proj": (4096, 14336),
    "down_proj": (14336, 4096),
}
NUM_LAYERS = 32
BASE_PARAMS = 8.03e9


def lora_params(targets, r):
    per_layer = sum(r * (d_in + d_out) for name, (d_in, d_out) in LLAMA_3_8B.items() if name in targets)
    return per_layer * NUM_LAYERS


attention_qv = ["q_proj", "v_proj"]
all_linear = list(LLAMA_3_8B)

for r in [4, 8, 16, 32, 64, 128]:
    qv = lora_params(attention_qv, r)
    full = lora_params(all_linear, r)
    train_mem_gb = full * 16 / 1e9
    print(
        f"r={r:3d}  q,v only={qv / 1e6:6.1f}M  all linear={full / 1e6:6.1f}M "
        f"({100 * full / BASE_PARAMS:.2f}% of 8B)  adapter bf16={full * 2 / 1e6:5.0f} MB  "
        f"weights+grads+Adam={train_mem_gb:4.1f} GB"
    )

# Output:
# r=  4  q,v only=   1.7M  all linear=  10.5M (0.13% of 8B)  adapter bf16=   21 MB  weights+grads+Adam= 0.2 GB
# r=  8  q,v only=   3.4M  all linear=  21.0M (0.26% of 8B)  adapter bf16=   42 MB  weights+grads+Adam= 0.3 GB
# r= 16  q,v only=   6.8M  all linear=  41.9M (0.52% of 8B)  adapter bf16=   84 MB  weights+grads+Adam= 0.7 GB
# r= 32  q,v only=  13.6M  all linear=  83.9M (1.04% of 8B)  adapter bf16=  168 MB  weights+grads+Adam= 1.3 GB
# r= 64  q,v only=  27.3M  all linear= 167.8M (2.09% of 8B)  adapter bf16=  336 MB  weights+grads+Adam= 2.7 GB
# r=128  q,v only=  54.5M  all linear= 335.5M (4.18% of 8B)  adapter bf16=  671 MB  weights+grads+Adam= 5.4 GB

```

Even r = 64 on every linear layer trains only about 2% of the model. Its optimizer state is under 3 GB. The frozen 8B base needs about 16 GB in bf16 or about 5 GB in 4 bit. So for most runs r is a quality decision far more than a memory decision.

### 6.2 Intermediate example

This experiment shows underfitting and wasted rank directly. A teacher layer is a frozen weight W plus a hidden update of true rank 12. LoRA layers with different r are trained to copy the teacher. alpha is set to 2 x r so the scaling stays the same for every run.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d, true_rank = 256, 12

W = torch.randn(d, d) / d**0.5
U = torch.linalg.qr(torch.randn(d, true_rank))[0]
V = torch.linalg.qr(torch.randn(d, true_rank))[0]
strengths = torch.linspace(3.0, 0.5, true_rank)
delta_true = U @ torch.diag(strengths) @ V.T

X = torch.randn(4096, d)
Y = X @ (W + delta_true).T


class LoRALinear(nn.Module):
    def __init__(self, weight, r, alpha):
        super().__init__()
        self.weight = nn.Parameter(weight.clone(), requires_grad=False)
        self.A = nn.Parameter(torch.randn(r, weight.shape[1]) / weight.shape[1] ** 0.5)
        self.B = nn.Parameter(torch.zeros(weight.shape[0], r))
        self.scale = alpha / r

    def forward(self, x):
        return x @ self.weight.T + self.scale * (x @ self.A.T @ self.B.T)


for r in [2, 4, 8, 12, 16, 32]:
    torch.manual_seed(1)
    layer = LoRALinear(W, r=r, alpha=2 * r)
    opt = torch.optim.Adam([layer.A, layer.B], lr=1e-2)
    for step in range(600):
        loss = ((layer(X) - Y) ** 2).mean()
        opt.zero_grad()
        loss.backward()
        opt.step()
    trainable = layer.A.numel() + layer.B.numel()
    print(f"r={r:2d}  trainable={trainable:6,}  final loss={loss.item():.5f}")

# Output:
# r= 2  trainable= 1,024  final loss=0.10755
# r= 4  trainable= 2,048  final loss=0.06106
# r= 8  trainable= 4,096  final loss=0.01191
# r=12  trainable= 6,144  final loss=0.00001
# r=16  trainable= 8,192  final loss=0.00006
# r=32  trainable=16,384  final loss=0.00006

```

Below r = 12 the loss stalls because the bottleneck is too narrow. At r = 12 the update is learned almost exactly. r = 16 and r = 32 double and then triple the parameters for no gain. Real tasks have no single true rank. Their updates have many weak directions. But validation curves across ranks show this same pattern of a steep rise followed by a flat plateau.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Bengaluru team runs a sweep on 2,000 examples for the tone and JSON adapter. r = 8 and r = 32 give the same validation score so they ship r = 8 at about 42 MB. For the API docs adapter r = 8 clearly underfits. r = 32 is better and r = 64 adds almost nothing so they ship r = 32. Both adapters are served from one base model with the serving max rank set to 32.

---

## 7. Code Implementation

### 7.1 Complete implementation

In real projects you set r through PEFT. This script builds a tiny random Llama model locally so nothing is downloaded. It wraps the model with LoRA at three ranks and checks the trainable count and the A and B shapes. The tiny model has a hidden size of only 512 so r = 64 is large next to it and the percentages look high. On an 8B model the same r gives well under 1%.

```python
from peft import LoraConfig, get_peft_model
from transformers import LlamaConfig, LlamaForCausalLM

config = LlamaConfig(
    vocab_size=1000,
    hidden_size=512,
    intermediate_size=1376,
    num_hidden_layers=4,
    num_attention_heads=8,
    num_key_value_heads=2,
)

for r in [8, 16, 64]:
    model = LlamaForCausalLM(config)
    lora_config = LoraConfig(
        r=r,
        lora_alpha=2 * r,
        lora_dropout=0.05,
        target_modules="all-linear",
        task_type="CAUSAL_LM",
    )
    peft_model = get_peft_model(model, lora_config)
    trainable, total = peft_model.get_nb_trainable_parameters()
    print(f"r={r:2d}  trainable={trainable:,}  total={total:,}  ({100 * trainable / total:.2f}%)")

q_proj = peft_model.base_model.model.model.layers[0].self_attn.q_proj
print("A shape:", tuple(q_proj.lora_A["default"].weight.shape))
print("B shape:", tuple(q_proj.lora_B["default"].weight.shape))
print("scaling:", q_proj.scaling["default"])

# Output:
# r= 8  trainable=287,744  total=12,391,936  (2.32%)
# r=16  trainable=575,488  total=12,679,680  (4.54%)
# r=64  trainable=2,301,952  total=14,406,144  (15.98%)
# A shape: (64, 512)
# B shape: (512, 64)
# scaling: 2.0

```

### 7.2 Code explanation

- lora_params in 6.1 adds r x (d_in + d_out) for each targeted matrix and multiplies by the number of layers.
- In 6.2 B starts at zero so every run begins from the base layer. Only A and B go to the optimizer.
- self.scale = alpha / r matches what PEFT does. Keeping alpha = 2 x r keeps the scale fixed so the sweep compares rank alone.
- target_modules="all-linear" in 7.1 tells PEFT to adapt every linear layer except the output head.
- get_nb_trainable_parameters returns the trainable and total counts. The trainable count grows exactly linearly with r.
- lora_A has shape (r, in_features) and lora_B has shape (out_features, r). scaling is lora_alpha / r which is 2.0 here.

### 7.3 Best coding practices

- Change one thing at a time in a sweep. Keep alpha / r fixed or the run is testing two settings at once.
- Print the trainable parameter count every run to catch a wrong r or wrong targets early.
- Use rank_pattern in LoraConfig when one group of layers clearly needs more rank than the rest.
- Save r and lora_alpha with the adapter. PEFT writes them into adapter_config.json automatically.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: LoraConfig(r=...) with default 8. rank_pattern sets per module ranks and use_rslora=True switches the scale to alpha / sqrt(r).
- PEFT AdaLoraConfig: AdaLoRA starts with a larger rank and prunes it during training to give more rank to the matrices that need it.
- PyTorch: torch.linalg.svdvals on a trained B @ A shows how many of the r directions the adapter really uses.

### 8.2 Frameworks

TRL takes a LoraConfig through its peft_config argument. Unsloth and Axolotl and LLaMA-Factory and torchtune all expose r as a top level option such as lora_r or lora_rank. vLLM serves LoRA adapters only up to its max_lora_rank setting. So the rank you train also matters at deployment.

### 8.3 Tools

Experiment trackers such as Weights and Biases or MLflow make rank sweeps easy to compare. Log r and lora_alpha and target modules as run parameters and plot validation loss against r. A simple spreadsheet of r x (d + k) per matrix is enough to estimate adapter size before any training.

### 8.4 When to use each

Use a single r for almost every project. Use rank_pattern when analysis shows some layers need more capacity. Try AdaLoRA when you want the library to share out a fixed rank budget. Try rsLoRA when you want to use a high rank such as 128 or more and see it learn faster than plain LoRA at that rank.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One integer controls adapter size exactly and predictably.
- Small ranks work well for many instruction tuning and formatting tasks. The LoRA paper found even r = 1 or 2 competitive on GPT-3 for some benchmarks.
- Low rank adapters are small enough to keep many per base model and switch per request.

### 9.2 Drawbacks

- There is no formula for the right r. It has to be found by experiment.
- r interacts with alpha and learning rate and target modules. A bad result at one r may really be a bad learning rate.
- For large knowledge heavy training even high ranks can fall short of full fine tuning. Research on code and maths training found this.

### 9.3 Trade-offs

Low r gives small fast adapters and less overfitting on small data. It risks underfitting tasks that need broad change. High r gives more capacity and is closer to full fine tuning on big datasets. It costs more memory and storage and needs more data to use well. Adapting more matrices at a moderate r is often a better use of the same budget than a very high r on a few.

### 9.4 Common mistakes

- Raising r while keeping lora_alpha fixed. The scale alpha / r drops so the update gets weaker and the larger rank looks worse than it is.
- Setting r = 256 by default on a small dataset. The adapter is large and the result is no better.
- Blaming r when the real issue is that only q_proj and v_proj were targeted.
- Training an adapter at a rank higher than the serving engine allows and finding out at deployment.

---

## 10. Best Practices

### 10.1 Industry standards

Common starting points are r = 8 or 16 with lora_alpha equal to r or 2 x r on all linear layers. Raise to 32 or 64 for code or maths or domain heavy data. The QLoRA paper found that once LoRA was applied to all linear layers the choice of r between 8 and 256 made little difference in their tests. So target modules matter more than r for many instruction tuning jobs.

### 10.2 Optimization techniques

Run the sweep on a small data slice with short training to save GPU time. Use a log scale such as 4 then 16 then 64 rather than many close values. After training compute the singular values of B @ A for a few layers. If only a few are large the rank can be cut. If all r are similar in size the layer may want more.

### 10.3 Performance recommendations

Choose the smallest r within noise of the best validation score. Keep a held out test set to confirm the choice. If no rank closes the gap to your target try more target modules or more data or full fine tuning before pushing r ever higher.

---

## 11. Real Company Usage

### 11.1 Microsoft LoRA paper

Hu et al. at Microsoft (2021) tested ranks from 1 to 64 on GPT-3 175B. Very small ranks were already competitive when the query and value matrices were adapted. The top directions learned at r = 8 and r = 64 overlapped strongly. This suggested the useful update really is low rank for those tasks.

### 11.2 QLoRA

Dettmers et al. at the University of Washington (2023) found that applying LoRA to all linear layers mattered far more than the value of r. Their Guanaco models used r = 64 on a 4 bit base. QLoRA is covered later in this module.

### 11.3 Databricks and Columbia

The 2024 paper LoRA Learns Less and Forgets Less by Biderman et al. compared LoRA with full fine tuning on code and maths. LoRA trailed full fine tuning most on large continued pretraining datasets. The weight changes from full fine tuning had a rank 10 to 100 times higher than typical LoRA settings. That is a clear case where a small r is not enough.

### 11.4 Thinking Machines Lab

The 2025 study LoRA Without Regret from Thinking Machines Lab found that LoRA matched full fine tuning on small and medium post training datasets. It fell behind once the data held more information than the adapter could store. Applying LoRA to all layers including the MLP was important. For reinforcement learning even very low ranks were enough.

### 11.5 AdaLoRA

Zhang et al. (2023) proposed AdaLoRA which gives each matrix its own rank based on importance during training. It is available in Hugging Face PEFT as AdaLoraConfig.

### 11.6 Hugging Face PEFT

PEFT sets the LoraConfig default to r = 8 and lora_alpha = 8. Most public fine tuning recipes start from this range and tune upward.

### 11.7 Production architecture

A typical pipeline has a cheap sweep stage over a few ranks on sampled data. A full training run follows at the chosen r. An evaluation gate comes next. The final step registers the adapter with its r and alpha so the serving layer can check it fits the engine's maximum rank.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a rank planner and sweep tool. Given a model's layer shapes it prints adapter size and optimizer memory for each r and target set. It then runs a small sweep on a synthetic or real task and recommends the smallest good rank.

### 12.2 Step-by-step implementation

1. Extend lora_params from 6.1 to read layer shapes from any model by looping over its nn.Linear modules.
2. Print a table of r against trainable parameters and adapter MB and optimizer GB.
3. Reuse the 6.2 experiment with a different true rank and noise added to Y and plot final loss against r.
4. Add a rule that picks the smallest r whose loss is within 5% of the best and print it.
5. Optionally run the 7.1 PEFT setup on a small open model for a few hundred steps at three ranks and compare.

### 12.3 Production-ready approach

Run the sweep with PEFT and TRL on a real validation set. Log every run to an experiment tracker. Store the chosen r and alpha in the adapter config. Check the rank against the serving engine limit in CI before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a sweep where r changes but lora_alpha stays at 16. At r = 64 the update scale is then only 0.25 and the run looks weak. Another is a merged or served model that fails to load because the adapter rank exceeds the server's maximum.

### 13.2 Debugging techniques

If training loss stalls high try a larger r with alpha / r fixed. If loss falls but validation gets worse the rank may be too high for the data. Try a lower r or more lora_dropout. Inspect torch.linalg.svdvals(B @ A) for a few layers to see how much of the rank is actually used.

### 13.3 Monitoring

Track validation loss and a task metric per rank. Also track the norm of B @ A per layer during training. Layers whose update norm stays near zero may not need adapting at all.

### 13.4 Logging

Log r and lora_alpha and the scaling value and target modules and the trainable parameter count for every run. Without these a result cannot be reproduced.

### 13.5 Security

A higher rank adapter has more capacity to memorise training examples. If the data contains personal or confidential records then a large r on a small dataset raises the risk of leaking them. Store adapters with the same access control as full model weights.

### 13.6 Cost optimization

Adapter storage and per adapter serving memory scale linearly with r. Halving r halves both. For multi tenant serving with hundreds of adapters a smaller r directly lowers memory per tenant.

---

## 14. Summary

### 14.1 Key takeaways

- Rank r is the inner size of A (r x k) and B (d x r). Each adapted matrix gets r x (d + k) trainable numbers.
- Capacity grows with r only up to the rank the task needs. Past that point extra rank is wasted.
- Target modules often matter more than r. Many tasks work well at r = 8 to 16 on all linear layers.
- Large knowledge heavy datasets can need much higher ranks or full fine tuning.

### 14.2 Important points to remember

- PEFT default is r = 8 and the update is scaled by lora_alpha / r.
- Sweep r on a log scale with alpha / r fixed and pick the smallest r near the best score.
- The next lesson covers alpha. It is the scaling factor that works alongside rank r.

### 14.3 Quick revision

Rank r sets the size and capacity of a LoRA adapter. Parameters grow as r x (d + k) per matrix. Too small underfits and too large wastes memory. Start at 8 or 16 on all linear layers and sweep with alpha / r fixed. Then keep the smallest rank that matches the best result. The next lesson covers alpha which scales the update.

