# Mixture-of-Experts Fine-Tuning

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/mixture-of-experts-fine-tuning

The previous lesson covered task-adaptive pretraining. This lesson covers fine-tuning mixture-of-experts or MoE models. In these models the feed-forward block of each transformer layer is replaced by several expert networks and a small learned router that picks a few experts for every token.

![A model with several specialized expert sub-networks fine-tuned so a router learns which expert handles each input different inputs handled by different specialized experts](../images/mixture-of-experts-fine-tuning/1785875141423-10414312.png)

*This is exactly what mixture-of-experts fine-tuning does: it adapts a model made of specialized expert sub-networks fine-tuning the router that decides which experts handle each input.*

---

## 1. Introduction

### 1.1 What is it?

Mixture-of-experts fine-tuning means adapting an MoE model such as Mixtral or Qwen3-30B-A3B or DeepSeek-V3 to your data. The basic recipe is the same as for a dense model. The differences come from the router and the experts: how routing stays balanced and which parameters you train and how much memory the model needs.

### 1.2 Why does it exist?

MoE models exist because they give a large total parameter count while each token only uses a small part of it. Mixtral 8x7B has about 46.7 billion parameters but each token passes through only 2 of its 8 experts per layer so about 12.9 billion are active. Fine-tuning needs its own care because the router can easily become unbalanced.

### 1.3 Why should you learn it?

Many leading open models are MoE models today including DeepSeek-V3 and Qwen3 MoE variants and Llama 4 and OpenAI's gpt-oss. If you fine-tune open models you will meet MoE models often.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital with many specialist doctors where a triage nurse routes each patient to the most relevant specialist rather than having every doctor see every patient works far more efficiently than a single generalist handling everything. Mixture-of-experts models work the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes Qwen3-30B-A3B for Hindi and English customer support. It runs at the speed of a 3B model but it still needs memory for all 30 billion parameters. Training with plain settings makes the router send most tokens to a few experts. Quality drops and some GPUs sit idle. Knowing about load balancing and which weights to train avoids both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dense fine-tuning covered earlier assumes every parameter sees every token. In an MoE layer each expert only sees the tokens routed to it. So expert gradients are sparse and the router itself is a trainable layer whose choices change during training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Expert | One feed-forward network inside an MoE layer |
| Router (gate) | A small linear layer that scores every expert for each token and picks the top k |
| Top-k routing | Sending each token to the k highest scoring experts (k is 2 in Mixtral) |
| Sparse activation | Using only the chosen experts for a token so active parameters are far fewer than total parameters |
| Load balancing loss | An auxiliary loss that pushes the router to spread tokens evenly across experts |

### 3.2 Fundamental principles

A dense model uses every parameter for every token. An MoE model chooses experts per token and per layer. Routing is not done per query or per document. One sentence can use different experts for each of its words and in each layer.

![A dense model using every parameter for every input compared with mixture-of-experts activating only relevant experts per input](../images/mixture-of-experts-fine-tuning/1785875143467-511610133.png)

*This comparison is exactly why mixture-of-experts fine-tuning requires special consideration for the router and its expert selection behavior.*

### 3.3 Important components

- Experts covered in this lesson as the specialized sub-networks within the model.
- The router covered here as the component deciding which experts handle each input.
- Sparse activation covered here as the efficiency principle underlying this whole architecture.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An input arrives at a mixture-of-experts layer.
> - The router decides which experts are most relevant.
> - Only selected experts process the input.
> - Fine-tuning adjusts both router and expert behavior.

### 4.2 Internal processing

For each token the router produces a score for every expert. A softmax turns the scores into probabilities and the top k experts are kept. Their outputs are added together weighted by the renormalised probabilities. During training an auxiliary load balancing loss multiplies the share of tokens each expert receives by the average router probability for that expert. It is smallest when tokens are spread evenly so it stops the router from collapsing onto a few experts.

![An input arriving at a mixture-of-experts layer router deciding relevant experts only selected experts processing fine-tuning adjusting both](../images/mixture-of-experts-fine-tuning/1785875145090-802214062.png)

*This flow is exactly how mixture-of-experts fine-tuning shapes both the specialized experts themselves and the router deciding how to use them.*

### 4.3 Data flow

MoE is efficient because compute per token depends on active parameters while knowledge capacity depends on total parameters. Experts do not split neatly by topic. The Mixtral paper found little domain specialisation and saw routing follow syntax and token patterns more than subject. Do not expect a billing expert and a technical expert.

![Mixture-of-experts being efficient because total parameters grow but only a fraction activate per input different experts specializing in different input types](../images/mixture-of-experts-fine-tuning/1785875146652-55809529.png)

