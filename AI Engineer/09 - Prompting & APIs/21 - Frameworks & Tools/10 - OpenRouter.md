# OpenRouter

*AI Engineer › Prompting & APIs › Frameworks & Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openrouter

The previous lesson covered LiteLLM a library for calling many providers through one unified interface. This lesson closes the Prompting & APIs sub course with OpenRouter a hosted service that gives you the same kind of flexibility through one hosted API instead of a library you run yourself.

![A request naming any one of many available models routed by OpenRouter to that model through a single hosted API resulting in a response returned without managing separate accounts per provider](../images/openrouter/1785916775904-843967403.png)

*This is exactly what OpenRouter provides: access to many different models through one single hosted API and account.*

---

## 1. Introduction

### 1.1 What is it?

OpenRouter is a hosted API gateway that gives you hundreds of models from providers such as OpenAI Anthropic Google Meta Mistral and DeepSeek through one OpenAI compatible endpoint one API key and one prepaid credit balance.

You name a model with an id like openai/gpt-4o-mini or google/gemini-2.5-flash. OpenRouter forwards the request to a provider that hosts that model and returns the reply in the OpenAI chat completions format. For open weight models several providers may host the same model and OpenRouter picks among them based on price uptime and your preferences.

### 1.2 Why does it exist?

Opening an account adding a card and managing keys for every provider is slow especially for students and small Indian teams where some providers need international cards or have region limits. OpenRouter gives one account one bill and one key. It also handles failover when a provider is down.

### 1.3 Why should you learn it?

Because the API is OpenAI compatible everything you learned in the OpenAI APIs module works here by changing base_url. It is also a quick way to try many open source models without hosting them and to compare models on cost and quality before choosing one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single travel booking site that searches many airlines at once rather than visiting each airline's own website separately is far more convenient. OpenRouter offers that same convenience for accessing many model providers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small team wanted to try models from several different providers without setting up separate billing and accounts for each one. Using OpenRouter let them access many models through a single account and API key.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LiteLLM covered in the previous lesson is a library you run and configure yourself still needing your own credentials with each provider. OpenRouter instead handles that access for you as a single hosted service.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Model id | author/model-name such as openai/gpt-4o-mini that selects the model |
| Credits | A prepaid balance in US dollars. Each call is charged at the model's listed price per token |
| models array | A list of model ids in the request body. If the first fails OpenRouter tries the next |
| Provider routing | The provider object in the request that controls which hosts may serve the model for example sort by price or a fixed order |
| Free variants | Model ids ending in :free that cost nothing but have strict rate limits |
| BYOK | Bring your own key. You add your own provider key and OpenRouter routes through your account |

### 3.2 Fundamental principles

LiteLLM is a library you run yourself calling providers directly. OpenRouter instead is a hosted service routing requests to providers on your behalf.

![LiteLLM being a library you run yourself calling providers directly compared with OpenRouter being a hosted service routing requests to providers on your behalf](../images/openrouter/1785916777884-281833939.png)

*This comparison shows exactly what makes OpenRouter different from LiteLLM: a hosted service instead of a library you run and configure yourself.*

### 3.3 Important components

- The endpoint https://openrouter.ai/api/v1 which accepts OpenAI style chat completion requests.
- The model catalog with prices context length and supported features also available from the models API.
- Model fallbacks through the models array.
- Provider routing preferences through the provider object.
- Usage and cost reporting per request and in the dashboard.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a model from OpenRouter's available catalog.
> - Send a request naming that model to OpenRouter's API.
> - OpenRouter routes the request to the underlying provider.
> - The response is returned through OpenRouter's single hosted endpoint.

### 4.2 Internal processing

OpenRouter checks your key and credit balance then looks up which providers host the requested model. By default it prefers stable low cost providers and avoids ones with recent errors. It translates the request if the provider is not OpenAI compatible sends it and streams the reply back. If the provider fails it can retry another provider for the same model and then the next model in your models list. The final response says which model answered.

![Choosing a model from OpenRouter available catalog sending a request naming that model to OpenRouter API OpenRouter routing the request to the underlying provider response returned through OpenRouter single hosted endpoint](../images/openrouter/1785916779435-888514572.png)

*This flow is exactly the practical process behind accessing many different models through OpenRouter's single hosted service.*

### 4.3 Data flow

Your app sends messages to OpenRouter. OpenRouter sends them to the chosen provider. The reply comes back with choices usage and the model that answered. Your prompts pass through OpenRouter and the provider so check both privacy policies. OpenRouter has settings to block providers that may log or train on prompts.

![Reasons to use OpenRouter including accessing many models with a single API key comparing pricing and performance across providers easily and avoiding setting up separate accounts with every provider](../images/openrouter/1785916781261-858593636.png)

*Recognizing these benefits together is exactly what a developer needs to see why OpenRouter is a convenient option.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application wanting access to many models without managing every provider sends requests to OpenRouter's single hosted endpoint. OpenRouter routes each request to the correct underlying provider and the application receives a consistent response through one unified service.

