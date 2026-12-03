# Pipe-and-Filter Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/pipe-and-filter-architecture

A tax software company in Rajkot helps 2,000 wholesale traders file their GST returns. Traders upload photos and PDFs of purchase invoices. The system reads each invoice and pulls out the seller GSTIN and the invoice number and the amounts and the tax. It checks the GSTIN with the government portal and then saves clean rows for the monthly GST filing.

The first version was one long script of about 3,000 lines. It read the file and ran OCR and parsed fields and checked the GSTIN and saved the row all in one place. Near the 11th of each month when returns are due uploads jumped from 2,000 a day to 40,000. OCR was the slow part but the only way to go faster was to start more copies of the whole script. Each copy loaded the OCR model and the GST client and the database pool even though most of them sat idle. Once a small change to the date parser broke tax totals because both lived in the same function.

The team split the script into six small steps joined by queues. Each step did one job and handed its output to the next. On deadline day they ran eight copies of the OCR step and one or two copies of every other step. A bug in the date step could now be fixed and tested without touching the tax step.

![Invoices flow from an upload source through OCR and field extraction and a GSTIN check that sends invalid invoices to a review queue then a currency step and finally a sink that saves rows with a queue between every pair of steps](../images/pipe-and-filter-architecture/overview.png)

*Each invoice moves through six filters joined by pipes*

This topic explains the **pipe and filter architecture**. You will learn what filters and pipes are and the rules that keep filters independent. You will also learn how data flows and how to find and fix the slowest stage and how to handle bad records. Finally you will see where this pattern shows up in real systems from the Unix shell to compilers and data pipelines.

---

## 1. What Is Pipe and Filter?

Pipe and filter is an architecture where a task is broken into a chain of independent processing steps. Each step is called a **filter**. A filter reads data from its input and transforms it and writes the result to its output. Filters are connected by **pipes** which carry data from the output of one filter to the input of the next.

Filters do not call each other and do not share memory. A filter only knows the format of the data it receives and the format it sends out. It does not know which filter came before it or which one comes after it. That is what makes filters easy to reuse and rearrange.

> 💡 **Think of a Home RO Water Purifier**
> 
> Tap water passes through several stages. A sediment filter removes sand. A carbon filter removes chlorine and smell. The RO membrane removes dissolved salts. A UV lamp kills germs. Each stage does one job and has no idea what happens in the other stages. Small tubes carry water from one stage to the next.
> 
> If the carbon filter wears out you replace only that cartridge. If your water has no sand you can skip the sediment stage. If you want mineral water you can add one more cartridge at the end.
> 
> **Pipe and filter software works the same way. Each filter is one cartridge and the data is the water flowing through.**

---

## 2. Where the Idea Came From

The idea is older than most languages in use today. In 1964 Doug McIlroy at Bell Labs wrote a memo saying programs should connect like garden hoses so the output of one could screw into the input of another. In 1973 Ken Thompson added pipes to Unix and the Unix philosophy grew around them. Write programs that do one thing well. Write programs that work together. Use text streams as the common format.

Mary Shaw and David Garlan later listed pipe and filter as one of the classic architectural styles in their 1996 book on software architecture. Today the same idea sits under data pipelines and stream processors and media encoders and compilers.

### 2.1 A Unix Pipeline

Suppose you want the ten pages that returned the most 404 errors in a web server log. In a Unix shell you chain seven small programs. Each one reads lines and writes lines. None of them knows about the others.

![A Unix pipeline where cat reads 120,000 log lines and grep keeps 3,400 error lines and awk picks the URL column and sort groups equal URLs and uniq counts 410 URLs and a reverse numeric sort and head give the top 10 broken pages](../images/pipe-and-filter-architecture/unix.png)

*Seven small programs joined by pipes answer one question*

The kernel gives each pipe a small buffer. If grep writes faster than awk reads then grep waits when the buffer is full. If awk is faster it waits when the buffer is empty. All seven programs run at the same time on different lines. That is a full pipe and filter system in one line of shell.

---

## 3. The Building Blocks

Every pipe and filter system is made of a few kinds of parts. The invoice pipeline from the story has all of them.

