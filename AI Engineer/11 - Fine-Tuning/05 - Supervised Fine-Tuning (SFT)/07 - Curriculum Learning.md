# Curriculum Learning

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/curriculum-learning

The previous lesson covered multi task fine-tuning where the question was how much of each task to show the model. This lesson covers curriculum learning where the question is when to show each example. Instead of a fully random order the model starts with easier examples and moves to harder ones as training goes on.

![Easy examples then medium examples then hard examples presented in that deliberate order](../images/curriculum-learning/1785861664200-747895130.png)

*This is exactly what curriculum learning does: it presents training examples in a deliberate order from easy to hard rather than randomly.*

---

## 1. Introduction

### 1.1 What is it?

Curriculum learning is a training strategy that controls the order of examples using a difficulty score. Early in training the model sees mostly easy examples. Later the harder ones are added until the model trains on the full dataset.

It has two parts. A difficulty measure decides how hard each example is. A pacing function decides how much of the dataset is available at each step. The idea was formalised by Bengio and colleagues in 2009 and has many variants since.

### 1.2 Why does it exist?

Training on very hard or very long examples before the model has learned the basics can give noisy gradients and unstable loss. A gentle start can help the model settle into a good region before it faces the hard cases. Curriculum ideas also show up in modern LLM training in a different form. Data mixtures are often changed across training stages and short contexts usually come before long ones.

### 1.3 Why should you learn it?

Curriculum learning is a deliberate exception to the shuffling rule you learned in the previous module so you must know when it is worth it. Research shows its gains are often small on clean data with a normal training budget. It helps more with limited compute or noisy data or very hard tasks. Knowing this saves you from adding complexity that does not pay off.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A JEE coaching class starts with NCERT level problems before moving to advanced multi concept problems. Students who jump straight into the hardest papers often get confused and lose confidence. Curriculum learning applies the same idea to a model: easy examples first then harder ones as competence grows.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a model to convert questions into SQL. The dataset mixes simple single table queries with five table joins and nested subqueries. Early training loss jumps around because the hard queries dominate the gradients. A curriculum that adds the joins only after the model handles single table queries gives a smoother loss curve and can reach a good score in fewer steps.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset shuffling from the previous module randomises order so no accidental pattern is learned. Curriculum learning changes the order on purpose for a stated reason and still shuffles inside each difficulty level. It is the controlled version of not shuffling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Difficulty measure | A score per example such as length or number of reasoning steps or the loss of a reference model |
| Pacing function | A rule that sets what share of the easiest data is available at each training step |
| Competence | The fraction of the dataset the model is allowed to see at a given step from 0 to 1 |
| Staged curriculum | Training in fixed stages such as short examples first then all examples |
| Self paced learning | The model's own current loss decides which examples count as easy |
| Anti curriculum | Hard examples first. Sometimes works better which is why you must test |

### 3.2 Fundamental principles

A random order gives every batch the full mix of difficulty from step one. A curriculum limits early batches to the easy part and widens the pool over time. Inside the pool examples are still sampled randomly so batches stay mixed. Two rules keep a curriculum honest. It must end with the full dataset so the model learns the hard cases. It must be compared with a random order baseline using the same compute because the benefit is not guaranteed.

![Random order mixing easy and hard examples randomly compared with a curriculum presenting easy examples first and hard examples later](../images/curriculum-learning/1785861666227-122830140.png)

*This comparison is exactly what curriculum learning changes: a deliberate progression instead of random exposure to difficulty.*

### 3.3 Important components

- The difficulty measure which can be simple like token length or model based like per example loss from a reference model.
- The pacing function such as fixed stages or linear growth or a square root competence curve.
- A sampler that draws random batches only from the currently allowed pool.
- A random order baseline run with the same number of steps to prove the curriculum helps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a difficulty measure and score every example.
> - Convert scores to percentiles from easiest to hardest.
> - Choose a pacing function that starts with a small share such as 20 percent and reaches 100 percent before training ends.
> - At each step sample a random batch from the examples allowed by the current competence.
> - Train and compare with a run that uses plain shuffling.

### 4.2 Internal processing

The model and loss are unchanged. Only the sampler changes. At step t the pacing function returns a competence c. The sampler keeps the examples whose difficulty percentile is at most c and draws a random batch from them. Because the hard examples arrive later the early gradients come from a narrower and more consistent part of the data.

