# Multi-Task Fine-Tuning

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/multi-task-fine-tuning

The previous lesson covered task specific fine-tuning where one model is trained for one narrow job. This lesson covers multi task fine-tuning which goes the other way. One model is trained on a mixture of several tasks at once so it can handle all of them.

![Task A task B and task C examples all trained together producing one model capable at multiple tasks](../images/multi-task-fine-tuning/1785861570613-27564185.png)

*This is exactly what multi-task fine-tuning does: it trains one model across several tasks at once rather than specializing narrowly on just one.*

---

## 1. Introduction

### 1.1 What is it?

Multi task fine-tuning trains a single model on examples from several tasks in the same training run. Each example carries an instruction or task prefix that tells the model which task it is doing. For example "Route this ticket:" or "Summarise in one line:". The model learns all the tasks with one shared set of weights.

The key design decision is the mixture: how often the model sees each task during training. Get it wrong and a large task drowns out the small ones or a tiny task is repeated so often that the model memorises it.

### 1.2 Why does it exist?

Running five separate task specific models means five deployments and five monitoring setups and five retraining jobs. A single multi task model is simpler to run. There is also a learning benefit. Related tasks share skills such as reading Indian addresses or understanding banking terms so a small task can improve by training alongside a large related one. This sharing is called positive transfer.

### 1.3 Why should you learn it?

Instruction tuned models such as FLAN-T5 were built by multi task fine-tuning on hundreds or thousands of tasks. In company projects you will often need one model for several related jobs. Knowing how to mix tasks and how to prevent one task from hurting another and how to evaluate each task separately is essential.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank branch officer handles account opening and KYC checks and loan queries in one day. Skills learned in one such as reading documents carefully help in the others. But if the officer spends all training time on loans the KYC skills fade. Multi task fine-tuning has the same balance problem.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech runs separate fine-tuned models for ticket routing and call summaries and Hindi replies. Each needs its own GPU and its own pipeline. Merging them into one multi task model cuts serving cost. The team must prove that none of the three tasks got worse after merging.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Task specific fine-tuning from the previous lesson gives the best single task model but does not scale to many tasks without many models or adapters. Multi task fine-tuning is the alternative when several related tasks can share one model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Task prefix or instruction | Text at the start of each input that tells the model which task to do |
| Mixture | The combined training stream built from all task datasets |
| Mixing rate | The share of training examples drawn from each task |
| Examples proportional mixing | Sampling each task in proportion to its size often with a cap K on very large tasks |
| Temperature sampling | Sampling task i with weight n_i to the power 1/T. T greater than 1 boosts small tasks |
| Positive transfer | Training on one task improves another |
| Negative transfer or task interference | Training on one task hurts another |

### 3.2 Fundamental principles

All tasks share the same weights so each gradient step pushes the model toward whichever task the batch came from. If one task makes up 90 percent of batches the model mostly optimises for it. If a tiny task is oversampled the model sees the same few hundred examples many times and overfits. The mixing rate is therefore a real hyperparameter. Google's T5 work compared proportional and capped and temperature based mixing and found the choice clearly affected per task scores.

![Task-specific fine-tuning using one model per task compared with multi-task fine-tuning using one model across several tasks with shared learning](../images/multi-task-fine-tuning/1785861572747-931904960.png)

*This comparison is exactly the trade-off between these two approaches: narrow depth per model versus one model spanning several related needs.*

### 3.3 Important components

- Task datasets each in the same prompt and completion or messages format.
- Task prefixes or instructions so the model knows what is asked.
- The mixing strategy that sets how often each task is sampled.
- Per task validation sets so you can see each task's score on its own.
- Optionally some general instruction data in the mix to keep broad abilities.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick related tasks that should live in one model.
> - Convert every task to one shared format with a clear instruction per task.
> - Choose mixing rates such as capped proportional or temperature sampling.
> - Build the mixed and shuffled training stream.
> - Train and evaluate every task on its own validation set.
> - Compare each task with its single task baseline and adjust rates for tasks that dropped.

### 4.2 Internal processing

The model itself is unchanged. The work happens in the data loader. It samples the next example from task i with probability equal to that task's mixing rate. Batches therefore contain a blend of tasks. Because every example carries its instruction the model learns to read the instruction first and then switch behaviour.

