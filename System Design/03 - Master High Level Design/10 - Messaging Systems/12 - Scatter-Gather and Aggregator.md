# Scatter-Gather and Aggregator

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/scatter-gather-and-aggregator

A freight booking app in Bhiwandi helps small traders book trucks. A trader enters a route such as Bhiwandi to Indore and the load weight. The app asks twelve partner transporters for a price and shows the best offers.

The first version asked the transporters one after another. Most answered in under a second but a few took five or six seconds. A trader often waited ten to fourteen seconds and many simply closed the app. The founder noticed that more than a third of quote searches ended without a booking.

The team rebuilt the search with **scatter gather**. The quote service now sends the request to all twelve transporters at the same time. An **aggregator** collects the replies and stops waiting after two seconds. It then shows the best five quotes it has. Traders now see prices in about one and a half seconds.

![A customer asks for Bhiwandi to Indore and the quote service scatters the request to transporter A and transporter B up to transporter L then an aggregator collects quotes and within 2 seconds the best five quotes are shown to the customer](../images/scatter-gather-and-aggregator/overview.png)

*Ask everyone at once and combine what comes back*

This topic explains **scatter gather** and the **aggregator**. You will learn how a request is spread out and how replies are matched and combined. You will also learn when an aggregator should decide it has enough and why tail latency matters so much. Finally you will see how search engines and sharded databases use the same pattern.

---

## 1. What Scatter-Gather Means

Scatter gather has three parts.

| Part | Job |
|---|---|
| Scatter | Send the same request to many recipients in parallel |
| Recipients | Each works on its own and returns an answer |
| Gather | Collect the answers and combine them into one response |

It looks like fan out and fan in but the focus is different. Fan out of work usually splits one job into different pieces and waits for every piece. Scatter gather usually asks **the same question** to several parties and someone is waiting for the answer right now. Speed matters more than completeness. The **Fan-Out and Fan-In** topic covers splitting background jobs.

> 💡 **Think of Asking Shops for a Price**
> 
> You need a new fridge. You could visit one shop then the next and the next. That takes all day. Instead you send the same WhatsApp message to six shops at once asking for their best price.
> 
> Within an hour four shops reply. One shop never answers. You do not wait forever for that last shop. You compare the four prices and pick the best one.
> 
> **Sending one message to six shops is the scatter. Comparing the replies that arrive in time is the gather and you are the aggregator.**

---

## 2. Two Ways to Scatter

Enterprise Integration Patterns describe two styles.

| Style | How Recipients Are Chosen | Example |
|---|---|---|
| Recipient list | The sender knows the exact list of recipients | Twelve partner transporters |
| Broadcast or auction | The request goes to a topic and anyone subscribed may answer | Open bidding where the number of bidders is unknown |

With a recipient list the aggregator knows how many replies to expect. With a broadcast it does not so it must rely on a deadline or a minimum number of replies. Recipient lists are more common in system design interviews because shards and partners are usually known in advance.

---

## 3. The Aggregator

The aggregator is the stateful heart of the pattern. It must answer three questions for every request.

1. **Which replies belong together?** This is correlation.
2. **When is the set complete?** This is the completion condition.
3. **How are replies combined?** This is the aggregation strategy.

### 3.1 Correlation

Each scattered message carries a **correlation id** such as r91. Every reply carries the same id. The aggregator keeps a small record for each open request with the replies received so far. When the request finishes the record is removed. Replies that arrive after removal are dropped. The **Command Message and Message Envelope** topic shows where correlation ids live in a message.

### 3.2 Completion Conditions

![The aggregator for request r91 asks when it is complete and the options are all replies which gives a complete answer but the slowest sets the speed or first reply which gives the fastest answer from any replica or enough replies such as a quorum of 8 of 12 or a deadline which gives a partial answer that is always on time](../images/scatter-gather-and-aggregator/strategies.png)

*The completion rule trades completeness for speed*

| Condition | Good For | Risk |
|---|---|---|
| Wait for all | Totals and reports that must be exact | One slow recipient delays everyone |
| First reply | Identical replicas where any answer is correct | Extra load on all replicas |
| Enough replies | Quorum reads and best of many quotes | Must pick the right number |
| Deadline | User facing search and pricing | Some answers are missing |
| Deadline or all | Most real systems | Slightly more logic |

