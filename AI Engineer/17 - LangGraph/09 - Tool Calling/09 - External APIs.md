# External APIs

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/external-apis

Custom Tools covered wrapping your own internal logic. This final topic of the module covers a very common case. A tool that makes a network call to a third-party API such as a weather service or a payment gateway or a search engine.

It pulls together Tool Execution and Tool Errors from this module and Module 3's Retry Node. A network call can time out or be rate limited or return an unexpected response. An in-process function rarely fails in these ways so the tool has to be built for them.

![A tool function making a real HTTP request returning the external service's response](../images/external-apis/1786085487265-44188590.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's weather tool worked in development but failed now and then in production when the weather API took too long to answer. The tool had no timeout so some agent runs hung for minutes. The team set a timeout and retried only on timeouts and 5xx errors. A bad city name still went straight back to the model as a clear message.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A tool that calls an external API depends on someone else's service. Timeouts and rate limits and outages and changed response formats are all outside your control. Without care one slow API can hang or crash the whole agent run.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An external API tool needs a timeout and retries for temporary failures and clear errors for permanent ones. It also needs safe handling of API keys. These turn a fragile demo into a tool you can run in production.

---

## 2. Core Concepts

### 2.1 A tool wrapping a real HTTP call

An external API tool is a plain Python function that uses an HTTP library such as httpx or requests to call the service and turn the response into a short string for the model. Reuse one client object so connections are kept open between calls instead of opening a new connection every time.

### 2.2 Network calls fail differently

Network failures come in two kinds. Temporary ones such as a timeout or a dropped connection or HTTP 429 or a 5xx error may succeed on a second try. Permanent ones such as HTTP 400 or 401 or 404 will fail again however many times you retry. Treat them differently.

### 2.3 Combining retries with tool error handling

Retry temporary failures inside the tool with a short exponential backoff and respect the Retry-After header when the API sends one. Do not retry permanent failures. Turn them into a clear ToolException so the model can fix its input or explain the problem as covered in Tool Errors. LangGraph also offers a node-level retry_policy from Module 3's Retry Node but that reruns every tool call in the node so retrying inside the tool is more precise.

### 2.4 Managing API credentials securely

Just like the model providers in Module 7 an API key belongs in an environment variable or a secrets manager and never in the code. Never pass the key as a tool argument because the model would see it. Keep it out of error messages that go back to the model.

| Failure Mode | Example | Handling Approach |
|---|---|---|
| Temporary network problem | Timeout or connection reset | Retry with backoff inside the tool |
| Rate limit | HTTP 429 | Wait for Retry-After then retry |
| Server error | HTTP 500 or 503 | Retry a few times then raise a clear ToolException |
| Bad input | HTTP 404 for an unknown city | No retry. Raise a ToolException so the model can fix it |
| Bad credentials | HTTP 401 | No retry. Let it raise and alert the team |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a resilient external API tool**
> 
> - Create one HTTP client with a base URL and a timeout and the API key from an environment variable.
> - Make the request inside the tool function.
> - Retry only temporary failures with backoff.
> - Raise a clear ToolException for bad input or for a service that stays down.
> - Return a short readable string with only the fields the model needs.

![Network calls failing through a timeout a rate limit or a bad response](../images/external-apis/1786085489436-348737141.png)

---

## 4. Architecture & System Design

### 4.1 Combining patterns from across this course

A good external API tool combines custom tool design with timeouts and retries and error messages the model can act on. Return only the fields the model needs. A full JSON response wastes tokens and can carry text from an outside source straight into the prompt.

![Custom tool design combined with retry logic and error handling for the model to see](../images/external-apis/1786085491143-37343902.png)

---

## 5. Examples

### 5.1 A simple example

A minimal weather tool built on an httpx.Client with a base URL and a timeout. The example uses httpx.MockTransport so it runs offline. In real code you leave out the transport argument and the client talks to the real API.

```python
import httpx
from langchain_core.tools import tool

def fake_weather_api(request: httpx.Request) -> httpx.Response:
    city = request.url.params["city"]
    return httpx.Response(200, json={"city": city, "description": "Haze", "temp_c": 31})

client = httpx.Client(
    base_url="https://api.example-weather.com",
    timeout=5.0,
    transport=httpx.MockTransport(fake_weather_api),
)

@tool
def get_current_weather(city: str) -> str:
    """Get the current weather for a city such as Delhi or Pune."""
    response = client.get("/v1/current", params={"city": city})
    response.raise_for_status()
    data = response.json()
    return f"{data['city']}: {data['description']} and {data['temp_c']} C"

print(get_current_weather.invoke({"city": "Delhi"}))

```

```text
Delhi: Haze and 31 C
```

### 5.2 A slightly bigger example

The same tool with retries. The fake API returns 503 twice and then succeeds. Only status codes 429 and 5xx and network errors are retried. A 404 is turned into a clear ToolException without any retry.

```python
import time
import httpx
from langchain_core.tools import tool, ToolException

attempts = {"count": 0}

def flaky_weather_api(request: httpx.Request) -> httpx.Response:
    attempts["count"] += 1
    if attempts["count"] < 3:
        return httpx.Response(503, json={"error": "service busy"})
    return httpx.Response(200, json={"description": "Clear", "temp_c": 24})

client = httpx.Client(
    base_url="https://api.example-weather.com",
    timeout=5.0,
    transport=httpx.MockTransport(flaky_weather_api),
)
BASE_WAIT = 0.1

RETRY_STATUS = {429, 500, 502, 503, 504}

def get_with_retry(path: str, params: dict, max_attempts: int = 3) -> httpx.Response:
    for attempt in range(1, max_attempts + 1):
        wait = BASE_WAIT * 2 ** attempt
        try:
            response = client.get(path, params=params)
        except httpx.TransportError as e:
            problem = f"unreachable ({type(e).__name__})"
        else:
            if response.status_code not in RETRY_STATUS:
                return response
            problem = f"busy (HTTP {response.status_code})"
            retry_after = response.headers.get("Retry-After", "")
            if retry_after.isdigit():
                wait = int(retry_after)
        if attempt < max_attempts:
            print(f"attempt {attempt} {problem}, retrying in {wait:.1f}s")
            time.sleep(wait)
    raise ToolException(f"Weather service {problem} after {max_attempts} attempts. Try again later.")

@tool
def get_current_weather(city: str) -> str:
    """Get the current weather for a city such as Delhi or Pune.
    Use this whenever a user asks about current weather conditions."""
    response = get_with_retry("/v1/current", {"city": city})
    if response.status_code == 404:
        raise ToolException(f"Unknown city '{city}'. Ask the user to check the spelling.")
    response.raise_for_status()
    data = response.json()
    return f"{city}: {data['description']} and {data['temp_c']} C"

print(get_current_weather.invoke({"city": "Bengaluru"}))
print("HTTP calls made:", attempts["count"])

```

```text
attempt 1 busy (HTTP 503), retrying in 0.2s
attempt 2 busy (HTTP 503), retrying in 0.4s
Bengaluru: Clear and 24 C
HTTP calls made: 3
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A shipment tracking agent could call a courier's tracking API this way. Timeouts and 5xx errors are retried inside the tool. An unknown tracking number comes back as a clear message so the model asks the user to check it. A 401 from an expired key is not shown to the model and pages the team instead.

---

## 6. Code Implementation

A production-shaped weather tool. The API key comes from the WEATHER_API_KEY environment variable. The connect timeout is shorter than the read timeout. The tool retries temporary failures and honours Retry-After and raises clear ToolExceptions for an unknown city or a service that stays down. The URL is a placeholder so swap in your provider's real endpoint and field names.

```python
import os
import time
import httpx
from langchain_core.tools import tool, ToolException

client = httpx.Client(
    base_url="https://api.example-weather.com",
    headers={"Authorization": f"Bearer {os.environ['WEATHER_API_KEY']}"},
    timeout=httpx.Timeout(5.0, connect=2.0),
)
BASE_WAIT = 0.5

RETRY_STATUS = {429, 500, 502, 503, 504}

def get_with_retry(path: str, params: dict, max_attempts: int = 3) -> httpx.Response:
    for attempt in range(1, max_attempts + 1):
        wait = BASE_WAIT * 2 ** attempt
        try:
            response = client.get(path, params=params)
        except httpx.TransportError as e:
            problem = f"unreachable ({type(e).__name__})"
        else:
            if response.status_code not in RETRY_STATUS:
                return response
            problem = f"busy (HTTP {response.status_code})"
            retry_after = response.headers.get("Retry-After", "")
            if retry_after.isdigit():
                wait = int(retry_after)
        if attempt < max_attempts:
            time.sleep(wait)
    raise ToolException(f"Weather service {problem} after {max_attempts} attempts. Try again later.")

@tool
def get_current_weather(city: str) -> str:
    """Get the current weather for a city such as Delhi or Pune.
    Use this whenever a user asks about current weather conditions."""
    response = get_with_retry("/v1/current", {"city": city})
    if response.status_code == 404:
        raise ToolException(f"Unknown city '{city}'. Ask the user to check the spelling.")
    response.raise_for_status()
    data = response.json()
    return f"{city}: {data['description']} and {data['temp_c']} C"

```

To try it offline set WEATHER_API_KEY to any value and add a transport=httpx.MockTransport(...) argument to the client as in section 5. Mumbai returns a result. A 404 gives Unknown city 'Atlantis'. Ask the user to check the spelling. Three 503 replies give Weather service busy (HTTP 503) after 3 attempts. Try again later.

---

## 7. Libraries & Ecosystem

- httpx which offers sync and async clients and timeouts and MockTransport for tests. requests is also common for sync code.
- ToolException from langchain_core.tools for errors the model should read.
- ToolNode with handle_tool_errors=(ToolException,) so only those errors reach the model.
- tenacity if you prefer a ready-made retry decorator over a hand-written loop.
- Environment variables or a secrets manager for API keys as with every provider in Module 7.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives an agent live data and real actions in the outside world.
- Retries inside the tool hide brief network problems from the model and the user.
- Works with any service that offers an HTTP API.

### 8.2 Limitations

- Depends on a third party's uptime and rate limits and pricing.
- Adds network latency to every tool call.
- Retries add more waiting time so keep attempts and backoff small.
- Response text from an outside API is untrusted and can contain prompt injection so pass only the fields you need.

### 8.3 Alternatives to consider

If the data already lives in your own systems use a custom tool from the previous topic with no network hop. For async graphs use httpx.AsyncClient with async def tools so slow calls do not block other work. For node-level retries and timeouts across a whole graph see Module 20 Error Handling.

---

## 9. Best Practices

- Always set a timeout on every external call.
- Retry only temporary failures and use exponential backoff.
- Keep API keys in environment variables and never in tool arguments or error text.
- Return a short summary string not the raw JSON response.
- Reuse one client per service instead of creating a new one on each call.

---

## 10. Real Company Usage

Agents that work with weather or payments or shipping or search call outside APIs through tools like these. Provider SDKs such as Razorpay and Stripe and many HTTP clients have their own timeout and retry settings so check them before adding your own loop.

Teams track error rates and latency for each external dependency because an outage at a provider directly breaks the agent.

Rate limits and API costs are tracked next to model costs from Module 7. A single agent run can call the same tool many times.

---

## 11. Hands-on Project

Here is a full graph with an exchange rate tool. The fake rate API fails once with 503 and the tool retries on its own. An unsupported pair returns 404 and the model gets a clear ToolException. The tool part runs offline and the model part needs an OPENAI_API_KEY.

```python
import time
import httpx
from langchain_core.tools import tool, ToolException
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

SAMPLE_RATES = {"USD-INR": 88.40, "EUR-INR": 102.75}
calls = {"count": 0}

def fake_rate_api(request: httpx.Request) -> httpx.Response:
    calls["count"] += 1
    if calls["count"] == 1:
        return httpx.Response(503)
    pair = request.url.params["pair"]
    if pair not in SAMPLE_RATES:
        return httpx.Response(404)
    return httpx.Response(200, json={"pair": pair, "rate": SAMPLE_RATES[pair]})

client = httpx.Client(
    base_url="https://api.example-rates.com",
    timeout=5.0,
    transport=httpx.MockTransport(fake_rate_api),
)

def get_with_retry(path: str, params: dict, max_attempts: int = 3) -> httpx.Response:
    for attempt in range(1, max_attempts + 1):
        try:
            response = client.get(path, params=params)
            if response.status_code not in {429, 500, 502, 503, 504}:
                return response
        except httpx.TransportError:
            pass
        if attempt < max_attempts:
            time.sleep(0.2 * 2 ** attempt)
    raise ToolException("The exchange rate service is down. Tell the user to try again later.")

@tool
def get_exchange_rate(currency_pair: str) -> str:
    """Get the exchange rate for a currency pair written like USD-INR.
    Use this whenever a user asks about currency conversion rates."""
    response = get_with_retry("/v1/rate", {"pair": currency_pair.upper()})
    if response.status_code == 404:
        raise ToolException(f"Unsupported currency pair '{currency_pair}'. Supported pairs are USD-INR and EUR-INR.")
    response.raise_for_status()
    data = response.json()
    return f"1 {data['pair'][:3]} = {data['rate']} {data['pair'][4:]}"

tools = [get_exchange_rate]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools, handle_tool_errors=(ToolException,)))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

