# P-Tuning

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/p-tuning

The previous lesson covered Prompt Tuning, where a few trainable vectors are added in front of the input of a frozen model. This lesson covers P-tuning, introduced by Liu et al. in 2021 in the paper GPT Understands, Too. P-tuning also learns continuous prompt vectors, but it does not train them directly. It generates them with a small trainable prompt encoder, which makes training more stable. A follow up called P-tuning v2 then moved these prompts into every layer.

![A frozen base model with a small trainable prompt encoder feeding a continuous prompt into every layer](../images/p-tuning/1785862350082-576593483.png)

*This is exactly what p-tuning does: it trains a small prompt encoder that produces continuous prompts fed into the frozen model rather than training the model itself.*

---

## 1. Introduction

### 1.1 What is it?

P-tuning keeps the language model frozen and learns a short sequence of virtual tokens. These are not real words. Each virtual token is a trainable vector with the same size as a word embedding. A small network called the prompt encoder (an LSTM followed by an MLP in the paper, or just an MLP) produces these vectors. They are placed at the input, before or around the real tokens, and only the encoder is trained.

### 1.2 Why does it exist?

Hand written prompts are brittle. Liu et al. showed that changing a single word in a prompt can swing accuracy on a knowledge probing task by more than 20 points. Training the prompt vectors directly by gradient descent is also unstable, because the vectors are independent and the loss surface is rough. The prompt encoder ties the virtual tokens together so they are learned as one smooth sequence, which trains more reliably.

### 1.3 Why should you learn it?

P-tuning sits between prompting and fine-tuning. It shows how a frozen model can be steered only through its input, how reparameterisation through a small network stabilises training, and why such methods work well on large models but poorly on small ones. These ideas explain the whole family of soft prompt methods in Hugging Face PEFT.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a radio with a frozen circuit inside. You cannot rewire it. You can only turn the tuning knob. Prompt tuning gives you many separate knobs that you turn one by one. P-tuning gives you one small control panel that moves all the knobs together in a coordinated way, so finding the right station is faster and steadier.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Mumbai needs a frozen LLM to classify customer messages into ten complaint types. Their best hand written prompt gives unstable results, and small wording changes move accuracy a lot. They cannot store a fine-tuned copy of the model for each of their twenty internal tasks. P-tuning lets them learn a prompt per task from labelled examples and store only a few thousand numbers per task at inference.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt Tuning in the previous lesson trains prompt vectors directly and is known to be hard to optimise, especially on smaller models. P-tuning adds the prompt encoder to fix this. Knowing both makes it clear why P-tuning v2 and prefix tuning later moved prompts deeper into the model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Virtual token | A trainable vector that sits in the input sequence like a word embedding but is not a real word |
| Continuous (soft) prompt | A sequence of virtual tokens learned by gradient descent |
| Discrete (hard) prompt | A hand written text prompt made of real tokens |
| Prompt encoder | A small LSTM plus MLP (or only an MLP) that turns trainable input embeddings into the virtual token vectors |
| Reparameterisation | Learning the prompt through another network instead of directly, to make training stable |
| Anchor tokens | Real task words kept in the template next to the virtual tokens, such as a question mark in a QA template |
| P-tuning v2 | A later version that adds trainable prompts to every layer, like prefix tuning, and usually drops the encoder |

### 3.2 Fundamental principles

Prompt Tuning trains vectors only at the input and trains them directly. P-tuning also works only at the input layer, but generates the vectors through a prompt encoder. P-tuning v2 (Liu et al. 2022) is the version that feeds trainable prompts into every layer; that change let it match full fine-tuning across model sizes from about 300M to 10B parameters, where input only methods fall behind on smaller models. When you see a diagram of prompts entering every layer, it describes P-tuning v2 and prefix tuning, not the original P-tuning.

![Prompt tuning training vectors only at the input compared with p-tuning using a trainable prompt encoder feeding multiple layers](../images/p-tuning/1785862354355-926094941.png)

*This comparison is exactly how p-tuning extends the simpler idea of prompt tuning into a more flexible learned approach.*

### 3.3 Important components

