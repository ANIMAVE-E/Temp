# Reservoir Sampling

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/reservoir-sampling

A customer support company in Vellore handles chats for 20 banks. Regulators expect a daily audit so the quality team reads 1,000 chats each evening. The sample must be fair so that every chat has the same chance of being picked.

The first version simply took the first 1,000 chats of the day. Those all came before 9:40 AM and all from the day shift. The audit reported rule breaks in 2 percent of chats. Then a bank found serious mistakes in chats handled at night. The night team had never been audited at all.

The team then took every 100th chat. On a quiet day of 20,000 chats that gave only 200. On salary day with 12 lakh chats it gave 12,000 which nobody could read. Worse still chats were handed to agents in strict rotation and there were exactly 100 agents on a shift. Every 100th chat went to the same person.

Next they tried saving every chat and shuffling them at midnight. With 12 lakh chats of about 8 KB each that meant 9.6 GB in one job which often ran out of memory. The audit team also wanted a live sample through the day.

A senior engineer replaced all of it with about 10 lines of logic. The job keeps exactly 1,000 chats in memory. Each arriving chat gets a fair random chance of replacing one of them. At any moment the 1,000 held are a fair sample of everything seen so far and nobody needs to know how many chats the day will bring. The real rate of rule breaks turned out to be 5 percent.

![Chat number i arrives and the job picks a random slot from 1 to i and if the slot is between 1 and k it replaces that slot in the reservoir and otherwise it skips the chat](../images/reservoir-sampling/overview.png)

*Each new item gets one fair chance to enter the reservoir*

This topic explains **reservoir sampling**. You will learn why simple sampling methods fail on a stream and how the algorithm works step by step. You will also see a short proof that it is fair and how to make it faster. Finally you will learn weighted sampling and how to merge samples across servers.

---

## 1. What Is Reservoir Sampling?

Reservoir sampling picks a fixed number of items at random from a stream whose length is unknown. It makes one pass and uses a fixed amount of memory. After any number of items each one seen so far has an equal chance of being in the sample.

The small store of chosen items is the **reservoir** and its size is written as k. The total seen so far is n. The method needs only a counter and k slots.

> 💡 **Think of a Lucky Draw at a College Fest**
> 
> A college fest runs a lucky draw for visitors. The box can hold only 10 slips and nobody knows how many people will come. Fair play says every visitor must have the same chance at the end.
> 
> The first 10 visitors drop their slips in. Visitor number 100 gets a 10 in 100 chance to enter and if lucky replaces a random slip. Visitor number 1,000 gets a 10 in 1,000 chance. Late visitors get smaller chances but early slips also face more rounds of being pushed out.
> 
> **Those two effects cancel out exactly. At closing time every visitor had the same chance of being in the box.**

---

## 2. Why Simple Methods Fail

Each of the obvious ideas breaks one of three needs. The sample must be fair and of fixed size and it must fit in memory.

| Method | Fair | Fixed Size | Fixed Memory | Problem |
|---|---|---|---|---|
| First k items | No | Yes | Yes | Only the morning is covered |
| Every Nth item | Often no | No | Yes | Matches hidden patterns |
| Keep each with 1 percent chance | Yes | No | No | Size grows with traffic |
| Store all and shuffle | Yes | Yes | No | Too much data |
| Reservoir sampling | Yes | Yes | Yes | Rare groups can be missed |

A fixed percentage is a fine method when you know your traffic and accept a changing sample size. Reservoir sampling is for the case where the size must stay fixed and the stream length is unknown.

---

## 3. The Algorithm

The basic version is known as **Algorithm R**. Donald Knuth credits it to Alan Waterman in The Art of Computer Programming. The steps are short.

1. Put the first k items straight into the reservoir.
2. For item number i after that pick a random whole number j from 1 to i.
3. If j is k or smaller then replace the item in slot j with item i.
4. If j is larger than k then skip item i.

Item i therefore enters with a chance of k over i. It replaces a random existing item. Everything runs in constant time per item and constant memory.

### 3.1 A Short Dry Run

Take k equal to 2 and items A to E in order.

| Item | i | Chance to Enter | Random j | Result | Reservoir |
|---|---|---|---|---|---|
| A | 1 | Fills | None | Slot 1 | A |
| B | 2 | Fills | None | Slot 2 | A B |
| C | 3 | 2 in 3 | 2 | Replaces slot 2 | A C |
| D | 4 | 2 in 4 | 4 | Skipped | A C |
| E | 5 | 2 in 5 | 1 | Replaces slot 1 | E C |

