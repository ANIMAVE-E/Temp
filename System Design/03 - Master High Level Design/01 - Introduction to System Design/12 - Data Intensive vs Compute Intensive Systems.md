# Data Intensive vs Compute Intensive Systems

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/data-intensive-vs-compute-intensive-systems

Nisha runs the backend of a hypothetical coding contest site called CodeKatha from a small office in Indore. Its first big contest had 20,000 students. Ten minutes in the results page froze. Submissions sat in a waiting state for eight minutes and the support chat filled with angry messages.

The team moved the database to a bigger machine and added a cache. The next contest looked exactly the same. Then Nisha opened the dashboards. The database CPU was at 15 percent. The judge machines that compile and run every submission were stuck at 100 percent CPU with a long line of code waiting behind them.

They had scaled the data layer for a problem that lived in the CPU.

![A user request goes to an API backed by a cache and a database while heavy jobs go through a queue to a pool of CPU and GPU workers](../images/data-intensive-vs-compute-intensive-systems/overview.png)

*Two kinds of hard work need two kinds of scaling*

**Data intensive vs compute intensive systems** is the habit of asking what really limits a system before you scale it. Some systems struggle with the amount of data and how fast it moves. Others struggle with the raw CPU or GPU work each request needs. This lesson shows how to tell them apart and which tools fit each one.

---

## 1. Find the Real Bottleneck First

Every system is limited by one resource that runs out first. Adding more of any other resource does nothing. So first find that resource.

- **CPU:** the processor is busy doing math such as compressing video or running a model.
- **Memory:** the working data does not fit in RAM so the machine swaps or evicts cache entries.
- **Disk IO:** the machine waits for data to be read from or written to disk.
- **Network:** the machine waits for bytes to travel to another server or to the user.
- **The data itself:** there is simply too much data or it changes too fast for one machine to hold and serve.

The last four are often grouped together because the CPU sits idle while it waits. [Latency Numbers Every Engineer Should Know](/hld/topic/latency-numbers-every-engineer-should-know) shows why waiting on a disk or a network call costs far more time than a CPU step. The full method for hunting a bottleneck is in [Bottleneck Identification](/hld/topic/bottleneck-identification).

---

## 2. What Makes a System Data Intensive

A system is **data intensive** when the hard part is the data. The amount may be huge or the shape complex. Or it may change so often that keeping copies in sync is the real work. The CPU work per request is small. Most time goes into finding and moving bytes.

- **Social feeds:** each page load pulls posts from hundreds of accounts.
- **Search:** one query must look through millions of documents in a few milliseconds.
- **E-commerce catalogs:** crores of products with prices and stock that change all day.
- **Analytics:** reports scan billions of rows of past events.
- **Chat history:** years of messages that people scroll back through.

---

## 3. What Makes a System Compute Intensive

A system is **compute intensive** when the hard part is the work done on each request or job. The input may be small. A ten second clip is only a few megabytes. But turning it into five video qualities keeps a CPU busy for a long time.

- **Video transcoding:** converting one upload into many resolutions and formats.
- **Image processing:** resizing and compressing and applying filters.
- **ML inference and training:** running a model on each input or training it on large data.
- **Cryptography:** hashing passwords on purpose with slow functions and signing data.
- **Simulations:** weather models and game physics and price risk models.
- **Compiling and judging code:** building a program and running it against hidden test cases.

| Question | Data Intensive | Compute Intensive |
|---|---|---|
| What is hard | Volume and movement and change of data | CPU or GPU work per request or job |
| Typical examples | Feeds and search and catalogs and analytics | Transcoding and ML and judges and simulations |
| CPU while slow | Often low such as 20 percent | Often high such as 95 percent |
| Time per request | Mostly waiting on storage or network | Mostly doing math on the processor |
| First scaling move | Cache and index and replicate | Add workers behind a queue |

---

## 4. IO Bound vs CPU Bound in Plain Words

These two words describe a single piece of work. A task is **CPU bound** when it would finish faster with a faster processor. A task is **IO bound** when it would finish faster with faster input and output such as a quicker disk or database or network.

> 💡 **Think of a Restaurant Kitchen**
> 
> In one kitchen every chef is chopping and frying nonstop and orders still pile up. That kitchen is CPU bound. Hiring more chefs clears the line.
> 
> In another kitchen the chefs stand around because the vegetables are slow to arrive from the store room. That kitchen is IO bound. More chefs will only stand around too. You fix it by keeping vegetables near the stove or by speeding up the store room.

This also tells you how to run the work. IO bound work gains from overlapping many waits on one machine. CPU bound work gains from more cores working at the same moment. [Concurrency vs Parallelism](/hld/topic/concurrency-vs-parallelism) explains that difference in depth.

