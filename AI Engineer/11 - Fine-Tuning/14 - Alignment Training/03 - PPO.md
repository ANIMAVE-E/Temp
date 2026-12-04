# PPO

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/ppo

The previous lesson covered reward models which learn to score how good a response is. This lesson covers PPO (Proximal Policy Optimization) the algorithm classically used inside RLHF to update a model with those reward scores in a stable way.

![A model generating a response a reward model scoring it PPO updating the model to favor higher-scoring responses](../images/ppo/1785869461799-517723671.png)

*This is exactly what PPO does: it uses a reward model's scores to update a language model favoring responses that score higher while keeping updates stable.*

---

## 1. Introduction

### 1.1 What is it?

PPO (Proximal Policy Optimization) is a reinforcement learning algorithm published by Schulman and colleagues at OpenAI in 2017. In RLHF the language model is the policy. It writes answers to prompts a reward model scores them and PPO updates the model towards higher scoring answers. The word proximal is the key idea. Each update is kept close to the previous policy by clipping the probability ratio between the new and old model.

### 1.2 Why does it exist?

Plain policy gradient methods can take one huge step that wrecks the model because the reward signal is noisy. Earlier fixes such as TRPO kept steps small with a hard constraint that was complex to compute. PPO gets a similar effect with a simple clipped objective that is easy to implement and works well with mini batches. For language models a second safety net is added on top. A KL penalty keeps the policy close to the starting SFT model so it does not drift into gibberish that happens to fool the reward model.

### 1.3 Why should you learn it?

PPO was the algorithm behind InstructGPT and the early ChatGPT style RLHF pipelines. Newer methods such as DPO in the next lesson and GRPO which reasoning models use are easiest to understand as changes to the PPO setup. Knowing which part of PPO each method removes or keeps helps you pick the right one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a new driver learning in Bengaluru traffic with an instructor who has dual brakes. The learner tries things and the instructor says good or bad after each stretch. If the learner suddenly tries something wild the instructor presses the brake. Learning continues but no single move can be too big. PPO's clip is that brake and the KL penalty is the instructor reminding the learner not to forget the basics from driving school.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has an SFT chat model and a reward model trained on 50,000 human comparisons. They want the chat model to score higher on that reward model without losing its fluency or learning to game the scores. PPO with a KL penalty gives them a controlled way to do this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The reward model from the previous lesson only scores answers. It does not tell the model how to change its weights. PPO is the step that turns scores on sampled answers into gradient updates while keeping each update small and the model close to where it started.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Policy | The language model being trained. Its action at each step is the next token |
| Rollout | Answers sampled from the current policy for a batch of prompts |
| Reference model | A frozen copy of the SFT model used for the KL penalty |
| Value model (critic) | A model that predicts the expected future reward from each token position. It is used to compute advantages |
| Advantage | How much better an action turned out than the value model expected. Usually computed with GAE (generalized advantage estimation) |
| Probability ratio | new probability of an action divided by its probability under the policy that generated the rollout |
| Clipping | Limiting the ratio to the range 1 minus epsilon to 1 plus epsilon in the objective. epsilon is usually 0.2 |
| KL penalty | A per token penalty of beta times (log pi minus log pi_ref) subtracted from the reward |

### 3.2 Fundamental principles

PPO maximises the clipped surrogate objective. For each token it computes the ratio r = pi_new / pi_old and the advantage A. The objective is the minimum of r times A and clip(r, 1 minus epsilon, 1 plus epsilon) times A. If an action was good (A above zero) the model gains nothing from pushing r above 1.2. If it was bad (A below zero) it gains nothing from pushing r below 0.8. Inside that window the update behaves like a normal policy gradient. Outside it the gradient is zero so one batch cannot move the policy too far.

![A direct update potentially causing drastic model changes compared with PPO limiting how much the model can change per step](../images/ppo/1785869464569-44611465.png)

*This comparison is exactly why PPO became the standard trusted choice for reward-based training prioritizing stability.*

### 3.3 Important components

