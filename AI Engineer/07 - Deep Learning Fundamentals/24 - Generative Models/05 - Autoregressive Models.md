# Autoregressive Models

*AI Engineer › Deep Learning Fundamentals › Generative Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/autoregressive-models

The previous lesson covered diffusion models that generate data by reversing noise. This lesson covers autoregressive models. They generate data one piece at a time and each new piece depends on everything generated so far.

![Elements generated one at a time each conditioned on everything generated before it](../images/autoregressive-models/1785844064398-797888077.png)

*This is exactly what an autoregressive model does: it builds up its output step by step each new piece conditioned on everything so far.*

---

## 1. Introduction

### 1.1 What is it?

An autoregressive model generates data one piece at a time using everything generated so far to predict the next piece.

The name comes from statistics. An autoregressive time series model predicts today's value by regressing on its own past values. Deep autoregressive models apply the same idea to tokens pixels or audio samples.

Formally the model splits the probability of a whole sequence into a product of next piece probabilities: p(x1, x2, ..., xT) = p(x1) × p(x2 | x1) × p(x3 | x1, x2) × ... × p(xT | x1, ..., xT-1). This is just the chain rule of probability so nothing is approximated. The model only has to learn one task well: given the pieces so far give a probability for every possible next piece.

### 1.2 Why does it exist?

Autoregressive models exist because generating data step by step each step informed by all previous steps works especially well for data with a natural sequential order like text.

### 1.3 Why should you learn it?

Autoregressive generation is the foundation behind most modern large language models making it one of the most important generative concepts to understand.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Telling a story out loud a person builds each new sentence based on everything said before rather than planning the whole story at once. An autoregressive model generates data the same way building each new piece based on everything generated so far.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a model that writes coherent flowing text one word at a time keeping consistent with everything written before it. Autoregressive generation solves this directly since each new word depends on the full text generated so far.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without autoregressive generation a model would struggle to keep sequential data like text consistent and coherent from start to finish.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Autoregressive model | A model that generates data one piece at a time using previous pieces as input |
| Next-token prediction | Predicting the next piece of data based on everything generated so far |
| Sequential generation | Producing output step by step in order rather than all at once |

### 3.2 Fundamental principles

Generation starts with the. It becomes the cat then the cat sat then the cat sat on. This continues one word at a time each new word building on everything before it.

![Text generation building word by word from the to the cat to the cat sat to the cat sat on continuing one word at a time](../images/autoregressive-models/1785774884563-881222108.png)

*This word by word building process is exactly how autoregressive text generation works. It is the same process the large language models in the next module use.*

### 3.3 Important components

- A model that predicts the next piece of data given everything generated so far.
- A generation loop feeding each new output back in as part of the input for the next step.
- A decoding rule such as greedy choice or sampling that turns the predicted probabilities into one concrete next piece.
- A stopping condition deciding when generation should end.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with some initial input that can be empty or a given prompt.
> - Predict the next piece of data based on this input.
> - Add this newly generated piece to the input.
> - Repeat the prediction step using this updated input continuing until a stopping condition is reached.

### 4.2 Internal processing

Internally the model generates one piece. That piece becomes part of the input. The model generates the next piece using this updated input and the cycle continues.

Training works differently from generation. During training the full sentence is already known so the model is fed the true earlier tokens (teacher forcing from the Sequence Models module) and a causal mask (from the Transformers module) hides future tokens. Every position is predicted in one parallel pass and the loss is the average cross entropy of the true next token. Only at generation time does the model have to feed its own outputs back in one step at a time.

![The model generating one piece that piece becoming part of the input and the model generating the next piece](../images/autoregressive-models/1785774885857-11570452.png)

*This feedback loop feeding each output back in as new input is the defining characteristic of autoregressive generation.*

### 4.3 Data flow

Data flows in a loop: the current sequence goes into the model a new piece comes out and that piece gets appended to the sequence before the next prediction step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Three families of networks have been used as the next piece predictor. Recurrent networks carry a hidden state that summarises the history. Causal convolutional networks such as PixelCNN for images and WaveNet for audio use masked or dilated convolutions so each output only sees earlier positions. Decoder only transformers use self attention with a causal mask so token t can attend only to tokens 1 to t. Today the decoder only transformer is the standard choice because it trains fast on GPUs and handles long histories well. This module covered learning to create new data from autoencoders through autoregressive models and the next module covers large language models built on this design.

![This module covering learning to create new data and the next module covering large language models built on autoregressive generation](../images/autoregressive-models/1785774887237-111273169.png)

