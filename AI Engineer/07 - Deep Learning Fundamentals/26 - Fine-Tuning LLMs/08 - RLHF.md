# RLHF

*AI Engineer › Deep Learning Fundamentals › Fine-Tuning LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/rlhf

The previous lesson covered supervised fine-tuning where a model imitates labelled answers. SFT teaches what to say but never which answers to avoid. This lesson covers RLHF which improves an SFT model using human comparisons between its own answers.

![Human feedback on model outputs used to train the model via reinforcement learning aligning it with human preferences](../images/rlhf/1785844190892-364634402.png)

*This is exactly what RLHF does: it uses human feedback and reinforcement learning to align a model's behavior with what people actually prefer.*

---

## 1. Introduction

### 1.1 What is it?

RLHF stands for reinforcement learning from human feedback. People compare two or more answers from the model to the same prompt and mark which one is better. A reward model is trained to predict those choices. Then the language model is optimised with reinforcement learning usually PPO to produce answers the reward model scores highly while staying close to the original SFT model.

### 1.2 Why does it exist?

Many qualities such as helpfulness honesty tone and safety are hard to capture in one perfect written answer. They are much easier to judge by comparison. Saying answer A is better than answer B is faster and more consistent than writing the ideal answer. The approach was shown for robot and game tasks by Christiano and colleagues in 2017 and applied to language models in OpenAI's InstructGPT paper in 2022.

### 1.3 Why should you learn it?

RLHF and its successors shaped the behaviour of ChatGPT Claude Llama Chat and most other assistants. Even if you never run PPO yourself you will meet reward models preference data and words like reward hacking and KL penalty in every post training discussion. Understanding RLHF also makes DPO in the next lesson easy to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef refines a recipe by having tasters compare two versions and pick their favorite rather than being told an exact numeric recipe score. RLHF refines a model the same way using human comparisons between responses rather than fixed correct answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds it hard to write a single perfect example response for every possible situation but people can easily say which of two responses is better. RLHF uses exactly this kind of comparison feedback to improve the model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without RLHF it would be much harder to train a model on qualities like tone helpfulness or safety that are easier to judge by comparison than to define with a single fixed labeled example.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RLHF | Reinforcement learning from human feedback. Optimising a model against a reward learned from human preferences |
| Preference pair | A prompt with a chosen answer and a rejected answer |
| Reward model | A model that takes a prompt and an answer and outputs one number. Higher means humans would prefer it more |
| Bradley-Terry loss | The pairwise loss -log sigmoid(r_chosen - r_rejected) used to train the reward model |
| Policy | The language model being optimised. It starts as the SFT model |
| Reference model | A frozen copy of the SFT model used to keep the policy from drifting too far |
| KL penalty | A cost on how far the policy's token probabilities move away from the reference model |
| PPO | Proximal Policy Optimization. The reinforcement learning algorithm used in classic RLHF |
| Reward hacking | The policy finding answers that score high on the reward model without being genuinely better |

### 3.2 Fundamental principles

RLHF has three stages. First an SFT model. Second a reward model trained on preference pairs with the Bradley-Terry loss. Third reinforcement learning where the policy writes answers the reward model scores them and PPO updates the policy. The reward used in the third stage is r(x, y) minus beta times log of pi(y|x) over pi_ref(y|x). The second term is the KL penalty. Without it the policy quickly learns odd text that fools the reward model.

![A model generating several candidate responses humans ranking these responses and the model training to prefer highly ranked responses](../images/rlhf/1785776405059-613384365.png)

*This ranking and preference-based training loop is exactly what makes RLHF different from the fixed labeled examples used in supervised fine-tuning covered in the previous lesson.*

### 3.3 Important components

- An SFT model from the previous lesson used as the starting policy and as the frozen reference model.
- Preference data where humans picked the better of two or more answers.
- A reward model usually initialised from the SFT model with a scalar head on top.
- An RL algorithm such as PPO with a KL penalty against the reference model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from an SFT model.
> - Sample two or more answers per prompt and have people rank them. InstructGPT labellers ranked between 4 and 9 answers per prompt.
> - Turn rankings into chosen and rejected pairs and train a reward model with the pairwise loss.
> - Run PPO. The policy generates answers the reward model scores them the KL penalty is subtracted and the policy is updated.
> - Evaluate with fresh human judgements and repeat with new preference data if needed.

