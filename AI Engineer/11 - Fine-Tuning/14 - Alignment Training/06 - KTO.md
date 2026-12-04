# KTO

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/kto

The previous lesson covered ORPO combining fine-tuning and preference training. This lesson covers KTO Kahneman-Tversky Optimization an alignment method that works with individually labeled good or bad responses instead of requiring paired comparisons.

![Individual responses labeled good or bad with no paired comparison needed model learning to favor good and avoid bad responses](../images/kto/1785869673262-774653824.png)

*This is exactly what KTO does: it trains a model using individually labeled responses good or bad without needing pairs of chosen and rejected examples.*

---

## 1. Introduction

### 1.1 What is it?

KTO (Kahneman-Tversky Optimization) is an offline alignment method from Ethayarajh and colleagues at Contextual AI and Stanford (2024). It trains a model from single responses that are each labelled desirable or undesirable for a prompt. Unlike DPO it does not need a chosen and a rejected answer to the same prompt. Its loss borrows two ideas from the prospect theory of Daniel Kahneman and Amos Tversky. People judge outcomes against a reference point and they feel losses more strongly than equal gains.

### 1.2 Why does it exist?

Paired preference data is slow and costly to collect. Someone has to see two answers to the same prompt side by side and pick one. Most products instead log single signals such as a thumbs up a thumbs down a copied answer or a support ticket that was reopened. KTO was built so that this plentiful single label data can be used for alignment directly. The paper also showed that the data does not need to be balanced. KTO stayed competitive with DPO even after most of the desirable examples were thrown away.

### 1.3 Why should you learn it?

Many teams in India building assistants for banking support or edtech already have months of thumbs up and thumbs down logs but no paired comparisons. KTO lets them turn those logs into an alignment run with the same tooling they use for DPO. Learning it also deepens your understanding of DPO because both use the same implicit reward. The only difference is how that reward is turned into a loss.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a restaurant on Zomato. Diners rate their own meal with a thumbs up or down. Nobody eats two meals and says which was better. The owner still learns a lot from these single ratings by comparing each one with what a normal day looks like. A bad review hurts more than a good review helps so the owner pays extra attention to complaints. KTO learns from single labels in the same way. It compares each answer with a reference point and can weigh bad answers more heavily.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Pune runs a support assistant that answers about 50,000 queries a day. The chat widget has a thumbs up and a thumbs down button and they have collected around 2 lakh labelled answers. Collecting paired comparisons would mean hiring annotators for weeks. With KTO they filter the logs for quality and train directly on prompt plus answer plus label rows.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> DPO from earlier in this module and ORPO from the previous lesson both need a chosen and a rejected answer for the same prompt. If you only have single labels you would have to invent pairs by matching a liked answer with a disliked answer to the same prompt which throws away most of your data. KTO uses every labelled answer on its own.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| KTO | Kahneman-Tversky Optimization an alignment loss that learns from single desirable or undesirable labels |
| Desirable response | An answer labelled good for its prompt such as one that got a thumbs up |
| Undesirable response | An answer labelled bad for its prompt such as one that got a thumbs down |
| Implicit reward | log pi_theta(y\|x) minus log pi_ref(y\|x) which is how much more likely the trained policy makes the answer than the frozen reference model |
| Reference point z0 | An estimate of the KL divergence between the policy and the reference model for the batch. Rewards are judged as gains or losses against it |
| beta | Controls how far the policy may move from the reference model. 0.1 is the usual default |
| Desirable and undesirable weights | lambda_D and lambda_U which scale the loss for good and bad examples and fix class imbalance |

### 3.2 Fundamental principles

DPO pushes the chosen answer's implicit reward above the rejected answer's reward for the same prompt. KTO has no partner answer to compare against. It compares each answer's implicit reward with a reference point z0 instead. For a desirable answer the value is lambda_D times sigmoid(beta times (r minus z0)). For an undesirable answer it is lambda_U times sigmoid(beta times (z0 minus r)). The loss is the weight minus the value averaged over the batch so the model gains by lifting good answers above z0 and pushing bad answers below it. The sigmoid flattens out at both ends which makes KTO less sensitive to a few extreme or noisy labels.

![DPO needing paired chosen and rejected responses compared with KTO working with individually labeled good or bad responses](../images/kto/1785869675850-370874819.png)

*This comparison is exactly why KTO can work with a much wider range of naturally occurring feedback data than paired methods.*

### 3.3 Important components

