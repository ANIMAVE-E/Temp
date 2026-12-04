# Async Processing

*AI Engineer › Prompting & APIs › API Production Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/async-processing

The previous lesson covered streaming receiving a response progressively. This lesson covers async processing a different approach for handling a long-running task without making the client wait for it to finish.

![A long-running request submitted by a client handled by async processing in the background without blocking with the client checking back or getting notified when it completes](../images/async-processing/1785914590939-91549282.png)

*This is exactly what async processing does: handling a long-running task in the background so the client is never stuck waiting.*

---

## 1. Introduction

### 1.1 What is it?

Async processing handles a long-running task in the background. The server accepts the request and returns a job ID straight away. The client moves on and later checks the status or receives a notification when the job is done. This is different from Python's async and await keywords. Those let one process juggle many waiting operations at the same time. Async processing here is an API design pattern where the work outlives the original HTTP request.

### 1.2 Why does it exist?

Async processing exists because some tasks genuinely take a long time. Summarising a 200 page PDF or running a deep research style model call can take minutes. HTTP connections through load balancers and proxies often time out after 30 to 60 seconds. Mobile users lose network in the middle. Holding a connection open that long also ties up server resources. Returning a job ID and finishing the work in the background solves all of these.

### 1.3 Why should you learn it?

This connects directly to the batch API covered in the OpenAI APIs module which is itself a form of async processing applied to bulk requests. Almost every serious AI feature such as document analysis or video transcription or long agent runs uses this pattern. Knowing how to design the submit and status endpoints is a common backend interview question too.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Dropping off dry cleaning and picking it up later instead of standing at the counter while it's cleaned is exactly the pattern async processing follows: submit the task move on and check back later.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's contract analysis feature took three to five minutes per document and users had to keep the browser tab open the whole time. Many requests failed when the load balancer timed out at 60 seconds. Moving the analysis to a background worker that returned a job ID at once and emailed the user on completion made the feature reliable and usable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Streaming covered in the previous lesson progressively delivers a response while the client stays connected. Async processing instead lets the client disconnect entirely and check back later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Background task | A unit of work processed outside the immediate request-response cycle |
| Job ID | A unique identifier returned on submission that the client uses to check status |
| 202 Accepted | The HTTP status that means the request was accepted for processing but is not finished yet |
| Polling | The client periodically checking whether a background task has finished |
| Webhook | An HTTP request the server sends to a URL the client registered once a task completes |
| Job queue | A durable list of pending jobs that workers pull from such as Redis or SQS |

### 3.2 Fundamental principles

Synchronous processing has the client wait until the whole task finishes. Async processing instead lets the client move on while the task runs in the background. The server must store the job state somewhere both the API and the worker can reach. Each job moves through clear states such as queued then running then complete or failed. Every job must reach a final state even when the worker crashes.

![Synchronous processing having the client wait until the whole task finishes compared with async processing letting the client move on while the task runs in the background](../images/async-processing/1785914592807-884508695.png)

*This comparison shows exactly what makes async processing valuable: the client is never stuck waiting for a long task.*

### 3.3 Important components

- A task submission endpoint accepting the request and starting background processing.
- A background worker actually performing the long-running task.
- A status or notification mechanism letting the client learn when the task is done.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Client submits a long-running request.
> - Server immediately acknowledges and starts background processing.
> - The task runs in the background without blocking the client.
> - Client polls or is notified once the task completes.

### 4.2 Internal processing

The client submits a long-running request. The server validates it and stores a job record with status queued and returns 202 with the job ID. A worker picks the job up and marks it running. When it finishes it saves the result and marks it complete or failed. The client then polls a status endpoint or is notified by webhook.

![Client submitting a long-running request server immediately acknowledging and starting background processing task running without blocking the client client polling or being notified once complete](../images/async-processing/1785914594433-411074473.png)

*This flow is exactly the practical process behind handling a long-running task without making the client wait.*

### 4.3 Data flow

Common async processing patterns include polling where the client periodically checks task status. Webhooks have the server notify the client when the job is done. Job queues let background workers process tasks over time and retry failures. Many systems combine them by using a queue internally and offering both polling and webhooks to clients.

![Common async processing patterns including polling client periodically checks task status webhooks server notifies the client when done and job queues background workers process tasks over time](../images/async-processing/1785914596112-587907805.png)

*Recognizing these patterns together is exactly what a developer needs to implement async processing effectively.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing to handle a long-running task submits and acknowledges it immediately. A background worker processes the task without blocking the client and the client retrieves the result via polling or a notification.

