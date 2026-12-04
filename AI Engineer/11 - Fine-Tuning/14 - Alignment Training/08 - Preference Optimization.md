# Preference Optimization

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/preference-optimization

The previous lesson covered Constitutional AI using written principles to guide alignment. This final lesson in the module steps back to look at preference optimization more broadly the overall goal that RLHF DPO ORPO KTO and Constitutional AI all work toward in their own different ways.

![Human values and expectations with multiple techniques available to encode them shaping model behavior to match preferences](../images/preference-optimization/1785869890741-885112504.png)

*This is exactly what preference optimization is about: encoding human values and expectations into a model's behavior using whichever specific techniques fit the situation best.*

---

## 1. Introduction

### 1.1 What is it?

Preference optimization is the family of post-training methods that change a model so it produces the responses people prefer. The training signal is not a single correct answer as in supervised fine-tuning. It is a judgement about which of several responses is better or whether one response is good or bad.

Every method in this module is a way to turn that judgement into gradient updates. RLHF with PPO learns a reward model and then optimises against it. DPO and ORPO learn directly from pairs of chosen and rejected answers. KTO learns from single thumbs up or thumbs down labels. Constitutional AI replaces most human labels with AI feedback guided by written principles.

### 1.2 Why does it exist?

Preference optimization exists because a model trained only to predict text copies whatever its training data contains. Supervised fine-tuning teaches format and tasks but it only shows one good answer per prompt. It never tells the model which of two plausible answers is better. Preference data carries that comparison so the model learns to rank its own outputs the way people do.

### 1.3 Why should you learn it?

This lesson ties together every technique in the module and gives you a framework for choosing between them. In interviews and in real projects the common question is not how does DPO work but which method should we use with the data we have. That choice decides what data you collect and how much compute you need.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Training a new employee involves many different tools like mentorship feedback and written guidelines all working toward the same broader goal of good performance. Preference optimization uses several techniques toward the same broader goal of good model behavior.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a Hinglish customer support assistant has three kinds of data. Agents have rated past bot replies with thumbs up or down. A small vendor project produced a few thousand pairs of better and worse answers. And some tasks such as computing an EMI have answers that code can check. The team needs a clear strategy for which method to use on which data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reward models and PPO and ORPO and KTO and Constitutional AI covered in this module are different tools for the same goal. Seeing them side by side shows what each needs as input and where each fits in a pipeline.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Preference data | Prompts with responses labelled as preferred or not preferred by people or by an AI judge |
| Paired preference | A prompt with a chosen and a rejected response. Used by reward models and DPO and ORPO |
| Unpaired feedback | A single response labelled good or bad. Used by KTO |
| Verifiable reward | A score computed by code such as unit tests passing or a maths answer being correct |
| Reference model | A frozen copy of the starting model used to stop the trained model drifting too far |
| Offline method | Trains on a fixed dataset of responses. DPO and ORPO and KTO are offline |
| Online method | Generates new responses during training and scores them. PPO and GRPO are online |

### 3.2 Fundamental principles

Most of these methods share one idea. They increase the probability of preferred responses relative to rejected ones while a KL penalty or a reference model keeps the new model close to where it started. They differ in what feedback they need and whether they generate fresh samples during training.

| Method | Feedback needed | Reference model | Online or offline |
|---|---|---|---|
| PPO based RLHF | Pairs to train a reward model | Yes | Online |
| DPO | Chosen and rejected pairs | Yes | Offline |
| ORPO | Chosen and rejected pairs. Combines SFT in one stage | No | Offline |
| KTO | Single good or bad labels | Yes | Offline |
| GRPO | A reward function or reward model | Optional KL to a reference | Online |
| Constitutional AI | Written principles plus AI feedback | Depends on the training method used | Either |

![Single technique choosing one method for the whole pipeline compared with combined approach using several techniques together strategically](../images/preference-optimization/1785869898376-934833466.png)

*This comparison is exactly the kind of strategic decision teams make when designing a real alignment pipeline.*

### 3.3 Important components

- The type of feedback you have decides the method. Pairs suit DPO or ORPO. Single labels suit KTO. Checkable answers suit online RL.
- Online methods can improve beyond the dataset but cost much more compute and are harder to tune.
- A strength parameter such as beta in DPO controls how far the model may move from the reference.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a supervised fine-tuned model.
> - Define what good behaviour means and write it down as labelling guidelines or principles.
> - Collect feedback in the form your method needs.
> - Train with the chosen method and a reference model or KL penalty.
> - Evaluate on held out prompts and safety tests before release.

