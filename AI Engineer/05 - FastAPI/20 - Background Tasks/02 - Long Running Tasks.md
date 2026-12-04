# Long Running Tasks

*AI Engineer › FastAPI › Background Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/long-running-tasks

The previous topic showed that BackgroundTasks fits quick work that finishes in a few seconds. A job that takes minutes such as transcoding a video or generating a large report or running a batch of LLM calls needs a different pattern.

The standard approach accepts the job at once and returns a job id with status 202 Accepted. A separate worker does the heavy work and the client checks progress through a status endpoint. No single HTTP request has to stay open for minutes.

![A client submitting a job to a task queue checking status by polling or getting notified](../images/long-running-tasks/1786058225879-640895093.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An online coaching platform let teachers upload recorded classes. The upload endpoint converted each video to several qualities before replying. Short clips worked but a 90 minute class took about six minutes. The load balancer cut the connection after 60 seconds and teachers saw an error even though the conversion kept running. Many uploaded the same class again and the servers did the same work twice. The team changed the flow. The endpoint now saves the file and returns a job id in under a second. Celery workers do the conversion and the app shows a progress bar by checking the job status every few seconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Clients and proxies and load balancers all expect a request to finish within a bounded time often 30 to 60 seconds. Long work inside a request leads to timeouts and duplicate retries and servers tied up holding connections open.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The job and status pattern separates accepting work from doing it. The API stays fast and the heavy work runs in workers that can be scaled and retried and restarted on their own.

---

## 2. Core Concepts

### 2.1 Accept then process separately

The submit endpoint checks the input and stores a job record with status queued and hands the work to a queue. It replies with status code 202 Accepted which means the request was received but not yet completed. The response contains the job id and usually a status URL. Many APIs also put that URL in a `Location` header.

### 2.2 A dedicated task queue

A task queue such as Celery or RQ or Dramatiq stores jobs in a broker such as Redis or RabbitMQ. Worker processes on the same or other machines pull jobs from the broker and run them. Because the job is stored outside the API process it survives an API restart. Failed jobs can be retried automatically and you can add more workers when the queue grows.

### 2.3 Polling for status

The client calls `GET /jobs/{id}` every few seconds. The response says queued or processing or completed or failed and often a progress percentage. When the job completes it includes the result or a link to download it. The API can send a `Retry-After` header to suggest how long the client should wait before asking again.

### 2.4 Alternatives to polling

Polling is simple but wastes some requests. The server can instead push updates over WebSockets or Server Sent Events which later modules cover. For server to server integrations a webhook works well. The client gives a callback URL and the server calls it once when the job finishes.

| Job Duration | Fitting Approach |
|---|---|
| Under a second or two | Do it inside the request |
| A few seconds and losing it now and then is acceptable | BackgroundTasks |
| Minutes or must not be lost | Job and status pattern with a task queue and separate workers |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a long-running job**
> 
> - The client sends the job request.
> - The API stores a job record and puts the job on a queue and returns 202 with the job id.
> - A worker picks up the job and updates its status and progress as it goes.
> - The client polls the status endpoint with the job id.
> - When the status is completed the client fetches the result. If it is failed the client shows the error or retries.

![A POST creating a job and returning an id a GET checking status repeated until genuinely complete](../images/long-running-tasks/1786058227932-956899546.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Quick work still fits BackgroundTasks while heavy work that takes minutes needs a task queue and workers.

![BackgroundTasks fitting quick seconds-long work a genuinely heavy job needing a real task queue instead](../images/long-running-tasks/1786058229652-934314221.png)

A typical setup has four parts. The FastAPI app accepts jobs and answers status checks. A broker such as Redis holds the queue. One or more worker processes run the jobs. A database or result backend stores job status and results. Each part can be scaled on its own so a burst of uploads only needs more workers and not more API servers.

---

## 5. Examples

### 5.1 A simple example

A report endpoint that returns 202 with a Location header and a status endpoint that returns 404 for unknown ids. BackgroundTasks stands in for a real queue here to keep the example small.

```python
import uuid

from fastapi import BackgroundTasks, FastAPI, HTTPException, Response
from fastapi.testclient import TestClient

app = FastAPI()
jobs: dict[str, dict] = {}


def build_report(job_id: str, month: str):
    jobs[job_id]["status"] = "processing"
    jobs[job_id]["result"] = f"/downloads/report-{month}.csv"
    jobs[job_id]["status"] = "completed"


@app.post("/reports", status_code=202)
def create_report(month: str, background_tasks: BackgroundTasks, response: Response):
    job_id = uuid.uuid4().hex[:8]
    jobs[job_id] = {"status": "queued", "result": None}
    background_tasks.add_task(build_report, job_id, month)
    response.headers["Location"] = f"/reports/{job_id}"
    return {"job_id": job_id, "status": "queued"}


@app.get("/reports/{job_id}")
def report_status(job_id: str):
    job = jobs.get(job_id)
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")
    return job


client = TestClient(app)
created = client.post("/reports", params={"month": "2026-10"})
print(created.status_code, created.json()["status"], created.headers["location"].startswith("/reports/"))
print(client.get(created.headers["location"]).json())
print(client.get("/reports/unknown").status_code)

```

Output:

```text
202 queued True
{'status': 'completed', 'result': '/downloads/report-2026-10.csv'}
404
```

The status already shows completed because TestClient waits for background tasks to finish before returning. With a real server the first status check would usually show queued or processing.

### 5.2 A slightly bigger example

A video job using Celery with Redis. The worker reports progress with `update_state` and the API reads it with `AsyncResult`. Run Redis and start the worker with `celery -A tasks worker` and the API with uvicorn. First the task file `tasks.py`.

```python
import time

from celery import Celery

celery_app = Celery(
    "video_jobs",
    broker="redis://localhost:6379/0",
    backend="redis://localhost:6379/1",
)


@celery_app.task(bind=True)
def process_video(self, filename: str) -> dict:
    total_steps = 4
    for step in range(1, total_steps + 1):
        time.sleep(30)
        self.update_state(state="PROGRESS", meta={"progress": step * 100 // total_steps})
    return {"result_url": f"/downloads/{filename}.mp4"}

```

Then the API file `main.py`.

```python
from celery.result import AsyncResult
from fastapi import FastAPI

from tasks import celery_app, process_video

app = FastAPI()


@app.post("/videos", status_code=202)
def submit_video(filename: str):
    task = process_video.delay(filename)
    return {"job_id": task.id, "status_url": f"/videos/{task.id}"}


@app.get("/videos/{job_id}")
def video_status(job_id: str):
    result = AsyncResult(job_id, app=celery_app)
    if result.state == "PROGRESS":
        return {"status": "processing", "progress": result.info["progress"]}
    if result.state == "SUCCESS":
        return {"status": "completed", "progress": 100, **result.result}
    if result.state == "FAILURE":
        return {"status": "failed", "error": str(result.result)}
    return {"status": "queued", "progress": 0}

```

Celery reports an unknown job id as PENDING so this status endpoint answers queued for it. A production app keeps its own jobs table so it can return 404 for ids it never created.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Batch API follows this pattern. You upload a file of requests and create a batch and get back a batch id. The batch moves through statuses such as validating and in_progress and completed and you retrieve the batch to check it. Results arrive within a 24 hour window. Cloud services such as AWS Elastic Transcoder and video platforms work the same way for media processing.

---

## 6. Code Implementation

A complete job and status service without Redis so you can run it anywhere. A worker thread started in the app lifespan reads job ids from a queue and updates progress. Swap the thread and the dictionary for Celery and a database in production.

```python
import queue
import threading
import time
import uuid
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException

jobs: dict[str, dict] = {}
work_queue: queue.Queue = queue.Queue()


def worker():
    while True:
        job_id = work_queue.get()
        if job_id is None:
            break
        job = jobs[job_id]
        job["status"] = "processing"
        for step in range(1, 5):
            time.sleep(0.2)
            job["progress"] = step * 25
        job["status"] = "completed"
        job["result_url"] = f"/downloads/{job_id}.mp4"


@asynccontextmanager
async def lifespan(app: FastAPI):
    thread = threading.Thread(target=worker, daemon=True)
    thread.start()
    yield
    work_queue.put(None)
    thread.join()


app = FastAPI(lifespan=lifespan)


@app.post("/videos", status_code=202)
def submit_video(filename: str):
    job_id = uuid.uuid4().hex[:8]
    jobs[job_id] = {"status": "queued", "progress": 0, "file": filename, "result_url": None}
    work_queue.put(job_id)
    return {"job_id": job_id, "status_url": f"/videos/{job_id}"}


@app.get("/videos/{job_id}")
def video_status(job_id: str):
    job = jobs.get(job_id)
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")
    return job


```

Start it with `uvicorn main:app` and submit a job with `curl -X POST "localhost:8000/videos?filename=lecture.mov"`. Then call the status URL a few times and watch the progress climb.

---

## 7. Libraries & Ecosystem

- Celery is the most widely used Python task queue with retries and scheduling and result backends.
- RQ is a simpler Redis based queue and Dramatiq and arq are other popular choices. arq is built for asyncio.
- Redis and RabbitMQ are common brokers that hold the queued jobs.
- Flower is a web dashboard for watching Celery workers and tasks.
- WebSockets and Server Sent Events can push progress instead of polling.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No request waits for long work so timeouts disappear.
- Clients can show real progress and users can leave and come back.
- Jobs survive API restarts and can be retried when they live in a durable queue.
- Workers scale separately from the API.

### 8.2 Limitations

- More moving parts to run and monitor such as a broker and workers and a result store.
- Polling adds extra requests and a small delay before the client notices completion.
- Job status must live in a shared durable store. An in memory dictionary does not work with several API processes.
- Jobs that are retried must be safe to run twice which is called idempotency.

### 8.3 Alternatives to consider

For frequent progress updates use WebSockets or Server Sent Events to push changes. For server to server work use webhooks. Managed services such as AWS SQS with Lambda or Google Cloud Tasks remove the need to run your own broker and workers.

---

## 9. Best Practices

- Return 202 Accepted with the job id and a status URL.
- Use a durable task queue for anything that takes more than a few seconds or must not be lost.
- Store job status in a database or result backend that every API process can read.
- Include progress and a clear error message in the status response.
- Make tasks idempotent and set time limits so stuck jobs fail instead of running forever.

---

## 10. Real Company Usage

OpenAI's Batch API and many video and document processing services use the submit then check status pattern.

Microsoft's REST API guidelines describe long running operations that return 202 with a status URL that clients poll.

Data export and report features in SaaS products usually queue the export and email or notify the user when the file is ready.

---

## 11. Hands-on Project

Run the complete service from section 6 together with a polling client. The client submits a video and polls the status every 50 ms and prints each new status and progress value it sees.

```python
import queue
import threading
import time
import uuid
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

jobs: dict[str, dict] = {}
work_queue: queue.Queue = queue.Queue()


def worker():
    while True:
        job_id = work_queue.get()
        if job_id is None:
            break
        job = jobs[job_id]
        job["status"] = "processing"
        for step in range(1, 5):
            time.sleep(0.2)
            job["progress"] = step * 25
        job["status"] = "completed"
        job["result_url"] = f"/downloads/{job_id}.mp4"


@asynccontextmanager
async def lifespan(app: FastAPI):
    thread = threading.Thread(target=worker, daemon=True)
    thread.start()
    yield
    work_queue.put(None)
    thread.join()


app = FastAPI(lifespan=lifespan)


@app.post("/videos", status_code=202)
def submit_video(filename: str):
    job_id = uuid.uuid4().hex[:8]
    jobs[job_id] = {"status": "queued", "progress": 0, "file": filename, "result_url": None}
    work_queue.put(job_id)
    return {"job_id": job_id, "status_url": f"/videos/{job_id}"}


@app.get("/videos/{job_id}")
def video_status(job_id: str):
    job = jobs.get(job_id)
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")
    return job


with TestClient(app) as client:
    start = time.perf_counter()
    submitted = client.post("/videos", params={"filename": "lecture.mov"})
    print("submit answered in under 0.1s:", time.perf_counter() - start < 0.1)

    seen = []
    while True:
        job = client.get(submitted.json()["status_url"]).json()
        step = (job["status"], job["progress"])
        if step not in seen:
            seen.append(step)
            print(step)
        if job["status"] == "completed":
            break
        time.sleep(0.05)
    print("result:", job["result_url"].endswith(".mp4"))

```

Output:

```text
submit answered in under 0.1s: True
('processing', 0)
('processing', 25)
('processing', 50)
('processing', 75)
('completed', 100)
result: True
```

On a slower machine you may also see `('queued', 0)` before processing starts. As an extension add a failed status by raising an error in the worker for files ending in .exe and catch it so the job records the error message.

---

## 12. Production Tips & Debugging

- If jobs vanish after a restart the job status lives in memory. Move it to a database or result backend.
- If jobs stay queued forever check that workers are running and connected to the same broker URL.
- If one job keeps failing and retrying set a retry limit and a time limit on the task.
- Send Retry-After or document a sensible polling interval so clients do not poll every few milliseconds.

> **Common mistake**
> 
> Running a multi minute job inside one HTTP request or inside BackgroundTasks and assuming it is safe. The request times out at the proxy or load balancer and a restart loses the work. Accept the job and process it in a durable queue.

---

## 13. Summary

The job and status pattern handles long running work by accepting it at once with 202 and letting the client check progress separately while workers do the heavy lifting.

- Use a durable task queue such as Celery for work that takes minutes or must not be lost.
- Store job status where every API process can read it and include progress and errors.
- Polling is simple while WebSockets and webhooks push updates instead.
- The next topic covers Email Sending which is a common focused use of background work.

