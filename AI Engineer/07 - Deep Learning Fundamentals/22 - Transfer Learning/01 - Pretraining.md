# Pretraining

*AI Engineer › Deep Learning Fundamentals › Transfer Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/pretraining

The previous module covered specific architectures such as BERT GPT T5 and BART. This module is about reusing and adapting such models which is called transfer learning. It starts with pretraining the stage that gives these models their broad general knowledge.

![A model trained from scratch on a large general dataset learning broad general knowledge](../images/pretraining/1785843946417-628669773.png)

*This is exactly what pretraining does: it builds broad general knowledge from a large dataset before any specific task is introduced.*

---

## 1. Introduction

### 1.1 What is it?

Pretraining is the first training stage of a model. A model with random weights is trained on a very large general dataset with a self-supervised objective. Self-supervised means the labels come from the data itself. For text the label is usually the next token or a hidden word. No human labelling is needed. The result is a pretrained checkpoint which is a set of weights that already knows grammar facts and common patterns and can be adapted to many tasks.

### 1.2 Why does it exist?

Labelled data is expensive and small. Raw text images and code are cheap and huge. Pretraining uses the huge cheap data to learn general patterns once. Later a small labelled dataset is enough to adapt the model to a task. This is far more efficient than learning language from scratch for every new project.

### 1.3 Why should you learn it?

Every model you will use in this course starts from a pretrained checkpoint. Knowing what pretraining did tells you what the model already knows what it does not know and why its knowledge stops at a certain date. It also helps you choose the right checkpoint before you fine-tune in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person who reads broadly across many subjects before specializing in a specific career brings a much stronger general foundation to that specialization than someone who never developed that broad base. Pretraining gives a model this same broad foundation before any specific task is introduced.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a model with strong general language ability that can then be quickly adapted to their specific task rather than training a model entirely from scratch for every new project. Pretraining directly provides this reusable general foundation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pretraining a sentiment model for Hindi product reviews would have to learn the language itself from a few thousand labelled reviews. It would do poorly. With a pretrained checkpoint the model already knows the language and only needs to learn the task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pretraining | The first training stage on a huge general dataset before any task-specific adaptation |
| Self-supervised learning | Training where labels are created from the data itself such as the next token |
| Pretraining objective | The task used during pretraining such as next token prediction or masked language modelling |
| Pretrained checkpoint | The saved weights and config produced by a pretraining run |
| Base model | A model after pretraining only before instruction tuning or task fine-tuning |
| Knowledge cutoff | The date after which the pretraining data has no information |
| Training tokens | The total number of tokens the model reads during pretraining |

### 3.2 Fundamental principles

A model trained first on a huge general dataset learns reusable patterns. Lower layers learn word pieces and grammar. Higher layers learn meaning and facts. These patterns are useful for almost any later task so the pretrained weights are a much better starting point than random numbers.

| Objective | Used by | What the model learns to do |
|---|---|---|
| Next token prediction | GPT Llama and most chat models | Predict each token from the tokens before it |
| Masked language modelling | BERT and RoBERTa | Predict hidden tokens using context on both sides |
| Span corruption | T5 | Output the spans that were replaced by sentinel tokens |
| Denoising | BART | Rebuild the original text from a corrupted version |
| Contrastive learning | CLIP and sentence embedding models | Pull matching pairs close and push other pairs apart |

![Training a model on a huge general dataset first the model learning broad reusable patterns and knowledge and this becoming a strong starting point for almost any task](../images/pretraining/1785773555265-886212104.png)

*This broad reusable foundation is exactly what makes pretraining such a powerful efficient starting point compared to training from scratch.*

### 3.3 Important components

- A large and cleaned dataset. Text is filtered for quality deduplicated and tokenised.
- A self-supervised objective from the table above.
- A model architecture and a training setup with an optimiser such as AdamW a learning rate schedule and many GPUs.
- The resulting checkpoint which holds the weights config and tokenizer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a huge dataset such as web pages books and code then filter low quality text and remove duplicates.
> - Train a tokenizer on the data and convert all text to token ids.
> - Choose an objective such as next token prediction.
> - Train the model with random starting weights over the data while the loss slowly falls. Large runs take weeks on thousands of GPUs.
> - Save the checkpoint so it can be fine-tuned or instruction-tuned later.

### 4.2 Internal processing

