# Feed Forward Networks

*AI Engineer › Deep Learning Fundamentals › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/feed-forward-networks

The previous lesson covered residual connections which wrap every sublayer of a transformer layer. This lesson covers the second of those sublayers: the position-wise feed forward network. It processes each token on its own right after attention has mixed information between tokens.

![Output from attention passed through a small network applied independently to each position](../images/feed-forward-networks/1785843849712-172482636.png)

*This is exactly what the feed forward network in a transformer does: it processes each position independently after attention.*

---

## 1. Introduction

### 1.1 What is it?

The feed forward network (FFN) in a transformer is a small two layer neural network: a linear layer that expands each token vector to a larger hidden size then a nonlinear activation then a linear layer that projects back to d_model. The same weights are applied to every position separately. In the original transformer d_model is 512 and the hidden size d_ff is 2048.

### 1.2 Why does it exist?

Attention is mostly a weighted average of value vectors. It is very good at moving information between positions but adds little nonlinear processing on its own. The FFN supplies that processing. After a token has gathered context through attention the FFN transforms the combined vector into new features. Research on trained models suggests FFN layers also store a lot of factual knowledge in their weights.

### 1.3 Why should you learn it?

Around two thirds of the parameters in a standard transformer layer sit in the FFN. Its size and activation choice decide a large part of model cost. Modern ideas such as SwiGLU and mixture of experts are changes to this sublayer so understanding it makes those later topics easy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Picture a team meeting in a Bengaluru office. First everyone shares updates and each person listens to whoever is most relevant to them. That is attention. Then everyone goes back to their own desk and thinks through what they heard using their own expertise. Nobody talks during this step. That is the feed forward network. Every person uses the same thinking process but applies it to their own notes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a model on legal judgments finds that a stack of attention-only layers struggles to learn complex patterns no matter how many heads they add. Each attention layer mostly reshuffles and averages information. Adding an FFN after each attention sublayer gives the model the nonlinear capacity it needs and accuracy jumps.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Stacking attention layers alone gives a model with very limited nonlinearity. Apart from the softmax and normalization steps there is no nonlinearity. The FFN adds a wide nonlinear layer to every block so the stack can represent complex functions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feed forward network | A two layer MLP applied independently to each position after attention |
| Position-wise | The same weights applied separately to every position with no mixing across positions |
| d_ff | The hidden size inside the FFN. Usually 4 times d_model in classic transformers |
| Hidden expansion | Projecting each vector to the larger d_ff size before the activation |
| GELU | A smooth activation used by BERT and GPT-2 in place of ReLU |
| SwiGLU | A gated FFN variant with three weight matrices used by Llama and many modern LLMs |
| Mixture of experts | Replacing one FFN with several expert FFNs and a router that picks a few experts per token |

### 3.2 Fundamental principles

Attention covered in the previous module mixes information across positions. The FFN then processes each position on its own. The two sublayers have complementary jobs: attention decides what information each token should gather and the FFN decides what to compute from it.

![Attention mixing information across positions the feed forward network processing each position completely independently and the two sub-layers playing different roles](../images/feed-forward-networks/1785772443882-689918737.png)

*This division of labor mixing across positions versus processing within each position is exactly what makes the combination of attention and feed forward networks so effective.*

### 3.3 Important components

- A first linear layer expanding from d_model to d_ff.
- A nonlinear activation covered in the Activation Functions module. ReLU in the original transformer and GELU in BERT and GPT-2.
- A second linear layer projecting back from d_ff to d_model so the residual addition works.
- Dropout on the output during training followed by the residual connection from the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the output of the attention sublayer for every position. In a pre-norm model normalise it first.
> - Multiply each position vector by W1 to expand it from d_model to d_ff and add a bias.
> - Apply the activation function element by element.
> - Multiply by W2 to project back to d_model.
> - Apply dropout and add the result to the residual stream.

### 4.2 Internal processing

In formula form for one position vector x:

```python
FFN(x) = W2 · activation(W1 · x + b1) + b2
W1 has shape d_ff by d_model and W2 has shape d_model by d_ff
```

