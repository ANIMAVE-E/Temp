# Self-Improvement Loops

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/self-improvement-loops

The previous lesson covered long context fine-tuning which stretches the context window of a model. This lesson closes the Advanced Topics module with self-improvement loops. Here a model writes its own training examples. A filter keeps only the good ones. The model is fine-tuned on those and the cycle repeats with the improved model.

![A model generating its own training examples with the best examples filtered and used to fine-tune again improving itself across multiple iterations](../images/self-improvement-loops/1785875455836-338850135.png)

*A self-improvement loop: generate candidates then filter them then fine-tune on the survivors and repeat.*

---

## 1. Introduction

### 1.1 What is it?

A self-improvement loop is a training cycle in which the model itself produces candidate answers for a set of prompts. A checker scores or verifies every candidate. Only the candidates that pass become new fine-tuning data. The fine-tuned model then produces the next round of candidates.

You will see the same idea under several names in papers. STaR (Self-Taught Reasoner) applies it to reasoning chains. Expert iteration and rejection sampling fine-tuning describe the same sample then filter then train pattern. ReST and ReST-EM from Google DeepMind frame it as a grow step and an improve step.

### 1.2 Why does it exist?

Human labelled data is slow and costly to collect. For many tasks it is much easier to check an answer than to write a perfect one. A unit test can check generated code. An answer key can check a maths solution. A reward model can score a chat reply. Self-improvement loops exploit this gap. The model samples many attempts and the checker turns the rare good attempts into fresh training signal.

### 1.3 Why should you learn it?

Modern reasoning models lean on this pattern heavily. Meta used rejection sampling fine-tuning when building Llama 2 chat. The DeepSeek-R1 report describes collecting hundreds of thousands of reasoning samples through rejection sampling before a final round of supervised fine-tuning. If you fine-tune models for code or maths or SQL you will very likely build a small version of this loop yourself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a JEE aspirant with a big book of practice problems and an answer key. She attempts each problem several times. She checks every attempt against the key. She keeps notes only on the methods that reached the right answer and revises those notes before the next round. Over a few rounds she solves harder problems more often. The answer key is the verifier. Her notes are the filtered training data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Bengaluru fine-tunes a model that turns plain English questions into SQL for its analytics database. Writing thousands of question and SQL pairs by hand costs weeks of analyst time. The team can instead let the model propose several SQL queries per question. It runs each query on a test copy of the database and keeps only queries whose result matches a trusted answer. These verified pairs become the next training set.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Constitutional AI covered in an earlier module introduced self-critique reducing human labeling need. Self-improvement loops extend that same idea into a full repeatable cycle of generation filtering and retraining.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-generated data | Training examples produced by the model itself rather than written by humans |
| Verifier | An exact checker such as unit tests or an answer key that says pass or fail |
| Reward model | A learned model that gives a quality score when no exact checker exists |
| Rejection sampling | Sampling many candidates and throwing away those that fail the filter |
| Iteration | One complete cycle of generation and filtering and retraining |
| Acceptance rate | The share of sampled candidates that pass the filter in a round |
| Model collapse | Loss of diversity and quality when a model keeps training on its own unfiltered output |

### 3.2 Fundamental principles

Static fine-tuning uses one fixed dataset for one training run. A self-improvement loop feeds filtered model output back into training and repeats.

Two conditions decide whether the loop helps. First the model must already solve some prompts some of the time. If it never produces a correct answer there is nothing to keep. Second the filter must be more reliable than the model. The loop can only be as good as its checker because the checker decides what the model learns.

