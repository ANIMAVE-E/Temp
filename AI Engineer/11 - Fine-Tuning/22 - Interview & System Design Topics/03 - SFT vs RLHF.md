# SFT vs RLHF

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sft-vs-rlhf

The previous lesson compared LoRA and QLoRA which is a question about memory. This lesson compares SFT and RLHF which is a question about training signals. They are not rival methods. They are two stages that together turn a raw pretrained model into a helpful assistant and interviewers want to hear exactly what each stage adds.

![A pretrained base model with SFT teaching instruction following and RLHF refining preferences two complementary stages producing a helpful assistant](../images/sft-vs-rlhf/1785875686419-42288959.png)

*This is exactly the relationship this lesson clarifies: SFT and RLHF are two complementary stages not competing alternatives that together produce a genuinely helpful assistant.*

---

## 1. Introduction

### 1.1 What is it?

SFT (Supervised Fine-Tuning) trains the model on written examples of good answers. For each prompt it maximises the probability of the reference response token by token with cross-entropy loss. RLHF (Reinforcement Learning from Human Feedback) trains the model on judgements instead of examples. Humans compare two answers and pick the better one. A reward model learns those preferences. Then the model is optimised to produce answers the reward model scores highly while staying close to the SFT model.

### 1.2 Why does it exist?

SFT can only imitate. Its quality is capped by the demonstrations and it gets no signal about what a bad answer looks like. Writing a perfect answer is slow and expensive but picking the better of two answers is fast and people agree on it more often. RLHF exists to use that cheaper and richer signal. In the InstructGPT paper (OpenAI 2022) labelers preferred outputs of a 1.3B model trained with SFT plus RLHF over outputs of the 175B GPT-3 base model.

### 1.3 Why should you learn it?

Almost every chat model you use was built with SFT followed by some form of preference training. In interviews you will be asked why both are needed and why SFT comes first and what replaced classic PPO-based RLHF in many teams. Knowing the losses and the data each stage needs lets you answer with substance instead of slogans.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new trainee at a Bengaluru call centre first studies a binder of model call scripts and copies them. That is SFT. After a few weeks a team lead listens to pairs of recorded calls and says which one handled the customer better. The trainee slowly learns what good looks like even for calls no script covered. That is RLHF.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company fine-tuned a model on five thousand tutor answers. It follows the format well but it is often long-winded and sometimes confidently wrong. Writing more perfect answers is costly. Their tutors can however rank two candidate answers in a few seconds each. The team needs to know whether more SFT data or a preference stage will fix the problem and what each will cost.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> What is SFT was covered in the Supervised Fine-Tuning module and RLHF and reward models and PPO and DPO in the Alignment Training module. Each was explained on its own. This lesson puts them side by side so you can explain how the stages divide the work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| SFT | Supervised Fine-Tuning: cross-entropy training on prompt and reference response pairs |
| RLHF | Reinforcement Learning from Human Feedback: optimising the model against a reward learned from human preference comparisons |
| Preference pair | One prompt with a chosen response and a rejected response |
| Reward model | A model that outputs a score for a prompt and response and is trained so chosen beats rejected |
| Reference model | A frozen copy of the SFT model used to keep the trained policy from drifting too far |
| KL penalty | A cost for moving the policy's probabilities away from the reference model |
| DPO | Direct Preference Optimization: learns from preference pairs directly with no separate reward model or RL loop |

### 3.2 Fundamental principles

The two stages differ in the data they use and in the signal they give the model.

| Aspect | SFT | RLHF |
|---|---|---|
| Data | Prompt with one good response | Prompt with a chosen and a rejected response |
| Signal | Copy these exact tokens | This answer is better than that one |
| Loss | Cross-entropy on response tokens | Reward model loss then reward minus KL penalty (PPO) or DPO loss |
| Learns about bad answers | No | Yes through rejected responses |
| Models in memory | One (plus adapters if using LoRA) | Up to four with PPO: policy and reference and reward and value |
| Stability | Simple and stable | Sensitive to hyperparameters and prone to reward hacking |
| Typical role | Teach format and skills and domain behaviour | Refine helpfulness and tone and safety |

![SFT learning from labeled instruction and response pairs compared with RLHF learning from human preference comparisons and reward signals](../images/sft-vs-rlhf/1785875688417-212661212.png)

*This comparison is exactly why SFT and RLHF address different aspects of model behavior making them complementary rather than competing techniques.*

### 3.3 Important components