Because the same W1 and W2 are used for every position the FFN is like a convolution with kernel size 1 over the sequence. Using PyTorch the whole sequence is processed in one matrix multiply: nn.Linear acts on the last dimension so a (batch by length by d_model) tensor goes in and a tensor of the same shape comes out.

### 4.3 Data flow

Each position flows through the FFN separately from every other position. There is no mixing across positions at this step. This is why the FFN does not need any mask: whatever masking rules apply are enforced inside attention.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The FFN expands each vector to a larger hidden size and applies an activation and then projects back to the original size. This expand and compress pattern is the whole network.

![Expanding to a larger hidden size with an activation projecting back down to the original size and this simple expand and compress pattern being the entire network](../images/feed-forward-networks/1785772445336-335230732.png)

*This straightforward two-layer structure is exactly what gives each position in a transformer additional processing power beyond what attention alone provides.*

### 5.2 Component interaction

- The FFN is the second sublayer in every transformer layer after attention covered in the previous module.
- It is wrapped with a residual connection from the previous lesson and layer normalization from the Normalization Techniques module.
- Causal masking covered in the next lesson only changes the attention sublayer. The FFN already treats each position on its own.

### 5.3 Scalability considerations

An FFN has about 2 times d_model times d_ff parameters. With d_ff = 4 times d_model that is 8 times d_model squared against about 4 times d_model squared for attention. So roughly two thirds of each layer is FFN. Its compute grows linearly with sequence length while attention grows with the square of it. For short inputs the FFN dominates compute and for very long inputs attention does.

### 5.4 Where it fits in production

In production LLMs the FFN weights are a big part of memory and of compute per token. This is why quantization and mixture of experts mostly target the FFN layers.

---

## 6. Examples

### 6.1 Beginner example

Trace a short sequence through a tiny FFN. The hidden layer is 4 times wider than the input and the output returns to the input size. Running position 1 on its own gives exactly the same answer which proves the FFN is position-wise.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
ffn = nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 4))

sequence = torch.randn(1, 3, 4)
hidden = ffn[1](ffn[0](sequence))
output = ffn(sequence)

print("input shape: ", tuple(sequence.shape))
print("hidden shape:", tuple(hidden.shape))
print("output shape:", tuple(output.shape))
print("share of hidden units switched off by ReLU:", round((hidden == 0).float().mean().item(), 2))

alone = ffn(sequence[0, 1])
print("position 1 processed alone gives the same result:", torch.allclose(alone, output[0, 1]))
```

Output:

```text
input shape:  (1, 3, 4)
hidden shape: (1, 3, 16)
output shape: (1, 3, 4)
share of hidden units switched off by ReLU: 0.46
position 1 processed alone gives the same result: True
```

ReLU sets almost half of the hidden units to zero for these inputs. Each position switches on its own pattern of hidden units which is how the FFN computes different features for different tokens.

### 6.2 Intermediate example

Count where the parameters live in one layer of the original transformer size: d_model = 512 and 8 heads and d_ff = 2048.

```python
import torch.nn as nn

layer = nn.TransformerEncoderLayer(d_model=512, nhead=8, dim_feedforward=2048, batch_first=True)
attn = sum(p.numel() for p in layer.self_attn.parameters())
ffn = sum(p.numel() for n, p in layer.named_parameters() if n.startswith("linear"))
total = sum(p.numel() for p in layer.parameters())

