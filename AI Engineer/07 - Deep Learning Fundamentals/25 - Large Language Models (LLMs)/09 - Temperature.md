# Temperature

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/temperature

Earlier lessons covered inference where the model gives a score to every token in its vocabulary and then picks one token either greedily or by sampling. This lesson covers temperature a single number that controls how random that pick actually feels.

![A low temperature giving more deterministic output compared with a high temperature giving more random output](../images/temperature/1785844127447-993138829.png)

*This is exactly what temperature controls: how random or deterministic the model's token choices are during generation.*

---

## 1. Introduction

### 1.1 What is it?

Temperature is a number written as T that rescales a model's raw token scores before they are turned into probabilities. The raw scores are called logits. The model divides every logit by T and then applies softmax so the probability of token i becomes exp(z_i / T) divided by the sum of exp(z_j / T) over all tokens. A T below 1 makes the distribution sharper and a T above 1 makes it flatter.

### 1.2 Why does it exist?

Temperature exists because different tasks need different amounts of randomness. Extracting a date from an invoice needs the same answer every time. Writing ten taglines for a product needs ten different answers. One knob that sharpens or flattens the same probability distribution lets a single model serve both jobs without retraining.

### 1.3 Why should you learn it?

Temperature is the first generation setting you will touch in almost every LLM API and library. Knowing exactly what it does to the probabilities helps you pick a sensible value instead of guessing and helps you debug outputs that feel repetitive or that drift into nonsense.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Turning down a music equalizer's bass makes quiet and loud sounds more similar while turning it up sharpens the difference. Temperature works similarly on a model's token scores sharpening or flattening the differences between likely and unlikely tokens.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs factual focused answers for one application but creative varied text for another. Adjusting temperature lets them use the same underlying model for both simply by tuning how much randomness sampling introduces.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without temperature teams would have far less control over how focused or varied a model's output feels limiting how well one model can serve many different kinds of tasks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Logits | The raw unnormalised scores the model outputs for every token in the vocabulary |
| Softmax | The function that turns logits into probabilities that are positive and add up to 1 |
| Temperature (T) | The number every logit is divided by before softmax |
| Low temperature | T below 1 which sharpens score differences and favours the top tokens strongly |
| High temperature | T above 1 which flattens score differences and gives weaker tokens more chance |
| Greedy decoding | Always picking the single highest scoring token which is what T close to 0 approaches |

### 3.2 Fundamental principles

Dividing logits by T changes the gaps between them. With T = 0.5 every gap doubles so the top token pulls further ahead. With T = 2 every gap halves so the tokens move closer together. With T = 1 nothing changes and you sample from the model's own distribution. The order of the tokens never changes. Only how much the top token dominates changes.

![Low temperature sharpening differences and favoring top tokens and high temperature flattening differences for more variety with temperature adjusting the scores](../images/temperature/1785775587467-484795012.png)

*This adjustment sharpening or flattening scores is exactly what temperature does before the sampling step from the previous lesson takes place.*

### 3.3 Important components

- The original token probability scores produced during inference covered in an earlier lesson.
- The temperature value itself a single number controlling the adjustment strength.
- The adjusted scores that then feed into the sampling process from the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the original token probability scores using the model.
> - Apply the temperature setting to adjust these scores sharpening or flattening their differences.
> - Pass these adjusted scores into the sampling process from the previous lesson.
> - Select a token based on these newly adjusted probabilities.

### 4.2 Internal processing

As T moves towards 0 almost all the probability goes to the top token so sampling behaves like greedy decoding. At T = 1 the model's original distribution is used. As T grows very large every token gets nearly the same probability and the output becomes close to random and incoherent. In Hugging Face Transformers T must be strictly positive so for pure greedy output you set do_sample=False instead of temperature=0. Hosted APIs usually accept 0 and treat it as near greedy but even then outputs are not guaranteed to be identical on every call because of floating point and batching effects on the server.

![Temperature near zero acting almost like greedy selection moderate temperature offering balanced variety and quality and very high temperature becoming mostly random and less coherent](../images/temperature/1785775588789-860911269.png)

*This scale from near-greedy to nearly random is exactly the range of behavior a single temperature setting controls.*

### 4.3 Data flow