- Policy model: the model being trained. It usually starts from an SFT checkpoint.
- Reference model: a frozen copy of the starting model used to compute the implicit reward and the reference point.
- Labelled data: rows of prompt plus completion plus a true or false label. Prompts may repeat and good and bad counts do not need to match.
- Reference point z0: estimated per batch by scoring completions paired with the wrong prompts. It is clamped at zero and treated as a constant so no gradient flows through it.
- Loss weights: lambda_D and lambda_U chosen so that lambda_D times the number of desirable rows divided by lambda_U times the number of undesirable rows lies between about 1 and 4/3 as the paper suggests.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from an SFT model and make a frozen copy as the reference.
> - Turn logs into rows of prompt completion and a true or false label.
> - For each batch compute the summed log probability of every completion under the policy and under the reference.
> - Estimate z0 from mismatched prompt and completion pairs in the same batch.
> - Compute the KTO loss with beta and the two weights then update the policy.
> - Evaluate on held out prompts and compare with the SFT model and if possible with DPO.

### 4.2 Internal processing

For every row the trainer runs the prompt and completion through both models and sums the token log probabilities of the completion. The difference is the implicit reward r. To build the reference point it shifts completions inside the batch so that each completion sits next to an unrelated prompt. The average reward on these mismatched pairs approximates how far the policy has drifted from the reference overall. That number is clamped at zero and used as z0 without gradients. Desirable rows are then rewarded for r above z0 and undesirable rows for r below it.

![Individual feedback collected responses labeled desirable or undesirable model trained to increase desirable and decrease undesirable outputs](../images/kto/1785869677667-600746394.png)

*This flow is exactly how KTO achieves alignment using data that is often much easier and cheaper to collect than paired comparisons.*

### 4.3 Data flow

Because each row is scored on its own the data pipeline is simple. You do not need to group answers by prompt or throw away prompts that only got one kind of label. This is also why KTO handles imbalanced data well. If you have 80% thumbs up and 20% thumbs down you raise lambda_U so both kinds of rows pull with similar total strength.