The most common choice is a mix. Finish when every reply has arrived or when the deadline passes whichever comes first.

### 3.3 Combining the Replies

- **Pick the best:** lowest price or highest score.
- **Merge and sort:** combine search hits from shards and keep the top ten.
- **Sum or count:** add partial counts from each partition.
- **Remove duplicates:** two sources may return the same hotel or the same product.
- **Vote:** take the value most replicas agree on.

---

## 4. Tail Latency

Scatter gather has a hidden cost. The overall response is only as fast as the slowest reply that it needs.

![The quote service sends request r91 to a fast transporter and a slow transporter and the fast one replies 18500 rupees after 400 ms then the deadline of 2 seconds is reached so the service replies with the quotes in hand and the slow transporter replies 17900 rupees after 6 seconds and that late quote is dropped](../images/scatter-gather-and-aggregator/deadline.png)

*A deadline stops one slow recipient from slowing every request*

Suppose each recipient is slow only 1 percent of the time. With twelve recipients the chance that at least one is slow is about 1 minus 0.99 to the power 12. That is about 11 percent. With a hundred recipients it rises to about 63 percent. Rare slowness at one server becomes common slowness for the whole request.

| Recipients | Chance At Least One Is Slow |
|---|---|
| 1 | 1 percent |
| 12 | About 11 percent |
| 50 | About 39 percent |
| 100 | About 63 percent |

Google described this in the paper **The Tail at Scale**. Common fixes are listed below.

- **Deadlines:** return what you have when time runs out.
- **Hedged requests:** send a second copy to another replica if the first is slow. The **Request Hedging** topic explains the idea.
- **Good enough answers:** nine shards out of ten is often fine for search.
- **Fewer recipients:** ask only the shards or partners that can possibly answer.

---

## 5. Synchronous or Message Based

The pattern can be built in two main ways.

| Style | How It Works | Good For |
|---|---|---|
| Parallel calls | Start many HTTP or gRPC calls at once and wait on all of them with a timeout | Fast user facing requests |
| Messages | Publish requests to queues and collect replies on a reply queue by correlation id | Slow partners and long running work |

### 5.1 Steps for the Parallel Call Version

1. Create a correlation id and start a deadline timer.
2. Start every call without waiting for the previous one.
3. Add each reply to a result list as it arrives.
4. Stop when all replies are in or the timer fires.
5. Cancel calls that are still running so they stop using threads and sockets.
6. Combine the result list and return the answer.

### 5.2 Steps for the Message Version

The aggregator saves each reply in Redis or a database under the correlation id with an expiry time. A scheduled check closes requests whose deadline has passed. Because state lives outside the process another aggregator instance can finish a request if the first one crashes.

Parallel calls are simpler and keep state in memory for a few seconds. Message based scatter gather survives restarts because the aggregator stores its state in a database or a cache. Use messages when replies can take minutes or when recipients are offline at times.

---

## 6. Handling Failures

Some recipients will fail. The aggregator must still give a sensible answer.

- **Treat errors like missing replies:** continue with the replies that worked.
- **Retry only within the deadline:** a retry that arrives after the answer is useless.
- **Use circuit breakers:** stop asking a partner that has failed many times in a row.
- **Report what is missing:** show results from nine of ten shards with a note if exactness matters.
- **Fail the whole request only when required:** totals and payments may need every reply.

The **Circuit Breaker Pattern** topic explains how a breaker opens and closes.

---

## 7. Search Engines and Sharded Databases

Scatter gather is everywhere in data systems.

| System | How It Uses Scatter-Gather |
|---|---|
| Elasticsearch | A query goes to every shard and each returns its top hits. The coordinating node merges them then fetches the winning documents. |
| Sharded SQL without a shard key | A query that cannot be routed to one shard is sent to all and results are merged |
| Cassandra quorum reads | The coordinator asks several replicas and returns once enough agree |
| Web search | The index is split across thousands of machines and results are merged in milliseconds |

This is why choosing a good shard key matters. A query that includes the shard key goes to one shard. A query without it becomes a scatter gather across every shard and gets slower as the cluster grows. The **Sharding** topic covers shard keys.

