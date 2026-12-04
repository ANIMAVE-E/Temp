# Preference Losses

*AI Engineer › Fine-Tuning › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/preference-losses

The previous lesson covered contrastive loss, which pulls matching pairs together and pushes others apart. This final lesson of the module covers preference losses, which learn from comparisons: for the same prompt, which of two responses did a person (or a judge model) prefer.

![A pair of responses chosen and rejected with loss pushing the chosen response higher than rejected model learning human preference direction](../images/preference-losses/1785864505194-506771652.png)

*This is exactly what preference losses do: they push a model to score a preferred response higher than a rejected one learning the direction of human preference.*

---

## 1. Introduction

### 1.1 What is it?

A preference loss trains on triples of prompt, chosen response and rejected response. It pushes the model to rate or generate the chosen response more than the rejected one. The most common forms are the Bradley-Terry loss used to train reward models and the DPO loss used to tune a chat model directly; both have the shape −log σ(score of chosen − score of rejected).

### 1.2 Why does it exist?

Qualities such as helpfulness, tone, safety and following instructions well are hard to capture with one correct target text, but people can usually say which of two answers is better. Preference losses turn those comparisons into a training signal, and they can also push the model away from bad answers, which supervised fine-tuning cannot do.

### 1.3 Why should you learn it?

Almost every modern chat model goes through a preference stage after supervised fine-tuning. Knowing the loss behind it helps you read DPO training logs, choose between methods such as DPO, ORPO and KTO, and understand the Alignment Training module later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a friend to choose the better of two biryani recipes is easy; asking them to write the perfect recipe is hard. Preference losses learn from the easy question.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's support bot gives correct but curt answers. Writing ideal replies for thousands of tickets is too slow, but agents can quickly pick the better of two drafts. A few thousand of those picks, used with a preference loss, make the bot noticeably warmer without losing accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Cross entropy loss from the start of this module needs one correct answer per example. Preference losses need only a relative judgement between two answers, and they are built from the same log and sigmoid pieces.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chosen response | The response marked as preferred in a pair |
| Rejected response | The response marked as less preferred in the same pair |
| Preference pair | A prompt with one chosen and one rejected response |
| Bradley-Terry model | P(chosen beats rejected) = σ(r_chosen − r_rejected), where σ is the sigmoid |
| Reward model | A model that outputs a scalar score for a prompt and response, trained with the Bradley-Terry loss |
| Reference model | A frozen copy of the starting model that DPO measures changes against |
| β (beta) | In DPO, controls how far the model may move from the reference; 0.1 is a common default |

### 3.2 Fundamental principles

Cross entropy compares one prediction to one correct answer. A preference loss compares two scores against each other: loss = −log σ(s_chosen − s_rejected). When the chosen score is much higher the loss approaches 0; when they are equal it is ln 2 ≈ 0.693; when the rejected score is higher it grows roughly linearly with the gap.

![Cross-entropy comparing a prediction to one correct answer compared with preference loss comparing two responses against each other](../images/preference-losses/1785864507261-680924032.png)

*This comparison is exactly why preference losses suit tasks where a single correct answer is hard to define but comparison is easy.*

### 3.3 Important components

- Preference pairs, collected from human annotators or from a strong judge model.
- A score for each response: a reward model's output, or in DPO the change in the policy's log probability relative to the reference model.
- The log sigmoid of the score difference, averaged over pairs.
- In DPO, the β parameter and the frozen reference model that keep the policy close to where it started.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a prompt with two responses and mark one as chosen.
> - Score both responses: with a reward model, or in DPO with the sum of token log probabilities under the policy and under the reference model.
> - Compute the margin, the chosen score minus the rejected score.
> - Loss = −log σ(margin), averaged over the batch; gradients raise the chosen score and lower the rejected one.

### 4.2 Internal processing

