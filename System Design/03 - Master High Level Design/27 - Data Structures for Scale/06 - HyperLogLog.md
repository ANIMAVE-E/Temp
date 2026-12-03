# HyperLogLog

*Master High Level Design › Data Structures for Scale*

Source: https://algorithmxlr8.io/hld/hyperloglog

Say you run a website and someone asks a simple sounding question: how many unique visitors did we get today. Not page views, not requests, actual distinct people. If your site gets a few hundred visits a day, this is trivial. If it gets a hundred million, this question gets surprisingly expensive to answer well.

![A hash set that stores every item grows without bound, while a HyperLogLog structure stays a fixed tiny size](../images/hyperloglog/1785306498536-527935121.png)

**HyperLogLog** is a probabilistic data structure built for exactly this problem: counting the number of distinct elements in a massive stream, using a tiny, fixed amount of memory, and accepting a small, well understood amount of error in exchange.

---

## 1. The Problem: Counting Distinct Items at Scale

The naive way to count unique visitors is to keep a set of every visitor ID you have ever seen. When a new request comes in, check if the ID is already in the set. If not, add it and bump your count by one. This works, and it gives you a perfectly exact answer.

The problem shows up at scale. If you have a hundred million unique visitors in a day, that set needs to hold a hundred million IDs. Do this across many different counters, unique visitors per page, per country, per hour, and the memory bill multiplies fast.

> **The real cost**
> 
> It is not just the visitor IDs themselves. A hash set also carries per entry overhead in most languages, pointers, bucket metadata, load factor padding. That overhead often outweighs the actual data being stored.

---

## 2. Why an Exact Count Needs a Hash Set That Grows Forever

There is no way around it: if you want a perfectly exact distinct count, you must remember every distinct item you have already counted. Otherwise you cannot tell a repeat visitor from a new one, and you would double count or miss people entirely.

That requirement alone forces memory usage to grow linearly with the number of unique items. A set holding a billion unique IDs, at even a modest 20 bytes each once you include hashing and bookkeeping overhead, needs tens of gigabytes. Do that for many separate counters running at once, and you are looking at a serious chunk of your infrastructure budget spent purely on remembering who you already counted.

| Approach | Memory at 1 billion unique items |
|---|---|
| Exact hash set | Tens of gigabytes |
| HyperLogLog | About 12 kilobytes |

Most businesses do not actually need the exact number down to the last visitor. Knowing you had approximately 4.2 million unique visitors, off by a percent or two, is just as useful for almost every decision you would make with that number. That gap between what is needed and what an exact count costs is exactly where HyperLogLog lives.

---

## 3. The Core Trick: Leading Zeros as a Signal

Here is the clever idea underneath HyperLogLog. Take an element, run it through a good hash function, and look at the resulting bits as a long string of zeros and ones. Now count how many leading zero bits appear at the start of that hash, before the first 1 bit shows up.

![An element is hashed and the resulting binary value is examined for its leading zero bits](../images/hyperloglog/1785396524936-901071239.png)

A single fair coin flip has a 50 percent chance of landing on a bit that is 0. A good hash function behaves the same way, each bit of its output is effectively an independent coin flip. So the chance a hash starts with exactly one leading zero is one in two. The chance it starts with two leading zeros is one in four. Ten leading zeros in a row is one in a thousand and twenty four.

---

### 3.1 Why a Long Run of Zeros Is a Signal, Not Noise

This is the part that makes the whole structure work. Seeing a long run of leading zeros in a single hash is rare. But the more distinct elements you hash, the more chances you get for one of them to produce that rare, long run purely by chance.

![A longer run of leading zeros only tends to appear once you have hashed many distinct items](../images/hyperloglog/1785306502237-592386788.png)

If you have only hashed a handful of items, seeing a run of ten leading zeros would be a shock. If you have hashed a million items, seeing a run of that length becomes almost expected. So the length of the longest run of leading zeros you have observed, across every item you have hashed, becomes a rough dial for how many distinct items you have actually seen.

> The longest run of leading zeros you have observed roughly doubles every time the number of distinct items you have seen doubles. That relationship is the entire foundation HyperLogLog is built on.

> **Just one hash is a bad estimator**
> 
> A single longest run gives an extremely noisy estimate on its own. One lucky or unlucky hash swings the answer wildly. This is exactly the problem the bucketing trick in the next section solves.

---

## 4. Improving Accuracy: Splitting Into Many Buckets

Instead of tracking one single longest run across the entire stream, HyperLogLog splits the work across many independent buckets, often called registers. It uses a small slice of each hash, say the first few bits, to decide which bucket an element belongs to. The rest of the hash bits are used to compute the leading zero run for that element.

![The first few bits of an element hash pick which bucket it is routed to](../images/hyperloglog/1785306504046-710000127.png)

Every bucket keeps only one number: the longest run of leading zeros seen among all the elements routed into it so far. When a new element lands in a bucket, HyperLogLog compares its run length to whatever is already stored there and keeps whichever is larger.

---

### 4.1 Averaging Across Buckets

