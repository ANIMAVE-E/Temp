# LiteLLM

*AI Engineer › Prompting & APIs › Frameworks & Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/litellm

The previous lesson covered PydanticAI building type-safe AI applications in Python. This lesson covers LiteLLM a library solving a different practical problem: calling many different model providers through one unified interface instead of learning each provider's own SDK.

![An application needing to call different model providers given one unified interface by LiteLLM resulting in the same code working regardless of which provider handles the call](../images/litellm/1785916648345-658847290.png)

*This is exactly what LiteLLM provides: one unified interface that works the same way regardless of which model provider actually handles the call.*

---

## 1. Introduction

### 1.1 What is it?

LiteLLM is an open source Python library and proxy server that lets you call more than a hundred model providers such as OpenAI Anthropic Google Gemini AWS Bedrock Azure Groq and local Ollama models with one function. You write the request in the OpenAI chat format and LiteLLM converts it for the provider you name.

It comes in two forms. The Python SDK gives you completion() and a Router class inside your code. The LiteLLM Proxy also called the AI Gateway is a separate server that exposes an OpenAI compatible endpoint so any app or language can use it and adds virtual keys budgets and spend tracking.

### 1.2 Why does it exist?

Every provider has its own request format. Anthropic puts the system prompt in a separate field and requires max_tokens. Gemini uses contents and parts with the role model instead of assistant. Error types token counts and streaming formats also differ. Writing and maintaining this for each provider is repetitive. LiteLLM does the translation once so your code stays the same when you switch.

### 1.3 Why should you learn it?

You have already studied the OpenAI Anthropic Google Gemini and Open Source Model APIs modules in this sub course. LiteLLM lets you use all of them through one interface. Indian startups often mix providers for cost reasons for example a cheap model for routing and a stronger one for answers and LiteLLM makes that mix easy to manage.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal remote control that works with any brand of television instead of needing a different remote for each one is exactly the convenience LiteLLM offers for working with different model providers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanted to compare responses from three different model providers without rewriting their integration code three times. Using LiteLLM's unified interface let them switch and compare providers with almost no code changes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> PydanticAI covered in the previous lesson focuses on type safety within one application. LiteLLM instead solves provider flexibility letting the same code work across many different providers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| completion() | The main SDK function. It takes model and messages in OpenAI format and returns an OpenAI style response |
| Model string | provider/model-name such as openai/gpt-4o-mini or anthropic/... which tells LiteLLM where to send the call |
| Router | A class that load balances across deployments with retries fallbacks and cooldowns |
| Fallback | A different model group tried automatically when the main one keeps failing |
| LiteLLM Proxy | A self hosted OpenAI compatible gateway server with virtual keys budgets rate limits and logging |
| Virtual key | A key the proxy issues to a team or app. The real provider keys stay on the server |

### 3.2 Fundamental principles

Provider-specific SDKs need different code for each model provider. LiteLLM instead provides one unified interface that works across every supported provider.

![Provider-specific SDKs needing different code for each model provider compared with LiteLLM providing one unified interface that works across every supported provider](../images/litellm/1785916650369-317639558.png)

*This comparison shows exactly what makes LiteLLM valuable: one consistent interface instead of separate code for every provider.*

### 3.3 Important components

- The provider/model naming scheme that selects the provider.
- Translation of requests responses errors and streaming chunks to the OpenAI format.
- The Router for retries fallbacks and load balancing across keys or regions.
- Cost and token tracking with completion_cost().
- The Proxy server for teams that want one central gateway.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Application sends a request through LiteLLM.
> - LiteLLM translates it into the correct format for the chosen provider.
> - The request is sent to that provider's actual API.
> - The response is returned in the same unified format regardless of provider.

### 4.2 Internal processing

LiteLLM reads the prefix of the model string to pick a provider adapter. The adapter maps OpenAI style messages and parameters to the provider format. For example system messages move to Anthropic's system field. It sends the HTTP request and maps the reply back to a ModelResponse with choices message and usage. Provider errors are mapped to OpenAI style exceptions such as RateLimitError so one except block works everywhere.