In DPO the score of a response is β × (log π_θ(y|x) − log π_ref(y|x)), the implicit reward. The loss is −log σ(β × [(log π_θ(y_c|x) − log π_ref(y_c|x)) − (log π_θ(y_r|x) − log π_ref(y_r|x))]). At the start the policy equals the reference, so every margin is 0 and the loss is exactly ln 2 ≈ 0.693. Training increases the chosen log probability relative to the reference and decreases the rejected one.

![The same prompt with two candidate responses one marked preferred loss pushing the model to score it higher model aligning with preferences](../images/preference-losses/1785864508941-195564522.png)

*This flow is exactly how preference losses train a model using comparisons instead of single correct answers.*

### 4.3 Data flow

Classic RLHF first trains a reward model with the Bradley-Terry loss, then optimises the chat model against that reward with PPO and a KL penalty. DPO (Rafailov et al., 2023) showed that the same objective can be optimised directly from preference pairs with a simple classification style loss, with no separate reward model and no sampling during training. Variants include IPO (a squared loss that resists overfitting), KTO (works with single thumbs up or down labels instead of pairs), ORPO (adds an odds ratio term to SFT loss and needs no reference model) and SimPO (uses length normalised log probabilities and no reference model).

![Common preference-based approaches including DPO directly optimizing on preference pairs and RLHF using a learned reward model](../images/preference-losses/1785864510725-32601664.png)

*This is exactly the choice explored in much more depth in the dedicated Alignment Training module later in this course.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A preference dataset of prompt, chosen and rejected triples goes into a trainer that computes the log probabilities of both responses under the policy (and reference), applies the preference loss and updates the policy. The output is the aligned chat model, usually evaluated by human review or a judge model on held out prompts.

![A preference-labeled dataset with preference loss comparing chosen versus rejected weights updated to favor preferred style better alignment achieved](../images/preference-losses/1785864512360-99339859.png)

*This end-to-end view is exactly how preference losses fit into the broader alignment training process covered later in this course.*

### 5.2 Component interaction

- The next lesson starts the Optimizers module with SGD, the simplest algorithm for turning gradients into weight updates.
- This connects to cross entropy loss from the start of this module; the preference loss is binary cross entropy on the question "is chosen better than rejected?".
- It also connects to the Alignment Training module later in this course, which covers reward models, PPO, ORPO, KTO and preference optimisation in depth.

### 5.3 Scalability considerations

Preference data is the bottleneck. Human comparisons cost time and money, so many teams use a strong LLM as a judge (RLAIF) to label pairs and keep humans for spot checks. DPO also needs an extra forward pass through the frozen reference model for every response, and each pair has two responses, so a DPO step costs noticeably more than an SFT step; precomputing the reference log probabilities once saves part of that.

### 5.4 Where it fits in production

A common production recipe is SFT first, then a preference stage with DPO or a variant, then evaluation on a fixed set of prompts. Large labs often combine several stages, for example reward model based RL plus DPO style updates.

---

## 6. Examples

### 6.1 Beginner example

The Bradley-Terry loss for a reward model. The probability that the chosen response wins is the sigmoid of the reward gap, and the loss is its negative log.

```python
import math

def bradley_terry_loss(reward_chosen, reward_rejected):
    margin = reward_chosen - reward_rejected
    p_chosen_wins = 1 / (1 + math.exp(-margin))
    return p_chosen_wins, -math.log(p_chosen_wins)

pairs = [(2.0, 0.5), (1.0, 1.0), (0.5, 2.0)]
for chosen, rejected in pairs:
    p, loss = bradley_terry_loss(chosen, rejected)
    print(f"r_chosen={chosen:.1f} r_rejected={rejected:.1f}  P(chosen wins)={p:.3f}  loss={loss:.3f}")

# Output:
# r_chosen=2.0 r_rejected=0.5  P(chosen wins)=0.818  loss=0.201
# r_chosen=1.0 r_rejected=1.0  P(chosen wins)=0.500  loss=0.693
# r_chosen=0.5 r_rejected=2.0  P(chosen wins)=0.182  loss=1.701
```

