# Alpha

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/alpha

The previous lesson covered rank r. It sets the inner size of the LoRA matrices B (d x r) and A (r x k). This lesson covers alpha. It is a constant that scales the update B A before it is added to the frozen weight. In Hugging Face PEFT it is lora_alpha. The layer does not use alpha on its own. It uses the ratio alpha / r. That ratio is the part most people get wrong.

![A low rank update scaled by alpha over r before being added to frozen weights](../images/alpha/1785862822815-387084947.png)

*This is exactly what alpha does: it scales the low rank update's strength before it gets added to the frozen model's weights.*

---

## 1. Introduction

### 1.1 What is it?

A LoRA layer computes W x + (alpha / r) B A x. W is the frozen weight. B and A are the trained matrices. alpha / r is a fixed number called the scaling. Alpha is not trained. You set it in the config and it multiplies every output of the LoRA branch. PEFT's default is lora_alpha = 8 with r = 8 so the default scaling is 1.

### 1.2 Why does it exist?

The LoRA paper (Hu et al. 2021) added the alpha / r factor for one practical reason. When you change r the size of B A x changes too because it is a sum over r terms. Dividing by r keeps the update size roughly steady across ranks. Then you do not have to retune the learning rate every time you try a new r. The paper also noted that with the Adam optimizer tuning alpha is roughly like tuning the learning rate. So the authors set alpha to the first r they tried and did not tune it further.

### 1.3 Why should you learn it?

Alpha changes how fast and how strongly the adapter moves the model. A run with the wrong ratio can look like a bad rank or a bad dataset. Copying lora_alpha = 16 from a recipe that used r = 8 into a run with r = 64 cuts the scaling from 2 to 0.25. Understanding the ratio lets you read any LoRA config and know what it really does.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the volume knob on a phone and the number of speakers in a hall. Rank r is how many speakers you install. Alpha is the volume setting. If the sound engineer divides the volume by the number of speakers then adding speakers does not suddenly make the hall too loud. alpha / r works like that. It keeps the total sound of the update steady when you change how many channels it has.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech team in Pune fine tunes a model to grade short answers. Their first run uses r = 8 and alpha = 16 and works well. They raise r to 64 for more capacity and keep alpha = 16. The new run learns slower and scores worse. They conclude a higher rank hurts. The real cause is that the scaling fell from 2 to 0.25 so the adapter's effective learning rate dropped by about eight times.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Rank decides how many directions the update can use. Alpha decides how large the update is for a given B and A. Both feed the same number: the scaling alpha / r. Without understanding it you cannot compare runs across ranks or reuse settings from papers and recipes safely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Alpha (lora_alpha) | A fixed number set in the config. It is not trained |
| Scaling | The factor applied to B A x. It is alpha / r in standard LoRA |
| rsLoRA | Rank stabilised LoRA (Kalajdzievski 2023). It uses alpha / sqrt(r) so high ranks keep learning well. In PEFT set use_rslora=True |
| Effective learning rate | How fast the model output actually changes per step. With Adam it rises with both the learning rate and the scaling |
| Merging | Folding the update into the weight as W + (alpha / r) B A after training |

### 3.2 Fundamental principles

Only the ratio matters to the forward pass. r = 8 with alpha = 16 and r = 16 with alpha = 32 both give a scaling of 2. With a fixed ratio the update size stays similar as r changes. With a fixed alpha a larger r means a smaller scaling. Adam updates each parameter by roughly the learning rate no matter the gradient size. So a larger scaling makes each step move the model output further. That is why alpha behaves much like a multiplier on the learning rate for the LoRA branch.

![Rank r controlling the size of low rank matrices compared with alpha controlling the strength of the update once applied](../images/alpha/1785862825145-538573818.png)

*This comparison is exactly why alpha and rank r are two separate settings even though they are often tuned together.*

### 3.3 Important components

- lora_alpha: the number you set. Defaults to 8 in PEFT.
- r: the rank from the previous lesson. It is the denominator of the scaling.
- use_rslora: switches the denominator from r to sqrt(r).
- Learning rate: interacts with the scaling. Changing one often means changing the other.
- The scaling value: stored per layer in PEFT as layer.scaling["default"]. It is the number to log and check.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick r and set lora_alpha. Common choices are alpha = r (scaling 1) or alpha = 2 x r (scaling 2).
> - PEFT computes scaling = alpha / r once when it creates each LoRA layer.
> - In each forward pass the layer adds scaling x B (A x) to W x.
> - During training only A and B change. The scaling stays fixed.
> - When merging PEFT adds scaling x B A to W so the merged model gives the same output.