![Application sending a request through LiteLLM LiteLLM translating it into the correct format for the chosen provider request sent to that provider actual API response returned in the same unified format regardless of provider](../images/litellm/1785916652440-831735632.png)

*This flow is exactly the practical process behind calling any supported provider through one consistent interface.*

### 4.3 Data flow

Data goes in as an OpenAI style messages list and comes back as response.choices[0].message.content plus response.usage for tokens. The same shape comes back from every provider. When you use the Proxy your app sends the request to the proxy URL with a virtual key. The proxy checks the key budget calls the provider and logs spend.

![Reasons to use LiteLLM including switching providers without rewriting application code comparing providers easily using the same interface and adding fallback providers for better reliability](../images/litellm/1785916654107-54571692.png)

*Recognizing these benefits together is exactly what a developer needs to see why LiteLLM is worth adopting.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing flexibility across multiple model providers sends requests through LiteLLM's unified interface. LiteLLM routes each request to the correct provider format and the application receives a consistent response regardless of provider.

![An application needing flexibility across multiple model providers requests sent through LiteLLM unified interface LiteLLM routing each request to the correct provider format application receiving a consistent response regardless of provider](../images/litellm/1785916655843-967326663.png)

*This end-to-end view is exactly how LiteLLM fits into a real application needing flexibility across multiple model providers.*

### 5.2 Component interaction

- Your code calls completion() or router.completion(). LiteLLM calls the provider API with your key.
- Retries and fallbacks build on the retry strategies from the Function Calling and Tool Calling module and the retry policies from API Production Concepts.
- The next lesson covers OpenRouter which solves a similar problem as a hosted service instead of a library you run yourself.

### 5.3 Scalability considerations

At scale use the Router with several deployments of the same model such as two API keys or two Azure regions. It spreads load tracks rate limits and puts a failing deployment in cooldown. For many teams run the Proxy with Redis for shared rate limits and a Postgres database for keys and spend.

### 5.4 Where it fits in production

Production applications use LiteLLM to avoid vendor lock-in easily compare providers and add automatic fallback for improved reliability.

---

## 6. Examples

### 6.1 Beginner example

Call openai/gpt-4o-mini and then a Gemini model with the same messages list and print both answers. Only the model string changes.

### 6.2 Intermediate example

Create a Router with a main model group and a backup group from another provider. Set fallbacks so a 503 from the main provider sends the request to the backup without any change in your calling code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company runs the LiteLLM Proxy as its internal AI gateway. Every team gets a virtual key with a monthly budget. Apps call the proxy with the normal OpenAI SDK by changing only base_url. The platform team can switch the model behind a name or add a fallback without any app redeploying.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a runnable plain Python model of what LiteLLM does: turn one OpenAI style request into Anthropic and Gemini payloads and fall back to another model when one fails. The model names are placeholders and no network call is made.

```python
import json

messages = [
    {"role": "system", "content": "Answer in one line."},
    {"role": "user", "content": "What is UPI?"},
]


def to_provider_payload(model, messages, max_tokens=100):
    provider, name = model.split("/", 1)
    system = " ".join(m["content"] for m in messages if m["role"] == "system")
    chat = [m for m in messages if m["role"] != "system"]
    if provider == "openai":
        return {"model": name, "messages": messages, "max_tokens": max_tokens}
    if provider == "anthropic":
        return {"model": name, "system": system, "messages": chat, "max_tokens": max_tokens}
    if provider == "gemini":
        return {
            "systemInstruction": {"parts": [{"text": system}]},
            "contents": [{"role": "user" if m["role"] == "user" else "model", "parts": [{"text": m["content"]}]} for m in chat],
            "generationConfig": {"maxOutputTokens": max_tokens},
        }
    raise ValueError(f"Unknown provider {provider}")


def send(model, payload):
    if model.startswith("openai/"):
        raise ConnectionError("503 from provider")
    return {"choices": [{"message": {"role": "assistant", "content": f"UPI is India's instant bank to bank payment system. (via {model})"}}]}


def completion(models, messages):
    for model in models:
        payload = to_provider_payload(model, messages)
        try:
            return send(model, payload)
        except ConnectionError as err:
            print(f"{model} failed with {err}. Trying next model.")
    raise RuntimeError("All models failed")


print(json.dumps(to_provider_payload("anthropic/claude-model", messages)))
print(json.dumps(to_provider_payload("gemini/gemini-model", messages)))
reply = completion(["openai/gpt-model", "anthropic/claude-model"], messages)
print(reply["choices"][0]["message"]["content"])
```

