# Batch Embeddings

*AI Engineer › Prompting & APIs › Embeddings APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/batch-embeddings

The previous lesson covered embedding generation for a single piece of text. This lesson covers batch embeddings: generating vectors for thousands or millions of texts quickly, cheaply and without losing track of which vector belongs to which text.

![Many pieces of text submitted together embedded by batch embeddings efficiently resulting in a full set of vectors returned together](../images/batch-embeddings/1785913269030-556259000.png)

*This is exactly what batch embeddings provide: generating vectors for a large collection of text efficiently in one request.*

---

## 1. Introduction

### 1.1 What is it?

Batch embeddings means embedding many texts together instead of one call per text. The word batch is used in two related ways. First, a single request can carry a list of texts and get back one vector per text. Second, providers such as OpenAI offer an asynchronous Batch API where you upload a file of embedding jobs and collect the results within 24 hours at a lower price. Both matter in real projects.

### 1.2 Why does it exist?

Each separate call pays a fixed cost: network round trip, authentication, queueing and on a GPU a forward pass that is mostly empty. Embedding 100,000 product descriptions one by one at 100 ms each would take nearly three hours. Sending them in lists of a few hundred cuts the number of calls by hundreds of times and lets the GPU process many texts in one pass.

### 1.3 Why should you learn it?

Every RAG system, search index and recommendation engine needs an initial bulk embedding job and regular re embedding when content or the model changes. This lesson connects the Batch APIs lesson from the OpenAI APIs module with the embedding generation you just learned and adds the production details: provider limits, order, retries and resuming a failed job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a dabbawala in Mumbai. He does not make a separate train trip for every tiffin. He collects dozens of tiffins, carries them together on one train and sorts them at the other end using the codes painted on each box. Batch embeddings work the same way. Many texts travel in one request and an index on each result tells you which text it belongs to.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company wanted semantic search over 200,000 past doubt answers. A first script embedded one answer per API call and was still running the next morning after hitting rate limits again and again. Rewriting it to send 500 answers per request with retries and a checkpoint file finished the job in under an hour and a crash midway no longer meant starting from zero.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Embedding generation covered in the previous lesson handles a single piece of text. Batch embeddings extend that same idea to efficiently handle many pieces of text at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi input request | One API call whose input is a list of texts. The response has one embedding per text |
| Batch size | How many texts go into one request or one GPU forward pass |
| index | The position field on each returned embedding that maps it back to its input |
| Rate limits | Provider caps on requests per minute (RPM) and tokens per minute (TPM) |
| Batch API | An asynchronous job where you upload a JSONL file of requests and download results later at a discount |
| Checkpoint | Saved progress that lets a long job resume from where it stopped |
| Throughput | Embeddings produced per second or per minute |

### 3.2 Fundamental principles

Batching works because most of the cost of a call is fixed overhead. On a GPU the model can process 64 short texts in about the time it takes to process a few one by one because the matrix maths runs in parallel. On a hosted API one request with 500 texts makes one round trip instead of 500. The vectors you get are the same either way. Only speed and cost change.

![One at a time sending each piece of text as a separate request compared with batch embeddings embedding many pieces of text together in one request](../images/batch-embeddings/1785913271337-680602483.png)

*This comparison shows exactly what makes batch embeddings efficient: fewer requests handling far more text.*

### 3.3 Important components

- A batcher that splits the full list of texts into requests that respect the provider's limits on number of inputs and total tokens.
- The embedding call that sends one batch and returns one vector per input with its index.
- A retry layer that waits and tries again on rate limit and network errors.
- A checkpoint store that records which texts are already embedded so a restart skips them.
- A writer that bulk loads vectors with their IDs into storage.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load all texts with stable IDs and drop exact duplicates.
> - Split them into batches that fit the provider's limits.
> - Skip any batch items already in the checkpoint.
> - Embed each batch, retrying with backoff on rate limit errors.
> - Sort results by index, attach them to their IDs and save them with the checkpoint.

### 4.2 Internal processing

