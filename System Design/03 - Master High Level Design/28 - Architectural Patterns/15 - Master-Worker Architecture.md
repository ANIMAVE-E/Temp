# Master-Worker Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/master-worker-architecture

An ed-tech company in Kozhikode runs a state level mock entrance exam for engineering aspirants. About 200,000 students write it on a Sunday morning at 600 centres. The answer sheets are OMR sheets that are scanned into images. Each image needs about 6 seconds of CPU to straighten it and read the roll number and find every filled bubble and compute the score. Students expect results by Monday at 9 AM.

The first version ran on one large server with 16 cores. A script walked through a folder of images and graded them one by one on all cores. The math was tight. 200,000 sheets at 6 seconds each is 1,200,000 CPU seconds or about 21 hours on 16 cores. Last year the server crashed at hour 15. The script kept no record of which sheets were done so it started again from the first sheet. Results reached students a full day late.

This year the team used one small **master** and 50 **worker** machines. The master split the job into 800 tasks of 250 sheets and handed them out. When two workers died in the middle of the run the master gave their tasks to others. Grading finished in under an hour.

![A client asks the master to grade 200,000 sheets and the master keeps a task table with done and running and pending tasks while it sends tasks to three workers and gets status back and the workers read scans from shared storage and write scores there](../images/master-worker-architecture/overview.png)

*The master tracks tasks and the workers do the heavy work*

This topic explains the **master-worker architecture**. You will learn what the master and workers each do and how a job is split and handed out. You will also learn how the system survives crashed workers and slow machines and a crashed master. Finally you will see where this pattern runs today from MapReduce and Spark to Kubernetes and Jenkins.

---

## 1. What Is Master-Worker Architecture?

Master-worker is a pattern for doing a large job on many machines. One process called the **master** splits the job into small tasks and hands each task to a **worker**. Workers do the actual computing and report back. The master keeps track of every task and reassigns tasks whose worker has failed. When all tasks are done it combines or reports the result.

The master does very little heavy work itself. Its job is coordination. The workers do the heavy work and they are usually identical so you can add or remove them freely.

> 💡 **Think of a Board Exam Evaluation Centre**
> 
> After board exams thousands of answer books reach an evaluation centre. A head examiner opens the boxes and makes bundles of 25 books each. Each teacher takes a bundle and checks it and returns it with marks. The head examiner keeps a register of which bundle went to which teacher and which ones came back.
> 
> If a teacher falls ill the head examiner gives that bundle to another teacher. If one teacher is very slow the last few bundles may be given to a second teacher too so the results are not held up.
> 
> **The head examiner is the master and the teachers are the workers. The register of bundles is the task table.**

### 1.1 A Note on Names

Older documents call this pattern master-slave. Most projects now use other names such as coordinator and worker or driver and executor or control plane and nodes. The idea stays the same under every name.

Do not mix this up with **leader and follower replication** in databases. There the followers copy the same data as the leader. In master-worker each worker does a different part of the work.

---

## 2. Who Does What

The split of duties is what makes the pattern work. The master owns all decisions and the workers own all heavy computation.

| Master | Worker |
|---|---|
| Accepts the job from a client | Registers with the master when it starts |
| Splits the job into tasks | Asks for a task or receives one |
| Keeps a table of every task and its state | Runs the task using its CPU and memory |
| Assigns tasks to free workers | Sends heartbeats to show it is alive |
| Detects dead workers and reassigns their tasks | Writes results to shared storage |
| Combines results or tells the client where they are | Reports the task as done and asks for more |

Each task moves through a small set of states. It starts as **pending**. It becomes **running** when a worker takes it. It becomes **done** when the worker reports success. If the worker dies the task goes back to pending. If it fails too many times it becomes **failed** and needs a person to look at it.

---

## 3. How a Job Runs

Here is one job from submission to the final result. The master sits in the middle and talks to both sides.

![The client asks the master to grade 200,000 sheets and the master splits the job into 800 tasks then worker 7 registers and gets task 17 and sends heartbeats and reports task 17 done and gets task 42 and finally the master tells the client the job is finished](../images/master-worker-architecture/flow.png)