Logits come out of the model. Each one is divided by T. Softmax turns the scaled logits into probabilities. Filters such as top-k and top-p may then remove weak tokens and finally one token is sampled. In Hugging Face Transformers the temperature step runs before top-k and top-p so the temperature you choose also changes which tokens survive those filters.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered adjusting how random token selection feels overall. The next lesson covers top-k sampling limiting choices to the best few tokens.

![This lesson covering adjusting how random token selection feels overall and the next lesson covering top-k sampling limiting choices to the best few tokens](../images/temperature/1785775590141-916700756.png)

*Top-k sampling covered next offers a different complementary way to control the same underlying randomness that temperature adjusts here.*

### 5.2 Component interaction

- Temperature reshapes the probabilities that the sampling step uses to make its pick.
- Top-k sampling in the next lesson and top-p sampling after it remove weak tokens from the same distribution.
- In practice temperature is usually set together with top-k or top-p rather than on its own.
- With do_sample=False in Hugging Face the temperature value is ignored because greedy decoding never samples.

### 5.3 Scalability considerations

Applying temperature adds negligible extra computation since it is a simple mathematical adjustment to scores the model has already computed.

### 5.4 Where it fits in production

Almost every hosted LLM API and serving engine exposes temperature per request. Teams usually store a default per feature such as 0 to 0.3 for extraction classification and code generation and 0.7 to 1.0 for chat and brainstorming then tune it with evaluation data.

---

## 6. Examples

### 6.1 Beginner example

Take four candidate next tokens for the sentence The cat sat on the and give them logits 4.0 3.0 2.0 and 0.5. The code below applies softmax at three temperatures so you can see the distribution sharpen and flatten.

```python
import numpy as np

tokens = ["mat", "sofa", "floor", "moon"]
logits = np.array([4.0, 3.0, 2.0, 0.5])

def softmax_with_temperature(logits, temperature):
    scaled = logits / temperature
    scaled = scaled - scaled.max()
    exp = np.exp(scaled)
    return exp / exp.sum()

for t in [0.5, 1.0, 2.0]:
    probs = softmax_with_temperature(logits, t)
    print(f"T={t}:", dict(zip(tokens, probs.round(3).tolist())))
```

```text
T=0.5: {'mat': 0.866, 'sofa': 0.117, 'floor': 0.016, 'moon': 0.001}
T=1.0: {'mat': 0.652, 'sofa': 0.24, 'floor': 0.088, 'moon': 0.02}
T=2.0: {'mat': 0.466, 'sofa': 0.282, 'floor': 0.171, 'moon': 0.081}
```

At T = 0.5 the word mat gets almost 87 percent of the probability. At T = 2 the odd word moon rises from 2 percent to about 8 percent. Subtracting the maximum before calling exp does not change the result. It only stops very large logits from overflowing.

### 6.2 Intermediate example

Probabilities are easier to feel when you actually sample. This example draws 10000 tokens at each temperature with a fixed seed and counts how often each word appears.

```python
import numpy as np

tokens = np.array(["mat", "sofa", "floor", "moon"])
logits = np.array([4.0, 3.0, 2.0, 0.5])

def sample_counts(temperature, n=10000, seed=0):
    rng = np.random.default_rng(seed)
    probs = np.exp(logits / temperature - (logits / temperature).max())
    probs = probs / probs.sum()
    picks = rng.choice(tokens, size=n, p=probs)
    names, counts = np.unique(picks, return_counts=True)
    return dict(zip(names.tolist(), counts.tolist()))

for t in [0.2, 1.0, 2.0]:
    print(f"T={t}:", sample_counts(t))
```

```text
T=0.2: {'floor': 1, 'mat': 9922, 'sofa': 77}
T=1.0: {'floor': 857, 'mat': 6485, 'moon': 195, 'sofa': 2463}
T=2.0: {'floor': 1741, 'mat': 4663, 'moon': 787, 'sofa': 2809}
```