### 4.2 Internal processing

Inside an offline method such as DPO the model computes the log probability of the chosen and the rejected response. The same is done with the frozen reference model. The difference between the two models is treated as an implicit reward. The loss pushes the chosen reward above the rejected reward. Inside an online method the model samples responses and a reward model or rule scores them and a policy gradient update raises the probability of high scoring samples.

![Defining good behavior choosing techniques like DPO PPO ORPO or KTO applying them resulting in a model aligned with preferences](../images/preference-optimization/1785869900352-857327084.png)

*This flow is exactly the overall process every specific alignment technique covered in this module ultimately serves.*

### 4.3 Data flow

Data flows from prompts and collected feedback into a preference dataset in the format the trainer expects. For DPO each row has a prompt and a chosen and a rejected response. For KTO each row has a prompt and a completion and a label. For GRPO each row has only a prompt because responses are generated and scored during training.

![Choosing among techniques based on available data type paired or individual feedback and desired simplicity versus control trade-off](../images/preference-optimization/1785869902163-723615354.png)

*This is exactly the decision framework covered throughout this module's individual lessons on RLHF DPO ORPO KTO and Constitutional AI.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical pipeline runs pretraining then supervised fine-tuning then one or more preference optimization stages. Some recent open models run DPO first and then an online RL stage with verifiable rewards for maths and code.

![A full fine-tuning pipeline with preference optimization techniques as a final stage refining behavior delivering a production-ready aligned model](../images/preference-optimization/1785869904914-481615674.png)

*This end-to-end view is exactly how preference optimization fits as the culminating stage in a complete fine-tuning pipeline.*

### 5.2 Component interaction

- The next module covers Evaluation starting with BLEU and moving through ROUGE and BERTScore and benchmark evaluation.
- This connects to every technique covered in this module since they all serve the goal of preference optimization.
- It also connects to supervised fine-tuning covered earlier in this course which comes before preference optimization in a full pipeline.

### 5.3 Scalability considerations

Offline methods scale like supervised fine-tuning because they only need forward and backward passes over a fixed dataset plus a reference model pass. Online methods also need fast generation during training which is often the largest cost. Precomputing reference log probabilities and using LoRA adapters reduce memory for offline methods.

### 5.4 Where it fits in production

Production alignment pipelines commonly combine several preference optimization techniques choosing each one based on available data and specific goals.

---

## 6. Examples

### 6.1 Beginner example

A team has 5000 chosen and rejected pairs from annotators. DPO is the natural first choice. The snippet below shows a minimal DPO run with Hugging Face TRL. It downloads a small model and a public preference dataset so run it on a GPU machine.

```python
from datasets import load_dataset
from transformers import AutoModelForCausalLM, AutoTokenizer
from trl import DPOConfig, DPOTrainer

model_name = "Qwen/Qwen2.5-0.5B-Instruct"
model = AutoModelForCausalLM.from_pretrained(model_name)
tokenizer = AutoTokenizer.from_pretrained(model_name)
train_dataset = load_dataset("trl-lib/ultrafeedback_binarized", split="train")

args = DPOConfig(output_dir="qwen-dpo", beta=0.1, per_device_train_batch_size=2)
trainer = DPOTrainer(model=model, args=args, train_dataset=train_dataset, processing_class=tokenizer)
trainer.train()

```

### 6.2 Intermediate example

A team has 50000 thumbs up and down ratings from production and no pairs. KTO can train on these directly so there is no need to pay for pairwise labelling. Later the team adds an online RL stage with a rule based reward for EMI calculations because those answers can be checked by code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Allen AI's open Tülu 3 recipe is a published example of combining methods. It runs supervised fine-tuning then DPO on preference data and then reinforcement learning with verifiable rewards on tasks such as maths where answers can be checked automatically.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below shows the core DPO loss on toy log probabilities and a simple decision function that maps the kind of feedback you have to a method. The toy numbers stand in for the summed token log probabilities a real trainer computes.

