# Request Batching

*AI Engineer › Prompting & APIs › API Production Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/request-batching

This module focuses on API production concepts the practical engineering needed to run AI-powered APIs reliably at scale. This lesson starts with request batching grouping several small requests into one combined more efficient call.

![Several small requests arriving close together grouped by request batching into one combined call resulting in fewer round trips handled more efficiently](../images/request-batching/1785914441800-727052163.png)

*This is exactly what request batching does: grouping several small requests together into one more efficient combined call.*

---

## 1. Introduction

### 1.1 What is it?

Request batching groups several small similar requests arriving close together into one combined call. This reduces the number of separate round trips. For AI APIs it shows up in three places. Your own server can collect requests for a short window and send them together to an endpoint that accepts many inputs such as an embeddings endpoint. Providers offer offline batch APIs that take a file of thousands of requests and return results later at a lower price. Model servers such as vLLM batch requests on the GPU internally.

### 1.2 Why does it exist?

Request batching exists because sending many small requests separately adds overhead. Each call pays for network round trip time and TLS and request parsing and rate limit accounting. Many AI endpoints accept a list. One embeddings call with a hundred texts is far faster than a hundred calls with one text each and it uses a hundred times fewer requests against your requests per minute limit.

### 1.3 Why should you learn it?

This connects directly to the batch API covered in the OpenAI APIs module and batch embeddings covered in the Embeddings APIs module. This lesson turns that idea into a general production pattern you can build into your own backend. It is also the first lesson of the API Production Concepts module which covers what it takes to run AI features reliably at scale.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A delivery driver dropping off five packages on one route instead of driving back and forth for each one separately is far more efficient. Request batching applies that same grouping efficiency to API calls.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's document search app embedded every uploaded paragraph with its own API call. A 300 page PDF produced thousands of tiny requests that hit the requests per minute limit within seconds. Collecting paragraphs and sending them in batches of a hundred per call removed the rate limit errors and made indexing many times faster.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Many small requests arriving close together are common in real systems. Think of users typing into a semantic search box or a pipeline classifying lakhs of product titles overnight. Request batching is the general technique for handling that pattern efficiently. The right form depends on whether the caller needs the answer now or can wait.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch window | The short time period during which incoming requests are collected |
| Batch size | The number of individual requests grouped into one combined call |
| Response splitting | Returning each part of a combined response back to its original caller |
| Micro-batching | Online batching inside your server over a window of a few milliseconds |
| Offline batch API | A provider endpoint that takes a file of requests and returns results within hours at a discount |
| Continuous batching | GPU serving technique where new requests join a running batch between generation steps |

### 3.2 Fundamental principles

Sending requests one by one has each small request sent as its own separate call. Request batching instead groups several requests into one combined call. Batching only helps when the downstream endpoint can process many items in one call. Embeddings and moderation and classic ML prediction endpoints accept lists. A chat completion call handles one conversation so for chat you either use an offline batch API or let the model server batch internally.

![One by one having each small request sent as its own separate call compared with request batching grouping several requests into one combined call](../images/request-batching/1785914444468-874900991.png)

*This comparison shows exactly what makes request batching efficient: fewer combined calls instead of many small separate ones.*

### 3.3 Important components

- A batch window the short period requests are collected over before sending.
- A batch size limit capping how many requests are grouped together.
- A response splitting step returning each result back to the correct original caller.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect incoming requests over a short time window.
> - Group them together into a single combined request.
> - Send the batch and receive all responses together.
> - Split the combined response back to each original caller.

### 4.2 Internal processing

Each caller submits its item and waits on a future. A background worker takes the first item from a queue and keeps pulling more until the batch is full or the window expires. It sends the batch in one call. When the results come back it resolves each caller's future with its own result in the same order. If the call fails the error is passed to every caller in that batch so nobody waits forever.

![Collecting incoming requests over a short time window grouping them into a single combined request sending the batch and receiving all responses together splitting the combined response back to each original caller](../images/request-batching/1785914446394-733093127.png)

*This flow is exactly the practical process behind efficiently batching several small requests together.*

### 4.3 Data flow

Request batching considerations include the batch window which is how long to wait before sending a batch. The batch size limit caps the requests grouped together and must stay within the provider's limit on inputs and tokens per call. The latency trade-off matters because waiting to batch adds some delay to every request. Under heavy traffic batches fill instantly and the window is rarely reached.

![Request batching considerations including batch window how long to wait before sending a batch batch size limit the maximum requests grouped together and latency trade-off waiting to batch adds some delay](../images/request-batching/1785914448298-365755585.png)

*Recognizing these considerations together is exactly what a developer needs to implement request batching well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application receiving many small similar requests rapidly collects them over a short batching window. The combined batch is sent as a single efficient request and responses are split back to each original caller correctly.

![An application receiving many small similar requests rapidly requests collected over a short batching window combined batch sent as a single efficient request responses split back to each original caller correctly](../images/request-batching/1785914451154-345053404.png)