*This is exactly why mixture-of-experts architectures let models grow to huge total sizes while keeping per-input compute manageable.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base mixture-of-experts model gets fine-tuned on task data adjusting router and expert weights with the router learning to send inputs to the most relevant experts achieving specialized efficient task performance.

![A base mixture-of-experts model fine-tuned on task data router learning to send inputs to relevant experts specialized efficient task performance achieved](../images/mixture-of-experts-fine-tuning/1785875148211-663798740.png)

*This end-to-end view is exactly how mixture-of-experts fine-tuning adapts this specialized architecture for a specific task.*

### 5.2 Component interaction

- The next lesson covers retrieval-augmented fine-tuning training a model to use retrieved context effectively.
- This connects directly to LoRA and target modules covered in an earlier module since parameter-efficient methods can also be applied to mixture-of-experts models.
- It also connects to distributed training techniques covered in an earlier module since mixture-of-experts models often require specialized parallelism strategies.

### 5.3 Scalability considerations

Total parameters decide memory and active parameters decide speed. Every expert must be loaded even if a token uses only two of them. So fine-tuning Mixtral 8x7B needs memory for about 47 billion parameters. Large MoE runs use expert parallelism where different GPUs hold different experts and tokens are sent between GPUs. Unbalanced routing then also means unbalanced GPU load.

### 5.4 Where it fits in production

In production most teams fine-tune MoE models with LoRA or QLoRA on the attention layers and often the experts too. They keep the router frozen or train it with the load balancing loss switched on. Serving engines such as vLLM and SGLang support MoE models directly.

---

## 6. Examples

### 6.1 Beginner example

Train a single MoE layer with four experts in PyTorch and watch the router collapse onto one expert without a load balancing loss. Then add the loss and watch the token share even out. Section 7 does exactly this.

### 6.2 Intermediate example

Fine-tune a small open MoE model such as Qwen3-30B-A3B with LoRA on your instruction data. Keep the router frozen. Turn on output_router_logits so the auxiliary loss is part of the training loss and log the expert token share per layer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepSeek-V3 showed another way to keep balance. Instead of a large auxiliary loss it adds a bias to each expert's router score and nudges the bias up or down based on recent load. When fine-tuning such a model keep its balancing method as the model card describes rather than adding your own.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program builds an MoE layer with four experts and top-2 routing in plain PyTorch. The router starts biased toward expert 0. It is fine-tuned twice on the same small task: once without the load balancing loss and once with it.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

class MoELayer(nn.Module):
    def __init__(self, dim, num_experts=4, top_k=2):
        super().__init__()
        self.num_experts, self.top_k = num_experts, top_k
        self.router = nn.Linear(dim, num_experts, bias=False)
        self.experts = nn.ModuleList(
            nn.Sequential(nn.Linear(dim, 4 * dim), nn.GELU(), nn.Linear(4 * dim, dim))
            for _ in range(num_experts)
        )

    def forward(self, x):
        probs = F.softmax(self.router(x), dim=-1)
        weights, chosen = probs.topk(self.top_k, dim=-1)
        weights = weights / weights.sum(dim=-1, keepdim=True)
        out = torch.zeros_like(x)
        for e, expert in enumerate(self.experts):
            token_idx, slot = (chosen == e).nonzero(as_tuple=True)
            if len(token_idx):
                out[token_idx] += weights[token_idx, slot, None] * expert(x[token_idx])
        share = F.one_hot(chosen[:, 0], self.num_experts).float().mean(dim=0)
        aux_loss = self.num_experts * (share * probs.mean(dim=0)).sum()
        return out, aux_loss, share

def fmt(share):
    return "[" + " ".join(f"{s:.2f}" for s in share.tolist()) + "]"

def fine_tune(aux_coef, show_start=False):
    torch.manual_seed(0)
    layer = MoELayer(dim=16)
    with torch.no_grad():
        layer.router.weight[0] += 1.0
    head = nn.Linear(16, 1)
    x = torch.randn(512, 16) + 0.5
    params = list(layer.parameters()) + list(head.parameters())
    optimizer = torch.optim.AdamW(params, lr=3e-3)
    y = (x[:, :4].sum(dim=1, keepdim=True) > 0).float()
    if show_start:
        print(f"start                                            top-1 share per expert {fmt(layer(x)[2])}")
    for _ in range(200):
        hidden, aux_loss, share = layer(x)
        task_loss = F.binary_cross_entropy_with_logits(head(hidden), y)
        loss = task_loss + aux_coef * aux_loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
    _, aux_loss, share = layer(x)
    print(f"aux coef {aux_coef:<4}  task loss {task_loss.item():.3f}  aux loss {aux_loss.item():.2f}  top-1 share per expert {fmt(share)}")

