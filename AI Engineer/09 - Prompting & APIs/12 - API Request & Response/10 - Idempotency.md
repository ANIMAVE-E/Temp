# Idempotency

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/idempotency

The previous lesson on pagination dealt with reading long lists. This last lesson of the API Request and Response module deals with writes. Two lessons ago you learnt to retry failed calls. Now you will learn when a retry is safe and how to make it safe when it is not. The property behind this is called idempotency.

![The same request sent twice an idempotent request producing the same result both times resulting in it being safe to retry without unintended side effects](../images/idempotency/1785911012537-590038506.png)

*This is exactly what idempotency means: a request that produces the same result no matter how many times it gets repeated making it safe to retry.*

---

## 1. Introduction

### 1.1 What is it?

An operation is idempotent if doing it many times leaves the system in the same state as doing it once. Setting your profile name to Riya is idempotent because doing it twice still leaves the name as Riya. Creating a new support ticket is not idempotent because doing it twice gives you two tickets.

### 1.2 Why does it exist?

Networks fail at the worst moment. Your request can reach the server and succeed and then the response can be lost on the way back. Your client sees a timeout and has no way to know whether the work happened. If the operation is idempotent you simply retry. If it is not then a retry may do the work a second time.

### 1.3 Why should you learn it?

LLM applications create many things through APIs such as files and batch jobs and fine tuning jobs and vector stores. They also trigger real actions through tools such as sending an email or issuing a refund. A duplicate fine tuning job wastes money and a duplicate refund loses it. Idempotency is how you retry these safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Pressing the lift button five times still brings one lift. That button is idempotent. Now think of a UPI payment that shows a spinner and then times out. Did the money go or not? Paying again might pay twice. Payment apps solve this by giving each payment a unique reference id. If the same reference arrives twice the bank processes it only once. That reference id is an idempotency key.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Chennai team started fine tuning jobs from a script that used the SDK's default retries. One evening the network was slow. The create request reached the provider and the job started but the response timed out. The SDK retried the POST and a second identical job started. They only noticed when the bill arrived. The fix was to tag each create with their own request id and check for that tag before creating again.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The retry mechanisms lesson taught you which failures to retry. It could not tell you whether the retried request might do something twice. Idempotency answers that. Reads are always safe. Writes need either an idempotent design or an idempotency key or a check before creating.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Idempotent | Repeating the request leaves the server in the same state as sending it once |
| Side effect | A lasting change made by a request such as creating a job or sending an email or charging money |
| Safe method | An HTTP method meant only to read such as GET or HEAD. Safe methods are also idempotent |
| Idempotency key | A unique id the client sends with a write so that the server processes it at most once |
| Request fingerprint | A hash of the request body stored with the key so the server can detect a key reused for a different request |
| Key expiry | How long the server remembers a key. Stripe documents a window of at least 24 hours |

### 3.2 Fundamental principles

Idempotency is about the state on the server and not about the response. A DELETE of a file is idempotent. The first call removes the file and returns 200 and the second returns 404 but the end state is the same. An LLM generation request returns different text each time yet it creates nothing lasting so retrying it only costs tokens. The dangerous calls are the ones that create or trigger something.

![A non-idempotent request causing duplicate effects if repeated compared with an idempotent request producing the same safe outcome no matter how many times repeated](../images/idempotency/1785911014521-816705648.png)

*This comparison shows exactly why idempotency matters directly for deciding whether a retry is genuinely safe to perform.*

### 3.3 Important components

- The HTTP method. By the HTTP standard (RFC 9110) GET HEAD OPTIONS PUT and DELETE are idempotent while POST and PATCH are not guaranteed to be.
- An idempotency key generated once per logical action and reused on every retry of that action.
- A server side record of keys with the original request fingerprint and the saved response.
- When the API has no key support a client side check that looks for the resource before creating it again.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Before the first attempt generate a unique key such as a UUID for this one action.
> - Send the request with the key. This is usually an Idempotency-Key header or a request id field.
> - The server checks whether it has seen the key. If not it does the work and saves the response under the key.
> - If the response is lost the client retries with the **same** key.
> - The server finds the key and returns the saved response without doing the work again.

### 4.2 Internal processing