At T = 0.2 the output is mat more than 99 percent of the time which is almost greedy. At T = 2 the unlikely word moon appears 787 times. In a long generation every such unlikely pick changes the context for the following tokens which is why very high temperatures drift into nonsense.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support chatbot that answers refund policy questions might run at temperature 0.2 so the same question gets the same wording every time. The same company's marketing tool might run at 0.9 so that five requests for an ad headline give five genuinely different options. Both use the same model and only the request parameter changes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that generates text with GPT-2 at two temperatures and compares both with greedy decoding. It uses the small public gpt2 checkpoint so it runs on a laptop CPU.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("The best way to learn is", return_tensors="pt")

for temperature in [0.3, 1.2]:
    torch.manual_seed(42)
    output_ids = model.generate(
        **inputs,
        max_new_tokens=15,
        do_sample=True,
        temperature=temperature,
        top_k=0,
        pad_token_id=tokenizer.eos_token_id,
    )
    print(f"temperature={temperature}:", tokenizer.decode(output_ids[0], skip_special_tokens=True))

greedy_ids = model.generate(**inputs, max_new_tokens=15, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print("greedy:", tokenizer.decode(greedy_ids[0], skip_special_tokens=True))
```

One run printed the following. Your sampled lines will differ with library version and hardware but the greedy line stays the same for a given setup.

```text
temperature=0.3: The best way to learn is to go to a bar and have a drink. I've been there a
temperature=1.2: The best way to learn is to listen," Walsh guessed.

Moreover, Zurich, Vice Collective and
greedy: The best way to learn is to go to the library and read the book.

The best way
```

### 7.2 Code explanation

- Passing **inputs sends both input_ids and attention_mask to generate which avoids a warning about a missing mask.
- do_sample=True is required. Without it generate uses greedy decoding and the temperature value is ignored.
- top_k=0 switches off the top-k filter that Transformers applies by default with k = 50 so only temperature affects the result here.
- torch.manual_seed(42) makes each sampled run repeatable on the same machine.
- pad_token_id=tokenizer.eos_token_id is needed because GPT-2 has no padding token of its own.
- At 0.3 the text stays close to the greedy line. At 1.2 it quickly wanders into unrelated words.

### 7.3 Best coding practices

- Use a low temperature such as 0 to 0.3 for extraction classification SQL and code where consistency matters.
- Use 0.7 to 1.0 for chat and creative writing and go above 1 only with top-p or top-k as a safety filter.
- Fix the random seed during experiments so that differences come from temperature and not from luck.
- For truly deterministic local output use do_sample=False rather than a tiny temperature.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers exposes temperature in model.generate and in GenerationConfig.
- vLLM takes temperature in SamplingParams and treats temperature=0 as greedy decoding.
- llama.cpp and Ollama expose the same setting as temp or temperature for local models.
- The OpenAI Anthropic and Gemini SDKs accept temperature as a request parameter.

### 8.2 Frameworks

Serving engines such as vLLM Text Generation Inference and llama.cpp all implement temperature as the same divide the logits step. Application frameworks such as LangChain simply pass the value through to the model provider so the meaning does not change.

### 8.3 Tools

Provider playgrounds such as the OpenAI Playground and Google AI Studio let you move a temperature slider and rerun the same prompt. That is the quickest way to build intuition before you write any evaluation code.

### 8.4 When to use each

Use temperature 0 or greedy decoding when there is one right answer. Use a moderate value around 0.7 for natural conversation. Use higher values with top-p for brainstorming. Remember that the allowed range differs by provider. OpenAI and Gemini accept values from 0 to 2 while Anthropic accepts 0 to 1.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides fine simple control over how random or focused generated text feels.
- Lets a single model serve both factual and creative use cases effectively.

### 9.2 Drawbacks

- Setting temperature too high produces incoherent text and can break structured output such as JSON.
- Temperature 0 does not guarantee identical answers from hosted APIs.
- The best value depends on the model and the task so it has to be tested rather than copied.

### 9.3 Trade-offs

Lower temperature increases consistency but reduces variety while higher temperature increases variety but risks reduced coherence.

### 9.4 Common mistakes

- Setting temperature in Hugging Face without do_sample=True and wondering why nothing changes.
- Passing temperature=0 to a Transformers sampler which raises an error because T must be positive.
- Using a high temperature for tasks that need reliable structured output.
- Copying one temperature value across providers even though their allowed ranges differ.

---

## 10. Best Practices

### 10.1 Industry standards

Provider documentation commonly suggests lower values for analytical or multiple choice tasks and higher values for creative tasks. OpenAI's API defaults to 1 and Anthropic's Messages API also defaults to 1 so if you do not set it you get the model's own distribution.

### 10.2 Optimization techniques

Pick 20 to 50 representative prompts. Generate at three or four temperatures such as 0 0.3 0.7 and 1.0. Score the outputs with your evaluation metric or a human review and keep the lowest temperature that still gives enough variety.

### 10.3 Performance recommendations

Combine a moderate temperature with top-p or top-k from the next two lessons. The filter cuts off the long tail of bad tokens so you can raise temperature for variety without letting very unlikely tokens through.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API takes temperature inside generationConfig and accepts values from 0.0 to 2.0 for current Gemini models.

### 11.2 OpenAI

The OpenAI API accepts temperature from 0 to 2 with a default of 1. Some reasoning models do not accept a custom temperature at all so check the model's documentation before setting it.

### 11.3 Meta

Meta's Llama 3 instruct checkpoints ship a generation_config.json with sampling turned on and a default temperature of 0.6 together with top_p of 0.9.

### 11.4 Anthropic

Anthropic's Messages API accepts temperature from 0.0 to 1.0 with a default of 1.0 and its documentation suggests values closer to 0 for analytical tasks and closer to 1 for creative ones.

### 11.5 Amazon

Amazon Bedrock lets you set temperature for each request through the inference configuration of its Converse API and the same field works across the hosted model families.

### 11.6 Microsoft

Azure OpenAI Service exposes the same temperature parameter as the OpenAI API for the models it hosts.

### 11.7 Production architecture

A typical production system stores temperature in a per feature configuration file next to the prompt. The value is version controlled and changed only after an evaluation run shows the new setting is better.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that generates text at several different temperature settings and compares the results side by side.

### 12.2 Step-by-step implementation

1. Choose a fixed prompt to test across different settings.
2. Generate text using a low moderate and high temperature value.
3. Compare coherence and variety across the three outputs.
4. Determine which temperature setting best fits a specific target use case.

### 12.3 Production-ready approach

A production-ready approach sets temperature deliberately based on testing for each specific application rather than relying on a single default value everywhere.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a temperature value that never reaches the model. For example generate is called without do_sample=True or a wrapper library overrides the value with its own default. Another is asking for JSON at a high temperature and getting broken brackets.

### 13.2 Debugging techniques

When output feels too random or too repetitive log the exact parameters sent to the model first. Then rerun the same prompt at temperature 0 and at your production value. If the problem disappears at 0 the temperature is the cause. If it stays the prompt or the model is the cause.

### 13.3 Monitoring

Monitor output quality and coherence in production adjusting temperature if user feedback suggests output feels too erratic or too repetitive.

### 13.4 Logging

Log the temperature setting used for each generation request aiding future debugging and tuning.

### 13.5 Security

Higher temperatures make rare tokens more likely which includes rare unsafe or off brand completions. Keep moderation and output validation in place and do not rely on a low temperature alone as a safety control.

### 13.6 Cost optimization

Temperature adjustment adds negligible compute cost making it a very cheap lever for tuning output behavior.

---

## 14. Summary

### 14.1 Key takeaways

- Temperature divides the logits by T before softmax so p_i is proportional to exp(z_i / T).
- T below 1 sharpens the distribution and T above 1 flattens it while T = 1 leaves it unchanged.
- T close to 0 behaves like greedy decoding and very high T behaves like random choice.
- The right value depends on the task and must be tested.

### 14.2 Important points to remember

- In Hugging Face temperature only works with do_sample=True and must be greater than 0.
- Allowed ranges differ by provider such as 0 to 2 for OpenAI and 0 to 1 for Anthropic.
- Temperature 0 on a hosted API is near deterministic but not guaranteed identical.
- The next lesson covers top-k sampling which limits choices to the best few tokens.

### 14.3 Quick revision

Temperature rescales logits as z / T before softmax. Low values make the top token dominate and high values spread probability to weaker tokens. Use low values for factual and structured work and moderate values for conversation. The next lesson covers top-k sampling a complementary technique that keeps only the k best candidates before sampling.