fine_tune(aux_coef=0.0, show_start=True)
fine_tune(aux_coef=0.1)

```

```text
start                                            top-1 share per expert [0.95 0.00 0.02 0.02]
aux coef 0.0   task loss 0.001  aux loss 3.29  top-1 share per expert [0.92 0.02 0.03 0.04]
aux coef 0.1   task loss 0.000  aux loss 1.09  top-1 share per expert [0.30 0.29 0.10 0.31]
```

### 7.2 Code explanation

- MoELayer scores the 4 experts for every token and keeps the top 2. Their outputs are weighted by the renormalised router probabilities.
- Each expert only runs on the tokens routed to it. This is the sparse activation that saves compute.
- aux_loss is the Switch Transformer load balancing loss: number of experts times the sum over experts of token share times mean router probability. It equals 1 when routing is perfectly even.
- Without the auxiliary loss the task is solved but expert 0 still gets 92 percent of tokens. The other experts are barely trained.
- With an auxiliary coefficient of 0.1 the share spreads to about 0.30 0.29 0.10 and 0.31 and the auxiliary loss falls close to 1 while the task loss stays near zero.

### 7.3 Fine-tuning a Hugging Face MoE model with LoRA

The second program builds a tiny Mixtral model from a config so it runs offline. In Transformers 5 the experts of each layer are stored as fused tensors (experts.gate_up_proj and experts.down_proj) and not as separate Linear layers. So LoRA reaches the attention layers through target_modules and the experts through target_parameters in PEFT. The router (mlp.gate) is not targeted so it stays frozen. output_router_logits=True makes the model add the auxiliary loss times router_aux_loss_coef to the language modeling loss.

```python
import torch
from peft import LoraConfig, get_peft_model
from transformers import MixtralConfig, MixtralForCausalLM

torch.manual_seed(0)
config = MixtralConfig(
    vocab_size=1000, hidden_size=64, intermediate_size=128,
    num_hidden_layers=2, num_attention_heads=4, num_key_value_heads=2,
    num_local_experts=8, num_experts_per_tok=2,
    output_router_logits=True, router_aux_loss_coef=0.01,
)
model = MixtralForCausalLM(config)

lora = LoraConfig(
    r=8, lora_alpha=16,
    target_modules=["q_proj", "k_proj", "v_proj", "o_proj"],
    target_parameters=["mlp.experts.gate_up_proj", "mlp.experts.down_proj"],
)
model = get_peft_model(model, lora)
model.print_trainable_parameters()

router_trainable = any(p.requires_grad for n, p in model.named_parameters() if n.endswith("mlp.gate.weight"))
print("router trainable:", router_trainable)

input_ids = torch.randint(0, 1000, (2, 16))
out = model(input_ids=input_ids, labels=input_ids)
print(f"total loss {out.loss.item():.4f} includes aux loss {out.aux_loss.item():.4f} x {config.router_aux_loss_coef}")