```python
import torch
import torch.nn.functional as F

def dpo_loss(policy_chosen, policy_rejected, ref_chosen, ref_rejected, beta=0.1):
    chosen_reward = beta * (policy_chosen - ref_chosen)
    rejected_reward = beta * (policy_rejected - ref_rejected)
    margin = chosen_reward - rejected_reward
    return -F.logsigmoid(margin).mean(), margin

def choose_technique(feedback, has_reward_model=False, needs_sft_too=False):
    if feedback == "verifiable":
        return "GRPO or another online RL method with a rule based reward"
    if feedback == "thumbs":
        return "KTO"
    if feedback == "pairs" and has_reward_model:
        return "PPO with the reward model"
    if feedback == "pairs" and needs_sft_too:
        return "ORPO"
    if feedback == "pairs":
        return "DPO"
    return "Collect feedback first or write principles for Constitutional AI style AI feedback"

if __name__ == "__main__":
    ref_chosen = torch.tensor([-12.0, -20.0])
    ref_rejected = torch.tensor([-11.0, -18.0])

    loss, margin = dpo_loss(ref_chosen, ref_rejected, ref_chosen, ref_rejected)
    print(f"Before training  loss={loss.item():.4f}  margins={margin.tolist()}")

    policy_chosen = torch.tensor([-9.0, -16.0])
    policy_rejected = torch.tensor([-15.0, -25.0])
    loss, margin = dpo_loss(policy_chosen, policy_rejected, ref_chosen, ref_rejected)
    print(f"After training   loss={loss.item():.4f}  margins={[round(m, 2) for m in margin.tolist()]}")

    print()
    for case in [
        {"feedback": "pairs"},
        {"feedback": "pairs", "needs_sft_too": True},
        {"feedback": "pairs", "has_reward_model": True},
        {"feedback": "thumbs"},
        {"feedback": "verifiable"},
    ]:
        print(f"{str(case):<50} -> {choose_technique(**case)}")

```

Running the file prints:

```text
Before training  loss=0.6931  margins=[0.0, 0.0]
After training   loss=0.3453  margins=[0.7, 1.1]

{'feedback': 'pairs'}                              -> DPO
{'feedback': 'pairs', 'needs_sft_too': True}       -> ORPO
{'feedback': 'pairs', 'has_reward_model': True}    -> PPO with the reward model
{'feedback': 'thumbs'}                             -> KTO
{'feedback': 'verifiable'}                         -> GRPO or another online RL method with a rule based reward
```

### 7.2 Code explanation

- dpo_loss computes the implicit reward of each response as beta times the difference between policy and reference log probabilities.
- Before training the policy equals the reference so both margins are zero and the loss is log 2 which is about 0.6931.
- After training the chosen answers became more likely and the rejected less likely so the margins are positive and the loss falls to 0.3453.
- choose_technique encodes the rule of thumb from this lesson. Real projects also weigh compute budget and team experience.

### 7.3 Best coding practices

- Choose the method based on the feedback you actually have rather than familiarity with one method.
- Start from a good SFT model because preference optimization refines behaviour and cannot fix a weak base.
- Tune beta or the KL coefficient and watch how far the model drifts from the reference.
- Evaluate on held out prompts after every stage so you know which stage helped.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL provides DPOTrainer and ORPOTrainer and KTOTrainer and GRPOTrainer and PPO support in one library.
- OpenRLHF and veRL are open frameworks focused on large scale online RL training.
- Published papers such as InstructGPT and DPO and KTO and the DeepSeek-R1 report describe the methods in detail.

### 8.2 Frameworks

Most modern alignment frameworks bundle several preference methods behind a similar trainer interface. Switching from DPO to KTO is often a change of trainer class and dataset format rather than a rewrite.

### 8.3 Tools

Evaluation tools covered in the next module measure whether preference optimization achieved its goal. Reward model accuracy on held out pairs and win rate against the previous model judged by people or an LLM are common checks.

### 8.4 When to use each

Use DPO for paired data and a simple setup. Use ORPO when you want to skip a separate SFT stage. Use KTO for single label feedback. Use PPO or GRPO when you have a reward model or verifiable rewards and the compute for online training. Use Constitutional AI style AI feedback when human labels are scarce but principles are clear.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Having multiple preference optimization techniques available lets teams choose the best fit for their specific situation.
- Combining techniques strategically can achieve better results than relying on just one.

