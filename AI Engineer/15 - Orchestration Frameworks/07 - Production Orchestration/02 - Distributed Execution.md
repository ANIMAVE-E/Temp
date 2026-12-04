# Distributed Execution

*AI Engineer › Orchestration Frameworks › Production Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/distributed-execution

The previous lesson on Scalability showed how far one machine with async workers can go and where shared limits appear. This lesson covers Distributed Execution: running the steps of orchestrated workflows on many separate machines and still getting one correct result.

![Coordinated work too large for any single machine to handle alone distributed execution spreading that work across many separate machines together real growing capacity achieved by combining many machines' power](../images/distributed-execution/1785999128165-776174380.png)

*This is exactly what distributed execution provides: spreading coordinated work across many separate machines to achieve capacity no single machine could reach alone.*

---

## 1. Introduction

### 1.1 What is it?

Distributed Execution means splitting orchestration work so that different machines (or processes in different containers) execute different steps or different pieces of data at the same time. A coordinator or a shared queue hands out the work, the workers report results back, and something combines those results. The machines talk only over the network so the design must cope with slow messages, lost workers and duplicate deliveries.

### 1.2 Why does it exist?

One machine has fixed CPU, memory, GPU and network capacity. Async code helps with waiting on APIs but it cannot help when the work itself is heavy: embedding a million documents, running local models, parsing large PDFs or serving thousands of long agent runs at once. Distribution also gives fault tolerance because if one machine dies the others carry on and its work can be reassigned.

### 1.3 Why should you learn it?

Most real AI systems are distributed even if they do not look like it. An ingestion pipeline embeds documents on a GPU worker pool, an agent service runs on several containers, and a vector database runs on its own cluster. Understanding partitioning, coordination and failure handling helps you read these systems, debug them and avoid the classic bugs such as lost work and duplicated side effects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> India Post does not give one postman all the letters of a city. Letters are sorted by PIN code and each beat postman gets one bundle. If a postman falls sick the head office hands his bundle to someone else the next morning. The sorting rule is partitioning, the head office is the coordinator, and reassigning the bundle is failure handling. Distributed execution uses the same three ideas for computing work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup needed to chunk and embed 2 million court judgments for a RAG system. On one GPU machine the job would take about nine days. They split the judgments into 400 shards of 5,000 files and ran them on 20 GPU workers pulling shards from a queue. The job finished in about half a day. Two workers crashed during the run and their shards were picked up again by others. Because each shard wrote its vectors with a stable ID per chunk the reruns overwrote rather than duplicated data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Scalability tells you when one machine is no longer enough. Distributed Execution is how you actually use many machines without losing, duplicating or corrupting work. The hard part is not starting more machines. It is coordination: who does which piece, how results come back, and what happens when a piece fails halfway.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Worker | A process on some machine that executes tasks it is given |
| Coordinator | The component that splits work, assigns it and collects results (also called driver or scheduler) |
| Partitioning (sharding) | Dividing a workload into pieces so each piece can run on a different worker |
| Fan out and fan in | Sending pieces to many workers and then combining their results (covered in Workflow Patterns) |
| At least once delivery | A task may run more than once after a failure so it must be safe to repeat |
| Idempotent task | A task that gives the same end state no matter how many times it runs |
| Data locality | Running work close to the data it needs to avoid moving large data over the network |

### 3.2 Fundamental principles

There are two common ways to distribute orchestration. Data parallel distribution runs the same step on many pieces of data, for example embedding 400 shards of documents. Task parallel distribution runs different steps or different workflow runs on different workers, for example agent runs for different users spread across a worker pool. Both rely on the fan out and fan in pattern from Module 2.

Three rules hold in every distributed design. First, every piece of work must be assigned to some worker. Uneven or buggy splitting silently drops work. Second, any worker can fail at any time so the coordinator must detect missing results and reassign them. Third, a reassigned task may run twice, so tasks should be idempotent: write results with stable IDs and guard side effects such as emails and payments.

![Scalability covered in the previous lesson being the general goal of handling growing load compared with Distributed Execution being one specific concrete technique for actually achieving that scale](../images/distributed-execution/1785999130198-406438793.png)

*This comparison shows exactly how distributed execution turns the general goal covered in the previous lesson into a concrete practical technique.*

### 3.3 Important components

- Coordinator: splits the work, tracks which pieces are done and reassigns failed pieces.
- Workers: stateless processes that run tasks and report results.
- Work channel: direct RPC calls from the coordinator or a shared queue workers pull from.
- Result store: a database, object storage or the coordinator's memory where results land.
- Shared state: checkpoints for long workflows so another worker can resume a run.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The coordinator splits the workload into pieces by data (shards) or by task (workflow runs or steps).
> - Pieces are sent to workers directly or placed on a queue that workers pull from.
> - Each worker runs its piece and writes the result with a stable ID.
> - The coordinator tracks which pieces finished and retries or reassigns pieces whose worker failed or timed out.
> - When every piece is done the coordinator combines the results (fan in) and the workflow continues.

### 4.2 Internal processing

Inside a worker the task is ordinary code: call a model, embed chunks, run a tool. The distributed part lives around it. The coordinator keeps a table of pieces with status pending, running, done or failed. A heartbeat or timeout tells it when a running piece is probably lost. Results arrive in any order so the combine step must not depend on arrival order.

![Coordinated work grows beyond what one single machine can handle alone the work getting distributed across several separate machines running together checking if the distributed machines successfully coordinate and combine their individual results the combined system achieving far greater capacity than any single machine could if yes poor coordination across machines corrupting or losing real results if no](../images/distributed-execution/1785999131818-912133488.png)

*This flow is exactly the practical process behind distributing work across many machines to achieve genuinely greater capacity.*

### 4.3 Data flow

Data moves in two directions. Small instructions such as shard IDs or file paths travel to workers, while the big data (documents, embeddings) is read and written by workers directly from shared storage such as S3 or a database. Only small results or status updates go back to the coordinator. Sending large payloads through the coordinator is a common bottleneck because it turns the coordinator into a single overloaded machine.

![Why distributed execution matters for genuinely large-scale work including some real workloads genuinely exceeding what any single machine could ever handle combining many machines' capacity achieving scale no single machine alone ever could and turning Scalability covered in the previous lesson from a goal into a concrete real technique](../images/distributed-execution/1785999133572-956940825.png)

*Recognizing these benefits together is exactly why distributed execution serves as the concrete mechanism actually achieving scalability in practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A coordinator service creates shard records in a database and pushes shard IDs onto a queue. A pool of worker containers on several machines pulls shard IDs, reads input files from object storage, calls embedding or chat models, writes outputs back with stable IDs and marks the shard done. The coordinator watches shard status, requeues shards that time out and triggers the final combine step once all shards are done.

![A large coordinated workload getting divided across several separate machines each machine processing its own assigned portion of the work independently a coordination layer combining every machine's individual results together one complete correct result emerging from the combined distributed effort](../images/distributed-execution/1785999135354-975321519.png)

*This end-to-end view is exactly how distributed execution divides and combines work across many machines into one correct complete result.*

### 5.2 Component interaction

- The next lesson covers Queue-Based Workflows managing distributed work through a reliable shared queue.
- It turns Scalability covered in the previous lesson from a goal into a concrete real technique.
- It connects to High Availability covered elsewhere in this module sharing related infrastructure principles.

### 5.3 Scalability considerations

Adding workers helps until something shared saturates: the queue, the database that stores status, the object store or the model provider's rate limit. Make shards large enough that scheduling overhead is small (seconds to minutes of work each) and small enough that a retry after a failure is cheap. Very uneven shards leave most workers idle while one straggler finishes.

### 5.4 Where it fits in production

In AI systems distributed execution shows up in batch jobs (embedding, evaluation runs, data labelling with LLMs), in serving (many agent workers behind a load balancer) and in model inference (a model served across several GPUs). The next lesson on Queue-Based Workflows covers the most common work channel between coordinators and workers.

---

## 6. Examples

### 6.1 Beginner example

The first job of any distributed design is a correct split. The naive approach divides the list into equal slices using integer division which silently drops the remainder. Round robin splitting covers every item.

```python
tasks = list(range(103))
num_machines = 4

batch_size = len(tasks) // num_machines
naive = [tasks[i * batch_size:(i + 1) * batch_size] for i in range(num_machines)]
print("naive split covers", sum(len(b) for b in naive), "of", len(tasks), "tasks")

round_robin = [tasks[i::num_machines] for i in range(num_machines)]
print("round robin sizes", [len(b) for b in round_robin])
print("round robin covers", sum(len(b) for b in round_robin), "of", len(tasks), "tasks")
```

```text
naive split covers 100 of 103 tasks
round robin sizes [26, 26, 26, 25]
round robin covers 103 of 103 tasks
```

### 6.2 Intermediate example

For task parallel work you often need the same key to land on the same worker every time, for example so one user's conversation is processed in order. A stable hash of the key does this. Python's built in hash() is randomised per process for strings so it must not be used across machines. A hash such as SHA-256 gives the same answer everywhere.

```python
import hashlib


def worker_for(key, num_workers):
    digest = hashlib.sha256(key.encode()).hexdigest()
    return int(digest, 16) % num_workers


for user in ["user-17", "user-42", "user-99", "user-17"]:
    print(user, "-> worker", worker_for(user, 3))
```

```text
user-17 -> worker 2
user-42 -> worker 0
user-99 -> worker 0
user-17 -> worker 2
```

Simple modulo hashing reshuffles most keys when the number of workers changes. Systems that add and remove workers often use consistent hashing instead so only a small share of keys move.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider an evaluation team that scores every new prompt version on 50,000 test questions with an LLM judge. One process with async calls was limited by a single API key's rate limit and took a whole day. They split the questions into 100 shards, ran 10 worker containers each with its own model deployment and wrote every score with the key question ID plus prompt version. A failed container only cost a rerun of its current shard and the reruns overwrote rather than duplicated scores. A full evaluation now finishes in a couple of hours.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example uses separate processes from ProcessPoolExecutor to stand in for separate machines. It splits 103 documents into shards, counts words in each shard on a different process, simulates one worker failure and lets the coordinator retry that shard.

```python
from concurrent.futures import ProcessPoolExecutor


def make_shards(items, num_shards):
    return [items[i::num_shards] for i in range(num_shards)]


def process_shard(shard_id, docs, attempt):
    if shard_id == 2 and attempt == 1:
        raise RuntimeError("worker lost connection")
    return shard_id, sum(len(doc.split()) for doc in docs)


def run_distributed(docs, num_workers, max_attempts=2):
    shards = make_shards(docs, num_workers)
    results = {}
    pending = {shard_id: 1 for shard_id in range(len(shards))}
    with ProcessPoolExecutor(max_workers=num_workers) as pool:
        while pending:
            futures = {
                shard_id: pool.submit(process_shard, shard_id, shards[shard_id], attempt)
                for shard_id, attempt in pending.items()
            }
            next_pending = {}
            for shard_id, future in futures.items():
                try:
                    sid, words = future.result()
                    results[sid] = words
                except RuntimeError as err:
                    attempt = pending[shard_id]
                    print(f"shard {shard_id} failed on attempt {attempt}: {err}")
                    if attempt < max_attempts:
                        next_pending[shard_id] = attempt + 1
            pending = next_pending
    return results, len(shards)


if __name__ == "__main__":
    docs = [f"document {i} " + "word " * (i % 7) for i in range(103)]
    results, num_shards = run_distributed(docs, num_workers=4)
    for shard_id in sorted(results):
        print(f"shard {shard_id}: {results[shard_id]} words")
    print(f"completed {len(results)} of {num_shards} shards")
    print(f"total words: {sum(results.values())}")
    print(f"check: {sum(len(d.split()) for d in docs)}")
```

```text
shard 2 failed on attempt 1: worker lost connection
shard 0: 127 words
shard 1: 132 words
shard 2: 130 words
shard 3: 121 words
completed 4 of 4 shards
total words: 510
check: 510
```

### 7.2 Code explanation

- make_shards uses round robin slicing so all 103 documents are covered even though 103 is not divisible by 4. The earlier version of this lesson used integer division and would have dropped 3 documents.
- process_shard runs in another process. It raises an error for shard 2 on the first attempt to simulate a worker crash.
- run_distributed is the coordinator. It keeps a pending table of shard ID to attempt number, submits every pending shard, records results and resubmits failed shards until max_attempts.
- The final check compares the distributed total with a single process count. A check like this is cheap insurance that no shard was lost or counted twice.
- Real systems replace the process pool with machines, the futures with a queue or RPC, and the results dict with a database, but the coordinator logic stays the same.

### 7.3 Best coding practices

- Split work so every item is assigned exactly once and verify counts after the combine step.
- Make tasks idempotent by writing results with stable IDs.
- Pass references such as file paths or shard IDs to workers, not large payloads.
- Set a timeout per task and reassign tasks that exceed it.
- Use a stable hash such as SHA-256 rather than Python's hash() when routing keys across machines.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ray: a Python framework for distributed tasks and actors with @ray.remote functions. Widely used for batch inference, embedding jobs and model serving with Ray Serve.
- Dask: parallel pandas and NumPy style computation on clusters, handy for large data preparation.
- Celery: distributed task queue for Python with Redis or RabbitMQ brokers. Covered more in Queue-Based Workflows.
- concurrent.futures and multiprocessing: the standard library tools for spreading work over processes on one machine. Good for prototyping the coordinator logic.

### 8.2 Frameworks

Durable workflow engines such as Temporal store each workflow's progress so any worker can continue it after a crash. LangGraph's own Send API expresses map reduce style fan out inside a graph, and LangGraph's deployment platform runs graphs on several worker processes backed by Postgres and a task queue.

### 8.3 Tools

Kubernetes runs and restarts worker containers across machines. Managed services such as AWS Batch, Google Cloud Run jobs and Modal run large batch jobs on many machines without managing servers. Object storage such as Amazon S3 holds the large inputs and outputs that workers read and write.

### 8.4 When to use each

Use a process pool for work that fits on one machine. Use Celery or a queue with workers for many independent tasks. Use Ray or Dask for large data parallel Python jobs and GPU inference across a cluster. Use a durable workflow engine such as Temporal or LangGraph's platform for long multi step runs that must survive crashes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles workloads that exceed one machine's CPU, memory or GPU.
- Cuts wall clock time for large batch jobs from days to hours.
- Keeps the system running when individual machines fail.
- Lets different steps run on the right hardware, such as GPU workers for embeddings and cheap CPU workers for parsing.

### 9.2 Drawbacks

- Network calls fail, arrive late or arrive twice so every task needs timeout, retry and idempotency handling.
- Debugging is harder because one workflow's logs are spread over many machines.
- Coordination and data movement add overhead that can cancel the benefit for small jobs.
- More moving parts such as queues, workers and storage mean more things to operate and pay for.

### 9.3 Trade-offs

Distributed execution trades simplicity for capacity and fault tolerance. If a job fits on one machine with async code and a process pool keep it there. Distribute when the workload, the time limit or the need to survive machine failures demands it.

### 9.4 Common mistakes

- Splitting work with integer division and silently dropping the remainder.
- Assuming each task runs exactly once and creating duplicate rows, emails or payments on retry.
- Routing keys with Python's hash() which differs between processes.
- Sending large documents through the coordinator instead of shared storage.
- Creating one giant shard and many tiny ones so one straggler decides the total time.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is at least once delivery with idempotent tasks, timeouts plus reassignment for lost work, stable IDs for every output, and a final reconciliation step that checks counts or checksums against the input.

### 10.2 Optimization techniques

Let workers pull work from a queue instead of fixing assignments upfront so faster workers naturally take more shards. Keep shards roughly equal in cost, and split very large items such as huge PDFs into their own shards.

### 10.3 Performance recommendations

Reduce chatter between machines. Batch small tasks together, move code to the data rather than data to the code where possible, and keep results small. Measure the share of time spent on coordination versus useful work.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI has publicly said it uses Ray to coordinate distributed training work for its large models. Ray's documentation and Anyscale talks list OpenAI among its users.

### 11.2 Uber

Uber built Cadence, a distributed workflow engine that runs workflow steps on pools of stateless workers with durable state. Temporal was later created from Cadence by its original authors and is widely used for long running orchestration.

### 11.3 Anyscale and Ray

Ray came out of UC Berkeley's RISELab and is maintained by Anyscale. Its Ray Data and Ray Serve libraries are used for distributed batch inference and embedding generation, which is the data parallel pattern from this lesson.

### 11.4 Google

Google's MapReduce paper (2004) described splitting a job into map tasks over input shards, re executing tasks from failed machines and combining results in reduce tasks. Its ideas of partitioning, re execution and idempotent output still shape every distributed job system.

### 11.5 Celery community

Celery is the most widely used Python distributed task queue and many Django and FastAPI teams use it to push long LLM tasks onto worker machines behind Redis or RabbitMQ.

### 11.6 Amazon

AWS offers managed building blocks for this pattern: Amazon SQS for work queues, AWS Batch for large batch jobs, AWS Step Functions with its Distributed Map state for fanning out over millions of items, and S3 for shared input and output data.

### 11.7 Production architecture

A typical production architecture has a coordinator service, a queue or workflow engine, an autoscaled pool of stateless workers on several machines, object storage for large data, a database for task status and results, and a final reconciliation step that checks nothing was lost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini distributed embedding job on your laptop using processes as machines. Use a fake embed function so no model download or API key is needed.

### 12.2 Step-by-step implementation

1. Create 1,000 short documents and split them into 20 shards with round robin slicing.
2. Write a worker function that returns a fake vector for each document keyed by a stable document ID.
3. Run the shards on a ProcessPoolExecutor with 4 workers and make one shard fail randomly on its first attempt.
4. Add retries in the coordinator and store results in a dict keyed by document ID so reruns overwrite instead of duplicating.
5. Finish with a reconciliation check that the number of stored vectors equals the number of documents.

### 12.3 Production-ready approach

A production ready approach uses a queue or workflow engine instead of a local pool, idempotent tasks with stable output IDs, timeouts and reassignment, autoscaled workers, shared object storage for data and a reconciliation step at the end of every job.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are lost work from bad splitting, duplicated outputs after a retry, a stuck job waiting forever on a crashed worker because no timeout was set, and results combined in arrival order when the logic assumed input order.

### 13.2 Debugging techniques

Give every workflow run and every task a correlation ID and include it in all logs and traces so you can follow one run across machines. When a job is slow look at the task duration distribution to find stragglers. When numbers do not add up run the reconciliation check per shard to find which one is wrong.

### 13.3 Monitoring

Monitor tasks pending, running, done and failed, task duration percentiles, worker count and utilisation, retries per task and the age of the oldest pending task. A growing oldest task age is an early sign of stuck or lost work.

### 13.4 Logging

Log the task ID, shard ID, worker ID, attempt number, start and end time and result status for every task. Ship logs from all machines to one central place so they can be searched together.

### 13.5 Security

Workers on many machines widen the attack surface. Authenticate workers to the queue and storage with least privilege credentials, encrypt data in transit, never pass secrets inside task payloads, and keep each tenant's data in separate prefixes or tables so a bug in one shard cannot read another customer's documents.

### 13.6 Cost optimization

Use spot or preemptible instances for batch workers since retries already handle lost machines. Scale worker pools to zero when there is no work. Balance shards so you do not pay for idle machines waiting on one straggler.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed Execution runs workflow steps or data shards on many machines and combines the results.
- The coordinator splits work, tracks pieces, reassigns failures and combines results.
- Tasks may run more than once so they must be idempotent with stable output IDs.
- Split work so nothing is dropped and verify the total at the end.

### 14.2 Important points to remember

- Pass references to workers and keep large data in shared storage.
- Use timeouts and reassignment for lost workers.
- The next lesson covers Queue-Based Workflows which manage distributed work through a reliable shared queue.

### 14.3 Quick revision

Distributed Execution spreads orchestration work across many machines through a coordinator that partitions work, tracks it, retries failures and combines results. Correct splitting, idempotent tasks and reconciliation keep results correct. The next lesson covers Queue-Based Workflows which manage distributed work through a reliable shared queue.

