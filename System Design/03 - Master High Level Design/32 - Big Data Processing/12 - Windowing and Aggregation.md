# Windowing and Aggregation

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/windowing-and-aggregation

A payments company in Dhanbad runs 20,000 card machines in shops across the Jharkhand coal belt. A streaming job counts sales each minute for a live merchant dashboard. A fraud rule also fires when one machine sees more than 5 declined cards in a minute.

The network in the mining areas is weak. On Diwali evening the mobile tower near Jharia failed for 15 minutes. Machines kept working offline and saved their sales. When the tower came back 900 machines uploaded everything at once.

The dashboard showed those shops at zero for 15 minutes and then a huge spike. The job had grouped sales by the minute they reached the server and not the minute they took place. The fraud rule saw 15 minutes of declined cards land in a single minute and blocked 40 honest shops. Daily totals failed to match bank settlement by ₹6 lakh. A second bug was quieter. A thief made 3 declined attempts at 10:00:50 and 3 more at 10:01:10. Each one minute bucket held only 3 so the rule never fired.

The team rebuilt the job around the time on each sale. Windows now follow the time printed on the receipt. The job waits a little for late events and corrects its totals when stragglers arrive. Fraud checks use overlapping windows. The next tower failure left a small gap that filled itself in within minutes.

![Card machines send events with their own time to a Kafka topic and a stream job keys them by shop and keeps one minute totals in window state which feed the dashboard and fraud alerts](../images/windowing-and-aggregation/overview.png)

*A stream job groups events into windows and keeps running totals*

This topic explains **windowing and aggregation**. You will learn why an endless stream must be cut into finite pieces and how event time differs from processing time. You will also learn the main window types and how watermarks handle late data. Finally you will see where window state lives and how to scale these jobs.

---

## 1. What Is Windowing?

A stream has no end so a question such as what is the total can never finish. A **window** cuts the stream into finite groups of events. An **aggregation** then computes one result for each group such as a count or a sum or an average.

Batch jobs get this for free because a file has a last row. A streaming job must decide for itself when a group is complete. That decision is what makes this topic interesting.

> 💡 **Think of a Toll Plaza Register**
> 
> A clerk at a toll plaza writes a total every hour. Vehicles never stop arriving so the clerk cuts the day into hours and adds up each one.
> 
> A slip from 9:58 sometimes reaches the desk at 10:03 because a booth attendant was slow. A careful clerk writes it under the 9 o'clock hour and does not add it to the 10 o'clock hour. The clerk also waits a few minutes before closing each page.
> 
> **Each hour is a window and the page total is the aggregation. Waiting a few minutes before closing is exactly what a watermark does.**

---

## 2. Event Time and Processing Time

Every event has two times and mixing them up caused the Dhanbad failure.

| Time | Meaning | Example |
|---|---|---|
| Event time | When the thing really happened | Card tapped at 10:00:20 |
| Ingestion time | When it entered the pipeline | Reached Kafka at 10:15:03 |
| Processing time | When the job handled it | Job read it at 10:15:04 |

Processing time is simple and it needs no waiting. Yet its results change with network delays and restarts. If you replay yesterday's data all of it lands in one processing minute. Event time gives the same answer however late or out of order the data arrives. So business numbers should use event time.

The event must carry its own timestamp from the source. Device clocks can drift so keep the server arrival time as well and reject values that are far in the future. The **Clock Skew** topic explains why clocks disagree.

---

## 3. Types of Windows

Five window shapes cover nearly every need.

![A timeline where tumbling windows sit side by side with no overlap and hopping windows overlap as they start every minute and session windows follow bursts of activity with a gap between visits](../images/windowing-and-aggregation/windows.png)

*Tumbling windows never overlap while hopping windows do and session windows follow activity*

| Window | Shape | Each Event Belongs To | Good For |
|---|---|---|---|
| Tumbling | Fixed size with no gaps or overlap | Exactly one window | Sales per minute |
| Hopping | Fixed size that starts every few seconds | Several windows | Rolling five minute average |
| Sliding | Moves with every event | Many windows | Rules such as 5 declines in any minute |
| Session | Grows with activity and ends after a quiet gap | One window for each burst | User visits |
| Global | One endless window with a custom trigger | One window | Fire after every 100 events |

### 3.1 Tumbling Windows

These are the simplest and cheapest because each event updates one result. They have a weakness at the edges. Six declined cards split evenly across a minute boundary land in two windows of 3 each. That is how the thief escaped.

### 3.2 Hopping and Sliding Windows

A hopping window has a size and a slide. A size of 5 minutes with a slide of 1 minute keeps 5 open windows for each key so every event updates 5 results. Cost grows with size divided by slide. Keep that ratio small. A true sliding window reacts on every event and it needs the raw events kept in state.

