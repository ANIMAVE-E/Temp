# Inference API

*AI Engineer › Hugging Face Ecosystem › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/inference-api

The previous lesson covered the Model Hub where models live as versioned repositories. This lesson covers the hosted inference API. You send text over HTTPS and get a prediction back while the model runs on someone else's GPU. Today Hugging Face offers this through Inference Providers which replaced the older free serverless Inference API.

![A model hosted on the Hub covered in the previous lesson Inference API letting you call it directly without downloading anything yourself resulting in real predictions returned over the internet no local model needed at all](../images/inference-api/1785946110741-209757539.png)

*This is exactly what the Inference API provides: real predictions from a hosted model without ever needing to download or run anything yourself locally.*

---

## 1. Introduction

### 1.1 What is it?

Hugging Face Inference Providers is a single API that routes your request to a hosted model. The model can run on Hugging Face's own hf-inference service or on partner providers such as Together Groq Fireworks Cerebras and others. You call it with the InferenceClient class from huggingface_hub or with any OpenAI compatible client pointed at https://router.huggingface.co/v1. One Hugging Face token works for all providers.

### 1.2 Why does it exist?

Running a model locally with the pipeline API needs a download of several gigabytes and often a GPU. For a quick test a hackathon demo or a small feature that is too much work. A hosted API removes the download and the hardware so you can try a model with a few lines of code. It also gives you access to large models that would not fit on a laptop at all.

### 1.3 Why should you learn it?

This is the fastest way to use a model from the Hub inside an app. It also shows you the request and response shape that dedicated Inference Endpoints (next lesson) and most LLM APIs use. Knowing its limits tells you when to move to your own deployment.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Instead of buying an oven to bake one birthday cake you order it from a bakery. You pay for the one cake and the bakery owns the oven. A hosted inference API works the same way: you pay per request and the provider owns the GPUs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A two person startup in Jaipur wanted to check if a sentiment model could tag customer reviews before spending money on servers. Downloading models and setting up a GPU machine would have taken days. With InferenceClient and one token they tagged a sample of 500 reviews in an afternoon and saw the model was good enough to build on.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Model Hub stores models but storing is not serving. Something has to load the weights onto hardware and answer requests. The hosted API is the zero setup option for that and dedicated Endpoints are the controlled option you will meet next.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inference Providers | Hugging Face's unified API that sends requests to many hosted model providers |
| Provider | The company whose servers run the model such as hf-inference together or groq |
| InferenceClient | The Python client in huggingface_hub with methods like text_classification and chat_completion |
| Router URL | https://router.huggingface.co/v1 an OpenAI compatible base URL for chat models |
| Access token | The HF_TOKEN that authenticates and bills your requests |
| Rate limit | A cap on how many requests you can send in a time window. Going over returns HTTP 429 |
| Credits | Usage allowance. Free accounts get a small monthly amount and PRO accounts get more with pay as you go after that |

### 3.2 Fundamental principles

Local inference with the pipeline API downloads the model and runs it on your machine. Hosted inference sends only your input over the network and gets back the output. You trade control and data locality for zero setup. You can only call models that some provider has deployed. A private fine-tuned model you just pushed is usually not available this way and needs an Inference Endpoint instead.

![Local inference covered in the Transformers module requiring downloading and running the model yourself compared with Inference API sending a request over the internet with no local model needed](../images/inference-api/1785946112862-556050383.png)

*This comparison shows exactly what the Inference API removes: all the local setup and hardware requirements local inference otherwise needs.*

### 3.3 Important components

- The token in the HF_TOKEN environment variable which authenticates you.
- The client which is InferenceClient or an OpenAI compatible client.
- The model id from the Hub such as distilbert/distilbert-base-uncased-finetuned-sst-2-english.
- The provider which you can set explicitly or leave as auto so Hugging Face picks one that serves the model.
- The task method such as text_classification feature_extraction text_to_image or chat.completions.create.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create a token at huggingface.co/settings/tokens with permission to make calls to Inference Providers.
> - Open the model page on the Hub and check which providers serve it.
> - Create an InferenceClient with a provider and your token.
> - Call the task method with your input and the model id.
> - Read the typed result and handle errors such as 429 or 503 with retries.

