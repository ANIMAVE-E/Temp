# Fan-Out and Fan-In

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/fan-out-and-fan-in

A wedding photography studio app in Karnal lets photographers upload a full wedding album from their laptop. The app resizes every photo and adds the studio watermark. It also detects faces so guests can find their own pictures. Then it emails the couple a preview link.

The first version processed photos one after another. Each photo took about 6 seconds so a 400 photo album took about 40 minutes. In the wedding season dozens of albums arrived on the same evening. One night in November the waiting line reached six hours and angry photographers called the studio owner at midnight.

The fix was to **fan out**. The album job is now split into 400 small tasks that 40 workers process in parallel. A small piece then **fans in** by noticing when all 400 are finished and building the album. The same album now takes about two minutes.

![An album of 400 photos is uploaded and a splitter creates 400 tasks in a task queue then worker 1 and worker 2 up to worker 40 process them and an aggregator counts finished tasks and when 400 of 400 are done the album is ready and the couple gets an email](../images/fan-out-and-fan-in/overview.png)

*Split one big job into many tasks and collect the results*

This topic explains **fan out** and **fan in**. You will learn the two common meanings of fan out and how to split work well. You will also learn how to detect completion safely and how to handle failures and slow tasks. Finally you will see how to protect downstream systems from too much parallel load.

---

## 1. Two Meanings of Fan-Out

The word is used in two related ways.

| Meaning | What Happens | Example |
|---|---|---|
| Copy to many consumers | One message is copied to several independent receivers | An album uploaded event goes to processing and billing and analytics |
| Split the work | One large job is split into many smaller tasks run in parallel | 400 photos processed by 40 workers |

**Fan in** is the opposite step. Many results come back and are combined into one result or one decision. Copying to consumers usually has no fan in because each receiver works alone. Splitting work almost always needs a fan in.

> 💡 **Think of a Wedding Kitchen**
> 
> A caterer at a big wedding gets one order for 800 plates. The head cook does not cook them alone. Rice goes to one team and paneer to another and rotis to a third team. Each team works at the same time.
> 
> Near the serving counter one person checks a list. Only when rice and paneer and rotis are all ready do the plates go out. If the roti team is slow the whole service waits for it.
> 
> **Splitting the order across teams is fan out. The person at the counter checking that every part is ready is fan in.**

---

## 2. Fan-Out to Many Consumers

In event driven systems one event often interests several teams. Each needs its own copy.

![The studio app publishes to a topic called album uploaded which copies the message into three queues for photo processing and billing and analytics and each queue feeds its own service](../images/fan-out-and-fan-in/pubsub.png)

*Each subscriber gets its own queue and its own pace*

- **AWS SNS with SQS:** one SNS topic sends a copy to each subscribed SQS queue.
- **RabbitMQ fanout exchange:** every queue bound to the exchange gets a copy.
- **Kafka consumer groups:** every group reads the whole topic at its own speed.
- **Google Pub/Sub subscriptions:** each subscription receives every message.

The key design choice is **one queue per subscriber**. If analytics is slow or down then its queue grows but processing and billing are not affected. Adding a new subscriber needs no change in the producer. The **RabbitMQ vs SQS vs SNS vs Pulsar** topic compares these brokers.

---

## 3. Splitting the Work

Splitting a job sounds easy but the size of each piece matters a lot.

| Task Size | Benefit | Problem |
|---|---|---|
| Very small such as one row | Perfect spread across workers | Queue and tracking overhead dominate |
| Medium such as one photo or 1,000 rows | Good balance | Needs some tuning |
| Very large such as half the job | Little overhead | Poor parallelism and long stragglers |

A good rule is to make each task take between a second and a minute. Much shorter and the cost of queuing and tracking becomes larger than the work. Much longer and one slow task holds up everything.

### 3.1 How to Split

- **By item:** one photo or one invoice per task.
- **By range:** rows 1 to 10,000 then 10,001 to 20,000 and so on.
- **By key:** all records of one customer in one task when they must be processed together.
- **Recursively:** a big task splits itself again when it finds it is too large.