```

```text
trainable params: 72,704 || all params: 619,840 || trainable%: 11.7295
router trainable: False
total loss 6.9148 includes aux loss 2.0385 x 0.01
```

### 7.4 Best coding practices

- Start with the router frozen and LoRA on attention and experts. Unfreeze the router only if quality needs it and keep the auxiliary loss on when you do.
- Log the token share per expert per layer. A share far above 1 divided by the number of experts is a warning sign.
- MoE models overfit small datasets faster than dense models. Google's ST-MoE work found that sparse models fine-tune better with a smaller batch and a higher learning rate. The Switch Transformer paper used higher dropout inside the experts during fine-tuning. Watch the validation loss closely.
- Budget memory for total parameters and not active parameters. Use QLoRA or several GPUs for large MoE models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for Mixtral and Qwen3 MoE and DeepSeek and gpt-oss model classes with output_router_logits and router_aux_loss_coef.
- PEFT for LoRA on attention modules and on fused expert parameters through target_parameters.
- DeepSpeed MoE and Megatron-LM and NVIDIA NeMo for expert parallel training of large MoE models. Unsloth and LLaMA-Factory for single node LoRA fine-tuning.

### 8.2 Frameworks

Megatron-LM and DeepSpeed support expert parallelism where experts are split across GPUs. For one node jobs the Hugging Face Trainer with PEFT is usually enough.

### 8.3 Tools

Weights and Biases or TensorBoard plots of per expert token share per layer make routing collapse easy to spot. Serving engines such as vLLM and SGLang run the fine-tuned MoE model efficiently.

### 8.4 When to use each

Choose an MoE base model when you want the quality of a large model at the speed of a small one and you have the memory to hold all experts. Choose a dense model when memory is tight or the task is narrow.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Mixture-of-experts models achieve huge total capacity with manageable per-input compute cost.
- Different experts can naturally specialize in different types of inputs during fine-tuning.

### 9.2 Drawbacks

- Imbalanced routing can leave some experts underutilized and undertrained.
- Mixture-of-experts models introduce additional distributed training and serving complexity.

### 9.3 Trade-offs

Mixture-of-experts fine-tuning trades some added complexity for the ability to scale total model capacity efficiently.

### 9.4 Common mistakes

- Not monitoring expert utilization missing imbalanced routing that limits some experts from learning effectively.
- Applying standard dense-model fine-tuning techniques without accounting for the router's specialized behavior.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is LoRA with the router frozen and the auxiliary load balancing loss kept on during any router training.

### 10.2 Optimization techniques

Use the model's own Transformers class so routing and the auxiliary loss match pretraining. Do not reimplement the router for production training.

### 10.3 Performance recommendations

Compare the fine-tuned model with the base model on the target task and on a general benchmark. MoE fine-tuning can overfit and lose general skill faster than a dense model.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced GShard and the Switch Transformer with its load balancing loss and later ST-MoE with the router z-loss and detailed advice on fine-tuning sparse models.

### 11.2 OpenAI

OpenAI's open weight gpt-oss models are MoE models. gpt-oss-120b has about 117 billion total parameters with about 5.1 billion active per token.

### 11.3 Meta

Meta's Llama 4 Scout and Maverick are MoE models with 17 billion active parameters per token.

### 11.4 Mistral AI

Mistral's Mixtral 8x7B was one of the first strong open MoE models and its paper reported how experts were chosen across domains.

### 11.5 DeepSeek

DeepSeek-V3 uses many small routed experts plus shared experts and an auxiliary loss free balancing method based on per expert bias.

### 11.6 Microsoft

Microsoft released Phi-3.5-MoE and built DeepSpeed-MoE for training and serving MoE models.

### 11.7 Production architecture

A typical production pipeline fine-tunes an MoE model with LoRA and logs expert load per layer. It then serves the merged model on vLLM or SGLang with expert parallelism when the model spans several GPUs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a routing monitor for MoE fine-tuning.

### 12.2 Step-by-step implementation

1. Start from the MoELayer in section 7 and add a function that logs token share per expert every 20 steps.
2. Run training with auxiliary coefficients 0 and 0.01 and 0.1 and plot the share over time.
3. Add a warning when any expert's share goes above twice the even share.
4. Apply the same logging to the tiny Mixtral model using the router logits it returns.

### 12.3 Production-ready approach

A production-ready approach uses an established library's mixture-of-experts support monitors expert utilization and validates meaningful expert specialization.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is routing collapse where a few experts get most tokens and the rest stop learning. Another is setting output_router_logits to false during training so the auxiliary loss is silently dropped. A third is LoRA target_modules that match no expert layers because the experts are fused tensors in newer Transformers versions.

### 13.2 Debugging techniques

When mixture-of-experts fine-tuning underperforms check expert utilization statistics for signs of severe routing imbalance.

### 13.3 Monitoring

Monitor expert utilization distribution throughout fine-tuning to catch imbalanced routing early.

### 13.4 Logging

Log routing statistics and expert utilization for every mixture-of-experts fine-tuning run.

### 13.5 Security

Treat mixture-of-experts model checkpoints with the same care as any other trained model artifact.

### 13.6 Cost optimization

Mixture-of-experts architectures can reduce per-input compute cost significantly compared to a dense model with equivalent total capacity.

---

## 14. Summary

### 14.1 Key takeaways

- Mixture-of-experts fine-tuning adapts a model built from specialized expert sub-networks and a learned router.
- Only relevant experts activate for each input keeping per-input compute efficient at huge total scale.
- Monitoring expert utilization is essential to catch imbalanced routing during fine-tuning.

### 14.2 Important points to remember

- Use a training framework's specific mixture-of-experts support.
- Monitor expert utilization for balanced effective specialization.
- The next lesson covers retrieval-augmented fine-tuning training a model to use retrieved context effectively.

### 14.3 Quick revision

Mixture-of-experts fine-tuning adapts a model built from specialized expert sub-networks and a learned router keeping per-input compute efficient at huge total scale. The next lesson covers retrieval-augmented fine-tuning training a model to use retrieved context effectively.