*This end-to-end view is exactly how request batching fits into a real application receiving many small similar requests.*

### 5.2 Component interaction

- The next lesson covers streaming which receives a response progressively as it is generated.
- This connects directly to the batch API covered in the OpenAI APIs module and batch embeddings covered in the Embeddings APIs module.
- It also connects to idempotency covered in the API Request & Response module since a retried batch must not create duplicate side effects.
- Async processing later in this module explains the asyncio ideas used in the code below in more depth.

### 5.3 Scalability considerations

A well-tuned batch window and size limit let request batching scale to high request volume without adding unacceptable latency to any individual request. At scale run one batcher per process and keep batch sizes within provider limits on inputs and total tokens. If one bad input can fail a whole batch then validate inputs before they enter the queue.

### 5.4 Where it fits in production

Production applications use micro-batching for embeddings and moderation and similar endpoints where many small requests arrive close together. Work that does not need an instant answer such as nightly evaluations or bulk classification goes to an offline batch API instead because it is usually priced at about half the normal rate.

---

## 6. Examples

### 6.1 Beginner example

Embedding a list of 500 FAQ answers for a search index. Instead of 500 calls you send five calls of 100 texts each. The embeddings endpoint accepts a list in the input field and returns one vector per text with an index that tells you which input it belongs to.

### 6.2 Intermediate example

Tuning a batch window for live search. With a 20 millisecond window and a batch size of 64 a quiet period adds at most 20 milliseconds of delay. A busy period fills batches long before the window ends. The code in section 7 shows exactly this pattern.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce company classifies lakhs of new product titles every night. Nobody needs those answers in real time. So the job writes all requests to a JSONL file and submits it to an offline batch API. It downloads the results the next morning and pays roughly half the normal per token price.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable micro-batcher built with asyncio. Callers await submit and the worker groups items until the batch is full or the window ends. A fake embedding function stands in for the real API so the file runs offline.

```python
import asyncio


class MicroBatcher:
    def __init__(self, handle_batch, max_size=4, max_wait=0.05):
        self.handle_batch = handle_batch
        self.max_size = max_size
        self.max_wait = max_wait
        self.queue = asyncio.Queue()

    async def submit(self, item):
        future = asyncio.get_running_loop().create_future()
        await self.queue.put((item, future))
        return await future

    async def run(self):
        while True:
            item, future = await self.queue.get()
            batch = [(item, future)]
            deadline = asyncio.get_running_loop().time() + self.max_wait
            while len(batch) < self.max_size:
                remaining = deadline - asyncio.get_running_loop().time()
                if remaining <= 0:
                    break
                try:
                    batch.append(await asyncio.wait_for(self.queue.get(), remaining))
                except asyncio.TimeoutError:
                    break
            items = [i for i, _ in batch]
            try:
                results = await self.handle_batch(items)
                for (_, fut), result in zip(batch, results):
                    fut.set_result(result)
            except Exception as error:
                for _, fut in batch:
                    fut.set_exception(error)


calls = []


async def fake_embed_many(texts):
    calls.append(len(texts))
    await asyncio.sleep(0.01)
    return [len(text) for text in texts]


async def main():
    batcher = MicroBatcher(fake_embed_many, max_size=4, max_wait=0.05)
    worker = asyncio.create_task(batcher.run())
    texts = ["chai", "samosa", "vada pav", "dosa", "idli", "poha", "biryani"]
    results = await asyncio.gather(*(batcher.submit(t) for t in texts))
    worker.cancel()
    print("results:", dict(zip(texts, results)))
    print("api calls made:", len(calls), "batch sizes:", calls)


asyncio.run(main())

```

### 7.2 Code explanation

- submit puts the item and a fresh future on the queue and waits for that future. Each caller gets back only its own result.
- run takes the first item then keeps pulling until max_size items are collected or max_wait seconds pass.
- Results are matched to callers by position so handle_batch must return results in the same order as its inputs.
- If handle_batch raises an error every future in that batch gets the exception so no caller hangs.
- Seven texts with a batch size of four become two API calls of four and three.

```text
results: {'chai': 4, 'samosa': 6, 'vada pav': 8, 'dosa': 4, 'idli': 4, 'poha': 4, 'biryani': 7}
api calls made: 2 batch sizes: [4, 3]
```

### 7.3 Plugging in a real embeddings call

To use a real API pass a function that sends the whole list in one request. With the OpenAI SDK the embeddings endpoint accepts a list in input. Sort by index before returning so the order matches the inputs. You would then create the batcher with MicroBatcher(embed_many, max_size=64, max_wait=0.02). This needs an API key so it is shown without output.

```python
from openai import AsyncOpenAI

client = AsyncOpenAI()


async def embed_many(texts):
    response = await client.embeddings.create(
        model="text-embedding-3-small",
        input=texts,
    )
    return [item.embedding for item in sorted(response.data, key=lambda d: d.index)]

```

### 7.4 Best coding practices