### 3.3 Session Windows

A session has no fixed length. It starts with an event and stays open until a gap such as 30 minutes passes with no activity. Sessions can merge. If a late event falls between two sessions then it joins them into one. The size of a session is unknown ahead of time so state can grow for very active keys. Set a maximum length as a guard.

---

## 4. Kinds of Aggregation

Some results are cheap to keep and others are not. The difference decides how much state a window needs.

| Kind | Examples | State Needed | Can Merge Parts |
|---|---|---|---|
| Distributive | Count and sum and min and max | One number | Yes |
| Algebraic | Average and standard deviation | A few numbers | Yes |
| Full data | Exact median and exact distinct count | All values | No |

Keep a sum and a count and you have an average. Exact medians are different because you must keep every value. For those use sketches.

### 4.1 Approximate Answers

| Sketch | Answers | Memory | Typical Error |
|---|---|---|---|
| HyperLogLog | Distinct count | About 12 KB | About 1 percent |
| t-digest | Percentiles | A few KB | Very small near the tails |
| Count-Min Sketch | Top items and frequency | A fixed table | Slight overcount |

A dashboard rarely needs an exact number of unique cards. Sketches also merge so one minute results can roll up into hours. Redis offers HyperLogLog out of the box and the **Bloom Filters** topic shows a similar idea.

---

## 5. Late Data and Watermarks

With event time the job must decide how long to wait. Wait too little and totals are wrong. Wait too long and the dashboard feels slow.

### 5.1 Watermarks

A **watermark** is a moving marker that says the job believes all events before this time have arrived. A common rule is the highest event time seen minus a delay such as 2 minutes. When the watermark passes the end of a window that window can produce its result.

A watermark is a guess and not a promise. One slow partition holds back the watermark for the whole job because the job takes the lowest value across inputs. An idle partition with no events can freeze it completely. Flink has an idleness setting for such partitions.

### 5.2 Allowed Lateness

![A sale at 10:00:40 arrives on time and when the watermark passes 10:01 the window closes with a total of 9,000 rupees then a sale at 10:00:55 arrives 6 minutes late and because it is inside allowed lateness the job recomputes the window and corrects it to 10,200 rupees](../images/windowing-and-aggregation/late.png)

*A late event updates a window that already gave a result*

Allowed lateness keeps window state after the first result. A late event then updates the total and the job sends a correction. The sink must accept that correction so it needs to overwrite by window key. An event later than this limit is too late.

| Arrival | What Happens |
|---|---|
| Before the watermark | Counted in the normal result |
| Within allowed lateness | Window recalculates and sends a correction |
| After allowed lateness | Sent to a side output for repair jobs |

Never drop those last events silently. A side output sends them to a separate topic and a nightly batch job can fix the totals. Many companies keep both a fast stream view and a slower correct batch view. The **Lambda Architecture** topic explains that design.

### 5.3 Triggers

A **trigger** decides when a window emits. You can emit early results every 10 seconds so that a dashboard feels live and then a final result at the watermark. Each output either carries the whole total or only the change since last time. Downstream code must know which one it receives.

---

## 6. Where Window State Lives

An open window holds data in the job. With many keys that state can become very large.

- **Memory:** fastest but limited by the heap.
- **RocksDB:** Flink can keep state on local disk so it can far exceed memory.
- **Checkpoints:** the job saves state regularly to S3 so that a crash can resume.
- **Changelog topics:** Kafka Streams writes state changes to Kafka and rebuilds from there.

Estimate state size before you launch. It equals keys times open windows times bytes per window. Remove state on time because a job that never clears old keys grows until it falls over. Long windows such as one day on millions of users are often better served by a store such as Redis or a warehouse.

### 6.1 Exactly Once Results

After a crash the job replays events from its last checkpoint. State rolls back with it so counts stay correct inside the job. The output can still be written twice. Either write to Kafka with transactions or make the sink idempotent by using the shop and window start as a unique key. A second write then simply replaces the first. The **Exactly-Once Processing Semantics** topic explains this in depth.

---

## 7. Scaling Windowed Jobs

A job scales by splitting keys across parallel tasks. All events for one shop go to the same task so that its count stays in one place.

- **Choose a key with spread:** shop id works well and city works badly.
- **Watch hot keys:** one huge merchant can overload a single task.
- **Two stage aggregation:** count on many tasks first by adding a random suffix to the key and then merge the partial counts.
- **Pre aggregate early:** reduce events before the expensive step.
- **Align the clock:** every window closes at once so an output burst appears each minute. Add a small offset per key to spread it.

Two stage aggregation works because counts can be merged. It fits the distributive and algebraic kinds from earlier. The **Hot Partitions** topic covers the same problem in databases.

