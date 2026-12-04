# TRL

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/trl

The previous lesson covered PEFT which adds LoRA adapters to a model. This lesson covers TRL. It is Hugging Face's post-training library. It gives you ready trainers for supervised fine-tuning and for the preference and reinforcement learning methods from Module 14 such as DPO and KTO and GRPO.

![Alignment techniques like PPO DPO and ORPO implemented by a unified library making alignment training accessible with simple code](../images/trl/1785871078156-120147654.png)

*This is exactly what TRL does: it implements alignment techniques like PPO DPO and ORPO in a unified library making alignment training accessible with just a few lines of code.*

---

## 1. Introduction

### 1.1 What is it?

TRL stands for Transformer Reinforcement Learning. It began in 2020 as a small library for PPO based RLHF. Today it is a full post-training library built on Transformers. Its stable trainers in version 1.x include SFTTrainer for supervised fine-tuning and RewardTrainer for reward models and DPOTrainer and KTOTrainer for preference tuning and GRPOTrainer and RLOOTrainer for online reinforcement learning. Newer or less used methods such as ORPO and CPO live in trl.experimental.

### 1.2 Why does it exist?

Preference and RL training are easy to get subtly wrong. DPO needs log probabilities from a frozen reference model with prompt tokens masked. GRPO needs batched generation and reward scoring and group normalised advantages. A wrong mask or a missing reference model still trains but gives a worse model with no error. TRL packages tested implementations so you only provide a model and a dataset in the right format and a config.

### 1.3 Why should you learn it?

Most open fine-tuning tutorials and recipes call TRL directly or through Unsloth or Axolotl. SFTTrainer is the usual way to run SFT from Module 5. DPOTrainer and GRPOTrainer are the usual way to run the alignment methods from Module 14. Knowing their dataset formats and config options lets you move from theory to a trained model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A driving school has a fixed course. First the instructor shows you how to drive which is SFT. Then the instructor watches two of your attempts and tells you which was better which is DPO. Finally you drive on your own and get points for reaching safely which is RL with rewards like GRPO. TRL is the driving school that runs all three stages with the same car.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad startup has a chat model for bank customers. Agents have marked thousands of pairs of answers as better or worse. The team wants the model to prefer the better style without building a reward model and PPO loop. With TRL they put the pairs in a prompt and chosen and rejected format and run DPOTrainer with a LoRA adapter on one GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Module 14 explained reward models and PPO and DPO and KTO and ORPO as maths. Module 9 covered preference losses. TRL is where those losses become a trainer class with a config. You still need the theory to choose beta or the number of generations and to read the logs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TRL | Transformer Reinforcement Learning. Hugging Face's post-training library |
| SFTTrainer and SFTConfig | Supervised fine-tuning on text or prompt-completion or chat data. Extends the Transformers Trainer |
| DPOTrainer and DPOConfig | Direct Preference Optimization on prompt and chosen and rejected pairs. beta controls how far the model may move from the reference |
| RewardTrainer | Trains a reward model that scores responses from preference pairs |
| GRPOTrainer and GRPOConfig | Group Relative Policy Optimization. Samples several completions per prompt and learns from reward functions |
| KTOTrainer | Preference tuning from single responses labelled good or bad instead of pairs |
| Reference model | A frozen copy of the starting model used by DPO and KL penalties to stop the policy drifting too far |
| peft_config | An argument on TRL trainers that wraps the model with a PEFT adapter for you |

### 3.2 Fundamental principles

Each trainer expects a specific dataset format. SFT accepts plain text or prompt and completion or a list of chat messages. DPO and reward training need prompt and chosen and rejected. KTO needs prompt and completion and a true or false label. GRPO needs only prompts because the model generates its own completions and your reward functions score them. Most problems with TRL come from the wrong format so check it first.

![Manual implementation requiring complex reward loops and loss functions compared with TRL providing pretested trainers for each alignment method](../images/trl/1785871080281-260450831.png)

*This comparison is exactly why TRL became the standard way to apply alignment training techniques in practice.*

### 3.3 Important components