*The master hands out tasks and tracks each one until the job ends*

1. The client submits a job with its input such as a folder of 200,000 scans.
2. The master splits the input into tasks. Each task is small and independent such as 250 sheet ids.
3. Workers register and say how many tasks they can run at once.
4. The master assigns pending tasks to workers with free slots.
5. Each worker reads its input from shared storage and computes and writes its output back to storage.
6. Workers send heartbeats while they run and a done message at the end.
7. When every task is done the master merges the outputs or points the client to them.

Notice that the scans and the scores never pass through the master. Workers read and write shared storage directly. The master only moves small messages such as task ids and states. That keeps the master light even when the data is huge.

---

## 4. Splitting the Work

How you cut the job into tasks decides how fast and how safe the run will be.

### 4.1 Task Size

| Task Size | Good Side | Bad Side |
|---|---|---|
| Very large such as 10,000 sheets | Few messages for the master | Poor balance and a crash wastes a lot of work |
| Medium such as 250 sheets | Good balance and cheap retries | A few hundred tasks to track |
| Very small such as 1 sheet | Perfect balance | The master spends more time on messages than workers spend computing |

A common rule is to make many more tasks than workers. Ten to twenty tasks per worker is a good start. Fast workers then finish more tasks and slow ones finish fewer so everyone ends at about the same time. The Google MapReduce paper used far more map tasks than machines for this reason.

### 4.2 Independent Tasks

Tasks should not depend on each other. Grading sheet 10 does not need sheet 9. Such work is called **embarrassingly parallel** because it splits so easily. When tasks do depend on each other the master must run them in stages. MapReduce runs all map tasks first and starts reduce tasks only after their inputs exist.

### 4.3 Data Locality

Moving data over the network can cost more than computing on it. Hadoop tried to run each map task on a machine that already held that block of the input file. The master knew where each block lived and preferred those workers. Today many systems keep data in object storage and pull it over a fast network but locality still matters for very large inputs.

---

## 5. Push or Pull

There are two ways for tasks to reach workers.

| Style | How It Works | Strength | Weakness |
|---|---|---|---|
| Push | The master picks a worker and sends it a task | The master can place tasks near data or on the right hardware | The master must know each worker's load |
| Pull | A free worker asks the master or a queue for the next task | Fast workers take more and balance happens by itself | Less control over which worker gets which task |

Many systems mix both. Kubernetes uses push because its scheduler picks the node for each pod using resources and rules. Simple job systems often use pull where workers take tasks from a queue. In that case the queue holds the task list and the master only tracks the bigger picture. The **Message Queues** topic covers the competing consumers idea behind pull.

---

## 6. When Workers Fail

With 50 workers running for an hour some failure is normal. Machines crash and networks drop and cheap spot machines are taken back by the cloud provider at short notice. The master must notice and recover without help.

### 6.1 Detecting a Dead Worker

Each worker sends a heartbeat every few seconds. The master records the time of the last heartbeat from each worker. If no heartbeat arrives within a timeout such as 30 seconds the master marks the worker dead. Every running task on that worker goes back to pending and another worker picks it up. The **Heartbeats** topic explains how to choose the interval and timeout.

### 6.2 Making Retries Safe

A worker might not be dead at all. It might be slow or cut off from the master for a moment. Then two workers can run the same task. The design must make that harmless.

- **Same input gives same output:** grading a sheet twice gives the same score.
- **Write to a temporary place first:** a worker writes output under a temporary name and the master accepts only the first one reported for each task.
- **Ignore late reports:** once a task is done the master drops any later report for it.

MapReduce adds one more twist. Map outputs lived on the local disk of the worker that ran them. If that worker died even its finished map tasks were run again because their output was gone. Writing outputs to shared storage avoids that rerun.

### 6.3 Stragglers and Backup Tasks

Sometimes a worker is alive but very slow because of a bad disk or a noisy neighbour on the same host. The whole job waits for its last task. This slow worker is called a **straggler**.