---

## 8. Tools

Several engines provide windows out of the box.

| Tool | Strength | Notes |
|---|---|---|
| Apache Flink | Rich event time support and large state | Strong watermarks and session windows |
| Kafka Streams | A library with no separate cluster | Good for teams already on Kafka |
| Spark Structured Streaming | Shares code with batch jobs | Micro batches by default |
| Apache Beam | One model across engines | Popular on Google Dataflow |
| ksqlDB | Windows written in SQL | Quick for simple jobs |
| ClickHouse materialized views | Rollups at insert time | Tumbling style totals with no stream job |

Simple tumbling totals may not need a stream engine at all. A materialized view in ClickHouse handles many dashboards. Reach for Flink when you need event time rules and late data handling and session logic. The **Streaming Engines** topic compares them further.

---

## 9. A Worked Example

Here is the Dhanbad job in numbers.

> 💡 **Dry Run**
> 
> - **Load:** 20,000 machines at about 1 sale a minute at peak is about 333 events a second.
> - **Lateness:** 96 percent of events arrive within 2 minutes and 99.5 percent within 20 minutes.
> - **Watermark delay:** 2 minutes so the dashboard shows a first result 2 minutes after each window ends.
> - **Allowed lateness:** 20 minutes so about 22 one minute windows stay open per shop.
> - **Totals state:** 20,000 shops times 22 windows times 64 bytes is about 28 MB.
> - **Fraud state:** a one minute window sliding every 10 seconds means 6 open windows per machine.
> - **Thief test:** 3 declines at 10:00:50 and 3 at 10:01:10 sit inside the window from 10:00:30 to 10:01:30 and the rule fires.
> - **Tower failure:** 900 machines upload 15 minutes of sales. All of it lands in the correct minutes and the 20 minute limit covers it.
> - **Beyond the limit:** 0.5 percent go to a side topic and a nightly job repairs the totals.

| Measure | Processing Time Windows | Event Time Windows |
|---|---|---|
| Shops blocked by the false rule | 40 | 0 |
| Gap in settlement totals | ₹6 lakh | Under ₹2,000 before repair |
| Thief with split attempts | Missed | Caught |
| Time to first dashboard number | Instant | About 2 minutes |
| Replaying a day of data | Wrong totals | Same totals |

---

## 10. Real World Examples

These systems depend on windows every second.

| System | Use of Windows |
|---|---|
| Uber | Surge prices from demand counted in short windows per area |
| Netflix | Session windows for viewing analytics |
| Stripe | Fraud signals such as attempts per card in recent minutes |
| Twitter trends | Hashtag counts in hopping windows |
| Prometheus | Rate functions compute over a sliding range of samples |

---

## 11. Common Mistakes

These mistakes give wrong numbers that look right.

- **Using processing time for business totals:** outages and replays corrupt the numbers.
- **Trusting device clocks blindly:** a wrong date can open a window years away.
- **Silently dropping late events:** totals never match the bank.
- **Tumbling windows for fraud rules:** attempts across a boundary go unseen.
- **Small slide with a large size:** one event updates thousands of windows.
- **Forgetting idle partitions:** the watermark stops and no window closes.
- **Unbounded state:** old keys are never cleared and the job dies.
- **Sinks that cannot overwrite:** corrections become duplicates.

---

## 12. Questions Interviewers Ask

Windowing comes up in designs for analytics and fraud and trending features.

- **What is the difference between tumbling and hopping windows?** Tumbling windows never overlap while hopping windows share events.
- **When do you use a session window?** When activity comes in bursts such as user visits.
- **Why prefer event time?** Results stay the same despite delays and replays.
- **What is a watermark?** A marker that says events before this time have probably arrived.
- **What happens to late events?** Update the window within allowed lateness and send the rest to a side output.
- **How do you handle a hot key?** Two stage aggregation with a random suffix.
- **How do you count distinct users cheaply?** HyperLogLog with a small error.
- **How do you avoid duplicate outputs?** Write with the key and window start so a retry replaces the old row.

> **Golden Rule**
> 
> Group events by when they happened and not when they arrived. Wait a little and correct what comes later and never throw a late event away in silence.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Window | A finite group cut from a stream |
| Event time | When it really happened |
| Processing time | When the job saw it |
| Tumbling | Fixed with no overlap |
| Hopping | Fixed with overlap |
| Session | Ends after a quiet gap |
| Sketches | HyperLogLog and t-digest |
| Watermark | Estimate of completeness |
| Allowed lateness | Corrections after the first result |
| Side output | Keeps events that are too late |
| State size | Keys times windows times bytes |
| Hot key | Two stage aggregation |
