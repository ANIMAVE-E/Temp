# What if GPU queue starvation happens?

*LLD › AI/ML*

Difficulty: **Hard** · Read: 9 min · Tags: gpu, priority-queue, autoscaling

> Priority queues for GPU jobs, fractional GPU sharing (MIG), spot instance fallback to CPU.

Source: https://algorithmxlr8.io/system-design-scenario/lld-gpu-starvation

#### **Interviewer:**

What if GPU queue starvation happens?

#### **Himanshu:**

GPU queue starvation happens when some requests keep waiting for GPU resources while other heavy tasks continuously occupy the GPU for long periods.

As a result, certain requests may become extremely slow even though GPUs are technically still running.

This is a common issue in AI systems where many inference or training jobs compete for limited GPU capacity.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an AI platform serving both:

- chatbot requests
- image generation requests

Now suppose large image generation jobs take a long time on GPUs.

Meanwhile, small chatbot requests keep waiting behind them in the queue.

Even though chatbot responses normally take only a few seconds, users now experience heavy delays because GPU resources are occupied by larger workloads.

This creates queue starvation for smaller realtime requests.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Because GPUs are limited and expensive resources.

If scheduling is not balanced properly, long-running tasks can dominate GPU workers and prevent smaller requests from getting execution time quickly.

Under heavy traffic, this problem becomes much more visible.

#### **Interviewer:**

Why is this dangerous for AI applications?

#### **Himanshu:**

Because many AI systems are latency-sensitive.

For example:

- chatbots
- realtime assistants
- recommendation systems

need quick responses.

If requests remain stuck in GPU queues for too long, user experience degrades very quickly.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

One important solution is workload isolation.

Heavy tasks and lightweight realtime tasks are often separated into different queues or GPU pools.

This prevents large jobs from blocking smaller requests.

#### **Interviewer:**

Can batching help?

#### **Himanshu:**

Yes.

Batching improves GPU utilization by processing multiple requests together efficiently.

But batching should be tuned carefully because very large batches can also increase waiting time.

#### **Interviewer:**

Can priority scheduling help too?

#### **Himanshu:**

Definitely.

Critical realtime requests may get higher priority compared to long background jobs.

This helps maintain low latency for important user-facing workloads.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw AI inference systems where heavy workloads increased latency for smaller realtime requests during peak traffic.

We improved performance by separating workloads, tuning batching strategies, and isolating critical low-latency requests onto dedicated workers.

After that, response times became much more stable.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In AI systems, GPU resources must be managed very carefully.

Without proper scheduling and workload isolation, some requests may starve while others consume most resources.

So good queue management and balanced workload distribution are extremely important for stable AI system performance.