### 6.2 Intermediate example

DPO scores a response by the sum of its token log probabilities given the prompt. This snippet computes that with a tiny randomly initialised GPT-2, counting only the response tokens. Note the chosen answer is one token longer, which alone makes its sum more negative; this length effect is why methods such as SimPO normalise by length.

```python
import torch
import torch.nn.functional as F
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(vocab_size=100, n_positions=32, n_embd=32, n_layer=2, n_head=2,
                    bos_token_id=0, eos_token_id=0)
policy = GPT2LMHeadModel(config).eval()

prompt = [11, 23, 35]
chosen = [52, 64, 76, 0]
rejected = [81, 9, 0]

def response_logprob(model, prompt_ids, response_ids):
    input_ids = torch.tensor([prompt_ids + response_ids])
    with torch.no_grad():
        logits = model(input_ids=input_ids).logits
    log_probs = F.log_softmax(logits[:, :-1], dim=-1)
    targets = input_ids[:, 1:]
    token_logps = log_probs.gather(-1, targets.unsqueeze(-1)).squeeze(-1)
    response_mask = torch.zeros_like(targets, dtype=torch.bool)
    response_mask[:, len(prompt_ids) - 1:] = True
    return token_logps[response_mask].sum().item()

print(f"log p(chosen | prompt)   = {response_logprob(policy, prompt, chosen):.3f}")
print(f"log p(rejected | prompt) = {response_logprob(policy, prompt, rejected):.3f}")

# Output:
# log p(chosen | prompt)   = -18.127
# log p(rejected | prompt) = -13.803
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes an 8B model with SFT on support replies, then runs DPO with β = 0.1 on 8,000 preference pairs labelled by senior agents. Rewards accuracy in the logs reaches 0.75 and a blind human review prefers the DPO model in about two thirds of comparisons. When they tried β = 0.01 the model drifted, became verbose and started ignoring formatting rules, which β is meant to prevent.

---

## 7. Code Implementation

### 7.1 Complete implementation

This is the DPO loss written in PyTorch from per response log probabilities, the same quantities computed in section 6.2. It also returns the reward and accuracy numbers that TRL's DPOTrainer logs, so you can read real training logs.

```python
import torch
import torch.nn.functional as F

def dpo_loss(policy_chosen, policy_rejected, ref_chosen, ref_rejected, beta=0.1):
    chosen_reward = beta * (policy_chosen - ref_chosen)
    rejected_reward = beta * (policy_rejected - ref_rejected)
    margin = chosen_reward - rejected_reward
    loss = -F.logsigmoid(margin).mean()
    accuracy = (margin > 0).float().mean()
    return loss, chosen_reward.mean(), rejected_reward.mean(), accuracy

ref_chosen = torch.tensor([-42.0, -55.0, -30.0])
ref_rejected = torch.tensor([-40.0, -58.0, -35.0])

print("start of training (policy == reference):")
loss, rc, rr, acc = dpo_loss(ref_chosen, ref_rejected, ref_chosen, ref_rejected)
print(f"  loss={loss.item():.4f}  rewards/chosen={rc.item():.2f}  rewards/rejected={rr.item():.2f}  accuracy={acc.item():.2f}")

policy_chosen = ref_chosen + torch.tensor([6.0, 4.0, 5.0])
policy_rejected = ref_rejected - torch.tensor([8.0, 6.0, 7.0])
print("after some training:")
loss, rc, rr, acc = dpo_loss(policy_chosen, policy_rejected, ref_chosen, ref_rejected)
print(f"  loss={loss.item():.4f}  rewards/chosen={rc.item():.2f}  rewards/rejected={rr.item():.2f}  accuracy={acc.item():.2f}")