### 4.2 Internal processing

Inside the layer the input is projected down by A then up by B and then multiplied by the scaling. Because B starts at zero the scaling has no effect at step 0. It matters from the first update. A larger scaling makes gradients flowing to A and B larger too. Adam normalises gradient size so the steps stay about the same. The scaling then multiplies the effect of those steps on the output.

![Computing A times B dividing by rank r multiplying by alpha adding the scaled update to frozen weights](../images/alpha/1785862826679-396614141.png)

*This flow is exactly how alpha and rank r combine to produce the final scaling applied to a LoRA update.*

### 4.3 Data flow

Two conventions cover most recipes. alpha = r gives a scaling of 1. It is the PEFT default and what the LoRA paper effectively used. alpha = 2 x r gives a scaling of 2. It is common in community fine tuning guides. Some well known setups use a small scaling instead. The QLoRA paper used r = 64 with alpha = 16 which is a scaling of 0.25 with a matching learning rate. None of these is right on its own. Each works together with its learning rate.

![Common alpha to rank ratios including alpha equal to rank and alpha twice the rank](../images/alpha/1785862828229-549550340.png)

*This is exactly the kind of practical rule of thumb used when first configuring a LoRA fine-tuning run.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The frozen weight W sits on the main path. The LoRA branch computes B A x and multiplies it by alpha / r. The two paths are added. A larger scaling makes the branch count for more in the sum.

![A frozen base weight with a low rank update scaled by alpha higher alpha meaning stronger adaptation combined weight used in forward pass](../images/alpha/1785862830281-846026921.png)

*This end-to-end view is exactly how alpha shapes the final strength of adaptation applied during LoRA fine-tuning.*

### 5.2 Component interaction

- The previous lesson on rank r supplies the denominator. Changing r without changing alpha changes the scaling.
- The next lesson covers target modules. The same scaling is applied in every targeted layer unless alpha_pattern overrides it.
- Merging adapters later in this module uses the same scaling when it folds B A into W.
- QLoRA later in this module uses the same formula on top of a 4 bit base.

### 5.3 Scalability considerations

Alpha adds no parameters and no memory. Its effect does change with rank though. With standard alpha / r scaling very high ranks such as 256 can learn slowly because the scaling becomes small. rsLoRA was proposed to fix this. Its alpha / sqrt(r) rule lets high rank adapters keep learning at a healthy rate.

### 5.4 Where it fits in production

Most teams fix a ratio such as alpha = r or alpha = 2 x r for all runs and tune the learning rate instead. Treating the learning rate as the main dial and the ratio as a constant keeps sweeps simple. It also makes results comparable across ranks.

---

## 6. Examples

### 6.1 Beginner example

This script builds a tiny model with one linear layer and asks PEFT what scaling it uses for several settings. Nothing is downloaded.

```python
import torch.nn as nn
from peft import LoraConfig, get_peft_model


class Tiny(nn.Module):
    def __init__(self):
        super().__init__()
        self.proj = nn.Linear(64, 64)

    def forward(self, x):
        return self.proj(x)


settings = [
    (8, 8, False),
    (8, 16, False),
    (16, 32, False),
    (64, 16, False),
    (64, 16, True),
]
for r, alpha, rslora in settings:
    config = LoraConfig(r=r, lora_alpha=alpha, use_rslora=rslora, target_modules=["proj"])
    model = get_peft_model(Tiny(), config)
    scaling = model.base_model.model.proj.scaling["default"]
    rule = "alpha / sqrt(r)" if rslora else "alpha / r"
    print(f"r={r:2d}  alpha={alpha:2d}  {rule:15s} -> scaling={scaling:.2f}")

# Output:
# r= 8  alpha= 8  alpha / r       -> scaling=1.00
# r= 8  alpha=16  alpha / r       -> scaling=2.00
# r=16  alpha=32  alpha / r       -> scaling=2.00
# r=64  alpha=16  alpha / r       -> scaling=0.25
# r=64  alpha=16  alpha / sqrt(r) -> scaling=2.00

```

r = 8 with alpha = 16 and r = 16 with alpha = 32 give the same scaling. r = 64 with alpha = 16 falls to 0.25. With rsLoRA the same r = 64 and alpha = 16 give a scaling of 2 because 16 / sqrt(64) = 2.

### 6.2 Intermediate example

