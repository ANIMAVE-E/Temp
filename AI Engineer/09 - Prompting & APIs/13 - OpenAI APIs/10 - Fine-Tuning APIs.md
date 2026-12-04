# Fine-Tuning APIs

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/fine-tuning-apis

The previous lesson covered the embeddings API converting text into a numeric vector. This lesson covers fine-tuning APIs a different kind of customization: training a custom version of a base model on your own examples.

![Training examples fed into a fine-tuning API that trains a custom version of a base model resulting in a custom model ready to call via API](../images/fine-tuning-apis/1785911856247-571264192.png)

*This is exactly what fine-tuning APIs provide: turning a set of training examples into a custom callable model.*

---

## 1. Introduction

### 1.1 What is it?

Fine-tuning APIs let you train a custom version of a hosted base model on your own examples. You never touch GPUs or model weights. You upload a dataset and start a job and the provider trains the model and gives you back a new model name that you call like any other model.

On OpenAI the flow uses two parts of the SDK. client.files.create uploads a JSONL training file with purpose "fine-tune". client.fine_tuning.jobs.create starts training on a supported base model. When the job succeeds the job's fine_tuned_model field holds a name that starts with ft: and you pass it as model in normal chat or Responses calls.

### 1.2 Why does it exist?

Prompt engineering is the first tool to try. Sometimes it is not enough. A model may keep drifting from your exact format or tone or a long prompt full of examples may make every request slow and costly. Fine-tuning bakes those examples into the model so short prompts give consistent results.

### 1.3 Why should you learn it?

You met fine-tuning as a training technique in the Transfer Learning and Fine-Tuning LLMs modules of Deep Learning Fundamentals. This lesson shows the managed API version where the provider runs the training for you. The full Fine-Tuning part of the course later covers doing it yourself with open models and methods like LoRA.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Training a new employee with company-specific examples rather than only giving them general instructions each time produces more consistent results. Fine-tuning does something similar for a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team found that no amount of prompt adjustment made a model consistently follow their specific formatting and tone requirements. Fine-tuning the model on examples of the desired output solved this reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Embeddings API covered in the previous lesson converts text into vectors. Fine-tuning APIs instead change how the model itself behaves a different kind of customization entirely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training file | A JSONL file where each line is one chat example with messages |
| Validation file | An optional second JSONL file used to measure loss on examples the model does not train on |
| Fine-tuning job | The training process submitted to and run by the API. It moves through statuses like validating_files then queued then running then succeeded or failed |
| Epoch | One full pass over the training file. The API picks a number automatically unless you set it |
| Suffix | A short label you choose that appears in the fine-tuned model name |
| Custom model | The resulting model with a name starting ft: that you call like the base model |
| Method | supervised for learning from example answers. OpenAI also offers dpo (preference pairs) and reinforcement on some models |

### 3.2 Fundamental principles

Prompt engineering shapes behaviour through the input prompt on every call. Fine-tuning shapes behaviour by updating the model's weights once. Fine-tuning is good at teaching style and format and a narrow task. It is not a good way to add fresh facts that change often. For that retrieval (RAG) works better because you can update documents without retraining.

![Prompt engineering shaping behavior through the input prompt compared with fine-tuning APIs shaping behavior by training the model itself](../images/fine-tuning-apis/1785911858160-418061927.png)

*This comparison shows exactly what makes fine-tuning different: it changes the model not just the prompt.*

### 3.3 Important components

- A training dataset in JSONL. For chat models each line is {"messages": [...]} with system and user and assistant roles and the last message is the ideal assistant answer.
- The Files API to upload that dataset with purpose fine-tune.
- The fine-tuning jobs API to create and retrieve and list events for and cancel a job.
- The fine-tuned model name that you then use in normal API calls.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Upload a dataset of example input output pairs.
> - Submit a fine-tuning job to the API.
> - The model trains on the provided examples.
> - The custom model becomes available to call like any other.

### 4.2 Internal processing

The provider first validates your file. It checks the JSON and the roles and the token lengths. Then the job waits in a queue for GPUs. During training the model reads each example and the loss is computed on the assistant replies. The weights are nudged so those replies become more likely. After the chosen number of epochs the provider stores the new weights and makes the model available under your ft: name. You are billed for the tokens trained which is roughly tokens in the file times the number of epochs.

