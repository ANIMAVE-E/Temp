# Instruction Tuning

*AI Engineer › Deep Learning Fundamentals › Fine-Tuning LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/instruction-tuning

The previous lesson covered prompt tuning the lightest parameter efficient tuning method. This lesson covers instruction tuning. It changes what the model does rather than how cheaply we adapt it. Instead of one narrow task it teaches a model to follow many kinds of requests written in plain language.

![Instruction following examples used to fine-tune a model making it better at following user instructions](../images/instruction-tuning/1785844187864-837179817.png)

*This is exactly what instruction tuning does: it trains a model specifically to follow instructions well.*

---

## 1. Introduction

### 1.1 What is it?

Instruction tuning fine-tunes a pretrained language model on many examples of an instruction paired with a good response. The instructions cover many different tasks such as summarising translating answering questions classifying and writing code. After training the model learns the general habit of reading a request and answering it directly instead of just continuing the text.

### 1.2 Why does it exist?

A base model is trained only to predict the next token of internet text. Ask it "What is the capital of India?" and it may continue with more quiz questions because that is what such text often looks like online. The 2021 Google paper "Finetuned Language Models Are Zero-Shot Learners" which introduced FLAN showed the fix. Fine-tuning on more than 60 NLP datasets rewritten as natural language instructions made the model much better at unseen tasks described only by an instruction.

### 1.3 Why should you learn it?

Every chat model you call through an API or download as an Instruct or Chat checkpoint has gone through instruction tuning. Knowing how the data is formatted how the loss is masked and how chat templates work is what lets you build your own assistant for a domain such as Indian legal documents or customer support in Hinglish.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee who knows a lot of general knowledge still needs specific training on how to actually respond helpfully to customer requests. Instruction tuning gives a language model this same kind of training teaching it to respond helpfully to requests.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a powerful base language model but it tends to just continue text rather than directly answering questions or following requests. Instruction tuning solves this by training the model specifically to follow instructions helpfully.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Writing a long hand-crafted prompt for every task works only up to a point and a base model still drifts into rambling. Instruction tuning bakes the habit of following requests into the weights so short natural prompts work and the model generalises to instructions it never saw during training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instruction tuning | Fine-tuning a model on instruction and response pairs drawn from many tasks so it learns to follow requests |
| Base model | A pretrained language model before instruction tuning. It only continues text |
| Instruction dataset | A collection of instruction and response examples. Public examples include FLAN Dolly and OpenAssistant |
| Prompt template | The fixed text layout around each example such as ### Instruction: and ### Response: |
| Chat template | The model specific format for multi turn conversations with roles such as system user and assistant |
| Loss masking | Setting the labels of instruction tokens to -100 so the model is trained only on producing the response |

### 3.2 Fundamental principles

Each training example is turned into one text sequence: a template then the instruction then the response. The model is trained with the same next token loss as pretraining. The key difference is that the loss is usually computed only on the response tokens. The model is not rewarded for predicting the instruction. It is rewarded for answering it well. Because the dataset mixes many tasks the model learns the general skill of following instructions rather than one task.

![An instruction to summarize text going into a model trained to produce a helpful direct response producing a clear followed answer](../images/instruction-tuning/1785776256999-130360340.png)

*This instruction and response pattern is exactly what instruction tuning trains a model to handle well.*

### 3.3 Important components

- A pretrained base model from the earlier modules serving as the starting point.
- An instruction dataset that covers many task types and many phrasings of each task.
- A prompt template or chat template applied the same way during training and inference.
- A training loop with loss masking so only response tokens count towards the loss.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect instruction and response pairs from many tasks. Sources include human written data existing NLP datasets rewritten as instructions and responses generated by a stronger model.
> - Format every pair with one consistent template or chat template.
> - Tokenise and set the labels of the instruction part to -100.
> - Fine-tune the base model with full fine-tuning or a PEFT method such as LoRA.
> - Evaluate on held out instructions from task types that were not in training.

### 4.2 Internal processing

Internally nothing new is added to the model. Instruction tuning uses the same fine-tuning mechanics from the Transfer Learning module. What changes is the data and the labels. The cross entropy loss sees -100 on every instruction token and PyTorch ignores those positions. Gradients therefore come only from predicting the response.