| Part | What It Does | Invoice Example |
|---|---|---|
| Source | Produces data and pushes it into the first pipe | Upload service that puts each new file on a queue |
| Transformer filter | Changes each item into a different form | OCR turns an image into text |
| Tester filter | Passes good items and drops or diverts bad ones | GSTIN check sends invalid invoices to review |
| Enricher filter | Adds data from another place | Currency step adds the rupee value |
| Pipe | Carries items between filters and buffers them | A queue between OCR and field extraction |
| Sink | Consumes the final output | Writer that saves rows for the GST return |

### 3.1 What Counts as a Pipe

A pipe can be many things. The choice decides how far apart filters can live and whether data survives a crash.

| Pipe Type | Example | Survives a Crash | Typical Use |
|---|---|---|---|
| In memory stream | Unix pipe or Java streams | No | One machine and short jobs |
| File | CSV written by one step and read by the next | Yes | Nightly batch jobs |
| Message queue | RabbitMQ or Amazon SQS | Yes | Services on many machines |
| Log or topic | Kafka topic | Yes and can be replayed | Streaming pipelines with many readers |
| Network stream | gRPC stream | No | Low latency link between two steps |

The Rajkot team used SQS queues as pipes. A crashed OCR machine loses nothing because the invoice stays in the queue until a filter confirms it is done.

---

## 4. The Rules That Keep Filters Independent

The pattern only pays off if filters stay independent. These rules protect that independence.

1. **One job per filter:** a filter that does OCR should not also check tax rules.
2. **No shared state:** filters do not read each other's memory or tables. Everything a filter needs comes through its input pipe or from its own store.
3. **Agree only on the data format:** each pipe carries a known format such as a JSON record with fixed fields. As long as the format holds any filter can be swapped.
4. **No knowledge of neighbours:** a filter does not know who sends it data or who reads its output.
5. **Handle items one at a time when possible:** a filter that passes each item on as soon as it is done lets the next filter start early.

When these rules hold you can add and remove and reorder filters without touching the others. You can also test each filter alone by feeding it sample input and checking its output. A new team member can understand one filter in an afternoon because it is small and has one clear purpose.

---

## 5. How Data Flows

Data can move through a pipeline in a few ways. The choice affects speed and memory and how errors show up.

### 5.1 Push and Pull

In a **push** pipeline each filter sends its output to the next as soon as it is ready. The source drives the flow. In a **pull** pipeline the last filter asks the one before it for the next item and that request travels back to the source. The sink drives the flow. Unix pipes mix both. A writer blocks when the buffer is full and a reader blocks when it is empty.

### 5.2 Streaming and Batch Sequential

In a **streaming** pipeline each item moves to the next filter as soon as it is processed. The first result comes out quickly and memory stays small. In a **batch sequential** pipeline each step processes the whole batch and writes it out before the next step starts. Old mainframe jobs and many nightly ETL jobs work this way. It is simpler to restart but the first result arrives only after every step has finished the whole batch.

| Style | First Result | Memory | Restart After Failure |
|---|---|---|---|
| Streaming | Within seconds | Small | Needs care to avoid repeats |
| Batch sequential | After the whole batch | Large files between steps | Rerun the failed step from its input file |

### 5.3 Backpressure

If a filter is slower than the one before it items pile up in the pipe between them. A bounded pipe solves this by blocking or slowing the faster filter when it is full. This is called **backpressure**. Without it a fast source can fill memory or disk and crash the system. The **Backpressure Handling** topic covers the methods in detail.

---

## 6. Straight Lines and Graphs

Real pipelines are not always a straight line. They often split and join.

- **Linear:** one filter after another. Most pipelines start here.
- **Fan out:** one filter sends items to several copies of the next filter to share the work. It can also send each item to several different filters that each need it.
- **Fan in:** several filters write into one pipe that feeds a single filter such as a writer.
- **Branch by type:** a router filter sends photos to OCR and sends digital PDFs straight to the text parser.

A pipeline with branches and joins is really a directed graph with no cycles. Tools such as Apache Beam and Apache Flink and GStreamer let you describe that graph and then run it across many machines. The graph view also helps when you plan capacity because every path through it has its own slowest step.

---

## 7. Finding and Fixing the Slowest Filter

A pipeline can never be faster than its slowest filter. Every item passes through every filter on its path so the slowest one sets the pace.