Each task should carry a job id and a task number. Workers need them to report progress and the fan in step needs them to know what is complete.

---

## 4. Fan-In: Knowing When Everything Is Done

Fan in answers one question. Have all the tasks of this job finished?

![A worker adds task 17 to the done list in the progress store which replies 396 of 400 done then a worker adds task 400 and the store replies 400 of 400 done so the worker tells the album service that all tasks finished and the album service builds the album once for the whole album](../images/fan-out-and-fan-in/fanin.png)

*The last task to finish triggers the next step*

| Method | How It Works | Notes |
|---|---|---|
| Counter | Start at 400 and subtract one per finished task | Simple but retries can subtract twice |
| Done list | Store each finished task id and count the list | Safe against retries |
| Status rows | One database row per task with a status column | Easy to inspect and retry |
| Workflow engine | The engine tracks children and resumes the parent | Least custom code |
| Barrier in a stream job | Wait for a watermark or end of input | Used in batch and stream processing |

### 4.1 Making Completion Safe

The plain counter has a trap. With at least once delivery a task may run twice. If both runs subtract one then the counter reaches zero while one photo is still unprocessed.

- **Record task ids instead of counting down:** adding the same id twice changes nothing. A Redis set or a table with a unique key works well.
- **Let only one worker trigger the next step:** the worker whose addition makes the count reach the total sends the completion event.
- **Make the next step idempotent too:** two workers may both see 400 of 400 after a race so building the album twice must be harmless.

The **Inbox Pattern** topic explains the same idea of recording processed ids so that repeats do no harm.

---

## 5. Failures and Slow Tasks

With hundreds of tasks some will fail and some will be slow. The fan in step must decide how to respond.

| Situation | Common Response |
|---|---|
| Task fails once | Retry with backoff |
| Task keeps failing | Send it to a dead letter queue and mark the job partly failed |
| Task is very slow | Time it out and retry on another worker |
| Some results missing at a deadline | Return partial results if the product allows it |
| Whole job cancelled | Tell workers to skip remaining tasks of that job |

Slow tasks are called **stragglers**. The job finishes only when the slowest task finishes. Big systems such as MapReduce start a second copy of a straggler on another machine and use whichever finishes first. This is called **speculative execution** and it works only if tasks are idempotent.

Some jobs can accept partial results. A search page that queries ten shards may show results from nine if the tenth is late. The **Scatter-Gather and Aggregator** topic covers this request style in detail.

---

## 6. Protecting Downstream Systems

Fan out multiplies load. One request that becomes 400 tasks can hit a database or an external API 400 times at once.

- **Cap concurrency:** limit how many tasks of one job run at the same time.
- **Fair scheduling:** do not let one huge job starve small jobs from other customers.
- **Rate limit calls to third parties:** a face detection API may allow only 50 calls a second.
- **Watch the queue:** scale workers on queue depth rather than CPU alone.
- **Budget cost:** parallel workers finish sooner but cloud bills grow with each one.

Fair scheduling matters in shared systems. If one photographer uploads 5,000 photos then the queue should still let a smaller album through quickly. A common fix is a separate queue or a weighted turn for each customer. The **Rate Limiting and Traffic Management** topics cover these controls in more depth.

---

## 7. Fan-Out in Social Feeds

Feed design uses the same words for a related problem. When a user posts something it must appear in the feeds of all followers.

| Approach | How It Works | Good For |
|---|---|---|
| Fan out on write | Copy the post into every follower feed when it is posted | Users with few followers and fast reads |
| Fan out on read | Build the feed when a follower opens the app | Celebrities with millions of followers |
| Hybrid | Push for normal users and pull for very popular accounts | Large social apps |

The trade off is the same as before. Pushing at write time spends work up front so reads are cheap. Pulling at read time saves work for posts nobody reads but each read becomes heavier.

---

## 8. Tools That Help

Many tools build both steps for you.

| Tool | Support |
|---|---|
| AWS Step Functions | Map state runs a child workflow for every item and waits for all |
| Temporal and Cadence | Start many child workflows and wait on their results |
| Celery | A chord runs a group of tasks and then a callback once all finish |
| Apache Spark | Splits data into partitions and combines results in stages |
| SNS with SQS and Kafka | Fan out of events to many consumers |

