# Low Rank Decomposition

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/low-rank-decomposition

The previous module covered PEFT methods such as adapters, soft prompts and IA3. This lesson starts the LoRA and QLoRA module with the one piece of linear algebra that LoRA is built on: low rank decomposition. If you understand why a big matrix can often be written as the product of two thin matrices, the rest of LoRA (rank, alpha, target modules, merging) follows naturally.

![A large weight matrix decomposed into two small matrices whose product approximates the original](../images/low-rank-decomposition/1785862640093-448302598.png)

*This is exactly what low rank decomposition does: it splits a large matrix into two much smaller matrices whose product approximates the original using far fewer numbers.*

---

## 1. Introduction

### 1.1 What is it?

Low rank decomposition writes a large matrix as the product of two much thinner matrices. A d x k matrix W can be approximated as B x A, where B is d x r, A is r x k and r is much smaller than d and k. Instead of d x k numbers you store r x (d + k) numbers. For a 4096 x 4096 matrix with r = 8 that is 65,536 numbers instead of about 16.8 million, which is 0.39%.

### 1.2 Why does it exist?

Many matrices that look huge carry much less independent information than their size suggests. The rank of a matrix is the number of independent directions (rows or columns) it really has. Research on intrinsic dimension (Aghajanyan et al. 2020) showed that fine-tuning a pretrained model can succeed in a very small subspace. LoRA (Hu et al. 2021) built on this and assumed that the change in weights during fine-tuning, ΔW, has a low intrinsic rank, so it can be learned as B x A with a small r.

### 1.3 Why should you learn it?

Every LoRA setting you will choose later in this module is a decision about this decomposition: r is its inner size, alpha scales it, target modules decide which matrices get one, and merging multiplies B by A and adds it back to W. Knowing the math lets you reason about memory, quality and bugs instead of copying settings.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a spreadsheet of monthly sales for 1,000 shops across 1,000 products. It has a million cells. If sales are mostly driven by two things, how big the shop is and how popular the product is, you can rebuild almost the whole sheet from one column of shop sizes and one row of product popularity, about 2,000 numbers. That is a rank 1 or rank 2 approximation. Low rank decomposition finds those few hidden factors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to adapt a 7B model, which has hundreds of weight matrices of size 4096 x 4096 or larger. Learning a full update for each matrix means training billions of numbers. Learning a low rank update B x A for each matrix means training a few million numbers that fit easily on one GPU, with adapter files of a few tens of MB.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adapters and IA3 in the previous module add new modules or scaling vectors. LoRA instead learns a low rank change to existing weight matrices. Because that change is just a matrix, it can be added into W after training, so LoRA has no extra inference cost. That property comes straight from the decomposition.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rank | The number of linearly independent rows or columns of a matrix |
| Low rank matrix | A matrix whose rank is much smaller than its number of rows and columns |
| ΔW | The weight update learned during fine-tuning, added to the frozen weight W |
| Matrix A | The r x k down projection in LoRA, initialised with small random values |
| Matrix B | The d x r up projection in LoRA, initialised to zero |
| Rank r | The shared inner dimension of B and A; it sets both the parameter count and the maximum rank of B x A |
| SVD | Singular value decomposition; truncating it gives the best possible rank r approximation of a matrix |

### 3.2 Fundamental principles

A full matrix stores every value independently. A low rank pair stores two thin matrices whose product has rank at most r. The Eckart-Young theorem says the best rank r approximation of a matrix (in the usual Frobenius norm) comes from keeping its top r singular values in an SVD. LoRA does not compute an SVD; it learns B and A directly by gradient descent, but the SVD view tells you how much a given r can capture. Note the naming: the LoRA paper writes ΔW = B A with B (d x r) and A (r x k). Some lessons and libraries say A times B; what matters is the inner size r.

![A full matrix with millions of independent values compared with a low rank pair of two small matrices multiplied together](../images/low-rank-decomposition/1785862642034-751043906.png)

*This comparison is exactly why low rank decomposition saves so many parameters replacing a huge matrix with two much smaller ones.*

### 3.3 Important components

- Matrix A (r x k): projects the input down to r dimensions. LoRA initialises it with small random values.
- Matrix B (d x r): projects back up to d dimensions. LoRA initialises it to zero, so B x A = 0 and the model starts exactly as the pretrained one.
- Rank r: the inner dimension. Parameters per matrix are r x (d + k), and B x A can never have rank above r.
- Frozen weight W: the pretrained matrix, unchanged. The layer computes W x + B (A x).

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a frozen pretrained weight W of shape d x k.
> - Create A (r x k) with small random values and B (d x r) filled with zeros.
> - In the forward pass compute W x + B (A x). At step 0 this equals W x.
> - Backpropagate and update only A and B.
> - After training, B x A is a rank r update. Add it to W to merge, or keep it separate as an adapter.