On the server side a key moves through states. When it first arrives it is marked in progress. When the work finishes the response is saved with it. A retry that arrives while the first request is still running should get 409 Conflict. A key reused with a different body should get an error such as 422 because the client has a bug. The IETF draft for the Idempotency-Key header describes exactly these responses and Stripe has used this design for years.

![A request failing or timing out uncertainly client considering retrying safe retry if idempotent producing the same result risk of duplicate effect if not idempotent](../images/idempotency/1785911016238-399804726.png)

*This flow is exactly why idempotency matters directly for the safety of retry logic in any real application.*

### 4.3 Data flow

Map the HTTP methods to retry decisions. GET only reads so it is always safe to retry. PUT sets a resource to a full new value so repeating it gives the same result. DELETE removes a resource so repeating it leaves it removed. POST usually creates something new so repeating it can create duplicates. Treat POST as unsafe to retry unless the API supports an idempotency key or you add your own check.

![Idempotency across common HTTP methods GET being naturally idempotent since it only reads data PUT typically idempotent since it sets a specific state and POST often not idempotent since it can create duplicates](../images/idempotency/1785911017956-291162609.png)

*Understanding this pattern is exactly why POST-based generation requests common across LLM APIs need extra care around retry safety.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The client creates the key and owns the retry loop. The server stores keys in a fast store such as Redis or a database table with a unique index. It checks the key before doing the work and saves the response after. Without server support the client falls back to tagging the resource with its own id and listing before creating.

![A client uncertain whether a request succeeded idempotency determining whether a retry is safe idempotent requests retried confidently non-idempotent requests handled with extra care like an idempotency key](../images/idempotency/1785911019438-880114770.png)

*This end-to-end view is exactly how idempotency shapes safe reliable retry behavior across a real application.*

### 5.2 Component interaction

- It completes the retry mechanisms lesson because it decides which retries are safe.
- It uses HTTP methods from the start of this module since the method tells you the default idempotency.
- The look before create pattern below uses the pagination lesson to search recent resources.
- The next module covers OpenAI APIs starting with chat completions. Its create calls such as files and batches and fine tuning jobs are exactly where you will apply this.

### 5.3 Scalability considerations

At scale you have many app servers and possibly many retries in flight at once. The key store must be shared by all servers and the check and insert must be atomic. A unique index or an insert if not exists command works. A plain read then write can let two servers both think the key is new.

### 5.4 Where it fits in production

Use idempotency for every write that has a real world effect or costs money. That covers payments and refunds and emails and SMS and job creation and any agent tool that changes data.

---

## 6. Examples

### 6.1 Beginner example

First see the difference between methods with a tiny in memory store. The same request is sent three times with POST and then with PUT and then with DELETE.

```python
prompts = {}
next_id = 1


def post_prompt(text):
    global next_id
    prompts[next_id] = text
    next_id += 1


def put_prompt(prompt_id, text):
    prompts[prompt_id] = text


def delete_prompt(prompt_id):
    prompts.pop(prompt_id, None)


for _ in range(3):
    post_prompt("Summarise this ticket")
print("after 3 x POST:", prompts)

prompts.clear()
for _ in range(3):
    put_prompt(7, "Summarise this ticket")
print("after 3 x PUT: ", prompts)

for _ in range(3):
    delete_prompt(7)
print("after 3 x DELETE:", prompts)
```

Output:

```text
after 3 x POST: {1: 'Summarise this ticket', 2: 'Summarise this ticket', 3: 'Summarise this ticket'}
after 3 x PUT:  {7: 'Summarise this ticket'}
after 3 x DELETE: {}
```

POST created three copies. PUT and DELETE left the same state no matter how many times they ran.

### 6.2 Intermediate example

Now a real trap. The OpenAI Python SDK retries timeouts by default and that includes POST requests. The OpenAI API does not document a general idempotency key header so a lost response on a create can produce a duplicate. The script below uses a fake server that saves a batch and then loses the response once. The naive client ends up with two batches. The safe client turns SDK retries off and tags each create with its own request_id in metadata. Before creating it lists recent batches and reuses one with the same tag.

