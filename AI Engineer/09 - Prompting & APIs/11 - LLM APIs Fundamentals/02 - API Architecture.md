# API Architecture

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/api-architecture

The previous lesson covered what an LLM API is at a high level. This lesson goes one layer deeper covering API architecture: how a real LLM API is actually structured internally from the gateway that receives a request through to the infrastructure that actually runs the model.

![A client application sending a request through an API gateway that routes and manages it reaching a model serving layer that runs the actual model with a structured response returned](../images/api-architecture/1785909777323-29116799.png)

*This is exactly the layered architecture behind a real LLM API: a gateway managing the request a serving layer running the model and a structured response flowing back.*

---

## 1. Introduction

### 1.1 What is it?

API architecture describes the layered system behind an LLM API. When you send one HTTPS request to an endpoint like /v1/chat/completions or /v1/messages it passes through several separate systems before a GPU produces a single token.

The main layers are an API gateway that checks your key and your limits. A router or scheduler that decides which model deployment and which region should handle the request. A queue that holds requests while GPUs are busy. And inference servers that load the model weights into GPU memory and generate the answer token by token. The answer then travels back through the same path to your code.

### 1.2 Why does it exist?

A single GPU server can run only a limited number of generations at the same time and it can fail at any moment. A provider serving millions of developers needs to check keys and bill usage for every call. It needs to stop one noisy customer from slowing everyone else down. It needs to spread work across thousands of GPUs in several data centres and keep working when some of them go down.

Each of these jobs is handled by its own layer. That separation lets the provider scale or fix one layer without touching the others.

### 1.3 Why should you learn it?

Once you know the layers you can read API behaviour instead of guessing. A 401 error means the gateway rejected your key and the model never saw your prompt. A 429 means you hit your own limit. A 500 or an overloaded error means the serving layer had a problem and a retry will often work. Latency that changes from call to call is usually queueing and batching on shared GPUs and not a bug in your code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A large restaurant does not have one person doing everything it has a host managing seating servers taking orders and a kitchen actually preparing food each a distinct layer working together. An LLM API's architecture works the same way with distinct layers each handling a specific responsibility.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer assumed a single server handled every API request and was confused by occasional inconsistent latency. Understanding the layered architecture including load balancing across many servers explained the behavior clearly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> What is an LLM API covered in the previous lesson introduced the basic request-response idea. This lesson explains the real layered system actually making that simple interaction possible at massive scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| API gateway | The entry point that checks the API key and applies rate limits and validates the request shape |
| Load balancer | A component that spreads incoming requests across many healthy servers |
| Router or scheduler | Decides which model deployment and region should serve a request based on the model name and current load |
| Request queue | Holds requests for a short time when all GPUs are busy instead of rejecting them straight away |
| Model serving cluster | The group of GPU machines that load the model weights and actually generate tokens |
| Continuous batching | A serving technique where many users' requests share the same GPU step so the hardware stays busy |
| Request ID | A unique ID the provider attaches to every response so support teams can trace that exact call through the layers |

### 3.2 Fundamental principles

A single server assumption imagines one machine handling everything simply. Real API architecture instead is a layered system of gateway routing and serving.

![A single server assumption imagining one machine handling everything simply compared with real API architecture being a layered system of gateway routing and serving](../images/api-architecture/1785909779251-781919847.png)

*This comparison shows exactly why a real production LLM API is far more sophisticated than a single server processing requests directly.*

### 3.3 Important components

- An API gateway that authenticates the key and applies rate limits and rejects malformed requests early.
- A load balancer and router that pick a healthy server group for the requested model.
- A request queue that absorbs short traffic spikes.
- A model serving cluster of GPU machines that runs the model with batching.
- Metering and logging that count input and output tokens for billing and attach a request ID to every call.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Your code sends an HTTPS request with the API key in a header and a JSON body.
> - The gateway checks the key and your rate limits and validates the JSON. Bad requests stop here with a 4xx error.
> - The router picks a deployment of the requested model in a suitable region.
> - The request waits in a queue if every GPU is busy.
> - An inference server tokenizes the prompt and runs the model in a batch with other requests and generates output tokens.
> - Tokens are counted for billing and the response flows back to you either all at once or streamed token by token.

### 4.2 Internal processing

