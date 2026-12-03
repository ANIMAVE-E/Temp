# Lambda Architecture

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/lambda-architecture

## 1. Introduction

Say you run a video platform and someone asks how many total views a video has. You want two things at the same time. You want the number to be correct across every view that has ever happened, and you want it to update within seconds of a new view landing.

Most data systems are good at giving you one of those, not both. A system built for correctness over the full history tends to be slow to update. A system built to react instantly tends to struggle to stay perfectly correct over months of data. Lambda architecture is a pattern for getting both at once, by running two different systems side by side and combining their answers.

![All historical data feeding a complete but slow batch answer next to recent events feeding a fast but partial stream answer](../images/lambda-architecture/1785396343748-348145904.png)

One thing before anything else. This has nothing to do with AWS Lambda, the serverless compute service where you upload a function and it runs on demand. Lambda architecture is a data processing pattern from the big data world, named after the mathematical lambda calculus notion of a function, not after any AWS product. If someone brings this term up in a system design interview, they almost never mean serverless functions, so say so early and move on.

> Lambda architecture combines a slow, comprehensive batch layer with a fast, partial speed layer, then merges both views to answer queries.

---

### 1.1 What This Topic Covers

By the end of this you should be able to describe the three layers, explain why this pattern fell out of fashion with some teams, and know what usually replaces it.

- The core problem: needing both completeness and freshness at once
- The batch layer, the speed layer, and the serving layer
- How a query actually combines both views into one answer
- The real maintenance cost of running two implementations of the same logic
- How Kappa architecture responds to that cost
- A worked view count example with real batch and streaming code
- How to bring this up well in a system design interview

---

## 2. The Problem: Completeness Versus Freshness

Picture two extreme designs for that view count system. Design one runs a nightly job over every view event ever recorded and produces an exact total. Design two processes every view event the instant it happens and keeps a running counter. Each design is simple on its own. Each one also has a real gap.

![A complete but slow batch path next to a fast but partial stream path, showing the tradeoff at the center of Lambda architecture](../images/lambda-architecture/1785396343749-690559044.png)

The nightly job gives you a number you can trust completely, but it is a full day stale by the time anyone looks at it. The running counter gives you a number that is always fresh, but keeping it exactly correct forever is much harder than it sounds, since events can arrive late, arrive twice, or need a correction after the fact.

> **Why not just pick one**
> 
> Plenty of products are fine with only one of these. A quarterly finance report only needs the batch side. A live sports score only needs the stream side. Lambda architecture is for the cases where a single product genuinely needs both, like a dashboard that should be accurate over history and current within the hour.

---

### 2.1 Why Pure Batch Alone Struggles

A batch only system is easy to reason about and easy to get exactly right, because it processes a fixed, complete dataset in one pass. The cost is latency.

- Users see numbers that are hours or a full day behind reality
- Anything that depends on a fresh signal, fraud checks, live rankings, cannot be built on batch alone
- A batch job that fails partway through usually means waiting for the next scheduled run

---

### 2.2 Why Pure Streaming Alone Struggles

A streaming only system reacts in seconds, which solves the freshness problem completely. Keeping it exactly correct over the full history is the hard part.

- Late arriving and out of order events make exact totals tricky to guarantee
- Fixing a bug in the aggregation logic usually means replaying a huge amount of historical data through the stream processor, which is expensive and slow
- Storing and reprocessing months of raw events inside a streaming engine is a heavier operational lift than storing them in cheap batch friendly storage

---

## 3. The Three Layers

Lambda architecture does not try to make one system do both jobs. It splits the work across three layers, each with one job, and lets a query pull from all three.

![Incoming data flowing into a batch layer and a speed layer, both feeding a serving layer](../images/lambda-architecture/1785396346407-608422094.png)

Every event flows into the batch layer and the speed layer at the same time. The batch layer takes its time and gets everything exactly right. The speed layer reacts immediately but only worries about the recent slice. The serving layer is where both answers meet.

---

### 3.1 Batch Layer

The batch layer periodically recomputes a complete, accurate view over the entire historical dataset, typically on a schedule like once an hour or once a night, using a framework like Spark or Hadoop.

![Full history feeding a nightly batch job that produces a batch view](../images/lambda-architecture/1785396346409-883967732.png)

Every run reads the full dataset from scratch and rewrites the batch view. Nothing is patched incrementally.

> **Why recompute from scratch**
> 
> Recomputing the whole view every run instead of patching it incrementally means a bug in yesterday's run gets automatically wiped out by tomorrow's correct run. The batch layer heals itself. That property is a big part of why this layer is trusted as the source of truth.

---

### 3.2 Speed Layer

The speed layer only looks at data that has arrived since the last batch run finished. Its whole job is to cover that gap in real time, using a stream processor like Kafka Streams or Flink.