![Several related tasks driving a combined dataset training a model on mixed data producing a model handling multiple tasks well](../images/multi-task-fine-tuning/1785861574446-959328068.png)

*This flow is exactly the standard multi-task fine-tuning pattern training on a genuinely combined dataset spanning several needs at once.*

### 4.3 Data flow

Multi task training helps most when tasks share skills. Summarising and routing the same support tickets share an understanding of ticket language. It helps least or even hurts when tasks pull in opposite directions such as one task wanting very short answers and another wanting long formal ones. That is negative transfer and only per task evaluation reveals it.

![Multi-task fine-tuning helping through shared patterns reinforcing learning and one model to maintain instead of many](../images/multi-task-fine-tuning/1785861576199-607483208.png)

*These are exactly the two main benefits that make multi-task fine-tuning worth considering over separate task-specific models.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model goes through multi-task fine-tuning using a combined dataset from several tasks producing one model serving multiple needs.

![A base model going through multi-task fine-tuning using a combined dataset from several tasks serving multiple needs](../images/multi-task-fine-tuning/1785861577776-900638525.png)

*This end-to-end view is exactly how multi-task fine-tuning fits within the broader supervised fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers curriculum learning which changes the order in which examples or tasks are shown during training.
- This builds on task specific fine-tuning from the previous lesson. Single task models are the baselines a multi task model must match.
- It connects to dataset shuffling from the previous module since the mixed stream must be shuffled across tasks.
- It also connects to the SFT training pipeline later in this module where the mixture becomes one stage of the pipeline.

### 5.3 Scalability considerations

Adding tasks grows the dataset but not the model. Very large mixtures such as FLAN with over a thousand tasks need careful capping so the largest tasks do not dominate. With many tasks a bigger model usually handles interference better than a small one.

### 5.4 Where it fits in production

In production a multi task model sits behind one endpoint. The calling code chooses the task by choosing the instruction. Each task still has its own test set and owner so a regression in one task is caught before release.

---

## 6. Examples

### 6.1 Beginner example

A simple start is one model for two related classification tasks such as intent and sentiment of the same support messages. Each example starts with its own instruction such as "Intent:" or "Sentiment:" and both are trained together.

### 6.2 Intermediate example

For three tasks of very different sizes use Hugging Face interleave_datasets with explicit probabilities. With stopping_strategy="all_exhausted" the smaller datasets are repeated until every dataset has been fully used. With "first_exhausted" the stream stops as soon as the smallest dataset runs out.

```python
from collections import Counter

from datasets import Dataset, interleave_datasets

routing = Dataset.from_dict({
    "prompt": [f"Route this ticket: refund for order {i}" for i in range(8)],
    "completion": ["refund"] * 8,
})
summary = Dataset.from_dict({
    "prompt": [f"Summarise in one line: call log {i}" for i in range(4)],
    "completion": [f"Customer asked about EMI {i}." for i in range(4)],
})
translate = Dataset.from_dict({
    "prompt": ["Translate to Hindi: Thank you", "Translate to Hindi: Good morning"],
    "completion": ["Dhanyavaad", "Suprabhat"],
})

mixed = interleave_datasets(
    [routing, summary, translate],
    probabilities=[0.5, 0.3, 0.2],
    seed=42,
    stopping_strategy="all_exhausted",
)
tasks = [p.split(":")[0].split()[0] for p in mixed["prompt"]]
print(len(mixed), dict(Counter(tasks)))
print(tasks)

# Output:
# 18 {'Summarise': 6, 'Route': 8, 'Translate': 4}
# ['Summarise', 'Route', 'Translate', 'Summarise', 'Route', 'Translate', 'Summarise', 'Summarise', 'Route', 'Route', 'Route', 'Translate', 'Summarise', 'Translate', 'Route', 'Route', 'Summarise', 'Route']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform trains one LoRA adapter on three tasks. These are ticket routing with 50,000 examples and call summaries with 5,000 and Hindi reply drafting with 500. Proportional mixing would give the Hindi task under 1 percent of steps. They use temperature sampling with T=2 and evaluate each task against its old single task model. Routing stays the same. Summaries improve slightly and Hindi drafting improves clearly because it benefits from the shared support language.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below compares four common mixing strategies for three tasks of very different sizes. Then it samples 10,000 training examples with temperature sampling and shows how many passes each task makes over its own data.

```python
import random
from collections import Counter