A workflow engine is worth it when jobs have several stages or need retries and timeouts per task. A simple counter in Redis is enough for one stage of small jobs.

---

## 9. A Worked Example

Here is the Karnal studio app after the change.

> 💡 **Dry Run**
> 
> - **Album:** 400 photos and each photo takes about 6 seconds to process.
> - **Before:** one by one so 400 times 6 is 2,400 seconds or 40 minutes.
> - **Split:** one task per photo so 400 tasks go into the queue.
> - **Workers:** 40 workers so each handles about 10 tasks.
> - **Ideal time:** 10 tasks times 6 seconds is 60 seconds.
> - **Stragglers:** a few large RAW files take 30 seconds each so the album finishes in about 2 minutes.
> - **Fan in:** each worker adds its task id to a Redis set for the album. The worker that brings the count to 400 publishes album complete.
> - **Retries:** about 1 in 200 tasks runs twice after a worker restart and the set ignores the repeat.
> - **Downstream limit:** face detection is capped at 50 calls a second across all workers.
> - **Peak night:** 60 albums arrive between 9 PM and 11 PM and the worker pool scales to 120. The longest wait drops from six hours to about 15 minutes.

| Measure | Sequential | Parallel |
|---|---|---|
| One 400 photo album | About 40 minutes | About 2 minutes |
| Longest wait on a peak night | About 6 hours | About 15 minutes |
| Double processing risk | None | Handled by the done list |
| Extra parts | None | Queue and progress store and aggregator |

---

## 10. Real World Examples

These patterns appear in many familiar systems.

| Example | Use |
|---|---|
| Google MapReduce and Hadoop | Map tasks fan out over data blocks and reduce tasks fan in |
| Netflix encoding | A video is split into chunks encoded in parallel and joined back |
| Twitter and Instagram feeds | Hybrid push and pull for timelines |
| Elasticsearch search | A query fans out to shards and results fan in |
| Amazon order events | One order event fans out to many downstream services |

---

## 11. Common Mistakes

These mistakes make parallel jobs slow or wrong.

- **Plain counters with retries:** the job looks complete while work is missing.
- **Tasks that are too tiny:** tracking costs more than the work.
- **Tasks that are too big:** one straggler holds the job for minutes.
- **No concurrency cap:** a single job floods the database or a third party API.
- **One shared queue for all subscribers:** one slow consumer delays the rest.
- **No plan for failed tasks:** the job waits forever for a result that never comes.
- **Completion step that is not idempotent:** a race sends the couple two emails.

---

## 12. Questions Interviewers Ask

Both ideas come up in batch processing and event driven designs.

- **What is fan out?** Sending one message to many consumers or splitting one job into many parallel tasks.
- **What is fan in?** Collecting many results into one result or decision.
- **How do you know all tasks finished?** Record finished task ids and compare the count with the total.
- **Why not a simple counter?** Retries can count a task twice.
- **How big should a task be?** Roughly one second to one minute of work.
- **What are stragglers?** Slow tasks that delay the whole job and can be retried or run twice.
- **How do you protect a database?** Cap concurrency and rate limit the workers.
- **Fan out on write or on read?** Write for most users and read for very popular accounts.

> **Golden Rule**
> 
> Split work into pieces that each take seconds. Track finished task ids so retries cannot fool you and cap parallel load so downstream systems survive.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Fan out to consumers | One event copied to many queues |
| Splitting work | One job becomes parallel tasks |
| Fan in | Combine results and detect completion |
| One queue per subscriber | Slow consumers do not hurt others |
| Task size | About one second to one minute |
| Completion | Record task ids and compare with total |
| Retries | Make tasks and completion idempotent |
| Stragglers | Timeouts and speculative copies |
| Partial results | Allowed only when the product accepts them |
| Downstream | Cap concurrency and rate limit |
| Feeds | Write for normal users and read for celebrities |
| Tools | Step Functions and Temporal and Celery chords |