- Demonstration data for SFT: a few thousand high quality examples often matter more than a huge noisy set.
- Preference data for RLHF: pairs ranked by humans or by a strong model acting as judge.
- Reward model: usually initialised from the SFT model with a scalar output head.
- KL penalty against the reference model: stops the policy from exploiting weaknesses in the reward model.
- Evaluation after each stage: so you can tell which stage helped and which one hurt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a pretrained base model that only continues text.
> - SFT: train on prompt and response pairs with the loss computed on response tokens only.
> - Collect preferences: sample two or more answers from the SFT model per prompt and have people rank them.
> - Train a reward model so that the chosen answer gets a higher score than the rejected one.
> - RL stage: generate answers and score them and update the policy with PPO to increase reward minus a KL penalty.
> - Evaluate and repeat rounds of preference collection if needed.

### 4.2 Internal processing

During SFT the model sees the whole prompt and response but the loss is averaged only over response tokens. So it learns to answer rather than to repeat prompts. The reward model is trained with a pairwise loss: minus log sigmoid of the reward of the chosen answer minus the reward of the rejected one. During PPO each generated answer gets a score equal to reward minus beta times the log ratio between policy and reference probabilities. That second term is the KL penalty. DPO folds these steps into one loss. It raises the policy's log probability of chosen answers relative to the reference and lowers it for rejected answers.

![A pretrained base model with SFT training on instruction-response pairs first RLHF refining behavior with preference data final model following instructions and matching preferences](../images/sft-vs-rlhf/1785875690065-108558912.png)

*This flow is exactly the standard sequence most modern chat assistants follow combining these two stages in order.*

### 4.3 Data flow

A common interview framing asks why you need both SFT and RLHF and what each stage contributes. Data flows from demonstrations into SFT and then from the SFT model's own sampled answers into preference labels. Those labels feed the reward model or DPO. A short answer you can give:

> 💡 **Sample interview answer**
> 
> SFT teaches the model what a good answer looks like by imitation. It needs written demonstrations and gives no signal about bad answers. RLHF teaches the model which of its own answers people prefer. Comparisons are cheaper than demonstrations and also penalise bad behaviour. SFT goes first because preference training needs a model that already produces sensible answers to compare. Today many teams replace PPO with DPO or similar methods because they are simpler and cheaper.

![Common interview framing asking why you need both SFT and RLHF and what each stage actually contributes](../images/sft-vs-rlhf/1785875691704-3290078.png)

*This is exactly the kind of question this lesson prepares a clear confident answer for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complete post-training pipeline has a data layer with demonstration and preference datasets and a training layer with an SFT job followed by a reward model job and an RL job or a single DPO job. An evaluation layer checks the model after every stage. The SFT checkpoint is reused three times: as the starting point of the policy and as the frozen reference and often as the starting point of the reward model.

![A complete alignment pipeline with SFT stage followed by RLHF or DPO stage model progressively refined production-ready helpful assistant produced](../images/sft-vs-rlhf/1785875693252-546240278.png)

*This end-to-end view is exactly how SFT and RLHF fit together as sequential stages in a complete alignment pipeline.*

### 5.2 Component interaction

- This builds on What is SFT and the SFT Training Pipeline from the Supervised Fine-Tuning module.
- Reward Models and PPO and DPO and ORPO and KTO from the Alignment Training module are the preference stage options.
- Preference Losses from the Loss Functions module explains the pairwise loss used here.
- The next lesson explains why QLoRA uses NF4 which is a design decision about data types.

### 5.3 Scalability considerations

SFT scales like ordinary training with one model in memory. PPO-based RLHF needs the policy and the reference and the reward model and a value model. It also spends time generating answers inside the training loop. So it costs several times more GPU memory and time than SFT. DPO needs only the policy and a frozen reference and no generation. That is a big reason many teams moved to it.

### 5.4 Where it fits in production

Open model reports show the same shape. Meta's Llama 2 Chat used SFT followed by RLHF with rejection sampling and PPO. Meta's Llama 3 report describes rounds of SFT and rejection sampling and DPO. For domain assistants most companies run SFT on their own data and add a DPO stage when tone or refusals or verbosity need fixing.

---

## 6. Examples

### 6.1 Beginner example

Run SFT on a small model with a few thousand customer support pairs. It now answers in the right format and style. But when two answers are both valid it has no idea which one customers like better. The code in section 7 shows the SFT loss it was trained with.

### 6.2 Intermediate example

Take that SFT model and generate two answers for each of two thousand prompts. Ask agents to pick the better one. Train with DPO on those pairs. Answers become shorter and more direct because the agents kept rejecting padded responses. SFT data alone never expressed that preference.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A banking assistant team runs SFT on compliance approved answers so the model learns the required disclaimers and format. It then collects preferences from its support staff on sampled answers and trains with DPO to reduce unnecessary refusals and long answers. It compares the SFT checkpoint and the DPO checkpoint on the same evaluation set before choosing which one to ship.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script computes the four losses or objectives behind the two stages with plain Python numbers. Probabilities and rewards are made up so you can see how each signal behaves.