![Training examples ranked by difficulty presented from easiest to hardest letting the model build up skill gradually](../images/curriculum-learning/1785861668764-206133793.png)

*This flow is exactly the standard curriculum learning pattern structuring training around a deliberate progression in difficulty.*

### 4.3 Data flow

Common difficulty measures are token length and the number of reasoning steps or tables in a SQL query. Others are human assigned levels and the loss of a reference model on each example. Length is cheap but only a rough proxy. Reference model loss tracks real difficulty better but costs one forward pass over the dataset.

![Difficulty signals including example length or complexity the model's own confidence and human judged difficulty](../images/curriculum-learning/1785861671995-981836535.png)

*These are exactly some of the common ways difficulty gets estimated when building a curriculum for training.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full dataset goes through curriculum ordering producing an easy to hard sequence with training proceeding through that curriculum.

![A full dataset going through curriculum ordering producing an easy to hard sequence training proceeding through it](../images/curriculum-learning/1785861675348-489199245.png)

*This end-to-end view is exactly how curriculum learning fits within the broader supervised fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the SFT training pipeline which puts all of this module's steps together into one run.
- This connects to dataset shuffling in the previous module. A curriculum replaces global shuffling with shuffling inside difficulty levels.
- It connects to multi task fine-tuning from the previous lesson since mixing rates can also change over training as a curriculum.
- It also connects to learning rate scheduling in Deep Learning Fundamentals since both shape training over time.

### 5.3 Scalability considerations

Scoring millions of examples by model loss takes a full forward pass and should be batched and cached. Length based scores cost almost nothing. In distributed training the curriculum sampler must give each GPU a different slice of the allowed pool at every step.

### 5.4 Where it fits in production

In LLM work curriculum ideas mostly appear as stages. Llama 3 pretraining increased context length in stages and annealed on high quality data at the end. In fine-tuning a team may first train on general instruction data and then on harder domain data. Example by example difficulty sorting is less common in production and should be adopted only after it beats a shuffled baseline.

---

## 6. Examples

### 6.1 Beginner example

A simple staged curriculum sorts examples into length buckets. Stage one trains on examples under 512 tokens shuffled. Stage two adds all examples and shuffles again. This also has a practical benefit because short batches are cheaper so early steps run faster.

### 6.2 Intermediate example

A better difficulty signal is the loss of a reference model on each example. Higher loss means the example is harder for that model. The function below computes mean per token loss for each text. It needs to download a small model so treat it as a template. Note that a very high loss can also mean a noisy or wrong label so inspect the hardest examples before trusting them.

```python
import torch
import torch.nn.functional as F
from transformers import AutoModelForCausalLM, AutoTokenizer


@torch.no_grad()
def per_example_loss(model, tokenizer, texts):
    batch = tokenizer(texts, return_tensors="pt", padding=True)
    logits = model(**batch).logits[:, :-1]
    targets = batch["input_ids"][:, 1:]
    mask = batch["attention_mask"][:, 1:].float()
    loss = F.cross_entropy(logits.transpose(1, 2), targets, reduction="none")
    return ((loss * mask).sum(1) / mask.sum(1)).tolist()


if __name__ == "__main__":
    name = "Qwen/Qwen2.5-0.5B"
    tokenizer = AutoTokenizer.from_pretrained(name)
    model = AutoModelForCausalLM.from_pretrained(name).eval()
    texts = ["Q: 2 + 2? A: 4", "Q: Explain GST input tax credit reversal under Rule 42. A: ..."]
    for text, loss in sorted(zip(texts, per_example_loss(model, tokenizer, texts)), key=lambda x: x[1]):
        print(f"{loss:.2f}  {text}")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning a text to SQL model scores each example by the number of tables and nested clauses in its SQL. They use a square root pacing function that starts with the easiest 20 percent. They run the curriculum and a shuffled baseline with the same step count. The curriculum reaches the baseline's final accuracy earlier and ends slightly higher so they keep it. They log both runs so the choice can be re-checked when the data changes.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below implements a competence based curriculum sampler with the square root pacing function from Platanios and colleagues. Difficulty is token length here. The output shows the allowed pool growing from 20 percent to 100 percent of the data while batches stay random inside the pool.

```python
import math
import random


def competence(step, total_steps, c0=0.2):
    return min(1.0, math.sqrt(step * (1 - c0 ** 2) / total_steps + c0 ** 2))


def difficulty_percentiles(examples, score):
    order = sorted(range(len(examples)), key=lambda i: score(examples[i]))
    pct = [0.0] * len(examples)
    for rank, i in enumerate(order):
        pct[i] = (rank + 1) / len(examples)
    return pct


def curriculum_batches(examples, score, total_steps, batch_size, seed=0):
    rng = random.Random(seed)
    pct = difficulty_percentiles(examples, score)
    for step in range(total_steps):
        c = competence(step, total_steps - 1)
        pool = [i for i, p in enumerate(pct) if p <= c]
        yield step, c, len(pool), rng.sample(pool, batch_size)


if __name__ == "__main__":
    rng = random.Random(42)
    examples = [{"id": i, "tokens": rng.randint(20, 2000)} for i in range(1000)]
    score = lambda ex: ex["tokens"]

    for step, c, pool, batch in curriculum_batches(examples, score, total_steps=1000, batch_size=8):
        if step in (0, 100, 250, 500, 999):
            longest = max(examples[i]["tokens"] for i in batch)
            print(f"step {step:4d} competence {c:.2f} pool {pool:4d} examples | longest in batch {longest} tokens")

# Output:
# step    0 competence 0.20 pool  200 examples | longest in batch 325 tokens
# step  100 competence 0.37 pool  368 examples | longest in batch 486 tokens
# step  250 competence 0.53 pool  529 examples | longest in batch 1055 tokens
# step  500 competence 0.72 pool  721 examples | longest in batch 1241 tokens
# step  999 competence 1.00 pool 1000 examples | longest in batch 1901 tokens
```

### 7.2 Code explanation

- competence returns sqrt(t(1 - c0^2)/T + c0^2) capped at 1. It starts at c0 = 0.2 and grows quickly at first then more slowly.
- difficulty_percentiles ranks examples by score and turns rank into a percentile so any difficulty measure can be plugged in.
- curriculum_batches keeps only examples whose percentile is at most the current competence and samples a random batch from them.
- At step 0 only the easiest 200 examples are allowed so the longest example in the batch is 325 tokens. By the last step all 1,000 are allowed.
- Swap score for a reference model loss or a human difficulty level to try other curricula.

### 7.3 Best coding practices

- Shuffle inside the allowed pool. Never feed examples in strict sorted order.
- Make sure competence reaches 1 well before training ends so the model trains on the hardest data.
- Turn off the trainer's default random sampler when you plug in your own. In Transformers set train_sampling_strategy="sequential" or override the sampler.
- Run a shuffled baseline with the same steps and compare final metrics.
- Log the difficulty measure and pacing parameters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plain PyTorch samplers where a custom Sampler or IterableDataset is usually all a curriculum needs.
- Hugging Face Datasets for sorting and filtering and bucketing examples by a score column.
- DeepSpeed which includes a data efficiency library with curriculum learning by sequence length or custom metrics.
- Hugging Face Transformers where you can override the trainer's sampler or run training in stages.

### 8.2 Frameworks

Most fine-tuning frameworks do not turn on curriculum learning by default. The simplest route is staged training: train on an easy subset for a fixed number of steps then continue from that checkpoint on the full shuffled data.

### 8.3 Tools

Experiment trackers such as Weights and Biases or MLflow let you overlay the loss curves of the curriculum run and the shuffled baseline. Compare evaluation metrics at equal step counts not just at the end.

### 8.4 When to use each

Use staged training for a quick and low risk test. Use a competence sampler when you want smooth growth. Use model loss as the difficulty measure when length does not reflect real difficulty. Stick with plain shuffling if neither clearly beats it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can make early training more stable for hard tasks.
- Can reach a target score in fewer steps which matters on a tight compute budget.
- Short example first stages also make early steps cheaper.
- Model loss scores double as a tool to find noisy or mislabelled examples.

### 9.2 Drawbacks

- Gains are often small or absent on clean data with enough compute.
- A bad difficulty measure can make results worse.
- Adds hyperparameters such as starting competence and pacing speed.
- If the full data is reached too late the model undertrains on hard cases.

### 9.3 Trade-offs

Curriculum learning trades extra design and tuning for possible gains in stability and speed. A 2021 study by Wu and Dyer and Neyshabur found curricula helped mainly with limited training time or noisy labels and gave little benefit in the standard setting. Treat it as an experiment not a default.

### 9.4 Common mistakes

- Training in strict sorted order with no shuffling inside levels.
- Never reaching the hardest examples or reaching them too late.
- Using length as difficulty when length has little to do with how hard the task is.
- Forgetting that the trainer still shuffles so the curriculum is silently ignored.
- Adopting a curriculum without a shuffled baseline.

---

## 10. Best Practices

### 10.1 Industry standards

The accepted practice is to treat curriculum learning as an experiment. Teams keep a shuffled baseline and use stages or a pacing function that reaches the full data early enough. They keep the curriculum only when it wins on held out metrics.

### 10.2 Optimization techniques

Start with a simple two stage curriculum. If it helps try a smooth competence function and a model loss difficulty score. Combine it with learning rate warmup carefully since both change early training.

### 10.3 Performance recommendations

Compare runs at equal compute. Check per difficulty bucket scores on the validation set to see whether the hard cases actually improved.

---

## 11. Real Company Usage

### 11.1 Google

Researchers at Google co-authored the 2021 ICLR paper When Do Curricula Work which tested many curricula and found clear benefits mainly with limited compute or noisy data.

### 11.2 Montreal (Bengio et al.)

The 2009 Curriculum Learning paper by Bengio and colleagues introduced the idea and showed faster training on shape recognition and language modelling tasks.

### 11.3 Meta

Meta's Llama 3 paper describes staged pretraining. Context length was increased step by step and the final stage annealed on a smaller set of high quality data. This is a curriculum at the level of training stages.

### 11.4 Carnegie Mellon

Platanios and colleagues at Carnegie Mellon proposed competence based curriculum learning for neural machine translation with the square root pacing function used in section 7.

### 11.5 Stanford

Kumar and Packer and Koller at Stanford introduced self paced learning in 2010 where the model's own loss decides which examples are easy enough to use.

### 11.6 Microsoft

Microsoft's DeepSpeed library includes curriculum learning support in its data efficiency features such as starting with shorter sequences and increasing length during training.

### 11.7 Production architecture

A typical production setup uses plain shuffling by default. When a team adopts a curriculum it is usually staged and lives in the training config with its difficulty measure and stage lengths logged next to the baseline it beat.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a curriculum experiment and decide with data whether it helps.

### 12.2 Step-by-step implementation

1. Pick a dataset where difficulty is visible such as text to SQL or maths word problems.
2. Score each example with length and with a second measure such as number of steps.
3. Use the sampler from section 7 to build a curriculum run and keep a shuffled baseline with the same steps.
4. Train both and plot validation scores at equal steps.
5. Break down the final scores by difficulty bucket.
6. Write a one line verdict: keep the curriculum or drop it.

### 12.3 Production-ready approach

A production ready approach keeps the curriculum in config and logs the difficulty scores and pacing. It always has a shuffled baseline and the curriculum is removed if a later data version makes it useless.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a curriculum that never takes effect because the trainer still applies its own random sampler. Another is a pacing function that reaches full data only at the very end so hard examples are barely trained.

### 13.2 Debugging techniques

Log the difficulty percentile of every batch and plot it over steps. It should rise as planned. If the curriculum hurts look at the hardest examples. They are often noisy or mislabelled rather than truly hard.

### 13.3 Monitoring

Track loss for each difficulty bucket separately on the validation set. A good curriculum improves easy buckets early and hard buckets later without leaving them behind.

### 13.4 Logging

Log the difficulty measure and pacing parameters and seed and the baseline run ID for every curriculum run.

### 13.5 Security

Difficulty scores from a reference model can reveal which records are unusual. Keep these score files under the same access rules as the training data.

### 13.6 Cost optimization

A curriculum that reaches a target score in fewer steps saves GPU hours. Scoring by length is free while scoring by model loss costs one pass and should be cached and reused.

---

## 14. Summary

### 14.1 Key takeaways

- Curriculum learning orders training from easier to harder using a difficulty measure and a pacing function.
- Batches are still random inside the currently allowed pool.
- Gains are not guaranteed and are largest with limited compute or noisy data.
- Always compare with a shuffled baseline at equal compute.

### 14.2 Important points to remember

- Make sure the trainer does not override your sampler.
- Reach the full dataset well before training ends.
- Staged training is the simplest curriculum.
- The next lesson covers the SFT training pipeline which brings this module together.

### 14.3 Quick revision

Curriculum learning shows easier examples first and widens to the full dataset over training using a difficulty measure and a pacing function. It can improve stability and speed but must beat a shuffled baseline to be worth keeping. The next lesson covers the SFT training pipeline which brings this module together.

