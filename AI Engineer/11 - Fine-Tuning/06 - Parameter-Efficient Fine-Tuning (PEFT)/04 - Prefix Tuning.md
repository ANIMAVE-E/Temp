# Prefix Tuning

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/prefix-tuning

The previous lesson covered QLoRA which trains LoRA matrices on top of a 4 bit base model. This lesson covers prefix tuning a different parameter efficient technique that leaves every weight alone and instead learns extra key and value vectors that every attention layer can attend to.

![Small trainable prefix vectors prepended to every input with the rest of the model staying frozen](../images/prefix-tuning/1785844184850-882372461.png)

*This is exactly what prefix tuning does: it learns a small set of prefix vectors while leaving the rest of the model untouched.*

---

## 1. Introduction

### 1.1 What is it?

Prefix tuning freezes the whole model and learns a short sequence of continuous vectors called the prefix for every layer. In each attention layer these trained vectors are placed in front of the real keys and values so every real token can attend to them as if they were extra earlier tokens. They are not real words and they never pass through the embedding table. It was introduced by Xiang Lisa Li and Percy Liang at Stanford in 2021.

### 1.2 Why does it exist?

Prompting showed that the right text in front of an input can steer a frozen model. Prefix tuning asks a sharper question. What if that steering text did not have to be made of real tokens and could be optimised directly with gradients at every layer. On GPT-2 table to text and BART summarisation the original paper matched or came close to full fine-tuning while training about 0.1 percent of the parameters.

### 1.3 Why should you learn it?

Prefix tuning shows a second way to adapt a model that works through attention rather than through weight updates. It is the bridge between prompting and the prompt tuning lesson that comes next and it helps you understand why LoRA became the more popular choice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Giving a colleague a short carefully written briefing note before they read a long report helps guide their understanding of the whole document. Prefix tuning works similarly adding a small trainable prefix that guides the model's processing of the actual input.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to adapt a model efficiently without modifying any of its internal weights at all. Prefix tuning solves this by adding trainable tokens alongside the input instead leaving the original model completely untouched.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without techniques like prefix tuning teams would have fewer options for efficiently adapting a model when modifying its internal weights directly is not desirable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prefix tuning | Learning extra key and value vectors at every attention layer of a frozen model |
| Prefix | The trained vectors. For each layer there is one key vector and one value vector per virtual token |
| Virtual tokens | The positions the prefix occupies. They behave like earlier tokens but are not words from the vocabulary |
| Reparameterisation | Producing the prefix from a small MLP during training to make optimisation stable |
| Frozen model | The pretrained model whose weights never change during prefix tuning |

### 3.2 Fundamental principles

Attention lets every token mix information from the tokens it attends to. If you add extra keys and values in front of the real ones every query can pull from them too. Changing those extra keys and values changes what every layer computes even though no weight matrix changes. Prefix tuning learns them directly with backpropagation.

![Trainable prefix tokens and actual input text combining into one input for the frozen model](../images/prefix-tuning/1785776107520-230816232.png)

*This combination trainable tokens plus real input is exactly how prefix tuning guides a frozen model toward a specific task.*

### 3.3 Important components

- A frozen pretrained transformer.
- A trainable prefix of shape number of virtual tokens by number of layers by 2 by hidden size for keys and values.
- An optional small MLP used only during training to generate the prefix and dropped afterwards.
- An extended attention mask so real tokens are allowed to attend to the prefix positions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Freeze the entire pretrained model.
> - Create a trainable prefix with one key vector and one value vector per virtual token for every layer.
> - At every attention layer place the prefix keys and values in front of the real keys and values.
> - Train only the prefix and the optional MLP with the usual loss.
> - Save only the final prefix vectors for the task.

### 4.2 Internal processing

Internally PEFT passes the prefix to the model as past_key_values which is the same slot the KV cache uses during generation. The model treats the prefix like keys and values left over from 20 earlier tokens. Training the raw prefix directly is often unstable so the paper generated it from a small MLP during training. PEFT calls this prefix_projection. After training only the final prefix is kept.

### 4.3 Data flow

