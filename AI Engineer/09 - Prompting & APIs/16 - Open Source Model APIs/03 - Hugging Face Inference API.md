# Hugging Face Inference API

*AI Engineer › Prompting & APIs › Open Source Model APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/hugging-face-inference-api

The previous lessons covered Ollama and vLLM. Both run open source models on hardware you control. This lesson covers the Hugging Face Inference API. Here the model runs on servers that Hugging Face or one of its partner providers manage and you only send HTTP requests to it.

![A request naming a model hosted on Hugging Face run remotely by the Hugging Face Inference API returning a result without hosting the model yourself](../images/hugging-face-inference-api/1785912796375-382561524.png)

*This is exactly what the Hugging Face Inference API provides: running a hosted model remotely without managing any infrastructure yourself.*

---

## 1. Introduction

### 1.1 What is it?

The Hugging Face Inference API lets you send a request that names a model on the Hugging Face Hub and get back a result without downloading or serving that model yourself. Since 2025 Hugging Face calls this service Inference Providers. One Hugging Face token and one router address at router.huggingface.co give you access to models served by Hugging Face itself (the hf-inference provider) and by partner providers such as Groq, Together AI, Fireworks AI, Cerebras and others.

You will still see the older name serverless Inference API and the old address api-inference.huggingface.co in many blog posts. Treat those as outdated. New code should use the huggingface_hub InferenceClient or the OpenAI compatible endpoint at https://router.huggingface.co/v1.

### 1.2 Why does it exist?

Running a 7 billion parameter model yourself needs a GPU with enough memory, a serving engine like vLLM, monitoring and someone to fix it when it breaks at 2 AM. For a quick experiment that is a lot of work. The Inference API exists so you can call thousands of Hub models with a token and a few lines of code and pay only for what you use.

### 1.3 Why should you learn it?

Ollama and vLLM gave you two self hosted options. The Inference API gives you a third option that is fully hosted. Knowing all three lets you pick the right one for a prototype, a hackathon demo or a production feature. It is also the fastest way to compare open models before you commit GPU money to one of them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a self drive car rental in Bengaluru. You do not buy the car or pay for its servicing. You book it for a few hours and pay for the kilometres you drive. The Inference API works the same way. You do not buy a GPU or maintain a server. You send requests and pay for the compute those requests use.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small team building a Hindi customer support assistant wanted to compare five open models before choosing one. Setting up a GPU server for each model would have taken days. With the Inference API they wrote one script that sent the same 50 test questions to every model and had a comparison table by the evening.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Ollama and vLLM covered earlier in this module run models on your own infrastructure. The Hugging Face Inference API instead runs the model on Hugging Face's infrastructure removing that setup step.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hugging Face Hub | The platform at huggingface.co that hosts models, datasets and demo Spaces |
| Model ID | The owner and name of a model on the Hub such as Qwen/Qwen2.5-7B-Instruct |
| Inference Providers | The current name of Hugging Face's hosted inference service that routes requests to Hugging Face or partner providers |
| Router | The single address router.huggingface.co that receives your request and forwards it to a provider |
| Provider | The company whose servers actually run the model such as hf-inference, groq or together |
| User access token | A token starting with hf_ created in your Hugging Face settings and sent as a Bearer token |
| Inference Endpoints | A separate paid product that gives you a dedicated deployment of one model on hardware you choose |
| Cold start | The delay while a model that is not already loaded gets loaded onto a GPU before it can answer |

### 3.2 Fundamental principles

With a self hosted model you own the whole stack: hardware, serving engine, scaling and uptime. With the Inference API you own only the request and the response. Hugging Face handles authentication and billing and the provider handles the GPUs. The trade is simple. You give up control over hardware and latency in return for zero setup.

![Self-hosted model having you run and maintain the model infrastructure compared with the Hugging Face Inference API having Hugging Face host and run the model for you](../images/hugging-face-inference-api/1785912798437-916513963.png)