- Policy model: the model being trained which starts from the SFT checkpoint.
- Reference model: a frozen SFT copy for the KL penalty.
- Reward model: the frozen scorer from the previous lesson which gives one score per full answer.
- Value model: a trainable critic often initialised from the reward model which estimates expected reward per token.
- The clipped objective and the KL penalty which together keep updates small and stop the policy drifting.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sample a batch of prompts and generate answers with the current policy. Store the log probability of every generated token.
> - Score each full answer with the reward model.
> - Subtract a per token KL penalty using the reference model to get the shaped reward.
> - Run the value model and compute advantages with GAE.
> - For a few epochs over this batch update the policy with the clipped objective and the value model with a regression loss.
> - Throw the batch away and repeat with fresh samples from the updated policy.

### 4.2 Internal processing

PPO is an online method. Every iteration needs fresh answers from the current policy which is the slow part since generation is token by token. The stored old log probabilities let PPO reuse the same rollout for a few gradient steps. The ratio tells it how far the policy has already moved on that data and clipping stops further movement once the ratio leaves the window.

![The model generating a response reward model assigning a score PPO computing a clipped update model shifting toward higher-reward behavior](../images/ppo/1785869467203-796556266.png)

*This flow is exactly how PPO turns a reward model's scores into safe incremental improvements to a language model.*

### 4.3 Data flow

The reward model gives a score only at the end of the answer. The KL penalty gives a small signal at every token. GAE spreads the final score back over earlier tokens using the value model's predictions so each token gets an advantage that says whether it helped.

![PPO clipping updates to prevent one bad update from destabilizing the model keeping training smooth and reliable](../images/ppo/1785869469497-154753554.png)

*This is exactly why PPO earned a reputation as one of the more stable and reliable reinforcement learning algorithms available.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram shows the loop. Prompts go to the policy which generates answers. The reward model scores them and the reference model provides the KL term. Advantages from the value model feed the clipped update and the improved policy generates the next batch.

![A language model in a PPO loop combining reward scores with clipped updates iteratively improving achieving stable gradual alignment](../images/ppo/1785869471612-817110329.png)

*This end-to-end view is exactly how PPO fits as the core training loop inside a classic RLHF pipeline.*

### 5.2 Component interaction

- The next lesson covers DPO which learns from preference pairs directly with no reward model and no PPO loop.
- This connects directly to reward models from the previous lesson which supply the score PPO maximises.
- It also connects to RLHF at the start of this module which is the three stage pipeline of SFT reward model and PPO.

### 5.3 Scalability considerations

Classic PPO for RLHF keeps four models in play: policy value reference and reward model. For a 7B policy that can mean four 7B sized models plus generation. Frameworks reduce this by sharing weights with LoRA adapters running generation on a fast engine such as vLLM and placing models on different GPUs. GRPO drops the value model and uses the average reward of several answers to the same prompt as the baseline which is one reason it became popular for training reasoning models.

### 5.4 Where it fits in production

PPO sits after SFT and reward model training. Today many teams use DPO style offline methods for most preference tuning and keep PPO or GRPO style online RL for cases with a reliable reward such as math answers that can be checked code that must pass tests or a strong reward model.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch code in section 7. It shows the KL shaped reward and which of four token updates get clipped.

### 6.2 Intermediate example

Train a classic control agent such as CartPole with Stable Baselines3 PPO on a CPU and watch the clip fraction and approximate KL in the logs. The same quantities appear when PPO trains a language model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team aligning a 7B assistant runs PPO with a reward model trained on their own comparisons. They watch the mean reward the KL to the reference and sample answers every 50 steps. When the reward keeps rising but answers start getting longer and full of flattery they stop and raise the KL coefficient because the policy has begun to exploit the reward model.

---

## 7. Code Implementation

### 7.1 Complete implementation

This PyTorch script shows the two pieces that make PPO safe for language models. First it computes a KL shaped reward for one answer. Then it computes the clipped policy loss for four tokens and prints the gradients.