Most of the work in the first layers is cheap. Checking a key or counting requests takes microseconds. The expensive part is the serving layer where the model reads your whole prompt and then generates one token at a time. That is why a long prompt or a long answer costs more and takes longer while a rejected request costs nothing.

![Request arriving at the API gateway gateway authenticating and applying rate limits request routed to the appropriate model serving cluster response flowing back through the layered path](../images/api-architecture/1785909780826-381969414.png)

*This flow is exactly what happens behind the scenes for every single LLM API request even though it appears as one simple call to the developer.*

### 4.3 Data flow

Data moves in two directions. On the way in it is your JSON request with the model name and messages and settings like max output tokens. On the way out it is the generated text plus metadata such as token usage and a finish reason. Response headers carry a request ID and often your remaining rate limit.

![Common layers in an LLM API architecture including an API gateway handling auth and routing a load balancer distributing requests and a model serving cluster running the actual model](../images/api-architecture/1785909782429-340267658.png)

*Understanding these layers together is exactly what demystifies how a real production-grade LLM API actually operates.*

### 4.4 Which layer an error comes from

The HTTP status code tells you where in the path a request stopped. These codes are used by both the OpenAI and Anthropic APIs.

| Status code | Meaning | Layer | What to do |
|---|---|---|---|
| 400 | The request body is invalid | Gateway validation | Fix the request. Retrying will not help |
| 401 | The API key is missing or wrong | Gateway authentication | Check the key and the environment variable |
| 403 | The key is not allowed to use this resource | Gateway authorization | Check project permissions or region support |
| 404 | The model or endpoint does not exist | Router | Check the model name |
| 429 | Rate limit or quota exceeded | Gateway limits | Wait and retry with backoff or reduce traffic |
| 500 | Unexpected error inside the provider | Serving layer | Retry after a short delay |
| 503 or 529 | The service is temporarily overloaded. Anthropic uses 529 for this | Serving layer | Retry with backoff or fall back to another model |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Millions of requests from many different applications get handled by a layered architecture managing auth routing and load distribution. Model serving clusters process requests at massive scale returning reliable consistent responses across all requests.

![Millions of requests from many different applications layered architecture handling auth routing and load distribution model serving clusters processing at massive scale reliable consistent responses returned](../images/api-architecture/1785909784029-122961660.png)

*This end-to-end view is exactly how a real LLM API provider serves millions of requests reliably every single day.*

### 5.2 Component interaction

- The next lesson covers authentication proving who is making a given request.
- This connects directly to what is an LLM API covered in the previous lesson going deeper into the internal structure behind that basic concept.
- It also connects to rate limiting covered later in this module one of the specific responsibilities of the API gateway layer.

### 5.3 Scalability considerations

The layers scale independently. Gateways are light and easy to add. GPU capacity is the scarce resource so providers squeeze as much as possible out of each GPU using continuous batching. Many requests share one forward pass of the model.

Batching is also why latency varies. When a GPU is busy your request may wait in the queue or share the GPU with more requests so the time to first token and the tokens per second change with overall traffic. Providers add more serving capacity and more regions as demand grows without redesigning the gateway.

### 5.4 Where it fits in production

Every major LLM API provider implements this kind of layered architecture even though a developer typically only ever interacts with the simple single-endpoint interface on top of it.

---

## 6. Examples

### 6.1 Beginner example

Send the same short prompt ten times and note the time each call takes. You will see the numbers move up and down even though the prompt is identical. Nothing is wrong with your code. Each call landed on a different server with a different amount of queued and batched work.

### 6.2 Intermediate example

Every response from the OpenAI API carries headers added by the gateway layer. The Python SDK lets you read them with with_raw_response. The code below needs a real OPENAI_API_KEY so it is shown here without output.

```python
from openai import OpenAI, APIStatusError

client = OpenAI()

try:
    raw = client.chat.completions.with_raw_response.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": "Say hello in Hindi"}],
    )
    print("request id:", raw.headers.get("x-request-id"))
    print("requests left:", raw.headers.get("x-ratelimit-remaining-requests"))
    print("tokens left:", raw.headers.get("x-ratelimit-remaining-tokens"))
    completion = raw.parse()
    print(completion.choices[0].message.content)
except APIStatusError as e:
    print("failed with status", e.status_code, "request id", e.request_id)
```