Internally pretraining uses the same training loop from earlier modules. A forward pass computes predictions. The loss compares them with the labels made from the data. Backpropagation computes gradients and the optimiser updates the weights. The difference is scale. Large runs split the model and data across many GPUs and use mixed precision to save memory.

### 4.3 Data flow

Raw data becomes cleaned text then token ids then batches of fixed length sequences. Each batch flows through the model and every position gives a training signal. Over billions or trillions of tokens the weights move from random values to a broadly capable checkpoint.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Pretraining involves learning broad general knowledge from huge data while fine-tuning covered in the next lesson adapts that knowledge to a specific task. These are two distinct stages covered across this module.

![Pretraining learning broad general knowledge from huge data fine-tuning adapting that knowledge to a specific task and these being two distinct stages covered across this module](../images/pretraining/1785773556756-850637323.png)

*This two-stage division is exactly what this entire module explores from the initial pretraining covered here through the various adaptation techniques covered in upcoming lessons.*

### 5.2 Component interaction

- Pretraining produces the starting checkpoint that fine-tuning covered in the next lesson then adapts.
- It uses architectures like BERT GPT T5 and BART all covered in the previous module.
- Domain adaptation and parameter efficient fine-tuning covered later in this module both build on a pretrained foundation.

### 5.3 Scalability considerations

Pretraining is usually the most expensive stage in a model's life. A common rule of thumb is that training compute is about 6 times the number of parameters times the number of training tokens in floating point operations. GPT-3 with 175 billion parameters was trained on about 300 billion tokens. DeepMind's Chinchilla paper in 2022 suggested about 20 tokens per parameter for compute efficient training. Newer open models go far beyond that. Meta trained Llama 3 8B on over 15 trillion tokens so the smaller model would be cheaper to run.

### 5.4 Where it fits in production

Most teams never pretrain a large model. They download a pretrained checkpoint from a lab or open project and adapt it. Pretraining from scratch makes sense only with very different data such as a new language family or a special domain and enough compute.

---

## 6. Examples

### 6.1 Beginner example

The clearest way to see what pretraining gives is to compare GPT-2 small with a copy of the same architecture that has random weights. Both read the same sentence and we measure how surprised each one is.

```python
import math
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM, GPT2LMHeadModel

tokenizer = AutoTokenizer.from_pretrained("gpt2")
pretrained = AutoModelForCausalLM.from_pretrained("gpt2")

torch.manual_seed(0)
random_init = GPT2LMHeadModel(pretrained.config)

text = "Cricket is the most popular sport in India and millions watch every match."
ids = tokenizer(text, return_tensors="pt")["input_ids"]

for name, model in [("random weights", random_init), ("pretrained", pretrained)]:
    model.eval()
    with torch.no_grad():
        loss = model(input_ids=ids, labels=ids).loss.item()
    print(f"{name:15} loss {loss:.2f}  perplexity {math.exp(loss):,.0f}")
```

```text
random weights  loss 11.23  perplexity 75,305
pretrained      loss 3.01  perplexity 20
```

The random model is about as confused as guessing among all 50,257 tokens. Its loss of 11.23 is slightly above log of 50,257 which is about 10.8. The pretrained model has a perplexity of about 20. The architecture is identical. Only the weights differ and pretraining produced those weights.

### 6.2 Intermediate example

Self-supervised learning means one sentence becomes many training examples for free. The code below shows the (context and next token) pairs that next token prediction builds from a single sentence.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokens = tokenizer.tokenize("The monsoon reached Kerala early this year")

for i in range(1, len(tokens)):
    context = "".join(tokens[:i]).replace("Ġ", " ")
    target = tokens[i].replace("Ġ", " ")
    print(f"{context!r:45} -> {target!r}")
```

```text
'The'                                         -> ' mon'
'The mon'                                     -> 'soon'
'The monsoon'                                 -> ' reached'
'The monsoon reached'                         -> ' Kerala'
'The monsoon reached Kerala'                  -> ' early'
'The monsoon reached Kerala early'            -> ' this'
'The monsoon reached Kerala early this'       -> ' year'
```

Nobody labelled anything here. A web crawl with trillions of tokens gives trillions of such pairs. The causal mask lets the model learn all of them from one forward pass over the sentence.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta pretrained Llama 3 on over 15 trillion tokens of public data and released the weights. Thousands of teams then fine-tuned those checkpoints for their own tasks without paying for pretraining. The same pattern holds for BERT T5 and many vision models such as ImageNet pretrained ResNets.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete mini pretraining run. It builds a tiny GPT-2 style model with random weights trains it with next token prediction on a small repeated corpus and saves the checkpoint. Real pretraining uses the same loop on billions of tokens.

```python
import torch
from transformers import AutoTokenizer, GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")