### 4.3 Data flow

A raw pair goes through the template then the tokenizer which produces input_ids attention_mask and labels. Batches flow through the model which returns the masked loss. After training the same template wraps a user request at inference time and the model generates the response until it emits the end of sequence token.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model predicts likely next text not instructions. An instruction-tuned model follows requests directly and helpfully. Instruction tuning changes this model behavior.

![A base model predicting likely next text rather than following instructions and an instruction-tuned model following requests directly and helpfully with instruction tuning changing this behavior](../images/instruction-tuning/1785776258315-244225026.png)

*This behavioral shift is exactly what instruction tuning accomplishes transforming a raw text predictor into a helpful assistant.*

### 5.2 Component interaction

- Instruction tuning reuses the fine-tuning mechanics from the Transfer Learning module.
- It is often run with LoRA or QLoRA from earlier in this module to cut memory and cost.
- Supervised fine-tuning in the next lesson is the general method. Instruction tuning is SFT applied to instruction data.
- RLHF and DPO later in this module usually start from an instruction tuned model and refine its preferences.

### 5.3 Scalability considerations

Data quality matters more than raw size. Meta's LIMA paper in 2023 fine-tuned a 65 billion parameter LLaMA on only 1,000 carefully chosen examples and got strong results. On the training side LoRA lets a 7 billion parameter model be instruction tuned on a single GPU while multi GPU setups are needed for full fine-tuning of larger models.

### 5.4 Where it fits in production

Production assistants are built on instruction tuned checkpoints. Teams either use a vendor's instruct model through an API or take an open instruct model such as a Llama Qwen or Mistral Instruct variant and further instruction tune it on their own domain data.

---

## 6. Examples

### 6.1 Beginner example

Ask a base model and an instruct model the same question. Prompt: "What is the capital of India?" A base model may continue with "What is the capital of Pakistan? What is the capital of..." because quiz lists are common online. An instruction tuned model answers "The capital of India is New Delhi." Same architecture and similar knowledge. The only difference is instruction tuning.

Instruct models also expect a specific chat template. The code below prints the template of Qwen2.5 0.5B Instruct so you can see exactly what the model was trained on.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("Qwen/Qwen2.5-0.5B-Instruct")
messages = [
    {"role": "system", "content": "You are a helpful assistant."},
    {"role": "user", "content": "What is the capital of India?"},
    {"role": "assistant", "content": "The capital of India is New Delhi."},
]
print(tokenizer.apply_chat_template(messages, tokenize=False))
```

Output:

```text
<|im_start|>system
You are a helpful assistant.<|im_end|>
<|im_start|>user
What is the capital of India?<|im_end|>
<|im_start|>assistant
The capital of India is New Delhi.<|im_end|>
```

### 6.2 Intermediate example

Section 7.1 builds a tiny instruction dataset with four different task types and trains GPT-2 on it with loss masking. With only four examples the model memorises rather than generalises but the full pipeline is the same one used with thousands of examples.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stanford's Alpaca took Meta's LLaMA 7B and instruction tuned it on 52,000 instruction and response pairs generated with OpenAI's text-davinci-003 using the self-instruct method. Databricks later released Dolly 2.0 trained on about 15,000 human written pairs created by its employees so that the data could be used commercially. Both show the standard recipe: start from a base model then add a diverse instruction dataset.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It formats four instruction pairs with a template masks the instruction tokens and fine-tunes GPT-2 with the Hugging Face Trainer.

```python
import torch
from torch.utils.data import Dataset
from transformers import AutoModelForCausalLM, AutoTokenizer, Trainer, TrainingArguments

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token
model = AutoModelForCausalLM.from_pretrained("gpt2")

pairs = [
    ("Summarize this text.\nText: Language models learn patterns from large amounts of data.",
     "Language models learn from data."),
    ("Translate to Hindi: Good morning.", "Suprabhat."),
    ("Give one word that means very happy.", "Delighted."),
    ("Is 17 a prime number? Answer yes or no.", "Yes."),
]