![Static fine-tuning using one fixed dataset for one training pass compared with a self-improvement loop feeding the model's own output back into further training](../images/self-improvement-loops/1785875457850-696481866.png)

*This comparison is exactly why self-improvement loops represent a fundamentally different iterative approach compared to standard one-time fine-tuning.*

### 3.3 Important components

- Generator: the current model sampling several answers per prompt at a temperature above zero so the candidates differ.
- Filter: an exact verifier or a reward model or a judge model that decides which candidates are kept.
- Data mixer: combines the kept samples with the original human data so the model does not drift away from it.
- Trainer: an ordinary supervised fine-tuning run on the mixed data and often a LoRA adapter to keep each round cheap.
- Evaluator: a held-out test set that the loop never trains on and that decides whether the new model replaces the old one.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a set of prompts that have a way to check answers.
> - The current model samples several candidate answers for each prompt.
> - The filter scores every candidate and keeps the ones that pass.
> - The kept answers are mixed with the original training data.
> - The model is fine-tuned on this mix.
> - The new model is evaluated on a held-out set and replaces the old one only if it scores higher.
> - The cycle repeats until the held-out score stops improving.

### 4.2 Internal processing

Training on filtered samples has a neat interpretation. Fine-tuning with cross-entropy on an accepted answer pushes up the probability of that answer. Rejected answers get no update. Averaged over many samples this is the same as a simple policy gradient where the reward is one for a pass and zero for a fail. ReST-EM describes it as expectation maximisation: the sampling and filtering step estimates good outputs and the training step fits the model to them.

This also explains the main risk. Whatever the filter accepts gets reinforced. A filter that wrongly accepts a common mistake will teach that mistake faster with every round.

![The model generating many candidate responses best selected using a quality filter used as new training data model fine-tuned again](../images/self-improvement-loops/1785875459470-307690223.png)

*This flow is exactly how a self-improvement loop turns a model's own generation capability into a source of further training signal.*

### 4.3 Data flow

The filter is the heart of the loop. Common choices from most reliable to least reliable:

- Exact verifiers: unit tests for code and answer matching for maths and query execution for SQL.
- Self-consistency: sample many answers and keep reasoning chains whose final answer matches the majority vote.
- Reward model scores: covered in an earlier module and useful for open-ended chat where no exact check exists.
- Self-critique or LLM-as-judge: the model or a stronger model grades the candidate against written rules similar to Constitutional AI.

![Common ways to select good self-generated examples including reward model scoring covered earlier and self-critique similar to Constitutional AI](../images/self-improvement-loops/1785875461729-764148026.png)

*This is exactly the kind of filtering mechanism that determines whether a self-improvement loop produces genuinely better or just more training data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base fine-tuned model generates and filters its own training examples producing an improved model trained on its own best self-generated data with the cycle repeating to iteratively improve the model.

![A base fine-tuned model generating and filtering its own training examples improved model trained on best self-generated data cycle repeating](../images/self-improvement-loops/1785875463300-202780336.png)

*This end-to-end view is exactly how a self-improvement loop structures repeated cycles of generation filtering and retraining.*

### 5.2 Component interaction

- The generator and filter run as a batch job. Fast inference servers such as vLLM keep sampling cheap because each prompt needs several candidates.
- This loop connects directly to Constitutional AI and reward models from earlier modules since they are the usual filters when no exact verifier exists.
- It also connects to synthetic data generation from earlier in this course. Self-generated training data is one specific form of synthetic data with a quality gate on top.
- The evaluator connects to the retraining pipelines lesson in the Production Fine-Tuning module because each round should pass the same promotion checks as any other retrain.

### 5.3 Scalability considerations

Sampling dominates the cost. With eight samples per prompt and ten thousand prompts one round already means eighty thousand generations. Watch the acceptance rate. Easy prompts are accepted every time and add little new signal. Prompts where nothing is accepted add nothing at all. Many teams therefore keep prompts of middle difficulty and give hard prompts a hint or the reference answer so the model can produce a correct rationale. STaR calls this trick rationalisation.

### 5.4 Where it fits in production

Production teams exploring self-improvement loops typically combine them carefully with human oversight and evaluation rather than running them fully unsupervised.

---

## 6. Examples

### 6.1 Beginner example

Arithmetic with an answer key is the smallest loop worth building. The toy model in section 7 starts out preferring a wrong answer. A strict checker keeps only correct samples and three or four rounds of training make the correct answer the top choice.

### 6.2 Intermediate example

Code generation with unit tests is the classic intermediate case. The model writes several versions of a function and only versions that pass the tests are kept. The snippet below shows the filter step on three hand-written candidates.

```python
candidates = [
    "def is_even(n):\n    return n % 2 == 1",
    "def is_even(n):\n    return n % 2 == 0",
    "def is_even(n):\n    return n / 2 == 0",
]
tests = [(4, True), (7, False), (0, True)]


def passes(source):
    scope = {}
    try:
        exec(source, scope)
        fn = scope["is_even"]
        return all(fn(x) == expected for x, expected in tests)
    except Exception:
        return False


accepted = [c for c in candidates if passes(c)]
print(len(accepted), "of", len(candidates), "candidates accepted")
print(accepted[0])

```

It prints the following. In a real pipeline the generated code must run inside an isolated sandbox with a time limit because the model can write anything.

```text
1 of 3 candidates accepted
def is_even(n):
    return n % 2 == 0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a SQL assistant runs one loop round per week. The model samples eight queries per question. Queries that execute and match the trusted result are kept. An analyst spot checks fifty kept examples every round. The kept data is mixed one to one with the original human pairs and the new adapter ships only if it beats the current one on a fixed held-out set.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below is a complete toy loop that you can run with only NumPy. Each arithmetic problem has four candidate answers and the model is a set of logits over them. Every round the model samples eight answers per problem. The checker keeps correct answers and the model takes a cross-entropy step toward each kept answer. The same loop runs a second time with a noisy checker that also accepts the answer that is off by one.

```python
import numpy as np

rng = np.random.default_rng(7)
problems = [(a, b) for a in range(2, 9) for b in range(3, 9)]


def candidates(a, b):
    return [a + b, a + b + 1, a + b - 1, a * b]


def verify(a, b, answer, noisy=False):
    if noisy and answer == a + b + 1:
        return True
    return answer == a + b


def softmax(x):
    e = np.exp(x - x.max())
    return e / e.sum()


def run_loop(noisy=False, iterations=4, samples=8, lr=0.3):
    logits = {p: np.array([0.2, 0.6, 0.0, 0.4]) for p in problems}
    for it in range(iterations + 1):
        accuracy = np.mean([candidates(*p)[int(np.argmax(logits[p]))] == p[0] + p[1] for p in problems])
        if it == iterations:
            print(f"final   accuracy {accuracy:.2f}")
            break
        kept = 0
        for p in problems:
            probs = softmax(logits[p])
            picks = rng.choice(4, size=samples, p=probs)
            good = [i for i in picks if verify(*p, candidates(*p)[i], noisy)]
            kept += len(good)
            for i in good:
                target = np.zeros(4)
                target[i] = 1.0
                logits[p] += lr * (target - probs)
        print(f"round {it} accuracy {accuracy:.2f} kept {kept} of {samples * len(problems)}")


print("Strict verifier")
run_loop(noisy=False)
print("Noisy verifier")
run_loop(noisy=True)

```

Running it prints:

```text
Strict verifier
round 0 accuracy 0.00 kept 80 of 336
round 1 accuracy 0.60 kept 112 of 336
round 2 accuracy 0.93 kept 176 of 336
round 3 accuracy 0.98 kept 216 of 336
final   accuracy 1.00
Noisy verifier
round 0 accuracy 0.00 kept 202 of 336
round 1 accuracy 0.24 kept 226 of 336
round 2 accuracy 0.19 kept 272 of 336
round 3 accuracy 0.26 kept 279 of 336
final   accuracy 0.26
```

### 7.2 Code explanation

- candidates lists four possible answers for a problem. Only one of them is correct.
- The starting logits favour the off by one answer so greedy accuracy begins at zero just like a weak base model.
- Each round samples eight answers per problem with rng.choice using the softmax probabilities.
- verify plays the role of the filter. With noisy set to True it also accepts the off by one answer.
- The update logits += lr * (target - probs) is exactly the gradient of cross-entropy loss for one kept sample which is what supervised fine-tuning does.
- With the strict checker accuracy climbs from 0.00 to 1.00 in four rounds. With the noisy checker the model learns the wrong answer and accuracy stays near 0.26 even though more samples are kept every round.

### 7.3 Best coding practices

- Use the most exact filter you can find. Unit tests and answer keys beat learned reward models.
- Keep a held-out evaluation set that the loop never samples from or trains on.
- Mix kept samples with the original human data instead of training only on model output.
- Deduplicate kept samples so easy prompts do not flood the training set.
- Include periodic human review to catch cases where the filter is reinforcing a mistake.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL: SFTTrainer for the retraining step and online trainers such as GRPOTrainer when you move from filtered SFT to full reinforcement learning.
- vLLM or SGLang: fast batched sampling for the generation step.
- PEFT: LoRA adapters so each round trains a small adapter instead of the full model.

### 8.2 Frameworks

Open source reinforcement learning frameworks such as verl and OpenRLHF run the generate and score and train steps on a GPU cluster. For a first loop a plain Python script that calls vLLM for sampling and TRL for training is enough.

### 8.3 Tools

Use an evaluation harness such as lm-evaluation-harness or your own fixed test set to score every round. Log the acceptance rate and output diversity next to accuracy so you can spot collapse early.

### 8.4 When to use each

Use a self-improvement loop when answers can be checked cheaply and reliably such as code or maths or SQL or structured extraction. For open-ended writing tasks prefer human preference data or a carefully validated reward model and keep the number of rounds small.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- They generate large amounts of training data without new human labelling.
- On checkable tasks they often beat training on human-written answers alone. ReST-EM reported this for maths and code.
- Each round can target the prompts where the model is currently weakest.

### 9.2 Drawbacks

- Without a reliable filter the loop reinforces the model's own mistakes as the toy noisy run shows.
- Repeated training on its own output can shrink diversity. Research on model collapse published in Nature in 2024 showed quality degrading when models train on recursively generated data.
- A model can learn to game a learned reward model and produce answers that score well but are not actually better.
- Sampling many candidates per prompt is expensive in GPU time.

### 9.3 Trade-offs

Self-improvement loops trade some reliability compared to careful human labelling for cheap and scalable training signal. The more exact the checker the more of that reliability you keep.

### 9.4 Common mistakes

- Running the loop with a weak or unvalidated filter.
- Evaluating on the same prompts used for generation so improvement looks bigger than it is.
- Training only on self-generated data and dropping the original human data.
- Running many rounds without checking output diversity.
- Skipping human spot checks across iterations.

---

## 10. Best Practices

### 10.1 Industry standards

Published systems pair the loop with strong checks. They use exact verifiers where possible and held-out evaluation for every round and human review of samples before a model ships.

### 10.2 Optimization techniques

Spend sampling budget on prompts of middle difficulty. Lower k for prompts the model already solves every time. Train a LoRA adapter per round instead of the full model. Start each round from the base model with all kept data so far rather than stacking many small fine-tunes on top of each other. ReST-EM used this restart approach to limit overfitting.

### 10.3 Performance recommendations

Track held-out accuracy and acceptance rate and diversity for every round. Stop when held-out accuracy stops rising for one or two rounds. Most published loops see the biggest gain in the first two or three rounds.

---

## 11. Real Company Usage

Google DeepMind published ReST in 2023 for machine translation and ReST-EM later that year for maths and code. ReST-EM sampled solutions from PaLM 2 and kept only those with correct final answers or passing tests then fine-tuned on them.

Google explores self-improvement and iterative refinement techniques as part of ongoing model research.

OpenAI described its o1 reasoning models in 2024 as trained with large scale reinforcement learning on chain of thought. Earlier its WebGPT work used best-of-n sampling against a reward model. Both rely on generating many attempts and favouring the good ones.

OpenAI explores self-improvement approaches building on techniques like reward modeling for ongoing model refinement.

Meta used rejection sampling fine-tuning for Llama 2 chat. The model sampled several answers per prompt and the reward model picked the best one for further fine-tuning. Meta researchers also published Self-Rewarding Language Models in 2024 where the model judged its own answers and was trained on the resulting preference pairs over three rounds.

### 11.4 Anthropic

Anthropic's Constitutional AI paper from 2022 had the model critique and revise its own answers against written principles. The revised answers became fine-tuning data and model generated preference labels replaced many human labels.

### 11.5 DeepSeek

The DeepSeek-R1 report from 2025 describes rejection sampling from a reinforcement learning checkpoint to collect about 600k reasoning samples. Only correct and readable samples were kept and used for supervised fine-tuning before a final reinforcement learning stage.

### 11.6 Microsoft

Microsoft Research published rStar-Math in 2025. Small models generated step by step maths solutions with tree search and a process reward model. Verified solutions trained the next round of both the policy model and the reward model across several rounds of self-evolution.

### 11.7 Production architecture

A typical production pipeline treats each loop round like any other retrain. It runs as a scheduled batch job and checks its data. It is gated by evaluation and reviewed by a human before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that runs the generate and filter and retrain cycle on arithmetic or simple coding prompts. Use the toy loop from section 7 as the starting point.

### 12.2 Step-by-step implementation

1. Run the toy loop and confirm the strict and noisy outputs match the expected output.
2. Add a held-out set of problems that the loop never trains on and print its accuracy each round.
3. Change samples from 8 to 2 and to 32 and note how the acceptance rate and speed of learning change.
4. Replace the arithmetic problems with small coding tasks and use the unit test filter from section 6.
5. Write down how you would swap the toy model for a real model sampled through vLLM and trained with TRL SFTTrainer.

### 12.3 Production-ready approach

A production-ready approach uses an exact or well-validated filter. It keeps a held-out set and mixes in human data. It logs acceptance rate and diversity per round and includes human review before each promotion.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a filter that quietly accepts a frequent mistake. Examples are a maths checker that compares strings and accepts 0.5 for 1/2 inconsistently or a test suite too weak to catch wrong code. The loop then amplifies the error every round.

### 13.2 Debugging techniques

When quality plateaus or drops inspect a random sample of kept examples by hand. Compare the acceptance rate with held-out accuracy. If acceptance rises while held-out accuracy falls the filter is being gamed or is too loose.

### 13.3 Monitoring

Monitor held-out accuracy and acceptance rate and the number of distinct answers per prompt for every round. Not just the final model.

### 13.4 Logging

Log the prompts and samples and filter decisions and model version for every round. This lets you trace any bad behaviour back to the round and the examples that introduced it.

### 13.5 Security

Never execute generated code outside a sandbox with time and memory limits. Review kept data for harmful or private content because the model can reproduce such text and the loop would reinforce it.

### 13.6 Cost optimization

Self-improvement loops cut the cost of new human labels but add GPU cost for sampling. Use LoRA training and smaller k for easy prompts and stop rounds early once held-out gains flatten.

---

## 14. Summary

### 14.1 Key takeaways

- A self-improvement loop samples answers from the model and keeps only those a filter accepts then fine-tunes on them and repeats.
- It works best on tasks with cheap and exact checks such as code and maths and SQL.
- The filter decides what the model learns. A loose filter teaches mistakes.
- Held-out evaluation and human data mixing and spot checks keep the loop honest.

### 14.2 Important points to remember

- Use the most exact filter available and validate it before trusting it.
- Watch acceptance rate and diversity as well as accuracy.
- Most of the gain usually comes in the first few rounds.
- The next module covers Interview and System Design Topics starting with LoRA versus QLoRA.

### 14.3 Quick revision

A self-improvement loop has a model generate answers. A filter keeps the good ones and the model trains on them over several rounds. It reduces the need for new human labels when answers can be checked reliably. The next module covers Interview and System Design Topics starting with LoRA versus QLoRA.

