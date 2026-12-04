# Residual Connections

*AI Engineer › Deep Learning Fundamentals › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/residual-connections

The previous lesson covered embeddings which turn token IDs into vectors. Those vectors then pass through many stacked encoder or decoder layers. This lesson covers residual connections: the simple addition that makes such deep stacks trainable.

![A sublayer's input added back to its output easing gradient flow in deep networks](../images/residual-connections/1785843848169-63074561.png)

*This is exactly what residual connections do: they add a sublayer's input back to its output making deep networks easier to train.*

---

## 1. Introduction

### 1.1 What is it?

A residual connection adds the input of a sublayer to its output. Instead of computing y = F(x) the layer computes y = x + F(x). In a transformer F is either the attention sublayer or the feed forward sublayer. The sublayer only has to learn a change to x not a full replacement for it.

### 1.2 Why does it exist?

Deep networks without shortcuts are hard to train. Gradients are multiplied by the derivative of every layer on the way back and often shrink to almost zero by the time they reach the bottom layers. With y = x + F(x) the derivative is I + dF/dx. The identity term I gives gradients a direct path back to every layer so a 96 layer GPT-3 stack trains as well as a 6 layer one.

### 1.3 Why should you learn it?

Every transformer wraps each sublayer with a residual connection. Many modern design choices such as pre-norm layers and the idea of a residual stream that each layer reads from and writes to only make sense once you understand this addition.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a group of editors improving a report one after another. If each editor had to retype the whole report from memory the original text would get garbled after a few editors. Instead each editor gets the report and writes only corrections in the margin which are then merged in. A residual connection works the same way. The original vector passes through untouched and each sublayer only adds its correction.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a 24 layer transformer for Hindi to English translation sees the loss stuck at a high value. The gradients reaching the lower layers are tiny so those layers barely learn. Adding residual connections around every sublayer is the standard fix. ResNet covered in the CNN Architectures module solved the same problem for very deep image networks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Transformers get their power from depth. BERT-base has 12 layers and GPT-3 has 96. Without residual connections stacks this deep do not train reliably. The addition costs almost nothing and makes depth usable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Residual connection | Adding the input of a sublayer to its output: y = x + F(x) |
| Sublayer | One component of a transformer layer such as multi-head attention or the feed forward network |
| Shortcut path | The identity route around a sublayer that carries x unchanged |
| Residual stream | The running vector for each token that every sublayer reads from and adds its output to |
| Post-norm | LayerNorm(x + F(x)). The layout of the original 2017 transformer |
| Pre-norm | x + F(LayerNorm(x)). The layout used by GPT-2 and most modern LLMs |

### 3.2 Fundamental principles

ResNet covered in the CNN Architectures module adds the input of a block to its output. Transformers use the same idea around every attention sublayer and every feed forward sublayer. The addition needs both tensors to have the same shape which is why every sublayer in a transformer returns vectors of size d_model.

![ResNet adding a block's input to its output transformers using this exact same idea and applying it around every attention and feed forward sub-layer](../images/residual-connections/1785772356303-8432942.png)

*This direct reuse of the ResNet idea shows how important architectural innovations tend to transfer across very different types of neural networks.*

### 3.3 Important components

- The sublayer input x which is kept and added back after the sublayer.
- The sublayer F: attention covered in the previous module or the feed forward network covered in the next lesson.
- Layer normalization covered in the Normalization Techniques module placed either after the addition (post-norm) or before the sublayer (pre-norm).
- Dropout applied to F(x) before the addition during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the input x to a sublayer such as self-attention.
> - In a pre-norm model normalise it first: h = LayerNorm(x).
> - Compute the sublayer output F(h) and apply dropout during training.
> - Add it back: x = x + F(h). In a post-norm model apply LayerNorm after this addition instead.
> - Repeat for the feed forward sublayer and then for every layer in the stack.

### 4.2 Internal processing

The two layouts look like this:

```python
post_norm = LayerNorm(x + Sublayer(x))
pre_norm = x + Sublayer(LayerNorm(x))
```

In pre-norm the shortcut path is never touched by normalization so there is a clean identity route from the first layer to the last. This trains more stably for deep models and usually needs less learning rate warmup. That is why GPT-2 and Llama and most current LLMs use pre-norm and add one final LayerNorm or RMSNorm after the last layer. Post-norm can reach slightly better results in some settings but is more sensitive to learning rate and warmup.

### 4.3 Data flow

Each token vector flows along the residual stream from the embeddings to the output. Every attention and feed forward sublayer reads a normalised copy of the stream and adds its result back in. After L layers the output is the input embedding plus the sum of all 2L sublayer contributions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Without a shortcut deep stacks are hard to train. The residual connection gives gradients a direct path backward which makes very deep transformers practical.

![Deep stacks of layers being hard to train without a shortcut the residual connection giving gradients a direct path backward and this making very deep transformers practical to train](../images/residual-connections/1785772357700-650388296.png)

*This trainability benefit at very little added complexity is exactly why residual connections appear throughout every layer of the transformer.*

### 5.2 Component interaction

- Residual connections reuse the core idea of ResNet covered in the CNN Architectures module.
- They wrap both attention sublayers covered in the previous module and feed forward sublayers covered in the next lesson.
- They work together with layer normalization covered in the Normalization Techniques module.

### 5.3 Scalability considerations

The addition costs one element-wise operation per sublayer so it adds no real compute. Its value grows with depth. In very deep stacks the residual stream can grow in size layer after layer so some models scale down the initial weights of each sublayer output by a factor that depends on the number of layers. GPT-2 does this.

### 5.4 Where it fits in production

Residual connections are built into every transformer layer in PyTorch and Hugging Face. Engineers rarely write them by hand except when building custom blocks. When you do the order of normalization and addition must match the pretrained checkpoint.

---

## 6. Examples

### 6.1 Beginner example

Build a 40 layer stack of small tanh layers and measure the gradient that reaches the first layer with and without residual connections.

```python
import torch
import torch.nn as nn

def first_layer_grad(use_residual, depth=40, dim=32):
    torch.manual_seed(0)
    layers = nn.ModuleList(nn.Sequential(nn.Linear(dim, dim), nn.Tanh()) for _ in range(depth))
    x = torch.randn(64, dim)
    h = x
    for layer in layers:
        h = h + layer(h) if use_residual else layer(h)
    h.pow(2).mean().backward()
    return layers[0][0].weight.grad.norm().item()

print(f"40 layers without residual: first layer grad norm = {first_layer_grad(False):.2e}")
print(f"40 layers with residual:    first layer grad norm = {first_layer_grad(True):.2e}")
```

Output:

```text
40 layers without residual: first layer grad norm = 5.96e-12
40 layers with residual:    first layer grad norm = 1.16e+01
```

Without the shortcut the gradient at the bottom is about 10 to the power minus 12. That layer effectively cannot learn. With the shortcut it is a healthy size.

### 6.2 Intermediate example

Train a 24 block pre-norm style stack on a small regression task with and without the residual addition. Everything else including the seed is the same.

```python
import torch
import torch.nn as nn

class Block(nn.Module):
    def __init__(self, dim, residual):
        super().__init__()
        self.residual = residual
        self.norm = nn.LayerNorm(dim)
        self.ff = nn.Sequential(nn.Linear(dim, 4 * dim), nn.GELU(), nn.Linear(4 * dim, dim))

    def forward(self, x):
        out = self.ff(self.norm(x))
        return x + out if self.residual else out

def train(residual, depth=24, dim=32, steps=300):
    torch.manual_seed(0)
    model = nn.Sequential(*[Block(dim, residual) for _ in range(depth)], nn.Linear(dim, 1))
    opt = torch.optim.Adam(model.parameters(), lr=1e-3)
    x = torch.randn(512, dim)
    y = torch.sin(x[:, :1] * 3) + x[:, 1:2] ** 2
    for _ in range(steps):
        loss = nn.functional.mse_loss(model(x), y)
        opt.zero_grad()
        loss.backward()
        opt.step()
    return loss.item()

print(f"24 blocks without residual: final loss = {train(False):.4f}")
print(f"24 blocks with residual:    final loss = {train(True):.4f}")
```

Output:

```text
24 blocks without residual: final loss = 2.3956
24 blocks with residual:    final loss = 0.0001
```

The version without residuals barely moves from its starting loss. The version with residuals fits the data in the same number of steps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GPT-3 175B has 96 transformer layers and Llama 3 70B has 80. Each layer has two residual connections. These models use the pre-norm layout so the residual stream runs unchanged from the embeddings to the final normalization.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete pre-norm transformer block with both residual connections written out. The second check shows the key property: if both sublayers output zero the block passes its input through unchanged.

```python
import torch
import torch.nn as nn

class PreNormBlock(nn.Module):
    def __init__(self, dim, heads):
        super().__init__()
        self.norm1 = nn.LayerNorm(dim)
        self.attn = nn.MultiheadAttention(dim, heads, batch_first=True)
        self.norm2 = nn.LayerNorm(dim)
        self.ff = nn.Sequential(nn.Linear(dim, 4 * dim), nn.GELU(), nn.Linear(4 * dim, dim))

    def forward(self, x):
        h = self.norm1(x)
        x = x + self.attn(h, h, h, need_weights=False)[0]
        x = x + self.ff(self.norm2(x))
        return x

torch.manual_seed(0)
block = PreNormBlock(dim=16, heads=4)
x = torch.randn(1, 5, 16)
print("Output shape:", block(x).shape)

nn.init.zeros_(block.attn.out_proj.weight)
nn.init.zeros_(block.attn.out_proj.bias)
nn.init.zeros_(block.ff[2].weight)
nn.init.zeros_(block.ff[2].bias)
print("Block is the identity when sublayers output zero:", torch.equal(block(x), x))
```

Output:

```text
Output shape: torch.Size([1, 5, 16])
Block is the identity when sublayers output zero: True
```

### 7.2 Code explanation

- x = x + self.attn(...) and x = x + self.ff(...) are the two residual connections of one transformer layer.
- LayerNorm is applied to the copy that enters each sublayer. The stream itself is never normalised inside the block which is the pre-norm layout.
- Zeroing the last projection of both sublayers makes the block an exact identity. A new block can therefore start close to doing nothing and learn small corrections.
- PyTorch nn.TransformerEncoderLayer gives the same layout with norm_first=True and the post-norm layout by default.

### 7.3 Best coding practices

- Keep every sublayer output the same size as its input so the addition works.
- Prefer pre-norm for deep custom stacks and add a final LayerNorm after the last block.
- Apply dropout to the sublayer output before adding it not to the residual stream itself.
- When loading a pretrained model keep its exact normalization order.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch implementing residual connections inside nn.TransformerEncoderLayer and nn.TransformerDecoderLayer with the norm_first flag choosing pre-norm or post-norm.
- Hugging Face Transformers writing the residual additions explicitly in each model file such as modeling_llama.py so they are easy to read.

### 8.2 Frameworks

Every transformer implementation in PyTorch and JAX includes residual connections. Reading the forward method of a Hugging Face model file is a quick way to see the exact layout a model uses.

### 8.3 Tools

Logging the gradient norm of each layer with TensorBoard or Weights and Biases shows whether gradients reach the lower layers. torch.nn.utils.clip_grad_norm_ also returns the total norm which is useful to track.

### 8.4 When to use each

Residual connections are always used in transformer layers. The real choice is pre-norm or post-norm. Choose pre-norm for deep models trained from scratch and follow the checkpoint when fine-tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gradients reach every layer through the identity path so very deep stacks train.
- Each sublayer only learns a correction which is easier than learning a full mapping.
- Costs one addition per sublayer.

### 9.2 Drawbacks

- The input and output of every sublayer must have the same shape.
- The residual stream can grow in size across many layers which needs careful initialization or normalization.
- In pre-norm models later layers can contribute less because their output is small compared with the large stream.

### 9.3 Trade-offs

Pre-norm trains more easily and needs less warmup while post-norm can generalise slightly better when it trains well. Both rely on the same residual addition and cost the same compute.

### 9.4 Common mistakes

- A sublayer that changes the vector size so x + F(x) fails with a shape error.
- Normalising the residual stream inside every block in a pre-norm model which removes the clean shortcut.
- Forgetting the final LayerNorm after the last pre-norm block.
- Applying dropout to the whole stream instead of only to the sublayer output.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is pre-norm residual blocks for large language models with a final normalization layer. Many use RMSNorm in place of LayerNorm.

### 10.2 Optimization techniques

Scale the initial weights of each sublayer output projection by a factor based on depth as GPT-2 does so the stream does not blow up at the start of training.

### 10.3 Performance recommendations

Use the framework transformer layers or the Hugging Face model classes which implement the residual paths correctly and efficiently.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 transformer paper from Google researchers wrapped every sublayer in a residual connection followed by layer normalization. This is the post-norm layout.

### 11.2 OpenAI

OpenAI GPT-2 moved layer normalization to the input of each sublayer and added a final layer norm. It also scaled residual layer weights at initialization by 1 over the square root of the number of residual layers.

### 11.3 Meta

Meta Llama models use pre-norm residual blocks with RMSNorm applied before attention and before the feed forward network.

### 11.4 Microsoft Research Asia

Microsoft Research Asia led the ResNet paper in 2015 which introduced residual connections for 152 layer image networks. Transformers borrowed the idea directly.

### 11.5 Amazon

Amazon Bedrock serves foundation models built from transformer layers that all rely on residual connections. The same is true of Amazon SageMaker JumpStart models.

### 11.6 Microsoft

Microsoft Research published DeepNet in 2022 with a scaled residual called DeepNorm that trained post-norm transformers with 1000 layers.

### 11.7 Production architecture

In every production transformer each token vector travels along the residual stream and every sublayer adds its contribution to it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train deep stacks of transformer blocks with no residuals and with post-norm residuals and with pre-norm residuals and compare how well each trains.

### 12.2 Step-by-step implementation

- Build a block class with attention and feed forward sublayers and a flag for the three layouts.
- Stack 12 and then 24 blocks for a small sequence task such as reversing digits.
- Train each variant with the same seed and learning rate and record the loss curves.
- Log the gradient norm of the first block during training.
- Repeat with a higher learning rate and note which layouts stay stable.

### 12.3 Production-ready approach

A production-ready approach uses a pre-norm stack from a well tested library or the exact layout of the pretrained checkpoint being fine-tuned.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a sublayer that returns the wrong size so the residual addition fails. A quieter bug is applying LayerNorm to the stream itself in a pre-norm block which trains but loses the stability benefit.

### 13.2 Debugging techniques

If a deep model does not train print the gradient norm of each layer after one backward pass. Near zero values at the bottom point to a missing shortcut. Exploding values point to residual scaling or learning rate problems.

### 13.3 Monitoring

Monitor loss spikes and the global gradient norm during training. Sudden spikes in deep models are often linked to the residual stream growing too large.

### 13.4 Logging

Log the number of layers and whether the model is pre-norm or post-norm with every training run.

### 13.5 Security

Residual connections have no direct security impact. They are an internal detail of the model.

### 13.6 Cost optimization

Residual connections cost almost nothing yet allow a deeper model to reach a lower loss so they are one of the cheapest wins in model design.

---

## 14. Summary

### 14.1 Key takeaways

- A residual connection computes x + F(x) around every attention and feed forward sublayer.
- The identity path lets gradients reach the lowest layers.
- Pre-norm keeps the residual stream untouched and is the modern default.

### 14.2 Important points to remember

- Sublayer input and output must have the same shape.
- Post-norm is the original layout and pre-norm is used by GPT-2 and Llama.
- The next lesson covers the feed forward network the second sublayer inside every transformer layer.

### 14.3 Quick revision

Residual connections add the input of each sublayer to its output. This reuses the ResNet idea and makes deep transformer stacks trainable. The next lesson covers the feed forward network which is the second sublayer that every residual connection wraps.

