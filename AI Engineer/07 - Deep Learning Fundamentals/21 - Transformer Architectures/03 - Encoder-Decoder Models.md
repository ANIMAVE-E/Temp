# Encoder-Decoder Models

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/encoder-decoder-models

The previous lesson covered decoder-only models a pure generation architecture with no separate encoder. Encoder-decoder models close the loop by combining both halves back together well suited to tasks with a clearly separate input to transform.

![An input sequence processed by an encoder and then a decoder to produce an output sequence](../images/encoder-decoder-models/1785843899907-31827441.png)

*This is exactly what encoder decoder models do: they use both halves together well suited to tasks like translation.*

---

## 1. Introduction

### 1.1 What is it?

An encoder-decoder model uses both halves of the original transformer. The encoder reads the whole input with bidirectional attention and turns it into a set of vectors. The decoder then writes the output one token at a time. Each decoder layer has causal self-attention over the output written so far and cross-attention over the encoder vectors. This is the design of the 2017 paper Attention Is All You Need which was built for machine translation.

Well-known encoder-decoder models include T5 and BART for text MarianMT NLLB and IndicTrans2 for translation and Whisper for speech to text. In Whisper the encoder reads audio features and the decoder writes the transcript.

### 1.2 Why does it exist?

Encoder-decoder models exist for sequence to sequence tasks where the input and output are clearly different things. Examples are an English sentence and its Hindi translation or a long article and its summary. The encoder can read the full source in both directions before a single output token is written. The decoder can look back at any part of the source at every step through cross-attention.

### 1.3 Why should you learn it?

Encoder-decoder models are still strong choices for translation speech recognition and summarisation especially when you want a small model fine-tuned for one task. T5 and BART get their own lessons later in this module. Knowing this design also helps you understand cross-attention which reappears in image captioning and speech models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator first fully reading and understanding a source document then separately writing out a translation based on that understanding mirrors exactly how an encoder-decoder model separates understanding the input from generating the output.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a summarization system has a clear separate input the original document and a clear separate output the summary. Encoder-decoder models are specifically designed for this kind of explicit input-to-output transformation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an encoder-decoder design a model must squeeze the source and the output into one left to right stream. The source would then be read only with causal attention. An encoder gives the source a full bidirectional reading once and the decoder can consult it at every step.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder-decoder model | A transformer with an encoder for the input and a decoder for the output connected by cross-attention |
| Sequence to sequence | A task that maps one sequence to another such as translation or summarisation |
| Source sequence | The input passed to the encoder |
| Target sequence | The output the decoder generates |
| Cross-attention | Attention where queries come from the decoder and keys and values come from the encoder output |
| Teacher forcing | During training the decoder is fed the correct previous target tokens instead of its own predictions |

### 3.2 Fundamental principles

Decoder-only models handle open-ended continuation well but some tasks have a clearly separate input to transform. Encoder-decoder models handle this transformation explicitly.

![Decoder-only handling open-ended continuation well some tasks having a clearly separate input to transform and encoder-decoder models handling this transformation explicitly](../images/encoder-decoder-models/1785772945980-372280819.png)

*This exact distinction open-ended continuation versus explicit transformation is what determines whether decoder-only or encoder-decoder is the better architectural fit for a task.*

### 3.3 Important components

- The encoder which reads the source with bidirectional self-attention.
- The decoder which has causal self-attention over the target so far plus cross-attention over the encoder output in every layer.
- A language modelling head on the decoder that outputs logits over the vocabulary.
- Separate source and target sequences unlike the single stream in decoder-only models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise the source and pass it through the encoder once to get one vector per source token.
> - Start the decoder with a special start token.
> - In each decoder layer apply causal self-attention over the target tokens so far then cross-attention over the encoder vectors then the feed-forward network.
> - Pick the next target token from the output logits and append it.
> - Repeat until an end token or the length limit.

### 4.2 Internal processing

The encoder runs once per input. Its output vectors are reused at every decoding step. In cross-attention the queries come from the decoder and the keys and values come from the encoder output. So the cross-attention keys and values can be computed once and cached for the whole generation. During training teacher forcing lets the decoder process the full target in parallel with a causal mask just like a decoder-only model.

### 4.3 Data flow

Source tokens flow into the encoder and come out as a matrix of shape (source length by hidden size). Target tokens flow into the decoder. At every decoder layer cross-attention mixes in information from that encoder matrix. The decoder output at the last position gives logits for the next target token.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The encoder covered in an earlier module reads and understands the input and the decoder also covered in an earlier module generates output using cross attention. Together they form the full encoder-decoder model.

![The encoder reading and understanding the input the decoder generating output using cross attention and together forming the full encoder-decoder model](../images/encoder-decoder-models/1785772947383-880575284.png)

*This complete pipeline is exactly what powers tasks like translation and summarization where a clear input needs to be transformed into a clear output.*

### 5.2 Component interaction

- Encoder-decoder models combine encoder-only and decoder-only models both covered in the previous two lessons into one complete architecture.
- T5 and BART covered in later lessons are well-known encoder-decoder model families.
- This closes out the three main architecture families covered in this module: encoder-only decoder-only and encoder-decoder.