def build(instruction, response, max_len=64):
    prompt = f"### Instruction:\n{instruction}\n\n### Response:\n"
    prompt_ids = tokenizer(prompt)["input_ids"]
    answer_ids = tokenizer(response + tokenizer.eos_token)["input_ids"]
    input_ids = (prompt_ids + answer_ids)[:max_len]
    labels = ([-100] * len(prompt_ids) + answer_ids)[:max_len]
    pad = max_len - len(input_ids)
    return {
        "input_ids": torch.tensor(input_ids + [tokenizer.pad_token_id] * pad),
        "attention_mask": torch.tensor([1] * len(input_ids) + [0] * pad),
        "labels": torch.tensor(labels + [-100] * pad),
    }

class InstructionDataset(Dataset):
    def __init__(self, pairs):
        self.rows = [build(i, r) for i, r in pairs]
    def __len__(self):
        return len(self.rows)
    def __getitem__(self, idx):
        return self.rows[idx]

instruction_dataset = InstructionDataset(pairs)

args = TrainingArguments(
    output_dir="./instruction-tuned-model",
    learning_rate=5e-5,
    num_train_epochs=10,
    per_device_train_batch_size=4,
    logging_steps=5,
    save_strategy="no",
    report_to="none",
)
trainer = Trainer(model=model, args=args, train_dataset=instruction_dataset)
trainer.train()