*Large language models covered in the next module are essentially a large-scale highly refined application of the autoregressive generation covered in this lesson.*

### 5.2 Component interaction

- Autoregressive models are the generative approach behind the decoder architectures covered in an earlier module.
- They contrast with GANs which produce a whole sample in one forward pass and with diffusion models which refine every pixel together over many denoising steps. An autoregressive model instead adds exactly one new piece per step.
- Large language models covered in the next module apply autoregressive generation at massive scale.

### 5.3 Scalability considerations

Training is fast because the whole target sequence is already known. With teacher forcing and a causal mask the model predicts every position in parallel in one forward pass. Generation is the slow part since the model cannot produce token 50 before token 49 exists. Each new token needs one more forward pass so a 500 token answer needs 500 sequential steps. Production systems reduce this cost with a key value (KV) cache that stores the attention keys and values of earlier tokens so each step only processes the newest token.

### 5.4 Where it fits in production

Nearly every production text generation system including modern chat assistants relies on autoregressive generation at its core.

---

## 6. Examples

### 6.1 Beginner example

Generating a short sentence one word at a time each word chosen based on all the words generated before it.

The loop below does this by hand with the small GPT-2 model. At each step it runs the model on the sequence so far and takes the most likely next token (greedy decoding). It appends that token and repeats.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

ids = tokenizer("The weather today is", return_tensors="pt").input_ids
with torch.no_grad():
    for _ in range(8):
        logits = model(ids).logits
        next_id = logits[0, -1].argmax()
        ids = torch.cat([ids, next_id.view(1, 1)], dim=1)
        print(repr(tokenizer.decode(next_id)))

print(tokenizer.decode(ids[0]))

```

Output:

```text
' very'
' good'
','
' and'
' we'
"'re"
' going'
' to'
The weather today is very good, and we're going to

```

### 6.2 Intermediate example

Building a simple autoregressive model that generates plausible next characters given a short piece of starting text.

A tiny character level model shows the whole idea. It counts which character follows which in a small text and then generates new text one character at a time by sampling from those counts. This is an autoregressive model that only looks at the previous character.

```python
import numpy as np

text = "the cat sat on the mat. the cat ate the rat. "
chars = sorted(set(text))
idx = {c: i for i, c in enumerate(chars)}

counts = np.zeros((len(chars), len(chars)))
for a, b in zip(text, text[1:]):
    counts[idx[a], idx[b]] += 1
probs = counts / counts.sum(axis=1, keepdims=True)

rng = np.random.default_rng(7)
out = "th"
for _ in range(30):
    p = probs[idx[out[-1]]]
    out += chars[rng.choice(len(chars), p=p)]
print(out)

```

Output:

```text
the t mathe mat. rathe cat rathe

```

The text looks word like but makes little sense because this model only remembers one character. GPT-2 in the first example conditions on every earlier token and modern models condition on thousands of tokens. That longer memory is the main difference between this toy and a real language model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Modern chat assistants generate their responses autoregressively. They produce one token at a time and each token is conditioned on the whole conversation plus everything the assistant has written so far. This is also why replies stream onto the screen piece by piece.

---

## 7. Code Implementation

### 7.1 Complete implementation

The manual loop above shows the mechanics. In practice the Hugging Face generate method runs the same loop for you and adds a KV cache stopping rules and sampling options. With greedy decoding it continues the prompt exactly as the manual loop did.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("The weather today is", return_tensors="pt")
output_ids = model.generate(
    **inputs,
    max_new_tokens=10,
    do_sample=False,
    pad_token_id=tokenizer.eos_token_id,
)

print(tokenizer.decode(output_ids[0]))

```

Output:

```text
The weather today is very good, and we're going to be able

```

### 7.2 Code explanation

- generate repeatedly predicts the next token and appends it to the sequence. This is exactly the autoregressive loop described in this lesson.
- Passing **inputs sends both input_ids and attention_mask so the model knows which positions are real tokens.
- max_new_tokens controls how many new tokens the model generates before stopping.
- do_sample=False picks the single most likely token at each step (greedy decoding) so the output is the same on every run.
- GPT-2 has no padding token so pad_token_id is set to the end of text token to avoid a warning.

### 7.3 Best coding practices

- Set a reasonable stopping condition or maximum length to avoid runaway generation.
- Consider generation speed requirements since autoregressive generation happens one step at a time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers providing built-in autoregressive generation through its generate function.
- PyTorch and TensorFlow supporting custom autoregressive model implementations.

### 8.2 Frameworks

Most modern language model frameworks build their text generation directly around the autoregressive loop described in this lesson.