- Trainable input embeddings: one learned starting vector per virtual token, fed into the prompt encoder.
- Prompt encoder: a bidirectional LSTM followed by a two layer MLP in the paper. Hugging Face PEFT supports an MLP or an LSTM encoder.
- Template: where the virtual tokens go in the input, optionally mixed with anchor tokens from the task.
- Frozen base model: all its weights stay fixed. Only the encoder (and optionally a task head) is trained.
- Cached prompts: after training the encoder output is fixed, so you can compute the prompt vectors once and drop the encoder.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose the number of virtual tokens, for example 10 to 20.
> - Create one trainable embedding per virtual token and pass all of them through the prompt encoder.
> - Look up the normal word embeddings of the real input.
> - Concatenate the virtual token vectors with the input embeddings.
> - Run the frozen model on these embeddings and compute the task loss.
> - Backpropagate and update only the prompt encoder and its input embeddings.
> - After training compute the prompt vectors once and save them for inference.

### 4.2 Internal processing

The model never sees token IDs for the virtual tokens. It receives inputs_embeds, a tensor of vectors, where the first positions hold the encoder output and the remaining positions hold the real word embeddings. The frozen attention layers attend to the virtual tokens like any other position, so the prompt can change what every real token pays attention to. Gradients flow back through the frozen model into the encoder.

![A discrete text prompt turned into continuous vectors by a prompt encoder inserted into the model processed with real input](../images/p-tuning/1785862357717-604481684.png)

*This flow is exactly how p-tuning turns a plain text idea into a learned optimized signal the frozen model can use.*

### 4.3 Data flow

The prompt encoder is a small LSTM network or a small MLP network. An LSTM makes each virtual token depend on its neighbours, which the paper argued gives a more natural sequence. An MLP is simpler and is often enough. Either way the encoder is used only during training; the final prompt vectors are what matter at inference.

![A prompt encoder implemented as a small LSTM network or a small MLP network](../images/p-tuning/1785862367125-705742331.png)

*This is exactly the kind of lightweight architecture choice that keeps p-tuning efficient since the encoder itself is tiny compared to the frozen base model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user's task input is turned into word embeddings. The prompt encoder produces the virtual token vectors. Both are concatenated and sent into the frozen base model, which produces the task output.

![A user task input passing through a trainable prompt encoder into a frozen base model producing task output](../images/p-tuning/1785862374182-547395085.png)

*This end-to-end view is exactly how p-tuning fits within the broader parameter efficient fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The previous lesson (Prompt Tuning) trains input prompt vectors directly; P-tuning adds the prompt encoder on top of that idea.
- Prefix Tuning, two lessons back, puts trainable vectors into the keys and values of every layer, which is close to what P-tuning v2 does.
- The next lesson covers IA3, which leaves the input alone and instead learns vectors that rescale activations inside the model.
- Adapter Tuning modifies the layers themselves, a different point of control from soft prompts.

### 5.3 Scalability considerations

The prompt encoder stays small whatever the size of the base model, and after training only the prompt vectors are needed (for example 20 x 4096 numbers for a 7B model). The cost is sequence length: every virtual token adds a position to every request, which uses context window and attention compute. Quality also depends on scale: input only soft prompts work well on very large models and noticeably worse on models below a few billion parameters.

### 5.4 Where it fits in production

P-tuning fits when you want many tasks on one frozen model with extremely small per task storage. NVIDIA NeMo offered p-tuning for its GPT models for this reason. Today most teams pick LoRA for generation tasks because it is more accurate on small and mid sized models, but soft prompts remain useful for multi task setups and research.

---

## 6. Examples

### 6.1 Beginner example

Hugging Face PEFT implements P-tuning as PromptEncoderConfig. This example builds a tiny GPT-2 model locally and attaches 10 virtual tokens with an MLP encoder.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel
from peft import PromptEncoderConfig, get_peft_model

torch.manual_seed(0)
config = GPT2Config(n_layer=4, n_embd=256, n_head=4, vocab_size=5000, bos_token_id=0, eos_token_id=0)
model = GPT2LMHeadModel(config)

