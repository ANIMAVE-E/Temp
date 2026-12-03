# Design Web Crawler

*High Level Design Interview Practice › Search & Aggregation Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Google, Bing, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-web-crawler

## 1. Problem Statement

Design a web crawler, the system that starts from a handful of seed URLs and follows links outward across the web, discovering and fetching pages at massive scale for something like a search engine's index to be built from. The two problems that make this genuinely hard are not fetching pages themselves, which is simple in isolation, but knowing whether a URL has already been crawled before out of a set that can grow into the tens of billions, and behaving politely toward every individual website along the way, since a crawler that hits one site's server too fast will either get itself blocked or, worse, actually degrade that site for its real visitors.The technique that makes tracking billions of seen URLs affordable is a Bloom filter, a compact structure that can say "definitely never seen" with total certainty or "probably already seen" with a small, tunable chance of being wrong, using a small, fixed amount of memory per URL regardless of how many URLs have been added.

---

## 2. Functional Requirements

Starting from a set of seed URLs, the crawler should discover and fetch linked pages recursively. It should respect each site's robots.txt rules, honoring which paths are disallowed for crawling. It should rate-limit itself per domain, never hammering any single site faster than a configured, polite rate. It should avoid re-fetching a URL it has already crawled recently, and periodically revisit pages to pick up content changes over time. Fetched content should be stored for a downstream indexing pipeline to consume.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are in genuine tension with each other.

![Scalable seen-URL tracking, politeness, massive parallelism, reasonable freshness, and a fault-tolerant frontier](../images/design-web-crawler/1785229580601-222091319.png)

Seen-URL tracking has to scale to billions of discovered URLs without needing a full, exact record stored for every single one. Politeness matters because a crawler is a guest on every site it visits, and violating that trust gets a crawler blocked outright, which defeats its entire purpose. Massive parallelism is needed to make any real dent in the size of the web at all, but it has to coexist with per-domain politeness, since many workers crawling many domains must never collectively slam any one domain harder than a single well-behaved crawler would. Freshness here means periodic revisits on a reasonable schedule, not real-time updates the moment a page changes. And the frontier, the queue of URLs still waiting to be crawled, needs to survive individual worker crashes without silently losing whatever that worker was in the middle of processing.

---

## 4. Clarifying Questions

- Should the crawler render JavaScript to see dynamically generated content, or is fetching raw HTML sufficient?
- Is this crawling the entire public web, or a bounded, specific set of sites?
- How strictly must robots.txt and crawl-delay directives be honored, versus a configurable internal politeness policy?
- Should re-crawl frequency be uniform, or should frequently-changing pages be revisited more often than static ones?
- Is there a maximum crawl depth or page count per domain to guard against crawler traps?

---

## 5. Assumptions & Constraints

This design assumes a Bloom filter is acceptable for seen-URL tracking, meaning a small, rare chance of a false positive causing a genuinely new URL to be skipped is tolerable at this scale, in exchange for the enormous memory savings worked out in section 6. Politeness is enforced through both robots.txt compliance and an internal per-domain rate limiter, whichever is stricter. JavaScript rendering is out of scope, this design fetches and parses raw HTML only. A maximum crawl depth and per-domain page budget guard against crawler traps, covered further in section 21.

---

## 6. Capacity Estimation

Over its lifetime, a crawl at real scale might discover tens of billions of distinct URLs. A Bloom filter tuned for a low false positive rate needs roughly ten bits per entry, which for ten billion URLs comes out to about twelve gigabytes, a size that comfortably fits in memory on a modest number of machines. Storing every URL string exactly instead, even at a modest fifty bytes per URL average length, would need several times that much space just for the raw strings, before any indexing structure on top. Across the whole fetcher fleet, a real crawl might sustain thousands of page fetches per second, spread thin across an enormous number of individual domains so that no single site ever sees more than its fair, polite share of that traffic.