Real input tokens go through the embedding table and the layers as usual. At each layer the queries from real tokens attend over the prefix keys and values plus the real keys and values. Gradients flow back into the prefix vectors only.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

LoRA adds small trainable matrices inside the model. Prefix tuning adds trainable tokens before the input instead. These are two different parameter efficient strategies.

![LoRA adding small trainable matrices inside the model and prefix tuning adding trainable tokens before the input as two different parameter efficient strategies](../images/prefix-tuning/1785776108837-415313347.png)

*This contrast highlights the genuinely different design space that parameter efficient fine-tuning techniques can explore.*

### 5.2 Component interaction

- LoRA and QLoRA from the previous two lessons change weights through low rank updates. Prefix tuning changes nothing inside the weights.
- Like feature extraction from the earlier Transfer Learning module the base model stays fully frozen.
- Prompt tuning in the next lesson is the simpler variant that learns vectors only at the input embedding layer.

### 5.3 Scalability considerations

The trainable size is virtual tokens times layers times 2 times hidden size. For GPT-2 small with 20 virtual tokens that is 20 x 12 x 2 x 768 = 368640 numbers. The prefix also takes up positions in every attention computation so it adds a little compute per token and the LoRA paper notes that prefix methods reserve part of the usable sequence length.

### 5.4 Where it fits in production

A prefix is a small file per task so one frozen model can serve many tasks by loading a different prefix into the KV cache slot. In practice LoRA is far more common in production today because it is easier to tune and is well supported by serving engines.

---

## 6. Examples

### 6.1 Beginner example

This PyTorch example shows the core trick on a single attention head. Three extra key and value vectors are placed in front of five real tokens. No weight matrix changes but the output does.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
d = 16
W_q, W_k, W_v = (torch.randn(d, d) / d**0.5 for _ in range(3))
x = torch.randn(5, d)

def attention(x, prefix_k=None, prefix_v=None):
    q, k, v = x @ W_q, x @ W_k, x @ W_v
    if prefix_k is not None:
        k = torch.cat([prefix_k, k])
        v = torch.cat([prefix_v, v])
    weights = F.softmax(q @ k.T / d**0.5, dim=-1)
    return weights @ v, weights

out_plain, _ = attention(x)

prefix_len = 3
prefix_k = torch.randn(prefix_len, d)
prefix_v = torch.randn(prefix_len, d)
out_prefix, weights = attention(x, prefix_k, prefix_v)

print("attention shape with prefix:", tuple(weights.shape))
print("share of attention on prefix per token:", [round(s, 2) for s in weights[:, :prefix_len].sum(dim=-1).tolist()])
print("output changed:", not torch.allclose(out_plain, out_prefix))
print("trainable numbers in this prefix:", prefix_k.numel() + prefix_v.numel())
```

```text
attention shape with prefix: (5, 8)
share of attention on prefix per token: [0.59, 0.54, 0.57, 0.41, 0.32]
output changed: True
trainable numbers in this prefix: 96
```

Each of the five real tokens now attends over eight positions. Between 32 and 59 percent of their attention goes to the three prefix positions here which is how a trained prefix steers the layer. In a real model the same thing happens at every layer.

### 6.2 Intermediate example

Prefix tuning is known to be hard to optimise when the prefix is trained directly. The full code in section 7.1 trains GPT-2 on a tiny review dataset twice. Once with a raw prefix and once with prefix_projection which uses a small MLP as in the original paper. One run printed this.

```text
trainable params: 368,640 || all params: 124,808,448 || trainable%: 0.2954
prefix_projection=False: logged losses [6.76, 3.81, 2.42, 1.76]
trainable params: 4,949,248 || all params: 129,389,056 || trainable%: 3.8251
prefix_projection=True: logged losses [2.2, 0.41, 0.22, 0.19]
```

The raw prefix starts at a much higher loss and needed a very large learning rate of 0.1 to move at all. The projected version reaches a far lower loss with a normal learning rate. The MLP adds trainable parameters during training only. The saved file keeps just the final 20 x 18432 prefix which is about 1.5 MB.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the original paper Li and Liang trained one prefix per task for GPT-2 on table to text generation and for BART on news summarisation. Each task needed only its own small prefix while the large model was shared and the results came close to full fine-tuning especially when training data was small.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that trains a prefix on GPT-2 with the PEFT library with and without prefix_projection and saves the result. Its output is shown in section 6.2.

```python
import torch
from datasets import Dataset
from peft import PrefixTuningConfig, get_peft_model
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    DataCollatorForLanguageModeling,
    Trainer,
    TrainingArguments,
)

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token