---

## 4. Why It Is Fair

The claim is that after n items each one sits in the reservoir with odds of k over n. New items get a smaller chance but older items must survive more rounds.

![With a reservoir of 1,000 the chance of entering is 100 percent for chat 1,000 and 50 percent for chat 2,000 and 20 percent for chat 5,000 and 10 percent for chat 10,000 and 1 percent for chat 1,00,000](../images/reservoir-sampling/chance.png)

*Later items get a smaller chance to enter*

### 4.1 The Proof

Follow one item that arrived at position i. It enters with probability k over i.

Now take any later item t. That item enters with probability k over t. If it enters it picks one of the k slots at random so it hits our item with a chance of 1 divided by k. Multiply those and the chance of being pushed out at step t is 1 divided by t. So the chance of surviving step t is t minus 1 divided by t.

Multiply all the survival chances from i plus 1 up to n. The product is i over i plus 1 times i plus 1 over i plus 2 and so on. Nearly everything cancels and i divided by n remains. Multiply that by the entry chance of k divided by i and the i cancels too. The answer is k divided by n for every item.

| Position | Chance to Enter | Chance to Survive | Final Chance |
|---|---|---|---|
| i equal to 100 with k of 100 | 100 percent | 100 in 10,000 | One in 100 |
| i equal to 1,000 | 10 percent | 1,000 in 10,000 | One in 100 |
| i equal to 10,000 | 1 percent | 100 percent | One in 100 |

The table uses n of 10,000. Every row ends at the same 1 percent and that is the whole idea.

---

## 5. Making It Faster

Algorithm R needs a random number for every item. On a stream of billions that adds up and most of those numbers lead to a skip.

Late in the stream almost every item is skipped so it is wasteful to roll for each one. Better methods work out how many items to skip next and jump straight there.

| Algorithm | Author | Idea | Random Numbers Needed |
|---|---|---|---|
| Algorithm R | Waterman | One roll per item | About n |
| Algorithm Z | Vitter 1985 | Draw the skip length directly | About k times log of n over k |
| Algorithm L | Li 1994 | Simple skip formula | Same as Algorithm Z |

You will use the skip method when reading from a file or a source where jumping is cheap. In a stream each item passes through anyway so plain Algorithm R is often good enough.

### 5.1 How Often the Reservoir Changes

Inserts become rare as the stream grows. The expected number of replacements after the first fill is about k times the natural log of n over k. With k of 1,000 and n of 12 lakh that is about 7,100. So only about 8,100 of 12 lakh chats ever enter the reservoir. This matters when each insert must copy a large item.

---

## 6. Weighted Sampling

Sometimes items should not be equal. A chat with a complaint may deserve four times the chance of a simple balance query.

**Weighted reservoir sampling** handles such cases. Efraimidis and Spirakis described a neat version called A-Res in 2006.

1. For each item draw a random number u between 0 and 1.
2. Compute a key equal to u raised to the power 1 divided by the weight.
3. Keep the k items with the largest keys using a min heap.

A larger weight pushes the key closer to 1 so that item tends to stay. Each item costs about log of k steps because of the heap. The final sample then reflects the weights.

---

## 7. Sampling Across Servers

Real streams are spread over many servers. Each server can keep its own reservoir and a final step combines them.

![Three servers each keep 1,000 samples from 8 lakh and 2 lakh and 2 lakh chats and a merge step weighted by count produces a final sample of 1,000 chats](../images/reservoir-sampling/merge.png)

*Server samples merge with weights based on what each one saw*

### 7.1 Weighted Merge

A plain union of equal samples is wrong because the busy server saw far more chats. In the figure server 1 saw two thirds of all traffic so about two thirds of the final sample must come from it. To merge pick each final item from a server with a chance equal to its share of the unsampled items left. Each server must report its count along with its sample.

### 7.2 Bottom-k Sampling

A simpler option gives each item a random key from a hash of its id. Each server keeps the k items with the smallest keys. To merge take the k smallest keys across all servers. The hash makes the choice repeatable so that a replayed item gets the same key and retries cause no bias. Sketches such as KMV and Theta use this same idea to estimate distinct counts.

---

## 8. Limits and Variations

A uniform sample treats every item equally and that is not always what you want.

### 8.1 Rare Groups

If one bank has 0.1 percent of chats then 1,000 samples hold about 1 of them. **Stratified sampling** keeps a separate reservoir for each group. With 20 banks you could keep 50 slots each. Remember the sampled share differs by group when you add up totals.

### 8.2 Recent Data