The fix is **speculative execution**. Near the end of a job the master starts backup copies of the tasks still running on slow workers. Whichever copy finishes first wins and the other is cancelled. The MapReduce paper reported that a large sort took 44 percent longer when backup tasks were turned off. Spark and Hadoop both support this as a setting.

![Timeline of four workers where worker 1 runs tasks 1 and 4 and 7 and worker 2 crashes at minute 3 during task 2 and worker 3 runs task 3 slowly as a straggler while worker 4 runs task 5 then task 2 again and then a backup copy of task 3 that finishes first](../images/master-worker-architecture/failures.png)

*A crashed task is rerun elsewhere and a backup copy beats the straggler*

---

## 7. When the Master Fails

The master is a single point of failure. If it dies no new tasks are assigned and nobody notices failed workers. There are three common answers.

1. **Restart and resume:** the master writes its task table to durable storage after each change. A new master reads it and carries on. Workers reconnect and report what they were doing.
2. **Hot standby:** two or three master copies run at once. Only one is active. They use a store such as ZooKeeper or etcd to elect the active one. If it dies a standby takes over within seconds. The **Leader Election** topic explains how.
3. **Accept a rerun:** for short jobs it can be fine to start the whole job again after a master crash. The original MapReduce did this because one master failure was rare compared to thousands of worker failures.

History shows why this matters. In Hadoop 1 the JobTracker was the master for every job in the cluster and it had no standby. Hadoop 2 introduced YARN with a ResourceManager that can run in active and standby pairs. Kubernetes runs its control plane on three or five machines with etcd keeping the shared state.

---

## 8. When the Master Becomes the Bottleneck

A single master can only handle so many messages per second. With very many workers or very tiny tasks it starts to slow everything down.

- **Use larger tasks:** fewer tasks mean fewer messages.
- **Send fewer heartbeats:** a 10 second interval instead of 1 second cuts load by ten times at the cost of slower detection.
- **Split the master role:** YARN gives each job its own small application master while the ResourceManager only hands out machines.
- **Split the cluster:** Google Borg runs one master per cell of about 10,000 machines and keeps five copies of each master.

The master should never touch the data itself. A master that reads every result or streams every input will hit its network and CPU limits long before the workers are busy.

---

## 9. A Worked Example

Here is the Kozhikode grading run in numbers.

> 💡 **Dry Run**
> 
> - **Total work:** 200,000 sheets at 6 CPU seconds each is 1,200,000 CPU seconds.
> - **Workers:** 50 spot machines with 8 cores each give 400 cores. In theory the job needs 1,200,000 divided by 400 which is 3,000 seconds or 50 minutes.
> - **Tasks:** 250 sheets per task makes 800 tasks. That is 16 tasks per worker which gives good balance.
> - **One task:** 250 sheets at 6 seconds on 8 cores takes about 190 seconds or just over 3 minutes.
> - **Failures:** at minute 20 the cloud takes back two spot machines. The master notices after the 30 second timeout and puts their two running tasks back as pending. About 6 minutes of work is redone across the fleet.
> - **Straggler:** one worker runs three times slower because of a bad host. When 95 percent of tasks are done the master starts backup copies of its running tasks on idle workers. The backups finish in about 3 minutes instead of 9.
> - **Finish:** the run ends at about 56 minutes. Without backup tasks it would have taken about 62 minutes.
> - **Cost:** 50 spot machines for one hour cost far less than keeping a large server busy for 21 hours.

| Measure | One Big Server | Master and 50 Workers |
|---|---|---|
| Time to grade | About 21 hours | About 56 minutes |
| Effect of one crash | Start again from the first sheet | A few tasks rerun on other workers |
| Slow machine | Everything waits | Backup copies finish the tail |
| Scaling next year | Buy a bigger server | Add more workers |

---

## 10. Real World Examples

The same shape appears under many different names.