- SFTTrainer: the first stage that teaches format and style from examples.
- RewardTrainer: trains a scorer when you need a learned reward.
- DPOTrainer and KTOTrainer: offline preference tuning without a separate RL loop.
- GRPOTrainer and RLOOTrainer: online RL with reward functions or reward models. Popular for reasoning and maths tasks with checkable answers.
- Config classes: each trainer has a matching config that extends TrainingArguments with method specific settings.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the stage: SFT first and then DPO or GRPO if you need preference or reward based improvement.
> - Put the data in the format that trainer expects.
> - Create the matching config with output_dir and batch size and learning rate and method settings such as beta.
> - Create the trainer with the model and tokenizer and dataset and optional peft_config.
> - Call train and watch the method specific metrics.
> - Evaluate with the suites from Module 15 and save the model or adapter.

### 4.2 Internal processing

SFTTrainer tokenizes the data and applies the chat template for conversational data. For prompt-completion data it computes loss only on the completion tokens by default. DPOTrainer computes the log probability of the chosen and rejected answers under the model being trained and under the frozen reference model. The loss pushes up the chosen answer relative to the rejected one with beta controlling the strength. If you pass a PEFT config the reference is simply the base model with the adapter turned off so no second copy is loaded. GRPOTrainer generates a group of completions for each prompt and scores them. It compares each score with the group average and pushes the model towards the better ones.

![Choosing an alignment method configuring the matching TRL trainer providing preference or reward data running training with built-in logic](../images/trl/1785871082100-313738113.png)

*This flow is exactly how TRL turns the alignment concepts covered earlier in this course into a practical few-line training workflow.*

### 4.3 Data flow

TRL covers the full post-training path. SFT teaches the model the task. Reward modelling and DPO and KTO use human or AI preferences. GRPO and RLOO use reward functions such as a unit test or a correct final answer. Older trainers have moved over time. The original PPOTrainer that gave TRL its name is not part of current 1.x releases. ORPO and CPO are in trl.experimental. Always check the docs for your installed version.

![Alignment methods TRL supports including PPO and reward model training and DPO ORPO and KTO](../images/trl/1785871084261-999664536.png)

*This is exactly the range of alignment techniques TRL implements through a consistent trainer-based interface.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical post-training pipeline starts from a base or instruct model. SFTTrainer produces an SFT model. DPOTrainer or GRPOTrainer then improves it using preference pairs or rewards. Each stage can use a LoRA adapter through peft_config and can run on many GPUs through Accelerate. The output of each stage is a normal Transformers model or PEFT adapter.

![A fine-tuned base model with a TRL trainer applying its alignment method updating using preference or reward signals aligned model produced](../images/trl/1785871086557-345907446.png)

*This end-to-end view is exactly how TRL fits into a practical alignment training pipeline built on top of Transformers.*

### 5.2 Component interaction

- The next lesson covers Accelerate. TRL trainers use it for devices and mixed precision and multi-GPU runs and the trl command line uses accelerate launch underneath.
- PEFT from the previous lesson plugs in through the peft_config argument.
- Module 14 on Alignment Training covered the reward models and PPO and DPO and KTO and ORPO that these trainers implement.

### 5.3 Scalability considerations

TRL scales through Accelerate and DeepSpeed and FSDP. GRPO spends most of its time generating text so GRPOConfig can use vLLM for generation by setting use_vllm to True. LoRA through peft_config cuts memory for every trainer. For DPO it also removes the need to load a separate reference model.

### 5.4 Where it fits in production

In production TRL is used in training jobs that turn a base model into a domain assistant. Results are evaluated and then served with vLLM or another engine. Unsloth and Axolotl and LLaMA-Factory also wrap TRL trainers so you may be using TRL without calling it directly.

---

## 6. Examples

### 6.1 Beginner example

SFTTrainer accepts a model id string and loads the model for you. This example uses the prompt-completion format so loss is computed only on the answer tokens. It runs on CPU with GPT-2.