![An application wanting access to many models without managing every provider requests sent to OpenRouter single hosted endpoint OpenRouter routing each request to the correct underlying provider application receiving a consistent response through one unified service](../images/openrouter/1785916783241-84873936.png)

*This end-to-end view is exactly how OpenRouter fits into a real application wanting flexible access to many models without managing every provider separately.*

### 5.2 Component interaction

- This completes the Prompting & APIs sub course. The next sub course RAG & Vector Search starts with What is RAG?
- LiteLLM from the previous lesson can itself call OpenRouter using model strings that start with openrouter/.
- The provider modules you studied earlier in this sub course explain the models that OpenRouter forwards to.

### 5.3 Scalability considerations

A gateway adds a network hop which is usually small compared with model time. Rate limits depend on your credits and the model. Free variants are heavily rate limited so do not use them for production traffic. For high volume compare OpenRouter prices against direct provider contracts.

### 5.4 Where it fits in production

OpenRouter fits prototypes hackathons and products that let users choose among many models. It also works in production when you want automatic failover across providers and one bill. Large companies with negotiated provider discounts or strict data rules often call providers directly or use their cloud's model service.

---

## 6. Examples

### 6.1 Beginner example

Point the OpenAI Python SDK at OpenRouter by setting base_url and api_key then call any model id from the catalog.

### 6.2 Intermediate example

Send the same question to two model ids and compare answer quality tokens and cost. Then add a models array so a second model is used if the first fails.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A small edtech startup in Bengaluru builds a doubt solving bot. It uses OpenRouter so it can test a cheap open model for easy questions and a stronger model for hard ones with one key and one credit balance. A models array gives automatic failover. Once traffic grows it moves its busiest model to a direct provider contract and keeps OpenRouter for the rest.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example uses the real OpenAI Python SDK pointed at OpenRouter. To keep it free and runnable it replaces the network with an httpx MockTransport that prints exactly what the SDK sends and returns a fake reply. You can see the real URL the extra headers and the models fallback list in the body.

```python
import json

import httpx
from openai import OpenAI


def fake_openrouter(request: httpx.Request) -> httpx.Response:
    body = json.loads(request.content)
    print("URL:", request.url)
    print("X-Title header:", request.headers.get("x-title"))
    print("Body sent:", json.dumps(body))
    reply = {
        "id": "gen-123",
        "object": "chat.completion",
        "created": 0,
        "model": body["models"][1],
        "choices": [{"index": 0, "finish_reason": "stop", "message": {"role": "assistant", "content": "UPI is India's instant bank to bank payment system."}}],
        "usage": {"prompt_tokens": 12, "completion_tokens": 11, "total_tokens": 23},
    }
    return httpx.Response(200, json=reply)


client = OpenAI(
    base_url="https://openrouter.ai/api/v1",
    api_key="sk-or-test",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_openrouter)),
)

response = client.chat.completions.create(
    model="openai/gpt-4o-mini",
    messages=[{"role": "user", "content": "What is UPI? One line."}],
    extra_headers={"HTTP-Referer": "https://example.in", "X-Title": "UPI Helper"},
    extra_body={
        "models": ["openai/gpt-4o-mini", "google/gemini-2.5-flash"],
        "provider": {"sort": "price"},
    },
)
print("Answered by:", response.model)
print("Reply:", response.choices[0].message.content)
print("Tokens:", response.usage.total_tokens)
```

Output:

```text
URL: https://openrouter.ai/api/v1/chat/completions
X-Title header: UPI Helper
Body sent: {"model": "openai/gpt-4o-mini", "messages": [{"role": "user", "content": "What is UPI? One line."}], "models": ["openai/gpt-4o-mini", "google/gemini-2.5-flash"], "provider": {"sort": "price"}}
Answered by: google/gemini-2.5-flash
Reply: UPI is India's instant bank to bank payment system.
Tokens: 23
```

For a real call remove http_client set OPENROUTER_API_KEY and run this shorter version. It uses paid credits unless you pick a :free model.

```python
import os

from openai import OpenAI

client = OpenAI(base_url="https://openrouter.ai/api/v1", api_key=os.environ["OPENROUTER_API_KEY"])

response = client.chat.completions.create(
    model="openai/gpt-4o-mini",
    messages=[{"role": "user", "content": "What is UPI? One line."}],
    extra_body={"models": ["openai/gpt-4o-mini", "google/gemini-2.5-flash"]},
)
print(response.model, response.choices[0].message.content)
```

### 7.2 Code explanation

- base_url="https://openrouter.ai/api/v1" is the only change needed to use the OpenAI SDK with OpenRouter.
- extra_headers adds the optional HTTP-Referer and X-Title headers that identify your app on OpenRouter.
- extra_body passes OpenRouter only fields: models for fallback and provider for routing preferences.
- response.model tells you which model actually answered. In the mock the first model failed so the second answered.
- MockTransport is an httpx feature for tests. It lets you check request shape without spending money.