---

## 8. Cost and Load

Every request becomes N requests. That multiplies load on recipients and on the network.

- **Cache recent answers:** the same route asked many times in an hour can reuse quotes.
- **Limit the recipient list:** skip transporters that do not serve the route.
- **Cap parallel calls:** protect partners with rate limits.
- **Watch partner quality:** drop or deprioritise recipients that are often slow.

---

## 9. A Worked Example

Here is the Bhiwandi freight app after the change.

> 💡 **Dry Run**
> 
> - **Recipients:** 12 transporters and each replies in about 300 ms to 1.2 seconds on a normal day.
> - **Slow partners:** two transporters sometimes take 5 to 6 seconds.
> - **Before:** sequential calls averaged about 700 ms each so 12 calls took about 8.4 seconds and slow days reached 14 seconds.
> - **Scatter:** all 12 requests start at once with correlation id r91.
> - **Completion:** finish when all 12 reply or after 2 seconds.
> - **Typical result:** 11 of 12 quotes arrive in about 1.3 seconds and the page shows the best five.
> - **Late replies:** quotes after the deadline are dropped but saved to a cache for the next search on that route for 30 minutes.
> - **Circuit breaker:** a transporter failing 5 times in a row is skipped for 10 minutes.
> - **Outcome:** searches without a booking fell from about 36 percent to about 21 percent.

| Measure | Sequential | Scatter-Gather |
|---|---|---|
| Typical wait | About 8.4 seconds | About 1.3 seconds |
| Worst wait | About 14 seconds | 2 seconds |
| Quotes shown | All 12 eventually | Best 5 from about 11 |
| Searches without a booking | About 36 percent | About 21 percent |

---

## 10. Real World Examples

Many products depend on this pattern.

| Example | Use |
|---|---|
| Travel metasearch such as Skyscanner | Ask many airlines and agents for fares and merge the results |
| Insurance comparison sites | Request quotes from several insurers at once |
| Elasticsearch and OpenSearch | Query every shard and merge top hits |
| Google web search | Fan a query over a huge index and return within a strict deadline |
| Apache Camel | Ships ready made scatter gather and aggregator components |

---

## 11. Common Mistakes

These mistakes make scatter gather slow or wrong.

- **No deadline:** one slow recipient makes every request slow.
- **Missing correlation ids:** replies get mixed between requests.
- **Keeping aggregator state forever:** memory grows with every request.
- **Retrying past the deadline:** work that nobody will see.
- **Asking every shard for every query:** poor shard keys turn simple reads into cluster wide work.
- **Hiding partial results:** some screens must tell the user that data is incomplete.
- **No protection for partners:** a busy hour floods them with parallel calls.

---

## 12. Questions Interviewers Ask

Scatter gather appears in search and pricing and sharding questions.

- **What is scatter gather?** Sending one query to many parties in parallel and combining their replies.
- **What does the aggregator do?** Correlates replies and decides when the set is complete and combines them.
- **What is a correlation id?** An id carried by the request and every reply so replies can be grouped.
- **Why use a deadline?** Tail latency grows quickly as the number of recipients grows.
- **How do you reduce tail latency?** Deadlines and hedged requests and fewer recipients.
- **How is it different from fan out of work?** Same question to many parties with a user waiting rather than a split background job.
- **Where do databases use it?** Queries without a shard key and quorum reads.
- **What if a recipient fails?** Continue with others and use circuit breakers.

> **Golden Rule**
> 
> Ask everyone at once and decide in advance when you have enough. A clear deadline turns rare slow recipients from a user problem into a small loss of completeness.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Scatter | One request copied to every recipient |
| Gather | Collect and combine replies |
| Aggregator | Correlation plus completion plus combine |
| Correlation id | Groups replies of one request |
| Recipient list | Known set and expected count |
| Broadcast | Unknown bidders so use a deadline |
| Completion | All or first or quorum or deadline |
| Tail latency | Slow 1 percent becomes common with many recipients |
| Fixes | Deadlines and hedging and fewer recipients |
| Failures | Continue with partial results |
| Databases | Missing shard key means asking every shard |
| Cost | One request becomes N requests |
