# Prompt Tuning

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/prompt-tuning

The previous lesson covered prefix tuning adding trainable tokens at every layer of a frozen model. This lesson covers prompt tuning an even simpler variant that adds trainable tokens only at the input.

![Trainable soft prompt embeddings learned instead of written by hand with the rest of the model staying frozen](../images/prompt-tuning/1785844186361-471098268.png)

*This is exactly what prompt tuning does: it learns the prompt itself as trainable embeddings rather than hand-writing it.*

---

## 1. Introduction

### 1.1 What is it?

Prompt tuning adds a small set of trainable vectors called a soft prompt only at the very input of a frozen model rather than at every internal layer. These vectors live in the same embedding space as real token embeddings. They are prepended to the embedded input text and they are the only thing that gets trained. The idea comes from the 2021 Google Research paper "The Power of Scale for Parameter-Efficient Prompt Tuning" by Lester and colleagues.

### 1.2 Why does it exist?

Prefix tuning from the previous lesson already freezes the model but it still adds learned key and value vectors inside every attention layer. Prompt tuning asks a simpler question. What if we only learn a few input embeddings and let the frozen model do everything else? The answer from the original paper was surprising. On small models prompt tuning lags full fine-tuning clearly. As the model grows towards billions of parameters the gap shrinks and on T5 XXL with about 11 billion parameters prompt tuning matched full fine-tuning on the SuperGLUE benchmark.

### 1.3 Why should you learn it?

Prompt tuning sits at the lightest end of the parameter efficient fine-tuning spectrum. Learning it makes three ideas concrete. A prompt is just a sequence of vectors and does not have to be made of real words. A frozen model can be steered by its inputs alone. And one shared base model can serve many tasks at the same time because each task only adds a few kilobytes of soft prompt.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A short handwritten note clipped to the front of a report can guide how someone reads it without needing extra notes attached to every single page inside. Prompt tuning works the same way adding trainable guidance only at the front of the input.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team runs one large model and wants separate behaviour for twenty internal tasks such as ticket tagging and refund triage. Keeping twenty fully fine-tuned copies would cost twenty times the GPU memory. With prompt tuning each task stores only a soft prompt of a few thousand numbers and every request can carry its own task prompt into the same shared model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Hand-written prompts are limited to real words and small wording changes can swing accuracy a lot. Prompt tuning replaces guesswork with gradient descent. It searches the continuous embedding space directly for the input that gets the frozen model to produce the right output.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt tuning | Training only a few input embeddings prepended to the text while the model stays frozen |
| Soft prompt | The trained vectors themselves. They do not have to match any real word in the vocabulary |
| Hard prompt | A normal human-written prompt made of real tokens as covered in the Prompting lesson of the LLM module |
| Virtual token | One position of the soft prompt. num_virtual_tokens sets how many there are |
| Prompt initialisation | How the soft prompt starts. Random values or the embeddings of a chosen text such as a task description |
| P-tuning | A related method that generates the soft prompt through a small trainable encoder network instead of learning it directly |

### 3.2 Fundamental principles

A soft prompt of n virtual tokens is a matrix of shape n by d where d is the hidden size of the model. For GPT-2 small d is 768 so 10 virtual tokens give 10 x 768 = 7,680 trainable numbers. During the forward pass the input text is turned into token embeddings as usual. The soft prompt matrix is concatenated in front of them and the frozen model processes the longer sequence normally. Gradients flow back through the frozen layers but only the soft prompt matrix is updated.

![Trainable prompt tokens combining with actual input text and the frozen model processing everything normally from there](../images/prompt-tuning/1785776181515-236094845.png)

*This single upfront combination is exactly what makes prompt tuning simpler than the prefix tuning covered in the previous lesson.*

### 3.3 Important components

- A frozen pretrained model left completely unchanged during training.
- A small set of trainable soft prompt tokens added only at the very beginning of the input.
- A training process that adjusts only these soft prompt tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Freeze the entire pretrained model leaving all its original weights unchanged.
> - Initialize a small set of trainable soft prompt tokens.
> - Prepend these soft prompt tokens to the actual input text only at the input level.
> - Train only these soft prompt tokens on the task-specific data.

### 4.2 Internal processing