### 7.3 Best coding practices

- Read keys from environment variables never from code.
- Pin exact model ids and log response.model so you know what answered.
- Set a credit limit on each key so a bug cannot drain the balance.
- Test with mocks or :free models before using paid models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official OpenAI SDKs for Python and JavaScript with base_url set to OpenRouter.
- LiteLLM which supports OpenRouter as a provider.
- Plain HTTP clients such as httpx or requests for simple scripts.

### 8.2 Frameworks

Because the API is OpenAI compatible LangChain's ChatOpenAI PydanticAI and most agent frameworks can use OpenRouter by setting the base URL and key. Many coding tools and chat apps also let users plug in an OpenRouter key.

### 8.3 Tools

The OpenRouter dashboard shows spend per key and per model. The models API lists every model with price per million tokens and context length which you can use to build your own comparison table.

### 8.4 When to use each

Use OpenRouter for hosted access to many models with one bill. Use LiteLLM when you want to run the gateway yourself with your own provider keys. Use a direct provider SDK when you need the lowest latency newest provider only features or negotiated pricing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- OpenRouter gives convenient access to many models through a single account and API key.
- It makes comparing pricing and performance across providers straightforward.

### 9.2 Drawbacks

- Prompts pass through one more company so data policies must be checked.
- There is a fee on credit purchases on top of model prices.
- Some provider specific features may arrive later or behave slightly differently.

### 9.3 Trade-offs

OpenRouter trades a small amount of added latency and dependency for genuine convenience across many model providers.

### 9.4 Common mistakes

- Not comparing catalog pricing carefully missing a more cost-effective model option.
- Treating the API key too loosely given it grants access to the entire catalog.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice compares catalog options deliberately and keeps the API key secured like any other sensitive credential.

### 10.2 Optimization techniques

Test a few different catalog models for your specific use case since quality and pricing can vary meaningfully between them.

### 10.3 Performance recommendations

Measure latency through OpenRouter against a direct provider connection if your application is genuinely latency-sensitive.

---

## 11. Real Company Usage

### 11.1 OpenRouter

OpenRouter Inc builds the service. It publishes public rankings of which models and apps use the most tokens on its platform which is a useful signal of what developers actually use.

### 11.2 Developer tools

Several open source coding assistants and chat apps let users connect an OpenRouter key so they can choose any model. Their apps appear by name on the OpenRouter rankings page.

### 11.3 Model providers

Inference providers that host open weight models list them on OpenRouter to reach developers. That is why one open model often has several hosts with different prices and speeds.

### 11.4 Production architecture

A typical setup stores the key in a secret manager uses the OpenAI SDK with base_url set logs model and cost per call sets a models fallback list and reviews spend weekly. Heavy traffic models may later move to a direct provider.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that constructs requests to a couple of different models through a simulated OpenRouter-style endpoint.

### 12.2 Step-by-step implementation

1. Run the mock example and change the fake server so the first model answers.
2. Add a third model to the models list and print which model answered.
3. Create a free OpenRouter key and call a :free model for real.
4. Compare two paid models on five questions and record tokens and cost.

### 12.3 Production-ready approach

A production-ready approach compares catalog options deliberately secures the API key appropriately and evaluates whether a direct provider relationship becomes worthwhile as usage grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are using a model id without the author prefix keeping a model id after it is removed from the catalog and hitting rate limits on :free variants during a demo.

### 13.2 Debugging techniques

When a request fails unexpectedly check the current catalog for whether the requested model name is still valid.

### 13.3 Monitoring

Monitor cost and latency across the models you use through OpenRouter especially if usage patterns shift over time.

### 13.4 Logging

Log which catalog model handled each request supporting debugging and cost tracking.

### 13.5 Security

One OpenRouter key can spend on every model so set a credit limit per key keep it out of frontend code and rotate it if it leaks. Use the privacy settings to exclude providers that may store prompts when you handle user data.

### 13.6 Cost optimization

Compare catalog pricing regularly since a more cost-effective model option may become available over time.

---

## 14. Summary

### 14.1 Key takeaways

- OpenRouter is a hosted OpenAI compatible gateway to hundreds of models with one key and one credit balance.
- Use the OpenAI SDK with base_url set to https://openrouter.ai/api/v1.
- The models array gives fallback and the provider object controls routing.
- Check data policies and fees before production use.

### 14.2 Important points to remember

- Compare model price and quality on your own tasks before choosing.
- Set a credit limit on every key.
- This completes the Prompting & APIs sub course. The next sub course RAG & Vector Search starts with What is RAG?

### 14.3 Quick revision

OpenRouter gives one OpenAI compatible API one key and one bill for many models with fallbacks and provider routing. This completes the Prompting & APIs sub course. The next lesson What is RAG? starts the RAG & Vector Search sub course.