model.eval()
prompt = "### Instruction:\nIs 17 a prime number? Answer yes or no.\n\n### Response:\n"
inputs = tokenizer(prompt, return_tensors="pt").to(model.device)
out = model.generate(**inputs, max_new_tokens=5, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print(tokenizer.decode(out[0][inputs["input_ids"].shape[1]:], skip_special_tokens=True))
```

Training takes a few seconds on a laptop. The logged loss falls from about 3.7 to about 1.2 and with this seed the final line prints Yes. Your exact numbers can differ slightly across hardware.

### 7.2 Code explanation

- build wraps each pair in the ### Instruction: and ### Response: template and appends the end of sequence token so the model learns when to stop.
- The labels list starts with -100 for every prompt token. This is loss masking so only the response is trained.
- Padding positions also get -100 and attention_mask 0 so they are ignored.
- InstructionDataset is a plain PyTorch Dataset that Trainer can read directly.
- At the end the same template is used at inference. A mismatch between training and inference templates is one of the most common bugs.

### 7.3 Best coding practices

- Use the tokenizer's apply_chat_template for instruct and chat models instead of writing the format by hand.
- Mask instruction tokens in the labels unless you have a reason not to.
- Mix many task types and phrasings so the model learns to follow instructions in general.
- Run instruction tuning with LoRA or QLoRA from earlier in this module when GPU memory is limited.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for models tokenizers and the Trainer.
- Hugging Face TRL whose SFTTrainer handles chat templates packing and LoRA for instruction tuning.
- Hugging Face PEFT for LoRA and QLoRA adapters.
- Public instruction datasets such as FLAN collections Databricks Dolly 15k and OpenAssistant on the Hugging Face Hub.

### 8.2 Frameworks

Popular open source fine-tuning frameworks such as Axolotl LLaMA-Factory and Unsloth accept instruction datasets in common formats like Alpaca style and chat messages and handle the template and masking for you.

### 8.3 Tools

Evaluate instruction following with held out prompts and with public benchmarks such as IFEval which checks verifiable instructions like answer in under 100 words. Tools like EleutherAI's lm-evaluation-harness run these benchmarks.

### 8.4 When to use each

Use a plain Trainer loop like section 7.1 to learn the mechanics. Use TRL SFTTrainer or a framework such as Axolotl for real projects. Use an existing instruct checkpoint without further tuning when prompting alone already gives good enough results.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns a base model that only continues text into one that answers requests directly.
- Improves zero-shot performance on unseen tasks as the FLAN results showed.
- Works with small high quality datasets when combined with a strong base model.

### 9.2 Drawbacks

- Good instruction data is costly to write and check.
- Data generated by another model can copy its mistakes and may carry licence limits.
- Instruction tuning alone does not fully teach preferences such as which of two correct answers is more helpful or safe. That is the job of RLHF and DPO later in this module.

### 9.3 Trade-offs

More data helps only when it adds diversity and quality. A few thousand clean varied examples often beat hundreds of thousands of noisy ones. Full fine-tuning gives the most control while LoRA gives most of the gain at a fraction of the cost.

### 9.4 Common mistakes

- Training with one template and serving with another.
- Forgetting to mask instruction tokens so the model learns to generate instructions.
- Leaving out the end of sequence token so the model never stops talking.
- Using a narrow dataset so the model only follows one style of request.

---

## 10. Best Practices

### 10.1 Industry standards

Open model releases now ship a base checkpoint and an instruct checkpoint side by side. The instruct version is the base model after instruction tuning and usually preference tuning. Teams start from the instruct version unless they need full control over the format.

### 10.2 Optimization techniques

Deduplicate the dataset remove examples with wrong answers and balance task types so one task does not dominate. Packing several short examples into one sequence speeds up training.

### 10.3 Performance recommendations

Hold out whole task types for evaluation to measure true generalisation. Also run the base model's original benchmarks to check that instruction tuning did not erase general knowledge.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced FLAN in 2021 and scaled it in 2022 with Flan-T5 and Flan-PaLM which were instruction tuned on 1,836 tasks. The Flan-T5 checkpoints are public on the Hugging Face Hub.

### 11.2 OpenAI

OpenAI's InstructGPT paper in 2022 described training GPT-3 on human written demonstrations followed by RLHF. The demonstration stage is instruction tuning and the next two lessons cover both stages.

### 11.3 Meta

Meta released Llama 2-Chat and later Llama Instruct models that were built with supervised instruction tuning followed by preference tuning. Meta's LIMA paper showed that 1,000 carefully curated examples can go a long way.

### 11.4 Databricks and Stanford

Stanford's Alpaca and Databricks' Dolly 2.0 were early open instruction tuned models that made the recipe popular with smaller teams.

### 11.5 Production architecture

A typical production assistant runs an instruct checkpoint behind an inference server. Domain teams add a LoRA adapter trained on their own instruction data and apply the model's chat template to every request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Instruction tune a small model to answer customer support questions for an imaginary Indian e-commerce store.

### 12.2 Step-by-step implementation

1. Write 200 to 500 instruction and response pairs covering refunds delivery status order cancellation and general questions with varied phrasing.
2. Format them with the base model's chat template and mask everything except the assistant turns.
3. Train with LoRA on a small model such as Qwen2.5 0.5B using TRL SFTTrainer.
4. Compare base and tuned models on 50 held out questions and score correctness and tone.

### 12.3 Production-ready approach

For production version every dataset and adapter track evaluation scores per task type and gate releases on held out instruction following tests and safety checks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bugs are a template mismatch between training and inference a missing end of sequence token which makes the model ramble and labels that were not masked so the model learns to echo instructions.

### 13.2 Debugging techniques

Decode one tokenised training example back to text and print its labels side by side. You should see -100 on every instruction token and real ids on the response. Then overfit ten examples to confirm the pipeline can learn at all.

### 13.3 Monitoring

Watch training and validation loss per task type and sample real outputs every few hundred steps. A falling loss with worse outputs often means the model is memorising.

### 13.4 Logging

Log the dataset version template or chat template base model revision learning rate and LoRA settings for every run.

### 13.5 Security

Review instruction data for personal information harmful content and copied licensed text before training. Check the licence of any data generated with another provider's model.

### 13.6 Cost optimization

Use LoRA or QLoRA pack short examples together and start with a small model to validate the data before paying for a large run.

---

## 14. Summary

### 14.1 Key takeaways

- Instruction tuning fine-tunes a base model on instruction and response pairs from many tasks.
- It uses ordinary next token loss with the instruction tokens masked out.
- Data diversity and quality matter more than raw size.

### 14.2 Important points to remember

- Use the same template or chat template in training and inference.
- Instruction tuning is often combined with LoRA or QLoRA to keep cost low.
- The next lesson covers supervised fine-tuning the general method of which instruction tuning is one use.

### 14.3 Quick revision

Instruction tuning trains a base model on instruction and response pairs so it follows requests instead of just continuing text. The loss is computed on the response only and the template must match at inference. The next lesson covers supervised fine-tuning the general training method that instruction tuning is built on.

