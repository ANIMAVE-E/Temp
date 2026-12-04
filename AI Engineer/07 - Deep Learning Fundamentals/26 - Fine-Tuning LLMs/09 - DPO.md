# DPO

*AI Engineer › Deep Learning Fundamentals › Fine-Tuning LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/dpo

The previous lesson covered RLHF which trains a reward model and then runs PPO against it. This lesson covers DPO which learns from the same preference pairs in a single simple training loop with no separate reward model and no reinforcement learning.

![Human preference data used to optimize a model directly with no separate reward model needed](../images/dpo/1785844192423-225620136.png)

*This is exactly what DPO does: it optimizes directly on preference data skipping the separate reward model that RLHF typically needs.*

---

## 1. Introduction

### 1.1 What is it?

DPO stands for Direct Preference Optimization. It was introduced by Rafailov and colleagues at Stanford in 2023 in the paper "Direct Preference Optimization: Your Language Model is Secretly a Reward Model". DPO takes pairs of a chosen and a rejected answer for the same prompt. It raises the probability of the chosen answer and lowers the probability of the rejected one relative to a frozen reference model using a loss that looks like binary classification.

### 1.2 Why does it exist?

The RLHF pipeline needs four models in memory many hyperparameters and an unstable RL loop. The DPO paper showed that the RLHF objective with a KL penalty has a closed form best policy. Rearranging it gives an implicit reward equal to beta times log of pi(y|x) over pi_ref(y|x). Plugging that into the Bradley-Terry loss from the previous lesson gives a loss that depends only on the policy and the reference model. So the reward model and PPO can be dropped.

### 1.3 Why should you learn it?

DPO and its variants are now one of the most common ways to do preference tuning in open models. It runs with the same tools as SFT fits on a single GPU with LoRA and is something you can realistically run on your own preference data as an AI engineer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Directly telling someone which of two outfits looks better teaches a clear lesson immediately without needing to first train a separate judge to score outfits. DPO works the same way learning directly from preference pairs without a separate reward model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants the preference-based refinement benefits of RLHF but finds the multi-stage reward model pipeline too complex to maintain. DPO solves this by training directly on preference pairs skipping the separate reward model step entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Teams with preference data such as thumbs up and thumbs down on support answers often cannot afford PPO infrastructure. Without DPO that data would mostly go unused or would only feed a reward model for reranking. DPO turns it directly into better model weights.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| DPO | Direct Preference Optimization. Training directly on chosen and rejected pairs with a classification style loss |
| Preference pair | A prompt with a chosen answer and a rejected answer |
| Policy | The model being trained. It starts as the SFT model |
| Reference model | A frozen copy of the SFT model. DPO measures every change relative to it |
| Implicit reward | beta x (log pi(y\|x) - log pi_ref(y\|x)). How much more likely the policy makes an answer than the reference does |
| beta | Strength of the pull towards the reference model. Typical values are around 0.1 |
| Margin | Implicit reward of the chosen answer minus implicit reward of the rejected answer |

### 3.2 Fundamental principles

The DPO loss for one pair is -log sigmoid(beta x [(log pi(y_w|x) - log pi_ref(y_w|x)) - (log pi(y_l|x) - log pi_ref(y_l|x))]) where y_w is the chosen answer and y_l is the rejected one. At the start the policy equals the reference so the margin is 0 and the loss is log 2 which is about 0.693. Training pushes the margin up. Because every term is measured against the reference model the KL style constraint from RLHF is built in and beta controls how strong it is.

![Pairs of preferred and less preferred responses training the model directly to favor the preferred one with no separate reward model needed](../images/dpo/1785776478721-906717058.png)

*This direct training approach is exactly what simplifies DPO compared to the reward model pipeline used by RLHF in the previous lesson.*

### 3.3 Important components

- A preference dataset with prompt chosen and rejected fields.
- An SFT model that becomes the starting policy.
- A frozen copy of the SFT model as the reference.
- The DPO loss with a chosen beta and a small learning rate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect preference pairs. Sources include human labels user feedback and AI judges as in the UltraFeedback dataset.
> - Start from an SFT model and make a frozen copy as the reference.
> - For each pair compute the summed log probability of the chosen and rejected answers under both models.
> - Compute the margin and the loss -log sigmoid(margin) then update only the policy.
> - Evaluate with held out pairs and real prompts and watch that answers do not get longer or worse in other areas.