### 4.2 Internal processing

The update is never stored as a full d x k matrix during training. The input x is first multiplied by A, giving an r sized vector, then by B, giving a d sized vector that is added to W x. This costs about r x (d + k) multiplications per token instead of d x k, and only A and B need gradients and optimizer state.

![An original weight update split into matrix A and matrix B rank r controlling their size A times B approximating the update](../images/low-rank-decomposition/1785862643731-796752271.png)

*This flow is exactly the core mathematical trick behind low rank decomposition and behind LoRA itself.*

### 4.3 Data flow

Choosing r is a trade-off. A small r means fewer parameters and less risk of overfitting but can miss parts of the update the task needs. A larger r captures more but costs more memory and storage. The next lesson covers how to pick r in practice; values from 8 to 64 are common.

![Choosing rank r as a trade-off between a small r with fewer parameters and a large r with more capacity](../images/low-rank-decomposition/1785862645327-260593091.png)

*This is exactly the trade-off covered in more depth in the next lesson that focuses specifically on choosing rank r.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The frozen pretrained weight matrix W sits on one path. Beside it, the input goes through A and then B. The two results are added, so the layer behaves as if its weight were W + B A.

![A frozen pretrained weight matrix with a low rank update added alongside it matrix A times matrix B combined weight used in forward pass](../images/low-rank-decomposition/1785862647050-621454845.png)

*This end-to-end view is exactly how low rank decomposition becomes the mechanism behind LoRA covered throughout the rest of this module.*

### 5.2 Component interaction

- The next lesson covers rank r: how to choose the inner size of A and B.
- Alpha, after that, scales B A so that changing r does not force you to retune the learning rate.
- Adapter Tuning in the previous module also uses a bottleneck (down then up projection), but it adds a nonlinear layer in the data path. LoRA's bottleneck is linear and sits beside W, which is why it can be merged.
- QLoRA, later in this module, keeps W in 4 bit and trains the same B and A on top of it.

### 5.3 Scalability considerations

Parameters grow with r x (d + k), so they scale with the matrix's side length, not its area. Doubling the hidden size of a model quadruples each full matrix but only doubles each LoRA pair. This is why LoRA stays cheap even on models with tens of billions of parameters.

### 5.4 Where it fits in production

Low rank decomposition is what makes LoRA adapters small enough to store per task and swap per request, and what lets them be merged into the base weights for zero overhead serving. The same idea is also used in model compression, where trained weight matrices are factorised to shrink a model.

---

## 6. Examples

### 6.1 Beginner example

This NumPy example builds a 512 x 512 matrix that is really rank 8 plus a little noise, then approximates it with truncated SVD at different ranks.

```python
import numpy as np

rng = np.random.default_rng(0)
d, k, true_rank = 512, 512, 8
delta_w = rng.normal(size=(d, true_rank)) @ rng.normal(size=(true_rank, k))
delta_w += 0.01 * rng.normal(size=(d, k))

U, S, Vt = np.linalg.svd(delta_w, full_matrices=False)
print("top 10 singular values:", [round(float(s), 1) for s in S[:10]])

for r in [1, 4, 8, 16, 64]:
    B = U[:, :r] * S[:r]
    A = Vt[:r, :]
    approx = B @ A
    error = np.linalg.norm(delta_w - approx) / np.linalg.norm(delta_w)
    params = r * (d + k)
    print(f"r={r:2d}  params={params:6,} ({100 * params / (d * k):5.2f}% of {d * k:,})  relative error={error:.4f}")

# Output:
# top 10 singular values: [586.4, 562.5, 544.8, 539.9, 519.2, 471.9, 447.4, 419.8, 0.4, 0.4]
# r= 1  params= 1,024 ( 0.39% of 262,144)  relative error=0.9152
# r= 4  params= 4,096 ( 1.56% of 262,144)  relative error=0.6405
# r= 8  params= 8,192 ( 3.12% of 262,144)  relative error=0.0035
# r=16  params=16,384 ( 6.25% of 262,144)  relative error=0.0034
# r=64  params=65,536 (25.00% of 262,144)  relative error=0.0028

```

Only 8 singular values are large; the rest are about 0.4, the noise. Rank 1 and 4 miss most of the matrix. Rank 8 captures it almost perfectly with 3% of the numbers, and going higher only fits noise. Real fine-tuning updates are not this clean, but they show the same pattern of a few large directions.

### 6.2 Intermediate example

Now apply the idea to a layer the size of one attention projection in a 7B model. This is the core of LoRA in a few lines of PyTorch.