peft_config = PromptEncoderConfig(
    task_type="CAUSAL_LM",
    num_virtual_tokens=10,
    encoder_hidden_size=128,
    encoder_reparameterization_type="MLP",
)
model = get_peft_model(model, peft_config)
model.print_trainable_parameters()

input_ids = torch.randint(0, 5000, (2, 16))
out = model(input_ids=input_ids)
print("logits shape:", tuple(out.logits.shape))

trainable = [n for n, p in model.named_parameters() if p.requires_grad]
print("trainable tensors:", len(trainable))
print(trainable[0])

# Output:
# trainable params: 84,992 || all params: 4,786,688 || trainable%: 1.7756
# logits shape: (2, 26, 5000)
# trainable tensors: 7
# prompt_encoder.default.embedding.weight

```

The logits have 26 positions: 10 virtual tokens plus 16 real tokens. Only the prompt encoder's 7 tensors are trainable, about 85,000 numbers.

### 6.2 Intermediate example

To use P-tuning with a real model, load it with AutoModelForCausalLM.from_pretrained, wrap it with the same PromptEncoderConfig and train with the usual Trainer or a plain loop. Use a much higher learning rate than full fine-tuning (around 1e-3 to 1e-2 is common for soft prompts). For classification, keep anchor words such as the label names in the template so the model maps its answer to them.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team runs one frozen model for several text classification tasks. For each task they train a P-tuning encoder, then compute the final 20 prompt vectors and store them. At request time the service loads the prompt vectors for the requested task and prepends them to the input embeddings. Adding a task means storing a few hundred KB instead of a new model.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version builds P-tuning from scratch in PyTorch so you can see every part: trainable embeddings, a bidirectional LSTM plus MLP encoder, concatenation with the input embeddings and a frozen GPT-2 style model built locally. The toy task asks the model to output token 42 at every position.

```python
import torch
import torch.nn as nn
from transformers import GPT2Config, GPT2LMHeadModel


class PromptEncoder(nn.Module):
    def __init__(self, num_virtual_tokens, hidden_size):
        super().__init__()
        self.embedding = nn.Embedding(num_virtual_tokens, hidden_size)
        self.lstm = nn.LSTM(hidden_size, hidden_size // 2, num_layers=2, bidirectional=True, batch_first=True)
        self.mlp = nn.Sequential(nn.Linear(hidden_size, hidden_size), nn.ReLU(), nn.Linear(hidden_size, hidden_size))
        self.register_buffer("ids", torch.arange(num_virtual_tokens))

    def forward(self, batch_size):
        x = self.embedding(self.ids).unsqueeze(0)
        x, _ = self.lstm(x)
        return self.mlp(x).expand(batch_size, -1, -1)


class PTuningModel(nn.Module):
    def __init__(self, base, num_virtual_tokens):
        super().__init__()
        self.base = base
        for p in self.base.parameters():
            p.requires_grad = False
        self.n = num_virtual_tokens
        self.encoder = PromptEncoder(num_virtual_tokens, base.config.n_embd)

    def forward(self, input_ids):
        tok = self.base.get_input_embeddings()(input_ids)
        prompts = self.encoder(input_ids.size(0))
        embeds = torch.cat([prompts, tok], dim=1)
        logits = self.base(inputs_embeds=embeds).logits
        return logits[:, self.n:, :]


torch.manual_seed(0)
base = GPT2LMHeadModel(GPT2Config(n_layer=2, n_embd=64, n_head=2, vocab_size=100, bos_token_id=0, eos_token_id=0))
base.eval()
model = PTuningModel(base, num_virtual_tokens=8)
trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
total = sum(p.numel() for p in model.parameters())
print(f"trainable {trainable:,} of {total:,}")

x = torch.randint(0, 100, (16, 6))
y = torch.full_like(x, 42)
opt = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=1e-2)
for step in range(201):
    loss = nn.functional.cross_entropy(model(x).reshape(-1, 100), y.reshape(-1))
    opt.zero_grad()
    loss.backward()
    opt.step()
    if step % 50 == 0:
        print(f"step {step:3d} loss {loss.item():.3f}")

with torch.no_grad():
    frozen_prompts = model.encoder(1)
print("prompt vectors cached for inference:", tuple(frozen_prompts.shape))