![Tens of billions of URLs discovered over the crawl's lifetime, roughly ten bits per URL in a tuned Bloom filter, several times more space needed to store full URL strings exactly instead, and thousands of fetches per second across the whole fleet](../images/design-web-crawler/1785229582166-439345974.png)

---

## 7. High-Level Architecture

Seed URLs enter a frontier that is partitioned by domain, and a pool of fetcher workers continuously dequeues URLs from it. Before fetching, a worker checks that domain's cached robots.txt rules and consults a per-domain rate limiter, only proceeding once both agree the fetch is currently allowed. A fetched page's content goes to durable storage for downstream indexing, and its outbound links are extracted and checked against a Bloom filter, with probably-new URLs enqueued back into the frontier to continue the crawl outward.

![Seed URLs enter a domain-partitioned frontier; fetcher workers check robots.txt and a rate limiter before fetching, store content, and extract and Bloom-filter-check outbound links before re-enqueueing probably-new ones](../images/design-web-crawler/1785229583799-455729036.png)

### 7.1 The Bloom Filter

A newly discovered URL is run through several independent hash functions, each pointing at one bit in a large, shared bit array. If any of those bits is not yet set, the URL is definitely new, since a previously-seen URL would have set every one of those same bits already. If every bit happens to already be set, the URL is treated as probably already seen, which is either genuinely true or, occasionally, a coincidental overlap with other URLs' bits, a false positive. Crucially, this can never produce a false negative, a URL that was truly already seen will always have every one of its bits set.

![A URL hashes to several bits in a shared array; any unset bit proves the URL is definitely new, while all bits being set means it is probably already seen, with a small, bounded chance of a false positive](../images/design-web-crawler/1785229585348-941072339.png)

### 7.2 Per-Domain Politeness

Before any fetch, the rate limiter checks how long it has been since that specific domain was last fetched, allowing the request only once a configured minimum delay has passed.

![A fetch is allowed once enough time has passed since the last fetch to that same domain, and otherwise made to wait, regardless of how many other domains are being fetched concurrently](../images/design-web-crawler/1785229586928-950398858.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| URL Frontier | Holds every URL still waiting to be crawled, partitioned by domain | Someone has to track the enormous, ever-growing set of work remaining | Partitioned so a single domain's backlog never overwhelms one partition |
| Fetcher Worker | Dequeues a URL, checks politeness, fetches the page, extracts links | This is where the actual crawling work happens | Scales horizontally, more workers drain the frontier faster |
| Robots.txt Cache | Holds each domain's parsed crawling rules | Re-fetching robots.txt before every single page would be wasteful and rude | Scales with distinct domain count, refreshed periodically |
| Per-Domain Rate Limiter | Enforces a minimum delay between fetches to the same domain | This is the core mechanism behind politeness | Tracked per domain, independent of total worker count |
| Bloom Filter | Tracks which URLs have probably already been seen | Exact tracking at this scale would need far more memory than is practical | Grows slowly and predictably with total distinct URLs discovered |
| Content Store | Holds fetched page content for downstream indexing | Crawling and indexing are separate concerns handled by separate systems | Partitioned by domain or URL hash |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /crawl/seed | POST | Submit new seed URLs to add to the frontier |
| /crawl/status/:domain | GET | Check how many pages have been crawled for a given domain and when it was last fetched |

Most of this system's complexity is internal, between the frontier, fetchers, and the Bloom filter, rather than exposed through a rich external API, since a crawler is largely a closed, continuously-running pipeline rather than a request-response service.

---

## 10. Database Design

![Domain, tracking cached robots.txt rules and last fetch time, and CrawledPage, tracking each page's last crawl time and a content hash for change detection](../images/design-web-crawler/1785396014905-25871651.png)

CrawledPage's contentHash lets a later re-crawl cheaply detect whether a page actually changed since last visited, without needing to compare the full content byte for byte.

---

## 11. Data Modeling Decisions

The Bloom filter itself is not a database table at all, it is an in-memory (or memory-mapped) bit array, chosen specifically because a real database row per URL, even a minimal one, would cost far more space than this problem can afford at billions of entries. The durable Domain and CrawledPage tables exist for the comparatively small amount of state that genuinely needs to be exact, robots.txt rules and per-page metadata, while the sheer volume of "have I seen this URL" checks is handled entirely by the approximate structure.

---

## 12. High-Level Data Flow

### 12.1 Fetch Flow

![A fetcher checks politeness, fetches the page, extracts links, checks each against the Bloom filter, and enqueues the probably-new ones](../images/design-web-crawler/1785229590100-599893237.png)

### 12.2 Politeness Blocked Flow

![A fetch attempted too soon after the last one to the same domain is blocked and retried later, rather than proceeding immediately](../images/design-web-crawler/1785229591636-103449209.png)

---

## 13. Detailed Workflows

The happy path is exactly the fetch flow above, politeness allows the fetch, the page is retrieved, and its links feed back into the frontier. The workflow worth walking through separately is what happens when a fetcher discovers a URL the Bloom filter reports as probably already seen but which was, in fact, never actually crawled, a false positive. That URL is simply never re-added to the frontier, and the crawl proceeds as if it genuinely had already been visited. This is exactly the trade this design accepts: an occasional, rare page never gets crawled at all, in exchange for the massive memory savings that make tracking billions of URLs affordable in the first place.

---

## 14. Caching Strategy

![A domain's robots.txt is fetched once and cached, reused for every subsequent page on that domain rather than re-fetched each time](../images/design-web-crawler/1785229593096-770130429.png)

This caching matters for the same reason per-domain rate limiting does, fetching robots.txt before every single page on a domain would itself be an impolite, wasteful multiplication of requests to that site.

---

## 15. Message Queues & Async Processing

![The frontier behaves like an acknowledgment-based queue, redelivering a URL to another worker if the one holding it crashes before confirming it was fully processed](../images/design-web-crawler/1785229594586-995511786.png)

Treating the frontier as a proper acknowledged queue, rather than a plain in-memory list, is what makes a fetcher worker crash a recoverable event instead of quietly losing whatever URL it was working on.

---

## 16. Load Balancing Strategy

![A URL is routed to a fetcher worker by hashing its domain, so every URL for one domain consistently lands on the same worker, keeping that worker solely responsible for enforcing that domain's politeness](../images/design-web-crawler/1785229596133-586991629.png)

Partitioning by domain rather than round-robin is what lets politeness be enforced correctly without needing cross-worker coordination, since only one worker is ever touching a given domain's rate limit state at a time.

---

## 17. Scaling Strategy

![A growing frontier backlog triggers adding more fetcher workers to drain it faster](../images/design-web-crawler/1785396014905-143259938.png)

Scaling out fetcher workers increases how many distinct domains can be crawled concurrently, without threatening any single domain's politeness, since the domain-partitioned routing from section 16 keeps each domain's traffic isolated to one worker regardless of total fleet size.

---

## 18. Database Scaling

The Content Store scales the ordinary way large content stores do, partitioned by domain or URL hash, since crawled pages are large, mostly-immutable blobs with no need for complex cross-page querying at write time.

---

## 19. Consistency & Availability

![Whether a URL has been seen before is probabilistic, tolerating a rare false positive; how fresh a page's content is stays eventually consistent, refreshed on a schedule rather than in real time](../images/design-web-crawler/1785229599187-828902592.png)

Neither piece of state in this system demands strong, exact consistency, which is exactly what allows both the Bloom filter's space savings and a comparatively relaxed re-crawl scheduling policy.

---

## 20. Reliability & Fault Tolerance

![If a fetcher crashes mid-fetch without acknowledging its URL, the frontier notices the missing acknowledgment and redelivers that URL to a different worker](../images/design-web-crawler/1785229600703-250325112.png)

This acknowledgment-based redelivery is what keeps a single worker crash from silently dropping whatever URLs it was in the middle of processing, the same durability guarantee an ordinary message queue provides, applied here to crawl work instead of application messages.

---

## 21. Security Considerations

![A page generating an unusually large number of new links against one domain's safety limits stops the crawler from following it deeper; otherwise crawling continues normally](../images/design-web-crawler/1785229602136-298714262.png)

Respecting robots.txt is as much a legal and ethical boundary as a technical one, ignoring it risks real consequences for whoever operates the crawler. Separately, crawler traps, pages engineered or accidentally structured to generate a near-infinite stream of new links, such as an auto-generated calendar with a "next month" link on every page, need an explicit safety valve, a maximum crawl depth or page budget per domain, since nothing about the crawl logic itself would otherwise stop it from spinning forever on one trap.

---

## 22. Monitoring & Observability

Frontier backlog size and growth rate is the clearest signal of whether the fetcher fleet is keeping pace with discovery. The Bloom filter's estimated false positive rate is worth tracking too, since it climbs as more URLs are added and eventually needs a larger filter or a periodic rebuild to stay within an acceptable bound. Per-domain fetch failure rates help catch both broken sites and crawler behavior that a site's own defenses have started blocking.

---

## 23. Bottlenecks & Single Points of Failure

![One unusually large domain dominating a worker's entire time budget, the Bloom filter's false positive rate creeping up as more URLs accumulate, and a crawler trap generating unbounded links from a single page](../images/design-web-crawler/1785229603570-808801146.png)

The first of these is directly mitigated by per-domain politeness itself, a rate-limited domain cannot monopolize a worker's attention no matter how many pages it has, since the worker is forced to wait between fetches regardless of backlog size.

---

## 24. Trade-Offs

| Approach | Memory per URL | False negatives | Where it breaks down |
|---|---|---|---|
| Exact hash set of every seen URL | Full URL string plus hash overhead | Never | Memory cost grows linearly and becomes prohibitive at billions of URLs |
| Bloom filter | A small, fixed number of bits, independent of URL length | Never, by construction | A small, tunable rate of false positives, occasionally skipping a genuinely new URL |
| Periodic full re-crawl with no seen-URL tracking at all | None | Not applicable | Wastes enormous fetch capacity re-crawling pages that never changed |

> A Bloom filter is the right default because its one weakness, a rare false positive, quietly skipping a page that would eventually be found again through some other link anyway, is far less costly than either the memory bill of exact tracking or the wasted fetch capacity of not tracking seen URLs at all.

---

## 25. Cost Optimization

The Bloom filter's memory savings, worked out in section 6, are themselves the single largest cost optimization in this entire design. Beyond that, caching robots.txt per domain and enforcing politeness both reduce wasted, redundant fetch traffic, and partitioning the frontier by domain avoids needing expensive cross-worker coordination just to keep politeness correct.

---

## 26. Edge Cases

- A crawler trap generates effectively unlimited new links from one page, correctly halted by a per-domain depth or page budget rather than crawled indefinitely.
- A robots.txt file disallows crawling entirely, correctly resulting in zero pages fetched from that domain rather than a partial, rule-violating crawl.
- A redirect chain leads a URL through several intermediate hops before reaching its final destination, requiring the crawler to follow it while still respecting an overall maximum redirect count.
- A dynamic page returns meaningfully different content on every fetch, which content-hash-based change detection correctly treats as a genuine change each time rather than assuming a bug.

---

## 27. Production Considerations

Rolling out a change to politeness timing or robots.txt parsing needs careful, gradual deployment, since a bug there risks the crawler either getting itself blocked across many sites at once or, worse, actually degrading real websites' service to their genuine visitors. Bloom filter resizing, needed as the false positive rate creeps upward over the crawl's lifetime, should be planned as a deliberate, monitored migration rather than an emergency response to an already-degraded rate.

---

## 28. Future Improvements

JavaScript rendering support would let the crawler see dynamically generated content that a raw HTML fetch misses entirely, at real additional compute cost per page. Smarter, change-frequency-aware re-crawl scheduling, revisiting fast-changing pages more often than static ones, would make better use of limited fetch capacity than a uniform revisit schedule.

---

## 29. Follow-Up Questions

- How would you decide when and how to resize a Bloom filter whose false positive rate has grown too high?
- How would you detect a crawler trap automatically, rather than relying only on a fixed depth or page budget?
- How would you prioritize which pages to re-crawl first if fetch capacity were suddenly cut in half?

---

## 30. Final Architecture Diagram

![The complete system: seed URLs feed a domain-partitioned frontier, fetcher workers enforce robots.txt and rate limits before fetching and storing content, and extracted links pass through a Bloom filter before re-entering the frontier, all watched by monitoring](../images/design-web-crawler/1785229605232-987974942.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the Bloom filter and the per-domain politeness rate limiter, exactly as you would actually copy, compile and run it, demonstrating no false negatives on previously added URLs and a domain being correctly blocked and then correctly allowed again as time passes.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        BloomFilter seenUrls = new BloomFilter(10000, 5); // small demo filter, still plenty of bits for a handful of URLs

        seenUrls.add("https://example.com/page1");
        seenUrls.add("https://example.com/page2");
        seenUrls.add("https://test.com/home");

        System.out.println("Seen page1 correctly detected: " + seenUrls.mightContain("https://example.com/page1"));
        System.out.println("Seen page2 correctly detected: " + seenUrls.mightContain("https://example.com/page2"));
        System.out.println("Seen test.com home correctly detected: " + seenUrls.mightContain("https://test.com/home"));
        System.out.println("Never-added URL correctly reported as new: " + !seenUrls.mightContain("https://never-added.com/page"));

        PolitenessManager politeness = new PolitenessManager(1000); // require at least 1000 ms between fetches to the same domain

        System.out.println("First fetch to example.com at time 0 allowed: " + politeness.canFetchNow("example.com", 0));
        politeness.recordFetch("example.com", 0);

        System.out.println("Second fetch to example.com at time 500 (too soon) allowed: " + politeness.canFetchNow("example.com", 500));
        System.out.println("Meanwhile, a different domain, test.com, at time 500 allowed: " + politeness.canFetchNow("test.com", 500));

        System.out.println("Fetch to example.com at time 1200 (enough time passed) allowed: " + politeness.canFetchNow("example.com", 1200));
    }
}

// A fixed-size, space-efficient structure for probabilistic set membership.
// Guarantees no false negatives; may rarely report a false positive.
class BloomFilter {
    private final BitSet bits;                  // the shared bit array
    private final int size;                        // total number of bits
    private final int[] seeds;                        // one hash seed per hash function

    public BloomFilter(int sizeInBits, int numHashes) {
        this.size = sizeInBits;                              // store the bit array size
        this.bits = new BitSet(sizeInBits);                     // allocate the bit array, all clear
        this.seeds = new int[numHashes];                           // one seed per hash function
        Random random = new Random(42L);                              // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) seeds[i] = random.nextInt(); // one independent seed per hash function
    }

    // Marks a URL as seen by setting one bit per hash function.
    public void add(String url) {
        for (int seed : seeds) {
            bits.set(indexFor(url, seed)); // set this hash function's bit
        }
    }

    // Returns false only if the URL is definitely new; true means probably
    // already seen, with a small, bounded chance of being a false positive.
    public boolean mightContain(String url) {
        for (int seed : seeds) {
            if (!bits.get(indexFor(url, seed))) {
                return false; // this bit was never set, so this URL is definitely new
            }
        }
        return true; // every bit was already set, probably already seen
    }

    private int indexFor(String url, int seed) {
        int hashCode = url.hashCode() ^ seed; // combine the URL's hash with this function's own seed
        return Math.floorMod(hashCode, size);    // map into a valid bit index
    }
}

// Enforces a minimum delay between fetches to the same domain, tracked
// independently per domain.
class PolitenessManager {
    private final Map<String, Long> lastFetchAtByDomain = new HashMap<>(); // domain -> last fetch timestamp
    private final long minDelayMillis;                                       // minimum gap required between fetches

    public PolitenessManager(long minDelayMillis) {
        this.minDelayMillis = minDelayMillis; // store the configured minimum delay
    }

    // Returns true if enough time has passed since this domain was last fetched.
    public boolean canFetchNow(String domain, long currentTimeMillis) {
        Long lastFetchAt = lastFetchAtByDomain.get(domain); // when this domain was last fetched, if ever
        if (lastFetchAt == null) return true;                  // never fetched before, always allowed
        return (currentTimeMillis-lastFetchAt) >= minDelayMillis; // enough time must have passed
    }

    // Records that a fetch to this domain just happened, at the given time.
    public void recordFetch(String domain, long currentTimeMillis) {
        lastFetchAtByDomain.put(domain, currentTimeMillis); // remember this fetch's timestamp
    }
}
```

**cpp**

```cpp
#include <cstdint>
#include <iostream>
#include <map>
#include <string>
#include <vector>

// A 32-bit polynomial string hash (same recurrence used by Java's own
// String.hashCode): deterministic across languages given the same input.
int32_t stringHash(const std::string& s) {
    int32_t h = 0;
    for (unsigned char c : s) h = 31 * h + static_cast<int32_t>(c);
    return h;
}

// A small, fixed linear-congruential generator purely so the demo's hash
// seeds are reproducible byte-for-byte from one run to the next.
class SeededRandom {
public:
    explicit SeededRandom(uint64_t seed) : state_((seed ^ 0x5DEECE66DULL) & ((1ULL << 48) - 1)) {}
    int32_t nextInt() {
        state_ = (state_ * 0x5DEECE66DULL + 0xBULL) & ((1ULL << 48) - 1);
        return static_cast<int32_t>(state_ >> 16);
    }

private:
    uint64_t state_;
};

// A fixed-size, space-efficient structure for probabilistic set membership.
// Guarantees no false negatives; may rarely report a false positive.
class BloomFilter {
public:
    BloomFilter(int sizeInBits, int numHashes) : size_(sizeInBits), bits_((sizeInBits + 63) / 64, 0) {
        SeededRandom rng(42);   // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) seeds_.push_back(rng.nextInt());   // one hash seed per hash function
    }

    // Marks a URL as seen by setting one bit per hash function.
    void add(const std::string& url) {
        for (int seed : seeds_) setBit(indexFor(url, seed));   // set this hash function's bit
    }

    // Returns false only if the URL is definitely new; true means probably
    // already seen, with a small, bounded chance of being a false positive.
    bool mightContain(const std::string& url) {
        for (int seed : seeds_) {
            if (!getBit(indexFor(url, seed))) return false;   // this bit was never set, so this URL is definitely new
        }
        return true;   // every bit was already set, probably already seen
    }

private:
    int indexFor(const std::string& url, int seed) {
        int32_t hashCode = stringHash(url) ^ seed;   // combine the URL's hash with this function's own seed
        int32_t m = hashCode % size_;
        if (m < 0) m += size_;                          // floor-mod: keep the result non-negative
        return m;                                          // map into a valid bit index
    }
    void setBit(int index) { bits_[index / 64] |= (1ULL << (index % 64)); }
    bool getBit(int index) { return (bits_[index / 64] & (1ULL << (index % 64))) != 0; }

    int size_;                       // total number of bits
    std::vector<uint64_t> bits_;        // the shared bit array
    std::vector<int> seeds_;               // one hash seed per hash function
};

// Enforces a minimum delay between fetches to the same domain, tracked
// independently per domain.
class PolitenessManager {
public:
    explicit PolitenessManager(long minDelayMillis) : minDelayMillis_(minDelayMillis) {}

    // Returns true if enough time has passed since this domain was last fetched.
    bool canFetchNow(const std::string& domain, long currentTimeMillis) {
        auto it = lastFetchAtByDomain_.find(domain);   // when this domain was last fetched, if ever
        if (it == lastFetchAtByDomain_.end()) return true;   // never fetched before, always allowed
        return (currentTimeMillis - it->second) >= minDelayMillis_;   // enough time must have passed
    }

    // Records that a fetch to this domain just happened, at the given time.
    void recordFetch(const std::string& domain, long currentTimeMillis) {
        lastFetchAtByDomain_[domain] = currentTimeMillis;   // remember this fetch's timestamp
    }

private:
    std::map<std::string, long> lastFetchAtByDomain_;   // domain -> last fetch timestamp
    long minDelayMillis_;                                    // minimum gap required between fetches
};

int main() {
    std::cout << std::boolalpha;
    BloomFilter seenUrls(10000, 5);   // small demo filter, still plenty of bits for a handful of URLs

    seenUrls.add("https://example.com/page1");
    seenUrls.add("https://example.com/page2");
    seenUrls.add("https://test.com/home");

    std::cout << "Seen page1 correctly detected: " << seenUrls.mightContain("https://example.com/page1") << "\n";
    std::cout << "Seen page2 correctly detected: " << seenUrls.mightContain("https://example.com/page2") << "\n";
    std::cout << "Seen test.com home correctly detected: " << seenUrls.mightContain("https://test.com/home") << "\n";
    std::cout << "Never-added URL correctly reported as new: " << !seenUrls.mightContain("https://never-added.com/page") << "\n";

    PolitenessManager politeness(1000);   // require at least 1000 ms between fetches to the same domain

    std::cout << "First fetch to example.com at time 0 allowed: " << politeness.canFetchNow("example.com", 0) << "\n";
    politeness.recordFetch("example.com", 0);

    std::cout << "Second fetch to example.com at time 500 (too soon) allowed: " << politeness.canFetchNow("example.com", 500) << "\n";
    std::cout << "Meanwhile, a different domain, test.com, at time 500 allowed: " << politeness.canFetchNow("test.com", 500) << "\n";

    std::cout << "Fetch to example.com at time 1200 (enough time passed) allowed: " << politeness.canFetchNow("example.com", 1200) << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List, Optional


def _string_hash(s: str) -> int:
    # A 32-bit polynomial string hash (same recurrence used by Java's own
    # String.hashCode): deterministic across languages given the same input.
    h = 0
    for ch in s:
        h = (31 * h + ord(ch)) & 0xFFFFFFFF
    if h >= (1 << 31):
        h -= (1 << 32)
    return h


class _SeededRandom:
    # A small, fixed linear-congruential generator purely so the demo's hash
    # seeds are reproducible byte-for-byte from one run to the next.
    def __init__(self, seed: int):
        self._state = (seed ^ 0x5DEECE66D) & ((1 << 48) - 1)

    def next_int(self) -> int:
        self._state = (self._state * 0x5DEECE66D + 0xB) & ((1 << 48) - 1)
        value = self._state >> 16
        if value >= (1 << 31):
            value -= (1 << 32)
        return value


# A fixed-size, space-efficient structure for probabilistic set membership.
# Guarantees no false negatives; may rarely report a false positive.
class BloomFilter:
    def __init__(self, size_in_bits: int, num_hashes: int):
        self._size = size_in_bits                     # total number of bits
        self._bits = bytearray((size_in_bits + 7) // 8)   # the shared bit array
        rng = _SeededRandom(42)                              # fixed seed, so results are reproducible every run
        self._seeds = [rng.next_int() for _ in range(num_hashes)]   # one hash seed per hash function

    # Marks a URL as seen by setting one bit per hash function.
    def add(self, url: str) -> None:
        for seed in self._seeds:
            self._set_bit(self._index_for(url, seed))   # set this hash function's bit

    # Returns false only if the URL is definitely new; true means probably
    # already seen, with a small, bounded chance of being a false positive.
    def might_contain(self, url: str) -> bool:
        for seed in self._seeds:
            if not self._get_bit(self._index_for(url, seed)):
                return False   # this bit was never set, so this URL is definitely new
        return True   # every bit was already set, probably already seen

    def _index_for(self, url: str, seed: int) -> int:
        hash_code = _string_hash(url) ^ seed   # combine the URL's hash with this function's own seed
        return hash_code % self._size             # map into a valid bit index

    def _set_bit(self, index: int) -> None:
        self._bits[index // 8] |= (1 << (index % 8))

    def _get_bit(self, index: int) -> bool:
        return (self._bits[index // 8] & (1 << (index % 8))) != 0


# Enforces a minimum delay between fetches to the same domain, tracked
# independently per domain.
class PolitenessManager:
    def __init__(self, min_delay_millis: int):
        self._last_fetch_at_by_domain: Dict[str, int] = {}   # domain -> last fetch timestamp
        self._min_delay_millis = min_delay_millis                # minimum gap required between fetches

    # Returns true if enough time has passed since this domain was last fetched.
    def can_fetch_now(self, domain: str, current_time_millis: int) -> bool:
        last_fetch_at = self._last_fetch_at_by_domain.get(domain)   # when this domain was last fetched, if ever
        if last_fetch_at is None:
            return True   # never fetched before, always allowed
        return (current_time_millis - last_fetch_at) >= self._min_delay_millis   # enough time must have passed

    # Records that a fetch to this domain just happened, at the given time.
    def record_fetch(self, domain: str, current_time_millis: int) -> None:
        self._last_fetch_at_by_domain[domain] = current_time_millis   # remember this fetch's timestamp


if __name__ == "__main__":
    seen_urls = BloomFilter(10000, 5)   # small demo filter, still plenty of bits for a handful of URLs

    seen_urls.add("https://example.com/page1")
    seen_urls.add("https://example.com/page2")
    seen_urls.add("https://test.com/home")

    def lower(b: bool) -> str: return str(b).lower()

    print(f"Seen page1 correctly detected: {lower(seen_urls.might_contain('https://example.com/page1'))}")
    print(f"Seen page2 correctly detected: {lower(seen_urls.might_contain('https://example.com/page2'))}")
    print(f"Seen test.com home correctly detected: {lower(seen_urls.might_contain('https://test.com/home'))}")
    print(f"Never-added URL correctly reported as new: {lower(not seen_urls.might_contain('https://never-added.com/page'))}")

    politeness = PolitenessManager(1000)   # require at least 1000 ms between fetches to the same domain

    print(f"First fetch to example.com at time 0 allowed: {lower(politeness.can_fetch_now('example.com', 0))}")
    politeness.record_fetch("example.com", 0)

    print(f"Second fetch to example.com at time 500 (too soon) allowed: {lower(politeness.can_fetch_now('example.com', 500))}")
    print(f"Meanwhile, a different domain, test.com, at time 500 allowed: {lower(politeness.can_fetch_now('test.com', 500))}")

    print(f"Fetch to example.com at time 1200 (enough time passed) allowed: {lower(politeness.can_fetch_now('example.com', 1200))}")

```

```java
import java.util.*;

// A fixed-size, space-efficient structure for probabilistic set membership.
// Guarantees no false negatives; may rarely report a false positive.
class BloomFilter {
    private final BitSet bits;                  // the shared bit array
    private final int size;                        // total number of bits
    private final int[] seeds;                        // one hash seed per hash function

    public BloomFilter(int sizeInBits, int numHashes) {
        this.size = sizeInBits;                              // store the bit array size
        this.bits = new BitSet(sizeInBits);                     // allocate the bit array, all clear
        this.seeds = new int[numHashes];                           // one seed per hash function
        Random random = new Random(42L);                              // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) seeds[i] = random.nextInt(); // one independent seed per hash function
    }

    // Marks a URL as seen by setting one bit per hash function.
    public void add(String url) {
        for (int seed : seeds) {
            bits.set(indexFor(url, seed)); // set this hash function's bit
        }
    }

    // Returns false only if the URL is definitely new; true means probably
    // already seen, with a small, bounded chance of being a false positive.
    public boolean mightContain(String url) {
        for (int seed : seeds) {
            if (!bits.get(indexFor(url, seed))) {
                return false; // this bit was never set, so this URL is definitely new
            }
        }
        return true; // every bit was already set, probably already seen
    }

    private int indexFor(String url, int seed) {
        int hashCode = url.hashCode() ^ seed; // combine the URL's hash with this function's own seed
        return Math.floorMod(hashCode, size);    // map into a valid bit index
    }
}

// Enforces a minimum delay between fetches to the same domain, tracked
// independently per domain.
class PolitenessManager {
    private final Map<String, Long> lastFetchAtByDomain = new HashMap<>(); // domain -> last fetch timestamp
    private final long minDelayMillis;                                       // minimum gap required between fetches

    public PolitenessManager(long minDelayMillis) {
        this.minDelayMillis = minDelayMillis; // store the configured minimum delay
    }

    // Returns true if enough time has passed since this domain was last fetched.
    public boolean canFetchNow(String domain, long currentTimeMillis) {
        Long lastFetchAt = lastFetchAtByDomain.get(domain); // when this domain was last fetched, if ever
        if (lastFetchAt == null) return true;                  // never fetched before, always allowed
        return (currentTimeMillis-lastFetchAt) >= minDelayMillis; // enough time must have passed
    }

    // Records that a fetch to this domain just happened, at the given time.
    public void recordFetch(String domain, long currentTimeMillis) {
        lastFetchAtByDomain.put(domain, currentTimeMillis); // remember this fetch's timestamp
    }
}

public class Main {
    public static void main(String[] args) {
        BloomFilter seenUrls = new BloomFilter(10000, 5); // small demo filter, still plenty of bits for a handful of URLs

        seenUrls.add("https://example.com/page1");
        seenUrls.add("https://example.com/page2");
        seenUrls.add("https://test.com/home");

        System.out.println("Seen page1 correctly detected: " + seenUrls.mightContain("https://example.com/page1"));
        System.out.println("Seen page2 correctly detected: " + seenUrls.mightContain("https://example.com/page2"));
        System.out.println("Seen test.com home correctly detected: " + seenUrls.mightContain("https://test.com/home"));
        System.out.println("Never-added URL correctly reported as new: " + !seenUrls.mightContain("https://never-added.com/page"));

        PolitenessManager politeness = new PolitenessManager(1000); // require at least 1000 ms between fetches to the same domain

        System.out.println("First fetch to example.com at time 0 allowed: " + politeness.canFetchNow("example.com", 0));
        politeness.recordFetch("example.com", 0);

        System.out.println("Second fetch to example.com at time 500 (too soon) allowed: " + politeness.canFetchNow("example.com", 500));
        System.out.println("Meanwhile, a different domain, test.com, at time 500 allowed: " + politeness.canFetchNow("test.com", 500));

        System.out.println("Fetch to example.com at time 1200 (enough time passed) allowed: " + politeness.canFetchNow("example.com", 1200));
    }
}
```

---

## Deliverables Recap

- Architecture: a domain-partitioned, acknowledgment-based frontier feeding fetcher workers that enforce robots.txt and per-domain rate limits, with discovered links deduplicated through a Bloom filter.
- Capacity: tens of billions of discovered URLs, roughly ten bits per URL in a tuned Bloom filter against several times more space for storing full URL strings exactly, and thousands of fetches per second across the fleet.
- The core techniques: a Bloom filter for space-efficient seen-URL tracking, and a per-domain rate limiter for politeness, both worked through with a real, verified implementation.
- Database: a comparatively small durable footprint, since the bulk of seen-URL tracking deliberately lives in an approximate, in-memory structure rather than a database table.
- End-to-end workflows: a normal fetch and a politeness-blocked fetch, both traced as sequence diagrams.
- Consistency: probabilistic seen-URL tracking and eventually-refreshed page freshness, neither one needing strong, exact guarantees.
- Trade-offs: exact hash-set tracking versus a Bloom filter versus no seen-URL tracking at all, compared directly on memory cost, false negative risk, and where each breaks down.