for question in ["What is the USD to INR exchange rate?", "What is the GBP to JPY rate?"]:
    result = graph.invoke({"messages": [("human", question)]})
    tool_reply = [m for m in result["messages"] if m.type == "tool"][0]
    print(question)
    print("  tool:", tool_reply.status, "->", tool_reply.content)
    print("  answer:", result["messages"][-1].content)
print("HTTP calls made:", calls["count"])

```

```text
What is the USD to INR exchange rate?
  tool: success -> 1 USD = 88.4 INR
  answer: 1 US dollar is about 88.4 Indian rupees.
What is the GBP to JPY rate?
  tool: error -> Error: ToolException("Unsupported currency pair 'GBP-JPY'. Supported pairs are USD-INR and EUR-INR.")
 Please fix your mistakes.
  answer: Sorry. I can only look up USD-INR and EUR-INR right now.
HTTP calls made: 3
```

The tool lines are exact and the answers come from the model so their wording will vary. The first question needed two HTTP calls because the first got a 503 and the retry succeeded. The model never saw that failure. The second question shows a permanent error reaching the model as a ToolMessage with status error. The rates are sample data.

---

## 12. Production Tips & Debugging

- Set an explicit timeout on every call and log how long each call takes.
- Log the status code and attempt number for every retry.
- Mock the API with httpx.MockTransport in tests so failures can be tested without the network.
- Watch rate limits and cost for each external API.

> **Common mistake**
> 
> Retrying every error the same way. Retrying a 401 or 404 only wastes time and can hit rate limits faster. Another mistake is calling an API with no timeout at all which can leave the whole graph waiting for minutes.

---

## 13. Summary

A tool that calls an external API needs a timeout and retries for temporary failures and clear errors for permanent ones and safe handling of API keys.

- Store keys in environment variables and keep them away from the model.
- Monitor reliability and cost because the agent depends on the outside service.
- This completes the Tool Calling module. The next module Memory covers how an agent keeps and recalls information across turns and sessions.

