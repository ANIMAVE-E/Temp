# ORPO

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/orpo

Earlier lessons in this module covered PPO with a separate reward model and DPO which learns directly from preference pairs. This lesson covers ORPO a simpler recipe that folds instruction fine tuning and preference learning into one training run with no reward model and no reference model.

![Instruction fine-tuning and preference training combined into one single step giving a simpler pipeline with no separate reward model needed](../images/orpo/1785869561249-269061784.png)

*This is exactly what ORPO does: it combines fine-tuning and preference training into one step simplifying the alignment pipeline significantly.*

---

## 1. Introduction

### 1.1 What is it?

ORPO (Odds Ratio Preference Optimization) was proposed by Hong Lee and Thorne at KAIST AI in 2024. It trains on preference pairs of a prompt a chosen answer and a rejected answer. Its loss is the normal supervised fine tuning loss on the chosen answer plus a small extra term built from the odds ratio of the chosen answer against the rejected one. That single loss replaces the usual SFT stage followed by a DPO or PPO stage.

### 1.2 Why does it exist?

The usual pipeline has two stages. First SFT teaches the format and then DPO or RLHF teaches preferences. DPO also needs a frozen reference model in memory during training. The ORPO authors noticed that SFT alone raises the probability of rejected style answers too because they look similar to the chosen ones. Adding a mild penalty during SFT itself fixes this so one stage and one model in memory are enough.

### 1.3 Why should you learn it?

ORPO is attractive when GPU budget is tight. With no reference model it uses roughly the memory of plain SFT and with one stage you run and debug a single job. Learning it also sharpens your understanding of how log probabilities odds and sigmoid losses fit together across DPO KTO and ORPO.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cricket coach in a nets session does not run a technique class in the morning and a separate class on bad shots in the afternoon. While the batter practises the correct cover drive the coach also points at the loose shot played a minute ago and says not that one. ORPO trains the same way. The model learns the good answer and in the same step is nudged away from the bad one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Hyderabad wants an assistant that answers in polite simple English for its customers. It has 10,000 preference pairs from annotators but only one 24 GB GPU. Running SFT and then DPO means two jobs and keeping a reference model in memory during DPO. ORPO with LoRA lets them do everything in one job on that single GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> PPO needs a reward model a value model and online sampling. DPO removed the reward model but still needs a finished SFT model as its starting point and a frozen reference copy. ORPO goes one step further and removes both the reference model and the separate SFT stage.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ORPO | Odds Ratio Preference Optimization which adds an odds ratio penalty to the SFT loss |
| Odds | P divided by 1 minus P where P is the model's probability of an answer. ORPO uses the length normalised probability exp of the average token log probability |
| Odds ratio | Odds of the chosen answer divided by odds of the rejected answer |
| L_SFT | The usual negative log likelihood on the chosen answer |
| L_OR | Minus log sigmoid of the log odds ratio which is small when the chosen answer has much higher odds |
| lambda | The weight on L_OR. The paper and TRL use about 0.1 (TRL calls it beta) |
| Reference free | ORPO needs no frozen copy of the model unlike DPO and KTO |

### 3.2 Fundamental principles

The ORPO loss is L = L_SFT + lambda times L_OR. L_SFT pulls up the chosen answer as in normal fine tuning. L_OR = minus log sigmoid(log(odds_chosen / odds_rejected)). When the model already prefers the chosen answer strongly the log odds ratio is large and L_OR is near zero. When it cannot tell them apart L_OR is about 0.69 and its gradient pushes the chosen odds up and the rejected odds down. Odds are used instead of plain probabilities because they give a gentler and more stable penalty than probability ratios which the authors found pushed the rejected answer down too hard.

![Traditional pipelines running SFT then a separate DPO stage compared with ORPO combining both objectives into one training run](../images/orpo/1785869563506-227511942.png)

*This comparison is exactly why ORPO offers a simpler alternative to the traditional two-stage alignment pipeline.*

### 3.3 Important components