### 5.3 Scalability considerations

The encoder pass is done once per input so long inputs with short outputs suit this design well. Summarising a 500 token article into 40 tokens is a typical case. The decoder carries extra cross-attention layers so each decoding step costs a little more than in a decoder-only model of the same width. Most very large general purpose models today are decoder-only because one stream of text is simpler to scale and to use for chat.

### 5.4 Where it fits in production

Encoder-decoder models power machine translation speech to text and task-specific summarisation systems. Small fine-tuned models such as T5-small or MarianMT can run on a CPU for a single well-defined job.

---

## 6. Examples

### 6.1 Beginner example

Before using a pretrained model look at the shapes inside a tiny encoder-decoder model. The model below is a T5 built from a small config with random weights so it needs no download. It shows that the encoder output has one vector per source token and that cross-attention connects every target position to every source position.

```python
import torch
from transformers import T5Config, T5ForConditionalGeneration

torch.manual_seed(0)
config = T5Config(vocab_size=100, d_model=64, d_kv=16, d_ff=128,
                  num_layers=2, num_decoder_layers=2, num_heads=4,
                  decoder_start_token_id=0, pad_token_id=0, eos_token_id=1,
                  attn_implementation="eager")
model = T5ForConditionalGeneration(config)
model.eval()

source_ids = torch.tensor([[12, 45, 7, 88, 23, 9, 1]])
target_ids = torch.tensor([[0, 31, 64, 5]])

with torch.no_grad():
    out = model(input_ids=source_ids, decoder_input_ids=target_ids, output_attentions=True)

print("Encoder output:", tuple(out.encoder_last_hidden_state.shape))
print("Decoder logits:", tuple(out.logits.shape))
print("Cross-attention:", tuple(out.cross_attentions[0].shape))
print("Decoder self-attention:", tuple(out.decoder_attentions[0].shape))
print("Parameters:", sum(p.numel() for p in model.parameters()))
```

```text
Encoder output: (1, 7, 64)
Decoder logits: (1, 4, 100)
Cross-attention: (1, 4, 4, 7)
Decoder self-attention: (1, 4, 4, 4)
Parameters: 171264
```

The cross-attention shape is (batch size, heads, target length, source length). Each of the 4 target positions has attention weights over all 7 source tokens. The decoder self-attention shape is (batch size, heads, target length, target length) and it is causally masked. The attn_implementation setting asks for the plain attention code so the weights can be returned.

### 6.2 Intermediate example

To fine-tune for a custom task such as turning informal Hinglish support messages into formal English replies you need pairs of source and target text. Tokenise the source as input_ids and the target as labels. The model shifts the labels right internally to create decoder inputs which is teacher forcing. The loss is cross-entropy on the target tokens. The Seq2SeqTrainer in Transformers handles this loop.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Machine translation and speech recognition services use encoder-decoder models. Meta's NLLB-200 translates between 200 languages and OpenAI's Whisper transcribes speech. Both are encoder-decoder transformers with public papers and weights.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of summarisation with a pretrained T5-small checkpoint. T5 expects a task prefix such as summarize: at the start of the input. The output depends on the checkpoint and generation settings so run it to see the summary.

```python
from transformers import AutoTokenizer, AutoModelForSeq2SeqLM

tokenizer = AutoTokenizer.from_pretrained("google-t5/t5-small")
model = AutoModelForSeq2SeqLM.from_pretrained("google-t5/t5-small")

text = ("summarize: The transformer architecture changed natural language processing. "
        "It drops recurrence and relies on attention so every token can look at every other token. "
        "This made training on large datasets fast because the whole sequence is processed in parallel.")
inputs = tokenizer(text, return_tensors="pt", truncation=True, max_length=512)
outputs = model.generate(**inputs, max_new_tokens=40, num_beams=4)

print(tokenizer.decode(outputs[0], skip_special_tokens=True))
```

### 7.2 Code explanation

- AutoModelForSeq2SeqLM loads a full encoder-decoder model with a language modelling head on the decoder.
- The tokenizer encodes the source once and truncation keeps it within the 512 token limit T5 was trained with.
- generate runs the encoder once and then runs the decoder step by step using cross-attention over the encoder output.
- num_beams=4 uses beam search which keeps the four best partial outputs at each step and usually gives better summaries than greedy decoding.
- The old model id t5-small still works but google-t5/t5-small is the current name on the Hugging Face Hub.

### 7.3 Best coding practices

- Start from a pretrained encoder-decoder checkpoint and fine-tune on paired data rather than training from scratch.
- Set separate maximum lengths for the source and the target.
- Use beam search for translation and summarisation where accuracy matters more than variety.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides T5 BART MarianMT mBART NLLB and Whisper checkpoints.
- OpenNMT and Fairseq are toolkits built for sequence to sequence translation research.

### 8.2 Frameworks

PyTorch is the main framework for these models. CTranslate2 is a fast inference engine for encoder-decoder models and is used by faster-whisper to run Whisper efficiently on CPUs and GPUs.

