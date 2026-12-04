# Long-Context Fine-Tuning

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/long-context-fine-tuning

The previous lesson covered retrieval-augmented fine-tuning which teaches a model to use retrieved passages. This lesson covers long context fine-tuning. It adapts a model to read much longer inputs than it saw in pretraining. That matters for long documents and big codebases and extended conversations.

![A model trained on short sequences fine-tuned on progressively longer sequences learning to handle much longer inputs accurately](../images/long-context-fine-tuning/1785875353137-561113951.png)

*Long context fine-tuning trains a model on longer and longer sequences so it can use a bigger context window accurately.*

---

## 1. Introduction

### 1.1 What is it?

Long context fine-tuning is a short extra training stage that teaches a pretrained model to work with longer sequences than its original training length. A model pretrained on 4K token sequences might be extended to 32K or 128K tokens.

It usually has two parts. First the position encoding is adjusted so that far positions look familiar to the model. Most open models use RoPE (rotary position embedding) and the adjustment is called RoPE scaling. Second the model is trained on genuinely long documents so it learns to use information that is far away.

### 1.2 Why does it exist?

A model only learns positions it has seen. If you feed a model trained on 4K tokens a 16K token contract its RoPE angles go into ranges it never saw and the output often turns into nonsense. Pretraining from scratch at 128K is very expensive because attention cost grows with the square of the length. A short fine-tuning stage on long data is far cheaper and gets most of the benefit.

### 1.3 Why should you learn it?

Almost every recent open model gets its long context this way. Llama 3.1 was extended from 8K to 128K in stages. DeepSeek-V3 and Qwen models use YaRN scaling. When you read a model card that says rope_type yarn with factor 4 you need to know what that means and when to fine-tune further for your own long documents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A CA who reviews one page GST invoices all day is suddenly handed a 300 page annual report. The skill of reading is the same but keeping track of a figure on page 12 while checking a note on page 280 needs practice with long reports. Long context fine-tuning gives a model that practice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup in Mumbai wants a model that answers questions about full loan agreements of 60 to 100 pages. Their base model supports 8K tokens and the agreements run to about 50K tokens. Chunking loses links between a definition on page 2 and a clause on page 70. Extending the model to 64K with long context fine-tuning lets it read the whole agreement in one pass.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context window and flash attention covered in earlier modules describe the technical constraints and optimizations around sequence length. Long-context fine-tuning is the training process that actually extends a model's effective context window.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context window | The maximum number of tokens a model can take in one forward pass |
| RoPE | Rotary position embedding which encodes position by rotating query and key vectors by angles that grow with position |
| Position interpolation | Dividing positions by a scale factor so long sequences reuse the angle range seen in training |
| NTK-aware and YaRN scaling | Smarter RoPE scaling that stretches low frequencies more than high frequencies to keep local detail |
| RoPE base (theta) | The constant that sets how fast angles rotate. Raising it is another way to extend context |
| Effective context | The length up to which the model actually uses information well. It is often shorter than the advertised window |
| Lost in the middle | The tendency to use facts at the start and end of a long input better than facts in the middle |

### 3.2 Fundamental principles

Standard fine-tuning keeps sequence length fixed. Long context fine-tuning deliberately raises it and changes how positions are encoded.

Two facts drive every design choice. Attention compute grows with the square of the sequence length so 32K tokens need about 64 times the attention work of 4K tokens. And position extrapolation fails while interpolation works. A model handles angles inside its trained range well and angles beyond it badly. So we squeeze long positions back into the familiar range and then fine-tune so the model gets used to the finer spacing.

![Standard fine-tuning keeping sequence length fixed compared with long-context fine-tuning deliberately extending sequence length during training](../images/long-context-fine-tuning/1785875355247-283054705.png)

*This comparison is exactly why long-context fine-tuning requires its own deliberate training approach not just longer inputs at inference time.*

### 3.3 Important components

- Position encoding change: a rope_type such as linear or dynamic or yarn or llama3 or longrope with a scale factor and the original length.
- Long training data: books and long reports and whole code repositories. Short data is mixed in so short tasks do not get worse.
- Memory savers: FlashAttention and activation checkpointing and for very long lengths sequence parallelism across GPUs.
- Length schedule: training in stages such as 8K then 32K then 128K instead of one jump.
- Long context evaluation: needle in a haystack tests and benchmarks like RULER that measure effective context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the target length your task really needs.
> - Set RoPE scaling in the model config with factor equal to target length divided by original length.
> - Prepare long documents and pack them to the target length and keep some short examples.
> - Fine-tune for a few hundred to a few thousand steps with FlashAttention and activation checkpointing.
> - Increase the length in stages if the jump is large.
> - Test retrieval of facts at many depths and lengths and check that short task scores did not drop.

