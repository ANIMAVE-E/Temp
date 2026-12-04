# Lazy Loading

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/lazy-loading

Every earlier topic in this module optimized a graph while it runs. Lazy Loading closes Module 27 by optimizing what happens before a request even arrives. Instead of building every expensive resource when the service starts it waits until a request actually needs one. Typical examples are Module 18's embedding model and the client connections behind rarely used Module 9 tools.

A service that loads everything at startup pays for every resource on every start. That includes resources a given deployment never calls. The cost shows up as slow container starts and slow serverless cold starts and memory held by things nobody uses. Lazy loading moves that cost to the first request that really needs the resource and pays it only once.

![Lazy Loading defers expensive setup until genuinely needed faster startup no wasted initialization](../images/lazy-loading/1786095341404-297012197.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent graph had grown to a dozen Module 9 tools. Each tool opened a client to a different external service at import time: a payments API and a CRM and a shipment tracker and so on. Most customers used only two or three of them. Every restart opened all twelve connections and loaded a local embedding model too. Startup took close to a minute. Switching each client to lazy initialization meant a restart only imported code. Each client was created on its first real call and startup dropped to a few seconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Eager initialization makes startup time and memory grow with every resource the code knows about rather than with the resources that traffic actually uses. On autoscaling or serverless platforms new instances start all the time so slow startup turns directly into slow responses for the users who hit a cold instance.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Lazy loading builds an expensive object the first time it is needed and then caches it for every later call. It is the right default for heavy resources that only some requests use. Resources that every request needs should still be loaded at startup.

---

## 2. Core Concepts

### 2.1 Deferred initialization on first use

A lazy accessor is a small function that checks whether the resource already exists. If it does not exist the function builds it and stores it. Every later call returns the stored object. functools.cache and functools.lru_cache(maxsize=1) turn any zero argument factory function into such an accessor in one line.

### 2.2 Lazy tool clients exactly Module 9

A tool function should not open its client at module import time. It should call an accessor that creates the client on first use. The graph can then register all twelve tools with ToolNode from Module 9 while only the tools that are actually called ever open a connection.

### 2.3 Lazy embedding models exactly Module 18

Heavy Python libraries are a hidden startup cost. Importing torch alone takes close to a second on a laptop and a sentence-transformers model must also load its weights from disk. Moving both the import and the model load inside the accessor means a request path that never touches RAG never pays for them.

### 2.4 The tradeoff first-call latency

Lazy loading does not remove work. It moves it. The first request that needs the resource pays the full setup time. For a resource used by almost every request this only makes one unlucky user slower. In that case load it at startup or warm it up right after startup instead.

### 2.5 Thread safety of lazy accessors

LangGraph servers handle many requests at once. A plain if value is None check can let two threads build the same client. functools.lru_cache keeps its cache safe but the Python docs say the wrapped function may still be called more than once when two threads miss at the same time. For a resource that must be built exactly once use a lock with a second check inside it as shown in section 6.

| Loading style | Best fit | Cost |
|---|---|---|
| Eager at startup | A resource every request needs such as the main chat model client | Slower start and memory used even when idle |
| Lazy on first use | A resource only some requests need such as a rarely used tool client | First call that needs it is slower |
| Lazy plus warm up after start | A heavy resource most requests need on a long running server | Startup stays fast and the first user usually does not wait |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow lazily loading an expensive resource**
> 
> - Measure startup with python -X importtime and a timer around client creation to find what is slow.
> - Pick resources that are heavy and used by only some requests.
> - Wrap each one in an accessor that builds it on first call and caches it.
> - Move heavy imports inside that accessor too.
> - Make the accessor safe when several threads or async tasks hit it at once.
> - Check that startup time dropped and that the first call cost is acceptable.

### 3.2 Finding what is slow at startup

Run python -X importtime -c "import your_app" to see the time each import takes. On a typical machine import torch alone shows up at several hundred milliseconds. Time the creation of each client and model separately. Only the heavy items that some requests skip are worth making lazy.

![Eager loading everything at startup causing a slow start with wasted work versus lazy loading only when genuinely called](../images/lazy-loading/1786095343748-339289539.png)

---

## 4. Architecture & System Design

### 4.1 Startup cost shifted to first genuine use

The total setup work stays the same. What changes is when it happens and who pays for it. Eager loading charges every instance at startup. Lazy loading charges only the first request on each instance that needs a given resource. On a long running server that cost is paid once per process. On serverless it is paid once per cold start.

---

## 5. Examples

### 5.1 A simple example

Moving a heavy import inside the function that needs it. sys.modules shows whether torch has been imported yet.

```python
import sys

def embed_with_torch(values: list[float]) -> float:
    import torch
    return float(torch.tensor(values).mean())

print("torch loaded at startup:", "torch" in sys.modules)
print("mean:", embed_with_torch([1.0, 2.0, 3.0]))
print("torch loaded after first use:", "torch" in sys.modules)
```

Output:

```text
torch loaded at startup: False
mean: 2.0
torch loaded after first use: True
```

### 5.2 A slightly bigger example

A registry of tool clients where each client is created only when its tool is first called. Three clients are defined but only the weather client is ever built.

```python
from functools import cache

created = []

class WeatherClient:
    def __init__(self):
        created.append("weather")
    def forecast(self, city: str) -> str:
        return f"{city}: 31C and humid"

class GSTClient:
    def __init__(self):
        created.append("gst")
    def lookup(self, gstin: str) -> str:
        return f"{gstin}: active"

class TrainClient:
    def __init__(self):
        created.append("train")
    def status(self, number: str) -> str:
        return f"{number}: on time"

@cache
def weather_client() -> WeatherClient:
    return WeatherClient()

@cache
def gst_client() -> GSTClient:
    return GSTClient()

@cache
def train_client() -> TrainClient:
    return TrainClient()

def get_weather(city: str) -> str:
    return weather_client().forecast(city)

def check_gst(gstin: str) -> str:
    return gst_client().lookup(gstin)

def train_status(number: str) -> str:
    return train_client().status(number)

print("clients at startup:", created)
print(get_weather("Chennai"))
print(get_weather("Mumbai"))
print("clients after two weather calls:", created)
```

Output:

```text
clients at startup: []
Chennai: 31C and humid
Mumbai: 31C and humid
clients after two weather calls: ['weather']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multi tenant agent platform ran each customer's agent as a serverless function. Every function bundled the same dozen tool integrations but a typical customer enabled only a few. Making the tool clients and the local reranker model lazy meant a cold start only paid for the integrations that the request actually used. Cold start time dropped noticeably for most customers while the rare request that used every tool behaved as before.

---

## 6. Code Implementation

The global variable pattern with an if check works for a single thread. A web server running a graph handles requests on several threads or async tasks at once so two requests can both see None and build the client twice. This version uses a lock with a second check inside it so the client is built exactly once even under concurrent first calls. The fake client sleeps for half a second to stand in for a slow connection.

```python
import threading
import time
from typing import Callable, Generic, TypeVar

T = TypeVar("T")

class Lazy(Generic[T]):
    def __init__(self, factory: Callable[[], T]):
        self._factory = factory
        self._value: T | None = None
        self._lock = threading.Lock()
        self.init_count = 0

    def get(self) -> T:
        if self._value is None:
            with self._lock:
                if self._value is None:
                    self.init_count += 1
                    self._value = self._factory()
        return self._value

class ExpensiveServiceClient:
    def __init__(self, api_key: str):
        time.sleep(0.5)
        self.api_key = api_key

    def query(self, text: str) -> str:
        return f"result for {text!r}"

client = Lazy(lambda: ExpensiveServiceClient(api_key="demo-key"))

def call_external_service(query: str) -> str:
    return client.get().query(query)

threads = [threading.Thread(target=call_external_service, args=(f"q{i}",)) for i in range(8)]
for t in threads:
    t.start()
for t in threads:
    t.join()
print("8 concurrent first calls, client built", client.init_count, "time")
print(call_external_service("pin code 560001"))
```

Output:

```text
8 concurrent first calls, client built 1 time
result for 'pin code 560001'
```

---

## 7. Libraries & Ecosystem

- functools.cache and functools.lru_cache(maxsize=1) give a lazy cached accessor in one line. The Python docs note that the wrapped function can run more than once if two threads miss the cache at the same time.
- functools.cached_property makes an attribute that is computed on first access and then stored on the instance.
- threading.Lock for thread safe one time initialization and asyncio.Lock for the same thing inside async nodes.
- python -X importtime prints how long each import takes and is the quickest way to find heavy imports worth deferring.
- Module 23's FastAPI lifespan handler is the place to warm up resources right after startup when you want fast starts without making the first user wait.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Startup gets much faster for services with many rarely used resources.
- Serverless cold starts from Module 24 get shorter because the init phase does less work.
- Memory is only used by resources that traffic actually needs.
- A broken or unreachable rarely used service no longer stops the whole app from starting.

### 8.2 Limitations

- The first call that needs a resource pays its full setup time and that request is slower.
- Configuration errors such as a wrong API key show up on first use instead of at startup unless you add a separate health check.
- A naive global variable check is not thread safe and can build the resource twice under load.
- For resources every request needs lazy loading only adds a slow first request and gives nothing back.

### 8.3 Alternatives to consider

For a resource every request depends on load it eagerly at startup. For a heavy resource most requests need on a long running server use lazy loading plus a warm up call in the startup hook. Keep pure lazy loading for resources that only some requests touch.

---

## 9. Best Practices

- Measure first. Use python -X importtime and timers around client creation before changing anything.
- Apply lazy loading to heavy resources that only some requests need and not to everything.
- Use a lock or functools.cache so that concurrent first calls build the resource only once.
- Validate configuration such as API keys at startup even when the client itself is created lazily.
- Warm up resources that most requests need right after startup so the first real user does not wait.

---

## 10. Real Company Usage

Hugging Face transformers uses a lazy module. Running import transformers does not import every model class. A class such as BertModel is only imported when your code first touches it. You can check this yourself: type(sys.modules['transformers']) is _LazyModule.

LangChain packages such as langchain_core.messages use a module level __getattr__ (PEP 562) so that names are only imported on first access. Python itself is adding explicit lazy imports through PEP 810 which was accepted for Python 3.15.

AWS Lambda runs the code outside your handler during the init phase of a cold start and reuses the result for later invocations on the same instance. AWS's guidance is to create SDK clients outside the handler so they are reused. Combining that reuse with lazy creation of rarely used clients keeps the init phase short.

---

## 11. Hands-on Project

Here is a runnable LangGraph graph where a fake embedding model takes one second to load. The model is only loaded the first time a request reaches the RAG path and later RAG requests reuse it from the cache. Replace FakeEmbeddingModel with a real SentenceTransformer to see the same effect with a real load time.

```python
import time
from functools import lru_cache
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class FakeEmbeddingModel:
    def __init__(self):
        print("Loading embedding model, this happens only once...")
        time.sleep(1)

    def embed(self, text: str) -> list[float]:
        return [len(text) / 100, text.count(" ") / 10]

@lru_cache(maxsize=1)
def get_embedding_model() -> FakeEmbeddingModel:
    return FakeEmbeddingModel()

class State(TypedDict):
    messages: Annotated[list, add]
    question: str
    needs_rag: bool

def respond(state: State) -> dict:
    if not state["needs_rag"]:
        return {"messages": [("assistant", "Answered directly, no RAG needed")]}
    vector = get_embedding_model().embed(state["question"])
    return {"messages": [("assistant", f"Answered with RAG using query vector {vector}")]}

builder = StateGraph(State)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile()

requests = [
    ("Hi there", False),
    ("What is the refund policy for UPI payments?", True),
    ("How many days does a refund take?", True),
]
for question, needs_rag in requests:
    start = time.perf_counter()
    result = graph.invoke({"messages": [], "question": question, "needs_rag": needs_rag})
    print(f"{time.perf_counter() - start:.1f}s  {result['messages'][-1][1]}")

print(get_embedding_model.cache_info())
```

Output:

```text
0.0s  Answered directly, no RAG needed
Loading embedding model, this happens only once...
1.0s  Answered with RAG using query vector [0.43, 0.7]
0.0s  Answered with RAG using query vector [0.33, 0.6]
CacheInfo(hits=1, misses=1, maxsize=1, currsize=1)
```

The request that does not need RAG finishes at once and never loads the model. The first RAG request pays the one second load. The second RAG request reuses the cached model. cache_info() confirms one miss and one hit.

---

## 12. Production Tips & Debugging

- Log when each lazy resource is created and how long it took so first call spikes are visible in Module 21's traces.
- If the first request after a deploy is always slow then add a warm up call for that resource in the startup hook.
- Check that lazy creation is thread safe when you run several workers or async tasks.
- Keep a readiness check that verifies credentials so a bad key fails the deploy instead of the first customer request.
- On Module 24's serverless deployments measure cold start time before and after the change.

> **Common mistake**
> 
> Making the main chat model client lazy when every single request uses it. Startup gets slightly faster but the first user on every new instance now waits for the client to be built and nothing else is gained.

---

## 13. Summary

Lazy loading defers expensive setup such as Module 18's embedding model or a Module 9 tool's client until a request actually needs it and then caches it. It cuts startup time and memory for resources that only some requests use.

- It moves setup cost from startup to the first call that needs the resource and pays it once per process.
- It must be thread safe and it should be paired with startup checks and warm ups where they matter.
- This closes Module 27 on Performance Optimization: caching and parallel execution and batch processing and prompt optimization and token reduction and graph optimization and lazy loading each target a different source of cost or latency.
- Module 28 begins next with Reflection Agent which assembles techniques from across the course into complete agent patterns.