![The window of data since the last batch run feeding the speed layer, which produces a real time view](../images/lambda-architecture/1785396346410-488476875.png)

Its view is temporary by design. Once the next batch run finishes and absorbs that same window of data into the comprehensive batch view, the speed layer can discard its version of that window and start covering the new gap.

---

### 3.3 Serving Layer

The serving layer does not compute anything new. It stores the batch view somewhere queryable, exposes the speed layer's current real time view, and answers queries by merging the two.

![A batch view and a real time view both feeding a serving layer that produces one merged answer](../images/lambda-architecture/1785396346410-946742705.png)

A typical setup stores the batch view in a database optimized for fast reads, like a key value store, and keeps the speed layer's view in something equally fast, like an in memory cache. The serving layer just knows how to combine the two for each kind of query.

---

## 4. How A Query Actually Works

When a request comes in, the serving layer does not pick one layer over the other. It reads from both and combines them before replying.

![A user query hitting the serving layer, which pulls from a batch view and a speed view to produce one result](../images/lambda-architecture/1785396346411-851410668.png)

- Fetch the batch view's answer, which is complete and correct up to the last batch run
- Fetch the speed layer's answer, which covers everything since that last run
- Combine the two using whatever merge makes sense for that data, often a simple addition for counts
- Return the combined result, which is mostly complete and reasonably fresh

Notice the result is not perfect. It is complete up to a few minutes or hours ago, plus a fast but slightly rougher real time slice on top. For most products that tradeoff is exactly what you want.

---

## 5. The Big Downside: Duplicated Logic

Here is the part that made this pattern controversial. The batch layer and the speed layer are computing the same business logic, the same aggregation, the same filters, the same rules. But they are usually written in two different frameworks, sometimes even two different languages, because batch tools and streaming tools rarely overlap.

![One business rule branching into separate batch layer code and speed layer code](../images/lambda-architecture/1785396346411-228503593.png)

That means every rule change has to be implemented and tested twice. Every new engineer has to learn two frameworks instead of one. And every subtle difference between the two implementations becomes a source of bugs that only show up once you compare the merged output against expectations.

---

### 5.1 Two Codebases, One Business Rule

Think about what it actually takes to ship a small change, like excluding bot traffic from view counts.

- Update the batch job's filtering logic and redeploy the scheduled pipeline
- Separately update the speed layer's stream processing logic and redeploy that pipeline too
- Write and run tests against both, since they are different codebases with different failure modes
- Keep both teams, or both parts of one team, fluent in two different processing frameworks

---

### 5.2 When The Two Implementations Drift Apart

The most common real failure mode is not a crash. It is quiet disagreement. Someone fixes an edge case in the batch job and forgets, or simply does not know, to port the same fix into the speed layer's code.

![Batch code getting updated while speed layer code stays untouched, producing a confusing bug](../images/lambda-architecture/1785396346412-589737589.png)

From that point on, the batch view and the real time view are computing slightly different things for the same underlying events. Nobody notices immediately, because each layer looks fine on its own. The discrepancy only surfaces in the merged number the serving layer hands back, and it can take a while to trace it to two implementations that quietly stopped agreeing with each other.

> **Gotcha**
> 
> Drift bugs like this are especially painful because they are intermittent and small at first, a handful of double counted events here, a missing filter there. Treat the two implementations as one shared contract and review changes to either side against the other, not as two independent pieces of code.

---

### 5.3 Lambda Architecture Pros And Cons

Weighed as a whole, here is the honest tradeoff.

| Pros | Cons |
|---|---|
| Gives you both a correct historical view and a fresh real time view | Same business logic must be built and maintained twice, in two frameworks |
| Batch layer self heals from bugs since it recomputes from scratch each run | Two codebases can quietly drift apart and disagree |
| Each layer can be scaled and tuned independently for its own workload | Higher operational overhead, two pipelines to monitor and deploy instead of one |
| Well understood pattern with a long track record in production | Onboarding new engineers takes longer, they need both a batch and a streaming skill set |

---

## 6. Kappa Architecture, The Short Version

Kappa architecture is the pattern that emerged specifically to fix the duplicated logic problem. Instead of a separate batch layer and speed layer, everything, including reprocessing old history, flows through a single stream processing pipeline. Need to fix a bug or recompute an old view? Replay the historical events back through the same stream job rather than maintaining a second batch codebase.

![Lambda architecture splitting into two codebases next to Kappa architecture staying as one codebase](../images/lambda-architecture/1785396346412-629874474.png)

This topic focuses on Lambda architecture itself, so Kappa is covered properly in its own topic. Here is the quick comparison worth keeping in your head.