![An application needing to handle a long-running task task submitted and acknowledged immediately background worker processing the task without blocking the client client retrieving the result via polling or a notification](../images/async-processing/1785914597798-45855636.png)

*This end-to-end view is exactly how async processing fits into a real application handling a genuinely long-running task.*

### 5.2 Component interaction

- The next lesson covers caching which avoids repeated work for the same request.
- The previous lesson on streaming keeps the client connected and sends tokens as they arrive. Async processing lets the client disconnect completely.
- This connects directly to the batch API covered in the OpenAI APIs module as a bulk-focused application of async processing.
- It also connects to idempotency covered in the API Request & Response module since retrying a submission must not start the same job twice.

### 5.3 Scalability considerations

Background workers can scale independently of the request-handling layer letting async processing absorb bursts of long-running work without slowing down other requests.

### 5.4 Where it fits in production

Production applications use async processing for any task too slow to handle within a normal request-response cycle. A practical rule is to go async when the p95 duration of a task is more than a few seconds or when it can exceed your proxy timeout.

---

## 6. Examples

### 6.1 Beginner example

Submitting a document analysis task and polling for its status every few seconds. The client stops polling once the status is complete or failed and shows a spinner in between.

### 6.2 Intermediate example

Registering a webhook URL that gets called automatically once a background task finishes. The receiving server must verify a signature on the webhook so attackers cannot send fake completion events. It must also handle the same event arriving twice.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Responses API supports a background mode for long model runs. You create the response with background set to true and get back an ID with status queued. You then retrieve it later until the status is completed. Section 7.3 shows this with a polling loop that backs off between checks.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable FastAPI example. POST /jobs returns 202 with a job ID and runs the work as a background task. GET /jobs/{job_id} returns the current status. The file tests itself with FastAPI's TestClient.

```python
import time
import uuid

from fastapi import BackgroundTasks, FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()
jobs = {}


def summarise_document(job_id, text):
    jobs[job_id]["status"] = "running"
    try:
        time.sleep(0.2)
        summary = " ".join(text.split()[:5]) + "..."
        jobs[job_id].update(status="complete", result=summary)
    except Exception as error:
        jobs[job_id].update(status="failed", error=str(error))


@app.post("/jobs", status_code=202)
def create_job(payload: dict, background_tasks: BackgroundTasks):
    job_id = str(uuid.uuid4())
    jobs[job_id] = {"status": "queued", "result": None}
    background_tasks.add_task(summarise_document, job_id, payload["text"])
    return {"job_id": job_id, "status_url": f"/jobs/{job_id}"}


@app.get("/jobs/{job_id}")
def get_job(job_id: str):
    if job_id not in jobs:
        raise HTTPException(status_code=404, detail="job not found")
    return jobs[job_id]


if __name__ == "__main__":
    client = TestClient(app)
    created = client.post("/jobs", json={"text": "Quarterly sales in Pune grew because of new dealer partnerships"})
    print(created.status_code, list(created.json()))
    job = client.get(created.json()["status_url"]).json()
    print(job)

```

### 7.2 Code explanation

- create_job stores a queued record and schedules summarise_document with BackgroundTasks then returns 202 straight away.
- summarise_document marks the job running and then complete or failed so it always reaches a final state.
- get_job returns 404 for unknown IDs and the stored record otherwise.
- TestClient runs background tasks before it returns the response so the first status check already shows complete. On a real server the first check would usually show queued or running.
- BackgroundTasks runs inside the web process and the jobs dict lives in memory. For real systems use a durable queue and store such as Redis or a database so jobs survive restarts and can run on separate worker machines.

```text
202 ['job_id', 'status_url']
{'status': 'complete', 'result': 'Quarterly sales in Pune grew...'}
```

### 7.3 Polling a provider's background job

The same pattern applies when you are the client. This uses the OpenAI Responses API background mode and polls with exponential backoff capped at 30 seconds. It needs an API key so it is shown without output.

```python
import time

from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5",
    input="Write a detailed market report on electric scooters in India.",
    background=True,
)

delay = 2
while response.status in ("queued", "in_progress"):
    time.sleep(delay)
    delay = min(delay * 2, 30)
    response = client.responses.retrieve(response.id)

if response.status == "completed":
    print(response.output_text)
else:
    print("job ended with status", response.status)

```

### 7.4 Best coding practices

