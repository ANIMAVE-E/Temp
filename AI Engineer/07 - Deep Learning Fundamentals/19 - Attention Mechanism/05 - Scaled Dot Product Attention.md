# Scaled Dot Product Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/scaled-dot-product-attention

The previous lesson covered dot product attention comparing query and key with a simple dot product. Scaled dot product attention adds a small but important fix to keep this comparison numerically stable during training.

![The dot product of query and key scaled down by the square root of dimension stabilizing gradients](../images/scaled-dot-product-attention/1785843788768-94620581.png)

*This is exactly what scaled dot product attention does: it scales the dot product down to keep gradients stable during training.*

---

## 1. Introduction

### 1.1 What is it?

Scaled dot product attention divides the dot product score from the previous lesson by √dk before applying softmax. Here dk is the length of the query and key vectors. The full formula from the 2017 Transformer paper is Attention(Q K V) = softmax(Q KT / √dk) V. For dk = 64 every score is divided by 8.

### 1.2 Why does it exist?

Scaled dot product attention exists because plain dot products grow with the vector length. Large scores push softmax towards a one-hot output where one key gets almost all the weight. In that region the gradients of softmax are close to zero so the query and key weights barely learn.

### 1.3 Why should you learn it?

Scaled dot product attention is the exact mechanism used inside every modern transformer covered in the next module making it essential precise knowledge for understanding these architectures.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adjusting the volume of a speaker before a comparison so that neither voice is too loud or too quiet to compare fairly is similar to how scaling adjusts dot product values before feeding them into softmax keeping the comparison in a useful balanced range.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a transformer notices unstable training with plain dot product attention covered in the previous lesson especially as vector dimensions grow larger. Scaled dot product attention directly fixes this exact instability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this scaling fix training large attention-based models with high-dimensional vectors would be significantly less stable and reliable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Scaled dot product attention | Dot product attention with scores divided by the square root of dimension |
| Vector dimension | The number of values in the query and key vectors |
| Gradient saturation | A region where softmax gradients become extremely small hurting learning |

### 3.2 Fundamental principles

Assume each entry of q and k is a random number with mean 0 and variance 1. The dot product adds dk such products so its variance is dk and its typical size (standard deviation) is √dk. Dividing by √dk brings the variance back to 1 whatever the dimension. That is the whole reason the factor is a square root and not dk itself.

| d_k | Typical unscaled score size | Divide by | Typical scaled score size |
|---|---|---|---|
| 4 | 2 | 2 | 1 |
| 64 | 8 | 8 | 1 |
| 512 | about 22.6 | about 22.6 | 1 |

![Larger vector dimensions meaning more terms summed together dot product values growing very large and this pushing softmax into a region with extremely small gradients](../images/scaled-dot-product-attention/1785771451700-841521737.png)

*This exact problem worsening as vector dimension grows is precisely what scaled dot product attention was designed to prevent.*

### 3.3 Important components

- The dot product score from the previous lesson calculated exactly the same way as before.
- The scaling factor 1/√dk where dk is the size of each query and key vector. In multi-head attention this is the size of one head and not the full model width.
- Softmax applied after scaling to produce final attention weights.
- An optional mask that sets some scores to minus infinity before softmax so that those keys get zero weight. Masks are covered with self-attention later in this module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the dot product between query and key exactly as covered in the previous lesson.
> - Divide this result by the square root of the vector dimension.
> - Apply softmax covered in an earlier module to these scaled scores.
> - Use the resulting attention weights exactly as in plain dot product attention.

### 4.2 Internal processing

The scaling keeps the spread of the scores near 1. Softmax of numbers in that range gives soft weights that still change when the scores change. Without scaling the gap between the top score and the rest can be 20 or more and e20 is about 485 million so the top key takes all the weight.

### 4.3 Data flow

Dot product scores flow through a simple division step before reaching softmax covered in an earlier module keeping the entire attention calculation numerically well behaved.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Dividing the dot product by the square root of the vector dimension keeps scores in a reasonable range so softmax then produces healthier more useful gradients.

![Dividing the dot product by the square root of the vector dimension this keeping scores in a reasonable range and softmax then producing healthier more useful gradients](../images/scaled-dot-product-attention/1785771453087-234075853.png)

*This single division step is the entire fix that distinguishes scaled dot product attention from the plain version covered in the previous lesson.*

### 5.2 Component interaction

- Scaled dot product attention directly refines dot product attention covered in the previous lesson.
- It is the exact attention calculation used inside the transformer architecture covered in the next module.
- It works alongside softmax covered in an earlier module to produce stable well-behaved attention weights.