| System | Master Role | Worker Role |
|---|---|---|
| Google MapReduce and Hadoop | Master or JobTracker and later YARN ResourceManager | Map and reduce workers on each machine |
| Apache Spark | Driver that plans stages and schedules tasks | Executors that run tasks and cache data |
| Kubernetes | Control plane with the API server and scheduler | Nodes running kubelet and the pods |
| Jenkins | Controller that queues builds | Agents that run build steps |
| Celery and similar task queues | Broker holds tasks while producers add them | Workers pull tasks and run them |
| BOINC and Folding@home | Project server that hands out work units | Volunteer computers around the world |
| Video transcoding services | Job manager that splits a video into chunks | Encoders that each handle one chunk |

In each case one component knows the full plan and many identical components carry out the computing without knowing about each other.

---

## 11. Comparing With Related Patterns

Master-worker sits close to several other patterns. The differences are worth knowing.

| Pattern | How It Differs |
|---|---|
| Peer-to-peer | No central master and every node is equal |
| Pipe and filter | Each stage does a different step in order while master-worker gives identical tasks to identical workers |
| Leader and follower replication | Followers copy the same data while workers do different parts of the work |
| Space-based architecture | Units hold data in memory and share it while workers usually hold no shared data |
| Scatter and gather | A short lived master-worker for one request such as a search across shards |

---

## 12. Strengths and Limits

The pattern shines for big parallel jobs and adds little value for small ones.

| Strengths | Limits |
|---|---|
| Scales by adding identical workers | The master is a single point of failure without a standby |
| Survives worker crashes by reassigning tasks | The master can become a bottleneck with tiny tasks |
| Simple workers that are easy to build and test | Tasks must be independent or run in stages |
| Works well on cheap spot machines | Results must be safe to compute twice |
| Clear view of progress in one place | Splitting and merging add overhead for small jobs |

Use master-worker for batch work that splits into many independent pieces such as grading and rendering and transcoding and data processing. Avoid it for a small job that one machine finishes in minutes or for work where every step depends on the previous one.

---

## 13. Common Mistakes

These mistakes show up again and again in home built master-worker systems.

- **Master on the data path:** results flow through the master and its network saturates.
- **No record of task state:** a master crash forces the whole job to start over.
- **Timeouts that are too short:** busy workers are marked dead and their tasks run twice for no reason.
- **Tasks that are not safe to repeat:** a retried task sends a second email or charges a card twice.
- **Too few tasks:** one huge task per worker so the slowest worker decides when the job ends.
- **No limit on retries:** a task with bad input fails forever and blocks the job. Mark it failed after three attempts.
- **Ignoring stragglers:** the last 5 percent of tasks takes as long as the first 95 percent.

---

## 14. Questions Interviewers Ask

Master-worker comes up in designs for batch processing and job schedulers and web crawlers. These answers cover the usual follow ups.

- **What is the master-worker pattern?** A master splits a job into tasks and assigns them to workers and tracks them while workers do the computing.
- **How does the master know a worker died?** Workers send heartbeats and a worker that misses the timeout is marked dead.
- **What happens to its tasks?** They go back to pending and other workers run them.
- **What is a straggler and how do you handle it?** A slow worker that holds up the job. Start backup copies of its tasks near the end and keep the first result.
- **How do you protect against a master crash?** Save task state durably and run a standby master chosen by leader election.
- **How big should tasks be?** Small enough that there are many per worker but large enough that messages are cheap compared to the work.
- **Why should data skip the master?** So the master stays light and only coordinates while workers read and write storage directly.

> **Golden Rule**
> 
> Let the master decide and let the workers compute. Keep tasks small and safe to repeat and keep data off the master and you can lose any worker at any moment without losing the job.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | One master coordinates and many workers compute |
| Master duties | Split and assign and track and reassign and combine |
| Worker duties | Register and run tasks and heartbeat and report |
| Task states | Pending then running then done or failed |
| Task size | Ten to twenty tasks per worker |
| Push or pull | Master assigns or workers ask |
| Dead worker | Missed heartbeats and tasks go back to pending |
| Safe retries | Same input gives same output and late reports are ignored |
| Stragglers | Backup copies near the end |
| Master failure | Durable task table plus a standby |
| Examples | MapReduce and Spark and Kubernetes and Jenkins |