- The policy model which is often a base model since ORPO also does the SFT part.
- Preference pairs with prompt chosen and rejected fields in the same format DPO uses.
- The SFT term computed on the chosen answer tokens only.
- The odds ratio term computed from the average token log probability of both answers.
- The weight lambda that sets how strongly preferences are enforced compared with plain imitation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a batch of prompts each with a chosen and a rejected answer.
> - Run both answers through the model and get the average token log probability of each.
> - Compute the SFT loss on the chosen answer.
> - Turn both average log probabilities into log odds and compute L_OR from their difference.
> - Add lambda times L_OR to the SFT loss and take one optimiser step.

### 4.2 Internal processing

For each pair the model produces logits for every token of the chosen and the rejected answer. The log probability of each actual token is averaged over the answer which gives log P. The log odds are log P minus log(1 minus P). The difference between the chosen and rejected log odds goes through a log sigmoid to give L_OR. Only the trained model is involved so there is one forward pass per answer and nothing to keep frozen.

![A training batch with fine-tuning loss on the chosen response and a preference penalty discouraging the rejected response combined loss updating the model](../images/orpo/1785869565577-314208052.png)

*This flow is exactly how ORPO teaches a model both what to say and what to avoid saying all in one pass.*

### 4.3 Data flow

Compared with SFT plus DPO the data flow is shorter. You skip the separate SFT run and its checkpoint and you do not compute reference log probabilities. The same pairs feed both parts of the loss in each step.

![ORPO simplifying the pipeline with no separate reward model needed and only one training stage instead of two](../images/orpo/1785869567690-453213467.png)

*This is exactly why ORPO has gained popularity as a more accessible alternative to full RLHF pipelines.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram shows a base model going straight into one ORPO training job fed by preference pairs. The job outputs an aligned chat model without an intermediate SFT checkpoint or a reference model.

![A base pretrained model with ORPO combining fine-tuning and preference signals aligned model produced in a single stage simpler faster path](../images/orpo/1785869569711-114081886.png)

*This end-to-end view is exactly how ORPO condenses what traditionally required two separate stages into one combined training run.*

### 5.2 Component interaction

- The next lesson covers KTO which learns from single good or bad labels instead of pairs.
- This connects to DPO which uses the same pair data but needs an SFT model and a frozen reference model.
- It also connects to PPO and reward models from earlier in this module which ORPO avoids entirely.

### 5.3 Scalability considerations

Memory is close to plain SFT because there is no reference model. Each step does two forward passes per pair one for the chosen and one for the rejected answer. LoRA and the distributed training methods from the previous module such as FSDP or DeepSpeed ZeRO work with ORPO as they do with SFT.

### 5.4 Where it fits in production

ORPO fits teams that want a single training job from a base model to an aligned chat model and have pair data. It is less common than SFT plus DPO in large labs so measure it against that baseline on your own evaluation set.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch code in section 7. It trains free logits for two preference pairs and prints how the SFT loss falls and the log odds ratio grows.

### 6.2 Intermediate example

Use TRL's ORPO trainer with LoRA on a small model such as Qwen2.5-0.5B and a pair dataset such as trl-lib/ultrafeedback_binarized. Compare it with SFT alone on the chosen answers for the same number of steps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a Hindi and English customer support bot has 20,000 annotated pairs. They run ORPO on a 7B base model with LoRA and lambda 0.1 then compare with their older SFT then DPO model on 300 real tickets judged by staff. They switch only if ORPO wins or ties at lower training cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

This PyTorch script implements the ORPO loss on token logits. Two preference pairs of six tokens each are represented by free logit tensors so we can watch the loss change over 60 Adam steps.