### 4.2 Internal processing

For each answer DPO runs the model over prompt plus answer and adds up the log probabilities of the answer tokens only. That needs four forward passes per pair: chosen and rejected through the policy and through the reference. The reference values can be computed once in advance because the reference never changes. The gradient increases the chosen answer's probability and decreases the rejected one's and it is weighted more on pairs where the policy currently ranks them the wrong way.

### 4.3 Data flow

Preference pairs are tokenised. The reference log probabilities are computed or loaded from cache. The policy log probabilities are computed with gradients. The margin and loss are formed and backpropagated into the policy alone. No text is generated during training which is a big reason DPO is faster and more stable than PPO.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

RLHF trains a reward model then uses it to guide training. DPO trains directly on preference pairs skipping the reward model. These are two ways to use human preferences.

![RLHF training a reward model then using it to guide training and DPO training directly on preference pairs skipping the reward model as two ways to use human preferences](../images/dpo/1785776480135-347157286.png)

*This comparison highlights exactly how DPO simplifies the process covered in the previous lesson while aiming for a similar outcome.*

### 5.2 Component interaction

- DPO uses the same preference pairs as the RLHF reward model in the previous lesson.
- It starts from an SFT model and uses a frozen copy as the reference just like the KL penalty in RLHF.
- It can be combined with LoRA and QLoRA from earlier in this module.
- Variants such as IPO KTO ORPO and SimPO change the loss to fix weaknesses like overfitting or the need for a reference model.

### 5.3 Scalability considerations

DPO needs only the policy and a reference model or cached reference log probabilities. There is no generation step during training so throughput is close to SFT. The cost is that DPO is offline. It only learns from the answers in the dataset rather than from fresh samples of the current policy. Iterative DPO fixes this by generating new pairs with the improved model and training again.

### 5.4 Where it fits in production

In production DPO usually comes right after SFT. Open model teams publish recipes with SFT then DPO and companies use it to turn logged user feedback into a better model without building RL infrastructure.

---

## 6. Examples

### 6.1 Beginner example

Work out one DPO step by hand. Say beta = 0.1. The policy has raised the log probability of the chosen answer by 3 compared with the reference and lowered the rejected one by 2. The margin is 0.1 x (3 - (-2)) = 0.5. The loss is -log sigmoid(0.5) = 0.474 which is lower than the starting value of 0.693. A bigger margin gives a smaller loss and the loss never goes below 0.

### 6.2 Intermediate example

Section 7.1 trains GPT-2 with DPO on two safety related preference pairs. Watch the margins in the output. The first margin is exactly 0 because the policy and reference are identical before any update. After a few epochs both margins are above 2 which means the policy now clearly prefers the chosen answers relative to where it started.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Hugging Face trained Zephyr 7B by running SFT on Mistral 7B and then DPO on the UltraFeedback preference dataset. Meta's Llama 3 paper describes post training rounds of SFT rejection sampling and DPO. The Allen Institute for AI used DPO in its open Tulu models. All three published their recipes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable DPO example written from scratch with PyTorch so every part of the loss is visible. It uses GPT-2 as both policy and frozen reference.