### 9.2 Drawbacks

- Choosing among many methods can be confusing without a clear decision framework.
- Combining several stages adds pipeline complexity and more places for bugs.
- Optimising too hard against a reward model leads to reward hacking such as overly long or flattering answers.
- Preference data reflects the biases of whoever labelled it.

### 9.3 Trade-offs

Preference optimization overall trades some pipeline complexity for the ability to shape model behavior according to human values and expectations.

### 9.4 Common mistakes

- Choosing a technique based on familiarity rather than the available data.
- Skipping evaluation covered in the next module to confirm the method had the intended effect.
- Using a very small beta or KL penalty so the model drifts and loses general skills.
- Training on preference pairs where the chosen answer is only longer and not actually better.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats preference optimization as one or more stages after SFT and picks each stage by the data it has. Public model reports show combinations of DPO and online RL rather than a single universal method.

### 10.2 Optimization techniques

Combine multiple techniques from this module when it genuinely improves alignment quality rather than for complexity's own sake.

### 10.3 Performance recommendations

Always evaluate the results of preference optimization against clear goals using the evaluation techniques covered in the next module.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's 2022 InstructGPT paper described RLHF with a reward model trained on human rankings and PPO as the optimiser.

### 11.2 Anthropic

Anthropic's 2022 Constitutional AI paper trained a harmless assistant using AI feedback guided by a written list of principles instead of human harm labels.

### 11.3 Meta

Meta's Llama 2 used rejection sampling and PPO in its RLHF stage. The Llama 3 paper moved to supervised fine-tuning with rejection sampling followed by DPO.

### 11.4 Allen AI

Allen AI published the full Tülu 3 post-training recipe which combines SFT and DPO and reinforcement learning with verifiable rewards.

### 11.5 DeepSeek

DeepSeek's R1 report used GRPO with rule based rewards for answer correctness and format to train reasoning behaviour.

### 11.6 Microsoft

Microsoft's Phi-3 technical report describes post-training with supervised fine-tuning followed by DPO.

### 11.7 Production architecture

A typical production alignment pipeline runs SFT then an offline preference method such as DPO and optionally an online RL stage for tasks with checkable answers. Each stage is evaluated before the next one starts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that computes the DPO loss on toy log probabilities and recommends a method for a given type of feedback. Then extend it with the KTO idea of single labels.

### 12.2 Step-by-step implementation

1. Implement the DPO loss and check that it equals log 2 when policy and reference are the same.
2. Change the toy log probabilities and see how beta changes the loss.
3. Implement the technique selection function for pairs and thumbs and verifiable rewards.
4. Write down which real dataset your own project could provide and which method that leads to.

### 12.3 Production-ready approach

A production-ready approach chooses preference optimization techniques deliberately based on available data and goals combines them strategically when justified and evaluates results thoroughly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is choosing a method that does not match the data such as attempting DPO without any paired comparisons. Another is a chat template mismatch between SFT and preference training which quietly hurts results.

### 13.2 Debugging techniques

When alignment results disappoint revisit whether the chosen technique actually matches the available data and project goals.

### 13.3 Monitoring

Monitor model behavior against defined human preference goals throughout and after preference optimization.

### 13.4 Logging

Log which preference optimization techniques were used and why for every alignment training pipeline.

### 13.5 Security

Review all preference optimization training data regardless of technique for sensitive or harmful content.

### 13.6 Cost optimization

Choosing the right technique for available data avoids wasted effort collecting data in the wrong format for the chosen method.

---

## 14. Summary

### 14.1 Key takeaways

- Preference optimization is the broader goal of aligning model behavior with human values and expectations.
- RLHF DPO ORPO KTO and Constitutional AI are all specific techniques serving this goal.
- Choosing the right technique depends on available data and desired simplicity versus control.

### 14.2 Important points to remember

- Choose techniques based on actual available data and project goals.
- Keep the model close to a reference with beta or a KL penalty.
- The next module covers Evaluation starting with BLEU and moving through ROUGE and BERTScore.

### 14.3 Quick revision

Preference optimization is the family of methods that align a model with human preferences. RLHF with PPO and DPO and ORPO and KTO and GRPO and Constitutional AI differ mainly in the feedback they need and whether they train online or offline. The next module covers Evaluation starting with BLEU and moving through ROUGE and BERTScore.