- Track each request's identifier or position through the batch so responses are split back to the right caller.
- Tune the batch window to balance efficiency gains against acceptable added latency for individual requests.
- Keep batch size within the provider's per call limits on number of inputs and total tokens.
- Propagate errors to every waiting caller and add a timeout so a stuck batch never blocks requests forever.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official OpenAI and Anthropic and Google SDKs expose list inputs for embeddings and offline batch endpoints for chat style requests.
- DataLoader libraries such as aiodataloader in Python follow the same collect then call once pattern popularised by GraphQL.
- asyncio queues or a message queue such as Redis or RabbitMQ for collecting work over a batching window.

### 8.2 Frameworks

High-throughput serving frameworks like TGI and vLLM covered in the Open Source Model APIs module use continuous batching internally. New requests join the running GPU batch between token generation steps which keeps the GPU busy without making early requests wait.

### 8.3 Tools

Load testing tools such as Locust or k6 are commonly used to tune batch window and size settings against realistic traffic patterns.

### 8.4 When to use each

Use micro-batching when many small requests hit an endpoint that accepts lists and a few milliseconds of delay is acceptable. Use an offline batch API when results can wait hours and cost matters. Rely on server side batching from vLLM or TGI when you host your own model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Request batching significantly reduces overhead compared to sending many small requests separately.
- It improves overall throughput under high request volume.

### 9.2 Drawbacks

- Waiting to collect a batch adds a small amount of latency to each individual request.
- Batching adds implementation complexity compared to simply sending each request immediately.

### 9.3 Trade-offs

Request batching trades a small amount of added latency for significantly better efficiency under high request volume.

### 9.4 Common mistakes

- Setting a batch window too long adding unacceptable latency to time-sensitive requests.
- Losing track of which response belongs to which original caller after batching.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tunes batch window and size based on real traffic patterns balancing efficiency against acceptable latency.

### 10.2 Optimization techniques

Use a short adaptive batch window that shrinks under low traffic and grows slightly under high traffic for the best balance of efficiency and latency.

### 10.3 Performance recommendations

Monitor both batching efficiency and per-request latency adjusting settings as real traffic patterns change over time.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Batch API takes a JSONL file of requests and completes them within 24 hours at about half the normal price. Its embeddings endpoint also accepts a list of inputs in one call.

### 11.2 Anthropic

Anthropic's Message Batches API processes large groups of Messages requests asynchronously at a 50 percent discount compared with standard calls.

### 11.3 Google

The Gemini API offers a batch mode for large asynchronous jobs at a lower price than interactive calls.

### 11.4 Meta

Facebook open sourced DataLoader for GraphQL servers. It collects all loads requested in one tick of the event loop and fetches them with a single batched call. The same pattern is used widely across GraphQL backends.

### 11.5 vLLM

The open source vLLM serving engine uses continuous batching to serve many concurrent requests on one GPU with much higher throughput than processing them one at a time.

### 11.6 Production architecture

A typical production architecture uses micro-batching for online calls to list based endpoints and sends bulk offline work to provider batch APIs. Batch window and size are tuned against real traffic. Each result is split back to its caller by position or identifier.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that batches sample incoming requests and splits the combined response back correctly.

### 12.2 Step-by-step implementation

1. Write the MicroBatcher class and test it with a fake function that records batch sizes.
2. Fire twenty concurrent submits and confirm the number of calls matches your batch size.
3. Make the fake function fail once and confirm every waiting caller receives the error.
4. Measure the extra latency added by different max_wait values when only one request arrives.
5. Discuss which parts of your app could move to an offline batch API instead.

### 12.3 Production-ready approach

A production-ready approach tunes batch window and size against real traffic tracks request identifiers reliably and monitors both efficiency and latency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a response being returned to the wrong original caller due to lost request identifier tracking.

### 13.2 Debugging techniques

When a response seems mismatched verify that request identifiers were tracked correctly through the entire batching process.

### 13.3 Monitoring

Monitor batch size batch window duration and per-request latency especially as traffic patterns change.

### 13.4 Logging

Log which requests were grouped into each batch supporting debugging of mismatched or delayed responses.

### 13.5 Security

Ensure batching does not accidentally leak one caller's data into another caller's response when splitting results.

### 13.6 Cost optimization

Request batching reduces cost in two ways. Fewer calls mean less overhead and fewer rate limit retries. Offline batch APIs from major providers are usually priced at about half the normal per token rate for work that can wait.

---

## 14. Summary

### 14.1 Key takeaways

- Request batching groups several small requests into one combined more efficient call.
- It only helps when the endpoint accepts many inputs or when an offline batch API is available.
- A batch window and size limit control the trade-off between efficiency and latency.
- Responses must be split back correctly to each original caller.

### 14.2 Important points to remember

- Track request identifiers reliably through the batching process.
- Tune batch window and size against real traffic patterns.
- The next lesson covers streaming receiving a response progressively as it is generated.

### 14.3 Quick revision

Request batching groups several small requests into one combined call improving efficiency at the cost of a small amount of added latency. The next lesson covers streaming receiving a response progressively as it is generated.