*This comparison shows exactly what makes the Hugging Face Inference API convenient: no infrastructure to manage yourself.*

### 3.3 Important components

- A model ID that names the model on the Hub. Only models that at least one provider serves can be called.
- The router endpoint. Chat models use the OpenAI compatible path https://router.huggingface.co/v1/chat/completions and other tasks use task specific paths that the client library builds for you.
- A user access token with permission to make calls to Inference Providers. It goes in the Authorization header.
- An optional provider choice. The default auto picks an available provider for you or you can name one such as groq or hf-inference.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a model from the Hugging Face Hub.
> - Send a request naming that model to the Inference API.
> - Hugging Face runs the model on its own infrastructure.
> - The application receives the result without managing any infrastructure.

### 4.2 Internal processing

Your request reaches the Hugging Face router first. The router checks your token and works out which providers serve the model. It then forwards the request to the chosen provider and translates the payload if that provider expects a different format. The provider runs the model on its GPUs and the router passes the response back to you. Usage is billed to your Hugging Face account. Free accounts get a small monthly credit and paid plans get more. Check the current pricing page because these amounts change.

![Choosing a model from the Hugging Face Hub sending a request naming that model Hugging Face running the model on its own infrastructure application receiving the result without managing infrastructure](../images/hugging-face-inference-api/1785912800055-924392391.png)

*This flow is exactly the practical process behind using a hosted open source model without deploying it yourself.*

### 4.3 Data flow

For a chat model the data that travels is plain JSON. Your application sends a model ID and a list of messages with roles like system and user plus settings such as max_tokens and temperature. The response comes back with a choices list that holds the generated message and a usage object with prompt and completion token counts. For other tasks the shape changes. Feature extraction returns a list of numbers and text classification returns labels with scores. Typical use cases are trying a model quickly before deploying it, running occasional inference without your own GPU and comparing many open models side by side.

![Hugging Face Inference API use cases including trying out a model quickly without deploying it running occasional inference without dedicated hardware and accessing a wide variety of open source models](../images/hugging-face-inference-api/1785912801708-485544500.png)

*Recognizing these use cases together is exactly what a developer needs to see when this hosted approach is the right choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing access to an open source model quickly sends a request to the Hugging Face Inference API naming a model. Hugging Face runs the model on its hosted infrastructure and the application receives the result without deploying or maintaining the model.

![An application needing access to an open source model quickly request sent to the Hugging Face Inference API naming a model Hugging Face running the model on its hosted infrastructure application receiving the result without deploying or maintaining the model](../images/hugging-face-inference-api/1785912803322-489738098.png)

*This end-to-end view is exactly how the Hugging Face Inference API fits into a real application needing quick access to an open source model.*

### 5.2 Component interaction

- Ollama and vLLM covered earlier in this module run the same kind of open models on hardware you control.
- The next lesson covers TGI (Text Generation Inference). It is Hugging Face's own open source serving engine and you can run it yourself.
- The Embeddings APIs module that comes after this one uses the same InferenceClient idea for feature extraction to turn text into vectors.

### 5.3 Scalability considerations

You do not manage scaling but you still feel its limits. The hosted service applies rate limits per account and some models may not be loaded at the moment you call them. A large or rarely used model can take extra seconds on the first call. Sustained heavy traffic often costs more through a pay per call service than through a dedicated deployment. At that point teams move to Inference Endpoints or to their own vLLM or TGI servers.

### 5.4 Where it fits in production

In production the Inference API is a good fit for internal tools, low volume features, evaluation jobs and fallbacks. Wrap every call in a timeout and a retry with backoff. Keep the model ID and provider in configuration so you can switch without a code change.

---

## 6. Examples

### 6.1 Beginner example

Send one chat request to a hosted model with the official huggingface_hub client. Set the HF_TOKEN environment variable to your token first.