### 8.3 Tools

Evaluate translation with BLEU or chrF and summarisation with ROUGE. These metrics compare model output with reference text and are available in libraries such as sacrebleu and evaluate.

### 8.4 When to use each

Use an encoder-decoder model when the input and output are clearly separate and the task is fixed such as translating or transcribing. Use a decoder-only model for chat and open-ended tasks. Use an encoder-only model when the output is only a label or a score.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The source gets a full bidirectional reading before any output is produced.
- Cross-attention lets each output token look directly at any part of the source.
- Small fine-tuned models give strong results on translation and summarisation.

### 9.2 Drawbacks

- Two stacks and cross-attention make the design more complex than a single decoder stack.
- Less natural for multi-turn chat where input and output keep alternating in one conversation.
- Most of the largest general purpose models are decoder-only so fewer new large encoder-decoder checkpoints are released.

### 9.3 Trade-offs

Encoder-decoder models trade simplicity for a clean split between reading and writing. That split pays off on fixed sequence to sequence tasks and matters less for open-ended generation.

### 9.4 Common mistakes

- Using an encoder-decoder model for open-ended chat where a decoder-only model is simpler.
- Forgetting the task prefix that T5 checkpoints expect.
- Letting the source exceed the model's maximum length so the end of the document is silently cut.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to fine-tune pretrained checkpoints such as T5 BART or MarianMT on paired data for one task. T5 and BART get their own lessons later in this module.

### 10.2 Optimization techniques

Fine-tune on task-specific paired data rather than training from scratch. For inference export to an optimised engine such as CTranslate2 or ONNX and use quantisation where accuracy allows.

### 10.3 Performance recommendations

Choose between decoder-only and encoder-decoder based on whether the task has a genuinely separate input and output. Tune beam size because larger beams cost more time for small gains.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced the transformer encoder-decoder in 2017 for translation and later released T5 in 2019. Google Translate moved to neural encoder-decoder models in 2016 with GNMT.

### 11.2 OpenAI

OpenAI released Whisper in 2022. It is an encoder-decoder transformer where the encoder reads audio spectrograms and the decoder writes text.

### 11.3 Meta

Facebook AI released BART in 2019 and Meta released NLLB-200 in 2022 which is an encoder-decoder translation model covering 200 languages.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicTrans2 in 2023. It is an encoder-decoder translation model covering all 22 scheduled Indian languages.

### 11.5 Amazon

Amazon Translate is a neural machine translation service. AWS documentation describes it as using an encoder and a decoder with attention.

### 11.6 Microsoft

Microsoft Translator uses neural machine translation built with the Marian NMT toolkit which Microsoft developed with university partners. The MarianMT checkpoints on Hugging Face from the University of Helsinki are trained with the same toolkit.

### 11.7 Production architecture

A typical production setup serves a fine-tuned encoder-decoder model through an optimised engine with batching. Long documents are split into chunks and each chunk is processed separately.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune T5-small to rewrite short informal support messages into polite formal replies.

### 12.2 Step-by-step implementation

1. Collect a few hundred pairs of informal input and formal output.
2. Add a task prefix such as formalize: to every source.
3. Tokenise sources as input_ids and targets as labels with sensible maximum lengths.
4. Fine-tune with Seq2SeqTrainer for a few epochs.
5. Evaluate with ROUGE and by reading samples.

### 12.3 Production-ready approach

A production-ready version saves the model and tokenizer together serves them behind an API with batching and logs inputs and outputs for review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are missing task prefixes mismatched tokenizer and model names and padding tokens in labels that are not set to -100 so the loss counts padding.

### 13.2 Debugging techniques

If outputs are empty or repetitive check max_new_tokens the beam settings and whether the labels were built correctly. Decode a few training labels to confirm they match the intended targets.

### 13.3 Monitoring

Monitor BLEU or ROUGE on a fixed test set after every model update and track input lengths so truncation problems show up.

### 13.4 Logging

Log source text output text model version and generation settings for every request.

### 13.5 Security

Translation and summarisation models can drop or invent facts. For legal or medical text keep a human review step. Treat input documents as untrusted data.

### 13.6 Cost optimization

The encoder cost is paid once per input. Keep outputs short use small beams and batch requests to reduce cost.

---

## 14. Summary

### 14.1 Key takeaways

- Encoder-decoder models combine a bidirectional encoder and a causal decoder linked by cross-attention.
- They suit tasks with a clearly separate input and output such as translation summarisation and speech recognition.
- T5 and BART get their own lessons later in this module.

### 14.2 Important points to remember

- The encoder runs once and its output is reused at every decoding step.
- Cross-attention queries come from the decoder and keys and values come from the encoder.
- The next lesson covers BERT the best-known encoder-only model.

### 14.3 Quick revision

Encoder-decoder models combine both transformer halves. The encoder reads the source once and the decoder writes the target while attending to the encoder output through cross-attention. They suit translation summarisation and speech recognition. The next lesson covers BERT the best-known encoder-only model.

