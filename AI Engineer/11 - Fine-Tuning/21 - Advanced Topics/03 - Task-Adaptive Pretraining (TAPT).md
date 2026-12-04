# Task-Adaptive Pretraining (TAPT)

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/task-adaptive-pretraining-tapt

The previous lesson covered domain-adaptive pretraining on a broad domain. This lesson covers task-adaptive pretraining or TAPT. It is a much narrower form of continued pretraining that trains only on the unlabelled inputs of one target task.

![A base or DAPT-enhanced model going through continued pretraining on the specific task's own unlabeled data becoming deeply familiar with that exact task distribution](../images/task-adaptive-pretraining-tapt/1785875037330-862348282.png)

*This is exactly what task-adaptive pretraining does: it continues pretraining exclusively on a specific task's own unlabeled data making the model deeply familiar with that exact task's distribution.*

---

## 1. Introduction

### 1.1 What is it?

Task-adaptive pretraining continues pretraining a model on the unlabelled text of one target task. For a ticket classifier that means the ticket texts themselves without their labels. It uses the same language modeling objective as pretraining and comes right before fine-tuning on the labelled examples.

### 1.2 Why does it exist?

TAPT exists because even after domain-adaptive pretraining a model may still benefit from adapting specifically to the exact data distribution of one particular downstream task.

### 1.3 Why should you learn it?

TAPT is cheap. The task corpus is often only thousands of documents so it runs in minutes on one GPU. In the Don't Stop Pretraining paper it gave clear gains over plain RoBERTa on most tasks and was often close to DAPT at a tiny fraction of the cost.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cardiologist who further specializes specifically in treating one particular heart condition develops even deeper expertise than their general cardiology training alone provided. TAPT gives a model this same kind of narrow task-specific specialization.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company has 2,000 support tickets labelled by category and 2 lakh unlabelled tickets from the last year. The tickets are full of short forms and support phrases like money debited and order stuck. TAPT on all 2 lakh ticket texts teaches the model this style before the 2,000 labelled tickets are used for fine-tuning.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> DAPT covered in the previous lesson focuses on a broad domain. TAPT instead focuses even more narrowly on the exact task at hand often providing an additional performance boost.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TAPT | Task-Adaptive Pretraining continued pretraining focused on one specific task's data |
| Task distribution | The particular style vocabulary and patterns specific to one target task |
| Unlabeled task data | The raw text associated with a task without the labels used for fine-tuning |

### 3.2 Fundamental principles

DAPT uses a large corpus from the whole domain. TAPT uses a small corpus that is drawn from exactly the same distribution as the task. Because the data is small TAPT usually runs for many epochs. The original paper used 100 epochs with fresh random masks each epoch so the model never sees the same masked copy twice.

![DAPT focusing on a broad general domain compared with TAPT focusing narrowly on one specific task's own data](../images/task-adaptive-pretraining-tapt/1785875039354-619872092.png)

*This comparison is exactly why TAPT and DAPT are often used together each addressing a different level of specialization.*

### 3.3 Important components

- Unlabeled task data covered in this lesson as the specific text TAPT trains on.
- The task distribution covered here as what TAPT adapts the model to match closely.
- DAPT covered in the previous lesson as a complementary broader-scope technique often combined with TAPT.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect the unlabeled text specific to the target task.
> - Continue pretraining the model exclusively on that task data.
> - The model adapts to the precise style and distribution of that task.
> - The result is an improved starting point for fine-tuning on that specific task.

### 4.2 Internal processing

Internally TAPT is masked language modeling for encoder models like BERT and RoBERTa or next token prediction for decoder models. Each epoch the collator masks a new random 15 percent of tokens and the model learns to fill them from context. This tunes the embeddings and attention patterns to the words and phrasing of the task before any label is seen.

![Unlabeled task text collected model continuing pretraining exclusively on that data adapting to the precise task style and distribution](../images/task-adaptive-pretraining-tapt/1785875040953-856961083.png)

*This flow is exactly how TAPT prepares a model with narrow precise familiarity with one specific task's data.*

### 4.3 Data flow

In the Don't Stop Pretraining experiments TAPT alone was competitive with DAPT on several tasks and beat it on some. Running DAPT first and then TAPT gave the best results on all tasks. TAPT wins on cost because it needs only the task's own text. DAPT wins when the task data is very small and broad domain knowledge matters.

![TAPT outperforming DAPT alone by matching the exact data distribution of the target task and requiring far less data than broad domain pretraining](../images/task-adaptive-pretraining-tapt/1785875042751-734045743.png)

*This is exactly why TAPT is such an efficient high-value technique when the target task is well defined.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model plus the target task's own unlabeled data has task-adaptive pretraining applied narrowly to that task producing a model deeply attuned to the task's exact distribution fine-tuned for strong performance on that specific task.

![A model plus the target task's own unlabeled data with TAPT applied narrowly model deeply attuned to the task's exact distribution fine-tuned for strong performance](../images/task-adaptive-pretraining-tapt/1785875044521-551933399.png)

*This end-to-end view is exactly how TAPT fits as a final focused preparation step before fine-tuning on a specific task.*

### 5.2 Component interaction

- The next lesson covers mixture-of-experts fine-tuning adapting a model with specialized sub-networks.
- This connects directly to domain-adaptive pretraining covered in the previous lesson as a complementary broader-scope technique.
- It also connects to every task-specific fine-tuning technique covered earlier in this course that TAPT can strengthen before fine-tuning begins.

### 5.3 Scalability considerations

TAPT needs far less data and compute than DAPT. When more unlabelled task data is available it helps. The paper showed that a larger pool of unlabelled task text gave bigger gains than TAPT on the small labelled set alone. It also showed that adding domain documents retrieved as nearest neighbours of the task text (called curated TAPT) helps when the task text is small.

### 5.4 Where it fits in production

Production teams commonly apply TAPT as a low-cost high-value step immediately before fine-tuning on a well-defined specific task.

---

## 6. Examples

### 6.1 Beginner example

Run TAPT on a small BERT style model using all the review texts of a sentiment dataset including the test inputs (without labels). Then fine-tune on the labelled training reviews and compare test accuracy with and without TAPT.

### 6.2 Intermediate example

Take a model that already had DAPT on Indian legal judgments. Run TAPT on the unlabelled case summaries of a case type classification task. Then fine-tune on the labelled summaries. This is the DAPT then TAPT order that worked best in the original paper.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team runs TAPT on one year of unlabelled tickets before fine-tuning a ticket router. Because the unlabelled text is free and the run takes minutes it becomes a standard step that is repeated whenever the ticket style shifts. For example after a new product launch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but real TAPT run that works offline. It builds a word level tokenizer from eight support tickets and creates a tiny BERT model from a config. It then trains with masked language modeling for 100 epochs and compares the masked language modeling loss on the task text before and after.

```python
import torch
from tokenizers import Tokenizer, models, pre_tokenizers, trainers
from transformers import (
    BertConfig,
    BertForMaskedLM,
    DataCollatorForLanguageModeling,
    PreTrainedTokenizerFast,
)

task_texts = [
    "refund not received for order cancelled on monday",
    "upi payment failed but money debited from account",
    "delivery boy marked order delivered but i did not get it",
    "app crashes when i open the order history page",
    "wrong item delivered please arrange a return",
    "money debited twice for one order please refund",
    "otp not coming on my registered mobile number",
    "order stuck in packed status for three days",
]

raw = Tokenizer(models.WordLevel(unk_token="[UNK]"))
raw.pre_tokenizer = pre_tokenizers.Whitespace()
special = ["[PAD]", "[UNK]", "[CLS]", "[SEP]", "[MASK]"]
raw.train_from_iterator(task_texts, trainers.WordLevelTrainer(special_tokens=special))
tokenizer = PreTrainedTokenizerFast(
    tokenizer_object=raw, pad_token="[PAD]", unk_token="[UNK]",
    cls_token="[CLS]", sep_token="[SEP]", mask_token="[MASK]",
)

torch.manual_seed(0)
config = BertConfig(vocab_size=len(tokenizer), hidden_size=64, num_hidden_layers=2,
                    num_attention_heads=4, intermediate_size=128, max_position_embeddings=32)
model = BertForMaskedLM(config)
collator = DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=True, mlm_probability=0.15)
encoded = [tokenizer(t) for t in task_texts]

def eval_loss():
    torch.manual_seed(123)
    model.eval()
    with torch.no_grad():
        losses = [model(**collator(encoded)).loss.item() for _ in range(20)]
    model.train()
    return sum(losses) / len(losses)

example = collator(encoded[:1])
print("masked input:", tokenizer.decode(example["input_ids"][0]))
print(f"masked LM loss before TAPT: {eval_loss():.2f}")

optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)
for epoch in range(100):
    batch = collator(encoded)
    loss = model(**batch).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()

print(f"masked LM loss after 100 TAPT epochs: {eval_loss():.2f}")

```

```text
masked input: refund not received for order [MASK] on monday
masked LM loss before TAPT: 4.03
masked LM loss after 100 TAPT epochs: 2.68
```

### 7.2 Code explanation

- The tokenizer is trained only on the task texts with the tokenizers library and wrapped in PreTrainedTokenizerFast so the Hugging Face collator can use it.
- DataCollatorForLanguageModeling with mlm=True masks 15 percent of tokens. The first line of output shows one ticket with the word cancelled masked.
- The training loop calls the collator again every epoch so the masks change each time. This is the dynamic masking used in TAPT.
- eval_loss averages the masked language modeling loss over 20 random maskings with a fixed seed so the before and after numbers are comparable.
- The loss falls from 4.03 to 2.68 because the model has learned the wording of these tickets. In a real project you would then add a classification head and fine-tune on the labelled tickets.

### 7.3 Best coding practices

- Use the inputs of the actual task. Unlabelled test inputs may be used in TAPT because no labels are seen.
- Run many epochs on small task corpora and use dynamic masking so each epoch sees new masks.
- Start TAPT from the DAPT model when one exists and keep the learning rate modest.
- Always compare against a run without TAPT using the same fine-tuning seed so you know the gain is real.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with DataCollatorForLanguageModeling and the Trainer for both the TAPT stage and the fine-tuning stage.
- The allenai/dont-stop-pretraining repository on GitHub which has the original DAPT and TAPT scripts and settings.
- Hugging Face tokenizers for building or extending a vocabulary from task text.

### 8.2 Frameworks

TAPT is small enough that a single GPU with the Hugging Face Trainer is usually all you need. For decoder LLMs the same step can be done with LoRA in Unsloth or LLaMA-Factory using the pretraining mode on raw task text.

### 8.3 Tools

Measure the real task metric such as accuracy or macro F1 on a held out labelled set before and after TAPT. Masked language modeling loss alone only shows that the model learned the text.

### 8.4 When to use each

Use TAPT when you have task text without labels and a fixed task. Use DAPT when you need the model to serve many tasks in one domain. Use both when the domain is specialised and the task text is plentiful.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- TAPT often provides a meaningful performance boost using relatively little data.
- It is efficient and low-cost compared to broader domain pretraining approaches.

### 9.2 Drawbacks

- Its benefit is limited to the specific task it was trained on unlike broader DAPT.
- It requires access to unlabeled data specifically from the target task.

### 9.3 Trade-offs

TAPT trades broad applicability for a highly efficient targeted performance boost on one specific task.

### 9.4 Common mistakes

- Using related but not actually task-specific data missing TAPT's full potential benefit.
- Skipping TAPT when readily available unlabeled task data could have provided an easy performance gain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies TAPT using the actual unlabeled data from the target task whenever it is readily available.

### 10.2 Optimization techniques

Combine DAPT and TAPT sequentially for maximum specialization when both broad domain and narrow task data are available.

### 10.3 Performance recommendations

Evaluate the resulting model specifically on the target task to confirm TAPT provided a genuine performance improvement.

---

## 11. Real Company Usage

### 11.1 fast.ai

ULMFiT from fast.ai researchers Howard and Ruder in 2018 fine-tuned the language model on the target task text before training the classifier. TAPT is the same idea applied to transformer models.

### 11.2 Allen Institute for AI

The Don't Stop Pretraining paper from AI2 and the University of Washington named TAPT and measured it on eight classification tasks in four domains.

### 11.3 Hugging Face

The Hugging Face course and example scripts include run_mlm.py for fine-tuning a masked language model on your own text which is the standard way to run TAPT.

### 11.4 Kaggle competitions

Many winning Kaggle NLP solutions report further pretraining of the backbone on the competition's own unlabelled text before fine-tuning which is TAPT in practice.

### 11.5 Amazon

Amazon SageMaker runs Hugging Face training scripts such as run_mlm.py as managed jobs so the TAPT stage can run on the same platform as fine-tuning.

### 11.6 Microsoft

Microsoft Azure Machine Learning can run the same Hugging Face masked language modeling and fine-tuning scripts as part of one pipeline.

### 11.7 Production architecture

A typical production pipeline applies TAPT immediately before fine-tuning on a specific well-defined task whenever unlabeled task data is available.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a TAPT experiment on a public text classification dataset and measure the real gain.

### 12.2 Step-by-step implementation

1. Pick a small labelled dataset such as a sentiment or ticket dataset and keep a held out test set.
2. Fine-tune a small pretrained encoder directly and record test accuracy.
3. Run TAPT on all the dataset's texts for 50 to 100 epochs and then fine-tune with the same settings.
4. Repeat with three seeds and report the mean and spread of the accuracy difference.

### 12.3 Production-ready approach

A production-ready approach uses genuine unlabeled task data for TAPT combines it with DAPT when both are available and evaluates on the actual target task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is TAPT that overfits. With very small task text and too high a learning rate the model memorises the corpus and fine-tuning gets worse. Lower the learning rate or add curated domain text. Another bug is reusing a tokenizer that differs from the one the model was pretrained with.

### 13.2 Debugging techniques

When TAPT does not show a meaningful improvement verify the unlabeled data genuinely matches the target task's real distribution.

### 13.3 Monitoring

Monitor task-specific performance before and after TAPT to confirm it is delivering a genuine measurable benefit.

### 13.4 Logging

Log the exact unlabeled task dataset used for every TAPT run.

### 13.5 Security

Review task-specific unlabeled data for sensitive content before using it for TAPT.

### 13.6 Cost optimization

TAPT's low data and compute requirements make it one of the most cost-effective techniques for boosting task-specific performance.

---

## 14. Summary

### 14.1 Key takeaways

- TAPT continues pretraining a model exclusively on one specific task's unlabeled data.
- It often provides a meaningful performance boost with relatively little data.
- It is frequently combined with DAPT for maximum specialization.

### 14.2 Important points to remember

- Use genuine unlabeled data from the actual target task.
- Combine with DAPT when both broad and narrow specialization are valuable.
- The next lesson covers mixture-of-experts fine-tuning adapting a model with specialized sub-networks.

### 14.3 Quick revision

TAPT continues pretraining a model exclusively on one specific task's unlabeled data often providing a meaningful low-cost performance boost. The next lesson covers mixture-of-experts fine-tuning adapting a model with specialized sub-networks.