Inside a local model such as a sentence-transformers model, encode with a list sorts the texts by length, pads each mini batch to its longest text, runs the transformer once per mini batch and then puts the vectors back in your original order. Sorting by length means less padding and less wasted compute. A hosted API does similar work on its side. For OpenAI one request can hold up to 2048 inputs, each within the model's 8191 token limit, and the whole request has a cap on total tokens as well (300,000 at the time of writing).

![Collecting many pieces of text needing embeddings submitting them together as a single batch request model generating a vector for every piece of text efficiently application receiving the full set of vectors together](../images/batch-embeddings/1785913273068-668259447.png)

*This flow is exactly the practical process behind efficiently embedding a large collection of text.*

### 4.3 Data flow

Data flows as a list in and a list out. You send model and input as a list of strings. The response has a data list where each item carries an index and an embedding plus a usage block with total tokens. Do not assume order. Sort by index and zip with your inputs. For the asynchronous Batch API the flow is a file in and a file out. You upload a JSONL file where each line has a custom_id and an /v1/embeddings request body. Later you download an output file where each line has the same custom_id and the response. Batching gives fewer round trips, fewer rate limit hits and with the Batch API about half the price.

![Reasons to use batch embeddings including fewer round trips than one request per piece of text lower overhead and often lower cost per embedding and faster overall processing for large collections](../images/batch-embeddings/1785913274733-694827402.png)

*Recognizing these benefits together is exactly what a developer needs to see when batch embeddings are the right choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical ingestion pipeline reads documents from a database or bucket, chunks them, assigns each chunk a stable ID and a hash of its text, filters out chunks already embedded with the same model, sends the rest in batches through a small worker pool and bulk inserts the vectors with their IDs into the vector store. Progress is written after every batch.

![An application needing to embed a large collection of text text items grouped and submitted as a single batch request model generating embeddings for the entire batch efficiently application storing the full set of resulting vectors together](../images/batch-embeddings/1785913276409-861009809.png)

*This end-to-end view is exactly how batch embeddings fit into a real application embedding a large collection of text.*

### 5.2 Component interaction

- It builds on embedding generation from the previous lesson. The vectors are identical, only the delivery changes.
- The Batch APIs lesson in the OpenAI APIs module covered asynchronous batch jobs. Embeddings are one of the endpoints they support.
- Request batching, retry policies and async processing come up again in the API Production Concepts module.
- The next lesson covers similarity search, finding the closest matching vectors among the ones you just generated.

### 5.3 Scalability considerations

Throughput is limited by provider rate limits, not just by your code. Watch both requests per minute and tokens per minute. Larger batches reduce requests but each one uses more tokens. For very large jobs run a few batches in parallel up to your limits or use the Batch API which has its own separate, larger quota.

### 5.4 Where it fits in production

Production systems use multi input requests for the initial index and for regular re embedding jobs, the Batch API for huge offline jobs where a 24 hour wait is fine and single requests for live user queries where latency matters most.

---

## 6. Examples

### 6.1 Beginner example

Locally, pass a list to encode instead of looping. This script embeds 512 short texts both ways and checks that the vectors match.

```python
import time
import numpy as np
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")
texts = [f"Order {i} from Jaipur was delivered on day {i % 7 + 1}" for i in range(512)]

start = time.perf_counter()
one_by_one = np.stack([model.encode(t, normalize_embeddings=True) for t in texts])
slow = time.perf_counter() - start

start = time.perf_counter()
batched = model.encode(texts, batch_size=64, normalize_embeddings=True)
fast = time.perf_counter() - start

print("Shape:", batched.shape)
print("Same vectors:", np.allclose(one_by_one, batched, atol=1e-5))
print(f"One by one: {slow:.2f}s  Batched: {fast:.2f}s  Speed up: {slow / fast:.1f}x")
```

Output on an Apple Silicon laptop CPU (your timings will differ):

```text
Shape: (512, 384)
Same vectors: True
One by one: 4.50s  Batched: 0.26s  Speed up: 17.2x
```

The vectors are the same but batching is about 17 times faster here because the model processes 64 texts per forward pass.

### 6.2 Intermediate example

With a hosted API send a list as input and always sort the results by index. This version also retries with exponential backoff and jitter on rate limit and connection errors. It needs your own API key.