Output:

```text
{"model": "claude-model", "system": "Answer in one line.", "messages": [{"role": "user", "content": "What is UPI?"}], "max_tokens": 100}
{"systemInstruction": {"parts": [{"text": "Answer in one line."}]}, "contents": [{"role": "user", "parts": [{"text": "What is UPI?"}]}], "generationConfig": {"maxOutputTokens": 100}}
openai/gpt-model failed with 503 from provider. Trying next model.
UPI is India's instant bank to bank payment system. (via anthropic/claude-model)
```

Now the real LiteLLM SDK. Install it with pip install litellm and set OPENAI_API_KEY and GEMINI_API_KEY. The mock_response call returns the given text without calling any provider which is handy for tests. The other calls hit paid APIs so their output varies.

```python
from litellm import Router, completion, completion_cost

messages = [
    {"role": "system", "content": "Answer in one line."},
    {"role": "user", "content": "What is UPI?"},
]

response = completion(model="openai/gpt-4o-mini", messages=messages)
print(response.choices[0].message.content)
print("Cost in USD:", completion_cost(completion_response=response))

test = completion(model="openai/gpt-4o-mini", messages=messages, mock_response="UPI is a test reply.")
print(test.choices[0].message.content)

router = Router(
    model_list=[
        {"model_name": "main", "litellm_params": {"model": "openai/gpt-4o-mini"}},
        {"model_name": "backup", "litellm_params": {"model": "gemini/gemini-2.5-flash"}},
    ],
    fallbacks=[{"main": ["backup"]}],
    num_retries=2,
)
reply = router.completion(model="main", messages=messages)
print(reply.choices[0].message.content)
```

### 7.2 Code explanation

- to_provider_payload shows the real differences: Anthropic takes system separately and needs max_tokens while Gemini uses contents parts and systemInstruction.
- completion in the simulation tries models in order which is what a fallback list does.
- In the real code completion(model="openai/gpt-4o-mini" ...) returns an OpenAI style response for any provider.
- completion_cost estimates the USD cost from LiteLLM's built in price table.
- Router groups deployments under names like main and backup. fallbacks=[{"main": ["backup"]}] sends failed main calls to backup after num_retries.

### 7.3 Best coding practices

- Always write the provider prefix in the model string so there is no guessing.
- Use the Router or Proxy for retries and fallbacks instead of hand written loops.
- Pick fallbacks from a different provider so one outage does not take both down.
- Check that a backup model supports the same features such as tool calling or JSON mode.
- Use mock_response in unit tests to avoid paid calls.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- litellm: the Python SDK with completion acompletion for async embedding and Router.
- litellm[proxy]: the extra that installs the proxy server. It is also published as a Docker image.
- The official OpenAI SDK which can talk to the LiteLLM Proxy by changing base_url.

### 8.2 Frameworks

Several agent frameworks use LiteLLM to reach many providers. CrewAI has used it for model calls and LangChain offers a ChatLiteLLM integration. Learning LiteLLM model strings therefore helps when configuring these frameworks too.

### 8.3 Tools

LiteLLM has callbacks for observability tools such as Langfuse Helicone and OpenTelemetry. The Proxy includes an admin UI for keys budgets and spend reports.

### 8.4 When to use each

Use the SDK for a single Python service. Use the Proxy when many teams or languages need shared keys budgets and logging. Use a provider SDK directly when you rely on a brand new provider feature that LiteLLM may not map yet. Use OpenRouter from the next lesson when you want a hosted gateway with one bill instead of running your own.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- LiteLLM lets an application switch or compare providers without rewriting integration code.
- Its fallback support improves reliability when a primary provider experiences issues.

