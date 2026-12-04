# Reward Models

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/reward-models

The previous module covered quantization for efficient deployment. This module turns to alignment training starting with reward models that learn to score how good a response is based on human preference comparisons.

![Human preference comparisons training a model to predict which response is preferred letting it score new responses](../images/reward-models/1785869359174-742097481.png)

*This is exactly what a reward model does: it learns from human preference comparisons to predict how good any given response actually is.*

---

## 1. Introduction

### 1.1 What is it?

A reward model takes a prompt and a response and returns one number that says how much people would like that response. In RLHF it is usually a copy of the SFT language model with the text generation head replaced by a linear head that outputs a single scalar from the hidden state of the last token. It is trained on pairs where people marked one response as chosen and the other as rejected.

### 1.2 Why does it exist?

Reinforcement learning needs a reward for every one of millions of generated responses and people cannot label that many. It is also much easier for a person to say which of two answers is better than to give an absolute score out of ten. A reward model turns a few hundred thousand pairwise judgments into a scoring function that can be called as often as training needs.

### 1.3 Why should you learn it?

Reward models sit at the centre of RLHF which you met in the Deep Learning Fundamentals course. They are also used for best of n sampling and for ranking and filtering synthetic data. Their flaws such as reward hacking explain many strange behaviours of chat models including long answers and excessive agreement.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A judge who has watched many competitions can eventually predict scores fairly reliably without needing every single expert to weigh in each time. A reward model learns to predict quality the same way after training on human judgments.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a customer support bot for an Indian bank has 30000 chats where agents picked the better of two drafted replies. They cannot ask agents to rate every reply the model produces during training. They train a reward model on those comparisons and use it to score millions of new replies during PPO and to pick the best of eight drafts at serving time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The preference losses lesson in the Loss Functions module introduced training on comparisons. The reward model is where that loss is used first. It learns a score r(prompt, response) such that chosen responses score higher than rejected ones and the next lesson PPO then trains the chat model to maximise that score.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reward model | A model that maps a prompt and response to one scalar score of human preference |
| Bradley-Terry model | Assumes P(chosen beats rejected) = sigmoid(r_chosen minus r_rejected) |
| Pairwise loss | Minus log sigmoid(r_chosen minus r_rejected) averaged over pairs |
| Preference dataset | Records of prompt plus chosen response plus rejected response |
| Pairwise accuracy | Share of held out pairs where the chosen response gets the higher score. The main reward model metric |
| Reward hacking | The policy finds outputs that get high reward without being better for people |
| Outcome and process reward models | ORMs score a final answer. PRMs score each reasoning step |

### 3.2 Fundamental principles

A language model predicts the next token. A reward model only scores. Its training signal is a difference of scores so only differences matter. Adding the same constant to every score changes nothing which is why teams often normalise rewards to mean zero before RL. A gap of 2 between two responses means the model thinks the first wins with probability sigmoid(2) which is about 0.88.

![A base language model generating text responses compared with a reward model scoring how good a response is](../images/reward-models/1785869361161-162400727.png)

*This comparison is exactly why a reward model is a separate specialized component rather than the same model doing both jobs.*

### 3.3 Important components

- Preference data from human labellers or AI judges. InstructGPT had labellers rank 4 to 9 responses per prompt and turned each ranking into all its pairs.
- A backbone language model usually initialised from the SFT model so it already understands the domain plus a scalar value head.
- The pairwise loss that pushes chosen scores above rejected scores and an evaluation set to measure pairwise accuracy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sample several responses per prompt from the SFT model.
> - Labellers pick the better response or rank them.
> - Initialise the reward model from the SFT model and add a scalar head.
> - Train with minus log sigmoid of the score gap for usually one epoch since more epochs overfit.
> - Check pairwise accuracy on held out pairs then use the model to score responses during PPO or best of n.

### 4.2 Internal processing

For each pair the prompt plus chosen response and the prompt plus rejected response both run through the same network. The hidden state of the final token goes through the linear head to give r_chosen and r_rejected. The loss is minus log sigmoid of r_chosen minus r_rejected so it is large when the model ranks the pair the wrong way and close to zero when it ranks it right with a clear gap. Gradients flow into both forward passes.