```python
import os
import random
import time
from openai import OpenAI, RateLimitError, APIConnectionError

client = OpenAI(api_key=os.environ["OPENAI_API_KEY"], max_retries=0)

def embed_batch(texts, model="text-embedding-3-small", attempts=5):
    for attempt in range(attempts):
        try:
            response = client.embeddings.create(model=model, input=texts)
            ordered = sorted(response.data, key=lambda item: item.index)
            return [item.embedding for item in ordered], response.usage.total_tokens
        except (RateLimitError, APIConnectionError):
            wait = 2 ** attempt + random.random()
            print(f"retrying in {wait:.1f}s")
            time.sleep(wait)
    raise RuntimeError("embedding batch failed after retries")

if __name__ == "__main__":
    tickets = [f"Ticket {i}: customer asks about refund status" for i in range(100)]
    vectors, tokens = embed_batch(tickets)
    print(len(vectors), "vectors of size", len(vectors[0]), "for", tokens, "tokens")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A knowledge base team re embeds its whole archive whenever it upgrades the embedding model. They write every chunk as one line of a JSONL file, submit it through the OpenAI Batch API overnight at the lower batch price and swap the search index to the new vectors only after the job completes and passes a quick quality check.

---

## 7. Code Implementation

### 7.1 Complete implementation

Large jobs need three things a simple loop lacks: batches that respect both input count and token limits, a checkpoint so a restart skips finished work and a way to map vectors back to rows. The script below uses tiktoken to count tokens the way OpenAI's text-embedding-3 models do. It uses a fake embed function so it runs offline. The fake function returns results in reverse order on purpose to show why sorting by index matters.

```python
import hashlib
import json
import tiktoken

MAX_INPUTS = 2048
MAX_TOKENS_PER_REQUEST = 300_000
encoder = tiktoken.get_encoding("cl100k_base")

def make_batches(texts, max_items=MAX_INPUTS, max_tokens=MAX_TOKENS_PER_REQUEST):
    batches, current, current_tokens = [], [], 0
    for index, text in enumerate(texts):
        tokens = len(encoder.encode(text))
        if current and (len(current) == max_items or current_tokens + tokens > max_tokens):
            batches.append(current)
            current, current_tokens = [], 0
        current.append((index, text))
        current_tokens += tokens
    if current:
        batches.append(current)
    return batches

def text_key(text, model):
    return hashlib.sha256(f"{model}:{text}".encode()).hexdigest()[:12]

def fake_embed(batch):
    return [{"index": i, "embedding": [len(t) / 100, t.count(" ") / 10]} for i, (_, t) in enumerate(batch)][::-1]

def run(texts, model, done, max_items):
    for batch in make_batches(texts, max_items=max_items):
        todo = [(i, t) for i, t in batch if text_key(t, model) not in done]
        if not todo:
            print(f"skip batch starting at {batch[0][0]} (already done)")
            continue
        results = sorted(fake_embed(todo), key=lambda r: r["index"])
        for (original_index, text), result in zip(todo, results):
            done[text_key(text, model)] = {"row": original_index, "vector": result["embedding"]}
        print(f"embedded {len(todo)} texts starting at row {todo[0][0]}")
    return done

if __name__ == "__main__":
    docs = ["Refund issued", "Order delayed at Nagpur hub", "Card declined", "Address updated", "Refund issued"]
    checkpoint = {}
    run(docs[:2], "text-embedding-3-small", checkpoint, max_items=2)
    print("-- job restarted --")
    run(docs, "text-embedding-3-small", checkpoint, max_items=2)
    print(json.dumps(checkpoint[text_key("Card declined", "text-embedding-3-small")]))
    print("unique vectors stored:", len(checkpoint))
```

Output:

```text
embedded 2 texts starting at row 0
-- job restarted --
skip batch starting at 0 (already done)
embedded 2 texts starting at row 2
skip batch starting at 4 (already done)
{"row": 2, "vector": [0.13, 0.1]}
unique vectors stored: 4
```

For huge offline jobs you can instead write a JSONL file for the OpenAI Batch API. Each line is one embeddings request with a custom_id you choose.

```python
import json