texts = [
    "Review: The battery lasts all day. Sentiment: positive",
    "Review: The screen cracked within a week. Sentiment: negative",
    "Review: Delivery was quick and the fit is perfect. Sentiment: positive",
    "Review: It stopped working after two days. Sentiment: negative",
] * 8
dataset = Dataset.from_dict({"text": texts}).map(
    lambda batch: tokenizer(batch["text"], truncation=True, max_length=32),
    batched=True,
    remove_columns=["text"],
)

def train_prefix(prefix_projection, learning_rate):
    torch.manual_seed(0)
    base_model = AutoModelForCausalLM.from_pretrained("gpt2")
    config = PrefixTuningConfig(
        task_type="CAUSAL_LM",
        num_virtual_tokens=20,
        prefix_projection=prefix_projection,
        encoder_hidden_size=256,
    )
    model = get_peft_model(base_model, config)
    model.print_trainable_parameters()
    trainer = Trainer(
        model=model,
        args=TrainingArguments(
            output_dir="./gpt2-prefix",
            learning_rate=learning_rate,
            num_train_epochs=10,
            per_device_train_batch_size=8,
            logging_steps=10,
            save_strategy="no",
            report_to="none",
            disable_tqdm=True,
        ),
        train_dataset=dataset,
        data_collator=DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=False),
    )
    trainer.train()
    losses = [round(log["loss"], 2) for log in trainer.state.log_history if "loss" in log]
    print(f"prefix_projection={prefix_projection}: logged losses {losses}")
    return model

