# Synthetic Data Generation

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/synthetic-data-generation

The previous lesson covered data deduplication: removing repeated examples from the dataset. This lesson covers synthetic data generation. It means using an LLM to write new training examples guided by a few real ones.

![A strong model generating new training examples itself added as synthetic data to the dataset](../images/synthetic-data-generation/1785847422720-689619498.png)

*This is exactly what synthetic data generation does: it uses a capable model to create new useful training examples rather than collecting them all by hand.*

---

## 1. Introduction

### 1.1 What is it?

Synthetic data generation is the practice of prompting a strong model to create new training examples instead of collecting all of them from real sources. You give the generator a few real seed examples and a topic or instruction. It returns new prompt and response pairs. You then filter them and keep only the good ones.

### 1.2 Why does it exist?

Real data is often too small too uneven or too sensitive. A support team may have thousands of refund questions but only ten about cash on delivery. Asking a model to write more examples for the rare topics fills that gap in hours instead of weeks. It also avoids exposing real customer data.

### 1.3 Why should you learn it?

Many well known open models were tuned partly on generated data. Stanford Alpaca used 52000 instructions generated with OpenAI's text-davinci-003 following the Self-Instruct method. Microsoft's Phi models relied heavily on synthetic textbook style data. Knowing how to generate and filter this data is now a core fine tuning skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher writing practice problems for students does not need every problem to come from a real historical exam well-crafted new problems teach just as effectively. Synthetic data generation creates this same kind of useful purpose-built practice material for a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needing thousands of diverse examples for a niche task might not have that much real data available synthetic data generation solves this by using a model to generate additional genuinely useful examples.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset collection covered earlier in this module gathers real examples synthetic data generation is a complementary way to expand a dataset when real examples alone are not enough.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Generator model | The LLM that writes new examples. Usually stronger than the model being fine tuned |
| Seed examples | A small set of real examples shown to the generator as a guide |
| Self-Instruct | A method where a model generates new instructions from seed tasks then filters near duplicates |
| Distillation | Training a smaller model on outputs from a larger model |
| Quality filter | Automatic checks on generated examples such as valid JSON length and similarity to existing data |
| LLM as judge | Using a model to score generated examples against a rubric |
| Model collapse | Quality loss that happens when models are trained again and again on their own generated data |

### 3.2 Fundamental principles

Human collected data is slow and expensive while synthetic data is fast and cheap. But generated data copies the generator's habits mistakes and biases. So synthetic data is always filtered and mixed with real data. It is not a full replacement for it.

![Human collected data being slow expensive and limited in scale compared with synthetic data being fast cheap and easily scaled](../images/synthetic-data-generation/1785847424725-875758316.png)

*This comparison is exactly why synthetic data has become so valuable: it offers a genuinely scalable complement to real human collected data.*

### 3.3 Important components

- Seed examples and a topic list: decide what gets generated and where the gaps are.
- Generation prompt: tells the model the task tone and exact output format.
- Generator model: called through an API or run locally.
- Filters: format checks similarity checks against existing data and optional LLM judge scoring.
- Provenance: a source field marking every example as synthetic.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count real examples per topic and list the topics that need more data.
> - Write a generation prompt with a few real seed examples and the required JSON format.
> - Call the generator once per topic with some variety in topic or persona.
> - Filter outputs: valid format sensible length and not too similar to existing examples.
> - Have a human review a random sample then tag the kept examples as synthetic and add them to the dataset.

### 4.2 Internal processing

Each topic produces one generation prompt. The generator's reply is parsed and checked. Only examples that pass every check are added and later examples are compared against both the seeds and the examples already kept so the set does not fill up with near copies.

![Seed examples guiding a model to generate new examples reviewed for quality and added to the training dataset](../images/synthetic-data-generation/1785847426535-538150531.png)

*This flow is exactly the standard synthetic data generation pattern using a model to expand a dataset in a controlled reviewed way.*

### 4.3 Data flow

The main risks are wrong facts in generated answers repetitive examples that all sound the same and copying the generator's biases. Filters and human spot checks address these. Also check the terms of the generator model because some providers restrict using outputs to train competing models.

![Low quality or biased generated data being a risk addressed by a quality review step keeping synthetic data useful](../images/synthetic-data-generation/1785847428075-88363707.png)

*This is exactly why a review step matters: synthetic data is only valuable if it is actually checked before being trusted.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A topic list and seed examples go into a generator model. Its outputs pass through format checks similarity checks and an optional judge. Kept examples are tagged synthetic and merged with real data.

![A generator model driving synthetic generation producing examples reviewed and merged into the real dataset](../images/synthetic-data-generation/1785847429993-900048670.png)

*This end-to-end view is exactly how synthetic data generation fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dataset versioning which tracks each version of a dataset including when synthetic data was added.
- Dataset collection earlier in this module gathers real data. Synthetic generation fills gaps in it.
- Data deduplication from the previous lesson is used again here because generated examples often repeat each other. The Advanced Topics module later covers self improvement loops which build on generated data.