```python
import torch
import torch.nn.functional as F


def avg_logprob(logits, labels):
    logps = torch.log_softmax(logits, dim=-1)
    token_logps = logps.gather(-1, labels.unsqueeze(-1)).squeeze(-1)
    return token_logps.mean(dim=-1)


def orpo_loss(chosen_logits, chosen_labels, rejected_logits, rejected_labels, lam=0.1):
    chosen_logp = avg_logprob(chosen_logits, chosen_labels)
    rejected_logp = avg_logprob(rejected_logits, rejected_labels)
    nll = -chosen_logp.mean()
    log_odds = (chosen_logp - torch.log1p(-torch.exp(chosen_logp))) - (
        rejected_logp - torch.log1p(-torch.exp(rejected_logp))
    )
    or_loss = -F.logsigmoid(log_odds).mean()
    return nll + lam * or_loss, nll, or_loss, log_odds


torch.manual_seed(0)
vocab, length = 50, 6
chosen_logits = torch.randn(2, length, vocab, requires_grad=True)
rejected_logits = torch.randn(2, length, vocab, requires_grad=True)
chosen_labels = torch.randint(0, vocab, (2, length))
rejected_labels = torch.randint(0, vocab, (2, length))

optimizer = torch.optim.Adam([chosen_logits, rejected_logits], lr=0.05)
for step in range(61):
    loss, nll, or_loss, log_odds = orpo_loss(chosen_logits, chosen_labels, rejected_logits, rejected_labels)
    if step % 30 == 0:
        print(f"step {step:2d}  loss {loss.item():.3f}  nll {nll.item():.3f}  or_loss {or_loss.item():.3f}  log_odds {[round(x, 2) for x in log_odds.tolist()]}")
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

```

Running the file prints this.

```text
step  0  loss 3.932  nll 3.887  or_loss 0.450  log_odds [0.97, 0.24]
step 30  loss 1.345  nll 1.345  or_loss 0.005  log_odds [5.64, 4.99]
step 60  loss 0.293  nll 0.293  or_loss 0.000  log_odds [7.89, 7.53]
```

### 7.2 Code explanation

- avg_logprob gathers the log probability of each actual token and averages over the answer which gives the length normalised log P.
- nll is the SFT loss on the chosen answers.
- log_odds is log odds of the chosen answer minus log odds of the rejected answer. log1p(-exp(logp)) computes log(1 minus P) stably.
- or_loss is minus log sigmoid of the log odds ratio and lambda 0.1 keeps it a small addition to the SFT loss.
- Over the steps the chosen answers become likely and the log odds ratio grows so or_loss falls towards zero.

### 7.3 Best coding practices

- Use a maintained trainer such as TRL's ORPOTrainer with ORPOConfig. Recent TRL releases moved ORPO into the trl.experimental package so check the import path in the docs for your version.
- Start with lambda (beta in TRL) around 0.1 and a learning rate close to what you would use for SFT.
- Make sure the chosen and rejected answers use the same chat template as serving.
- Keep pairs where the chosen answer is clearly better. Near duplicate pairs add noise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL which provides ORPOTrainer and ORPOConfig.
- The original ORPO code from KAIST AI released with the paper along with Mistral-ORPO models.
- Fine tuning tools such as Axolotl and LLaMA-Factory which offer ORPO as a config option.

### 8.2 Frameworks

PEFT adds LoRA so only adapters train. Accelerate DeepSpeed or FSDP shard larger models exactly as for SFT since ORPO has no extra frozen model.

### 8.3 Tools

Use AlpacaEval MT-Bench style judges or your own held out prompts to compare ORPO with SFT plus DPO. Track the reward margins and log odds the trainer logs during training.

### 8.4 When to use each

Use ORPO when you have pair data and want one job with low memory. Use SFT then DPO when you want the most tested recipe or already have a strong SFT model. Use KTO from the next lesson when you only have single labels. Use PPO when you have a reward model and the compute for online training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One training stage instead of SFT followed by a preference stage.
- No reward model and no reference model so memory is close to plain SFT.
- Uses the same pair data format as DPO.
- The paper reported competitive results against SFT plus DPO on benchmarks such as AlpacaEval and MT-Bench.

### 9.2 Drawbacks

- It is newer and less widely tested than SFT plus DPO.
- Without a reference model nothing directly limits how far the model drifts from the base so a bad lambda or noisy pairs can hurt general ability.
- It needs paired data so single thumbs labels do not fit directly.
- Because SFT and preference learning happen together you cannot reuse an existing SFT checkpoint as cleanly.

### 9.3 Trade-offs

ORPO trades the safety net of a reference model and the separation of stages for a simpler and cheaper pipeline. If your SFT model already exists DPO may be the easier next step. If you start from a base model ORPO saves a full stage.

### 9.4 Common mistakes