![Uploading a dataset of example input output pairs submitting a fine-tuning job model training on the examples custom model becoming available to call](../images/fine-tuning-apis/1785911859767-594047830.png)

*This flow is exactly the practical process behind training and using a custom fine-tuned model.*

### 4.3 Data flow

The stages are prepare and validate the JSONL locally then upload it and get a file id then create a job and get a job id then poll the job or read its events until it finishes then call the fine-tuned model and evaluate it against the base model on a held out test set.

![Fine-tuning API stages including preparing and uploading the training dataset submitting and monitoring the fine-tuning job and calling the resulting custom model via API](../images/fine-tuning-apis/1785911861526-660326523.png)

*Recognizing these stages together is exactly what a developer needs to successfully train and deploy a custom fine-tuned model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing consistent specialized model behavior uploads a training dataset and submits a fine-tuning job. The provider trains a custom version of the base model and the application calls the custom model through the same API pattern.

![An application needing consistent specialized model behavior training dataset uploaded and fine-tuning job submitted provider training a custom version of the base model application calling the custom model through the same API pattern](../images/fine-tuning-apis/1785911863314-302434383.png)

*This end-to-end view is exactly how fine-tuning APIs fit into a real application needing specialized model behavior.*

### 5.2 Component interaction

- The next lesson covers batch APIs for processing many requests together at lower cost.
- It builds on the fine-tuning lessons in Deep Learning Fundamentals and is covered in much more depth in the Fine-Tuning part of the course later.
- It connects to chat completions and the Responses API from earlier in this module because a fine-tuned model is called the same way.
- It uses the same Files API that the next lesson's Batch API uses for its input files.

### 5.3 Scalability considerations

OpenAI requires at least 10 examples and suggests starting with around 50 to 100 well chosen ones. More examples usually help if they are clean and consistent but training cost grows with the total tokens times epochs. Jobs can take minutes to hours depending on queue and size so treat them as offline work and not something a user waits on.

### 5.4 Where it fits in production

Production applications use fine-tuning APIs for tasks needing consistent tone format or domain-specific behavior that prompt engineering alone struggles to guarantee.

---

## 6. Examples

### 6.1 Beginner example

Upload a prepared train.jsonl and start a job. Which base models can be fine-tuned changes over time so check the provider's current list. The model below is one the installed SDK lists as fine-tunable.

```python
from openai import OpenAI

client = OpenAI()

training_file = client.files.create(
    file=open("train.jsonl", "rb"),
    purpose="fine-tune",
)

job = client.fine_tuning.jobs.create(
    model="gpt-4.1-mini-2025-04-14",
    training_file=training_file.id,
    suffix="support-tone",
)
print(job.id, job.status)
```

### 6.2 Intermediate example

Poll the job until it finishes and print its latest events. If it succeeded call the custom model with the same system prompt used in training.

```python
import time
from openai import OpenAI

client = OpenAI()
job_id = "ftjob-abc123"

while True:
    job = client.fine_tuning.jobs.retrieve(job_id)
    print("Status:", job.status)
    if job.status in {"succeeded", "failed", "cancelled"}:
        break
    time.sleep(60)

for event in client.fine_tuning.jobs.list_events(fine_tuning_job_id=job_id, limit=5):
    print(event.message)

if job.status == "succeeded":
    response = client.chat.completions.create(
        model=job.fine_tuned_model,
        messages=[
            {"role": "system", "content": "You are ShopKart support. Reply in at most two short sentences."},
            {"role": "user", "content": "Can I change my delivery address?"},
        ],
    )
    print(response.choices[0].message.content)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company fine-tuned a model on thousands of examples of their support responses producing a custom model that consistently matched their tone and formatting without needing a long prompt every time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Most failed jobs fail because of bad data. The code below builds chat format examples and validates each one and writes a clean JSONL file and counts tokens with tiktoken so you can estimate training size. It runs fully offline. The fourth example is broken on purpose.

```python
import json
from pathlib import Path

import tiktoken

SYSTEM = "You are ShopKart support. Reply in at most two short sentences."
MIN_EXAMPLES = 10