```python
import json
import uuid

import httpx
import openai
from openai import OpenAI

server_batches = []
lose_next_response = True


def fake_api(request):
    global lose_next_response
    if request.method == "POST" and request.url.path == "/v1/batches":
        body = json.loads(request.content)
        batch = {
            "id": f"batch_{len(server_batches) + 1}",
            "object": "batch",
            "endpoint": body["endpoint"],
            "input_file_id": body["input_file_id"],
            "completion_window": body["completion_window"],
            "status": "validating",
            "created_at": 1700000000 + len(server_batches),
            "metadata": body.get("metadata"),
        }
        server_batches.insert(0, batch)
        if lose_next_response:
            lose_next_response = False
            raise httpx.ReadTimeout("response lost on the way back")
        return httpx.Response(200, json=batch)
    if request.method == "GET" and request.url.path == "/v1/batches":
        return httpx.Response(200, json={"object": "list", "data": server_batches, "has_more": False})
    return httpx.Response(404, json={"error": {"message": "not found"}})


def make_client(max_retries):
    return OpenAI(
        api_key="test-key",
        base_url="http://fake.local/v1",
        max_retries=max_retries,
        http_client=httpx.Client(transport=httpx.MockTransport(fake_api)),
    )


def create_batch_once(client, input_file_id, request_id):
    for batch in client.batches.list(limit=100):
        if (batch.metadata or {}).get("request_id") == request_id:
            return batch, "found existing"
    batch = client.batches.create(
        input_file_id=input_file_id,
        endpoint="/v1/responses",
        completion_window="24h",
        metadata={"request_id": request_id},
    )
    return batch, "created"


naive = make_client(max_retries=2)
naive.batches.create(input_file_id="file-1", endpoint="/v1/responses", completion_window="24h")
print("naive: batches on server =", len(server_batches))

server_batches.clear()
lose_next_response = True
safe = make_client(max_retries=0)
request_id = str(uuid.uuid4())
for attempt in range(1, 4):
    try:
        batch, how = create_batch_once(safe, "file-1", request_id)
        print(f"safe attempt {attempt}: {how} {batch.id}")
        break
    except openai.APITimeoutError:
        print(f"safe attempt {attempt}: timed out, outcome unknown")
print("safe: batches on server =", len(server_batches))
```

Output:

```text
naive: batches on server = 2
safe attempt 1: timed out, outcome unknown
safe attempt 2: found existing batch_1
safe: batches on server = 1
```

The list check only scans recent batches so it fits short retry windows. It is not a perfect guarantee because two processes could check at the same moment. Run creates from a single worker per request id or use an API that supports real idempotency keys when duplicates are costly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech support agent in Mumbai can issue refunds through a tool call. The agent framework may retry a tool call after a timeout and the model itself may call the tool twice. So the refund tool builds its idempotency key from the ticket id and the order id. It passes that key to the payment provider's Idempotency-Key header. A repeated call for the same ticket and order returns the first refund result instead of paying again.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the server side of idempotency keys written from scratch. It stores a fingerprint of each request body with its key. It returns the saved response for a true retry and rejects a key reused for a different body and reports a request that is still in progress. Keys expire after 24 hours.

```python
import hashlib
import json
import time
import uuid


class IdempotencyStore:
    def __init__(self, ttl_seconds=24 * 3600):
        self.ttl = ttl_seconds
        self.records = {}

    def run(self, key, body, handler):
        fingerprint = hashlib.sha256(json.dumps(body, sort_keys=True).encode()).hexdigest()
        now = time.time()
        record = self.records.get(key)
        if record and now - record["at"] > self.ttl:
            record = None
        if record:
            if record["fingerprint"] != fingerprint:
                return 422, {"error": "key reused with a different body"}
            if record["status"] == "in_progress":
                return 409, {"error": "original request still running"}
            return record["code"], record["response"]
        self.records[key] = {"fingerprint": fingerprint, "status": "in_progress", "at": now}
        code, response = handler(body)
        self.records[key].update(status="done", code=code, response=response)
        return code, response


jobs = []


def create_job(body):
    job = {"id": f"ftjob-{len(jobs) + 1}", "model": body["model"]}
    jobs.append(job)
    return 201, job


if __name__ == "__main__":
    store = IdempotencyStore()
    key = str(uuid.uuid4())
    body = {"model": "base-model", "training_file": "file-42"}

    print("first try:", store.run(key, body, create_job))
    print("retry:    ", store.run(key, body, create_job))
    print("misuse:   ", store.run(key, {**body, "training_file": "file-99"}, create_job))
    print("new key:  ", store.run(str(uuid.uuid4()), body, create_job))
    print("jobs created:", len(jobs))
```