![Bar chart of invoices per hour for each filter where OCR with one copy manages only 1,800 against a peak demand of 6,000 while OCR with eight copies reaches 14,400 and the GSTIN check at 12,000 becomes the next limit](../images/pipe-and-filter-architecture/bottleneck.png)

*One OCR copy cannot meet the peak but eight copies can*

Two simple formulas cover most planning.

- **Throughput:** the items per hour a pipeline can handle equals the lowest throughput among its filters.
- **Latency:** the time for one item equals the time spent in each filter plus the time it waits in each pipe.

To raise throughput find the slowest filter and run more copies of it. Because a filter shares no state you can add copies without changing any code. The copies read from the same input pipe and each one takes different items. This is the competing consumers idea from the **Message Queues** topic.

The queue in front of each filter tells you where the bottleneck is. A queue that keeps growing sits in front of the slow filter. Queues after it stay short because the slow filter starves them.

### 7.1 When Order Matters

Running several copies of a filter can change the order of items. If invoice 2 finishes OCR before invoice 1 they reach the next step out of order. Invoice work does not care. Where order does matter such as payments on one bank account you partition the pipe by a key. All items with the same key then go to the same copy in order. Kafka does this with partitions.

---

## 8. Handling Bad Data and Failures

An error in one filter must not stop the whole line. These habits keep a pipeline healthy.

- **Divert bad items:** a filter that cannot process an item sends it to an error pipe or **Dead Letter Queue** with the reason. Good items keep flowing.
- **Retry short failures:** a call to the GST portal that times out can be retried a few times with a growing delay before the item is diverted.
- **Make filters idempotent:** after a crash some items may be processed twice. A filter that gives the same result for the same input makes repeats harmless. The **Idempotency** topic explains how.
- **Carry an id:** every item keeps one id from source to sink so you can trace where it got stuck. The **Correlation IDs** topic covers the idea.
- **Watch every pipe:** queue length and the age of the oldest item are the best health signals for a pipeline.
- **Version the data format:** add a version field to each record so a filter can read old and new layouts during a rollout.

---

## 9. A Worked Example

The Rajkot team rebuilt invoice processing as six filters joined by SQS queues. Here are the numbers for the busy day before the deadline.

> 💡 **Dry Run**
> 
> - **Load:** 40,000 invoices arrive between 9 AM and 9 PM. That is about 3,300 per hour on average. The peak hour after lunch brings about 6,000.
> - **Time per invoice for one copy:** intake 50 ms and OCR 2 seconds and field extraction 100 ms and GSTIN check 300 ms and currency 20 ms and save 40 ms.
> - **Capacity per hour for one copy:** intake 72,000 and OCR 1,800 and extraction 36,000 and GSTIN check 12,000 and currency 180,000 and save 90,000.
> - **Bottleneck:** OCR at 1,800 per hour. With one copy the peak hour leaves a backlog of 4,200 invoices and it keeps growing.
> - **Fix:** run 4 OCR copies all day and add 4 more at peak. Eight copies handle 14,400 per hour which beats the peak of 6,000 with room to spare.
> - **Next limit:** the GSTIN check at 12,000 per hour. It is still twice the peak so no change is needed now.
> - **Latency for one invoice:** 50 plus 2,000 plus 100 plus 300 plus 20 plus 40 ms is about 2.5 seconds of work. Queue waits add a few hundred milliseconds.
> - **Cost:** only OCR machines grow at peak. The other five filters run one or two small copies all day.

| Measure | One Big Script | Pipe and Filter |
|---|---|---|
| Scaling at peak | More copies of the whole script on large machines | More copies of OCR only |
| Backlog on deadline day | Thousands of invoices late by evening | None |
| Effect of a date parser bug | Wrong tax totals | Only the extraction filter changes |
| Testing a change | Run the whole script end to end | Feed sample input to one filter |
| Finding a stuck invoice | Search one large log | Look at which queue holds its id |

---

## 10. Real World Examples

Once you know the shape you will see it in many places.

| System | Filters | Pipes |
|---|---|---|
| Unix shell | Small programs such as grep and sort | Pipe buffers in the kernel |
| Compilers | Lexer then parser then type checker then optimizer then code generator | Token streams and syntax trees in memory |
| Logstash | Input and filter and output plugins | In memory or persistent queues |
| FFmpeg and GStreamer | Decoders and scalers and encoders | Frame buffers |
| Apache Beam and Flink | Transforms in a data flow graph | Streams between workers |
| Kafka Streams | Map and join and aggregate steps | Kafka topics |
| Machine learning pipelines | Cleaning then feature steps then the model | Data frames in memory |