print(f"attention parameters:    {attn:,}")
print(f"feed forward parameters: {ffn:,}")
print(f"total in the layer:      {total:,}")
print(f"feed forward share:      {ffn / total:.0%}")
```

Output:

```text
attention parameters:    1,050,624
feed forward parameters: 2,099,712
total in the layer:      3,152,384
feed forward share:      67%
```

Two thirds of the layer is FFN. Doubling d_ff would add about 2.1 million parameters per layer while adding attention heads would add none because heads split d_model rather than adding to it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BERT-base uses d_model 768 and d_ff 3072 with GELU. Llama 3 8B uses d_model 4096 and a SwiGLU FFN with hidden size 14336. Mixtral 8x7B from Mistral AI replaces each FFN with 8 expert FFNs and routes every token to 2 of them so only part of the weights are used for each token.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete FFN with GELU and dropout as used in BERT and GPT-2 style models and a SwiGLU version as used in Llama style models.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

class FeedForward(nn.Module):
    def __init__(self, dim, hidden_dim, dropout=0.1):
        super().__init__()
        self.linear1 = nn.Linear(dim, hidden_dim)
        self.linear2 = nn.Linear(hidden_dim, dim)
        self.dropout = nn.Dropout(dropout)

    def forward(self, x):
        return self.dropout(self.linear2(F.gelu(self.linear1(x))))

class SwiGLUFeedForward(nn.Module):
    def __init__(self, dim, hidden_dim):
        super().__init__()
        self.gate = nn.Linear(dim, hidden_dim, bias=False)
        self.up = nn.Linear(dim, hidden_dim, bias=False)
        self.down = nn.Linear(hidden_dim, dim, bias=False)

    def forward(self, x):
        return self.down(F.silu(self.gate(x)) * self.up(x))

torch.manual_seed(0)
dim = 64
gelu_ffn = FeedForward(dim, 4 * dim)
swiglu_ffn = SwiGLUFeedForward(dim, int(8 * dim / 3))

sequence = torch.randn(2, 5, dim)
gelu_ffn.eval()
print("GELU output shape:  ", gelu_ffn(sequence).shape)
print("SwiGLU output shape:", swiglu_ffn(sequence).shape)
print("GELU parameters:  ", sum(p.numel() for p in gelu_ffn.parameters()))
print("SwiGLU parameters:", sum(p.numel() for p in swiglu_ffn.parameters()))
```

Output:

```text
GELU output shape:   torch.Size([2, 5, 64])
SwiGLU output shape: torch.Size([2, 5, 64])
GELU parameters:   33088
SwiGLU parameters: 32640
```

### 7.2 Code explanation

- FeedForward expands from 64 to 256 and applies GELU and projects back to 64. Dropout is active only in training mode.
- SwiGLUFeedForward uses three matrices. One branch goes through SiLU and acts as a gate that multiplies the other branch element by element.
- The SwiGLU hidden size is set to 8/3 of dim so its parameter count stays close to the classic 4 times dim FFN.
- Both modules accept any number of leading dimensions because nn.Linear works on the last dimension.

### 7.3 Best coding practices

- Keep d_ff around 4 times d_model for a classic FFN or about 8/3 times d_model for SwiGLU unless you have a reason to change it.
- Use GELU or SwiGLU for new models. ReLU still works for small experiments.
- Use the FFN code of the pretrained model when fine-tuning. Do not swap activations in a trained model.
- Round d_ff to a multiple of 64 or 256 so GPU matrix multiplies run efficiently.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch implementing the FFN inside nn.TransformerEncoderLayer and nn.TransformerDecoderLayer with dim_feedforward and activation arguments.
- Hugging Face Transformers defining the FFN for each model in its model file. For example LlamaMLP holds gate_proj and up_proj and down_proj.

### 8.2 Frameworks

Serving engines such as vLLM use fused GPU kernels that compute the SiLU activation and the gating multiply of a SwiGLU FFN in one step to cut memory traffic during inference.

### 8.3 Tools

A simple loop over model.named_parameters() shows how many parameters each sublayer holds. torchinfo prints a summary per module.

### 8.4 When to use each

Use the PyTorch layers for quick experiments and the Hugging Face model classes for pretrained models. Write your own FFN module when you want to try SwiGLU or mixture of experts in a custom model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adds most of the nonlinear capacity of each transformer layer.
- Simple to implement and runs as large dense matrix multiplies that GPUs handle very efficiently.
- Position-wise so it needs no mask and works with any sequence length.

### 9.2 Drawbacks

- Holds about two thirds of the layer parameters which drives memory use.
- Cannot move information between positions on its own.
- Compute per token is fixed by d_ff so every token pays the full FFN cost unless a mixture of experts is used.

### 9.3 Trade-offs

A larger d_ff adds capacity at a linear cost in parameters and compute. Mixture of experts trades extra memory for more capacity at the same compute per token by activating only a few expert FFNs for each token.