train_prefix(prefix_projection=False, learning_rate=1e-1)
model = train_prefix(prefix_projection=True, learning_rate=1e-3)
model.save_pretrained("./review-prefix")
```

### 7.2 Code explanation

- task_type="CAUSAL_LM" is required. The earlier version of this code left it out which makes get_peft_model fail with KeyError None.
- num_virtual_tokens=20 sets the prefix length so each of the 12 layers gets 20 key vectors and 20 value vectors of size 768.
- prefix_projection=True with encoder_hidden_size=256 trains the prefix through a small MLP which makes optimisation much more stable.
- Prefix tuning usually needs a much higher learning rate than full fine-tuning because the prefix starts from random values.
- trainer.state.log_history holds the logged losses so the two runs can be compared.
- save_pretrained writes only the final prefix vectors and not the MLP.

### 7.3 Best coding practices

- Start with 10 to 30 virtual tokens and increase only if the task needs more capacity.
- Turn on prefix_projection when the loss moves slowly or jumps around.
- Compare against LoRA on the same data before committing to prefix tuning.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT with PrefixTuningConfig.
- Hugging Face Transformers which accepts the prefix through past_key_values.
- The original prefix tuning code released by the paper's authors for GPT-2 and BART.

### 8.2 Frameworks

PEFT supports prefix tuning for decoder only and encoder decoder models. Many newer fine-tuning frameworks focus on LoRA and support prefix tuning less or not at all.

### 8.3 Tools

Use print_trainable_parameters to confirm only the prefix trains and log the loss every few steps because prefix tuning is more sensitive to the learning rate than LoRA.

### 8.4 When to use each

Use prefix tuning when the base model must stay byte for byte unchanged and you want a tiny file per task especially for generation tasks with little training data. Use LoRA in most other cases because it is more stable to train and usually reaches higher quality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trains an extremely small number of parameters compared to full fine-tuning.
- Leaves the original model completely unchanged simplifying model management.

### 9.2 Drawbacks

- Training is less stable and often needs reparameterisation and careful learning rates.
- The prefix occupies attention positions which adds compute and reserves part of the sequence length.
- It usually underperforms LoRA on harder tasks and larger models.
- Fewer tools and serving engines support it.

### 9.3 Trade-offs

Prefix tuning is extremely lightweight but it may not always match the adaptation capacity that LoRA's matrix-based approach provides.

### 9.4 Common mistakes

- Leaving out task_type in PrefixTuningConfig.
- Using the small learning rate of full fine-tuning so the prefix barely moves.
- Describing the prefix as extra words in the input when it is really extra keys and values inside attention.
- Not comparing with LoRA before choosing.

---

## 10. Best Practices

### 10.1 Industry standards

Prefix tuning is mainly used in research and for small generation tasks. LoRA and QLoRA are the usual production choices for LLM adaptation.

### 10.2 Optimization techniques

Tune the number of virtual tokens carefully since too few can limit adaptation and too many can add unnecessary overhead.

### 10.3 Performance recommendations

Evaluate prefix tuning results against a matrix-based alternative like LoRA before committing to one technique for a production application.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers Lester Al-Rfou and Constant compared against prefix tuning in their 2021 prompt tuning paper and showed that the simpler input only approach closes the gap with full fine-tuning as models get larger.

### 11.2 OpenAI

OpenAI's GPT-2 was the main model in the original prefix tuning paper for table to text generation.

### 11.3 Meta

Meta's BART was the model used for the summarisation experiments in the original prefix tuning paper.

### 11.4 Stanford

Prefix tuning was introduced by Xiang Lisa Li and Percy Liang of Stanford in the paper Prefix-Tuning Optimizing Continuous Prompts for Generation published at ACL 2021.

### 11.5 Tsinghua University

Researchers at Tsinghua University applied the same idea of trainable vectors at every layer in P-Tuning v2 and showed it could match fine-tuning on many language understanding tasks across model sizes.

### 11.6 Microsoft

The Microsoft LoRA paper used prefix embedding tuning and prefix layer tuning as baselines on GPT-3 and found LoRA reached higher quality.

### 11.7 Production architecture

Where it is used a system keeps one frozen base model in memory and loads a task specific prefix into the key value slot for each request type.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use prefix tuning to adapt a pretrained language model to a new task comparing it against LoRA.

### 12.2 Step-by-step implementation

1. Load a pretrained model and apply prefix tuning with a chosen number of virtual tokens.
2. Train only these virtual tokens on a task-specific dataset.
3. Repeat the same task using LoRA for comparison.
4. Compare performance and trainable parameter counts between the two approaches.

### 12.3 Production-ready approach

A production-ready approach benchmarks prefix tuning against other parameter efficient techniques on the actual target task before choosing one for deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a KeyError None from get_peft_model when task_type is missing and a loss that stays flat because the learning rate is too low or the prefix was not reparameterised.

### 13.2 Debugging techniques

If the loss does not move try prefix_projection a higher learning rate or more virtual tokens in that order. If it still lags behind LoRA by a wide margin switch methods.

### 13.3 Monitoring

Monitor training loss and task performance closely to confirm the chosen number of virtual tokens is sufficient.

### 13.4 Logging

Log the number of virtual tokens and base model version used for each trained prefix for reproducibility.

### 13.5 Security

Store and manage trained prefixes carefully since a mismatched prefix and base model pairing can produce unpredictable outputs.

### 13.6 Cost optimization

Prefix tuning's extremely small trainable parameter count makes it one of the cheapest fine-tuning options available.

---

## 14. Summary

### 14.1 Key takeaways

- Prefix tuning learns extra key and value vectors at every attention layer of a frozen model.
- No model weight changes and only a small prefix is saved per task.
- It often needs reparameterisation through a small MLP to train stably.

### 14.2 Important points to remember

- Trainable size is virtual tokens x layers x 2 x hidden size.
- The prefix occupies attention positions and is not made of real vocabulary tokens.
- LoRA usually beats it on larger models and harder tasks.
- The next lesson covers prompt tuning which learns vectors only at the input embedding layer.

### 14.3 Quick revision

Prefix tuning freezes the model and learns extra key and value vectors that every attention layer attends to which steers the model without changing any weight. The next lesson covers prompt tuning an even simpler variant that learns trainable vectors only at the input embedding layer and not at every layer.