sizes = {"ticket_routing": 50_000, "summarisation": 5_000, "hindi_translation": 500}


def mixing_rates(sizes, method, cap=None, temperature=1.0):
    if method == "equal":
        weights = {t: 1.0 for t in sizes}
    elif method == "proportional":
        weights = {t: float(min(n, cap) if cap else n) for t, n in sizes.items()}
    elif method == "temperature":
        weights = {t: n ** (1 / temperature) for t, n in sizes.items()}
    total = sum(weights.values())
    return {t: w / total for t, w in weights.items()}


plans = {
    "proportional": mixing_rates(sizes, "proportional"),
    "capped K=10k": mixing_rates(sizes, "proportional", cap=10_000),
    "temperature T=2": mixing_rates(sizes, "temperature", temperature=2.0),
    "equal": mixing_rates(sizes, "equal"),
}

print(f"{'plan':<17}" + "".join(f"{t:>19}" for t in sizes))
for name, rates in plans.items():
    print(f"{name:<17}" + "".join(f"{rates[t]:>19.3f}" for t in sizes))

rates = plans["temperature T=2"]
rng = random.Random(0)
steps = rng.choices(list(rates), weights=list(rates.values()), k=10_000)
counts = Counter(steps)
print("\n10,000 sampled examples with T=2:")
for task, n in sizes.items():
    print(f"{task:<18} drawn {counts[task]:>5} | passes over its data {counts[task] / n:.2f}")