```python
import torch


def shaped_reward(rm_score, policy_logps, ref_logps, kl_coef=0.05):
    kl = (policy_logps - ref_logps).sum()
    return rm_score - kl_coef * kl


def ppo_policy_loss(new_logps, old_logps, advantages, clip_eps=0.2):
    ratio = torch.exp(new_logps - old_logps)
    unclipped = ratio * advantages
    clipped = torch.clamp(ratio, 1 - clip_eps, 1 + clip_eps) * advantages
    loss = -torch.min(unclipped, clipped).mean()
    return loss, ratio


rm_score = torch.tensor(2.0)
policy_tokens = torch.tensor([-1.2, -0.4, -2.0])
ref_tokens = torch.tensor([-1.5, -0.9, -2.4])
print("Shaped reward:", round(shaped_reward(rm_score, policy_tokens, ref_tokens).item(), 3))

old_logps = torch.tensor([-1.0, -1.0, -1.0, -1.0])
new_logps = torch.tensor([-0.9, -0.5, -1.1, -1.5], requires_grad=True)
advantages = torch.tensor([1.0, 1.0, -1.0, -1.0])

loss, ratio = ppo_policy_loss(new_logps, old_logps, advantages)
loss.backward()
print("Ratios:", [round(r, 3) for r in ratio.tolist()])
print("Loss:", round(loss.item(), 4))
print("Gradients:", [round(g, 4) for g in new_logps.grad.tolist()])

```

Running the file prints this.

```text
Shaped reward: 1.94
Ratios: [1.105, 1.649, 0.905, 0.607]
Loss: -0.1501
Gradients: [-0.2763, 0.0, 0.2262, 0.0]
```

### 7.2 Code explanation

- shaped_reward subtracts kl_coef times the summed log probability gap between the policy and the reference model from the reward model score. Here 2.0 minus 0.05 times 1.2 gives 1.94.
- ratio is exp(new log prob minus old log prob) for each token.
- Token 1 has a positive advantage and a ratio of 1.105 inside the window so it gets a normal gradient that raises its probability.
- Token 2 also has a positive advantage but its ratio 1.649 is above 1.2 so the clipped term wins and the gradient is zero.
- Token 3 has a negative advantage inside the window so it is pushed down. Token 4 is already below 0.8 so it gets no further push.

### 7.3 Best coding practices

- Use a maintained implementation such as TRL OpenRLHF or veRL rather than writing PPO for language models yourself. TRL has reorganised its PPO trainer across releases so follow the docs for your installed version.
- Start with standard values such as clip epsilon 0.2 a small KL coefficient and a few PPO epochs per batch.
- Normalise advantages within a batch and whiten rewards if the trainer supports it.
- Log samples regularly since reward curves alone hide reward hacking.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL which provides PPO and the related GRPO trainer for language models.
- OpenRLHF and veRL which are designed for large scale RLHF with Ray and vLLM.
- Stable Baselines3 and CleanRL for PPO on classic RL tasks which are good for learning the algorithm.

### 8.2 Frameworks

Large PPO runs combine a training framework such as DeepSpeed or FSDP with a fast generation engine such as vLLM. Ray is often used to place the policy reference reward and value models on different GPUs.

### 8.3 Tools

Weights and Biases or TensorBoard track mean reward KL to the reference clip fraction value loss and response length. These five curves tell you most of what is going wrong in a PPO run.

### 8.4 When to use each

Use PPO or GRPO when you have a reliable reward signal and the compute for online generation. Use DPO from the next lesson or KTO when you only have fixed preference data and want a cheaper offline method.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clipping keeps each update small which makes training far more stable than plain policy gradients.
- It is online so it learns from the model's own current answers and can keep improving past the quality of the original data.
- It works with any reward model or programmatic reward such as unit tests.

### 9.2 Drawbacks

- It needs several models in memory and slow generation in every iteration.
- It has many hyperparameters and runs can be unstable.
- The policy can learn to exploit weaknesses in the reward model which is called reward hacking.

### 9.3 Trade-offs

PPO trades simplicity and cost for flexibility. It can optimise any reward and learn from fresh samples but it is harder and more expensive to run than offline methods such as DPO.

### 9.4 Common mistakes

- Setting the KL coefficient too low so the policy drifts and starts gaming the reward model.
- Trusting a rising reward curve without reading sample answers.
- Forgetting to normalise advantages which makes the effective learning rate swing between batches.
- Using a reward model that was trained on a very different prompt distribution.