### 5.3 Scalability considerations

Generation scales with API budget. A few thousand examples cost little with a small model. Batch APIs from providers such as OpenAI and Anthropic cut the price further for large offline jobs. The real limit is quality review not generation.

### 5.4 Where it fits in production

Production teams use synthetic data to cover rare cases new product features and safety refusals. They keep the synthetic share visible and evaluate on real held out data only.

---

## 6. Examples

### 6.1 Beginner example

Giving a model five real refund questions and asking it for twenty new ones in different wording.

### 6.2 Intermediate example

Generating examples for a topic that has almost no real data such as cash on delivery questions and dropping any output that is not valid JSON.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stanford's Alpaca team started from 175 human written seed tasks. They prompted text-davinci-003 to write about 52000 new instruction and response pairs for under 500 US dollars and fine tuned LLaMA 7B on them. The Self-Instruct paper behind this method filtered new instructions whose ROUGE-L similarity to existing ones was above 0.7.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a generation and filtering pipeline. It calls the OpenAI API when OPENAI_API_KEY is set and otherwise uses canned replies so you can run it offline and see the filters work.

```python
import json
import os
import re

SEEDS = [
    {"prompt": "What is your refund policy?", "response": "Refunds are allowed within 30 days of delivery."},
    {"prompt": "Can I pay with UPI?", "response": "Yes. UPI is available at checkout."},
]
TOPICS = ["cash on delivery", "cancelling an order", "damaged item", "refund policy"]

def build_prompt(topic):
    shots = "\n".join(json.dumps(s) for s in SEEDS)
    return (
        "You write training data for an Indian online store's support bot.\n"
        f"Here are real examples:\n{shots}\n"
        f"Write one new example about: {topic}.\n"
        'Reply only with JSON: {"prompt": "...", "response": "..."}'
    )

def call_llm(prompt):
    if os.environ.get("OPENAI_API_KEY"):
        from openai import OpenAI
        client = OpenAI()
        reply = client.chat.completions.create(
            model=os.environ.get("GEN_MODEL", "gpt-5-mini"),
            messages=[{"role": "user", "content": prompt}],
            response_format={"type": "json_object"},
        )
        return reply.choices[0].message.content
    fake = {
        "cash on delivery": '{"prompt": "Is cash on delivery available?", "response": "Yes. Cash on delivery is available for orders up to Rs 5000."}',
        "cancelling an order": '{"prompt": "How do I cancel my order?", "response": "Open My Orders and tap Cancel before the order is shipped."}',
        "damaged item": "Sure! Here is an example about a damaged item.",
        "refund policy": '{"prompt": "What is the refund policy?", "response": "Refunds are allowed within 30 days of delivery."}',
    }
    return fake[prompt.rsplit("about: ", 1)[1].split(".")[0]]

def words(text):
    return set(re.findall(r"\w+", text.lower()))

def too_similar(example, pool, threshold=0.7):
    w = words(example["prompt"] + " " + example["response"])
    for other in pool:
        o = words(other["prompt"] + " " + other["response"])
        if len(w & o) / len(w | o) >= threshold:
            return True
    return False

def review(raw, pool):
    try:
        ex = json.loads(raw)
    except json.JSONDecodeError:
        return None, "not_json"
    if set(ex) != {"prompt", "response"} or len(ex["response"].split()) < 4:
        return None, "bad_shape"
    if too_similar(ex, pool):
        return None, "too_similar"
    return {**ex, "source": "synthetic"}, "ok"

if __name__ == "__main__":
    kept = []
    for topic in TOPICS:
        ex, verdict = review(call_llm(build_prompt(topic)), SEEDS + kept)
        print(f"{topic:20} -> {verdict}")
        if ex:
            kept.append(ex)
    print(f"Kept {len(kept)} synthetic examples")
    print(json.dumps(kept[0]))

```

Running it without an API key prints:

```text
cash on delivery     -> ok
cancelling an order  -> ok
damaged item         -> not_json
refund policy        -> too_similar
Kept 2 synthetic examples
{"prompt": "Is cash on delivery available?", "response": "Yes. Cash on delivery is available for orders up to Rs 5000.", "source": "synthetic"}
```

### 7.2 Code explanation

- build_prompt puts real seed examples and the topic into one prompt and asks for JSON only.
- call_llm uses the OpenAI SDK with response_format set to json_object. Set GEN_MODEL to any chat model your account can use. Without an API key it returns fixed replies including one bad reply and one copy of a seed.
- review rejects replies that are not JSON or have the wrong shape and uses word overlap to reject examples too similar to seeds or kept examples. This is the same idea as the Self-Instruct similarity filter.
- The output shows two examples kept one rejected as not_json and one rejected as too_similar because it repeats the refund seed.
- Every kept example gets source set to synthetic so it can be tracked later.

### 7.3 Best coding practices