```python
import os
import time
from huggingface_hub import InferenceClient

client = InferenceClient(provider="auto", token=os.environ["HF_TOKEN"], timeout=60)

def ask(model_id, prompt):
    start = time.perf_counter()
    response = client.chat_completion(
        model=model_id,
        messages=[{"role": "user", "content": prompt}],
        max_tokens=150,
        temperature=0.2,
    )
    seconds = time.perf_counter() - start
    return response.choices[0].message.content, response.usage, seconds

if __name__ == "__main__":
    answer, usage, seconds = ask("Qwen/Qwen2.5-7B-Instruct", "Explain UPI to a first year student in two lines.")
    print(answer)
    print(f"tokens in={usage.prompt_tokens} out={usage.completion_tokens} time={seconds:.2f}s")
```

The response object follows the OpenAI chat format. choices[0].message.content holds the answer and usage holds the token counts you are billed for.

### 6.2 Intermediate example

Because the router speaks the OpenAI chat format you can use the OpenAI Python SDK with a different base_url. This script sends the same prompt to three models and prints each answer. A model that no provider currently serves fails cleanly instead of crashing the loop.

```python
import os
from openai import OpenAI

client = OpenAI(base_url="https://router.huggingface.co/v1", api_key=os.environ["HF_TOKEN"])

models = [
    "Qwen/Qwen2.5-7B-Instruct",
    "meta-llama/Llama-3.1-8B-Instruct",
    "openai/gpt-oss-20b",
]
prompt = "Write one sentence on why caching speeds up a web app."

for model_id in models:
    try:
        result = client.chat.completions.create(
            model=model_id,
            messages=[{"role": "user", "content": prompt}],
            max_tokens=80,
        )
        print(f"{model_id}: {result.choices[0].message.content.strip()}")
    except Exception as err:
        print(f"{model_id}: failed with {type(err).__name__}")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An evaluation pipeline sends a fixed set of test prompts to a shortlist of open models through the Inference API every week. It stores the answers, token counts and latency in a table. The team reviews the scores and only then decides which model deserves a dedicated deployment on their own GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

The helper below builds the exact HTTP request that the router expects for a chat model. It runs offline and does not call the network so you can see the payload clearly. It reads the token from the HF_TOKEN environment variable and masks it when printing.

```python
import json
import os

ROUTER_URL = "https://router.huggingface.co/v1/chat/completions"