The request ID is what you quote to provider support when a call fails. The rate limit headers show how much of your per minute budget is left before the gateway starts returning 429. A failed call raises APIStatusError and its status_code tells you which layer refused it as shown in the table in section 4.4.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A major LLM API provider routes incoming requests through gateways and load balancers in several regions and spreads traffic across many model serving clusters. When one region is short of GPUs the router can send traffic elsewhere and the developer only notices a slightly different latency.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified simulation of the layered request flow. The gateway checks the key and a per minute request limit and validates the body. The router picks GPU nodes in turn. The serving layer produces a fake answer. Every function returns an HTTP style status code so you can see which layer stopped a request.

```python
import itertools

VALID_KEYS = {"sk-team-a"}
REQUESTS_PER_MINUTE = 2
used_this_minute = {}
servers = itertools.cycle(["gpu-node-1", "gpu-node-2"])


def gateway_layer(request):
    key = request.get("api_key")
    if key not in VALID_KEYS:
        return {"status": 401, "error": "authentication_error"}
    used_this_minute[key] = used_this_minute.get(key, 0) + 1
    if used_this_minute[key] > REQUESTS_PER_MINUTE:
        return {"status": 429, "error": "rate_limit_error"}
    if not request.get("prompt"):
        return {"status": 400, "error": "invalid_request_error"}
    return {"status": 200, "prompt": request["prompt"]}


def router_layer(gateway_result):
    if gateway_result["status"] != 200:
        return gateway_result
    return {**gateway_result, "server": next(servers)}


def serving_layer(routed_result):
    if routed_result["status"] != 200:
        return routed_result
    words = routed_result["prompt"].split()
    return {"status": 200, "server": routed_result["server"], "output": f"Answer about {words[-1]}"}


def call_api(request):
    return serving_layer(router_layer(gateway_layer(request)))


if __name__ == "__main__":
    calls = [
        {"api_key": "sk-wrong", "prompt": "Explain tokens"},
        {"api_key": "sk-team-a", "prompt": "Explain tokens"},
        {"api_key": "sk-team-a", "prompt": "Explain embeddings"},
        {"api_key": "sk-team-a", "prompt": "Explain batching"},
    ]
    for call in calls:
        result = call_api(call)
        print(result["status"], result.get("server", "-"), result.get("output", result.get("error")))
```

Output:

```text
401 - authentication_error
200 gpu-node-1 Answer about tokens
200 gpu-node-2 Answer about embeddings
429 - rate_limit_error
```

### 7.2 Code explanation

- gateway_layer returns 401 for an unknown key and 429 once a key goes over REQUESTS_PER_MINUTE and 400 for an empty prompt. None of these requests reach a GPU.
- router_layer uses itertools.cycle to pick gpu-node-1 and gpu-node-2 in turn. This is round robin load balancing. Real routers also look at current load and region.
- serving_layer stands in for the model. In a real system this is the slow and costly step.
- The fourth call is rejected with 429 because the key already used its two requests for this minute. The real gateway behaves the same way.

### 7.3 Best coding practices

- Handle errors at each layer explicitly since a real API can fail at any point in this layered path.
- Understand this architecture conceptually to better interpret error messages and latency behavior in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs covered later in this module hide this layered path behind a simple client and add retries and timeouts on top.
- API gateway tools like Kong or AWS API Gateway are used to build the gateway layer for your own services.
- LiteLLM Proxy is an open source LLM gateway you can run yourself. It gives your team virtual keys and budgets and rate limits and load balances across several model deployments.

### 8.2 Frameworks

Model serving frameworks like vLLM and TGI sit at the model serving layer of this architecture. They implement continuous batching and are covered in Module 16 Open Source Model APIs of this course.

### 8.3 Tools

Observability tools covered later in this category help monitor behavior across each layer of a real API architecture.

### 8.4 When to use each

Understanding API architecture is most directly useful when debugging unexpected latency errors or rate limiting behavior in a production application.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A layered architecture makes an LLM API reliable and scalable even under massive real-world traffic.
- Understanding this architecture helps developers debug real-world API behavior more effectively.

### 9.2 Drawbacks

- This complexity is largely hidden from a developer making some behavior like variable latency occasionally confusing without this background.
- A failure at any layer can affect an application even when the actual model itself is functioning correctly.