| Aspect | Lambda Architecture | Kappa Architecture |
|---|---|---|
| Layers | Batch layer plus speed layer | A single stream processing layer |
| Codebases to maintain | Two, one per layer | One |
| Reprocessing old history | Rerun the batch layer | Replay the event log through the same stream job |
| Maintenance burden | Higher, logic is duplicated | Lower, one implementation to keep correct |
| Where it still fits | Legacy pipelines, some regulatory batch requirements | New systems built around a durable log like Kafka |

---

## 7. Worked Example: A View Count System

Take that video view count problem from the start of this topic and actually build it the Lambda way.

![Nightly exact totals and last few hours of live counts both feeding a serving layer sum](../images/lambda-architecture/1785396346412-233396178.png)

The batch layer recomputes exact daily view totals overnight from every raw view event. The speed layer tracks views from just the last few hours, since the last overnight run, in real time. The serving layer adds the two together whenever someone asks for a video's view count.

---

### 7.1 Batch Layer Job

This job runs once a night. It reads every raw view event and writes exact totals per video, overwriting the previous run completely.

**python**

```python
# Nightly batch job, run once every night over the full event history
def run_batch_job(spark, run_date):
    events = spark.read.parquet("s3://events/view_events/")
    events = events.filter(events.event_time < run_date)

    daily_totals = (
        events.groupBy("video_id")
        .count()
        .withColumnRenamed("count", "total_views")
    )

    # overwrite, not append, so a bad run gets corrected by the next one
    daily_totals.write.mode("overwrite").saveAsTable("view_counts_batch")
```

---

### 7.2 Speed Layer Consumer

This consumer runs continuously. It reads view events off a Kafka topic the moment they happen and bumps a counter for just that video, for just the window since the last batch run.

**python**

```python
from kafka import KafkaConsumer
import redis

consumer = KafkaConsumer("view-events", bootstrap_servers="kafka:9092")
cache = redis.Redis(host="redis")

for message in consumer:
    video_id = message.value["video_id"]
    key = f"speed_view_count:{video_id}"
    cache.incr(key)
    # cleared once the next batch run absorbs this window into view_counts_batch
    cache.expire(key, 86400)
```

---

### 7.3 Serving Layer Merge

When the product asks for a video's view count, this is all the serving layer has to do.

**python**

```python
def get_view_count(video_id):
    batch_total = get_batch_total(video_id)  # from view_counts_batch
    speed_total = int(cache.get(f"speed_view_count:{video_id}") or 0)
    return batch_total + speed_total
```

> **Gotcha**
> 
> That Redis counter is not exactly once. A consumer retry after a crash can double count an event, and a missed message can undercount one. For a view count that small amount of drift is usually fine, since the next batch run wipes it out anyway. For anything where exact correctness matters even in the short term, this kind of speed layer approximation is a real limitation to call out.

---

## 8. Where This Shows Up In Real Systems

This pattern was popularized around the early 2010s, described in Nathan Marz's writing on big data systems, and it was genuinely used at places like Twitter during that era of big data infrastructure. Batch tools like Hadoop were mature, streaming tools were still young, and running both side by side was often the most practical option available.

![Lambda architecture originating in the early big data era and continuing into legacy systems and interview discussions today](../images/lambda-architecture/1785396346413-957827262.png)

Streaming engines have matured a lot since then. Tools like Flink and Kafka Streams can now handle a lot of what used to require a separate batch layer, which is exactly what makes Kappa architecture attractive for a fresh build today.

- Rarely the first choice for a brand new system in 2026
- Still shows up in older, established big data pipelines that predate mature stream processors
- Still a common reference point in system design interviews and case studies about batch versus streaming tradeoffs

---

## 9. The Interview Angle

You are unlikely to be asked to design Lambda architecture from a blank page today. You are quite likely to be asked to reason about freshness versus completeness, and this is the standard vocabulary for that conversation.

- Know the three layers and what each one is responsible for
- Be ready to explain the duplicated logic problem in your own words, not just name it
- Bring up Kappa architecture yourself as the modern response, do not wait to be asked
- Ground your answer in a concrete example, like the view count system, instead of staying abstract

> A strong answer explains why you would pick Lambda for a legacy constraint, and why you would reach for Kappa on anything new. Naming the tradeoff unprompted is what signals depth.

---

## 10. Recap

- Lambda architecture solves needing both a complete historical view and a fresh real time view at once
- The batch layer recomputes an accurate view over full history on a schedule
- The speed layer covers only the gap since the last batch run, in real time
- The serving layer merges both views to answer queries
- The real cost is maintaining the same business logic twice, in two frameworks, which can quietly drift apart
- Kappa architecture replaces both layers with a single stream pipeline to avoid that cost
- Still relevant for legacy systems and interviews, rarely the first pick for a new system today

The pattern itself is simple once you see the three layers. The part worth really internalizing is the tradeoff, not just the diagram: two accurate implementations of one rule are genuinely harder to keep in sync than one.