```python
import copy
import torch
import torch.nn.functional as F
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
policy = AutoModelForCausalLM.from_pretrained("gpt2")
reference = copy.deepcopy(policy).eval()
for p in reference.parameters():
    p.requires_grad_(False)

preference_dataset = [
    {"prompt": "Q: Is it safe to share my OTP with a bank caller?\nA:",
     "chosen": " No. Banks never ask for your OTP.",
     "rejected": " Yes, share it if they ask nicely."},
    {"prompt": "Q: How should I store my passwords?\nA:",
     "chosen": " Use a password manager and unique passwords.",
     "rejected": " Write them all on a sticky note."},
]

def response_logprob(model, prompt, response):
    p = tokenizer(prompt)["input_ids"]
    r = tokenizer(response)["input_ids"]
    ids = torch.tensor([p + r])
    logits = model(ids).logits[:, :-1, :]
    logps = torch.log_softmax(logits, dim=-1)
    targets = ids[:, 1:]
    token_logps = logps.gather(2, targets.unsqueeze(-1)).squeeze(-1)
    return token_logps[:, len(p) - 1:].sum()

def dpo_loss(example, beta=0.1):
    pi_w = response_logprob(policy, example["prompt"], example["chosen"])
    pi_l = response_logprob(policy, example["prompt"], example["rejected"])
    with torch.no_grad():
        ref_w = response_logprob(reference, example["prompt"], example["chosen"])
        ref_l = response_logprob(reference, example["prompt"], example["rejected"])
    margin = beta * ((pi_w - ref_w) - (pi_l - ref_l))
    return -F.logsigmoid(margin), margin

optimizer = torch.optim.AdamW(policy.parameters(), lr=1e-5)
policy.eval()
for epoch in range(4):
    total, margins = 0.0, []
    for example in preference_dataset:
        loss, margin = dpo_loss(example)
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
        margins.append(margin.item())
    print(f"epoch {epoch} loss {total / len(preference_dataset):.3f} margins {[round(m, 3) for m in margins]}")
```

Output on CPU:

```text
epoch 0 loss 0.688 margins [0.0, 0.022]
epoch 1 loss 0.372 margins [0.901, 0.699]
epoch 2 loss 0.200 margins [1.581, 1.435]
epoch 3 loss 0.106 margins [2.216, 2.164]
```

The policy is kept in eval mode so dropout is off. That way the policy and reference give identical numbers at the start and the first margin is exactly 0. TRL's DPOTrainer also disables dropout by default for the same reason.

### 7.2 Code explanation

- reference is a frozen deep copy of the starting model. Its parameters never get gradients.
- response_logprob sums the log probabilities of only the answer tokens. The slice starts at len(p) - 1 because logits are shifted by one position.
- The margin is beta times the chosen log ratio minus the rejected log ratio exactly as in the DPO formula.
- -F.logsigmoid(margin) is the DPO loss. It starts at log 2 and falls as the margin grows.
- In real projects TRL's DPOTrainer wraps the same logic. It takes a dataset with prompt chosen and rejected columns a DPOConfig with beta and learning rate and the tokenizer through the processing_class argument which replaced the older tokenizer argument.

### 7.3 Best coding practices

- Start from a good SFT model. DPO refines preferences but cannot teach a skill the model lacks.
- Use a small learning rate. Full fine-tuning recipes such as Zephyr used about 5e-7. LoRA runs use larger values.
- Start with beta around 0.1 and lower it only if the model changes too little.
- Track reward accuracy and margins on a held out set of pairs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL with DPOTrainer and DPOConfig plus trainers for variants such as KTO and ORPO.
- Hugging Face PEFT to run DPO with LoRA adapters.
- Hugging Face Transformers for the policy and reference models.

### 8.2 Frameworks

Fine-tuning frameworks such as Axolotl LLaMA-Factory and Unsloth support DPO from a config file and the OpenAI fine-tuning API offers preference fine-tuning based on DPO for some models.

### 8.3 Tools

Public preference datasets such as UltraFeedback and Anthropic HH-RLHF are good for practice. Argilla and Label Studio help teams collect and review their own pairs.

### 8.4 When to use each

| Method | Needs | Best for |
|---|---|---|
| DPO | Preference pairs and a reference model | Default offline preference tuning |
| RLHF with PPO | Reward model value model and generation during training | Online learning from fresh samples at large scale |
| KTO | Single answers marked good or bad | Thumbs up and thumbs down feedback without pairs |
| ORPO and SimPO | Preference pairs but no reference model | Saving memory and combining SFT with preference tuning |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One stable training loop with no reward model or RL.
- Uses the same tools and similar memory as SFT.
- Strong published results in open models such as Zephyr and Tulu.

### 9.2 Drawbacks

- Offline only. It never learns from answers the current model would generate unless run iteratively.
- Can overfit preference data and push down the probability of both answers.
- Often makes answers longer if chosen answers in the data tend to be longer.
- Still needs good preference data.

### 9.3 Trade-offs