---

## 5. How to Tell Which One You Have

You do not guess. You look at the metrics while the system is slow and compare what is full with what is idle.

| What You See | Likely Meaning | First Thing to Try |
|---|---|---|
| App CPU at 95 percent and latency grows with load | CPU bound | More workers or faster code |
| App CPU at 20 percent but requests are slow | Waiting on data | Check the database and disk |
| Slow query log full and database disk busy | Data bound at the database | Index or cache or replicate |
| High IO wait on the machine | Disk is the limit | Faster disks or keep hot data in memory |
| Memory full and cache hit rate falling | Working set too big | More memory or split the data |
| Network links near their limit | Too many bytes moving | Compress or move work closer to data |

![A slow system is checked for high CPU which points to compute bound and otherwise for waiting on the database disk or network which points to data bound](../images/data-intensive-vs-compute-intensive-systems/diagnose.png)

*A quick way to find which side you are on*

### 5.1 The Add One Machine Test

Add one more app server and watch. If throughput rises by about the same share the work was CPU bound. If nothing changes the limit sits somewhere shared such as the database.

---

## 6. Scaling a Data Intensive System

For data intensive systems the goal is to touch less data per request and to spread the data that remains.

- **Caching:** keep hot data in memory so repeat reads skip storage. See [What is Caching?](/hld/topic/what-is-caching).
- **Indexing:** let the database jump to the right rows instead of scanning all of them. See [Indexing](/hld/topic/indexing).
- **Replication:** serve reads from copies of the database. See [Read Replicas](/hld/topic/read-replicas).
- **Partitioning:** split data across machines when one cannot hold it all. See [Sharding](/hld/topic/sharding).
- **Moving compute to the data:** run the filter where the data lives and send back only the answer. [MapReduce](/hld/topic/mapreduce) is the classic example.
- **Choosing the right store:** a search engine for text search and a time series store for metrics. See [Database Types](/hld/topic/database-types).

Which of these comes first depends on the shape of the load. [Read Heavy vs Write Heavy Systems](/hld/topic/read-heavy-vs-write-heavy-systems) covers that choice.

---

## 7. Scaling a Compute Intensive System

For compute intensive systems the goal is to get more processors on the work and keep each one busy.

- **Workers behind a queue:** requests drop jobs on a queue and many workers pull them. See [Message Queues](/hld/topic/message-queues) and [Master Worker Architecture](/hld/topic/master-worker-architecture).
- **Autoscaling on queue length:** add workers when jobs pile up and remove them when the queue is empty. See [Autoscaling](/hld/topic/autoscaling).
- **GPUs:** thousands of small math steps at once which suits ML models.
- **Batching:** group many small jobs so the setup cost is paid once.
- **Precomputing:** make thumbnails once at upload instead of on every view.
- **Async jobs:** reply with a job id and finish the work in the background. [Batch vs Stream Processing](/hld/topic/batch-vs-stream-processing) covers the bigger version of this idea.
- **Spot machines:** cheap spare cloud capacity that can be taken back at short notice. It suits jobs that can be retried.

![An API puts jobs on a queue that several CPU and GPU workers pull from while an autoscaler watches the queue length and changes the worker count](../images/data-intensive-vs-compute-intensive-systems/computepath.png)

*Workers pull from a queue and scale with its length*

Some light compute can run close to users. Resizing an image at a CDN location is one example. [Edge Computing](/hld/topic/edge-computing) covers when that makes sense.

---

## 8. Most Real Systems Are Both

Very few products are purely one kind. A video app has a catalog and watch history which are data intensive. It also has a transcoding pipeline which is compute intensive.

The trick is to split the parts and scale each on its own. The upload path stays light. It stores the raw file and drops a job on a queue. A separate pipeline does the heavy CPU work at its own pace.

![Uploads land in object storage and create a queue job for transcode workers while a separate catalog API reads from a cache and database](../images/data-intensive-vs-compute-intensive-systems/mixed.png)

*Split the light path from the heavy pipeline*

If both parts share one server pool a burst of uploads eats the CPU and the catalog pages slow down too. [Video Streaming](/hld/topic/video-streaming) and [Image Optimization](/hld/topic/image-optimization) show how real media pipelines are built.

---

## 9. Worked Example: A Lecture Video Platform

Take a hypothetical learning platform called PadhaiPlay. Teachers upload lecture videos and students browse a catalog and watch. We size the transcoding workers and then the catalog API. All numbers are assumptions you would state in an interview.