### 4.2 Internal processing

InferenceClient builds an HTTPS request for the task and sends it to the Hugging Face router with your token. The router checks your account and credits and forwards the request to the chosen provider in that provider's own format. The provider runs the model on its GPUs and returns the output. The client converts the JSON into typed Python objects such as TextClassificationOutputElement with label and score fields.

![Choosing a model hosted on the Hub sending a request to that model's Inference API endpoint Hugging Face running the model remotely and computing a prediction prediction returned directly without ever downloading the model locally](../images/inference-api/1785946114544-21032422.png)

*This flow is exactly the practical process behind using the Inference API to get real predictions with zero local setup.*

### 4.3 Data flow

Your input text leaves your server goes to Hugging Face and then to the provider. The output comes back the same way. This means customer data passes through third party servers so check each provider's data policy before sending anything sensitive. Usage is billed per request or per token to your account or to an organisation through the bill_to argument.

![Why the Inference API matters for quick low-setup access including letting you use a model instantly without downloading anything at all removing the need for local hardware capable of running the model and being ideal for quick testing or a lightweight integration into an application](../images/inference-api/1785946116211-159340100.png)

*Recognizing these benefits together is exactly what a developer needs to see why the Inference API is such a low-friction way to try or lightly integrate a hosted model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Your app calls InferenceClient. The client talks to the Hugging Face router. The router forwards to one provider which runs the model and returns the result. Your app never stores the model weights and only keeps the token as a secret.

![An application needing model predictions without managing infrastructure itself request sent to the hosted model's Inference API endpoint Hugging Face running the model remotely and returning a prediction application receives real predictions with no local model management required](../images/inference-api/1785946117807-745611975.png)

*This end-to-end view is exactly how the Inference API fits into a real application needing predictions without managing its own infrastructure.*

### 5.2 Component interaction

- It builds on the Model Hub from the previous lesson because every call names a Hub model id.
- The next lesson covers Inference Endpoints which deploy a model you choose (including your own private one) on dedicated hardware.
- It mirrors the pipeline API from the Transformers module. The same tasks such as text classification exist but the model runs remotely.

### 5.3 Scalability considerations

You do not manage servers but you share capacity with other users and you are subject to rate limits and credits. Latency depends on the provider and the network. For steady high traffic predictable latency or strict data rules a dedicated Endpoint or your own serving stack is a better fit.

### 5.4 Where it fits in production

Teams use hosted inference for prototypes internal tools low traffic features and for calling large open models without running GPUs. Once traffic grows or the model must be private they move to Endpoints or self hosted serving.

---

## 6. Examples

### 6.1 Beginner example

This sends one review to a sentiment model on the hf-inference provider. Set HF_TOKEN in your shell first. The result is a list of labels with scores (for this model POSITIVE and NEGATIVE).

```python
import os
from huggingface_hub import InferenceClient

client = InferenceClient(provider="hf-inference", api_key=os.environ["HF_TOKEN"])

result = client.text_classification(
    "The delivery was late but the support team sorted it out quickly.",
    model="distilbert/distilbert-base-uncased-finetuned-sst-2-english",
)
for item in result:
    print(item.label, round(item.score, 3))
```

### 6.2 Intermediate example

Chat models are exposed through an OpenAI compatible endpoint. You can reuse the openai Python SDK and only change base_url and api_key. Check the model page for which providers currently serve a model because availability changes over time.

```python
import os
from openai import OpenAI

client = OpenAI(
    base_url="https://router.huggingface.co/v1",
    api_key=os.environ["HF_TOKEN"],
)

completion = client.chat.completions.create(
    model="openai/gpt-oss-20b",
    messages=[{"role": "user", "content": "Explain UPI in two sentences for a new engineer."}],
    max_tokens=150,
)
print(completion.choices[0].message.content)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An early stage startup adds a review tagging feature with InferenceClient. They keep HF_TOKEN in their secrets manager retry on 429 and 503 and log latency. When daily volume crosses a few lakh requests they move the same model to a dedicated Inference Endpoint so cost and latency become predictable.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small review classifier you could drop into a backend. It reads the token from the environment sets a timeout and retries with backoff on rate limits and temporary server errors. It needs network access and a valid token so it is not run here.

```python
import os
import time
from huggingface_hub import InferenceClient
from huggingface_hub.errors import HfHubHTTPError

MODEL_ID = "distilbert/distilbert-base-uncased-finetuned-sst-2-english"

client = InferenceClient(
    provider="hf-inference",
    api_key=os.environ["HF_TOKEN"],
    timeout=30,
)

def classify_review(text, retries=3):
    for attempt in range(1, retries + 1):
        try:
            result = client.text_classification(text, model=MODEL_ID)
            best = max(result, key=lambda item: item.score)
            return {"label": best.label, "score": round(best.score, 3)}
        except HfHubHTTPError as error:
            status = error.response.status_code
            if status in (429, 500, 502, 503) and attempt < retries:
                time.sleep(2 ** attempt)
                continue
            raise

if __name__ == "__main__":
    reviews = [
        "Paneer tikka was fresh and the delivery came early.",
        "The app crashed twice while I was paying.",
    ]
    for review in reviews:
        print(review, "->", classify_review(review))
```

### 7.2 Code explanation

- InferenceClient(provider="hf-inference" ...) picks Hugging Face's own provider. Use provider="auto" to let Hugging Face choose any provider that serves the model.
- api_key=os.environ["HF_TOKEN"] keeps the token out of the code.
- text_classification returns a list of objects with label and score. max picks the most likely label.
- HfHubHTTPError carries the HTTP response so the code can retry on 429 (rate limited) and 5xx errors with exponential backoff and give up on others such as 401.
- Older tutorials post JSON to api-inference.huggingface.co/models/... with requests. That serverless URL has been replaced by the router so use InferenceClient or router.huggingface.co instead.

### 7.3 Best coding practices

- Read the token from an environment variable or secrets manager. Never hard code it.
- Set a timeout and retry only on 429 and 5xx errors.
- Pin the exact model id and provider you tested with.
- Batch work where the task allows it and cache repeated answers to save credits.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- huggingface_hub provides InferenceClient and AsyncInferenceClient for Python.
- @huggingface/inference provides the same client for JavaScript and TypeScript.
- The openai SDK works for chat models when pointed at the router base URL.
- LangChain integrations can wrap Hugging Face hosted models for chains and agents.

### 8.2 Frameworks

Gradio apps and Spaces often call hosted inference so the demo needs no GPU. Agent frameworks use the OpenAI compatible router to plug open models into the same code that calls other LLM APIs.

### 8.3 Tools

Most model pages on the Hub have an inference widget that lets you try the model in the browser and shows code snippets for each provider. Your billing page shows credits used per provider.

### 8.4 When to use each

Use hosted inference for prototypes low or spiky traffic and large open models you cannot host. Use Inference Endpoints for your own private models or steady production traffic. Use local pipelines when data must never leave your machine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No download and no GPU needed on your side.
- Access to many open models across several providers with one token.
- An OpenAI compatible endpoint for chat models so existing code works with a base URL change.

### 9.2 Drawbacks

- Only models that a provider has deployed are available and the list changes over time.
- Rate limits credits and shared capacity make latency and cost less predictable at scale.
- Your inputs go to third party servers which may not fit strict data rules.

### 9.3 Trade-offs

Hosted inference trades control over hardware model versions and data location for speed of getting started. The more traffic and the stricter the data rules the more that trade tilts toward dedicated Endpoints.

### 9.4 Common mistakes

- Copying old code that calls api-inference.huggingface.co with requests.
- Hard coding the token in a notebook that later gets shared.
- Assuming any model on the Hub (including your own private one) can be called this way.
- No retry or timeout so one slow request blocks a user.

---

## 10. Best Practices

### 10.1 Industry standards

Keep tokens in secrets. Use fine grained tokens with only the inference permission. Set timeouts and retries. Log the model id and provider for every call.

### 10.2 Optimization techniques

Cache results for repeated inputs. Use smaller task specific models where they are good enough. Send batches of short texts where the task accepts a list. Pick the provider that gives the best price and latency for your model.

### 10.3 Performance recommendations

Measure latency at the 95th percentile not just the average. Once traffic is steady or latency targets are strict move to a dedicated Endpoint covered in the next lesson.

---

## 11. Real Company Usage

### 11.1 Hugging Face Inference Providers partners

Hugging Face launched Inference Providers in early 2025 with partners such as fal Replicate and Together AI. The provider list in huggingface_hub has grown since and includes names like Groq Cerebras Fireworks and Novita. Each partner serves models from the Hub through the same client.

### 11.2 Hugging Face Spaces demos

Many public Spaces on the Hub call hosted inference from a small CPU Space instead of loading the model inside the Space. This keeps the demo cheap while still running large models.

### 11.3 OpenAI compatible tooling

Hugging Face documents the router at router.huggingface.co/v1 as OpenAI compatible. Teams that already use the openai SDK or agent frameworks built on it switch to open models by changing only the base URL token and model id as shown in the intermediate example.

### 11.4 Production architecture

A common path is to prototype on hosted inference measure quality and traffic and then move the chosen model to a dedicated Endpoint or self hosted server when volume privacy or latency demands it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that reads customer reviews from a CSV file and tags each one as positive or negative through InferenceClient.

### 12.2 Step-by-step implementation

1. Create a fine grained token with inference permission and export it as HF_TOKEN.
2. Load the reviews with pandas.
3. Call classify_review from the complete implementation for each row.
4. Add a simple dictionary cache so repeated reviews do not cost extra calls.
5. Write the labels and scores to a new CSV and print the count per label.
6. Note the average latency and estimate when a dedicated Endpoint would become cheaper.

### 12.3 Production-ready approach

A production-ready version keeps the token in a secrets manager sets timeouts retries and caching logs model id provider and latency and has a written plan for moving to a dedicated Endpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a 401 error from a missing or wrong token a 404 or model not supported error when the chosen provider does not serve that model and 429 errors when a loop sends requests too fast.

### 13.2 Debugging techniques

Try the same input in the model page widget. Check that the provider you set is listed for that model. Print error.response.status_code and the server message from HfHubHTTPError to see the real cause.

### 13.3 Monitoring

Track request count error rate latency and credits used per day so you notice rate limits or cost spikes early.

### 13.4 Logging

Log model id provider status code and latency for each call. Avoid logging full customer text.

### 13.5 Security

Never hard code a token. Use a fine grained token limited to inference and rotate it if it leaks. Do not send personal data to providers whose data policy you have not checked.

### 13.6 Cost optimization

Cache repeated inputs pick smaller models when they are accurate enough and compare provider prices. For steady high volume a dedicated Endpoint is often cheaper per request.

---

## 14. Summary

### 14.1 Key takeaways

- Hosted inference runs a Hub model on remote GPUs so you need no download or hardware.
- Today this is Hugging Face Inference Providers used through InferenceClient or the OpenAI compatible router.
- Only models a provider serves are available and private fine-tuned models usually need an Endpoint.
- Keep the token secret and handle rate limits with retries.

### 14.2 Important points to remember

- Do not use the old api-inference.huggingface.co code from older tutorials.
- Set timeouts and retry on 429 and 5xx errors.
- The next lesson covers Inference Endpoints which deploy a model on dedicated hardware for production.

### 14.3 Quick revision

Hosted inference lets you call a Hub model over HTTPS through InferenceClient or the router with one token. It is ideal for prototypes and light traffic. The next lesson covers Inference Endpoints which deploy a model on dedicated hardware for production.