corpus = [
    "The train leaves Mumbai at six in the morning.",
    "The train reaches Pune before nine in the morning.",
    "The bus leaves Delhi at seven in the evening.",
    "The bus reaches Jaipur before midnight.",
] * 8

config = GPT2Config(vocab_size=tokenizer.vocab_size, n_positions=64,
                    n_embd=64, n_layer=2, n_head=4)
model = GPT2LMHeadModel(config)
print(f"Parameters: {sum(p.numel() for p in model.parameters()):,}")

tokenizer.pad_token = tokenizer.eos_token
batch = tokenizer(corpus, return_tensors="pt", padding=True)
labels = batch["input_ids"].clone()
labels[batch["attention_mask"] == 0] = -100

optimizer = torch.optim.AdamW(model.parameters(), lr=3e-3)
model.train()
for step in range(1, 61):
    loss = model(**batch, labels=labels).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    if step in (1, 20, 40, 60):
        print(f"step {step:2d}  loss {loss.item():.2f}")

model.eval()
prompt = tokenizer("The train leaves", return_tensors="pt")
out = model.generate(**prompt, max_new_tokens=7, do_sample=False,
                     pad_token_id=tokenizer.eos_token_id)
print(tokenizer.decode(out[0], skip_special_tokens=True))

model.save_pretrained("tiny-pretrained")
tokenizer.save_pretrained("tiny-pretrained")
```

```text
Parameters: 3,320,640
step  1  loss 10.86
step 20  loss 4.52
step 40  loss 0.92
step 60  loss 0.37
The train leaves Mumbai at six in the morning.
```

### 7.2 Code explanation

- GPT2Config defines a tiny model with 2 layers and a 64 dimension hidden size. GPT2LMHeadModel(config) creates it with random weights.
- Most of the 3.3 million parameters are in the token embedding because the GPT-2 vocabulary has 50,257 tokens.
- Passing labels equal to the input ids gives the next token loss. The model shifts labels internally. Padding positions are set to -100 so they are ignored.
- The loss starts near log of the vocabulary size and falls as the model learns the corpus.
- This tiny model only memorises four sentences. Real pretraining sees each token roughly once across a huge corpus so the model learns general patterns instead of memorising.
- save_pretrained writes the weights and config so the checkpoint can be loaded later with from_pretrained just like any Hub model.

### 7.3 Best coding practices

- Start from an existing pretrained checkpoint unless you have a strong reason and the compute to pretrain.
- Match the checkpoint to your data. A multilingual or Indic model suits Hindi text better than an English-only one.
- Read the model card for training data size license and knowledge cutoff before choosing a checkpoint.
- Keep the exact checkpoint name and revision in your config so results are reproducible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides from_pretrained for thousands of pretrained checkpoints.
- The Hugging Face Hub hosts checkpoints with model cards that describe training data and limits.
- Hugging Face datasets with streaming lets you work with corpora that do not fit on disk.

### 8.2 Frameworks

Large pretraining runs use PyTorch with distributed training tools such as FSDP DeepSpeed or Megatron-LM to split the model and data across many GPUs.

### 8.3 Tools

Data tools handle cleaning and deduplication. Public pretraining datasets include C4 The Pile and FineWeb. Tokenizer libraries such as Hugging Face tokenizers and SentencePiece train a vocabulary on the corpus.

### 8.4 When to use each

Use an existing pretrained checkpoint for almost every practical task. Consider continued pretraining on your domain text when the domain is very different. Pretrain from scratch only with unique data at large scale and a large compute budget.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives broad reusable knowledge from cheap unlabelled data.
- Lets fine-tuning in the next lesson reach good accuracy with little labelled data.
- One expensive run serves thousands of downstream uses.

### 9.2 Drawbacks

- Pretraining from scratch needs huge compute and data.
- The model's knowledge stops at the date its data was collected.
- Biases errors and toxic content in web data can be learned by the model.
- A base model only continues text and needs further training to follow instructions.

### 9.3 Trade-offs

Pretraining costs a lot once and then the cost is shared across every task that reuses the checkpoint. This is why a few organisations pretrain and most others adapt.

### 9.4 Common mistakes

- Pretraining from scratch when an existing checkpoint would work as well.
- Choosing a checkpoint whose language or domain does not match your data.
- Using a base model where an instruction-tuned model is needed.
- Ignoring the license of a pretrained checkpoint.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to start from an existing pretrained checkpoint. Organisations with unique data sometimes run continued pretraining on domain text before fine-tuning.

### 10.2 Optimization techniques

Pick the checkpoint size and training data that fit your task and serving budget. A smaller model trained on more tokens can match a larger undertrained one at lower serving cost.

### 10.3 Performance recommendations

Evaluate several candidate checkpoints on a small sample of your real data before committing to one for fine-tuning.

---

## 11. Real Company Usage

### 11.1 Google

Google pretrained BERT and T5 and released the weights. T5 came with the C4 dataset of cleaned web text.

### 11.2 OpenAI

OpenAI's GPT-3 paper described pretraining a 175 billion parameter model on about 300 billion tokens.

### 11.3 Meta

Meta released Llama models and said Llama 3 was pretrained on over 15 trillion tokens.

### 11.4 Hugging Face

Hugging Face released FineWeb in 2024 an open pretraining dataset of about 15 trillion tokens from filtered web crawls along with notes on how it was cleaned.

### 11.5 EleutherAI

EleutherAI released The Pile in 2020 an 825 GB open dataset for pretraining and trained open models such as GPT-NeoX and Pythia on it.

### 11.6 AI4Bharat

AI4Bharat built IndicCorp a large corpus of Indian language text and pretrained IndicBERT on it so Indian language tasks could start from a suitable checkpoint.

### 11.7 Production architecture

In production a team picks a pretrained checkpoint records its exact name and revision fine-tunes it and serves the result. Pretraining itself stays with the labs that publish checkpoints.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Show the value of pretraining by comparing a pretrained model with a randomly initialised copy on a small classification task.

### 12.2 Step-by-step implementation

1. Load distilbert-base-uncased with AutoModelForSequenceClassification.
2. Create a second model from the same config with random weights using AutoModelForSequenceClassification.from_config.
3. Fine-tune both on the same 1,000 labelled sentiment examples for the same number of steps.
4. Compare test accuracy and training curves.
5. Write down how much labelled data the random model would need to catch up.

### 12.3 Production-ready approach

A production-ready approach picks a well-documented pretrained checkpoint records its revision and moves straight to fine-tuning in the next lesson.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading a checkpoint with the wrong model class so some weights are silently newly initialised. Read the loading warnings. Another is pairing a model with a tokenizer from a different checkpoint.

### 13.2 Debugging techniques

If a pretrained model performs poorly even after fine-tuning check whether its pretraining language and domain match your data. Try a checkpoint pretrained on closer data.

### 13.3 Monitoring

Before committing check the checkpoint's perplexity or zero-shot accuracy on a sample of your data. This quickly shows whether its pretraining suits your domain.

### 13.4 Logging

Log the checkpoint name revision and license used as the starting point for every fine-tuned model.

### 13.5 Security

Download checkpoints only from trusted sources. Prefer the safetensors format because older pickle based weight files can run arbitrary code when loaded.

### 13.6 Cost optimization

Reusing a pretrained checkpoint avoids the very large cost of pretraining. Continued pretraining on domain text costs far less than starting from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Pretraining trains a model on huge unlabelled data with a self-supervised objective.
- Different families use next token prediction masked language modelling span corruption denoising or contrastive objectives.
- Most teams reuse existing pretrained checkpoints rather than pretraining from scratch.

### 14.2 Important points to remember

- Pretraining is usually the most compute-intensive stage and compute is roughly 6 times parameters times tokens.
- A pretrained model's knowledge is limited to its data and cutoff date.
- The next lesson covers fine-tuning which adapts this broad knowledge to a specific task.

### 14.3 Quick revision

Pretraining trains a model on huge general data to build broad reusable knowledge providing the strong starting point that virtually every modern language model relies on. The next lesson covers fine-tuning the process of adapting this broad pretrained knowledge to a specific task.