- **Uploads:** 5,000 videos a day at about 10 minutes each.
- **Transcode cost:** one 8 core worker takes about 2 minutes to turn 1 minute of video into four qualities.
- **Peak factor for uploads:** 3 times the average in the evening.
- **Catalog traffic:** 10 lakh daily students who open about 30 catalog pages each.
- **Catalog request cost:** about 2 ms of CPU and about 20 ms of waiting on the database.

> 💡 **Dry Run**
> 
> - **Video minutes a day:** 5,000 videos times 10 minutes is 50,000 minutes of video.
> - **Worker minutes needed:** each video minute needs 2 worker minutes so that is 1,00,000 worker minutes a day.
> - **Average workers:** one worker gives 1,440 minutes a day. 1,00,000 divided by 1,440 is about 70 workers busy all day.
> - **Peak workers:** 3 times 70 is about 210. Add about 20 percent spare so plan for about 250 workers at the evening peak.
> - **Catalog requests:** 10 lakh times 30 is 3 crore a day. Divided by 86,400 seconds that is about 350 a second and about 1,750 a second at a 5 times peak.
> - **Catalog CPU:** 1,750 times 2 ms is 3.5 seconds of CPU every second. That is only about 4 cores of work.
> - **Catalog data:** the same 1,750 a second all hit the database. A cache with a 90 percent hit rate cuts that to about 175 a second.

Look at the contrast. The transcoding side needs about 250 machines with 8 cores each at peak which is about 2,000 cores. Its database work is tiny. The catalog side needs only a few cores of CPU but every request depends on the data layer. So the catalog gets a cache and good indexes and maybe a replica. The transcoder gets a queue and autoscaling on queue length and maybe spot machines.

If teachers accept a one hour wait the queue can hold the evening backlog and fewer workers drain it at night. That trade is covered in [Cost vs Performance Tradeoffs](/hld/topic/cost-vs-performance-tradeoffs).

> **Golden Rule**
> 
> Find the resource that runs out first before you scale anything. If the CPU is full add workers and processors. If the CPU is idle while requests wait then fix the data path with caches and indexes and copies and splits. When a system has both kinds of work split them so each side scales on its own.

---

## 10. Common Mistakes

These show up in both interviews and real outages.

- **Scaling the wrong layer:** buying a bigger database when the app servers are at full CPU.
- **Adding app servers to a database problem:** more servers only send more queries to the same slow database.
- **Heavy work inside a web request:** transcoding or model training while the user waits for a reply.
- **One pool for both kinds of work:** a burst of heavy jobs slows every light request on the same machines.
- **Autoscaling workers on CPU alone:** a queue with ten thousand waiting jobs is a clearer signal than CPU.

---

## 11. Questions Interviewers Ask

Expect these when the design includes heavy processing.

- **Is this system data intensive or compute intensive?** Say what is hard per request. Lots of data to find and move means data intensive. Lots of math per job means compute intensive.
- **CPU is at 20 percent but the API is slow. What do you check?** The database and disk and network because the CPU is waiting on them.
- **How would you scale video transcoding?** Store the upload and put a job on a queue. Run workers that autoscale on queue length.
- **Why not transcode inside the upload request?** It ties up the request for minutes and a burst of uploads would slow every other request.
- **How do you size the worker pool?** Total work per day divided by the work one worker does per day. Then multiply by the peak factor and add spare room.

---

## 12. Quick Revision

Revise the key ideas in two minutes.

| Point | Remember This |
|---|---|
| Bottleneck | The one resource that runs out first |
| Data intensive | Hard part is volume and movement and change of data |
| Compute intensive | Hard part is CPU or GPU work per job |
| CPU bound | Faster with a faster or extra processor |
| IO bound | Faster with faster disk or database or network |
| Key symptom | High CPU means compute and low CPU with slow requests means data |
| Data toolkit | Cache and index and replicate and partition |
| Compute toolkit | Queue and workers and autoscale on queue length |
| Mixed systems | Split the light path from the heavy pipeline |
| Worker sizing | Daily work divided by work per worker then times peak |

---

## 13. Where to Go Next

Each scaling tool in this lesson has its own topic.

- [Bottleneck Identification](/hld/topic/bottleneck-identification): a full method for finding what limits a system.
- [Message Queues](/hld/topic/message-queues): the base of every worker pipeline.
- [Autoscaling](/hld/topic/autoscaling): growing and shrinking worker pools with demand.
- [What is Caching?](/hld/topic/what-is-caching): the first tool for most data intensive systems.
- [Sharding](/hld/topic/sharding): splitting data when one machine is not enough.
- [Video Streaming](/hld/topic/video-streaming): how a real transcoding and delivery pipeline works.