def write_batch_file(texts, path, model="text-embedding-3-small"):
    with open(path, "w") as f:
        for i, text in enumerate(texts):
            line = {
                "custom_id": f"doc-{i}",
                "method": "POST",
                "url": "/v1/embeddings",
                "body": {"model": model, "input": text},
            }
            f.write(json.dumps(line) + "\n")

if __name__ == "__main__":
    write_batch_file(["Refund issued", "Card declined"], "embed_jobs.jsonl")
    with open("embed_jobs.jsonl") as f:
        print(f.readline().strip())
```

Output:

```text
{"custom_id": "doc-0", "method": "POST", "url": "/v1/embeddings", "body": {"model": "text-embedding-3-small", "input": "Refund issued"}}
```

Then upload the file and create the batch job. Check its status later and read the output file when it is completed. This needs your own API key.

```python
import json
import os
from openai import OpenAI

client = OpenAI(api_key=os.environ["OPENAI_API_KEY"])

uploaded = client.files.create(file=open("embed_jobs.jsonl", "rb"), purpose="batch")
job = client.batches.create(
    input_file_id=uploaded.id,
    endpoint="/v1/embeddings",
    completion_window="24h",
)
print("batch id:", job.id, "status:", job.status)

job = client.batches.retrieve(job.id)
if job.status == "completed":
    lines = client.files.content(job.output_file_id).text.splitlines()
    for line in lines:
        record = json.loads(line)
        vector = record["response"]["body"]["data"][0]["embedding"]
        print(record["custom_id"], len(vector))