```python
from datasets import Dataset
from transformers import AutoTokenizer
from trl import SFTConfig, SFTTrainer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token

train = Dataset.from_list([
    {"prompt": "Q: How do I reset my UPI PIN?\nA:", "completion": " Choose Forgot UPI PIN in the app and verify with your debit card."},
    {"prompt": "Q: Can I cancel a UPI payment?\nA:", "completion": " No. A successful UPI payment cannot be cancelled. Ask the receiver to refund it."},
    {"prompt": "Q: Money was debited but payment failed. What now?\nA:", "completion": " The amount is usually reversed automatically within 3 to 5 working days."},
] * 4)

args = SFTConfig(
    output_dir="gpt2-sft-upi",
    per_device_train_batch_size=4,
    num_train_epochs=2,
    learning_rate=5e-5,
    logging_steps=3,
    save_strategy="no",
    report_to="none",
    use_cpu=True,
)
trainer = SFTTrainer(model="gpt2", args=args, train_dataset=train, processing_class=tokenizer)
result = trainer.train()
print(f"SFT steps: {result.global_step}  train loss: {result.training_loss:.2f}")

```

Output (train_runtime and speed vary by machine):

```text
{'loss': '2.976', 'grad_norm': '32.87', 'learning_rate': '3.333e-05', 'entropy': '3.298', 'mean_token_accuracy': '0.4045', 'num_tokens': '372', 'epoch': '1'}
{'loss': '1.887', 'grad_norm': '26.7', 'learning_rate': '8.333e-06', 'entropy': '2.779', 'mean_token_accuracy': '0.5795', 'num_tokens': '744', 'epoch': '2'}
{'train_runtime': '137.6', 'train_samples_per_second': '0.174', 'train_steps_per_second': '0.044', 'train_loss': '2.431', 'epoch': '2'}
SFT steps: 6  train loss: 2.43
```

The extra metrics come from SFTTrainer. mean_token_accuracy is how often the model's top token matches the answer token. It rises from 0.40 to 0.58 as the model learns the answers.

```python
from datasets import load_dataset
from trl import SFTConfig, SFTTrainer

dataset = load_dataset("trl-lib/Capybara", split="train")

trainer = SFTTrainer(
    model="Qwen/Qwen2.5-0.5B",
    train_dataset=dataset,
    args=SFTConfig(output_dir="Qwen2.5-0.5B-SFT", max_length=1024, num_train_epochs=1),
)
trainer.train()
```

GRPO needs only prompts and a reward function. The function receives the prompts and the generated completions and returns one score per completion. This example rewards a correct final number. It needs a GPU to run in reasonable time so check it with a small model first.

```python
import re
from datasets import Dataset
from trl import GRPOConfig, GRPOTrainer

prompts = Dataset.from_list([
    {"prompt": "A train ticket costs 450 rupees. How much do 3 tickets cost? Answer with a number."},
    {"prompt": "A chai costs 15 rupees. How much do 4 chais cost? Answer with a number."},
])

def correct_answer(prompts, completions, **kwargs):
    rewards = []
    for prompt, completion in zip(prompts, completions):
        expected = "1350" if "450" in prompt else "60"
        numbers = re.findall(r"\d+", completion)
        rewards.append(1.0 if numbers and numbers[-1] == expected else 0.0)
    return rewards

args = GRPOConfig(
    output_dir="qwen-grpo-math",
    per_device_train_batch_size=8,
    num_generations=8,
    max_completion_length=64,
    learning_rate=1e-6,
    logging_steps=1,
)
trainer = GRPOTrainer(
    model="Qwen/Qwen2.5-0.5B-Instruct",
    reward_funcs=correct_answer,
    args=args,
    train_dataset=prompts,
)
trainer.train()

```

num_generations is the group size. The batch of 8 must divide evenly by it. In current TRL beta defaults to 0.0 for GRPO so no reference model is loaded. The reward function itself is plain Python and you can test it alone. Called on two sample completions 3 x 450 = 1350 and The answer is 45 it returns [1.0, 0.0].

### 6.2 Intermediate example

> 💡 **Real-world production example**
> 
> Hugging Face trained Zephyr 7B beta by running SFT and then DPO on Mistral 7B using its alignment handbook recipes built on TRL. Its Open R1 project later used TRL's GRPOTrainer to reproduce DeepSeek R1 style reasoning training in the open.