![Human reviewers comparing pairs of responses reward model trained on preference labels learning a quality score guiding further training](../images/reward-models/1785869362817-716743009.png)

*This flow is exactly how a reward model turns human judgment into a usable automatic training signal.*

### 4.3 Data flow

After training the reward model is frozen. During PPO every generated response is scored once and the score becomes the reward at the last token. The RL step also adds a KL penalty that keeps the policy close to the SFT model because the reward model is only accurate near the kind of text it was trained on. Reward models are also used offline to filter or rank synthetic training data.

![Reward models used for guiding RLHF training and for automatically evaluating new model outputs](../images/reward-models/1785869364790-494020090.png)

*This is exactly the dual role reward models play both during training and afterward for evaluation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base language model gets fine-tuned into a reward model using preference data scoring candidate responses for quality with those scores guiding alignment training of the main model.

![A base language model fine-tuned into a reward model using preference data scoring candidate responses guiding alignment training](../images/reward-models/1785869366427-29857970.png)

*This end-to-end view is exactly how a reward model fits into the broader alignment training pipeline covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers PPO the RL algorithm that trains the chat model to maximise this reward with a KL penalty.
- This connects to RLHF in the Deep Learning Fundamentals course where the reward model is step two of the pipeline.
- It also connects to DPO and ORPO later in this module which use the same Bradley-Terry idea but skip the separate reward model.

### 5.3 Scalability considerations

Reward models are usually as large as or larger than the policy because a weak judge is easy to fool. Gao and others showed in 2023 that as a policy optimises harder against a fixed reward model the true quality first rises and then falls. Bigger reward models and more preference data delay that fall.

### 5.4 Where it fits in production

In production the reward model is used inside RL training for best of n reranking at serving time and as a data filter. Many teams now combine learned reward models with rule based verifiers such as unit tests for code and exact answer checks for maths. DeepSeek-R1 for example used rule based accuracy and format rewards for its reasoning RL.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch script in section 7. It trains a tiny reward model on 2500 synthetic preference pairs with the Bradley-Terry loss and reports pairwise accuracy.

### 6.2 Intermediate example

Train a reward model with TRL on a slice of the trl-lib/ultrafeedback_binarized dataset starting from a small instruct model and check its pairwise accuracy on the test split.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 2 paper describes training two separate reward models one for helpfulness and one for safety on over a million binary comparisons. The RL stage combined their scores so that safety took over when a prompt was likely unsafe.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds synthetic preference pairs from a hidden human scoring rule that likes helpful words and dislikes dismissive ones. The reward model never sees that rule. It only sees which response in each pair was chosen and learns a score with the Bradley-Terry loss.

```python
import random
import torch
import torch.nn as nn
import torch.nn.functional as F

random.seed(0)
torch.manual_seed(0)

GOOD = ["steps", "example", "because", "please", "check", "here", "sure", "thanks"]
BAD = ["whatever", "idk", "no", "dunno", "later", "stupid"]
FILLER = ["the", "a", "it", "is", "you", "to", "and", "this", "that", "of"]
vocab = {w: i for i, w in enumerate(GOOD + BAD + FILLER)}

def make_response():
    words = random.choices(FILLER, k=random.randint(4, 10))
    words += random.choices(GOOD, k=random.randint(0, 3))
    words += random.choices(BAD, k=random.randint(0, 2))
    random.shuffle(words)
    return words

def hidden_human_score(words):
    return sum(w in GOOD for w in words) - 1.5 * sum(w in BAD for w in words) + random.gauss(0, 0.5)

def make_pair():
    a, b = make_response(), make_response()
    return (a, b) if hidden_human_score(a) > hidden_human_score(b) else (b, a)

pairs = [make_pair() for _ in range(3000)]
train_pairs, test_pairs = pairs[:2500], pairs[2500:]

class RewardModel(nn.Module):
    def __init__(self, vocab_size, dim=16):
        super().__init__()
        self.embed = nn.EmbeddingBag(vocab_size, dim, mode="sum")
        self.head = nn.Linear(dim, 1)
    def forward(self, batch):
        ids = torch.tensor([vocab[w] for words in batch for w in words])
        offsets = torch.tensor([0] + [len(w) for w in batch[:-1]]).cumsum(0)
        return self.head(torch.tanh(self.embed(ids, offsets))).squeeze(-1)

def pairwise_accuracy(model, data):
    with torch.no_grad():
        r_c = model([c for c, _ in data])
        r_r = model([r for _, r in data])
    return (r_c > r_r).float().mean().item()

model = RewardModel(len(vocab))
opt = torch.optim.Adam(model.parameters(), lr=1e-2)
print(f"Test pair accuracy before training: {pairwise_accuracy(model, test_pairs):.3f}")
for epoch in range(5):
    random.shuffle(train_pairs)
    for i in range(0, len(train_pairs), 64):
        batch = train_pairs[i:i + 64]
        r_chosen = model([c for c, _ in batch])
        r_rejected = model([r for _, r in batch])
        loss = -F.logsigmoid(r_chosen - r_rejected).mean()
        opt.zero_grad()
        loss.backward()
        opt.step()
print(f"Test pair accuracy after training:  {pairwise_accuracy(model, test_pairs):.3f}")

with torch.no_grad():
    for text in ["sure here is the example and steps", "idk whatever later", "it is the and this"]:
        print(f"{model([text.split()]).item():+.2f}  {text}")

```