```python
import torch
import torch.nn as nn


class LoRALinear(nn.Module):
    def __init__(self, base: nn.Linear, r: int):
        super().__init__()
        self.base = base
        self.base.weight.requires_grad = False
        self.A = nn.Parameter(torch.randn(r, base.in_features) * 0.01)
        self.B = nn.Parameter(torch.zeros(base.out_features, r))

    def forward(self, x):
        return self.base(x) + x @ self.A.T @ self.B.T


torch.manual_seed(0)
base = nn.Linear(4096, 4096, bias=False)
layer = LoRALinear(base, r=8)

full = base.weight.numel()
lora = layer.A.numel() + layer.B.numel()
print(f"full matrix: {full:,} params")
print(f"A and B at r=8: {lora:,} params ({100 * lora / full:.2f}%)")

x = torch.randn(2, 4096)
print("starts equal to base:", torch.allclose(layer(x), base(x)))

with torch.no_grad():
    layer.B.normal_(std=0.01)
    merged = base.weight + layer.B @ layer.A
    print("merged weight gives same output:", torch.allclose(layer(x), x @ merged.T, atol=1e-5))
    print("rank of B @ A:", torch.linalg.matrix_rank(layer.B @ layer.A).item())

# Output:
# full matrix: 16,777,216 params
# A and B at r=8: 65,536 params (0.39%)
# starts equal to base: True
# merged weight gives same output: True
# rank of B @ A: 8

```

At r = 8 the trainable pair is 0.39% of the full matrix. Because B starts at zero, the layer starts identical to the base. After B becomes nonzero, B @ A can be added into the weight with the same output, and its rank is at most 8.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fine-tuning pipeline adds rank 16 pairs to the attention and MLP matrices of an 8B model. The trainable parameters are around 40 million, the adapter file is under 100 MB in bf16, and the run fits on one 24 GB GPU with QLoRA. After evaluation the pipeline merges B A into W and deploys a normal model with no extra layers.

---

## 7. Code Implementation

### 7.1 Complete implementation

The two examples in section 6 are the complete implementation: 6.1 shows how well a rank r product can approximate a matrix, using SVD; 6.2 builds a LoRA style linear layer with A and B, zero initialised B, a frozen base weight and a merge check. Hugging Face PEFT's LoRA layer does the same thing, plus a scaling factor (alpha / r) and dropout, which later lessons cover.

### 7.2 Code explanation

- np.linalg.svd splits the matrix into U, S and Vt. Keeping the first r columns of U times S as B and the first r rows of Vt as A gives the best rank r approximation.
- Relative error is the Frobenius norm of the difference divided by the norm of the original.
- LoRALinear freezes base.weight and adds A (r x in) and B (out x r) as trainable parameters.
- x @ A.T @ B.T computes B (A x) without ever building the full d x k update.
- torch.linalg.matrix_rank confirms that B @ A has rank 8.

### 7.3 Best coding practices

- Never build the full B @ A during training; multiply the input by A first and then by B.
- Initialise B to zero so the model starts from the pretrained behaviour.
- Use PEFT's LoraConfig in real projects instead of a hand written layer, and print trainable parameters to check r and the targets.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: LoraConfig and get_peft_model add B and A pairs to chosen layers.
- PyTorch and NumPy: torch.linalg.svd, torch.linalg.matrix_rank and np.linalg.svd for analysing ranks.
- bitsandbytes: used with PEFT for QLoRA, covered later in this module.

### 8.2 Frameworks

TRL, Unsloth, Axolotl, LLaMA-Factory and torchtune all use LoRA layers built on this decomposition. Serving engines such as vLLM apply B A per request for multi adapter serving.

### 8.3 Tools

Parameter count math is simple enough to do by hand: r x (d + k) per matrix times the number of adapted matrices. Running SVD on a trained B @ A, or on the difference between a fully fine-tuned and a base weight, shows how many directions the update really uses.

### 8.4 When to use each

Use truncated SVD when you have a matrix and want the best low rank approximation, for example to compress a trained weight. Use learned B and A (LoRA) when you want to learn a low rank update by gradient descent during fine-tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trainable parameters drop from d x k to r x (d + k) per matrix, often below 1%.
- The update is a plain matrix, so it can be merged into W with no inference cost.
- Zero initialised B makes training start exactly from the pretrained model.
- Small adapters are cheap to store and swap per task.

### 9.2 Drawbacks

- If the true update needs high rank, for example when teaching a lot of new knowledge, a small r cannot express it.
- r is a new hyperparameter to tune.
- LoRA updates have a different structure from full fine-tuning updates, and research has found LoRA can learn less new knowledge than full fine-tuning on some tasks.

### 9.3 Trade-offs