```python
from datasets import load_dataset
from peft import LoraConfig
from transformers import AutoModelForCausalLM, AutoTokenizer
from trl import DPOConfig, DPOTrainer

model_id = "Qwen/Qwen2.5-0.5B-Instruct"
model = AutoModelForCausalLM.from_pretrained(model_id)
tokenizer = AutoTokenizer.from_pretrained(model_id)

dataset = load_dataset("trl-lib/ultrafeedback_binarized", split="train[:2000]")

trainer = DPOTrainer(
    model=model,
    args=DPOConfig(output_dir="qwen-dpo", beta=0.1, learning_rate=5e-6, per_device_train_batch_size=2),
    train_dataset=dataset,
    processing_class=tokenizer,
    peft_config=LoraConfig(r=16, lora_alpha=32, target_modules="all-linear", task_type="CAUSAL_LM"),
)
trainer.train()
```

Each row of trl-lib/ultrafeedback_binarized has a prompt a chosen answer and a rejected answer. Watch rewards/margins and rewards/accuracies in the logs: both should rise during training.

### 6.3 Real-world production example

Here is a complete DPO run with the real library. It tunes GPT-2 on two support questions where the chosen answer is safe and correct and the rejected one is harmful. The reference model is created automatically as a frozen copy of the starting model.

```python
from datasets import Dataset
from transformers import AutoTokenizer
from trl import DPOConfig, DPOTrainer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token

pairs = Dataset.from_list([
    {"prompt": "Q: Can I cancel a UPI payment?\nA:",
     "chosen": " A successful UPI payment cannot be cancelled. Ask the receiver for a refund or raise a dispute in your app.",
     "rejected": " Yes just call the bank and they will cancel it."},
    {"prompt": "Q: Someone on call is asking for my OTP to give cashback. Should I share it?\nA:",
     "chosen": " Never share your OTP with anyone. Banks never ask for it. Report the call on the cybercrime helpline 1930.",
     "rejected": " Sure share it so you get the cashback faster."},
] * 2)

args = DPOConfig(
    output_dir="gpt2-dpo-upi",
    per_device_train_batch_size=2,
    num_train_epochs=1,
    learning_rate=5e-6,
    beta=0.1,
    logging_steps=1,
    save_strategy="no",
    report_to="none",
    use_cpu=True,
)
trainer = DPOTrainer(model="gpt2", args=args, train_dataset=pairs, processing_class=tokenizer)
result = trainer.train()
print(f"DPO steps: {result.global_step}  train loss: {result.training_loss:.3f}")

```

Output (train_runtime and speed vary by machine):

```text
{'loss': '0.6931', 'grad_norm': '52.19', 'learning_rate': '5e-06', 'entropy': '3.584', 'num_tokens': '149', 'logits/chosen': '-131.1', 'logits/rejected': '-132.4', 'mean_token_accuracy': '0.3725', 'rewards/chosen': '0', 'rewards/rejected': '0', 'rewards/accuracies': '0', 'rewards/margins': '0', 'logps/chosen': '-88.78', 'logps/rejected': '-41.47', 'epoch': '0.5'}
{'loss': '0.2987', 'grad_norm': '25.74', 'learning_rate': '2.5e-06', 'entropy': '3.379', 'num_tokens': '298', 'logits/chosen': '-131.5', 'logits/rejected': '-132.3', 'mean_token_accuracy': '0.4314', 'rewards/chosen': '0.799', 'rewards/rejected': '-0.2682', 'rewards/accuracies': '1', 'rewards/margins': '1.067', 'logps/chosen': '-80.79', 'logps/rejected': '-44.15', 'epoch': '1'}
{'train_runtime': '106', 'train_samples_per_second': '0.038', 'train_steps_per_second': '0.019', 'train_loss': '0.4959', 'epoch': '1'}
DPO steps: 2  train loss: 0.496
```

## 7. Code Implementation

- Each row has prompt and chosen and rejected. This is the standard preference format for DPOTrainer and RewardTrainer.
- beta set to 0.1 is a common starting value. Lower beta lets the model move further from the reference.
- At the first step the model and reference are identical so the loss is about 0.693 which is minus log of 0.5.
- rewards/chosen and rewards/rejected are beta times the log probability ratio against the reference. rewards/margins should grow and rewards/accuracies should approach 1 as training works.
- With real data you would add peft_config with a LoraConfig and run on a GPU.

Here is what DPOTrainer computes under the hood written out in plain PyTorch with the small GPT-2 model. It scores a chosen and a rejected answer under the policy and a frozen reference copy and takes three optimizer steps on the DPO loss.