def build_chat_request(model_id, prompt, token, max_tokens=120):
    return {
        "url": ROUTER_URL,
        "headers": {"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
        "json": {
            "model": model_id,
            "messages": [{"role": "user", "content": prompt}],
            "max_tokens": max_tokens,
        },
    }

def masked(token):
    return token[:3] + "..." + token[-2:]

if __name__ == "__main__":
    token = os.environ.get("HF_TOKEN", "hf_demo_token_12")
    request = build_chat_request("Qwen/Qwen2.5-7B-Instruct", "Explain UPI in one line.", token)
    print("POST", request["url"])
    print("Auth:", "Bearer " + masked(token))
    print(json.dumps(request["json"], indent=2))
```

Running it without HF_TOKEN set prints:

```text
POST https://router.huggingface.co/v1/chat/completions
Auth: Bearer hf_...12
{
  "model": "Qwen/Qwen2.5-7B-Instruct",
  "messages": [
    {
      "role": "user",
      "content": "Explain UPI in one line."
    }
  ],
  "max_tokens": 120
}
```

The same client also covers non chat tasks. This example calls a sentence embedding model and a sentiment model on the hf-inference provider. Model availability on each provider changes over time so check the model page on the Hub before you depend on it.

```python
import os
from huggingface_hub import InferenceClient

client = InferenceClient(provider="hf-inference", token=os.environ["HF_TOKEN"])

vector = client.feature_extraction(
    "UPI payments are instant",
    model="sentence-transformers/all-MiniLM-L6-v2",
)
print(vector.shape)

labels = client.text_classification(
    "The delivery was late and the food was cold",
    model="distilbert/distilbert-base-uncased-finetuned-sst-2-english",
)
print(labels[0].label, round(labels[0].score, 3))
```

### 7.2 Code explanation

- build_chat_request returns the URL, headers and JSON body that the router expects. Sending this with any HTTP client such as requests or httpx would make a real call.
- The model field picks the Hub model. Adding a suffix such as :groq or :together to the model ID asks the router for that specific provider.
- InferenceClient(provider="auto") lets Hugging Face pick a provider. Passing provider="hf-inference" or another name pins it.
- feature_extraction returns a NumPy array of numbers for the text. You will use exactly this kind of vector in the next module on embeddings.

### 7.3 Best coding practices

- Read the token from an environment variable or a secrets manager. Never hard code an hf_ token in source code or commit it to Git.
- Always set a timeout on the client and retry with exponential backoff on HTTP 429 and 503 responses.
- Set max_tokens on every chat call. It caps both the response length and the cost.
- Log the model ID, provider, token usage and latency of each call so you can compare cost and speed later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- huggingface_hub for Python. Its InferenceClient and AsyncInferenceClient cover chat, text generation, embeddings, classification, speech and image tasks.
- @huggingface/inference for JavaScript and TypeScript with the same idea of one client for many tasks.
- The OpenAI Python and JavaScript SDKs. Point base_url at https://router.huggingface.co/v1 to reuse existing OpenAI style code.
- Plain HTTP clients such as requests or httpx when you want full control over the request.

### 8.2 Frameworks

LangChain has a langchain-huggingface package whose HuggingFaceEndpoint and ChatHuggingFace classes call hosted models through the same service. LlamaIndex and many agent frameworks also accept any OpenAI compatible base URL so the router can plug into them directly.

### 8.3 Tools

Each model page on the Hub shows an Inference Providers widget. It lists which providers serve that model and lets you try a prompt in the browser before writing any code. Your account settings page shows token usage and billing.

### 8.4 When to use each

Use the Inference API for prototypes, evaluations and low or spiky traffic. Use Inference Endpoints when you want a dedicated hosted deployment without running servers yourself. Use Ollama or LM Studio for local development on a laptop. Use vLLM or TGI on your own GPUs when traffic is high and steady or when data must never leave your network.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The Hugging Face Inference API removes the need to deploy or maintain model infrastructure yourself.
- It gives quick access to a wide variety of open source models on the Hugging Face Hub.

### 9.2 Drawbacks

- A cold start delay can occur when a model is not already loaded.
- Rate limits and monthly credit limits can block requests during a traffic spike.
- Not every Hub model is served by a provider. Many niche or very new models cannot be called this way.
- Your prompts leave your network and reach a third party provider. Check data policies before sending sensitive data such as customer PII.
- Heavy sustained usage may become more costly or less predictable than a dedicated deployment.

### 9.3 Trade-offs

The Hugging Face Inference API trades control over infrastructure for the convenience of a fully hosted ready-to-use model.

### 9.4 Common mistakes

- Copying old tutorials that call api-inference.huggingface.co or the removed InferenceApi class instead of using InferenceClient or the router URL.
- Assuming every model on the Hub can be called. Check the Inference Providers widget on the model page first.
- Relying on the hosted API for a heavy sustained production workload where self hosting would be cheaper and more predictable.
- Not handling 429 rate limit and 503 model loading errors with retries.

---

## 10. Best Practices

### 10.1 Industry standards

A common pattern is to prototype on the Inference API, measure quality and token usage on real prompts and then move steady high volume traffic to a dedicated deployment. Keep a thin wrapper around the client so that move only changes configuration.

### 10.2 Optimization techniques

Choose the smallest model that passes your quality checks. Cap max_tokens. Send related inputs as one batch where the task allows it, for example a list of sentences to feature_extraction. Cache answers for repeated prompts so you do not pay twice for the same request.

### 10.3 Performance recommendations

Measure p50 and p95 latency for your chosen model and provider with real prompts before relying on it for a user facing feature. Use streaming with stream=True for chat so users see the first words quickly even when the full answer takes several seconds.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face runs Inference Providers as part of the Hub. The widget on each model page and HuggingChat both send requests through this hosted inference layer.

### 11.2 Partner inference providers

Companies such as Groq, Together AI, Fireworks AI, Cerebras, Novita and Replicate are listed as Inference Providers. Their GPUs or custom chips run the models while Hugging Face handles routing and billing. The current list appears in the Hugging Face documentation and in the provider argument of InferenceClient.

### 11.3 How product teams use it

Product teams commonly use the API to benchmark several open models on their own data, to power internal tools and admin dashboards and to keep a backup model available if their main provider has an outage.

### 11.4 Production architecture

A typical production architecture prototypes with the Hugging Face Inference API then migrates high-volume workloads to a self-hosted deployment once usage justifies it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that sends the same prompt to two or three hosted models and prints each answer with its token usage and latency. This is a mini model comparison harness that you can reuse in later modules.

### 12.2 Step-by-step implementation

1. Create a free Hugging Face account and a fine grained access token that can make calls to Inference Providers. Export it as HF_TOKEN.
2. Write an ask(model_id, prompt) function using InferenceClient.chat_completion that returns the text, usage and elapsed time.
3. Pick two or three instruct models that show available providers on their Hub pages and run the same five prompts through each.
4. Print a small table with model, average latency and average output tokens and decide which model you would shortlist.
5. Write down the request volume at which you would move this workload to Inference Endpoints or your own vLLM server.

### 12.3 Production-ready approach

A production ready version reads the model list and provider from a config file, adds a timeout and retries with backoff, logs every call and stores results in a CSV or database. Planning the path to self hosting from day one keeps you from being locked in.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are a 401 error from a missing or wrong token, a 404 or model not supported error because no provider serves that model, a 429 error from hitting rate limits and a slow first response because of a cold start.

### 13.2 Debugging techniques

Print the HTTP status code and the error body. Test the same prompt in the model page widget to tell whether the problem is your code or the model. Try another provider by name to see whether the issue is with one provider. Time several calls in a row to separate cold start delay from normal latency.

### 13.3 Monitoring

Monitor response latency and error rate over time especially as usage volume changes.

### 13.4 Logging

Log which model handled each request and its response time supporting debugging of latency issues.

### 13.5 Security

Keep API tokens secure using environment variables or a secrets manager rather than hardcoding them into source code.

### 13.6 Cost optimization

Choose an appropriately sized model for your task since a larger model costs more per token. Set max_tokens, cache repeated answers and watch the usage page so you know when your bill crosses the cost of a dedicated GPU.

---

## 14. Summary

### 14.1 Key takeaways

- The Hugging Face Inference API, now called Inference Providers, runs a hosted model without you deploying or maintaining it.
- One token and the router at router.huggingface.co give access to models served by Hugging Face and its partner providers.
- Use InferenceClient from huggingface_hub or the OpenAI SDK with base_url https://router.huggingface.co/v1.
- It suits prototyping, evaluation and low volume use better than heavy sustained production workloads.

### 14.2 Important points to remember

- The old api-inference.huggingface.co address and InferenceApi class are outdated.
- Account for cold starts, rate limits and models that no provider serves.
- Keep API tokens secure and out of source code.
- The next lesson covers TGI (Text Generation Inference) which you can run on your own GPUs.

### 14.3 Quick revision

The Hugging Face Inference API runs a hosted open source model for you. Send a model ID and your input with an hf_ token to the router and get the result back. It is ideal for prototyping and low volume use. The next lesson covers TGI (Text Generation Inference), Hugging Face's own server for running text generation models yourself.