![Each bucket keeps only the largest leading zero run it has seen, updating whenever a bigger run arrives](../images/hyperloglog/1785306505574-521900017.png)

Once every bucket has its own longest run recorded, HyperLogLog combines all of those per bucket estimates into a single final answer. Rather than a plain average, it uses a harmonic mean, which is far less sensitive to a single bucket that got an unusually lucky, oversized run.

![The per bucket maximum values are combined with a harmonic mean into one cardinality estimate](../images/hyperloglog/1785306507244-259169036.png)

This is the same idea statisticians call stochastic averaging. Instead of trusting one noisy measurement, you take many smaller, independent measurements and average them down into something far more stable than any single one of them alone.

---

### 4.2 The Standard Error and Bucket Count Trade-off

![Fewer buckets give a faster but noisier estimate, more buckets give a slower but tighter one](../images/hyperloglog/1785306508790-645934389.png)

More buckets means more independent samples feeding the average, which means a tighter, more reliable estimate. Fewer buckets means less memory used, but a noisier answer. The standard error of a HyperLogLog estimate works out to roughly `1.04 divided by the square root of the number of buckets`.

| Bucket count | Approximate standard error |
|---|---|
| 1,024 buckets | Around 3 percent |
| 2,048 buckets | Around 2 percent |
| 16,384 buckets | Under 1 percent |

Real implementations, including the one inside Redis, typically settle around a few thousand to sixteen thousand buckets, landing standard error somewhere between roughly 2 percent and under 1 percent, while still keeping the entire structure well under a few kilobytes.

---

## 5. The Memory Win at Real Scale

![Counting a billion unique items needs tens of gigabytes with a hash set, versus about 12 kilobytes with HyperLogLog](../images/hyperloglog/1785306510719-464853473.png)

This is the headline result that makes HyperLogLog worth knowing. Whether you are counting a thousand unique items or a hundred billion, the structure stays the same fixed size, because it never stores the items themselves, only the per bucket longest run values.

A HyperLogLog sized with 16,384 buckets, each needing only a handful of bits to store a run length, fits comfortably in around 12 kilobytes. That single structure can estimate cardinalities into the hundreds of billions, at under 1 percent standard error, while a hash set attempting the same exact count would need gigabytes upon gigabytes.

> **Fixed size regardless of content**
> 
> A HyperLogLog counting 10 unique items and one counting 10 billion unique items take up exactly the same amount of memory. Only the accuracy characteristics matter, not the actual cardinality being counted.

---

## 6. Real-World Usage: Redis and Analytics Systems

Redis ships HyperLogLog as a built-in data type, exposed through three commands: `PFADD` to add elements, `PFCOUNT` to read the estimated cardinality, and `PFMERGE` to combine multiple HyperLogLog structures into one without losing accuracy.

**bash**

```bash
PFADD visitors:2026-07-08 user123 user456 user789
PFCOUNT visitors:2026-07-08
# returns an estimated count of distinct users added so far
```

Beyond Redis, this same idea shows up throughout analytics infrastructure. Systems counting unique users per campaign, unique search queries per day, or unique devices hitting an API all reach for an approximate counter like HyperLogLog rather than paying the cost of an exact count they do not actually need.

---

### 6.1 Merging Counts Across Servers with PFMERGE

![Multiple servers each keep their own HyperLogLog structure, merged together with PFMERGE into one combined estimate](../images/hyperloglog/1785306513207-237523190.png)

This is where HyperLogLog becomes especially useful in a distributed system. If unique visitors are being tracked separately on several web servers, each server can keep its own local HyperLogLog structure. Periodically, or on demand, those structures get merged with `PFMERGE`, and the result is exactly as accurate as if a single machine had watched the entire combined stream.

**bash**

```bash
PFADD visitors:2026-07-08:serverA userA1 userA2 userA3
PFADD visitors:2026-07-08:serverB userB1 userA1 userB2
PFMERGE visitors:2026-07-08:total visitors:2026-07-08:serverA visitors:2026-07-08:serverB
PFCOUNT visitors:2026-07-08:total
```

> **Merging is exact, not lossy**
> 
> Merging two HyperLogLog structures is done by taking the maximum value in each corresponding bucket. This does not add extra error on top of what each structure already carries, the merged result has the same accuracy characteristics as a single structure built from the combined stream directly.

---

## 7. Worked Example: Daily Unique Visitors Across Servers

![Two web servers each add their local visitor IDs into the same shared HyperLogLog key, and one PFCOUNT reads the combined estimate](../images/hyperloglog/1785306515004-635848392.png)

Say your site runs behind two web servers, and you want a single accurate count of unique visitors for the day, without routing every request through one central server just to maintain an exact set.

1. Server A sees a request from user123 and runs `PFADD visitors:day serverA_user123`.
2. Server B sees a request from the same underlying user, hashed differently or not, but referring to the same visitor ID, and runs `PFADD visitors:day user123` against the same shared key.
3. Both servers write into the same Redis key directly, so no merge step is even needed if they share one key.
4. At the end of the day, a single `PFCOUNT visitors:day` call returns the estimated unique visitor count across both servers.