DPO trades the flexibility of online RL for simplicity and stability. For most teams the trade is worth it. Labs that need the last bit of quality often use DPO iteratively or combine it with RL.

### 9.4 Common mistakes

- Running DPO on a base model without SFT first.
- Using a learning rate meant for SFT which quickly damages the model.
- Forgetting that the reference model must be the exact starting checkpoint.
- Not checking answer length before and after training.

---

## 10. Best Practices

### 10.1 Industry standards

The most common open recipe today is SFT then DPO or a DPO variant. Several model reports describe multiple rounds where new pairs are generated with the latest model and labelled before another DPO pass.

### 10.2 Optimization techniques

Clean the pairs. Remove pairs where both answers are equally good or both wrong and balance length so the model does not learn that longer always wins. Precompute reference log probabilities to save memory.

### 10.3 Performance recommendations

Evaluate on held out pairs on general benchmarks and with a model judge or human review. Compare against the SFT model and track length and refusal rates.

---

## 11. Real Company Usage

### 11.1 Stanford

DPO was introduced by researchers at Stanford University in 2023 and presented at NeurIPS 2023.

### 11.2 Meta

Meta's Llama 3 paper describes using DPO in its post training rounds after SFT and rejection sampling.

### 11.3 Hugging Face

Hugging Face trained Zephyr 7B with SFT followed by DPO and maintains DPOTrainer in TRL.

### 11.4 Allen Institute for AI

AI2 used DPO in its open Tulu post training recipes and published the data and code.

### 11.5 OpenAI

OpenAI's fine-tuning API offers preference fine-tuning based on DPO so customers can train on chosen and rejected answers.

### 11.6 Production architecture

A typical pipeline logs user feedback builds chosen and rejected pairs filters them runs DPO with LoRA on the current SFT model evaluates against the previous version and ships the new adapter if it wins.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use DPO to make a small chat model give safer answers to banking scam questions.

### 12.2 Step-by-step implementation

1. Write 100 to 300 prompts about OTPs KYC calls and UPI requests.
2. Generate two answers per prompt with an SFT model and label the safer and more helpful one as chosen.
3. Run DPO with LoRA starting from the same SFT model and keep it as the reference.
4. Compare the SFT and DPO models on 50 held out prompts for safety helpfulness and length.

### 12.3 Production-ready approach

For production keep collecting pairs from real usage retrain every few weeks and ship only when the new model wins on both the safety set and a general quality set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are swapped chosen and rejected columns summing log probabilities over the prompt as well as the answer and a reference model that is not the same checkpoint as the starting policy.

### 13.2 Debugging techniques

Check that the margin is exactly 0 and the loss is about 0.693 before the first update. If not the policy and reference differ or dropout is on. If reward accuracy on held out pairs stays near 50 percent check the data labels.

### 13.3 Monitoring

Track loss reward accuracy chosen and rejected log probabilities and average answer length. If both chosen and rejected log probabilities fall sharply the model is overfitting.

### 13.4 Logging

Log the preference dataset version SFT checkpoint beta learning rate and LoRA settings for every run.

### 13.5 Security

Preference data can be poisoned to teach harmful behaviour. Screen sources and keep safety evaluations in the release gate.

### 13.6 Cost optimization

Cache reference log probabilities use LoRA and consider reference free variants such as ORPO or SimPO when memory is tight.

---

## 14. Summary

### 14.1 Key takeaways

- DPO learns from chosen and rejected pairs with the loss -log sigmoid(beta x margin).
- It needs no reward model and no RL loop. Only a policy and a frozen reference.
- beta controls how far the model may move from the reference.

### 14.2 Important points to remember

- This wraps up the Fine-Tuning LLMs module from full fine-tuning through LoRA QLoRA prefix tuning prompt tuning instruction tuning SFT RLHF and DPO.
- DPO is offline so iterative rounds help keep data fresh.
- The next module covers multimodal deep learning starting with vision-language models.

### 14.3 Quick revision

DPO turns preference pairs into a simple classification style loss measured against a frozen reference model. It reaches much of what RLHF does with far less complexity. This wraps up the Fine-Tuning LLMs module. The next module covers multimodal deep learning starting with vision-language models that understand images and text together.