A plain reservoir treats yesterday and last year alike. That is wrong for a long running metric. Three options help.

| Variant | How It Works | Used By |
|---|---|---|
| New reservoir each window | Reset every hour or day | Daily audits |
| Sliding time window | Keep only items in the last N minutes | Dashboards |
| Exponential decay | Weight recent items more | Dropwizard Metrics |

The **Windowing and Aggregation** topic explains how windows work.

### 8.3 How Good Is the Estimate?

A sample gives an estimate with a margin of error. For a share near half the 95 percent margin is about 1 divided by the square root of k. A sample of 1,000 gives about 3 percent. A sample of 10,000 gives about 1 percent. The total stream size hardly matters. Tripling accuracy needs nine times the samples.

### 8.4 Good Randomness

Use a sound random generator and give each server a different seed. Identical seeds on all servers make them pick the same positions. A fixed seed is useful in tests because results repeat.

---

## 9. A Worked Example

Here is the Vellore system in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** between 20,000 and 12 lakh chats a day at about 8 KB each.
> - **Store everything:** 12 lakh times 8 KB is 9.6 GB in memory.
> - **Reservoir:** 1,000 chats at 8 KB is 8 MB and it never grows.
> - **Inserts:** about 8,100 writes across the whole day.
> - **Random calls:** 12 lakh rolls at about 20 ns each take about 24 ms in total.
> - **Quiet day:** at chat 1,000 the reservoir is full and the audit still gets exactly 1,000.
> - **Accuracy:** at a true rate of 5 percent the margin of error is about 1.4 points.
> - **Coverage:** night shift holds 22 percent of chats so about 220 samples come from it.
> - **Banks:** 20 banks with 50 slots each keep every bank visible at no extra memory.

| Measure | First 1,000 | Every 100th | Store and Shuffle | Reservoir |
|---|---|---|---|---|
| Fair | No | No | Yes | Yes |
| Sample size | 1,000 | 200 to 12,000 | 1,000 | 1,000 |
| Peak memory | 8 MB | 96 MB | 9.6 GB | 8 MB |
| Live sample in the day | Yes | Yes | No | Yes |

---

## 10. Real World Examples

This small algorithm sits inside many large systems.

| System | Use |
|---|---|
| PostgreSQL | ANALYZE samples rows with Vitter's method to gather statistics |
| Apache Spark | RangePartitioner samples keys to choose partition boundaries |
| Dropwizard Metrics | Histograms use reservoirs to estimate percentiles |
| Data profiling tools | Sample columns to infer types and spot bad values |
| Reinforcement learning | Replay buffers keep a fair sample of past experience |

---

## 11. Common Mistakes

The algorithm is short but easy to get subtly wrong.

- **Rolling between 1 and k:** every new item enters and old ones vanish.
- **Off by one on i:** a small bias appears that tests rarely notice.
- **Taking every Nth item:** it can match a hidden pattern in the data.
- **Using a plain union of server samples:** quiet servers get too much weight.
- **Same seed on all servers:** samples become correlated.
- **Expecting rare groups to appear:** use one reservoir per group.
- **Never resetting a long stream:** the sample reflects all history.
- **Computing totals without scaling:** stratified samples need weights.

---

## 12. Questions Interviewers Ask

This is a favourite because it mixes probability and system thinking.

- **How do you pick k random items from a stream of unknown length?** Reservoir sampling with k slots and a counter.
- **What is the chance that item i enters?** k over i.
- **Why is it fair?** Lower entry chance is exactly balanced by fewer rounds of survival.
- **How much memory does it use?** Only k items and one counter.
- **How do you sample across servers?** Merge with weights based on counts or keep the smallest hash keys.
- **How do you give some items more chance?** Weighted sampling with a key and a min heap.
- **What if a rare group must appear?** Keep a separate reservoir for each group.
- **Why not take every 100th item?** Size varies and it can match patterns in the data.

> **Golden Rule**
> 
> Keep k slots and give item i a chance of k over i. Everyone ends up equal without anyone ever knowing how long the stream will run.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | k random items from an unknown stream |
| Memory | k slots and a counter |
| Entry chance | k over i |
| Final chance | k over n for every item |
| Algorithm R | One roll per item |
| Algorithm L | Jump over skipped items |
| Weighted | Key is u to the power 1 over w |
| Across servers | Weighted merge or bottom-k |
| Rare groups | One reservoir per group |
| Recent data | Reset or decay |
| Margin of error | About 1 over the square root of k |
| Used by | PostgreSQL and Spark and metrics libraries |