![KTO's simpler data requirement being easier to collect than paired comparisons and working with naturally occurring thumbs up or down feedback](../images/kto/1785869679287-299207752.png)

*This is exactly why KTO fits well with feedback data many products already collect naturally from users.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram shows the pipeline. Logged answers with thumbs labels are cleaned and turned into labelled rows. The policy and a frozen reference model score each row. The KTO loss uses those scores and the batch reference point to update the policy. The result is evaluated before it replaces the current model.

![A base model trained using KTO on individually labeled feedback favoring desirable over undesirable outputs simpler data collection](../images/kto/1785869680778-823978428.png)

*This end-to-end view is exactly how KTO fits into an alignment pipeline built around simpler individual feedback rather than paired comparisons.*

### 5.2 Component interaction

- The next lesson covers Constitutional AI which uses a written set of principles to guide alignment.
- This connects to DPO from earlier in this module because KTO uses the same implicit reward and a similar beta.
- It also connects to ORPO from the previous lesson which needs pairs but drops the reference model while KTO keeps the reference model but drops the pairs.

### 5.3 Scalability considerations

Compute cost is close to DPO. Each step needs forward passes through the policy and the frozen reference plus extra passes for the mismatched pairs used to estimate z0. You can precompute reference log probabilities once to save memory. LoRA adapters from the PEFT lesson work with KTO which lets a 7B or 8B model train on a single 24 GB or 48 GB GPU.

### 5.4 Where it fits in production

KTO fits after SFT as the alignment step when your feedback is single labels. Teams often run it on a schedule. Fresh thumbs up and down logs are filtered then used for a new KTO run and the result is checked on a fixed evaluation set before release. When paired data is also available many teams run both KTO and DPO and keep the better model.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch code in section 7. It scores four answers two good and two bad and shows that the gradient raises the log probability of the good ones and lowers it for the bad ones.

### 6.2 Intermediate example

Take a small instruct model such as Qwen2.5-0.5B-Instruct and a public dataset in KTO format such as trl-lib/kto-mix-14k. Train with TRL's KTOTrainer and LoRA for one epoch and compare answers before and after on 20 held out prompts.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support assistant team exports three months of chats with thumbs labels. They drop rows where the user never read the answer and rows with personal data. They find 85% thumbs up so they set the undesirable weight higher to balance the classes. After one KTO epoch on their SFT model they check refusal rates and accuracy on 500 fixed prompts and release only if both improve.

---

## 7. Code Implementation

### 7.1 Complete implementation

This PyTorch script implements the KTO loss for one batch. It uses made up sequence log probabilities for four answers and two mismatched pairs for the reference point. Then it runs backward to show which way each answer is pushed.

```python
import torch


def kto_loss(policy_logps, ref_logps, labels, kl_estimate, beta=0.1, w_good=1.0, w_bad=1.0):
    rewards = policy_logps - ref_logps
    z0 = kl_estimate.clamp(min=0).detach()
    good = labels.bool()
    value_good = w_good * torch.sigmoid(beta * (rewards - z0))
    value_bad = w_bad * torch.sigmoid(beta * (z0 - rewards))
    value = torch.where(good, value_good, value_bad)
    weight = torch.where(good, torch.full_like(rewards, w_good), torch.full_like(rewards, w_bad))
    return (weight - value).mean(), rewards, z0


policy_logps = torch.tensor([-42.0, -55.0, -38.0, -61.0], requires_grad=True)
ref_logps = torch.tensor([-45.0, -52.0, -40.0, -58.0])
labels = torch.tensor([1, 0, 1, 0])

mismatched_policy = torch.tensor([-70.0, -66.0])
mismatched_ref = torch.tensor([-71.0, -67.5])
kl_estimate = (mismatched_policy - mismatched_ref).mean()

loss, rewards, z0 = kto_loss(policy_logps, ref_logps, labels, kl_estimate)
loss.backward()

print("Implicit rewards:", rewards.tolist())
print("Reference point z0:", round(z0.item(), 3))
print("KTO loss:", round(loss.item(), 4))
print("Gradient on policy log probs:", [round(g, 4) for g in policy_logps.grad.tolist()])

```

### 7.2 Code explanation

- policy_logps and ref_logps are summed token log probabilities of each completion under the policy and the frozen reference model.
- rewards is the implicit reward r and labels marks rows 0 and 2 as desirable.
- kl_estimate averages rewards on completions paired with the wrong prompts. It is clamped at zero and detached to become z0.
- The loss is the weight minus the value so a good answer with reward well above z0 or a bad answer well below it adds little loss.
- The gradient is negative for the desirable rows so gradient descent raises their log probability. It is positive for the undesirable rows so it lowers theirs.

Running the file prints this.

```text
Implicit rewards: [3.0, -3.0, 2.0, -3.0]
Reference point z0: 1.25
KTO loss: 0.4321
Gradient on policy log probs: [-0.0062, 0.006, -0.0062, 0.006]
```

### 7.3 Best coding practices

- Use TRL's KTOTrainer with KTOConfig rather than writing the loss by hand. Its dataset format is prompt completion and a boolean label.
- Start from an SFT model and keep beta near 0.1 at first.
- Set desirable_weight and undesirable_weight so the weighted counts of good and bad rows are close.
- Clean the labels before training since a thumbs down can mean a slow reply rather than a wrong answer.

A minimal TRL run looks like this. It downloads a model and a dataset so it is shown for reference. Check the TRL docs for your version since trainer import paths change over releases.

```python
from datasets import load_dataset
from transformers import AutoModelForCausalLM, AutoTokenizer
from trl import KTOConfig, KTOTrainer

model_id = "Qwen/Qwen2.5-0.5B-Instruct"
model = AutoModelForCausalLM.from_pretrained(model_id)
tokenizer = AutoTokenizer.from_pretrained(model_id)

train_dataset = load_dataset("trl-lib/kto-mix-14k", split="train")

args = KTOConfig(
    output_dir="qwen-kto",
    beta=0.1,
    desirable_weight=1.0,
    undesirable_weight=1.0,
    per_device_train_batch_size=8,
    learning_rate=5e-7,
)
trainer = KTOTrainer(model=model, args=args, train_dataset=train_dataset, processing_class=tokenizer)
trainer.train()
```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL which ships KTOTrainer and KTOConfig and example datasets in KTO format.
- The original KTO code from Contextual AI released with the paper as part of its HALOs library of human aware losses.
- Fine tuning tools such as Axolotl that expose KTO as a training option on top of TRL.

### 8.2 Frameworks

Most teams run KTO through TRL directly or through a wrapper that adds config files and multi GPU launch. DeepSpeed or FSDP handle sharding for larger models and PEFT adds LoRA so only adapter weights are trained.

### 8.3 Tools

Feedback logging in your app is the data source. Label review tools such as Argilla or Label Studio help clean thumbs labels. lm-evaluation-harness and your own held out prompts measure whether the aligned model is actually better.

### 8.4 When to use each

Use KTO when your data is single labels or heavily imbalanced. Use DPO when you have good paired comparisons. Use ORPO when you want to fold SFT and preference learning into one run with pairs. Use PPO from the earlier lesson when you have a reward model and the compute for online training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It learns from single thumbs up or down labels that many products already log.
- It uses every labelled row instead of only prompts that have both a good and a bad answer.
- It tolerates imbalanced data through the two loss weights.
- The sigmoid value function saturates which makes it less sensitive to a few noisy labels.

### 9.2 Drawbacks

- A single label says less than a pair because the model never sees what a better answer to the same prompt looks like.
- It still needs a reference model in memory or precomputed reference log probabilities.
- Thumbs data is noisy and biased. Users rate tone speed and format as well as correctness.
- Results depend on the weights and beta so you need a held out evaluation to tune them.

### 9.3 Trade-offs

KTO trades the sharper signal of paired comparisons for data that is cheap and plentiful. When you have both kinds of data paired methods can win on quality. When only single labels exist KTO is usually far better than building a small set of artificial pairs.

### 9.4 Common mistakes

- Training on raw thumbs logs without removing spam duplicates and answers the user never read.
- Leaving both weights at 1.0 when 90% of rows are desirable so the model barely learns from the bad ones.
- Skipping SFT on a weak base model and expecting KTO alone to teach the output format.
- Judging the run only by training loss instead of a fixed held out evaluation.

---

## 10. Best Practices

### 10.1 Industry standards

The usual recipe is SFT first then KTO with beta around 0.1 and a small learning rate in the 5e-7 to 5e-6 range for full fine tuning (LoRA runs usually use larger rates). The weights follow the paper's rule so the weighted ratio of desirable to undesirable rows stays between 1 and 4/3.

### 10.2 Optimization techniques

Clean labels with simple rules first such as dropping answers shorter than a threshold or rows from known test users. Precompute reference log probabilities to free GPU memory. Train with LoRA when you only have one GPU.

### 10.3 Performance recommendations

Watch the rewards logged by the trainer. Desirable rewards should rise above the reference point and undesirable rewards should fall below it. If the KL estimate grows very fast lower the learning rate or raise beta.

---

## 11. Real Company Usage

### 11.1 Contextual AI and Stanford

KTO was introduced in the 2024 paper KTO Model Alignment as Prospect Theoretic Optimization by researchers at Contextual AI and Stanford. They also released their training code and a set of aligned models so others could compare losses.

### 11.2 Hugging Face

Hugging Face added KTOTrainer to TRL and published datasets in KTO format so anyone can run it with a few lines of code.

### 11.3 Open source fine tuning tools

Community fine tuning tools such as Axolotl list KTO next to DPO and ORPO so teams can switch methods by changing a config value.

### 11.4 Product teams with feedback buttons

Any product that logs thumbs up or down on AI answers such as support bots and coding helpers has data in the exact shape KTO needs. Whether a specific company uses KTO internally is rarely public so judge the method by your own experiments.

### 11.5 Production architecture

A typical setup has a feedback logger in the app a nightly job that filters and labels rows a KTO training job on a GPU cluster and an evaluation gate that compares the new model with the current one before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a script that takes a small list of prompts answers and thumbs labels computes the KTO loss with the function from section 7 and shows how changing the undesirable weight changes the loss and the gradients.

### 12.2 Step-by-step implementation

1. Write 8 to 10 rows of prompt answer and label with more good rows than bad.
2. Make up policy and reference log probabilities for each answer and compute rewards and z0.
3. Compute the loss with equal weights then with the undesirable weight raised to match the class ratio.
4. Print the gradients and check that bad rows now get a stronger push down.

### 12.3 Production-ready approach

For a real model clean your feedback logs into prompt completion label rows run TRL's KTOTrainer with LoRA on an SFT checkpoint and evaluate on fixed prompts against the SFT model. Keep the training config and data version with the checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a dataset with the label stored as a string such as yes or no instead of a boolean. Another is forgetting the chat template so the prompt format during training differs from serving.

### 13.2 Debugging techniques

Read 50 random rows with their labels before training. During training check that desirable and undesirable rewards move apart. If both move the same way the labels may be swapped or mostly noise.

### 13.3 Monitoring

After release track the thumbs down rate refusal rate and average answer length. A sudden jump in length or refusals often means the model learned a shortcut from biased labels.

### 13.4 Logging

Log the date range of the feedback the filtering rules the counts of good and bad rows beta the weights and the base checkpoint for every KTO run.

### 13.5 Security

Feedback buttons can be gamed. A group of users could thumbs up harmful answers to poison the data. Remove personal data rate limit feedback per user and review a sample before training.

### 13.6 Cost optimization

KTO reuses feedback you already log so the main cost is GPU time. LoRA and precomputed reference log probabilities keep that cost close to a DPO run of the same size.

---

## 14. Summary

### 14.1 Key takeaways

- KTO aligns a model from single desirable or undesirable labels without pairs.
- It uses the DPO implicit reward and compares it with a reference point z0 estimated from mismatched pairs.
- Separate weights for good and bad rows handle imbalanced feedback.

### 14.2 Important points to remember

- Start from an SFT model and keep beta near 0.1.
- Clean thumbs labels before training and balance the weights.
- The next lesson covers Constitutional AI which uses a written set of principles to guide alignment.

### 14.3 Quick revision

KTO turns thumbs up and thumbs down logs into an alignment signal. Each answer's implicit reward is pushed above a reference point if it was liked and below it if it was disliked with weights to balance the two. The next lesson covers Constitutional AI which uses a written set of principles to guide alignment.