# Output:
# trainable 59,008 of 231,040
# step   0 loss 4.630
# step  50 loss 4.201
# step 100 loss 4.201
# step 150 loss 4.201
# step 200 loss 4.201
# prompt vectors cached for inference: (1, 8, 64)

```

The loss drops in the first 50 steps and then stops at 4.201. That is not a bug. The base model here has random weights, so it has no knowledge that a prompt could unlock. A prompt can only steer what a frozen model already knows. On a real pretrained model the same code steers useful behaviour, and this plateau is also a small picture of why soft prompts work worse on small or weak models.

### 7.2 Code explanation

- PromptEncoder holds one learned embedding per virtual token, passes them through a 2 layer bidirectional LSTM and an MLP, and expands the result to the batch size.
- PTuningModel freezes every base parameter, builds inputs_embeds by concatenating prompt vectors and word embeddings, and drops the virtual positions from the logits.
- Only the encoder parameters go to AdamW, so the frozen model never changes.
- After training, model.encoder(1) gives the final prompt vectors, which can be cached so the encoder is not needed at inference.

### 7.3 Best coding practices

- Use PEFT's PromptEncoderConfig in real projects; it handles attention masks, generation and saving for you.
- Start with 10 to 20 virtual tokens and tune from there.
- Pass the frozen model inputs_embeds rather than trying to add fake tokens to the tokenizer.
- Put the base model in eval mode when you want deterministic behaviour, and compare against a hand written prompt baseline.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: PromptEncoderConfig for P-tuning, with PromptTuningConfig and PrefixTuningConfig for the related methods.
- THUDM P-tuning and P-tuning v2 repositories: the original research code from the paper authors.
- NVIDIA NeMo: supported p-tuning and prompt tuning for its GPT models.

### 8.2 Frameworks

The PEFT model works with the Hugging Face Trainer and with TRL. Because soft prompts only change the input, they work with any decoder or encoder model that accepts inputs_embeds.

### 8.3 Tools

There is no direct way to read a soft prompt as text. A rough check is to find the nearest real token embedding to each virtual token, but the result is usually not meaningful words. Judge a soft prompt by task metrics on a validation set.

### 8.4 When to use each

Use P-tuning when you want the smallest possible per task storage and you work with a large model. Use P-tuning v2 or prefix tuning when you need better accuracy on smaller models or on hard sequence labelling tasks. Use LoRA when accuracy matters most and you can store a few MB per task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The base model is fully frozen, so one copy serves every task.
- Per task storage after training is tiny: just num_virtual_tokens x hidden_size numbers.
- The prompt encoder makes training more stable than plain prompt tuning.
- It removes trial and error over prompt wording by learning the prompt from data.

### 9.2 Drawbacks

- Soft prompts are not human readable, so you cannot inspect what the model was told.
- Input only P-tuning falls behind fine-tuning on smaller models and on hard tasks such as sequence labelling; P-tuning v2 was created to close that gap.
- Virtual tokens use part of the context window and add attention cost on every request.
- Results can be sensitive to the number of virtual tokens, the encoder type and the learning rate.

### 9.3 Trade-offs

P-tuning trades readability and some accuracy for the smallest per task footprint and a frozen shared model. Moving the prompts into every layer (P-tuning v2) buys accuracy back at the cost of more trainable parameters.

### 9.4 Common mistakes

- Confusing P-tuning with P-tuning v2 and expecting deep prompt results from input only prompts.
- Using a full fine-tuning learning rate such as 2e-5, which is far too low for soft prompts.
- Using a small base model and blaming the method when accuracy is poor.
- Skipping a hand written prompt baseline, so you do not know if training helped.

---

## 10. Best Practices

### 10.1 Industry standards

Use PEFT's PromptEncoderConfig, keep the base model and tokenizer versions fixed with the saved prompt, and evaluate against both a hand written prompt and a LoRA baseline.

### 10.2 Optimization techniques

Sweep the number of virtual tokens (for example 8, 16, 32), try both MLP and LSTM encoders, and use a learning rate around 1e-3 to 1e-2. Add anchor tokens from the task, such as label words, to the template.

### 10.3 Performance recommendations

Cache the final prompt vectors after training so inference does not run the encoder. Keep the number of virtual tokens small because each one adds a position to every request.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers (Lester et al. 2021, The Power of Scale for Parameter-Efficient Prompt Tuning) showed that input only soft prompts match full fine-tuning on T5 models of about 11B parameters but fall well behind on small ones. This scale effect applies to P-tuning too.

### 11.2 Tsinghua University

P-tuning came from Tsinghua University and collaborators (Liu et al. 2021, GPT Understands, Too). The paper showed GPT style models can match BERT style models on language understanding benchmarks such as SuperGLUE when given learned prompts.

### 11.3 P-tuning v2

P-tuning v2 (Liu et al. 2022) from the same group added prompts to every layer and matched full fine-tuning across model sizes and on sequence labelling tasks such as named entity recognition.

### 11.4 NVIDIA

NVIDIA's NeMo framework included p-tuning and prompt tuning for its GPT models so one frozen large model could be customised for many tasks.

### 11.5 Hugging Face

Hugging Face PEFT made P-tuning available to everyone as PromptEncoderConfig, next to prompt tuning and prefix tuning.

### 11.6 Microsoft and LoRA

In practice LoRA (from Microsoft) became the more common choice for LLM fine-tuning because it is more accurate on small and medium models. Soft prompts remain common in research and multi task setups.

### 11.7 Production architecture

A typical setup stores one frozen model, keeps cached prompt vectors per task in a small store, and prepends the right prompt to the input embeddings for each request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sentiment classifier for Hindi and English product reviews on a frozen small pretrained model using P-tuning, and compare it with a hand written prompt and with LoRA.

### 12.2 Step-by-step implementation

1. Load a small pretrained model and tokenizer and a labelled review dataset.
2. Write a hand written prompt baseline and record its accuracy.
3. Wrap the model with PromptEncoderConfig (16 virtual tokens, MLP encoder) and train with a learning rate around 3e-3.
4. Repeat with LoraConfig on the same data.
5. Compare accuracy, trainable parameters and stored size for the three approaches.

### 12.3 Production-ready approach

Save the PEFT prompt with save_pretrained, record the base model revision, cache the prompt vectors for serving and add a regression test that checks accuracy on a fixed validation set before each release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting the attention mask for the virtual tokens when building a custom implementation, so the model ignores or misreads the prompt. PEFT handles this automatically. Another is reading the wrong positions of the logits because the virtual tokens shift every real token to the right.

### 13.2 Debugging techniques

If training does not move, check that the encoder parameters have gradients and that the learning rate is high enough. If the loss falls but accuracy stays low, try more virtual tokens, P-tuning v2 style deep prompts or a larger base model.

### 13.3 Monitoring

Track task accuracy per prompt over time and watch the input length, since virtual tokens reduce the room left for user text.

### 13.4 Logging

Log the number of virtual tokens, encoder type and hidden size, learning rate, base model revision and validation scores for every run.

### 13.5 Security

Keep prompts for different tasks or customers separate and versioned. A soft prompt trained on one customer's data should never be applied to another customer's requests.

### 13.6 Cost optimization

Soft prompts are the cheapest PEFT method to store. Keep the virtual token count low to save context and compute on every request.

---

## 14. Summary

### 14.1 Key takeaways

- P-tuning learns continuous virtual tokens at the input of a frozen model.
- A small prompt encoder (LSTM plus MLP, or MLP) generates the virtual tokens and makes training more stable than plain prompt tuning.
- Input only soft prompts work best on large models; P-tuning v2 adds prompts to every layer to close the gap on smaller models.
- After training only the prompt vectors are needed for inference.

### 14.2 Important points to remember

- P-tuning (input layer, with encoder) and P-tuning v2 (every layer) are different methods.
- Use a high learning rate and compare against a hand written prompt.
- The next lesson covers IA3, a PEFT method that learns vectors which rescale activations inside the model.

### 14.3 Quick revision

P-tuning trains a small prompt encoder that produces continuous virtual tokens placed at the input of a frozen model. It is stable and tiny to store but works best on large models. The next lesson covers IA3, a PEFT method that learns vectors which rescale activations inside the model.