### 9.3 Trade-offs

This layered architecture trades some hidden complexity for the reliability and massive scale a real production LLM API needs to deliver.

### 9.4 Common mistakes

- Assuming inconsistent latency indicates a bug in application code when it may simply reflect normal load balancing behavior.
- Not distinguishing between a gateway-level error like a rate limit and a genuine model-level failure when debugging.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice implements robust layered API architectures for any service expected to handle significant real-world traffic reliably.

### 10.2 Optimization techniques

Design applications to handle transient failures gracefully since any layer of a real API architecture can occasionally experience temporary issues.

### 10.3 Performance recommendations

Monitor latency and error patterns over time since understanding this architecture helps distinguish normal variation from a genuine problem.

---

## 11. Real Company Usage

### 11.1 Google

Google serves Gemini through two front doors. The Gemini Developer API uses a simple API key while Vertex AI uses Google Cloud credentials and regional endpoints. Both sit in front of the same family of models which shows how one serving layer can have more than one gateway.

### 11.2 OpenAI

OpenAI attaches an x-request-id header and rate limit headers such as x-ratelimit-remaining-requests and x-ratelimit-remaining-tokens to API responses. These come from the gateway layer that meters every call before the model runs.

### 11.3 Meta

Meta releases Llama model weights openly so the same model is served by many providers such as Amazon Bedrock and Microsoft Azure and Groq and Together AI. Each provider puts its own gateway and serving stack in front of the same weights which is why speed and price differ between them.

### 11.4 Anthropic

Anthropic's Claude API returns a request-id header and anthropic-ratelimit headers. It uses 429 when you exceed your own limits and a separate 529 overloaded_error when the serving layer is temporarily short of capacity. That clean split maps directly onto the gateway and serving layers.

### 11.5 Amazon

Amazon Bedrock puts one API in front of models from many providers. Its cross-region inference profiles let the router send a request to another AWS region when the local one is busy.

### 11.6 Microsoft

Azure OpenAI lets customers choose deployment types such as Standard and Global Standard and Provisioned Throughput. Provisioned Throughput reserves dedicated model capacity for one customer while the other types share capacity.

### 11.7 Production architecture

A typical production LLM API implements gateway load balancing and model serving layers each handling a distinct responsibility for reliability at scale.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small simulated layered API pipeline modeling gateway load balancing and model serving as distinct functions.

### 12.2 Step-by-step implementation

1. Implement a simplified gateway function handling authentication.
2. Implement a simplified load balancing function selecting a server.
3. Implement a simplified model serving function generating a response.
4. Chain all three together and test with both valid and invalid requests.

### 12.3 Production-ready approach

A production-ready approach understands each architectural layer conceptually handles errors gracefully at every stage and monitors behavior across the full request path.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating every API error the same way when a gateway-level authentication error needs a very different fix than a model-level generation failure.

### 13.2 Debugging techniques

When debugging an API issue check the specific error code and message that usually indicate exactly which architectural layer the problem occurred at.

### 13.3 Monitoring

Monitor latency error rate and rate limit occurrences separately since each reflects a different layer of the underlying architecture.

### 13.4 Logging

Log the full error response from a failed API call including status codes to help pinpoint exactly where in the architecture a failure occurred.

### 13.5 Security

Understand that authentication happens at the gateway layer making API key security covered later in this module foundational to the whole architecture's integrity.

### 13.6 Cost optimization

Understanding this architecture helps interpret cost and usage patterns since billing typically reflects actual model serving usage rather than gateway or routing overhead.

---

## 14. Summary

### 14.1 Key takeaways

- A real LLM API is built on a layered architecture including a gateway load balancer and model serving cluster.
- This layered design enables reliability and massive scale even though it is largely hidden from the developer.
- Understanding this architecture helps debug real-world latency errors and rate limiting behavior.

### 14.2 Important points to remember

- Distinguish between gateway-level and model-level errors when debugging.
- Expect and handle some natural variability in latency reflecting real load balancing.
- The next lesson covers authentication proving who is making a given request.

### 14.3 Quick revision

A real LLM API is built on a layered architecture including a gateway load balancer and model serving cluster enabling reliability and scale even though it is largely hidden from the developer. The next lesson covers authentication proving who is making a given request.

