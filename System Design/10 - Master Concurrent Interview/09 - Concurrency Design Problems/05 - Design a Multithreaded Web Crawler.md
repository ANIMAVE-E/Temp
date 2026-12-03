# Design a Multithreaded Web Crawler

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-multithreaded-web-crawler

*A web crawler set loose across the internet faces a genuinely unbounded frontier of pages to visit discovered dynamically as it goes with no way to know in advance how many links a single page might reveal. Making this crawl fast requires many threads working the frontier simultaneously. Making it correct requires guaranteeing no single page ever gets fetched and processed twice even when dozens of workers discover the exact same link from different pages at nearly the same instant.*

---

## 1. The Core Architecture

A shared frontier queue holds every URL still waiting to be visited. Multiple worker threads pull from that queue concurrently each fetching and parsing one page at a time and adding any newly discovered links back onto the frontier for some other worker to eventually pick up.

![A shared frontier queue of URLs still to visit feeding multiple worker threads that pull concurrently with each worker fetching and parsing one page and adding its discovered links back onto that same shared frontier](../images/design-a-multithreaded-web-crawler/1788727660571-238775056.png)

> 💡 **Definition**
> 
> This design problem asks for a crawler that uses multiple threads to fetch and process pages concurrently while avoiding duplicate visits. The core challenge is atomically checking and marking a URL as visited so no two workers ever process the same page twice.

---

## 2. The Duplicate Visit Race Condition

The exact same page discovered by two different source pages at nearly the same moment can be picked up by two separate workers if each one checks a shared visited set sees the URL missing and only then marks it visited as two separate non atomic steps.

![The exact same link discovered by two different pages at once causing two separate workers to both check the shared visited set and see it missing before both proceeding to fetch and process that exact same page](../images/design-a-multithreaded-web-crawler/1788727661484-122032505.png)

**java**

```java
// broken, check and mark are two separate non atomic steps
if (!visited.contains(url)) {
    visited.add(url); // another worker could slip in right here
    fetch(url);
}
```

*A broken check then mark sequence leaving a gap where two workers can both pass the check before either one actually marks the URL visited*

---

## 3. The Atomic Fix Using putIfAbsent

A concurrent set's atomic putIfAbsent operation follows the exact same compare and swap style guarantee covered earlier in this course. It combines the check and the mark into one indivisible step so exactly one worker ever wins the race for any given URL.

![An atomic putIfAbsent operation on a concurrent set adding a URL only if it was genuinely not already present. This guarantees exactly one worker wins the race for any given URL regardless of how many workers discover it simultaneously](../images/design-a-multithreaded-web-crawler/1788727662101-792206873.png)

**java**

```java
ConcurrentHashMap.KeySetView<String, Boolean> visited = ConcurrentHashMap.newKeySet();

void processIfNew(String url) {
    if (visited.add(url)) { // atomic, only one caller ever gets true for a given url
        fetch(url);
    }
}
```

*ConcurrentHashMap's set view providing an atomic add operation that returns true only for the single worker that genuinely added the URL first. This correctly prevents any duplicate processing*

---

## 4. The Worker Pool Structure

The crawler applies the thread pool pattern covered earlier in this course directly with a bounded pool of worker threads pulling from the shared frontier queue rather than spawning an unbounded number of threads for an unbounded number of discovered URLs.

---

## 5. Politeness Rate Limiting Per Host

A crawler that fires many concurrent requests at the same host risks overwhelming that server or getting blocked entirely. Applying the rate limiter design covered two topics ago on a per host basis similar to the per client bucketing shown there spaces out requests to any single host regardless of how many discovered links point to it.

![Many discovered links all pointing to the exact same host being throttled through a per host rate limiter that spaces out requests to that host. This lets the crawler avoid overwhelming any single server even under heavy discovery](../images/design-a-multithreaded-web-crawler/1788727662698-987500806.png)

> **Interview Tip**
> 
> Proactively raising per host politeness rate limiting without being asked demonstrates awareness of a real world crawler concern that goes beyond the narrow duplicate detection race condition.

---

## 6. Handling Frontier Exhaustion And Termination

A worker finding the frontier queue temporarily empty cannot simply assume the crawl is finished since other workers might still be actively fetching pages that will add new links shortly. Termination requires tracking how many workers are currently actively processing a page alongside the queue's own empty state.

**java**

```java
AtomicInteger activeWorkers = new AtomicInteger(0);
// a worker only concludes the crawl is truly done when the frontier is empty
// AND activeWorkers has dropped to zero, meaning nobody can add more work
```

*Tracking the count of actively working threads alongside the frontier queue's emptiness since an empty queue alone does not prove the crawl has genuinely finished while other workers are still fetching*

---

## 7. Common Mistakes Engineers Make On This Problem

- Using a plain contains check followed by a separate add call instead of one atomic putIfAbsent style operation
- Ignoring per host rate limiting entirely and risking overwhelming or getting blocked by a single server
- Assuming an empty frontier queue always means the crawl is finished without also checking active worker count
- Spawning an unbounded number of threads per discovered link instead of using a bounded worker pool

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can apply atomic set operations to prevent duplicate work combine that with a bounded worker pool and reason correctly about a subtle termination condition rather than assuming an empty queue is sufficient.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the shared frontier queue and bounded worker pool as the core architecture
2. Explain why a plain check then add sequence races and how an atomic operation fixes it
3. Mention per host rate limiting as a realistic politeness requirement
4. Walk through why termination needs both an empty queue and a zero active worker count

---

## 10. Common Misconceptions

- A plain HashSet guarded loosely is not sufficient since concurrent access to it is not safe without additional locking
- An empty frontier queue alone does not prove the crawl is finished while other workers are still actively fetching
- This design does not require an unbounded thread pool since a fixed bounded pool handles an effectively unbounded frontier just fine
- Per host rate limiting is not merely a courtesy since many real servers will actively block a crawler that ignores it

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a plain contains check followed by a separate add call allow duplicate page processing
2. How does an atomic putIfAbsent style operation prevent that exact race
3. Why can an empty frontier queue not be trusted alone as proof the crawl has finished
4. Why does a real crawler need per host rate limiting rather than firing requests as fast as possible

> 💡 **Self Check**
> 
> If you can explain exactly why active worker count matters alongside queue emptiness for termination you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. Preventing duplicate page visits requires an atomic check and mark operation rather than two separate steps
2. A bounded worker pool pulling from a shared frontier queue keeps the crawl efficient without unbounded thread growth
3. Per host rate limiting protects both the crawler and the servers it visits from being overwhelmed
4. The next topic covers a multithreaded pub sub system which applies similar coordination ideas to message delivery