### 4.2 Internal processing

The reward model sees the prompt and an answer and returns one number. Training only cares about the difference between the chosen and rejected scores so the absolute values have no meaning. During PPO four models are in play: the policy the frozen reference model the reward model and a value model that estimates expected reward. Holding all four in memory is why classic RLHF is expensive.

![Human rankings of responses training a reward model to predict human preference and this reward guiding further training of the language model](../images/rlhf/1785776406372-567296004.png)

*This reward model is exactly what allows human preferences to be applied at scale without needing a human to rank every single training example directly.*

### 4.3 Data flow

Prompts flow to the policy which writes answers. Answers flow to the reward model for a score and to the reference model for the KL term. The combined reward flows into PPO which updates the policy. Fresh human comparisons flow back periodically to retrain the reward model as the policy changes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered using a separate reward model to guide training. The next lesson covers DPO achieving a similar goal without needing a separate reward model.

![This lesson covering using a separate reward model to guide training and the next lesson covering DPO achieving a similar goal without a separate reward model](../images/rlhf/1785776407749-512417860.png)

*DPO covered next offers a more direct alternative to the reward model approach used by RLHF in this lesson.*

### 5.2 Component interaction

- RLHF starts from the SFT model from the previous lesson and keeps a frozen copy of it as the reference.
- The reward model replaces a human judge so millions of answers can be scored.
- The KL penalty ties the RL stage back to the SFT model.
- DPO in the next lesson removes the separate reward model and the RL loop but keeps the same preference data and the same KL idea.

### 5.3 Scalability considerations

Human labelling is the slow part. Teams speed it up by asking for comparisons instead of written answers and by using AI feedback where a strong model labels preferences. This is called RLAIF and Anthropic's Constitutional AI paper is a well known example. On the compute side PPO needs several models in memory and many generation steps so it costs far more than SFT.

### 5.4 Where it fits in production

RLHF or a simpler preference method is usually the last training stage before a chat model is released. Product teams rarely run full PPO themselves. They more often collect preference data from users such as thumbs up and thumbs down and use it with DPO or to train a reward model for ranking answers.

---

## 6. Examples

### 6.1 Beginner example

Prompt: "Is it safe to share my OTP with a bank caller?" Answer A says no and explains that banks never ask for OTPs. Answer B says it is fine if the caller sounds official. A labeller marks A as chosen and B as rejected. That single comparison is one preference pair. Thousands of such pairs form the reward model's training data.

### 6.2 Intermediate example

Work out the shaped reward used by PPO. Say the reward model gives an answer r = 2.0. The policy now gives this answer a log probability 5 higher than the reference model did and beta = 0.1. The KL penalty is 0.1 x 5 = 0.5 so the reward PPO sees is 2.0 - 0.5 = 1.5. If the policy drifts further to a log ratio of 20 the penalty becomes 2.0 and the reward drops to 0. That is how the KL term stops the policy from chasing the reward model too far.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the InstructGPT paper human evaluators preferred answers from a 1.3 billion parameter RLHF model over answers from the 175 billion parameter GPT-3. Meta's Llama 2-Chat used two separate reward models for helpfulness and safety and combined rejection sampling with PPO across several rounds of fresh human preference data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example of stage two of RLHF. It trains a small reward model on three preference pairs with the Bradley-Terry loss and then checks that chosen answers now score higher than rejected ones. The PPO stage needs generation at scale so it is described in text rather than code.