def make_example(question, answer):
    return {
        "messages": [
            {"role": "system", "content": SYSTEM},
            {"role": "user", "content": question},
            {"role": "assistant", "content": answer},
        ]
    }


def validate(example):
    messages = example.get("messages", [])
    roles = [m.get("role") for m in messages]
    if not messages:
        return "no messages"
    if any(role not in {"system", "user", "assistant"} for role in roles):
        return f"bad role in {roles}"
    if roles[-1] != "assistant":
        return "last message must be from the assistant"
    if any(not m.get("content", "").strip() for m in messages):
        return "empty content"
    return None


def write_jsonl(examples, path):
    with open(path, "w", encoding="utf-8") as f:
        for example in examples:
            f.write(json.dumps(example, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    pairs = [
        ("How do I reset my password?", "Go to Settings then Security then Reset Password. You will get an OTP on your phone."),
        ("Where is my order?", "Open My Orders to see live tracking. Most orders arrive in 3 to 5 days."),
        ("Can I pay with UPI?", "Yes. Choose UPI at checkout and approve the request in your UPI app."),
    ]
    examples = [make_example(q, a) for q, a in pairs]
    examples.append({"messages": [{"role": "user", "content": "Hi"}]})

    for i, example in enumerate(examples):
        problem = validate(example)
        print(f"example {i}: {problem or 'ok'}")

    good = [e for e in examples if validate(e) is None]
    write_jsonl(good, "train.jsonl")
    print("Lines written:", len(Path("train.jsonl").read_text().splitlines()))

    enc = tiktoken.get_encoding("o200k_base")
    tokens = sum(len(enc.encode(m["content"])) for e in good for m in e["messages"])
    print("Content tokens per epoch:", tokens)
    if len(good) < MIN_EXAMPLES:
        print(f"Need at least {MIN_EXAMPLES} examples before creating a job. Have {len(good)}.")
```

Output:

```text
example 0: ok
example 1: ok
example 2: ok
example 3: last message must be from the assistant
Lines written: 3
Content tokens per epoch: 115
Need at least 10 examples before creating a job. Have 3.
```

### 7.2 Code explanation

- make_example builds one training line in the chat messages format with a fixed system prompt. Use the same system prompt later when you call the model.
- validate catches the common format errors before upload. The fourth example fails because its last message is from the user so there is no answer to learn from.
- write_jsonl writes one JSON object per line which is the format the Files API expects for fine-tuning.
- The tiktoken count gives the content tokens in one pass over the data. Multiply by the number of epochs to estimate trained tokens. The real count is a little higher because of message formatting tokens.
- The last check stops you because three good examples are below the minimum of 10.

### 7.3 Best coding practices

- Validate every line locally before uploading.
- Keep a held out test set that is never in the training file and compare base and fine-tuned models on it.
- Use a suffix so you can tell your models apart and record which file and settings produced each one.
- Poll politely (for example once a minute) or use webhooks instead of tight loops.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK for files and fine_tuning.jobs.
- tiktoken for counting tokens before upload and pandas for cleaning example data.
- Hugging Face transformers and peft when you fine-tune open models yourself instead of using an API.

### 8.2 Frameworks

Other managed options include Vertex AI tuning for Gemini models and Amazon Bedrock custom models and Azure OpenAI fine-tuning. Open source tools such as Hugging Face TRL and Axolotl and Unsloth are the do it yourself route that the Fine-Tuning part of the course covers.

### 8.3 Tools

The OpenAI dashboard shows training and validation loss curves for each job. Evaluation tools that run the same test prompts against two models side by side help you decide whether the fine-tuned model is really better.

### 8.4 When to use each

Try prompt engineering first. Add a few examples in the prompt next. Use RAG when the model needs up to date facts. Fine-tune when you need a consistent style or format or a narrow task done reliably with short prompts. Fine-tune open models yourself when you need full control or must keep data in house.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fine-tuning can produce more consistent specialized behavior than prompt engineering alone.
- A fine-tuned model can use shorter prompts since the desired behavior is trained into the model itself.

### 9.2 Drawbacks

- You need a clean consistent dataset which takes real effort to build.
- Training costs money and fine-tuned models can cost more per token than the base model.
- When a newer base model comes out you must fine-tune again to benefit from it.
- It does not reliably teach new facts and can make a model forget general skills if the data is narrow.

### 9.3 Trade-offs

Fine-tuning trades additional dataset preparation effort and cost for more reliable specialized model behavior.

### 9.4 Common mistakes

- Using a small or inconsistent dataset and getting an unreliable model.
- Fine-tuning when better prompting would have been enough.
- Training with one system prompt and calling the model with a different one.
- Judging the model on examples it was trained on instead of a held out test set.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts with prompt engineering and only moves to fine-tuning once a clear consistent need for specialized behavior is identified.

### 10.2 Optimization techniques

Curate a diverse high-quality training dataset covering the range of inputs the custom model will actually see in production.

### 10.3 Performance recommendations

Evaluate a fine-tuned model against a held-out test set before deploying it confirming it genuinely improves on the base model.

---

## 11. Real Company Usage

### 11.1 Google

Google offers supervised tuning of Gemini models through Vertex AI.

### 11.2 OpenAI

OpenAI's fine-tuning API supports supervised fine-tuning and preference fine-tuning (DPO) and on some models reinforcement fine-tuning.

### 11.3 Meta

Meta's open Llama models are widely fine-tuned by developers with tools like Hugging Face TRL for self hosted use cases.

### 11.4 Hugging Face

Hugging Face offers AutoTrain and the open source TRL library so teams can fine-tune open models without writing a full training loop.

### 11.5 Amazon

Amazon Bedrock supports fine-tuning of selected foundation models with your own data stored in S3.

### 11.6 Microsoft

Microsoft's Azure OpenAI Service offers fine-tuning of selected OpenAI models for enterprise customers.

### 11.7 Production architecture

A typical production architecture curates a training dataset fine-tunes and evaluates a custom model then deploys and calls it through the standard API pattern.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a dataset preparation tool for a support bot. It takes question and answer pairs from a CSV and builds chat examples and validates them and writes train.jsonl and validation.jsonl and reports token counts. Only after it passes do you upload and start a job.

### 12.2 Step-by-step implementation

1. Collect at least 50 real question and ideal answer pairs in a CSV.
2. Load them with pandas and build examples with make_example.
3. Run validate on every example and fix or drop the bad ones.
4. Split 80 percent into train.jsonl and 20 percent into validation.jsonl.
5. Upload both files and create a job with training_file and validation_file.
6. Compare the fine-tuned model with the base model on the validation questions.

### 12.3 Production-ready approach

A production-ready approach curates a diverse validated training dataset evaluates the resulting model before deployment and monitors it after release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Jobs fail in the validation stage because of malformed JSON lines or wrong role names or examples that end with a user message or files with fewer than 10 examples. Another bug is calling the base model name by mistake instead of the ft: name returned by the job.

### 13.2 Debugging techniques

Read the job's error field and its events with list_events. They usually name the line and the problem. When the model trains fine but behaves oddly review the training data for inconsistent answers since the model learns those too.

### 13.3 Monitoring

Monitor a fine-tuned model's output quality over time especially as real-world inputs shift away from the training distribution.

### 13.4 Logging

Log fine-tuning job status and outcomes supporting debugging of training failures.

### 13.5 Security

Remove personal data such as phone numbers and Aadhaar numbers from training examples. A fine-tuned model can repeat text it saw in training. Providers also run safety checks on training data and may reject a job that violates usage policies.

### 13.6 Cost optimization

Start with a small high quality dataset to prove the idea before scaling up. Training cost is roughly tokens times epochs so trim long system prompts and duplicate examples. Delete training files you no longer need.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tuning APIs train a custom version of a hosted model from a JSONL file of chat examples.
- The flow is validate then upload with client.files.create then client.fine_tuning.jobs.create then call the ft: model.
- Fine-tuning teaches style and format and narrow tasks. Use RAG for changing facts.
- Always compare with the base model on a held out test set.

### 14.2 Important points to remember

- Try prompt engineering first and fine-tune only when a clear need for specialized behavior remains.
- Evaluate a fine-tuned model against a held-out test set before deploying it.
- The next lesson covers batch APIs processing many requests efficiently together.

### 14.3 Quick revision

Fine-tuning APIs train a custom version of a base model on your own examples producing more consistent specialized behavior than prompt engineering alone. The next lesson covers batch APIs processing many requests efficiently together.