Running the file on CPU prints this.

```text
Test pair accuracy before training: 0.508
Test pair accuracy after training:  0.876
+5.64  sure here is the example and steps
-5.78  idk whatever later
-0.59  it is the and this
```

An untrained model is a coin flip. After training it agrees with the hidden preference on about 88% of unseen pairs. The labels are noisy so 100% is not reachable which is also true for real human data where labellers agree with each other only about 70% to 77% of the time in the InstructGPT study.

### 7.2 Code explanation

- make_pair draws two responses and marks the one with the higher noisy hidden score as chosen just like a human labeller with some inconsistency.
- RewardModel sums word embeddings and maps them to one scalar. In a real reward model this is a transformer backbone with a scalar head on the last token.
- The loss -F.logsigmoid(r_chosen - r_rejected) is the Bradley-Terry pairwise loss used by InstructGPT and TRL.
- pairwise_accuracy is the main metric for any reward model.

### 7.3 Best coding practices

- Initialise from your SFT model and train for about one epoch with a small learning rate since reward models overfit quickly.
- Keep a held out preference set and track pairwise accuracy plus accuracy on hard pairs where labellers disagreed.
- Check for length bias by comparing the average reward of long and short responses with similar quality.

For a real model TRL's RewardTrainer does the same thing on a transformer. It expects a dataset with chosen and rejected columns. This needs a GPU and downloads the model and data.

```python
from datasets import load_dataset
from transformers import AutoModelForSequenceClassification, AutoTokenizer
from trl import RewardConfig, RewardTrainer

model_id = "Qwen/Qwen2.5-0.5B-Instruct"
tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForSequenceClassification.from_pretrained(model_id, num_labels=1)
model.config.pad_token_id = tokenizer.pad_token_id

dataset = load_dataset("trl-lib/ultrafeedback_binarized", split="train")

trainer = RewardTrainer(
    model=model,
    args=RewardConfig(output_dir="qwen-reward-model", per_device_train_batch_size=4, num_train_epochs=1),
    train_dataset=dataset,
    processing_class=tokenizer,
)
trainer.train()

```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL with RewardTrainer for Bradley-Terry reward models.
- OpenRLHF and veRL which train reward models and run PPO at large scale.
- RewardBench from AllenAI for comparing reward models on chat safety and reasoning pairs.

### 8.2 Frameworks

TRL OpenRLHF and veRL cover the full pipeline from SFT to reward modelling to PPO or GRPO. Pick TRL for single node work and OpenRLHF or veRL for multi node training.

### 8.3 Tools

Label Studio and Argilla collect pairwise human preferences. LLM judges can produce AI feedback labels at scale which is the idea behind RLAIF and Constitutional AI later in this module.

### 8.4 When to use each

Train a learned reward model when quality is subjective such as tone and helpfulness. Use rule based rewards when you can check correctness directly such as tests or exact answers. Use a process reward model when you want to score reasoning steps and not only the final answer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A reward model provides a scalable substitute for constant direct human evaluation.
- It captures qualities like tone and helpfulness that are hard to define with a single correct answer.