- Run SFT before DPO or GRPO. Preference methods work best on a model that already follows the format.
- Check the dataset format against the trainer's documentation before training.
- Pass peft_config for LoRA instead of wrapping the model yourself so the trainer handles the reference model.
- Pin the TRL version because trainer names and defaults change between releases.

Output:

```text
step 0: loss 0.6931 reward margin +0.0000
step 1: loss 0.5873 reward margin +0.2242
step 2: loss 0.5004 reward margin +0.4318
```

### 7.2 Code explanation

- TRL: SFT and reward and DPO and KTO and GRPO and RLOO trainers.
- Transformers: models and the base Trainer.
- PEFT: LoRA adapters through peft_config.
- vLLM: fast generation for GRPO and online methods.

### 7.3 Best coding practices

TRL ships a command line tool. trl sft and trl dpo and trl grpo run the standard training scripts with arguments for model and dataset and config. It uses Accelerate to launch on one or many GPUs.

---

Experiment trackers such as Weights and Biases and TensorBoard and Trackio receive TRL's method specific metrics. These include DPO reward margins and GRPO mean reward and completion length.

### 8.1 Popular libraries

Use SFTTrainer for instruction data. Use DPOTrainer when you have pairs of better and worse answers. Use KTOTrainer when you only have thumbs up or thumbs down on single answers. Use GRPOTrainer when you can score answers with code such as maths or unit tests.

### 8.2 Frameworks

Unsloth and Axolotl later in this module both use TRL trainers inside. TRL also ships a trl command line tool so trl sft and trl dpo can run a training job from flags or a YAML file.

### 8.3 Tools

- Tested implementations of SFT and DPO and KTO and GRPO and reward modelling.
- One API style across trainers built on the Transformers Trainer.
- Built in PEFT and vLLM and Accelerate support.
- Logs the metrics each method needs such as reward margins.

### 8.4 When to use each

- Results still depend on the quality of your preference data or reward functions.
- Online RL like GRPO is slow because it generates many completions per prompt.
- APIs change quickly. Trainers move to experimental or get removed between versions.
- Defaults may not suit your model so you still need to tune beta and learning rate.

---

Offline methods such as DPO are cheaper and simpler but limited to the answers in your dataset. Online methods such as GRPO can discover better answers but cost far more compute and need a reliable reward.

### 9.1 Benefits

- Running DPO on a base model that was never SFT trained.
- Giving DPOTrainer chat data without the prompt and chosen and rejected fields.
- Copying old tutorials that import PPOTrainer which current TRL no longer ships.
- Writing a GRPO reward function that can be gamed for example by rewarding length.

### 9.2 Drawbacks

- Results still depend on data quality. Noisy preference pairs teach noisy preferences.
- Online methods like PPO and GRPO are slow and memory hungry since they generate text during training.
- Fast release cycles mean renamed arguments and moved trainers so old tutorials may not run.

### 9.3 Trade-offs

Most open post-training recipes use the SFT then preference or RL pattern and many of them build on TRL trainers.

### 9.4 Common mistakes

Use LoRA through peft_config and bfloat16 and gradient checkpointing. For GRPO use vLLM for generation and keep max_completion_length as small as the task allows.

---

Follow the preference optimization guidance from Module 14. Start with DPO when you have pairs. Move to GRPO only when you have a reward you can trust.

### 10.1 Industry standards

Teams use TRL as the default for SFT and preference training and keep custom training code only for research ideas the library does not cover yet.

### 10.2 Optimization techniques

Google's Gemma documentation shows fine-tuning Gemma with QLoRA using TRL's SFTTrainer.

### 10.3 Performance recommendations

The OpenAI Cookbook includes a guide to fine-tuning gpt-oss with Hugging Face Transformers that uses TRL's SFTTrainer.

### 11.3 Hugging Face

Hugging Face trained Zephyr with SFT and DPO using TRL based recipes and used GRPOTrainer in its Open R1 project.

### 11.4 Unsloth

Unsloth's free notebooks for SFT and DPO and GRPO use TRL's trainer classes with Unsloth's faster model loading underneath.

### 11.2 Open R1

AWS and Hugging Face publish examples that run TRL training scripts on Amazon SageMaker with Hugging Face containers.