```

### 7.2 Code explanation

- make_batches closes a batch when it reaches the input limit or when the next text would push it over the token limit.
- text_key hashes the model name with the text. The same text with the same model is never embedded twice and a model change forces a fresh embedding.
- run skips items already in the checkpoint, sorts results by index and stores each vector with its original row number.
- After the restart only the unfinished batch is sent and the duplicate "Refund issued" is skipped, so 4 unique vectors are stored for 5 rows.
- In the Batch API the custom_id plays the role of index. Use your document or chunk ID so results map straight back.

### 7.3 Best coding practices

- Always map results back by index or custom_id, never by assuming order.
- Respect both the number of inputs and the total tokens per request.
- Retry rate limit and network errors with exponential backoff and jitter. Do not retry invalid input errors.
- Save progress after each batch and deduplicate texts before sending.
- Remove empty strings first. Many APIs reject an empty input and fail the whole batch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- openai and other provider SDKs, whose embeddings calls accept a list of inputs.
- sentence-transformers, whose encode takes a list and a batch_size.
- tiktoken for counting tokens before sending to OpenAI models.
- tenacity or similar libraries for retries with backoff.

### 8.2 Frameworks

LangChain's embed_documents and LlamaIndex's ingestion pipeline send texts in batches for you and expose a batch size setting. Data tools such as pandas or Spark help prepare and split very large collections.

### 8.3 Tools

Most vector databases have bulk insert or upsert APIs that accept many vectors in one call. Pair them with batch embedding so both generation and storage happen in large chunks. The provider's usage dashboard shows tokens used per day so you can check job cost.

### 8.4 When to use each

Use a multi input request for most bulk work. Use the asynchronous Batch API for very large jobs where waiting up to a day is fine and price matters. Use single requests for live user queries. Locally use encode with a list and tune batch_size to your GPU memory.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Far fewer round trips and much higher throughput than one request per text.
- Better GPU use for local models since many texts share each forward pass.
- The Batch API costs less per token than synchronous requests.

### 9.2 Drawbacks

- One bad input can fail a whole request so you need validation and error handling per batch.
- Very large batches hit per request token limits and rate limits.
- The Batch API is asynchronous and can take up to 24 hours so it does not suit live traffic.

### 9.3 Trade-offs

Bigger batches mean fewer calls but more work lost when one fails and more memory per call. A batch of a few hundred short texts is a common sweet spot for hosted APIs. For local GPUs increase batch_size until memory use is high but stable.

### 9.4 Common mistakes

- Matching vectors to texts by position without sorting by index.
- Ignoring the per request token limit and getting errors on batches of long chunks.
- No checkpoint, so a crash at 90 percent restarts the job from zero.
- Re embedding duplicate or unchanged texts and paying again.

---

## 10. Best Practices

### 10.1 Industry standards

Teams run bulk embedding as an idempotent job. It can be stopped and restarted at any time and it never embeds the same text with the same model twice.

### 10.2 Optimization techniques

Deduplicate texts, strip boilerplate, sort by length for local models and run a few batches in parallel up to your rate limits. Use the Batch API for the biggest jobs.

### 10.3 Performance recommendations

Track embeddings per minute and tokens per minute during a job and compare them with your rate limits. If you are far below the limits add more parallel workers. If you keep hitting 429 errors reduce them.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's embeddings endpoint accepts a list of up to 2048 inputs per request and its Batch API supports /v1/embeddings jobs at a discount with a 24 hour completion window.

### 11.2 Google

Google's Gemini API embedding endpoint has a batch method for embedding many texts in one call and Google also offers asynchronous batch jobs for large workloads.

### 11.3 Pinecone

Pinecone's upsert API takes many vectors per call and its documentation recommends batching upserts, which pairs naturally with batch embedding.

### 11.4 Sentence Transformers

The sentence-transformers encode method batches inputs internally, sorting them by length to reduce padding and returning vectors in the original order.

### 11.5 LangChain

LangChain embedding classes provide embed_documents for lists of texts and batch the calls to the provider for you.

### 11.6 Cohere

Cohere's embed API accepts a list of texts per request and also offers embed jobs for embedding large datasets asynchronously.

### 11.7 Production architecture

A typical production architecture splits a large collection into batches generates embeddings for each batch and bulk-loads the resulting vectors into a vector database.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a resumable bulk embedder for a CSV of product descriptions. It should batch by count and tokens, retry on errors, skip already embedded rows after a restart and save vectors with their product IDs.

### 12.2 Step-by-step implementation

1. Load a CSV with id and description columns using pandas and drop empty descriptions.
2. Write make_batches that limits both items and tokens per batch.
3. Embed each batch with sentence-transformers locally or a hosted API with retries.
4. Save vectors and IDs to a file after every batch and keep a set of finished IDs.
5. Kill the script midway, restart it and confirm that it continues instead of starting over.

### 12.3 Production-ready approach

A production ready version runs as a scheduled job, embeds only new or changed rows using a hash of text plus model name, logs tokens and cost per run and writes vectors to the vector store with bulk upserts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is attaching vectors to the wrong rows because results were matched by position. Others are a whole batch failing on one empty string, token limit errors on batches of long chunks and duplicate vectors after a restart.

### 13.2 Debugging techniques

Embed a small known batch and check that each vector is most similar to its own text when you embed that text again alone. Log the batch start row, item count and token count so a failing batch can be found and replayed.

### 13.3 Monitoring

Monitor rows done, rows left, embeddings per minute, tokens per minute, retry count and failed batches. Estimate time to finish from the current rate.

### 13.4 Logging

Log each batch with its first and last ID, token count, attempts and duration. These logs double as the checkpoint if you write them to durable storage.

### 13.5 Security

Batch files and checkpoints contain your raw text. Store them with the same access controls as the source data and delete uploaded Batch API files once the job is done.

### 13.6 Cost optimization

Deduplicate, never re embed unchanged text, strip boilerplate before embedding and use the Batch API discount for large offline jobs.

---

## 14. Summary

### 14.1 Key takeaways

- Batch embeddings send many texts per request or per GPU pass instead of one at a time.
- Hosted APIs return an index for each vector. Always map results back with it.
- Respect input count, token and rate limits and retry with backoff.
- Use checkpoints and text hashes so long jobs can resume and never pay twice.

### 14.2 Important points to remember

- Multi input requests suit most bulk work. The Batch API suits huge offline jobs at lower cost.
- Locally pass a list to encode and tune batch_size.
- Validate inputs because one bad text can fail a whole batch.
- The next lesson covers similarity search, finding the closest matching vectors.

### 14.3 Quick revision

Batch embeddings generate vectors for many texts per request, which is far faster and cheaper than one call per text. Map results back by index, respect provider limits, retry with backoff and checkpoint progress. The next lesson covers similarity search, finding the closest matching vectors.