### 4.2 Internal processing

RoPE rotates each pair of dimensions in the query and key vectors by an angle equal to position times a frequency. Low frequency pairs rotate slowly and carry information about far apart tokens. In a model trained on 2K tokens these slow pairs never complete their range. At position 8K they reach angles the model never saw.

Position interpolation divides every position by the scale factor. Position 8191 then looks like position 2047.75. That sits at the very edge of the trained range because the last trained position is 2047. The cost is that neighbouring tokens are now only a quarter position apart so the model needs some fine-tuning to separate them again. Meta's position interpolation paper in 2023 extended LLaMA models to 32K with about 1000 fine-tuning steps this way. YaRN improves on it by interpolating only the low frequencies and leaving high frequencies alone so local word order stays sharp. Frequencies in between are blended and YaRN also scales attention logits slightly to keep attention from spreading too thin over long inputs.

![A model with a limited context window fine-tuning on progressively longer sequences adapting to track information across longer inputs extended context window available](../images/long-context-fine-tuning/1785875356952-340405055.png)

*This flow is exactly how long-context fine-tuning gradually extends a model's effective sequence length capability.*

### 4.3 Data flow

Data and compute are the two practical challenges.

- Data: you need documents that are truly long and where the answer depends on far away text. Research on scaling to 128K found that a few billion tokens of long data with upsampled long documents was enough for continued pretraining.
- Packing: short documents packed into one long sequence teach little about long range use. Masking attention across document boundaries stops the model from mixing unrelated documents but only real long documents teach it to use far away text.
- Compute: FlashAttention keeps attention memory linear in length but compute stays quadratic. Activation memory still grows with length so activation checkpointing is standard.
- Very long lengths: beyond what one GPU can hold you split the sequence across GPUs with sequence parallel methods such as ring attention or DeepSpeed Ulysses.

![Challenges specific to long-context fine-tuning including attention computation cost growing quickly with length and maintaining accuracy across the entire long input](../images/long-context-fine-tuning/1785875358654-669082606.png)

*This is exactly why techniques like flash attention covered in an earlier module become especially important for long-context fine-tuning.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model and a RoPE scaling setting and long training data go into a fine-tuning job that uses FlashAttention and activation checkpointing. The output is a model with a larger context window. It is checked with long context tests and then deployed on an inference server configured for the new length.

![A base model plus long-sequence training data fine-tuned with flash attention for efficiency extended to handle longer context windows deployed for long document tasks](../images/long-context-fine-tuning/1785875360204-920146476.png)

*This end-to-end view is exactly how long-context fine-tuning fits into preparing a model for tasks involving lengthy documents or conversations.*

### 5.2 Component interaction

- The previous lessons on continued pretraining connect directly here. Large extensions like 8K to 128K are really a continued pretraining stage on long data.
- This connects to context window and FlashAttention from earlier modules which explain the cost this lesson has to manage.
- It connects to retrieval-augmented fine-tuning from the previous lesson. Long context and retrieval are complementary. Retrieval picks what to read and long context lets the model read more of it at once.
- The serving stack must match. vLLM and similar servers read rope settings and max length from the config and the KV cache grows linearly with context so serving memory goes up too.

### 5.3 Scalability considerations

Memory and compute grow fast with length. With FlashAttention the attention matrix is never stored but activations for every token in every layer still are. A 7B model at 32K tokens usually needs activation checkpointing and often several GPUs. LongLoRA from 2023 cut this cost by training LoRA adapters plus the embedding and norm layers with shifted sparse attention during training and full attention at inference. It extended Llama 2 7B to 100K tokens on one machine with eight A100 GPUs.

### 5.4 Where it fits in production

Production use cases are contract and policy review and long call transcripts and codebase assistants and multi-hour chat history. Many teams combine a long context model with retrieval rather than sending everything every time because long prompts cost more and are slower.

---

## 6. Examples

### 6.1 Beginner example

Read the RoPE numbers yourself. The first program in section 7 computes the rotation angle of the slowest RoPE pair. It shows that plain extrapolation to 8K produces angles four times larger than anything seen in training and that interpolation brings them back into range.

### 6.2 Intermediate example

Build a tiny Llama model with YaRN scaling from 2K to 8K and run a training step on a 6000 token sequence. This is the second program in section 7. For a real model you load pretrained weights with from_pretrained and pass the same rope_parameters before fine-tuning on long documents.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech team takes an open 8B model with a 32K window and fine-tunes a LoRA adapter on 64K token sequences built from full contracts with YaRN factor 2. Before release they run a needle test that hides a specific clause at ten depths across ten lengths and they rerun their short question answering suite to confirm it did not drop.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program shows why plain extrapolation fails and how position interpolation fixes it. It uses only NumPy.