```python
import math


def sft_loss(token_probs, is_response):
    losses = [-math.log(p) for p, keep in zip(token_probs, is_response) if keep]
    return sum(losses) / len(losses)


def reward_model_loss(reward_chosen, reward_rejected):
    margin = reward_chosen - reward_rejected
    return -math.log(1 / (1 + math.exp(-margin)))


def rlhf_objective(reward, logp_policy, logp_reference, beta=0.1):
    kl_estimate = logp_policy - logp_reference
    return reward - beta * kl_estimate


def dpo_loss(pol_chosen, ref_chosen, pol_rejected, ref_rejected, beta=0.1):
    margin = beta * ((pol_chosen - ref_chosen) - (pol_rejected - ref_rejected))
    return -math.log(1 / (1 + math.exp(-margin)))


token_probs = [0.30, 0.20, 0.90, 0.80, 0.70]
is_response = [False, False, True, True, True]
print(f"SFT loss on response tokens only: {sft_loss(token_probs, is_response):.4f}")

print(f"Reward model loss, good ranking: {reward_model_loss(1.5, 0.4):.4f}")
print(f"Reward model loss, wrong ranking: {reward_model_loss(0.4, 1.5):.4f}")

print(f"RLHF objective, stays close to SFT model: {rlhf_objective(2.0, -12.0, -12.5):.4f}")
print(f"RLHF objective, drifts far from SFT model: {rlhf_objective(2.2, -5.0, -30.0):.4f}")

print(f"DPO loss before training: {dpo_loss(-40.0, -40.0, -42.0, -42.0):.4f}")
print(f"DPO loss after training: {dpo_loss(-35.0, -40.0, -50.0, -42.0):.4f}")
```

Running it prints:

```text
SFT loss on response tokens only: 0.2284
Reward model loss, good ranking: 0.2873
Reward model loss, wrong ranking: 1.3873
RLHF objective, stays close to SFT model: 1.9500
RLHF objective, drifts far from SFT model: -0.3000
DPO loss before training: 0.6931
DPO loss after training: 0.2410
```

### 7.2 Code explanation

- sft_loss averages minus log probability only over response tokens. The two prompt tokens are masked out as SFT trainers do.
- reward_model_loss is the pairwise Bradley-Terry loss. It is small when the chosen answer scores higher and large when the ranking is wrong.
- rlhf_objective is what PPO maximises per sample: reward minus beta times how far the policy moved from the reference. A slightly higher reward is not worth a large drift.
- dpo_loss starts at log 2 (0.6931) when policy and reference are equal. It falls as the policy raises the chosen answer and lowers the rejected one relative to the reference.

### 7.3 Best coding practices

- Mask prompt tokens in SFT so the loss covers only the response.
- Start the preference stage from the SFT checkpoint and use that same checkpoint as the reference model.
- Generate preference pairs from the SFT model itself so the data matches what the model actually produces.
- Track the KL to the reference and the reward together. Rising reward with exploding KL usually means reward hacking.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL: trainers for SFT and reward modelling and DPO and GRPO and other online RL methods.
- Hugging Face PEFT: lets both stages train LoRA adapters instead of full weights.
- OpenRLHF and verl: open source frameworks for large scale PPO and GRPO training across many GPUs.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth support SFT and DPO as config driven stages. That makes it easy to run SFT and then DPO with the same dataset tooling.

### 8.3 Tools

Labelling tools such as Argilla or Label Studio collect pairwise preferences. A strong LLM used as a judge can produce AI feedback when human labels are too slow or costly. Evaluation suites from the Evaluation module measure each stage separately.

### 8.4 When to use each

Use SFT when you need new skills or a new format or domain knowledge in the model's answers. Add a preference stage when outputs are acceptable but you want to steer qualities such as helpfulness or tone or length or safety. Those are easier to judge than to write.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- SFT is simple and stable and cheap and works with any trainer.
- SFT reliably teaches output format and domain style.
- RLHF learns from comparisons which are faster to collect and include negative signal.
- RLHF can push quality beyond the demonstrations because the model learns from its own improved samples.

### 9.2 Drawbacks

- SFT is capped by demonstration quality and can teach the model to imitate confident wrong answers.
- PPO-based RLHF needs several models in memory and careful tuning.
- The policy can exploit flaws in the reward model. This is called reward hacking and often shows up as longer or flattering answers.
- Preference data reflects the labelers' biases including a known preference for longer answers.

### 9.3 Trade-offs

SFT trades expressiveness for simplicity. RLHF trades simplicity and compute for a richer signal. DPO sits in the middle: it uses preference data but avoids the reward model and RL loop. It is an offline method though and does not learn from fresh samples during training.

### 9.4 Common mistakes

- Treating SFT and RLHF as alternatives instead of stages.
- Running RLHF or DPO on a raw base model. Preference methods expect answers that are already sensible.
- Setting the KL penalty or DPO beta too low so the model drifts and starts gaming the reward.
- Judging the preference stage only by reward score instead of by an independent evaluation set.