Internally nothing about the model changes. Attention in every layer can look at the soft prompt positions just like it looks at real tokens so their influence spreads through the whole network even though they only enter at layer zero. The attention mask is extended to cover the virtual tokens and with a causal language model the loss is computed only on the real text positions. One practical cost follows. The virtual tokens use up positions in the context window so a 20 token soft prompt leaves 20 fewer positions for the input.

### 4.3 Data flow

Text is tokenised and embedded. The soft prompt is fetched from its own small parameter table and placed in front. The combined sequence flows through the frozen transformer to produce logits. The loss is backpropagated to the soft prompt alone. At inference time the same soft prompt is attached to every request for that task.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Prefix tuning repeats trainable tokens at every layer. Prompt tuning uses trainable tokens only at the very input. These represent two levels of simplicity in parameter efficient tuning.

![Prefix tuning repeating trainable tokens at every layer and prompt tuning using trainable tokens only at the very input as two levels of simplicity](../images/prompt-tuning/1785776182946-223746001.png)

*This comparison highlights exactly how prompt tuning simplifies the prefix tuning approach covered in the previous lesson.*

### 5.2 Component interaction

- Prompt tuning simplifies the prefix tuning technique covered in the previous lesson.
- It relates conceptually to the prompting covered in an earlier module but with learned rather than hand-written tokens.
- Instruction tuning covered in the next lesson takes a different approach training a model directly to follow instructions.

### 5.3 Scalability considerations

Storage is where prompt tuning shines. A soft prompt for a model with hidden size 4,096 and 20 virtual tokens holds 81,920 numbers which is about 160 KB in 16 bit precision. Prefix tuning stores vectors for every layer and LoRA stores low rank matrices for several weight matrices per layer so both are larger. Because the base model is untouched a server can also batch requests for different tasks together with each row carrying its own soft prompt. This mixed task batching was one of the selling points in the original paper.

### 5.4 Where it fits in production

In practice prompt tuning is most attractive when one large frozen model must serve many small tasks and storage or per task memory matters more than the last few points of accuracy. For mid sized open models in 2026 most teams reach for LoRA first because it is more robust at smaller scales. Prompt tuning remains useful as a very cheap baseline and in research on model steering.

---

## 6. Examples

### 6.1 Beginner example

Count the trainable parameters. GPT-2 small has a hidden size of 768. With 10 virtual tokens the soft prompt holds 10 x 768 = 7,680 values. The base model has about 124.4 million parameters so the trainable share is about 0.006 percent. The code in section 7.1 prints exactly these numbers.

### 6.2 Intermediate example

Start the soft prompt from a meaningful text instead of random values. The original paper found that initialising from real vocabulary embeddings or class label words trains faster and more stably than random initialisation. The example below starts the soft prompt from the embeddings of a task instruction and trains it on a few labelled reviews.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from peft import PromptTuningConfig, PromptTuningInit, TaskType, get_peft_model

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token
base_model = AutoModelForCausalLM.from_pretrained("gpt2")

config = PromptTuningConfig(
    task_type=TaskType.CAUSAL_LM,
    num_virtual_tokens=8,
    prompt_tuning_init=PromptTuningInit.TEXT,
    prompt_tuning_init_text="Classify the review as positive or negative:",
    tokenizer_name_or_path="gpt2",
)
model = get_peft_model(base_model, config)

reviews = [
    ("The food was delicious and the staff were kind.", "positive"),
    ("Worst service ever and the room was dirty.", "negative"),
    ("Loved the movie and the songs were great.", "positive"),
    ("The phone stopped working after two days.", "negative"),
]
texts = [f"Review: {r}\nSentiment: {s}" for r, s in reviews]
batch = tokenizer(texts, return_tensors="pt", padding=True)
labels = batch["input_ids"].clone()
labels[batch["attention_mask"] == 0] = -100

optimizer = torch.optim.AdamW(model.parameters(), lr=3e-2)
model.train()
for step in range(30):
    loss = model(**batch, labels=labels).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    if step % 10 == 0 or step == 29:
        print(f"step {step:2d} loss {loss.item():.3f}")