### 9.2 Drawbacks

- New provider features can take time to appear in the unified format.
- Errors and parameters are mapped so a provider specific setting can be dropped or renamed. Check the docs for each provider.
- The Proxy is one more service to run secure and monitor.

### 9.3 Trade-offs

LiteLLM trades a small amount of added abstraction for meaningful flexibility and reliability across model providers.

### 9.4 Common mistakes

- Not configuring a sensible fallback order reducing the benefit of automatic reliability.
- Assuming every provider-specific feature is automatically available through the unified interface.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice configures a sensible provider fallback order and monitors which provider actually handles requests over time.

### 10.2 Optimization techniques

Compare providers using LiteLLM's unified interface before committing to one since switching is far cheaper with a consistent interface.

### 10.3 Performance recommendations

Test fallback behavior deliberately confirming the application actually recovers smoothly when a primary provider fails.

---

## 11. Real Company Usage

### 11.1 BerriAI

LiteLLM is built by BerriAI a Y Combinator backed startup and is open source on GitHub. It offers an enterprise edition of the Proxy with extra features such as single sign on.

### 11.2 CrewAI

CrewAI which you studied earlier in this module has long used LiteLLM under the hood to connect agents to many model providers.

### 11.3 Internal AI gateways

Many platform teams self host the LiteLLM Proxy as an internal gateway so every app uses one endpoint and spend is tracked per team. Check the project's public case studies for named companies before quoting them.

### 11.4 Supported providers

OpenAI Anthropic Google Gemini and Vertex AI AWS Bedrock Azure OpenAI Mistral Groq and local Ollama are among the providers LiteLLM supports.

### 11.5 Production architecture

A typical setup runs the LiteLLM Proxy in Docker behind the company network with Postgres for keys and spend and Redis for shared rate limits. Apps use the OpenAI SDK pointed at the proxy. Model groups have fallbacks to a second provider and every call is logged with team model tokens and cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that calls a sample request through a unified interface with fallback across two simulated providers.

### 12.2 Step-by-step implementation

1. Run the simulation and add a mistral provider with its own payload shape.
2. Replace the simulation with litellm.completion and call two real providers.
3. Wrap the calls in a Router with a fallback group and test it by giving the main group a wrong API key.
4. Print completion_cost for each call and compare providers for the same question.

### 12.3 Production-ready approach

A production-ready approach configures a sensible fallback order monitors provider usage and reliability and tests fallback behavior deliberately.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are forgetting the provider prefix so LiteLLM guesses the wrong provider a fallback model that does not support tool calling so tool requests fail only during an outage and a fallback that was never tested because the main provider never failed in staging.

### 13.2 Debugging techniques

When a fallback seems not to be working deliberately simulate a primary provider failure to confirm the fallback path actually functions.

### 13.3 Monitoring

Monitor which provider handles each request and how often fallback is triggered giving visibility into overall reliability.

### 13.4 Logging

Log the provider used for every request supporting debugging and cost tracking across multiple providers.

### 13.5 Security

Keep real provider keys only on the server or proxy and give apps virtual keys with budgets. Rotate keys and pin the LiteLLM version you deploy because a gateway that holds every provider key is a high value target.

### 13.6 Cost optimization

Use completion_cost or the proxy spend logs to compare providers on real traffic. Route simple tasks to cheaper models and set per key budgets so one runaway script cannot burn the monthly bill.

---

## 14. Summary

### 14.1 Key takeaways

- LiteLLM lets you call many providers with one OpenAI style completion() call.
- The model string provider/model picks the provider.
- The Router adds retries fallbacks and load balancing.
- The Proxy is a self hosted gateway with virtual keys budgets and logs.

### 14.2 Important points to remember

- Configure a sensible fallback order.
- Test fallback behavior deliberately not just assume it works.
- The next lesson covers OpenRouter routing requests across many models through one API.

### 14.3 Quick revision

LiteLLM translates OpenAI style requests to more than a hundred providers and maps the replies back. Use the Router for fallbacks and the Proxy for a shared gateway. The next lesson covers OpenRouter routing requests across many models through one API.