- Show real seed examples in the prompt so outputs match your real tone and format.
- Ask for structured JSON and reject anything that does not parse.
- Compare new examples with seeds and with each other to keep variety.
- Tag every generated example with source synthetic.
- Evaluate the fine tuned model only on real held out data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI Anthropic and Google Gemini SDKs: generator models through an API with JSON or structured output modes.
- distilabel by Argilla: pipelines for generating and judging synthetic data.
- Hugging Face Transformers or vLLM: run an open model locally as the generator.
- datasketch or sentence-transformers: similarity filtering of generated examples.

### 8.2 Frameworks

distilabel and similar frameworks define generation as steps: load seeds generate judge and filter. Each step can be rerun or swapped without rewriting the pipeline.

### 8.3 Tools

Diversity checks such as counting distinct n grams or clustering embeddings show whether generated examples cover many patterns or keep repeating one.

### 8.4 When to use each

Use synthetic data to fill specific gaps such as rare topics or new features. Keep real data as the core of the dataset. Prefer a stronger generator than the model you are tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Scales quickly and cheaply compared with human collection.
- Can target rare cases that real data barely covers.
- Avoids putting real customer data into training.

### 9.2 Drawbacks

- Generated answers can contain confident factual errors.
- Outputs copy the generator's style and biases and can be repetitive.
- Provider terms may limit using outputs to build competing models.

### 9.3 Trade-offs

Synthetic data trades some risk of errors and sameness for speed and coverage. Filtering and human review reduce that risk but cost time.

### 9.4 Common mistakes

- Adding generated data without any filter or human review.
- Training only on synthetic data and never checking against real user inputs.
- Evaluating on synthetic data from the same generator which hides real weaknesses.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to filter generated data automatically review a sample by hand tag it as synthetic and evaluate on real data.

### 10.2 Optimization techniques

Vary the topic persona and difficulty in each prompt to get diverse outputs instead of asking for the same thing repeatedly.

### 10.3 Performance recommendations

Measure diversity of generated examples and stop generating for a topic once new outputs keep failing the similarity filter.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma technical report says its instruction tuned models were trained on a mix of synthetic and human written prompt and response pairs.

### 11.2 OpenAI

OpenAI's API supports model distillation where stored outputs of a larger model are used to fine tune a smaller one. Its terms also restrict using outputs to develop competing models so always check the generator's terms.

### 11.3 Meta

Meta's Llama 3 report describes large amounts of synthetic data for coding reasoning and long context fine tuning with execution based and model based filtering.

### 11.4 Stanford

Stanford Alpaca fine tuned LLaMA 7B on 52000 instructions generated by text-davinci-003 using the Self-Instruct recipe.

### 11.5 Amazon

Amazon Bedrock supports model distillation where a larger teacher model generates responses used to fine tune a smaller student model.

### 11.6 Microsoft

Microsoft's Phi-1 paper Textbooks Are All You Need trained a small coding model largely on synthetic textbook style data generated with GPT-3.5.

### 11.7 Production architecture

A typical production system generates for under covered topics filters with format checks similarity checks and an LLM judge reviews a sample by hand and merges tagged synthetic examples with real data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a pipeline that generates examples for rare topics in a support dataset and filters them.

### 12.2 Step-by-step implementation

1. Count real examples per topic and list the three smallest topics.
2. Write a generation prompt with real seed examples and a JSON output format.
3. Generate examples and filter for valid JSON length and similarity.
4. Read ten kept examples by hand and fix your prompt where they go wrong.

### 12.3 Production-ready approach

A production version uses a batch API for cost an LLM judge with a written rubric human review of a sample and a source field on every example.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a generator producing repetitive low-diversity examples that look different but teach the same narrow pattern.

### 13.2 Debugging techniques

When a model trained partly on synthetic data behaves oddly evaluate it separately on real examples from each topic and inspect the synthetic examples for those topics.

### 13.3 Monitoring

Track the ratio of synthetic to real data in a dataset and monitor model performance changes as that ratio shifts.

### 13.4 Logging

Log which examples in a dataset are synthetic versus real supporting later analysis and debugging.

### 13.5 Security

Check generated data for invented personal details or unsafe advice before it enters training.

### 13.6 Cost optimization

Use a small generator and batch APIs where quality allows and track generation spend per kept example since filters may reject many outputs.

---

## 14. Summary

### 14.1 Key takeaways

- Synthetic data generation uses a model to create new training examples.
- It scales far more easily than human collection but requires careful quality review.
- It works best as a complement to real data filling gaps rather than replacing it entirely.

### 14.2 Important points to remember

- Always filter and sample review synthetic data before training.
- Use varied prompts and seeds to avoid repetitive data.
- The next lesson covers dataset versioning which tracks every change to the dataset.

### 14.3 Quick revision

Synthetic data generation uses a strong model to write new examples from real seeds then filters them for format quality and similarity before mixing them with real data. The next lesson covers dataset versioning which tracks every change to the dataset.