# Output:
# plan                  ticket_routing      summarisation  hindi_translation
# proportional                   0.901              0.090              0.009
# capped K=10k                   0.645              0.323              0.032
# temperature T=2                0.706              0.223              0.071
# equal                          0.333              0.333              0.333
#
# 10,000 sampled examples with T=2:
# ticket_routing     drawn  7064 | passes over its data 0.14
# summarisation      drawn  2259 | passes over its data 0.45
# hindi_translation  drawn   677 | passes over its data 1.35
```

### 7.2 Code explanation

- proportional follows dataset size so the 500 example task gets under 1 percent of training.
- capped K=10k limits large tasks to 10,000 examples before computing proportions. This is the examples proportional mixing with a cap used in T5.
- temperature T=2 uses the square root of each size. Small tasks are boosted without being forced to equal share.
- equal gives every task a third. The tiny task would be repeated many times and risks overfitting.
- The pass count shows the cost of boosting. With T=2 the Hindi task is seen 1.35 times while routing is seen only 0.14 times in 10,000 steps.

### 7.3 Best coding practices

- Put a clear instruction or prefix on every example.
- Choose mixing rates on purpose and log them.
- Keep a per task validation set and report each task separately.
- Watch the number of passes over small tasks to avoid memorisation.
- Shuffle the mixed stream so batches contain several tasks.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Datasets interleave_datasets and concatenate_datasets for building mixtures.
- TRL SFTTrainer which trains on the mixed dataset like any other SFT data.
- Axolotl and LLaMA-Factory which accept several datasets in one config.
- PEFT for training one LoRA adapter on the whole mixture.

### 8.2 Frameworks

Google's seqio library was built for T5 style mixtures with registered tasks and mixing rates. FLAN collections from Google are published multi task instruction mixtures that show how large mixtures are organised with templates per task.

### 8.3 Tools

Use lm-evaluation-harness or your own scripts to evaluate each task. Track per task metrics in MLflow or Weights and Biases so you can compare runs with different mixing rates.

### 8.4 When to use each

Use interleave_datasets for quick mixtures in Python. Use config based tools such as Axolotl when you manage many datasets. Use seqio style task registries only for very large research scale mixtures.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One model to deploy and monitor and retrain instead of many.
- Small tasks can improve through positive transfer from related large tasks.
- The model becomes better at following varied instructions.
- Adding a new related task can be cheaper than building a new model.

### 9.2 Drawbacks

- Negative transfer can make one task worse than its single task model.
- Mixing rates add hyperparameters that need tuning.
- Changing one task means retraining the whole model and re-testing all tasks.
- A bug in one task's data can damage the shared model.

### 9.3 Trade-offs

You trade some peak single task accuracy and extra tuning effort for simpler operations and possible transfer gains. If one task is critical and very different from the others keep it as a separate task specific model or adapter.

### 9.4 Common mistakes

- Using proportional mixing so small tasks barely appear.
- Equal mixing with a tiny task that is then memorised.
- Missing or inconsistent instructions so the model mixes up tasks.
- Reporting one average score that hides a task that got worse.
- Combining unrelated tasks with conflicting output styles.

---

## 10. Best Practices

### 10.1 Industry standards

The accepted practice is to give every task a clear instruction and use capped proportional or temperature sampling. Every task is evaluated separately and compare against single task baselines.

### 10.2 Optimization techniques

Start with temperature sampling around T=2 or a cap on large tasks. Then raise the rate of any task that falls behind its baseline and lower the rate of any small task that shows overfitting.

### 10.3 Performance recommendations

Include a slice of general instruction data in the mixture if the model must stay good at general chat. Keep tasks with conflicting styles in separate adapters.

---

## 11. Real Company Usage

### 11.1 Google (T5 and FLAN)

Google's T5 paper trained one model on many tasks using text prefixes and compared mixing strategies. The FLAN and Flan 2022 work fine-tuned models on very large task mixtures and showed strong gains on unseen tasks.

### 11.2 OpenAI

OpenAI's InstructGPT SFT data mixed many kinds of tasks such as generation and question answering and summarisation in one training set rather than training one model per task.

### 11.3 Meta

Meta's Muppet work used large scale multi task pre-finetuning on around 50 tasks before task specific fine-tuning and reported better results and sample efficiency.

### 11.4 BigScience (T0)

The BigScience T0 models were trained on a multi task mixture of prompted datasets and showed zero shot generalisation to held out tasks.

### 11.5 Allen AI

Allen AI released Super-NaturalInstructions with over 1,600 tasks and the Tulu instruction mixtures which are open multi task SFT datasets.

### 11.6 Hugging Face

Hugging Face Datasets provides interleave_datasets with sampling probabilities which is a common way to build multi task mixtures in open source projects.

### 11.7 Production architecture

A typical production setup keeps one base model and one multi task adapter for a family of related tasks. Each task has its own data owner and test set. Mixing rates are part of the versioned training config.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three task mixture and measure transfer across routing and summarisation and translation of support messages.

### 12.2 Step-by-step implementation

1. Create three small task datasets in prompt and completion format with clear instructions.
2. Compute mixing rates with the code from section 7 for proportional and capped and temperature plans.
3. Build mixtures with interleave_datasets for two plans.
4. If you have a GPU fine-tune a small model on each mixture with LoRA.
5. Evaluate every task separately and compare with a single task run.
6. Write down which task gained and which lost under each plan.

### 12.3 Production-ready approach

A production ready approach uses consistent instructions and logged mixing rates. It keeps per task test sets and owners and a release rule that no task may drop below its single task baseline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing or wrong instruction on one task's data so the model cannot tell tasks apart. Another is a mixture where one dataset was silently empty or duplicated.

### 13.2 Debugging techniques

Count examples per task in the actual training stream not just in the config. If one task regressed retrain with a higher rate for it and see whether it recovers. If it does not the task may conflict with others and belong in its own adapter.

### 13.3 Monitoring

Track each task's metric on its own live sample. One average score across tasks can hide a serious drop in a small but important task.

### 13.4 Logging

Log mixing rates and dataset versions per task and the number of passes over each task's data for every run.

### 13.5 Security

Tasks may have different data access rules. Do not mix restricted data from one task into a model that will be exposed to users of another task without checking those rules.

### 13.6 Cost optimization

One multi task model or adapter usually costs less to serve than several separate models. Training on a capped mixture also avoids wasting compute on the largest task.

---

## 14. Summary

### 14.1 Key takeaways

- Multi task fine-tuning trains one model on a mixture of tasks with a clear instruction on each example.
- Mixing rates decide how much each task is learned. Capped proportional and temperature sampling are common.
- Related tasks can help each other but conflicting tasks can interfere.
- Each task must be evaluated separately against a single task baseline.

### 14.2 Important points to remember

- Log mixing rates and watch passes over small tasks.
- Never trust one average score across tasks.
- Keep very different or critical tasks in separate adapters.
- The next lesson covers curriculum learning which orders examples or tasks deliberately during training.

### 14.3 Quick revision

Multi task fine-tuning trains one model on a weighted mixture of tasks with clear instructions and per task evaluation. It simplifies deployment and can transfer skills between related tasks when the mixture is balanced. The next lesson covers curriculum learning which orders examples or tasks deliberately during training.