Image upload flows in many apps follow this shape too. A new photo goes through a virus scan then a resize then a thumbnail step then a watermark and is finally stored. The **Image Optimization** topic shows such a flow. The **ETL Pipelines** topic is another close relative where data moves from sources into a warehouse through a chain of transforms.

---

## 11. Strengths and Limits

Like every pattern pipe and filter fits some problems much better than others.

| Strengths | Limits |
|---|---|
| Each filter is simple and easy to test alone | Data is converted between formats at every pipe which costs CPU |
| Filters can be reused and reordered | Poor fit for interactive flows that need a quick reply |
| Only the slowest filter needs more copies | Shared state across steps is awkward to model |
| A team can own one filter without touching others | Long chains add latency at every hop |
| Pipes absorb short bursts of load | An error can show up far from where it started |

Pipe and filter fits data transformation work where items flow one way. It fits badly where a user waits for a quick answer that needs steps to talk back and forth. It also fits badly where every step must read and change the same record together inside one transaction.

---

## 12. Comparing With Related Patterns

Pipe and filter is often confused with a few nearby patterns. The table shows how they differ.

| Pattern | Main Idea | Difference From Pipe and Filter |
|---|---|---|
| Layered architecture | Each layer calls the one below and waits for a reply | Filters pass data forward and never wait for a reply |
| Event-driven architecture | Services react to events and any service can subscribe | The flow is open while a pipeline has a fixed order of steps |
| ETL pipelines | Extract then transform then load into a warehouse | ETL is one common use of pipe and filter |
| Microservices | Independent services owned by teams | A filter may be a service but most services are not filters |
| Chain of Responsibility | Handlers pass a request along until one handles it | Any handler may stop the chain while every filter sees every item |

---

## 13. Common Mistakes

Most pipeline trouble comes from a short list of mistakes.

- **Fat filters:** one filter doing three jobs so it cannot be scaled or reused separately.
- **Hidden shared state:** two filters reading and writing the same table so changing one breaks the other.
- **Unbounded pipes:** queues with no limit that grow until memory or disk runs out.
- **Crashing on one bad item:** stopping the whole line instead of diverting that item aside.
- **No ids on items:** nobody can tell where a missing invoice got stuck.
- **Too many tiny filters:** splitting work so finely that moving data costs more than processing it.
- **Changing a format without warning:** a filter starts sending a different layout and the next filter fails.

---

## 14. Questions Interviewers Ask

Pipe and filter shows up in designs for data pipelines and media processing and log processing. These answers cover the usual follow ups.

- **What is the pipe and filter style?** A chain of independent filters that each transform data joined by pipes that carry the data forward.
- **What rules should a filter follow?** One job and no shared state and no knowledge of neighbours and agreement only on the data format.
- **How do you find the bottleneck?** Look for the filter with the lowest throughput. Its input queue grows while queues after it stay short.
- **How do you scale a pipeline?** Run more copies of the slowest filter reading from the same pipe.
- **What happens to bad records?** They go to an error pipe or dead letter queue with the reason so good records keep flowing.
- **How is it different from layered architecture?** Layers call down and wait for a reply while filters push data one way.
- **When would you avoid it?** For quick request and reply flows or when every step must change shared state together.

> **Golden Rule**
> 
> Keep every filter small and blind to its neighbours and put a bounded pipe between each pair. Then scale only the slowest filter and send bad items aside so the line never stops.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | A chain of filters joined by pipes |
| Filter | Reads input and transforms it and writes output |
| Pipe | Carries and buffers data between filters |
| Source and sink | Where data enters and where it leaves |
| Rules | One job and no shared state and a fixed data format |
| Origin | Unix pipes from McIlroy and Thompson |
| Streaming or batch | Item by item or whole batch per step |
| Throughput | Set by the slowest filter |
| Latency | Sum of filter time and queue wait |
| Scaling | More copies of the slowest filter |
| Bad data | Divert to a dead letter queue |
| Examples | Unix shell and compilers and Logstash and Beam |