Low rank decomposition trades representational power for a huge cut in trainable parameters. For style, format and domain adaptation the trade is usually fine. For large knowledge injection a higher r or full fine-tuning may be needed.

### 9.4 Common mistakes

- Mixing up the shapes of A and B and getting a shape error or a transposed update.
- Initialising both A and B randomly, which changes the model's output from the first step.
- Assuming a higher r is always better; past a point it only adds cost and can overfit.
- Building the full B @ A inside the forward pass, which wastes memory.

---

## 10. Best Practices

### 10.1 Industry standards

Use the LoRA paper's initialisation (A random, B zero), start with a moderate rank such as 8 or 16, and use a library implementation.

### 10.2 Optimization techniques

Try a few ranks on a validation set. If quality stalls, adding LoRA to more matrices often helps more than increasing r on a few. Variants such as DoRA and PiSSA change how the decomposition is parameterised or initialised and can improve results.

### 10.3 Performance recommendations

Compare your LoRA results with a full fine-tune on a small model once, so you know how big the gap is. Merge B A into W for production serving unless you need adapter swapping.

---

## 11. Real Company Usage

### 11.1 Model compression

Low rank factorisation of weight matrices was used for model compression long before LoRA, for example to speed up convolutional and fully connected layers by factorising trained weights.

### 11.2 Intrinsic dimension research

Aghajanyan, Zettlemoyer and Gupta (2020) at Facebook AI showed that fine-tuning can work in a very low dimensional subspace (intrinsic dimension), which motivated learning low rank updates.

### 11.3 Meta

Meta's torchtune library ships LoRA and QLoRA recipes for the Llama models, all built on learned low rank updates.

### 11.4 PiSSA

PiSSA (2024) initialises A and B from the top singular vectors of W instead of random and zero, directly using the SVD idea from this lesson to speed up training.

### 11.5 NVIDIA DoRA

DoRA (Liu et al. 2024, NVIDIA) splits a weight into magnitude and direction and applies the low rank update to the direction, often closing part of the gap to full fine-tuning.

### 11.6 Microsoft

LoRA was introduced by Hu et al. at Microsoft in 2021. On GPT-3 175B it cut trainable parameters by about 10,000 times and training memory by about 3 times while matching full fine-tuning on their benchmarks.

### 11.7 Production architecture

A typical system stores the frozen base weights once, stores many small B and A pairs as adapters, and either merges a pair into W for a dedicated deployment or applies it per request in a multi adapter server.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that takes any weight matrix (for example from a downloaded small model) and reports how much of it each rank captures, then train a LoRA style layer to match a target update.

### 12.2 Step-by-step implementation

1. Load a matrix and run torch.linalg.svd on it.
2. Print relative error and parameter count for r = 1, 4, 8, 16, 64.
3. Create a random rank 8 target update and train a LoRALinear layer to reproduce it.
4. Check that the learned B @ A has rank at most r and that merging gives the same output.

### 12.3 Production-ready approach

Use PEFT's LoraConfig for real models, log r and the targeted matrices, and keep an evaluation that compares several ranks before choosing one.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a shape mismatch from swapping A and B, or applying the update to the wrong side of the input. Another is a model that is worse than the base at step 0, which means B was not initialised to zero.

### 13.2 Debugging techniques

Check that the adapted model gives the same output as the base before training. Print shapes of A and B. If accuracy is low, look at the singular values of the learned B @ A: if all r values are large, the update may need a higher rank.

### 13.3 Monitoring

Track validation loss for different ranks and the norm of B @ A per layer during training. A norm that keeps growing fast can signal a learning rate that is too high.

### 13.4 Logging

Log r, the target matrices, the initialisation and the total trainable parameters for every run.

### 13.5 Security

B and A are trained on your data and can encode it. Store and share adapters with the same care as full model weights.

### 13.6 Cost optimization

Lower ranks reduce training memory and storage. Since parameters grow with r x (d + k), halving r halves the adapter size.

---

## 14. Summary

### 14.1 Key takeaways

- A d x k matrix can be approximated by B (d x r) times A (r x k) with r x (d + k) numbers.
- Truncated SVD gives the best rank r approximation; LoRA learns B and A by gradient descent instead.
- LoRA assumes the fine-tuning update ΔW is low rank and initialises B to zero so training starts from the base model.
- Because B A is just a matrix, it can be merged into W with no inference cost.

### 14.2 Important points to remember

- Parameters per matrix: r x (d + k).
- The rank of B A is at most r.
- The next lesson covers rank r: how to choose the inner size of A and B.

### 14.3 Quick revision

Low rank decomposition writes a big matrix as two thin ones, B (d x r) times A (r x k). LoRA learns the fine-tuning update this way, with B starting at zero, and can merge it back into the weights. The next lesson covers how to choose the rank r.