---

## 10. Best Practices

### 10.1 Industry standards

Common defaults are clip epsilon 0.2 a KL penalty or an adaptive KL target a few PPO epochs per rollout and a learning rate around 1e-6 for full fine tuning of a 7B model. Most teams start from the defaults of their framework and change one thing at a time.

### 10.2 Optimization techniques

Generate rollouts with vLLM keep the reference and reward models in lower precision and use LoRA on the policy and value models to save memory.

### 10.3 Performance recommendations

Track clip fraction and approximate KL each step. A clip fraction that stays very high means updates are too large so lower the learning rate or the number of PPO epochs.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI introduced PPO in 2017 and used it in the InstructGPT paper (2022) to align GPT-3 with human feedback. That recipe of SFT then a reward model then PPO became the template for RLHF.

### 11.2 Anthropic

Anthropic's 2022 paper on training a helpful and harmless assistant with RLHF used PPO against a preference model trained on human comparisons.

### 11.3 Meta

Meta described using rejection sampling followed by PPO to align Llama 2-Chat in its 2023 paper.

### 11.4 DeepSeek

DeepSeek introduced GRPO a PPO variant without a value model in its DeepSeekMath paper and used it for later reasoning models.

### 11.5 Open source RLHF frameworks

Hugging Face TRL OpenRLHF and veRL all ship PPO implementations so smaller teams can run the same algorithm on their own GPUs.

### 11.6 Production architecture

A typical RLHF cluster has a generation service a training job for the policy and value models frozen reference and reward models and a monitoring dashboard for reward KL and sample answers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the PPO clipped loss and run it on a toy problem. Use Stable Baselines3 PPO on CartPole and then write your own clipped loss function and check it gives the same clip fraction pattern on stored rollouts.

### 12.2 Step-by-step implementation

1. Train CartPole with Stable Baselines3 PPO and save logs for clip fraction and approximate KL.
2. Write the ppo_policy_loss function from section 7.
3. Try clip epsilon values 0.1 0.2 and 0.4 on the same rollouts and see how many tokens get zero gradient.
4. Add the KL shaped reward and see how a larger coefficient lowers the reward of answers far from the reference.

### 12.3 Production-ready approach

For a real language model use TRL or OpenRLHF with a trained reward model start from default hyperparameters run on a small model first and only scale up once reward KL and sample quality all look healthy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using the log probabilities of the prompt tokens as well as the answer tokens in the ratio. Another is a mismatch between the tokenizer or chat template of the policy and the reward model so the reward model scores garbled text.

### 13.2 Debugging techniques

If reward rises fast while KL explodes the policy is hacking the reward model. If reward is flat check advantage normalisation and the learning rate. Always read a few generated answers before trusting any curve.

### 13.3 Monitoring

Monitor mean reward KL to the reference clip fraction value loss and average response length during training.

### 13.4 Logging

Log every hyperparameter the reward model version the prompt set and a fixed set of sample generations at regular steps.

### 13.5 Security

A policy optimised hard against a reward model can find harmful shortcuts the reward model misses. Keep safety evaluations and red team prompts in your release checks.

### 13.6 Cost optimization

Generation dominates PPO cost so a fast inference engine and shorter maximum answer lengths save the most compute. Small pilot runs catch bad settings before a full run.

---

## 14. Summary

### 14.1 Key takeaways

- PPO updates the policy with a clipped objective so the probability ratio stays near 1 for each batch.
- In RLHF a KL penalty against the SFT reference model is added to the reward.
- It needs policy value reference and reward models and fresh generations every iteration.

### 14.2 Important points to remember

- Watch reward KL clip fraction and sample answers together.
- GRPO drops the value model and DPO drops the whole online loop.
- The next lesson covers DPO which learns from preference pairs directly with no reward model and no PPO loop.

### 14.3 Quick revision

PPO samples answers scores them with a reward model minus a KL penalty computes advantages with a value model and updates the policy with a clipped ratio so no single step moves it too far. The next lesson covers DPO which learns from preference pairs directly with no reward model and no PPO loop.