# Output:
# start of training (policy == reference):
#   loss=0.6931  rewards/chosen=0.00  rewards/rejected=0.00  accuracy=0.00
# after some training:
#   loss=0.2657  rewards/chosen=0.50  rewards/rejected=-0.70  accuracy=1.00
```

### 7.2 Code explanation

- Each argument is a tensor of summed response log probabilities for a batch of three pairs.
- chosen_reward and rejected_reward are the implicit rewards β × (policy − reference).
- When the policy equals the reference every margin is 0, so the loss is ln 2 = 0.6931; seeing this value at step 0 is a good sanity check.
- After training the chosen log probabilities rose and the rejected ones fell, so the loss dropped to 0.2657 and every pair is ranked correctly.
- accuracy counts pairs with a positive margin; TRL logs it as rewards/accuracies alongside rewards/chosen, rewards/rejected and rewards/margins.

### 7.3 Best coding practices

- Use TRL's DPOTrainer (or RewardTrainer for reward models) rather than writing the training loop yourself.
- Start from a good SFT model; DPO on a weak base model rarely fixes missing capability.
- Begin with β around 0.1 and a small learning rate such as 5e-7 to 5e-6 for full fine-tuning; LoRA runs can use higher rates.
- Watch rewards/chosen as well as the margin: if both chosen and rejected log probabilities fall, the model may be getting worse at the chosen answers too.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL: DPOTrainer with DPOConfig (beta, loss_type), RewardTrainer, KTOTrainer and ORPOTrainer.
- OpenRLHF and veRL: frameworks for large scale RLHF and preference training.
- Public preference datasets such as UltraFeedback and Anthropic HH-RLHF for practice.

### 8.2 Frameworks

Axolotl, LLaMA-Factory, Unsloth and torchtune all support DPO and several variants with a config change, usually on top of LoRA to save memory.

### 8.3 Tools

Annotation platforms such as Label Studio and Argilla support pairwise comparison tasks, and LLM judges are often used to pre label pairs for humans to review.

### 8.4 When to use each

Use DPO when you have paired preferences and want a simple, stable method. Use KTO when you only have thumbs up or down feedback. Use ORPO or SimPO to avoid keeping a reference model in memory. Use reward models with RL when you need a reusable reward signal or online sampling.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns qualities like tone, helpfulness and safety that have no single correct answer.
- Comparisons are faster and more consistent to collect than writing ideal responses.
- Can push the model away from bad behaviour, not only towards good examples.
- DPO style losses are simple and stable compared with PPO based RLHF.

### 9.2 Drawbacks

- Preference data is expensive, and annotators often disagree.
- Models can learn shortcuts such as preferring longer answers if annotators did.
- DPO can overfit to the preference set and drift, which β and early stopping must control.
- DPO needs a reference model, which doubles forward passes unless reference log probabilities are precomputed.

### 9.3 Trade-offs

Preference losses give up a single exact target in return for learning from comparisons, at the price of noisier data and careful tuning of β and the learning rate.

### 9.4 Common mistakes

- Running preference training without SFT first.
- Including prompt tokens in the response log probability, which changes the margin for reasons unrelated to the responses.
- Using β far too small, letting the model drift into long, repetitive or overly agreeable answers.
- Judging success from training loss alone instead of held out comparisons or human review.

---

## 10. Best Practices

### 10.1 Industry standards

Teams write clear annotation guidelines, measure annotator agreement, mix human and LLM judge labels carefully and keep a fixed evaluation prompt set to compare models.

### 10.2 Optimization techniques

Cover the behaviours you care about with diverse prompts, keep chosen and rejected responses similar in length where possible to avoid a length shortcut, and refresh pairs from the current model's own outputs for later rounds.

### 10.3 Performance recommendations

Evaluate with blind pairwise human review or a judge model on held out prompts and check that core capabilities such as reasoning and factual accuracy did not drop.

---

## 11. Real Company Usage

### 11.1 Google

Google DeepMind's Gemma 2 technical report describes post-training with SFT followed by reinforcement learning from human feedback using a reward model trained on preference data.

### 11.2 OpenAI

OpenAI's InstructGPT paper (2022) trained a reward model on human rankings with the pairwise Bradley-Terry style loss and then fine-tuned with PPO, the RLHF recipe behind early ChatGPT.

### 11.3 Meta

Meta's Llama 3 paper (2024) describes post-training rounds of SFT, rejection sampling and DPO on human preference data.

### 11.4 Anthropic

Anthropic's 2022 paper on training a helpful and harmless assistant with RLHF trained preference models on human comparisons, and it released the HH-RLHF dataset that is still used to practise preference training.

### 11.5 Stanford (DPO)

Researchers at Stanford introduced Direct Preference Optimization in 2023 (Rafailov et al.), showing that the RLHF objective can be optimised with a simple loss on preference pairs.

### 11.6 Hugging Face

Hugging Face's Zephyr-7B was trained with SFT and then DPO on the UltraFeedback dataset, and TRL, the library used to train it, is now the standard open source tool for DPO.

### 11.7 Production architecture

A typical alignment pipeline collects preference pairs from humans or a judge model, runs DPO or a variant on top of the SFT model, evaluates with pairwise comparisons on held out prompts and repeats with fresh pairs from the new model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small DPO pipeline: compute response log probabilities for chosen and rejected answers with a tiny model, implement the DPO loss and train for a few steps.

### 12.2 Step-by-step implementation

1. Reuse response_logprob from section 6.2 for both a trainable policy and a frozen copy as reference.
2. Create a handful of preference pairs, for example polite versus blunt replies as token ids.
3. Train the policy with the dpo_loss from section 7 and log loss, rewards/chosen, rewards/rejected and accuracy.
4. Try β = 0.01, 0.1 and 0.5 and see how far the policy's log probabilities move from the reference.

### 12.3 Production-ready approach

In production, use TRL's DPOTrainer on an SFT checkpoint with LoRA, monitor the reward metrics, stop early when held out preference accuracy stops improving and confirm results with blind human or judge evaluations.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing log probabilities over the whole sequence including the prompt or padding, which adds noise to the margin. Another is a reference model that is not frozen or not the same checkpoint as the policy's starting point, so the loss does not start at 0.693.

### 13.2 Debugging techniques

Check that the first logged loss is close to 0.693 and rewards are near zero. If not, the reference model or log probability masking is wrong. If accuracy hits 1.0 quickly while human preferences do not improve, the model is probably exploiting a shortcut such as length.

### 13.3 Monitoring

Track loss, rewards/chosen, rewards/rejected, margins and accuracies, plus average response length and periodic human or judge evaluations.

### 13.4 Logging

Log the source, guidelines and annotator agreement for every preference dataset, and the β, learning rate and reference checkpoint for every run.

### 13.5 Security

Review preference data for harmful or biased judgements, since the model will learn to favour whatever the labels favour, including unsafe behaviour if it was marked as chosen.

### 13.6 Cost optimization

DPO with LoRA on a few thousand good pairs is far cheaper than training a separate reward model and running PPO, and is often enough for tone and style changes.

---

## 14. Summary

### 14.1 Key takeaways

- Preference losses learn from pairs of chosen and rejected responses to the same prompt.
- The core form is −log σ(score_chosen − score_rejected), the Bradley-Terry loss.
- DPO uses log probability changes relative to a frozen reference model as the score, scaled by β.
- DPO starts at loss ln 2 ≈ 0.693 and needs no separate reward model.

### 14.2 Important points to remember

- Run SFT before preference training.
- Count only response tokens in the log probabilities.
- Watch length and other shortcuts; evaluate with held out comparisons.
- The next lesson starts the Optimizers module with SGD, the simplest way to turn gradients into weight updates.

### 14.3 Quick revision

Preference losses train on chosen and rejected pairs using −log σ of a score difference. Reward models use it with scalar rewards, and DPO uses it with log probability changes against a frozen reference model scaled by β, starting at ln 2. Variants such as IPO, KTO, ORPO and SimPO change the data needs or remove the reference model. The next lesson starts the Optimizers module with SGD, the simplest way to turn gradients into weight updates.