Output:

```text
first try: (201, {'id': 'ftjob-1', 'model': 'base-model'})
retry:     (201, {'id': 'ftjob-1', 'model': 'base-model'})
misuse:    (422, {'error': 'key reused with a different body'})
new key:   (201, {'id': 'ftjob-2', 'model': 'base-model'})
jobs created: 2
```

### 7.2 Code explanation

- The fingerprint is a SHA-256 hash of the body with sorted keys. It lets the store tell a real retry from a client bug that reused a key.
- A key seen for the first time is marked in_progress before the handler runs. A retry that arrives during that window gets 409.
- The retry with the same key and body returns the saved 201 response with ftjob-1. The handler does not run again so only one job exists.
- The same key with a different training file returns 422 and creates nothing.
- A new key is a new action so it creates ftjob-2. In a real server the records dict would be Redis or a table with a unique index and the in_progress insert would be atomic.

### 7.3 Best coding practices

- Generate the key once per user action and store it with your own record of that action. Reuse it on every retry.
- Never generate a new key inside the retry loop. That defeats the whole idea.
- Use random UUIDs or keys built from a natural unique id such as an order id. Do not use timestamps.
- Turn off automatic SDK retries for create calls that have no idempotency protection.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The uuid module in Python for random keys.
- Payment and messaging SDKs such as Stripe's that accept an idempotency key per request.
- The AWS SDKs where many create calls accept a client token. Amazon Bedrock's CreateModelCustomizationJob takes a clientRequestToken.
- Redis with SET key value NX EX for an atomic first writer wins key store on your own server.

### 8.2 Frameworks

If you build APIs with FastAPI read the Idempotency-Key header in a dependency or middleware and check it against your store before the handler runs. Agent frameworks that retry tool calls do not make your tools idempotent for you. You must design each tool that changes data so that a repeat call is harmless.

### 8.3 Tools

Read each provider's API reference to see whether a create endpoint accepts a key and how long keys are kept. Stripe documents the Idempotency-Key header. Google documents a request_id field in AIP-155. OpenAI and Anthropic document metadata fields that you can use for the tag and check pattern.

### 8.4 When to use each

Use a server supported idempotency key whenever the API offers one. Use tag and check when it does not. Use PUT style designs in your own APIs where the client can choose the resource id. Do not bother for pure reads and LLM generation calls that create nothing lasting.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Retries become safe for writes so a flaky network no longer means duplicate jobs or payments.
- Clients can retry with confidence after a timeout without first asking a human what happened.
- Agents and background workers that may run a step twice stay correct.

### 9.2 Drawbacks

- Many APIs including most LLM provider endpoints do not support idempotency keys so you need your own checks.
- The server must store keys and responses which costs storage and adds a lookup to every write.
- Keys expire. A retry that arrives after the expiry window is treated as a new request.

### 9.3 Trade-offs

You pay for a little extra storage and code in return for never doing the same costly action twice. For actions that move money or start expensive jobs this trade is always worth it.

### 9.4 Common mistakes

- Retrying POST blindly because an SDK does it by default.
- Creating a new key on every retry so the server sees each one as a new request.
- Reusing one key for different actions so that a real second action is silently skipped.
- Checking and inserting the key in two separate non atomic steps so that two parallel retries both run.

---

## 10. Best Practices

### 10.1 Industry standards

The common industry design is the Idempotency-Key request header popularised by Stripe and now written up as an IETF draft. Google APIs use a request_id field (AIP-155) and AWS APIs use a client token. All three follow the same idea of a client chosen unique id stored by the server for a limited time.

### 10.2 Optimization techniques

Build keys from natural ids when you have them such as ticket id plus action. This makes duplicates impossible even across different code paths. Store the key next to your own record before calling the API so that a crash and restart can retry with the same key.

### 10.3 Performance recommendations

Keep the key store fast. A key lookup on every write should take a millisecond or two. Put a TTL on keys so the store does not grow forever and match it to the longest retry window you allow.

---

## 11. Real Company Usage