```python
import numpy as np

dim = 8
base = 10000.0
inv_freq = 1.0 / base ** (np.arange(0, dim, 2) / dim)


def rope_angles(position, scale=1.0):
    return (position / scale) * inv_freq


trained_length = 2048
target_length = 8192
scale = target_length / trained_length

print(f"slowest angle seen in training: {rope_angles(trained_length - 1)[-1]:.4f}")
print(f"slowest angle at 8191 plain:    {rope_angles(target_length - 1)[-1]:.4f}")
print(f"slowest angle at 8191 scaled:   {rope_angles(target_length - 1, scale)[-1]:.4f}")

```

Output:

```text
slowest angle seen in training: 2.0470
slowest angle at 8191 plain:    8.1910
slowest angle at 8191 scaled:   2.0478
```

The second program sets up YaRN scaling in Hugging Face Transformers 5.x where RoPE settings live in rope_parameters. Older 4.x versions used a rope_scaling dictionary with the same keys. It builds a tiny random model so it runs on a laptop CPU in a few seconds and does one forward and backward pass on 6000 tokens which is beyond the original 2048.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM

config = LlamaConfig(
    vocab_size=1000,
    hidden_size=64,
    intermediate_size=128,
    num_hidden_layers=2,
    num_attention_heads=4,
    num_key_value_heads=4,
    max_position_embeddings=8192,
    use_cache=False,
    rope_parameters={
        "rope_type": "yarn",
        "rope_theta": 10000.0,
        "factor": 4.0,
        "original_max_position_embeddings": 2048,
    },
)
model = LlamaForCausalLM(config)
model.activation_checkpointing_enable()
model.train()

input_ids = torch.randint(0, config.vocab_size, (1, 6000))
output = model(input_ids=input_ids, labels=input_ids)
output.loss.backward()
print(config.rope_parameters["rope_type"], config.max_position_embeddings)
print(tuple(output.logits.shape))