### 5.3 Scalability considerations

Scaled dot product attention adds only one division and it is often folded into the query projection or into a fused kernel. The real cost is still the n × m score matrix. Fused kernels such as FlashAttention keep that cost manageable by working in tiles.

### 5.4 Where it fits in production

Scaled dot product attention is the standard universal attention calculation used inside every production transformer-based model.

---

## 6. Examples

### 6.1 Beginner example

Compare the size of dot product scores with and without scaling as the dimension grows. The entries are drawn from a standard normal distribution.

```python
import torch

torch.manual_seed(0)
for d in [4, 64, 512]:
    q = torch.randn(10000, d)
    k = torch.randn(10000, d)
    scores = (q * k).sum(dim=1)
    scaled = scores / d ** 0.5
    print(f"d={d:3d}  unscaled std={scores.std():6.2f}  scaled std={scaled.std():.2f}")

# d=  4  unscaled std=  1.99  scaled std=1.00
# d= 64  unscaled std=  8.01  scaled std=1.00
# d=512  unscaled std= 22.49  scaled std=0.99
```

The unscaled spread follows √d (2 then 8 then about 22.6). The scaled spread stays at 1.

### 6.2 Intermediate example

Training a full model takes time so look at the effect directly on the gradient. With d = 512 compare the softmax weights and the gradient that reaches the scores.

```python
import torch

torch.manual_seed(0)
d = 512
q = torch.randn(1, d)
k = torch.randn(8, d)
v = torch.randn(8, 1)

for name, scale in [("unscaled", 1.0), ("scaled", d ** 0.5)]:
    scores = (q @ k.T / scale).requires_grad_()
    weights = torch.softmax(scores, dim=-1)
    (weights @ v).sum().backward()
    print(f"{name:8s} max weight={weights.max().item():.4f}  gradient size={scores.grad.norm().item():.2e}")

# unscaled max weight=1.0000  gradient size=7.77e-12
# scaled   max weight=0.4096  gradient size=4.34e-01
```

Without scaling one key takes all the weight and almost no gradient flows back. The model cannot learn to change which key it attends to. With scaling the weights are spread out and the gradient is billions of times larger.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every major transformer language model uses scaled dot product attention. In PyTorch 2 the function torch.nn.functional.scaled_dot_product_attention takes query key value an optional attn_mask and an is_causal flag. It picks a fast backend such as FlashAttention or memory efficient attention when the hardware supports it. Hugging Face Transformers uses it by default for many models through attn_implementation="sdpa".

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing scaled dot product attention with PyTorch and checking it against the built in function.

```python
import math
import torch
import torch.nn.functional as F

torch.manual_seed(0)
dim = 64
query = torch.randn(1, dim)
keys = torch.randn(5, dim)
values = torch.randn(5, dim)

scores = torch.matmul(query, keys.T)
scaled_scores = scores / math.sqrt(dim)
weights = F.softmax(scaled_scores, dim=1)
output = weights @ values

print("Unscaled score range:", round(scores.min().item(), 2), round(scores.max().item(), 2))
print("Scaled score range:", round(scaled_scores.min().item(), 2), round(scaled_scores.max().item(), 2))
print("Weights:", weights.round(decimals=3))

built_in = F.scaled_dot_product_attention(query.unsqueeze(0), keys.unsqueeze(0), values.unsqueeze(0))
print("Matches built-in:", torch.allclose(output, built_in[0], atol=1e-6))

# Unscaled score range: -14.7 2.21
# Scaled score range: -1.84 0.28
# Weights: tensor([[0.0720, 0.3960, 0.3140, 0.0480, 0.1710]])
# Matches built-in: True
```

### 7.2 Code explanation

- math.sqrt(dim) gives the scaling factor 8 for dim = 64.
- Dividing by 8 shrinks the score range from about -14.7 to 2.2 down to about -1.8 to 0.3.
- weights @ values gives the attention output.
- F.scaled_dot_product_attention expects a batch axis so unsqueeze(0) adds one. Its default scale is 1/√(last dimension of query) which matches the manual version.

### 7.3 Best coding practices

- Use scaled dot product attention rather than plain dot product attention for any real training task.
- Use PyTorch's F.scaled_dot_product_attention in real code. Pass is_causal=True for decoder models instead of building the mask by hand.
- When you split into heads divide by the square root of the head size.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing a dedicated highly optimized scaled_dot_product_attention function.
- TensorFlow and Hugging Face Transformers both implementing scaled dot product attention internally within their standard layers.

### 8.2 Frameworks