- Return a job ID immediately and never make the client wait synchronously for a long task.
- Make sure every job ends in complete or failed and store the error message for failed jobs.
- Poll with a growing interval or use webhooks so status checks do not flood the server.
- Accept an idempotency key on submission so a retried request returns the existing job instead of creating a second one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Celery and RQ and Dramatiq and arq are popular Python task queues for background workers.
- Redis and RabbitMQ and Amazon SQS are common brokers that hold pending jobs.
- FastAPI BackgroundTasks is fine for short fire and forget work inside one process.

### 8.2 Frameworks

Workflow engines such as Temporal and Prefect manage long multi step jobs with retries and durable state. They are useful when a job has many steps such as fetch then chunk then embed then summarise.

### 8.3 Tools

Task monitoring dashboards such as Flower for Celery are commonly used to track background task volume and status and failure rate.

### 8.4 When to use each

Use BackgroundTasks for small tasks where losing a job on restart is acceptable. Use a real queue with separate workers for anything users are waiting on. Use a workflow engine when jobs have many steps that must survive crashes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Async processing lets a client move on immediately instead of waiting for a long task.
- Background workers can scale independently to absorb bursts of long-running work.

### 9.2 Drawbacks

- The client needs additional logic to poll for status or handle a notification.
- Async processing adds infrastructure complexity compared to a simple synchronous request.

### 9.3 Trade-offs

Async processing trades some added client-side and infrastructure complexity for the ability to handle genuinely long-running tasks smoothly.

### 9.4 Common mistakes

- Polling for task status far too frequently adding unnecessary load.
- Not handling the case where a background task fails leaving the client waiting indefinitely.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses async processing for genuinely long tasks prefers webhooks over aggressive polling and always handles task failure clearly.

### 10.2 Optimization techniques

Use a reasonable polling interval or webhooks where supported to avoid unnecessary repeated status check requests.

### 10.3 Performance recommendations

Scale background workers independently based on task queue depth keeping processing time predictable under load.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Batch API processes large files of requests asynchronously within 24 hours. The Responses API also has a background mode for single long running model calls that you poll by ID.

### 11.2 Stripe

Stripe uses webhooks extensively to notify applications of asynchronous payment events and signs every webhook so receivers can verify it.

### 11.3 GitHub

GitHub Actions runs CI builds asynchronously. GitHub sends webhooks such as workflow_run events so other systems can react when a run finishes.

### 11.4 AssemblyAI

Speech to text APIs such as AssemblyAI accept an audio file and return a transcript ID. You poll for the result or register a webhook that is called when the transcript is ready.

### 11.5 Production architecture

A typical production architecture accepts a job and writes it to a queue and a database. Scalable background workers process the queue. Clients learn the outcome through a status endpoint or a signed webhook.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that submits a sample async task and polls for its completion status.

### 12.2 Step-by-step implementation

1. Write a FastAPI app with POST /jobs that returns 202 and a job ID.
2. Add GET /jobs/{job_id} that returns queued or running or complete or failed.
3. Make the worker fail for one input and confirm the job ends as failed with an error message.
4. Write a client that polls with exponential backoff and stops on a final state.
5. Discuss when you would use a webhook instead of polling and how you would verify it.

### 12.3 Production-ready approach

A production-ready approach uses a proper task queue scalable background workers and webhooks where possible to minimize unnecessary polling.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client polling forever because a worker crashed and never updated the job status. Fix it with a timeout that marks jobs failed when they stay running too long.

### 13.2 Debugging techniques

When a task seems stuck check the background worker logs directly to see whether it actually failed silently.

### 13.3 Monitoring

Monitor task queue depth processing time and failure rate especially under high load.

### 13.4 Logging

Log every task submission its processing steps and its final status supporting debugging of stuck or failed tasks.

### 13.5 Security

Ensure only the original requester can check or retrieve the result of a background task. Use random job IDs such as UUIDs rather than counting numbers and check ownership on every status request. Verify signatures on incoming webhooks.

### 13.6 Cost optimization

Scale background workers to match actual task queue depth avoiding paying for idle capacity during low-traffic periods.

---

## 14. Summary

### 14.1 Key takeaways

- Async processing handles a long-running task in the background without blocking the client.
- The server returns 202 with a job ID and the client polls or receives a webhook.
- Every job must reach a final state of complete or failed.
- Background workers scale independently of the request handling layer.

### 14.2 Important points to remember

- Return a task identifier immediately never blocking the client for a long task.
- Prefer webhooks over frequent polling where possible.
- The next lesson covers caching avoiding repeated work for the same request.

### 14.3 Quick revision

Async processing handles a long-running task in the background letting the client move on and check back via polling or a webhook. The next lesson covers caching avoiding repeated work for the same request.