- Running ORPO on top of an already aligned chat model with a large lambda which can make it overly cautious.
- Using a very different chat template for the pairs than at serving time.
- Forgetting that TRL calls lambda beta and confusing it with the DPO beta which means something else.
- Judging success by training loss instead of a held out evaluation.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that use ORPO usually start from a base model use lambda near 0.1 and train for one to three epochs on a few thousand to tens of thousands of pairs. They still keep an SFT plus DPO baseline to compare against.

### 10.2 Optimization techniques

Sweep lambda over a few values such as 0.05 0.1 and 0.2 on a small run first. Filter pairs where both answers are poor since L_OR cannot teach much when the chosen answer is also bad.

### 10.3 Performance recommendations

Use LoRA and gradient checkpointing to fit larger models. Pack short pairs carefully because chosen and rejected answers of very different lengths change the average log probability.

---

## 11. Real Company Usage

### 11.1 KAIST AI

ORPO was introduced in the 2024 paper ORPO Monolithic Preference Optimization without Reference Model from KAIST AI. The authors released Mistral-ORPO models trained on the UltraFeedback dataset to show the method in practice.

### 11.2 Hugging Face

Hugging Face added ORPO to TRL and has used it in its own research releases. The Zephyr 141B-A39B model was aligned with ORPO in collaboration with Argilla and KAIST AI.

### 11.3 Open source fine tuning tools

Tools such as Axolotl and LLaMA-Factory let users choose ORPO as the training method in a config file next to SFT and DPO.

### 11.4 Product teams

Whether a particular company uses ORPO for its production models is usually not public. Treat it as one option and decide with your own evaluation.

### 11.5 Production architecture

A typical setup has a data job that builds preference pairs a single ORPO training job on a base model with LoRA and an evaluation gate that compares the result with the current model before it is served.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a script that computes the ORPO loss for a few preference pairs and shows how lambda changes the balance between the SFT term and the odds ratio term.

### 12.2 Step-by-step implementation

1. Reuse avg_logprob and orpo_loss from section 7.
2. Train the toy logits with lambda 0 0.1 and 1.0.
3. Print the final average log probability of the rejected answers for each setting.
4. Note how lambda 0 leaves the rejected answers untouched while larger lambda pushes them down faster.

### 12.3 Production-ready approach

For a real model run TRL's ORPO trainer with LoRA on a base model and your pair data sweep lambda on a small subset and compare the best run with an SFT plus DPO baseline on fixed prompts before release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing the SFT loss over the prompt tokens as well as the answer tokens. Another is summing log probabilities instead of averaging which makes long answers look far less likely and distorts the odds.

### 13.2 Debugging techniques

Log the SFT loss and the odds ratio loss separately. If the odds ratio loss is stuck near 0.69 the model cannot tell chosen from rejected so check the data. If the SFT loss rises while the odds ratio loss falls lambda may be too high.

### 13.3 Monitoring

Track the log odds ratio the chosen and rejected log probabilities and a few general benchmark scores during training so you notice if general ability drops.

### 13.4 Logging

Log lambda learning rate the dataset version the base model and the chat template for every ORPO run.

### 13.5 Security

Preference pairs decide what the model learns to avoid. Review a sample for poisoned or mislabelled pairs where a harmful answer is marked as chosen and remove personal data before training.

### 13.6 Cost optimization

ORPO saves the separate SFT job and the memory of a reference model. On one GPU this can mean training a larger model or using a bigger batch than SFT plus DPO would allow.

---

## 14. Summary

### 14.1 Key takeaways

- ORPO adds an odds ratio penalty to the SFT loss so one run does both fine tuning and preference learning.
- It needs no reward model and no reference model.
- lambda around 0.1 balances imitation of the chosen answer against the push away from the rejected one.

### 14.2 Important points to remember

- Average token log probabilities before computing odds.
- Compare against SFT plus DPO on your own evaluation.
- The next lesson covers KTO which learns from single good or bad labels instead of pairs.

### 14.3 Quick revision

ORPO trains on preference pairs with one loss: SFT on the chosen answer plus lambda times minus log sigmoid of the log odds ratio between chosen and rejected answers. It drops the separate SFT stage and the reference model. The next lesson covers KTO which learns from single good or bad labels instead of pairs.