### 9.2 Drawbacks

- A fixed reward model can be gamed. Policies learn longer answers flattery or confident tone that score well without being better.
- It inherits labeller bias and inconsistency and it is unreliable on text far from its training data.
- Training and serving a second large model adds real GPU cost to RLHF.

### 9.3 Trade-offs

Reward models trade the reliability of direct human judgment for the scalability of an automated trained substitute.

### 9.4 Common mistakes

- Training a reward model on narrow or inconsistent preference data leading to unreliable scoring.
- Not monitoring for reward hacking where a model finds unintended ways to maximize reward score without genuinely improving.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice trains reward models on large diverse carefully reviewed preference datasets to reduce bias and inconsistency.

### 10.2 Optimization techniques

Regularly validate a reward model's scores against fresh human judgments to catch drift or reward hacking early.

### 10.3 Performance recommendations

Monitor downstream model behavior closely for signs of exploiting the reward model rather than genuinely improving.

---

## 11. Real Company Usage

### 11.1 OpenAI

The InstructGPT paper in 2022 trained a 6B reward model on labeller rankings and used it with PPO which became the standard RLHF recipe.

### 11.2 Anthropic

Anthropic released the HH-RLHF dataset of helpfulness and harmlessness comparisons which is still widely used to train reward models.

### 11.3 Meta

Llama 2 used separate helpfulness and safety reward models trained on over a million comparisons.

### 11.4 NVIDIA

NVIDIA released open reward models such as Llama-3.1-Nemotron-70B-Reward along with the HelpSteer preference datasets.

### 11.5 AllenAI

AllenAI built RewardBench a public benchmark that ranks open reward models on chat safety and reasoning.

### 11.6 DeepSeek

DeepSeek-R1 used rule based rewards for accuracy and format in reasoning RL and learned reward models for general helpfulness.

### 11.7 Production architecture

A typical production alignment pipeline trains a reward model first then uses it to guide further training of the main model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a best of n reranker. Generate several answers per prompt with a small model and pick the one your reward model scores highest.

### 12.2 Step-by-step implementation

1. Train or download a small reward model for example by running the TRL snippet on a slice of the data.
2. Generate 4 answers per prompt for 50 prompts with a small instruct model.
3. Score every answer and keep the top one per prompt.
4. Read the top and bottom answers yourself and note where the reward model got it wrong such as preferring longer answers.

### 12.3 Production-ready approach

A production-ready approach uses an established library for reward model training collects diverse preference data and monitors closely for reward hacking.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a missing pad token so the score is read from a padding position and not the last real token and a chat template that differs between reward model training and RL. Both give scores that look random. Training for several epochs is another common mistake since pairwise accuracy on held out data then drops.

### 13.2 Debugging techniques

Plot reward against response length. Read the highest scoring outputs during RL by hand. If reward keeps rising while human or judge ratings stall the policy is hacking the reward model and you should raise the KL penalty or retrain the reward model with new data.

### 13.3 Monitoring

Monitor reward model scores against periodic fresh human review to catch drift or reward hacking early.

### 13.4 Logging

Log the preference dataset and training configuration used for every reward model.

### 13.5 Security

Review reward model training data carefully since a poorly reviewed dataset can teach unintended or harmful preferences.

### 13.6 Cost optimization

A well-trained reward model reduces the need for expensive constant human review during alignment training.

---

## 14. Summary

### 14.1 Key takeaways

- A reward model is an LM with a scalar head trained so chosen responses score higher than rejected ones.
- The loss is minus log sigmoid of the score gap from the Bradley-Terry model and the main metric is pairwise accuracy.
- Policies can hack a fixed reward model so RL adds a KL penalty and teams monitor real quality.

### 14.2 Important points to remember

- Train on diverse consistent preference data to avoid unreliable scoring.
- Monitor for reward hacking during downstream training.
- The next lesson covers PPO an algorithm that uses reward scores to train a model.

### 14.3 Quick revision

A reward model learns one score per response from pairwise human preferences using the Bradley-Terry loss. It lets RL score millions of responses but can be gamed so it needs a KL penalty and checks. The next lesson covers PPO an algorithm that uses reward scores to train a model.