### 8.3 Tools

Serving engines such as vLLM SGLang and llama.cpp exist mainly to make this step by step loop fast. They use KV caching batching of many requests together and speculative decoding where a small draft model proposes several tokens and the large model checks them in one pass.

### 8.4 When to use each

Use autoregressive generation for data with a natural order such as text code and audio. It is not limited to text: PixelCNN generates images pixel by pixel and WaveNet generates audio sample by sample. For high resolution images diffusion models covered earlier in this module are usually the stronger choice.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Naturally fits data with a sequential structure like text or audio.
- Produces coherent output since each new piece is grounded in everything generated before it.

### 9.2 Drawbacks

- Generation can be slow since each piece depends on waiting for all previous pieces.
- Errors early in generation can compound affecting everything generated afterward.

### 9.3 Trade-offs

Autoregressive generation produces highly coherent sequential output but its step-by-step nature makes it slower than approaches that generate all at once.

### 9.4 Common mistakes

- Not setting a reasonable stopping condition leading to excessively long or runaway generation.
- Ignoring generation speed requirements when deploying an autoregressive model in a latency-sensitive application.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses autoregressive generation as the default approach for nearly all modern text generation systems.

### 10.2 Optimization techniques

Use a KV cache so earlier tokens are not recomputed at every step. Serving engines add request batching and speculative decoding on top of it.

### 10.3 Performance recommendations

Set appropriate maximum generation lengths and stopping conditions based on the specific needs of the target application.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini models generate text autoregressively. Google DeepMind's WaveNet published in 2016 is a well known autoregressive model for audio that predicts one waveform sample at a time and it was later used to produce Google Assistant voices.

### 11.2 OpenAI

OpenAI's GPT models are decoder only transformers trained to predict the next token. ChatGPT streams its answers because they are produced one token at a time.

### 11.3 Meta

Meta's Llama models are openly released decoder only transformers. You can download them and run the same autoregressive generate loop shown in this lesson.

### 11.4 Anthropic

Anthropic's Claude models also generate their replies token by token. Their API offers a streaming mode that sends each piece of text as soon as it is generated.

### 11.5 Amazon

Amazon Bedrock hosts many autoregressive language models including Amazon's own Nova models and serves their output token by token through its streaming APIs.

### 11.6 Microsoft

Microsoft's Phi family of small language models are decoder only transformers that generate text autoregressively and are small enough to run on a laptop.

### 11.7 Production architecture

A typical production text generation system runs the autoregressive loop repeatedly generating one token at a time until a complete response is produced.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple text generator using a pretrained autoregressive model generating a short continuation from a given prompt.

### 12.2 Step-by-step implementation

1. Load a pretrained autoregressive language model and its tokenizer.
2. Provide a short starting prompt as input.
3. Generate a continuation using the model's built-in autoregressive generation loop.
4. Experiment with different maximum generation lengths and observe the results.

### 12.3 Production-ready approach

A production-ready approach uses generation acceleration techniques and carefully tuned stopping conditions to keep autoregressive generation fast and reliable.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not setting a maximum generation length which lets generation run far longer than intended. Another is greedy decoding on long outputs which often gets stuck repeating the same phrase. Sampling or a repetition penalty usually fixes that.

### 13.2 Debugging techniques

If generated text seems to degrade over long outputs check whether early errors are compounding through the autoregressive process.

### 13.3 Monitoring

Monitor generation latency closely in production since the step-by-step nature of autoregressive generation directly affects response time.

### 13.4 Logging

Log generation length and stopping reason for each request helping diagnose unexpected behavior in production.

### 13.5 Security

Set firm maximum generation limits to prevent excessively long or resource-draining autoregressive generation requests.

### 13.6 Cost optimization

Generation acceleration techniques like caching previous computations directly reduce the compute cost of each autoregressive generation request.

---

## 14. Summary

### 14.1 Key takeaways

- An autoregressive model generates data one piece at a time each piece depending on everything generated so far.
- It fits naturally with sequential data like text.
- It underlies most modern large language model text generation.

### 14.2 Important points to remember

- This wraps up the generative models module covering autoencoders through autoregressive models.
- Autoregressive generation is slower than parallel approaches but produces highly coherent sequential output.
- The next module covers large language models built on autoregressive generation.

### 14.3 Quick revision

An autoregressive model generates data one piece at a time using everything produced so far to predict what comes next making it especially well suited to sequential data like text. This wraps up the generative models module. The next module covers large language models that build directly on this autoregressive generation process at massive scale.