If instead each server kept its own separate HyperLogLog key throughout the day, perhaps to avoid a shared Redis key becoming a bottleneck under heavy write load, the two structures get combined at the end of the day with a single `PFMERGE` call, giving the same combined answer without either server needing to know about the other in real time.

> 🧪 **Sanity check the numbers**
> 
> Two servers each report roughly 2.1 million unique visitors for the day, with meaningful overlap between them since many users hit both servers over time. After PFMERGE, PFCOUNT reports approximately 3.4 million combined unique visitors, accurate to within about 1 percent, computed from a structure that never grew past a few kilobytes on either server.

---

## 8. Implementation: A Simplified Estimator

Production HyperLogLog implementations include several corrections beyond the simple version described so far, small range corrections when few buckets have been touched, and large range corrections as buckets approach saturation. Stripped down to the core idea though, a simplified estimator looks like this.

**python**

```python
import math

NUM_BUCKETS = 16          # m = 2^b, toy example uses a small power of two
ALPHA = 0.673              # correction constant for m = 16

def bucket_and_rank(item):
    h = hash(item) & 0xFFFFFFFF
    bucket = h & (NUM_BUCKETS - 1)      # last few bits choose the bucket
    remaining = h >> 4
    rank = 1
    while remaining & 1 == 0 and rank <= 32:
        rank += 1
        remaining >>= 1
    return bucket, rank

def add(buckets, item):
    b, r = bucket_and_rank(item)
    buckets[b] = max(buckets[b], r)

def estimate(buckets):
    m = len(buckets)
    harmonic_sum = sum(2 ** -b for b in buckets)
    raw_estimate = ALPHA * (m ** 2) / harmonic_sum
    return raw_estimate
```

Each bucket stores a small integer, the longest run length seen so far. Adding an item routes it to a bucket using a few bits of its hash, computes the run length from the remaining bits, and updates the bucket if the new run is longer. Estimating simply combines every bucket into one number using the harmonic mean formula shown above.

> **Where the real algorithm adds more**
> 
> Real HyperLogLog implementations apply a small range correction when very few buckets are non zero, since the harmonic mean alone underestimates badly in that regime, and a large range correction for extremely large cardinalities approaching the limits of the hash space. Redis and most production libraries handle this internally, you rarely need to implement it yourself.

---

## 9. Common Mistakes

- Assuming PFCOUNT returns an exact number. It is always an estimate, treat the reported value as approximate, not authoritative.
- Using too few buckets for a workload where accuracy actually matters, then being surprised the error is larger than expected.
- Forgetting that merging HyperLogLog structures with different bucket counts is not meaningful, they need matching configuration to merge correctly.
- Reaching for HyperLogLog when you actually need to list or enumerate the unique items themselves, it can only tell you how many, never which ones.

> **It only answers how many, never which**
> 
> HyperLogLog throws away the actual items entirely, that is exactly where its memory savings come from. If your feature needs to know which specific users were unique visitors, not just the count, a HyperLogLog cannot help you, you need a different structure entirely.

---

## 10. HLD Interview: How to Talk About This

A strong answer opens with the actual trade being made: giving up perfect accuracy for a massive, fixed reduction in memory. Naming the leading zero bit trick and explaining why a long run is a rare, meaningful signal shows you understand the mechanism, not just the headline result.

Being able to explain why one hash alone is a bad estimator, and why splitting into buckets and averaging fixes that, demonstrates you understand the actual engineering insight, not just that HyperLogLog exists and is memory efficient.

![Exact counting gives perfect accuracy at huge memory cost, HyperLogLog trades a small error for a tiny fixed footprint](../images/hyperloglog/1785306517057-791316072.png)

> The right question is never "can I count this exactly", it is "do I need to". Most dashboards, most analytics, most product decisions are fine with an answer that is off by one or two percent.

A natural follow-up question is when you would not reach for HyperLogLog. If you need the exact count for something like a billing calculation, or you need to know the actual identities of the unique items, not just their number, HyperLogLog is the wrong tool, and being able to say that clearly is part of a strong answer.

---

## Key Takeaways

- HyperLogLog estimates the number of distinct elements in a massive stream using a tiny, fixed amount of memory.
- The core trick: a long run of leading zero bits in a hash is a rare event, and its rarity is a signal for how many distinct items have been seen.
- Splitting work across many buckets and averaging with a harmonic mean turns one noisy signal into a stable, accurate estimate.
- Standard error depends on bucket count, more buckets means a tighter estimate at the cost of a little more memory.
- A structure sized for well under 1 percent error can count into the hundreds of billions while staying around 12 kilobytes.
- Redis exposes this directly through PFADD, PFCOUNT, and PFMERGE, including merging counts collected independently across many servers.

The bigger idea worth carrying forward: whenever an exact answer would be prohibitively expensive to maintain at scale, ask whether an approximate one, with a known, bounded error, would actually be good enough. HyperLogLog is one of the cleanest examples of that trade paying off.