---

## 10. Best Practices

### 10.1 Industry standards

The common recipe is SFT first and then a preference stage. Classic RLHF with PPO is still used by large labs. DPO and its variants are the default for most teams because they need far less infrastructure. For tasks with checkable answers such as maths or code many teams now use RL with automatic rewards (for example GRPO with test based rewards) instead of human preferences.

### 10.2 Optimization techniques

Use LoRA for both stages to save memory. With LoRA the frozen base with adapters disabled can act as the reference model so no second copy is needed. Consider ORPO which merges SFT and preference learning into one stage when compute is tight.

### 10.3 Performance recommendations

Evaluate after SFT and again after the preference stage on the same held out set. Include checks for length and refusals and factual accuracy and not only win rates. Preference training can quietly trade accuracy for style.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma technical reports describe instruction tuning with supervised fine-tuning followed by reinforcement learning from human feedback.

### 11.2 OpenAI

OpenAI's InstructGPT paper (2022) set out the SFT then reward model then PPO recipe that ChatGPT later followed.

### 11.3 Meta

Llama 2 Chat used SFT followed by RLHF with rejection sampling and PPO. The Llama 3 report describes SFT combined with rejection sampling and DPO.

### 11.4 Anthropic

Anthropic's Constitutional AI paper adds RL from AI feedback: a model judges responses against written principles in place of some human labels.

### 11.5 Amazon

Amazon Bedrock offers supervised fine-tuning of foundation models as a managed service. Preference tuning of open models with libraries such as TRL runs as ordinary SageMaker training jobs.

### 11.6 Microsoft

Microsoft's Phi-3 technical report describes post-training with supervised fine-tuning followed by direct preference optimization.

### 11.7 Production architecture

A typical production pipeline stores demonstration and preference datasets with versions. It runs SFT and evaluates. Then it runs DPO or RLHF and evaluates again. It ships whichever checkpoint wins on the business evaluation set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the script from section 7 into a small experiment that shows how DPO's beta and the RLHF KL penalty control drift.

### 12.2 Step-by-step implementation

1. Write five preference pairs with made up policy and reference log probabilities.
2. Compute the average DPO loss for beta values of 0.05 and 0.1 and 0.5.
3. Compute the RLHF objective for a set of answers whose reward rises as KL rises and find which answer PPO would prefer.
4. Write two lines on what a too small beta would do to a real model.

### 12.3 Production-ready approach

In a real project use TRL with a small open model. Run SFT on a few thousand pairs and then DPO on a few thousand preference pairs generated from the SFT model. Compare both checkpoints on a held out evaluation set that measures accuracy and length and refusals.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are forgetting to mask prompt tokens in SFT and using a reference model that is not the SFT checkpoint. Another is applying the chat template differently in SFT and in preference data. Reward hacking is the most common behaviour bug. The model learns to write longer or more flattering answers because the reward model likes them.

### 13.2 Debugging techniques

If the preference stage makes things worse first check that the SFT model was good on its own. Then read a sample of chosen and rejected pairs for label noise. Then plot reward and KL over training and look for the point where answers start drifting.

### 13.3 Monitoring

For DPO watch the reward margins and accuracy reported by the trainer and the average answer length. For PPO watch reward and KL and response length together.

### 13.4 Logging

Log the dataset versions and the order of stages and beta or KL settings and the checkpoint each stage started from for every model you train.

### 13.5 Security

Both stages can be poisoned. A few bad demonstrations or flipped preference labels can teach unsafe behaviour. Review data sources and keep safety evaluations in the gate after every stage.

### 13.6 Cost optimization

Spend first on clean SFT data because it is the cheapest stage to run. Use DPO instead of PPO unless you need online learning. Use a strong LLM judge to pre-label preferences and have humans review only the uncertain pairs.

---

## 14. Summary

### 14.1 Key takeaways

- SFT and RLHF are complementary stages and not competing alternatives.
- SFT imitates demonstrations with cross-entropy on response tokens.
- RLHF learns from comparisons through a reward model and an RL step with a KL penalty.
- DPO learns from the same preference pairs without a reward model or RL loop.

### 14.2 Important points to remember

- Run SFT first so preference training starts from a model that gives sensible answers.
- Keep the SFT checkpoint as the reference model.
- Watch for reward hacking and evaluate each stage separately.
- The next lesson explains why QLoRA uses the NF4 data type.

### 14.3 Quick revision

SFT teaches by example and RLHF teaches by comparison. SFT comes first and then a preference stage refines helpfulness and tone and safety. PPO-based RLHF needs a reward model and several models in memory. DPO gets similar benefits from the same pairs with a single loss. The next lesson explains why QLoRA uses NF4.