### 9.4 Common mistakes

- Setting d_ff equal to d_model which removes most of the extra capacity.
- Forgetting the activation so the two linear layers collapse into one linear map.
- Projecting back to a size other than d_model which breaks the residual addition.
- Thinking the FFN mixes positions. Only attention does that.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice for classic transformers is d_ff = 4 times d_model with GELU. Most current open LLMs use SwiGLU with a hidden size near 8/3 of d_model rounded up for GPU efficiency.

### 10.2 Optimization techniques

Quantizing FFN weights to 8 or 4 bits gives large memory savings because that is where most weights are. Pruning or distilling the FFN is another way to shrink a model.

### 10.3 Performance recommendations

Rely on well tested implementations and fused kernels for serving. Custom FFN changes should be checked on validation data and on speed.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 transformer paper from Google researchers defined the position-wise FFN with ReLU and d_ff of 2048. A 2020 paper by Noam Shazeer at Google introduced GLU variants including SwiGLU.

### 11.2 OpenAI

OpenAI GPT-2 uses a GELU feed forward network with a hidden size of 4 times d_model as shown in its released code.

### 11.3 Meta

Meta Llama models use the SwiGLU FFN. Llama 3 8B has d_model 4096 and an FFN hidden size of 14336 according to its published config.

### 11.4 Mistral AI

Mistral AI released Mixtral 8x7B which replaces each FFN with 8 expert FFNs and a router that sends each token to 2 experts.

### 11.5 Amazon

Amazon Bedrock hosts models such as Llama and Mistral whose FFN sublayers make up most of their weights. This is why quantized variants are offered for cheaper serving on many platforms.

### 11.6 Microsoft

Microsoft Research has published on FFN sparsity and mixture of experts models. The open DeepSpeed library from Microsoft includes DeepSpeed-MoE for training and serving mixture of experts models.

### 11.7 Production architecture

In production LLMs the FFN weights dominate memory so serving stacks focus on quantizing and fusing them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small transformer layer and measure what the FFN adds by comparing an attention-only stack with full layers on the same task.

### 12.2 Step-by-step implementation

- Build a block with self-attention and residual connections but no FFN.
- Build the same block with a GELU FFN of size 4 times d_model.
- Build a third version with a SwiGLU FFN of matching parameter count.
- Train all three on a small sequence task such as predicting the sum of digits and compare accuracy.
- Print the parameter count of each sublayer to see the cost of each choice.

### 12.3 Production-ready approach

A production-ready approach keeps the FFN of the pretrained model and uses quantization and fused kernels for efficient serving.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing activation between the two linear layers. The code runs but the FFN is just one linear map. Another is projecting to the wrong output size so the residual addition fails.

### 13.2 Debugging techniques

If a model is larger than expected print parameters per module. The FFN usually explains most of the total. If training is unstable with a gated FFN check the initialization of the gate projection.

### 13.3 Monitoring

Monitor memory and tokens per second when changing d_ff or switching to mixture of experts. For mixture of experts also monitor how evenly tokens are spread across experts.

### 13.4 Logging

Log d_model and d_ff and the activation and the number of experts if any with every model version.

### 13.5 Security

The FFN has no special security concern. Research suggests factual knowledge is stored in these weights so model editing methods that change facts usually target FFN layers.

### 13.6 Cost optimization

Because the FFN holds most weights it is the main target for quantization and pruning. Mixture of experts lowers compute per token for a given total size.

---

## 14. Summary

### 14.1 Key takeaways

- The FFN is a two layer MLP applied to each position independently.
- It expands to d_ff and applies an activation and projects back to d_model.
- It complements attention which mixes information across positions.

### 14.2 Important points to remember

- The FFN holds about two thirds of the parameters in a standard layer.
- Modern LLMs use GELU or SwiGLU and sometimes mixture of experts.
- The next lesson covers causal masking which stops the decoder from looking at future positions.

### 14.3 Quick revision

The FFN processes each position independently with an expand then compress structure and adds most of the nonlinear capacity of every transformer layer. The next lesson covers causal masking which prevents the decoder from peeking at future positions during training and generation.