```python
import torch
import torch.nn.functional as F
from transformers import AutoModelForSequenceClassification, AutoTokenizer

torch.manual_seed(0)
name = "distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(name)
reward_model = AutoModelForSequenceClassification.from_pretrained(name, num_labels=1)

preferences = [
    ("How do I reset my UPI PIN?",
     "Open your UPI app, choose the bank account, tap Reset UPI PIN and verify with your debit card details.",
     "Just figure it out yourself."),
    ("Is it safe to share my OTP with a bank caller?",
     "No. Banks never ask for your OTP. Do not share it and report the call to your bank.",
     "Sure, share it if they sound official."),
    ("Suggest a quick breakfast.",
     "Try poha with peanuts and lemon. It takes about fifteen minutes.",
     "Food."),
]

def score(prompt, response):
    inputs = tokenizer(prompt, response, return_tensors="pt", truncation=True)
    return reward_model(**inputs).logits.squeeze()

optimizer = torch.optim.AdamW(reward_model.parameters(), lr=2e-5)
reward_model.train()
for epoch in range(4):
    total = 0.0
    for prompt, chosen, rejected in preferences:
        r_chosen = score(prompt, chosen)
        r_rejected = score(prompt, rejected)
        loss = -F.logsigmoid(r_chosen - r_rejected)
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch} pairwise loss {total / len(preferences):.3f}")

reward_model.eval()
with torch.no_grad():
    for prompt, chosen, rejected in preferences:
        gap = score(prompt, chosen) - score(prompt, rejected)
        print(f"{prompt[:30]:30s} chosen minus rejected = {gap.item():+.2f}")
```

Output on CPU:

```text
epoch 0 pairwise loss 0.698
epoch 1 pairwise loss 0.670
epoch 2 pairwise loss 0.620
epoch 3 pairwise loss 0.602
How do I reset my UPI PIN?     chosen minus rejected = +0.47
Is it safe to share my OTP wit chosen minus rejected = +0.33
Suggest a quick breakfast.     chosen minus rejected = +0.27
```

Transformers also prints a load report saying the classifier weights are newly initialised. That is expected because the reward head is new. The loss starts near log 2 = 0.693 which is what a random reward model gets and falls as it learns the preferences. Every gap ends positive so the model now ranks the chosen answer higher for all three prompts.

### 7.2 Code explanation

- AutoModelForSequenceClassification with num_labels=1 adds a head that outputs one scalar. That scalar is the reward.
- score feeds the prompt and answer together because the same answer can be good for one prompt and bad for another.
- -F.logsigmoid(r_chosen - r_rejected) is the Bradley-Terry loss. It only depends on the difference between the two scores.
- In real RLHF the reward model is usually the SFT language model with a scalar head and is trained on tens of thousands of pairs.
- The trained reward model is then frozen and used to score answers during PPO.

### 7.3 Best coding practices

- Check reward model accuracy on held out pairs. It should pick the human choice well above 50 percent.
- Normalise rewards before PPO so the scale does not destabilise training.
- Tune beta for the KL penalty and watch KL during training.
- Inspect high reward samples by hand regularly to catch reward hacking.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL with RewardTrainer for reward models and trainers for PPO style RLHF and DPO.
- OpenRLHF and veRL for large scale distributed RLHF.
- Hugging Face Transformers and PEFT for the underlying models and LoRA adapters.

### 8.2 Frameworks

Large labs run RLHF on distributed training stacks with separate workers for generation and training because PPO alternates between producing answers and updating weights.

### 8.3 Tools

Preference collection tools such as Argilla and Label Studio show two answers side by side for labellers. Public preference datasets such as Anthropic HH-RLHF and UltraFeedback are useful for practice.

### 8.4 When to use each

Use full RLHF with PPO when you have a strong reward signal a large compute budget and the need for online learning from fresh samples. Use DPO from the next lesson when you have a fixed preference dataset and want a simpler stable setup.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns from comparisons which are easier and cheaper to collect than perfect written answers.
- Teaches the model what to avoid not just what to say.
- Improved human ratings of helpfulness and harmlessness in published results such as InstructGPT.

### 9.2 Drawbacks

- Complex pipeline with several models and many hyperparameters.
- PPO training can be unstable and expensive.
- Reward hacking where the policy exploits flaws in the reward model.
- Can make models verbose or overly agreeable if labellers favour long or flattering answers.

### 9.3 Trade-offs