This experiment trains a LoRA branch to learn a hidden rank 8 update. Every run uses Adam for the same 100 steps. Only r and alpha and the learning rate change. Lower loss means the update was learned faster.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d, true_rank = 256, 8
W = torch.randn(d, d) / d**0.5
delta_true = torch.randn(d, true_rank) @ torch.randn(true_rank, d) / d**0.5
X = torch.randn(4096, d)
Y = X @ (W + delta_true).T


def train(r, alpha, lr=1e-3, steps=100, rslora=False):
    torch.manual_seed(1)
    A = nn.Parameter(torch.randn(r, d) / d**0.5)
    B = nn.Parameter(torch.zeros(d, r))
    scale = alpha / r**0.5 if rslora else alpha / r
    opt = torch.optim.Adam([A, B], lr=lr)
    for _ in range(steps):
        pred = X @ W.T + scale * (X @ A.T @ B.T)
        loss = ((pred - Y) ** 2).mean()
        opt.zero_grad()
        loss.backward()
        opt.step()
    return scale, loss.item()


start = ((X @ W.T - Y) ** 2).mean().item()
print(f"loss before training: {start:.4f}")
runs = [
    ("r=8   alpha=8", dict(r=8, alpha=8)),
    ("r=8   alpha=16", dict(r=8, alpha=16)),
    ("r=8   alpha=8   lr x2", dict(r=8, alpha=8, lr=2e-3)),
    ("r=32  alpha=8", dict(r=32, alpha=8)),
    ("r=32  alpha=32", dict(r=32, alpha=32)),
    ("r=32  alpha=8   rsLoRA", dict(r=32, alpha=8, rslora=True)),
]
for name, kwargs in runs:
    scale, loss = train(**kwargs)
    print(f"{name:24s} scaling={scale:5.2f}  loss after 100 steps={loss:.4f}")

# Output:
# loss before training: 7.8752
# r=8   alpha=8            scaling= 1.00  loss after 100 steps=5.4926
# r=8   alpha=16           scaling= 2.00  loss after 100 steps=4.2145
# r=8   alpha=8   lr x2    scaling= 1.00  loss after 100 steps=2.7039
# r=32  alpha=8            scaling= 0.25  loss after 100 steps=5.1548
# r=32  alpha=32           scaling= 1.00  loss after 100 steps=1.7263
# r=32  alpha=8   rsLoRA   scaling= 1.41  loss after 100 steps=1.0344

```

Doubling alpha at r = 8 speeds up learning much like raising the learning rate does. The two are not identical but they push in the same direction. Raising r to 32 with alpha fixed at 8 drops the scaling to 0.25. The extra rank then gives almost no gain. Keeping alpha / r at 1 with r = 32 lets the extra rank help. rsLoRA with the same alpha = 8 keeps the scaling at 1.41 and learns fastest here.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Pune team fixes the ratio at alpha = 2 x r. Now r = 8 runs with alpha = 16 and r = 64 runs with alpha = 128. Both have scaling 2. They sweep the learning rate at 1e-4 and 2e-4 and 5e-4 for each rank. With the scaling held constant r = 64 shows a small real gain over r = 8. They ship r = 64 and log alpha and r and the scaling with the adapter.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script shows where the scaling ends up after training. It makes B nonzero as if training had happened. It then merges the adapter with merge_and_unload and checks that the merged weight is exactly W + (alpha / r) B A.

```python
import torch
import torch.nn as nn
from peft import LoraConfig, get_peft_model


class Tiny(nn.Module):
    def __init__(self):
        super().__init__()
        self.proj = nn.Linear(64, 64, bias=False)

    def forward(self, x):
        return self.proj(x)


torch.manual_seed(0)
base = Tiny()
W = base.proj.weight.detach().clone()
model = get_peft_model(base, LoraConfig(r=8, lora_alpha=16, target_modules=["proj"]))

layer = model.base_model.model.proj
with torch.no_grad():
    layer.lora_B["default"].weight.normal_(std=0.02)

A = layer.lora_A["default"].weight.detach()
B = layer.lora_B["default"].weight.detach()
scaling = layer.scaling["default"]
x = torch.randn(4, 64)
adapted_out = model(x).detach()

merged = model.merge_and_unload()
expected_W = W + scaling * (B @ A)
print("scaling used:", scaling)
print("merged weight = W + (alpha / r) B A:", torch.allclose(merged.proj.weight, expected_W, atol=1e-6))
print("merged model gives same output:", torch.allclose(merged(x), adapted_out, atol=1e-5))
print("without the scale it would differ:", not torch.allclose(merged.proj.weight, W + B @ A, atol=1e-6))