### 11.1 Stripe

Stripe supports an Idempotency-Key header on POST requests. It saves the status code and body of the first request for a key and returns the same result for retries. It returns an error if a key is reused with different parameters and documents removing keys after they are at least 24 hours old.

### 11.2 OpenAI

The OpenAI API does not document a general idempotency key header. Its Python SDK retries connection errors and timeouts by default including on POST requests. Create endpoints such as batches and fine tuning jobs accept a metadata object which supports the tag and check pattern shown in section 6.2.

### 11.3 Google

Google's API design guidance AIP-155 describes a request_id field. A client sends a UUID and the server treats a repeat of the same id as the same request. Many Google Cloud APIs follow this pattern for create calls.

### 11.4 IETF

The IETF HTTP APIs working group has written up the Idempotency-Key header as an Internet Draft. It describes the key format and the expected errors such as 409 for a request still in progress and 422 for a key reused with a different payload.

### 11.5 Amazon Web Services

Many AWS create APIs accept a client token such as ClientToken for EC2 RunInstances. The same token with the same parameters returns the original result instead of launching new resources. Amazon Bedrock's model customization job API takes a clientRequestToken for the same reason.

### 11.6 Payments in India

UPI payments carry a unique transaction reference so that a retried request is not processed as a new payment. Payment gateways that sit on top of UPI and cards also ask merchants to send a unique order id for each payment attempt. It is the same idea under a different name.

### 11.7 Production architecture

A typical production setup generates a key per user action and stores it with the action record. It sends the key on every attempt and relies on the provider to deduplicate when it can. Otherwise it falls back to tag and check. Its own APIs keep a shared key store with atomic inserts and a TTL.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add idempotency keys to a small FastAPI endpoint that creates jobs and prove that retries never create duplicates.

### 12.2 Step-by-step implementation

1. Write a POST /jobs endpoint that creates a job and returns 201.
2. Read an Idempotency-Key header and use the IdempotencyStore from section 7 before running the handler.
3. Write a client that sends the same request three times with one key and check that one job exists.
4. Send the same key with a different body and check for 422.
5. Run two requests with the same key in parallel threads and make the in_progress insert atomic so only one job is created.

### 12.3 Production-ready approach

A production ready version keeps keys in Redis or a database table with a unique index and a 24 hour TTL. It returns the saved status code and body for repeats and logs every duplicate it catches.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is a timeout on a POST followed by an automatic retry that creates a duplicate. The second classic bug is a key generated inside the retry function so that every attempt has a new key.

### 13.2 Debugging techniques

When duplicates appear put the two records side by side and compare their creation times and request ids. If they are a few seconds apart look for a retry after a timeout. Check whether the key was the same on both attempts.

### 13.3 Monitoring

Count how often your key store returns a saved response. A sudden rise means more timeouts or a client stuck in a retry loop. Also alert on 422 key reuse errors because they always point to a client bug.

### 13.4 Logging

Log the idempotency key with every write request and response. With the key in the logs you can trace every attempt of one action across services.

### 13.5 Security

Scope keys to the user or API key so one customer cannot replay or block another's key. Use random UUIDs or ids you control so keys cannot be guessed and do not put personal data inside them.

### 13.6 Cost optimization

Duplicate fine tuning or batch jobs cost real money. One duplicate large fine tuning job can cost more than all your idempotency code. Catching duplicates early is direct cost saving.

---

## 14. Summary

### 14.1 Key takeaways

- An idempotent operation leaves the same state whether it runs once or many times.
- GET PUT and DELETE are idempotent by definition while POST is not. Treat retried POSTs with care.
- Idempotency keys let a server run a write at most once. Without server support tag the resource and check before creating.

### 14.2 Important points to remember

- Generate the key once per action and reuse it on every retry.
- SDKs may retry POST requests on timeout so turn retries off for unprotected creates.
- Make agent tools that change data idempotent because agents can repeat calls.
- This completes the API Request and Response module. The next module covers OpenAI APIs starting with chat completions.

### 14.3 Quick revision

Idempotency makes retries safe. Reads and PUT and DELETE are naturally safe. For creates use an idempotency key when the API supports one or tag and check when it does not. This completes the API Request and Response module. The next module covers OpenAI APIs starting with chat completions.