RLHF gives finer control over behaviour than SFT but adds cost complexity and the risk of optimising a flawed proxy. The KL penalty and fresh human evaluation are the main safeguards.

### 9.4 Common mistakes

- Setting beta too low so the policy drifts and starts producing strange text.
- Trusting reward model scores without human spot checks.
- Using preference data from a small group of labellers with similar views.
- Never refreshing the reward model as the policy moves into new regions.

---

## 10. Best Practices

### 10.1 Industry standards

The standard order is pretraining then SFT then preference optimisation. Labs report running several rounds where new preference data is collected on the latest model.

### 10.2 Optimization techniques

Write clear labelling guidelines measure agreement between labellers and include safety focused comparisons. Separate reward models for helpfulness and safety as in Llama 2 make trade-offs easier to control.

### 10.3 Performance recommendations

Judge the final model with fresh human evaluation or a trusted model judge rather than with the same reward model used for training. Track length and refusal rates because both often shift after RLHF.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's InstructGPT paper in 2022 described the SFT plus reward model plus PPO pipeline and OpenAI said ChatGPT was trained with a similar method.

### 11.2 Anthropic

Anthropic published research on training a helpful and harmless assistant with RLHF and released the HH-RLHF preference dataset. Its Constitutional AI paper replaced many human safety labels with AI feedback.

### 11.3 Meta

The Llama 2 paper describes RLHF with separate helpfulness and safety reward models and several rounds of rejection sampling and PPO.

### 11.4 Google DeepMind

DeepMind co-authored the 2017 deep reinforcement learning from human preferences paper with OpenAI. Google's Gemini technical reports list RLHF as part of post training.

### 11.5 Production architecture

A typical pipeline collects comparisons from labellers and users trains a reward model runs PPO or a simpler preference method against it and evaluates with fresh human ratings before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a reward model for customer support answers and use it to rank candidate replies.

### 12.2 Step-by-step implementation

1. Write 100 to 300 support prompts and generate two answers for each with a small chat model.
2. Label the better answer in each pair using clear guidelines.
3. Train a reward model with the Bradley-Terry loss as in section 7.1 and measure its accuracy on held out pairs.
4. Use it for best of n sampling: generate four answers per new prompt and return the highest scored one.

### 12.3 Production-ready approach

Best of n with a reward model gives much of the benefit of RLHF without any RL training. For a production version add fresh human checks on the top ranked answers and retrain the reward model as new data arrives.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are swapping chosen and rejected columns forgetting the KL penalty or reference model and scoring answers without the prompt. Each makes training look fine while optimising the wrong thing.

### 13.2 Debugging techniques

If reward rises but quality falls the policy is reward hacking. Read the highest reward samples look for repeated phrases or excess length and raise beta or improve the reward model with new comparisons.

### 13.3 Monitoring

Track mean reward KL to the reference model answer length and refusal rate during training. A fast rising KL is an early sign of drift.

### 13.4 Logging

Log the preference dataset version labeller guidelines reward model version beta and PPO settings for every run.

### 13.5 Security

Screen labellers and preference data for manipulation. Poisoned preferences can teach harmful behaviour and the reward model will faithfully learn it.

### 13.6 Cost optimization

Use LoRA for the policy and reward model share weights where possible and consider DPO or best of n sampling when full PPO is not affordable.

---

## 14. Summary

### 14.1 Key takeaways

- RLHF learns from human comparisons not from written answers.
- A reward model trained with -log sigmoid(r_chosen - r_rejected) predicts preferences.
- PPO optimises the policy against the reward minus a KL penalty to the SFT reference.

### 14.2 Important points to remember

- Reward hacking is the main risk and the KL penalty and human checks are the main defences.
- RLHF needs the policy reference reward and value models in memory which makes it costly.
- The next lesson covers DPO which learns from the same preference pairs without a separate reward model or RL loop.

### 14.3 Quick revision

RLHF turns human comparisons into a reward model then uses PPO with a KL penalty to push the SFT model towards preferred answers. It works well but is complex and expensive. The next lesson covers DPO which reaches a similar goal directly from preference pairs with a simple classification style loss.