```

Output:

```text
yarn 8192
(1, 6000, 1000)
```

### 7.2 Code explanation

- inv_freq holds one rotation frequency per pair of dimensions exactly as in RoPE. The last entry is the slowest.
- rope_angles multiplies position by frequency. Passing scale divides the position first which is position interpolation.
- At position 8191 the plain angle 8.19 is far outside the trained maximum 2.05 while the scaled angle 2.0478 sits right at the edge of the trained range.
- In the second program rope_parameters selects yarn with factor 4 and original_max_position_embeddings 2048 so the model targets 8192 tokens.
- activation_checkpointing_enable trades extra compute for much lower activation memory. Older Transformers versions call it gradient_checkpointing_enable and that name is now a deprecated alias.
- The loss.backward call proves the model trains at 6000 tokens. In real work you would wrap this in a Trainer or SFTTrainer with long packed documents.

### 7.3 Best coding practices

- Use FlashAttention through attn_implementation when loading the model on a supported GPU.
- Turn on activation checkpointing for any sequence above a few thousand tokens.
- Set the scale factor from the real target length and do not stretch further than needed.
- Mix a share of short examples into the long data so short tasks keep their quality.
- Extend in stages for large jumps rather than going from 4K to 128K in one step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: rope_parameters for linear and dynamic and yarn and llama3 and longrope scaling plus FlashAttention support through attn_implementation.
- flash-attn: the FlashAttention kernels used by most training stacks.
- PEFT: LoRA adapters for cheaper long context fine-tuning as in LongLoRA.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth from the frameworks module all expose sequence length and RoPE scaling options in their configs. For lengths beyond one GPU frameworks such as Megatron and DeepSpeed provide sequence or context parallelism.

### 8.3 Tools

Use needle in a haystack tests to check retrieval at many depths. Use RULER from NVIDIA or LongBench for broader long context tasks. RULER showed that many models claiming 128K had a much shorter effective context so always measure your own.

### 8.4 When to use each

Use long context fine-tuning when your inputs regularly exceed the window and the task needs links across the whole input. If only a few passages matter retrieval is usually cheaper. If the base model already supports your length well test it first before training anything.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The model can read whole contracts or transcripts or code files in one pass.
- It avoids chunking errors where related facts land in different chunks.
- Extension through RoPE scaling plus a short fine-tune costs a small fraction of pretraining at the long length.

### 9.2 Drawbacks

- Training and serving memory and compute rise sharply with length.
- Models still lose accuracy on facts in the middle of long inputs as the Lost in the Middle study from 2023 showed.
- Short context quality can drop if the long data is not mixed with short data.
- Long prompts raise latency and cost per request at inference time.

### 9.3 Trade-offs

Long context fine-tuning trades higher training and serving cost for the ability to reason over a whole long input at once. Retrieval trades the other way. Many systems use both.

### 9.4 Common mistakes

- Extending the window by changing max_position_embeddings alone without RoPE scaling or any training.
- Training on short documents packed together and expecting long range skills.
- Testing only at short lengths or only with the needle at the start of the input.
- Serving with a different rope setting or max length than the one used in training.

---

## 10. Best Practices

### 10.1 Industry standards

Published model reports extend context in stages with RoPE scaling and a mix of long and short data. They then verify with needle tests and long context benchmarks before release.

### 10.2 Optimization techniques

Use FlashAttention and activation checkpointing and LoRA where possible. Sort or bucket training sequences by length to reduce padding. Use sequence parallelism only when one GPU cannot hold a single sequence.

### 10.3 Performance recommendations

Pick the smallest window that covers your real inputs with some margin. Doubling the window roughly doubles KV cache memory per request at serving time and raises attention compute even more.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini 1.5 report from 2024 described a context window of up to one million tokens in production and up to ten million in research tests with near perfect needle retrieval.

### 11.2 OpenAI

OpenAI raised context windows across model generations from 4K tokens in early GPT-3.5 to 128K in GPT-4 Turbo and later to one million tokens in the GPT-4.1 models.

### 11.3 Meta

Meta published position interpolation in 2023. The Llama 3 paper describes extending Llama 3.1 from 8K to 128K tokens in six stages of continued pretraining. Code Llama raised the RoPE base to one million to support long code files.

### 11.4 DeepSeek

The DeepSeek-V3 report describes two extension stages from 4K to 32K and then to 128K using YaRN after the main pretraining run.

### 11.5 Alibaba Qwen

Qwen model cards document YaRN settings that users can enable in the config to stretch the native window further for long inputs.

### 11.6 Microsoft

Microsoft Research published LongRoPE in 2024 and the Phi-3 128K models ship with the longrope rope type in their configs.

### 11.7 Production architecture

A typical production pipeline adds a long context stage after the main fine-tune. It checks needle and RULER style scores and short task scores and then deploys with matching rope settings and max length on the inference server.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small long context test bench. It extends a tiny model with YaRN and measures how far it can go before memory runs out. Then it creates needle in a haystack prompts for a real model.

### 12.2 Step-by-step implementation

1. Run both programs from section 7 and confirm the outputs.
2. Change the sequence length in the second program to 2000 and 4000 and 8000 and record time and memory for each.
3. Turn activation checkpointing off and compare memory.
4. Write a function that hides a random fact at a chosen depth inside filler text and builds the question for it.
5. Plan a real run: target length and rope factor and data sources and evaluation grid.

### 12.3 Production-ready approach

A production-ready approach picks the target length from real data. It uses RoPE scaling and long plus short training data and memory savers. It evaluates at many lengths and depths and serves with exactly the same configuration.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that does well on short tests but outputs garbage beyond its old length because the rope settings were not saved in the config or the server overrode them. Another is good needle scores but weak real tasks because needle tests only check simple lookup.

### 13.2 Debugging techniques

When long context accuracy looks weak plot accuracy against length and against the depth of the key fact. A sharp drop just after the old training length points at position encoding. A dip in the middle points at the lost in the middle effect and needs more long training data.

### 13.3 Monitoring

Monitor input length distribution in production. If most requests are short you may be paying for a window you do not need. If many requests are cut off the window is too small.

### 13.4 Logging

Log rope type and factor and original length and max length and training sequence lengths for every run so the serving config can be checked against them.

### 13.5 Security

Long documents such as contracts often hold personal and financial data. Remove or mask such data before training. A long context model can also repeat any secret placed in its prompt so treat the whole context as sensitive.

### 13.6 Cost optimization

Extend only as far as the application needs. Use LoRA and staged lengths and stop training once long context scores plateau. A few hundred to a few thousand steps is often enough after RoPE scaling.

---

## 14. Summary

### 14.1 Key takeaways

- Long context fine-tuning teaches a model to use more tokens than it saw in pretraining.
- RoPE scaling such as position interpolation or YaRN keeps far positions inside the trained angle range.
- Training on real long documents plus short data teaches the model to use far information without forgetting short tasks.
- Effective context must be measured with needle tests and benchmarks such as RULER.

### 14.2 Important points to remember

- Set rope_parameters and train on long data. Changing max length alone does not work.
- Use FlashAttention and activation checkpointing and extend in stages.
- Serve with exactly the training configuration.
- The next lesson covers self-improvement loops where a model generates and filters its own training data.

### 14.3 Quick revision

Long context fine-tuning extends the usable window through RoPE scaling and a short training stage on long documents. It needs memory savers and careful evaluation at many lengths and depths. The next lesson covers self-improvement loops where a model generates and filters its own training data.