soft_prompt = model.get_prompt_embedding_to_save(adapter_name="default")
print("soft prompt shape:", tuple(soft_prompt.shape))
```

Running this on a CPU prints the loss at steps 0 10 20 and 29. With seed 0 it falls from about 5.5 to about 3.2 and the last line prints soft prompt shape: (8, 768). Your exact loss values can differ slightly across hardware. Note the high learning rate of 3e-2. Soft prompts usually need a much larger learning rate than full fine-tuning and the original paper used 0.3.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform serving one frozen T5 or LLM backbone keeps a small table of soft prompts keyed by task name. When a request arrives the server looks up the task and prepends its soft prompt. Requests for different tasks share one GPU batch. Adding a new task means training and storing one small matrix rather than deploying a new model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that applies prompt tuning to GPT-2 with Hugging Face PEFT and prints how many parameters will be trained.

```python
from transformers import AutoModelForCausalLM
from peft import PromptTuningConfig, TaskType, get_peft_model

base_model = AutoModelForCausalLM.from_pretrained("gpt2")

config = PromptTuningConfig(task_type=TaskType.CAUSAL_LM, num_virtual_tokens=10)
model = get_peft_model(base_model, config)

model.print_trainable_parameters()
```

Output:

```text
trainable params: 7,680 || all params: 124,447,488 || trainable%: 0.0062
```

### 7.2 Code explanation

- PromptTuningConfig sets how many virtual tokens the soft prompt has. task_type=TaskType.CAUSAL_LM tells PEFT to wrap a decoder model so labels and attention masks are extended correctly.
- get_peft_model freezes every original weight and adds the soft prompt as the only trainable parameter.
- print_trainable_parameters confirms the count. 7,680 equals 10 virtual tokens times the hidden size of 768.
- get_prompt_embedding_to_save in section 6.2 returns the trained soft prompt matrix which is all you need to store per task.

### 7.3 Best coding practices

- Start with 8 to 20 virtual tokens. The original paper saw little gain beyond about 20 for most tasks.
- Initialise from text or class label embeddings rather than random values.
- Use a high learning rate for the soft prompt and watch the loss closely since prompt tuning can be unstable.
- Save the base model name and revision with every soft prompt because a soft prompt only works with the exact model it was trained on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT with PromptTuningConfig for prompt tuning plus PrefixTuningConfig and PromptEncoderConfig for prefix tuning and P-tuning.
- Hugging Face Transformers for the frozen base models.
- NVIDIA NeMo which has offered prompt learning with prompt tuning and P-tuning for its large models.

### 8.2 Frameworks

Prompt tuning plugs into any training loop because it only adds one parameter tensor. The PEFT model works with a plain PyTorch loop as in section 6.2 or with the Transformers Trainer.

### 8.3 Tools

Use the same evaluation set for prompt tuning and LoRA so the comparison is fair. Track accuracy and the number of trainable parameters together.

### 8.4 When to use each

| Method | Where trainable parts go | Typical trainable size | When to use |
|---|---|---|---|
| Prompt tuning | Only at the input | Thousands of values | Very large models and many tasks with tight storage |
| P-tuning | Input with a prompt encoder | Small | When plain prompt tuning trains unstably |
| Prefix tuning | Keys and values in every layer | Larger | When more steering power is needed |
| LoRA | Low rank updates to weight matrices | Larger still | Default choice for most fine-tuning today |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trains the fewest parameters of the common PEFT methods often under 0.01 percent of the model.
- One frozen model can serve many tasks in the same batch.
- Soft prompts are tiny files that are easy to version and ship.

### 9.2 Drawbacks

- On models below a few billion parameters it usually trails LoRA and full fine-tuning.
- Training can be slow to converge and sensitive to learning rate and initialisation.
- Virtual tokens consume part of the context window.
- Learned soft prompts are hard to interpret because the nearest real words rarely explain them.

### 9.3 Trade-offs

Prompt tuning trades adaptation power for size. The trade is very good on huge models and weaker on small ones so model scale is the main factor in the decision.

### 9.4 Common mistakes

- Using prompt tuning on a small model and expecting LoRA level results.
- Using the default low learning rate meant for full fine-tuning which makes the soft prompt barely move.
- Loading a soft prompt onto a different base model or tokenizer than the one it was trained with.

---

## 10. Best Practices

### 10.1 Industry standards

Treat prompt tuning as one option in a PEFT comparison rather than the default. Many teams run a quick prompt tuning baseline then try LoRA and keep whichever gives the best accuracy per stored megabyte.

### 10.2 Optimization techniques

Tune three things first. The number of virtual tokens the initialisation and the learning rate. Text initialisation and a learning rate far above the usual fine-tuning range often matter more than training longer.

### 10.3 Performance recommendations

Evaluate on a held out set and compare with a hard prompt baseline as well. If a carefully written hard prompt does nearly as well the soft prompt may not be worth maintaining.

---

## 11. Real Company Usage

### 11.1 Google Research

Prompt tuning was introduced by Brian Lester Rami Al-Rfou and Noah Constant at Google Research in 2021. Their experiments on T5 showed that prompt tuning becomes competitive with full fine-tuning as model size grows.

### 11.2 Hugging Face

The open source PEFT library from Hugging Face ships prompt tuning as PromptTuningConfig alongside LoRA prefix tuning and P-tuning. This is how most engineers try the method today.

### 11.3 NVIDIA

NVIDIA NeMo has supported prompt learning with prompt tuning and P-tuning so that one frozen large model can be adapted to many downstream tasks.

### 11.4 How the industry uses it today

Public reports from large companies show LoRA as the more common PEFT method in production. Prompt tuning appears mainly where many tasks must share one frozen model and in research. Treat any claim that a specific company uses prompt tuning in a product with caution unless it is backed by a paper or official documentation.

### 11.5 Production architecture

A typical design keeps one frozen backbone in GPU memory and a store of soft prompts keyed by task and base model revision. The serving layer attaches the right soft prompt per request and can mix tasks in one batch.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Prompt tune GPT-2 on a small sentiment dataset and compare it with prefix tuning and LoRA on the same data.

### 12.2 Step-by-step implementation

1. Load GPT-2 and a few hundred labelled reviews formatted as Review: text followed by Sentiment: label.
2. Train a prompt tuning model with 8 to 20 virtual tokens initialised from a task description.
3. Train prefix tuning and LoRA versions with the same data and number of steps.
4. Compare accuracy on a held out set trainable parameter counts and the size of the saved adapter files.

### 12.3 Production-ready approach

Save each soft prompt with the base model name revision and tokenizer. Load it with PeftModel.from_pretrained at serving time and keep a hard prompt fallback ready in case the soft prompt fails evaluation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a loss that does not move because the learning rate is too low. Another is forgetting task_type so labels and attention masks do not line up with the extra virtual tokens.

### 13.2 Debugging techniques

Check that print_trainable_parameters shows only the soft prompt. Overfit a handful of examples first. If the loss cannot drop on four examples the setup is wrong rather than the method.

### 13.3 Monitoring

Track training loss and validation accuracy per task. Watch for loss spikes which are common with high soft prompt learning rates.

### 13.4 Logging

Log the number of virtual tokens the initialisation text the learning rate and the base model revision for every trained soft prompt.

### 13.5 Security

Soft prompts are learned vectors that nobody can read so review their outputs with the same safety evaluations used for the base model. Store them with access control like any other model artefact.

### 13.6 Cost optimization

Prompt tuning is one of the cheapest fine-tuning options because optimiser state is tiny. The forward and backward passes still run through the full model so training compute is not tiny even though stored parameters are.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt tuning learns a few input embeddings and keeps the whole model frozen.
- Trainable size equals virtual tokens times hidden size such as 7,680 for 10 tokens on GPT-2.
- It works best on very large models and needs a high learning rate and good initialisation.

### 14.2 Important points to remember

- Prompt tuning is the lightest of the PEFT methods in this module after LoRA QLoRA and prefix tuning.
- Compare against LoRA and a hard prompt baseline before choosing it.
- The next lesson covers instruction tuning which trains a model to follow instructions well.

### 14.3 Quick revision

Prompt tuning adds a small set of trainable tokens only at the input of a frozen model offering the simplest and most lightweight adaptation approach covered in this module. The next lesson covers instruction tuning that takes a different path training a model specifically to follow instructions well.