# Output:
# scaling used: 2.0
# merged weight = W + (alpha / r) B A: True
# merged model gives same output: True
# without the scale it would differ: True

```

### 7.2 Code explanation

- LoraConfig(r=..., lora_alpha=..., use_rslora=...) sets the rank and alpha and the scaling rule.
- layer.scaling["default"] holds the scaling PEFT computed for the adapter named default.
- In 6.2 scale = alpha / r or alpha / sqrt(r) multiplies the LoRA branch exactly as PEFT does.
- lora_A["default"].weight has shape (r, in_features) and lora_B["default"].weight has shape (out_features, r).
- merge_and_unload adds scaling x B A into the base weight and returns a plain model with no LoRA layers.
- The last check shows that merging B A without the scaling would give a different weight.

### 7.3 Best coding practices

- Set lora_alpha from r in code such as lora_alpha = 2 * r so a rank change never silently changes the scaling.
- Print layer.scaling once at the start of every run.
- Use alpha_pattern only when you deliberately want different scaling for some modules.
- Never hand merge an adapter with W + B @ A. Use PEFT's merge so the scaling is applied.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: lora_alpha (default 8), use_rslora and alpha_pattern in LoraConfig. The values are saved in adapter_config.json.
- Microsoft loralib: the original LoRA reference code where the alpha / r scaling first appeared.
- Hugging Face diffusers: lets you set a LoRA scale at inference time. It multiplies the adapter's effect on top of the trained scaling and is a common way to soften a style LoRA.

### 8.2 Frameworks

TRL and Unsloth and Axolotl and LLaMA-Factory and torchtune expose alpha as lora_alpha or a similar name next to the rank. They all use the same alpha / r rule by default. Some also offer an rsLoRA switch. Always check which rule a framework uses before copying numbers from another one.

### 8.3 Tools

Experiment trackers such as Weights and Biases or MLflow should record r and lora_alpha and the computed scaling as run parameters. Plotting loss curves grouped by scaling instead of by alpha makes runs across ranks easy to compare.

### 8.4 When to use each

Use standard alpha / r with a fixed ratio for most runs at ranks up to about 64. Use rsLoRA when you train at high ranks such as 128 or 256 and see them learn slower than smaller ranks. Use alpha_pattern only for experiments that need different strengths per layer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A fixed alpha / r ratio keeps the update size similar when you change rank. You can reuse a learning rate across ranks.
- It adds no parameters and no compute.
- The scaling is folded into W at merge time so it has no inference cost.

### 9.2 Drawbacks

- Alpha overlaps with the learning rate. Tuning both at once wastes compute and confuses results.
- The name hides the ratio. The same alpha means very different things at r = 8 and r = 128.
- Standard alpha / r can make very high ranks learn slowly. rsLoRA exists to fix this.

### 9.3 Trade-offs

A large scaling speeds up learning but can make training unstable with loss spikes at a given learning rate. A small scaling is stable but can leave the adapter undertrained in your step budget. Hold the ratio fixed and use the learning rate as the main dial. That is usually simpler than tuning alpha directly.

### 9.4 Common mistakes

- Copying lora_alpha from a recipe without copying its r and learning rate.
- Raising r and keeping alpha fixed then concluding that higher rank does not help.
- Tuning alpha and the learning rate in the same sweep as if they were independent.
- Believing that changing alpha after training is free tuning. The adapter was trained at one scaling. Changing it later only makes the learned update stronger or weaker.

---

## 10. Best Practices

### 10.1 Industry standards

Start with alpha = r or alpha = 2 x r and keep that ratio for every run in a project. Common LoRA learning rates with AdamW are around 1e-4 to 3e-4 at those ratios. The Thinking Machines Lab study LoRA Without Regret (2025) found the best LoRA learning rate was roughly ten times the best full fine tuning rate. So do not reuse a full fine tuning learning rate as is.

### 10.2 Optimization techniques

Sweep the learning rate on a log scale with the ratio fixed. If high ranks underperform lower ones at the same ratio try use_rslora=True. Change alpha itself only when you must match a published setup exactly.

### 10.3 Performance recommendations

If a run underfits first check the scaling and the learning rate. Raising either one is cheaper than raising r. If loss spikes or the model starts producing garbage lower the learning rate or the scaling. Keep the setting that gives the best validation score.

---

## 11. Real Company Usage

### 11.1 Microsoft LoRA paper

Hu et al. at Microsoft (2021) introduced the alpha / r scaling. They set alpha to the first rank they tried and did not tune it. This kept the learning rate valid across rank changes.

### 11.2 QLoRA

Dettmers et al. at the University of Washington (2023) trained their Guanaco models with r = 64 and lora_alpha = 16. That is a scaling of 0.25 paired with its own learning rate. It is a good example of why alpha only makes sense next to r and the learning rate.

### 11.3 rsLoRA

Kalajdzievski (2023) showed that the standard alpha / r scaling slows learning at high ranks. The paper proposed alpha / sqrt(r) instead. Hugging Face PEFT added it as use_rslora.

### 11.4 Thinking Machines Lab

The 2025 study LoRA Without Regret used a fixed alpha with the 1 / r scaling. It found that the best learning rate then stayed roughly the same across ranks. This matches the original reason the scaling exists.

### 11.5 Hugging Face PEFT

PEFT defaults to r = 8 and lora_alpha = 8 which is a scaling of 1. It stores r and lora_alpha and use_rslora in adapter_config.json. Anyone loading the adapter gets the same scaling.

### 11.6 Hugging Face diffusers

Stable Diffusion LoRA users often load a style adapter at a scale such as 0.5 to weaken it at inference. diffusers supports this directly. It shows that scaling an already trained update changes its strength but does not change what it learned.

### 11.7 Production architecture

A typical pipeline fixes the alpha to r ratio in a shared config. It sweeps the learning rate and rank and logs the computed scaling. Adapters are saved with their adapter_config.json so merging and serving apply the same scaling the adapter was trained with.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a LoRA config checker. It reads adapter_config.json files from a folder and prints r and lora_alpha and use_rslora and the computed scaling. It flags adapters whose scaling is far from the team's standard. Then use the 6.2 experiment to see how scaling and learning rate trade off.

### 12.2 Step-by-step implementation

1. Write a function that returns alpha / r or alpha / sqrt(r) from a config dict.
2. Save a few PEFT adapters with different settings using the 6.1 tiny model and read their adapter_config.json files.
3. Print a table of r and alpha and scaling and flag any scaling below 0.5 or above 4.
4. Rerun the 6.2 experiment with three learning rates for each scaling and plot loss against learning rate.
5. Confirm with the 7.1 check that merging any of these adapters uses the right scaling.

### 12.3 Production-ready approach

Put the ratio rule in shared training code so nobody sets lora_alpha by hand. Log the scaling with every run. Add a CI check that reads each adapter_config.json before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a rank change with a fixed alpha that silently shrinks the scaling. Another is merging adapters by hand without the scaling. The merged model then behaves differently from the adapter. A third is copying a config from a framework that uses rsLoRA into one that does not.

### 13.2 Debugging techniques

If an adapter barely changes the model print layer.scaling and the learning rate first. Then check that B is not still near zero after training. If training is unstable halve the learning rate before touching anything else. Compare the outputs of the adapted and merged models on a few inputs to catch merge bugs.

### 13.3 Monitoring

Track training loss and the norm of scaling x B A for a few layers. A norm that stays near zero means the update is too weak. A norm that jumps suddenly often comes before a loss spike.

### 13.4 Logging

Log r and lora_alpha and use_rslora and the computed scaling and the learning rate for every run. These five together describe how strong the update is. Any one alone is not enough.

### 13.5 Security

An adapter loaded with a different scaling than it was trained with can behave in unexpected ways. Safety tuning can be weakened or exaggerated. Keep adapter_config.json with the weights and load adapters through the library rather than by hand.

### 13.6 Cost optimization

Fixing the ratio removes alpha from your sweeps. That cuts the number of training runs needed. Spend the saved compute on a better learning rate sweep or more evaluation.

---

## 14. Summary

### 14.1 Key takeaways

- A LoRA layer computes W x + (alpha / r) B A x. Alpha is a fixed number and only the ratio alpha / r matters.
- The ratio keeps the update size steady across ranks so learning rates carry over.
- With Adam a larger scaling acts much like a larger learning rate for the LoRA branch.
- rsLoRA uses alpha / sqrt(r) so high ranks keep learning well.

### 14.2 Important points to remember

- PEFT default is lora_alpha = 8 with r = 8 which is a scaling of 1.
- Set alpha from r such as alpha = 2 x r and tune the learning rate rather than alpha.
- The next lesson covers target modules. They decide which layers get a LoRA branch.

### 14.3 Quick revision

Alpha scales the LoRA update by alpha / r. Keep that ratio fixed when you change rank or you silently change the update strength. Treat the learning rate as the main dial. Use rsLoRA for very high ranks. Merging folds the same scaling into the weight. The next lesson covers target modules which decide where LoRA is applied.