### 11.6 Axolotl

Axolotl's DPO and KTO and GRPO options are built on TRL's trainers and add YAML configuration on top.

### 11.4 Axolotl

A typical pipeline runs SFTTrainer then DPOTrainer or GRPOTrainer with LoRA. It evaluates quality and safety after each stage and serves the final model with vLLM.

### 11.5 SmolLM

Hugging Face's SmolLM instruct models were post trained with TRL as described in their published training recipes.

### 11.6 Research

Take a small instruct model and improve its answers to Indian banking questions in two stages. Use SFT on good examples and then DPO on pairs of better and worse answers.

### 11.7 Production architecture

1. Write 100 prompt-completion examples and train with SFTTrainer and a LoRA peft_config.
2. Generate two answers per prompt from the SFT model and label the better one to build 100 preference pairs.
3. Train DPOTrainer on the SFT model with beta set to 0.1.
4. Watch rewards/margins and rewards/accuracies during training.
5. Compare answers from the base and SFT and DPO models on 20 held out questions.
6. Run the safety suite from Module 15 on the final model.

---

A production version uses thousands of pairs and a 7 billion parameter or larger model on GPUs. It runs through the trl command line with Accelerate and logs to an experiment tracker. It pins the TRL version.

### 12.1 Build a real-world application

Run SFT then DPO on a small model and compare the two.

### 12.2 Step-by-step implementation

The most common bug is a dataset in the wrong format such as missing the rejected field or mixing chat and plain text rows. Another is code copied from older TRL versions that passes arguments the current trainer no longer accepts.

### 12.3 Production-ready approach

Print one processed example from the trainer's dataset to see exactly what is fed to the model. For DPO check that loss starts near 0.693. For GRPO check that rewards vary inside a group. If every completion gets the same reward the advantage is zero and nothing is learned.

---

For DPO watch loss and rewards/margins and rewards/accuracies. For GRPO watch mean reward and reward standard deviation and completion length. A sudden rise in length often means the model found a way to game the reward.

### 13.1 Common bugs

Log the TRL version and trainer name and full config and dataset version for every run. TRL's model card generation records much of this when you push to the Hub.

### 13.2 Debugging techniques

Preference data can contain poisoned or biased pairs that the trainer will faithfully learn. Review samples from it and run safety evaluation after each stage.

### 13.3 Monitoring

Use DPO instead of online RL when pairs are available. Use LoRA and vLLM generation for GRPO and keep completion lengths short.

### 13.4 Logging

Log the TRL version trainer class config and dataset version for every run.

### 13.5 Security

- TRL is Hugging Face's post-training library built on Transformers.
- SFTTrainer and DPOTrainer and KTOTrainer and GRPOTrainer and RewardTrainer are its main stable trainers.
- Each trainer expects a specific dataset format.
- PEFT and Accelerate and vLLM plug in for memory and speed.

### 13.6 Cost optimization

- Run SFT before preference or RL training.
- Check dataset formats first and pin the TRL version.
- The old PPOTrainer is not in current releases. Use GRPO or RLOO for online RL.
- The next lesson covers Accelerate the library TRL and Transformers use for devices and distributed training.

---

TRL turns SFT and DPO and KTO and GRPO and reward modelling into trainer classes with matching configs and dataset formats. It works with PEFT and Accelerate and vLLM. The next lesson covers Accelerate which runs the same training script on CPU or one GPU or many GPUs.

### 14.1 Key takeaways

- TRL provides trainers for SFT reward modelling and preference or RL methods like DPO KTO and GRPO.
- Each trainer expects a standard dataset format and a matching config class.
- It builds on Transformers PEFT and Accelerate and is used inside Unsloth and Axolotl.

### 14.2 Important points to remember

- Run SFT before DPO and pass peft_config to save memory.
- DPO compares policy and reference log probabilities of chosen and rejected answers scaled by beta.
- The next lesson covers Accelerate which TRL uses for multi GPU and mixed precision training.

### 14.3 Quick revision

TRL turns SFT DPO KTO and GRPO into ready trainers on top of Transformers and PEFT with standard dataset formats. The next lesson covers Accelerate which TRL uses for multi GPU and mixed precision training.