PyTorch has F.scaled_dot_product_attention. JAX has jax.nn.dot_product_attention. Keras has layers.MultiHeadAttention which scales internally.

### 8.3 Tools

torch.nn.attention.sdpa_kernel lets you force or rule out a backend (for example only FlashAttention) to check which kernel your code is actually using.

### 8.4 When to use each

Use the manual version to learn and to debug. Use the built in function for training and serving.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents the gradient saturation problem that plain dot product attention can suffer from at high dimensions.
- Adds negligible computational overhead just a single division.

### 9.2 Drawbacks

- 1/√dk is derived from an idealised assumption (independent entries with variance 1). Real trained vectors do not follow it exactly so some large models add extra fixes such as normalising queries and keys (QK-norm) or capping logits.
- It does not change the n × m cost of attention as sequence length grows.

### 9.3 Trade-offs

Scaling costs one division and gives stable training so the plain version is almost never used. A few designs move the factor elsewhere. T5 for example drops the division and folds the scaling into how its weights are initialised. The effect is the same.

### 9.4 Common mistakes

- Using plain dot product attention covered in the previous lesson in a real training setup without the scaling fix.
- Applying the scaling factor incorrectly such as using the wrong dimension for the square root calculation.

---

## 10. Best Practices

### 10.1 Industry standards

Standard transformers use the 1/√dk factor or an equivalent built into initialisation. Plain unscaled dot products are rarely used for training.

### 10.2 Optimization techniques

Rely on framework-optimized implementations of scaled dot product attention that are often further accelerated with specialized hardware kernels.

### 10.3 Performance recommendations

Keep the default scale unless you have a specific reason. If you change it pass the scale argument of F.scaled_dot_product_attention rather than editing the scores yourself.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 Transformer paper by researchers at Google introduced scaled dot product attention and gave the variance argument for the √dk factor.

### 11.2 OpenAI

OpenAI's public GPT-2 code divides attention scores by the square root of the head size before softmax.

### 11.3 Meta

PyTorch was created at Meta and Meta engineers still lead much of its work. PyTorch 2.0 in 2023 added F.scaled_dot_product_attention so that models get fused attention kernels with one function call.

### 11.4 FlashAttention

FlashAttention (Tri Dao and others 2022) computes exactly the same scaled dot product attention but in tiles that fit in fast GPU memory. It gives the same result with far less memory traffic.

### 11.5 Amazon

Amazon's Chronos time series models are built on T5 which uses the folded form of scaling described in 9.3.

### 11.6 Microsoft

Microsoft's DeBERTa adds content and position terms to the score and scales by √(3d) because it sums three terms instead of one.

### 11.7 Production architecture

Production models keep the same idea of controlling score size before softmax. They differ in where the factor sits and whether extra normalisation is added.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare training stability between plain and scaled dot product attention on a small transformer-style model.

### 12.2 Step-by-step implementation

1. Build a small attention block using plain dot product attention covered in the previous lesson.
2. Build an identical block using scaled dot product attention instead.
3. Train both on the same task with a relatively high-dimensional vector size.
4. Compare training stability and final performance between the two.

### 12.3 Production-ready approach

A production-ready approach always uses a framework's optimized scaled dot product attention implementation never the plain unscaled version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is dividing by the square root of the full model width (for example 768) instead of the head size (for example 64). The scores are then too small and attention becomes almost uniform.

### 13.2 Debugging techniques

If training with attention is unstable verify that scaling is being applied correctly using the actual query and key vector dimension.

### 13.3 Monitoring

Monitor attention score magnitudes during training to confirm scaling is keeping them in a reasonable stable range.

### 13.4 Logging

Log the vector dimension and confirm the correct scaling factor when documenting an attention-based architecture.

### 13.5 Security

Attention is plain maths and adds no special risk of its own.

### 13.6 Cost optimization

Scaled dot product attention's negligible extra cost makes it essentially free insurance against training instability.

---

## 14. Summary

### 14.1 Key takeaways

- Scaled dot product attention divides dot product scores by the square root of vector dimension.
- This prevents gradient saturation in softmax caused by overly large scores at high dimensions.
- It is the exact attention calculation used inside every modern transformer.

### 14.2 Important points to remember

- Always use scaled not plain dot product attention for real training.
- The fix adds negligible computational cost.
- The next lesson covers additive attention an older alternative way to compare query and key.

### 14.3 Quick revision

Scaled dot product attention divides dot product scores by the square root of vector dimension preventing gradient saturation and enabling stable training at any scale. The next lesson covers additive attention an older alternative approach to comparing query and key that predates the now-standard scaled dot product method.

