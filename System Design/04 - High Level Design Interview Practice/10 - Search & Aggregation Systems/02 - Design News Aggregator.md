# Design News Aggregator

*High Level Design Interview Practice › Search & Aggregation Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: Google, Flipboard, Yahoo · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-news-aggregator

## 1. Problem Statement

Design the system behind a news aggregator, the kind of product that pulls articles from thousands of external publishers and presents readers with a single, unified feed. The hard problem here is not fetching content, it is recognizing that when a major event happens, fifty different publishers all cover it within the hour, and a good aggregator has to recognize all fifty of those articles as the same underlying story and present them as one clustered item with multiple sources, not as fifty separate, redundant entries flooding the feed.The technique that makes this tractable at scale is treating near-duplicate detection as an approximate, similarity-based clustering problem rather than an exact one, using a combination called MinHash and Locality Sensitive Hashing to avoid ever comparing a new article against the entire accumulated history of everything ever ingested.

---

## 2. Functional Requirements

The system should continuously ingest articles from a large number of external sources, each on its own publishing schedule. It should detect when multiple articles from different sources are covering the same real-world event and group them into a single story. It should present a ranked feed of current stories, each showing a representative article plus a count or list of the other sources also covering it. Rankings should reflect a story's importance, weighing how many independent sources are covering it and how recent it is.

---

## 3. Non-Functional Requirements

Five qualities matter most, and the first shapes the entire architecture.

![Scalable deduplication, source isolation, freshness for breaking news, accurate clustering, and availability](../images/design-news-aggregator/1785229549321-508207082.png)

Deduplication has to scale as the corpus of ingested articles grows without bound, comparing every new article against everything ever seen is simply not viable at any meaningful volume. Source isolation matters because one flaky or slow external source should never be able to delay or degrade ingestion from every other source. Freshness matters because the whole value of a news aggregator collapses if a genuinely breaking story takes hours to surface. Clustering accuracy is a real balancing act, merging two genuinely different stories together is just as much a failure as failing to merge two articles about the same event. And the feed needs to stay available even while ingestion for a subset of sources is degraded or temporarily down.

---

## 4. Clarifying Questions

- How similar does content need to be to count as covering the same story, versus merely being on a related general topic?
- Roughly how many external sources need to be supported, hundreds, or tens of thousands?
- Is personalization of the feed per reader in scope, or is one shared, global ranking sufficient?
- How quickly does a genuinely breaking story need to surface, minutes, or is a longer delay acceptable?
- Should corrections or updates to an already-ingested article be reflected after the fact, or are articles treated as immutable once ingested?

---

## 5. Assumptions & Constraints

This design assumes a tunable similarity threshold decides what counts as the same story, accepting that both false merges and false splits are possible at the margins, and that threshold is a genuine product decision rather than a purely technical one. Most sources are assumed to support only polling, such as RSS, rather than push-based delivery, so ingestion is built around a scheduler rather than assuming sources will notify the system proactively. Personalization is out of scope for this version, noted as a future layer. Articles are treated as immutable once ingested, a later correction from the source is treated as a new version rather than mutating history in place.

---

## 6. Capacity Estimation

Say the platform polls tens of thousands of external sources continuously, ingesting a few million new articles a day in total. Comparing every new article against every previously ingested article, even at a modest ingestion rate, would mean billions of pairwise comparisons a day, an amount of work that grows quadratically and quickly becomes impossible. MinHash and Locality Sensitive Hashing instead let each new article be compared only against the handful of other articles that happen to land in the same hash buckets, turning a problem that scales with the square of total corpus size into one that scales with the size of a small candidate set per article.

![Tens of thousands of sources polled continuously, a few million new articles ingested per day, a naive all-pairs comparison approach needing billions of comparisons daily, against MinHash and LSH comparing each new article only against a small candidate set](../images/design-news-aggregator/1785229550839-2209934.png)

---

## 7. High-Level Architecture

A pool of poller workers fetches from each configured source on that source's own schedule, isolating any one source's slowness or failures from every other source's ingestion. Fetched articles flow through an ingest queue into normalizer workers, which extract a common schema, title, body, publish time, from whatever format each source originally used. Normalized articles then reach the deduplication engine, which computes a compact similarity signature for each one and checks it against existing clusters before deciding whether it joins an existing story or starts a new one. Stories are ranked continuously and served to readers from a cache that refreshes on a short interval.

![Sources are polled on their own schedules into an ingest queue, normalized, then deduplicated using MinHash and LSH into stories, which are ranked and served through a cached feed](../images/design-news-aggregator/1785396014904-328969563.png)

### 7.1 MinHash and Locality Sensitive Hashing

An article's text is broken into overlapping word shingles, short sequences of consecutive words, and several MinHash signatures are computed from that shingle set, each one a compact number that approximates how similar two documents' shingle sets are without needing to compare every shingle directly. Locality Sensitive Hashing then groups articles into a small number of buckets such that articles with similar signatures are very likely to land in the same bucket together, which is exactly what lets a new article be checked against only the small handful of other articles already sharing its buckets, rather than the entire corpus.

![An article's text is shingled, reduced to a handful of MinHash signatures, and grouped into LSH buckets, so it only ever needs comparing against the few other articles already sharing those same buckets](../images/design-news-aggregator/1785396014489-915894386.png)

### 7.2 Per-Source Polling Isolation

Every source has its own polling schedule and its own failure tracking, entirely independent of every other source's.

![A fast, reliable source is polled frequently; a slow or occasionally failing source is polled less often and isolated, never affecting how any other source is handled](../images/design-news-aggregator/1785229555333-381806587.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Source Poller | Fetches new content from an external source on its own schedule | Sources need to be polled independently, since they publish on different schedules with different reliability | Scales by partitioning sources across many poller workers |
| Normalizer | Extracts a common schema from whatever format each source used | Downstream deduplication and ranking need consistent, structured input | Scales with raw ingestion volume |
| Deduplication Engine | Computes similarity signatures and groups near-duplicate articles into stories | This is the core problem this whole system exists to solve well | Scales with candidate-set size per article, not total corpus size |
| Story Store | Holds every clustered story and its member articles | Readers see stories, not raw individual articles, most of the time | Partitioned by ingestion time, since recent stories dominate read traffic |
| Ranking Service | Scores and orders current stories for the feed | A story's importance depends on source count, diversity, and recency together | Scales like an ordinary stateless service |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /feed | GET | Fetch the current ranked feed of stories |
| /stories/:storyId | GET | Fetch a specific story and every source article clustered into it |
| /sources | GET | List configured sources and their current polling health |

Notice there is no endpoint for submitting content directly, every article enters the system exclusively through the polling pipeline, which is exactly where the bulk of this design's complexity actually lives.

---

## 10. Database Design

![Source, Article, and Story, with Article carrying a foreign key into whichever story it was clustered into](../images/design-news-aggregator/1785229556842-698887239.png)

Story's sourceCount field is a useful denormalization, letting the ranking service weigh a story's importance without having to count its member articles on every single ranking pass.

---

## 11. Data Modeling Decisions

Every individual article is stored in full, even though readers mostly see the derived Story clusters rather than raw articles directly, since the underlying articles are what the deduplication engine's similarity comparisons actually operate on, and what lets a story's full source list be reconstructed later. This mirrors a pattern used elsewhere in this project, keeping the granular, authoritative records separate from a derived, read-optimized aggregate built on top of them.

---

## 12. High-Level Data Flow

### 12.1 Ingestion and Deduplication Flow

![A newly polled article is normalized, then its MinHash signature is checked against LSH buckets to decide whether it joins an existing story or starts a new one](../images/design-news-aggregator/1785229558392-259948322.png)

### 12.2 Feed Read Flow

![A feed request is served from a recently cached ranking whenever available, recomputed only once that cache has expired](../images/design-news-aggregator/1785229560386-776971604.png)

---

## 13. Detailed Workflows

The happy path is exactly the ingestion flow above, a new article checked against a small candidate set and either joining an existing story or starting a new one. The workflow worth walking through separately is a genuinely major breaking event, where dozens of sources publish within minutes of each other. The very first article on the event creates a brand new story with no existing candidates to match against. Each subsequent article from a different source computes its own signature, lands in largely overlapping LSH buckets with that first article, and joins the same story, causing that story's sourceCount to climb rapidly, which is exactly the signal the ranking service uses to push a genuinely major story toward the top of the feed.

---

## 14. Caching Strategy

![A feed request is served from a recently cached ranking whenever one exists, recomputed from current stories only once that cache has expired](../images/design-news-aggregator/1785229561959-915154985.png)

Caching the ranked feed makes sense for the same reason it does elsewhere in this document, reads vastly outnumber how often the underlying ranking meaningfully shifts within any short interval.

---

## 15. Message Queues & Async Processing

![Polled articles flow through an ingest queue to normalizer workers, then through a deduplication queue to the workers that actually cluster them into stories](../images/design-news-aggregator/1785396014490-684079138.png)

Splitting ingestion, normalization, and deduplication into separate queued stages means a slowdown in deduplication, the most computationally interesting stage, never blocks the poller workers from continuing to fetch fresh content from every other source.

---

## 16. Load Balancing Strategy

![Every configured source is partitioned evenly across poller workers, so a single worker is never responsible for an unreasonable share of total sources](../images/design-news-aggregator/1785229565020-166497363.png)

Partitioning by source, rather than round-robin across arbitrary requests, keeps the isolation property from section 7.2 intact, one worker's assigned sources having trouble does not spill over into another worker's entirely separate set.

---

## 17. Scaling Strategy

![Growing ingest or deduplication queue depth triggers adding more normalizer or deduplication workers](../images/design-news-aggregator/1785396014489-998103357.png)

Because LSH bucketing keeps each article's candidate comparison set small and roughly constant regardless of total corpus size, the deduplication engine scales by adding workers in proportion to ingestion volume, not in proportion to how much history has already accumulated.

---

## 18. Database Scaling

Articles and stories are partitioned by ingestion time, since recent content dominates both read and dedup-candidate traffic overwhelmingly, and older stories can be moved to cheaper, colder storage once they are no longer realistically going to receive new matching articles.

---

## 19. Consistency & Availability

![Which story a new article gets grouped into is eventually consistent, a brief window where a genuine duplicate has not yet been merged is an acceptable trade for keeping ingestion fast](../images/design-news-aggregator/1785396015191-331493307.png)

A brand-new article can, for a short window, appear as its own separate story before a slightly delayed deduplication pass merges it into the correct existing one, which is a perfectly acceptable trade given how much simpler and faster this makes the ingestion path compared to demanding instantaneous, perfectly consistent clustering on every single article.

---

## 20. Reliability & Fault Tolerance

![A source that becomes slow or starts failing only affects its own polling schedule, every other source keeps ingesting completely normally](../images/design-news-aggregator/1785229569579-963990419.png)

This per-source isolation is a deliberate design choice rather than an incidental property, a shared polling loop across every source would let one badly behaved external endpoint degrade ingestion for the entire platform, exactly the failure mode this architecture is built to avoid.

---

## 21. Security Considerations

![Content pulled from an external, untrusted source is sanitized and validated before being stored or ever rendered to a reader; anything suspicious is rejected outright](../images/design-news-aggregator/1785229571071-509526952.png)

This is a security concern genuinely specific to aggregating third-party content rather than internally-generated data: an external source, whether compromised or simply malicious, could attempt to inject harmful markup or scripts into what looks like an ordinary article, which is exactly why sanitization happens immediately after ingestion, before that content is ever trusted enough to store or display.

---

## 22. Monitoring & Observability

Per-source ingestion health, success rate, latency, and time since last successful poll, is the metric worth watching most closely, since it is the earliest signal that a specific source needs attention before it silently stops contributing to the feed at all. Clustering accuracy, tracked through periodic manual review of a sample of merges and splits, is the other critical one, since a drifting similarity threshold can quietly degrade feed quality without triggering any conventional error at all.

---

## 23. Bottlenecks & Single Points of Failure

![A single massive breaking story attracting an enormous burst of source articles at once, a poorly tuned similarity threshold causing too many false merges or false splits, and a slow, unreliable source degrading overall pipeline throughput if not properly isolated](../images/design-news-aggregator/1785229572537-913674070.png)

The first of these is actually the happy case working as intended, a huge burst of articles all correctly joining one story is exactly the signal that should push it to the top of the feed, as long as the deduplication engine keeps up with the burst rather than falling behind and briefly showing duplicates.

---

## 24. Trade-Offs

| Approach | Comparison cost per new article | Accuracy | Where it breaks down |
|---|---|---|---|
| Exact all-pairs comparison against every past article | Grows with total corpus size, eventually every single existing article | Perfectly accurate similarity judgment | Any corpus beyond a small scale, the cost becomes prohibitive |
| MinHash plus Locality Sensitive Hashing | Roughly constant, a small candidate set per article | Approximate, tunable by signature count and bucket configuration | Requires accepting occasional false merges or false splits at the margins |
| Simple exact-title or exact-text matching | Cheap, a direct lookup | Misses almost every real duplicate, since different outlets rarely use identical wording | Any genuinely useful deduplication goal at all |

> MinHash and LSH sit in the sweet spot here, catching the overwhelming majority of genuine near-duplicates that exact matching would completely miss, while keeping comparison cost from ever scaling with total corpus size the way exact all-pairs comparison would.

---

## 25. Cost Optimization

Because LSH keeps each article's comparison cost small and roughly constant, deduplication compute cost scales with ingestion volume rather than accumulated corpus size, which is exactly what keeps this system affordable as the platform's historical archive grows year over year. Moving older, unlikely-to-be-matched-again stories to cheaper storage, and excluding them from active LSH buckets entirely, further trims the working set that live deduplication needs to consider.

---

## 26. Edge Cases

- Two genuinely different stories on a similar general topic are incorrectly merged, a false positive the similarity threshold needs tuning to minimize without swinging too far the other way.
- A source publishes a correction or update to an already-ingested article, which is treated as a new, separate version rather than silently rewriting the original.
- A source retracts or deletes an article after it has already been clustered into a story, requiring the story's member list and displayed source count to reflect that removal.
- An extremely short article, such as a brief news alert, produces too few shingles for a reliable MinHash signature, requiring a minimum content length before deduplication logic is even attempted.

---

## 27. Production Considerations

Changes to the similarity threshold or shingle size need to be validated against a held-out sample of known correct and known incorrect merges before rolling out broadly, since a subtle miscalibration would silently degrade feed quality in a way that would not show up as any conventional error. Adding a new source should start in a monitored, lower-trust mode until its content quality and polling reliability are established, rather than immediately treating it identically to long-trusted sources.

---

## 28. Future Improvements

Personalized ranking, weighting a reader's own interests and reading history on top of the global story importance score, is a natural next layer once this shared baseline is solid. A fast-path for genuinely breaking news, detecting an unusually rapid cluster-growth rate and expediting that story straight to the top of the feed ahead of the normal ranking cadence, would meaningfully improve how quickly major events actually surface. Multi-language deduplication, recognizing the same event covered in different languages, is a much harder extension of the same underlying similarity idea.

---

## 29. Follow-Up Questions

- How would you tune the similarity threshold and shingle size given real, labeled examples of correct and incorrect merges?
- How would you detect and fast-track a genuinely breaking story ahead of the normal ranking refresh cadence?
- How would you extend deduplication to recognize the same event covered across different languages?

---

## 30. Final Architecture Diagram

![The complete system: isolated per-source polling feeds an ingest queue, normalization, and MinHash-and-LSH-based deduplication into a story store, ranked and served through a cached feed, all watched by monitoring](../images/design-news-aggregator/1785396014903-300290450.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of MinHash signatures and LSH-based candidate lookup, exactly as you would actually copy, compile and run it, demonstrating two lightly-reworded articles about the same event correctly landing as near-duplicate candidates, while a genuinely unrelated third article does not.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Two different outlets covering the exact same product launch, lightly reworded.
        String articleA = "Apple unveiled its new iPhone today at a special event in Cupertino "
            + "featuring an improved camera and longer battery life";
        String articleB = "Apple unveiled its new iPhone today at a special event in Cupertino "
            + "with an improved camera and longer battery life";
        // A genuinely unrelated story.
        String articleC = "Scientists announced a breakthrough in fusion energy research that "
            + "could pave the way for cleaner power generation";

        int shingleSize = 3;
        int numHashes = 20;
        int bandSize = 4;
        long seed = 42L; // fixed seed, so this demo's output is identical on every run

        MinHasher minHasher = new MinHasher(numHashes, seed);
        LshIndex lshIndex = new LshIndex(bandSize);

        Set<String> shinglesA = Shingler.shingle(articleA, shingleSize);
        Set<String> shinglesB = Shingler.shingle(articleB, shingleSize);
        Set<String> shinglesC = Shingler.shingle(articleC, shingleSize);

        long[] signatureA = minHasher.computeSignature(shinglesA);
        long[] signatureB = minHasher.computeSignature(shinglesB);
        long[] signatureC = minHasher.computeSignature(shinglesC);

        lshIndex.index("article-A", signatureA);

        Set<String> candidatesForB = lshIndex.findCandidates(signatureB);
        System.out.println("Candidates found for article B (near duplicate of A): " + candidatesForB);
        System.out.println("Article B correctly flags article A as a likely duplicate: " + candidatesForB.contains("article-A"));

        Set<String> candidatesForC = lshIndex.findCandidates(signatureC);
        System.out.println("Candidates found for article C (unrelated story): " + candidatesForC);
        System.out.println("Article C correctly finds no relation to article A: " + candidatesForC.isEmpty());

        Set<String> intersection = new HashSet<>(shinglesA);
        intersection.retainAll(shinglesB);
        Set<String> union = new HashSet<>(shinglesA);
        union.addAll(shinglesB);
        double trueJaccard = (double) intersection.size() / union.size();
        System.out.println("True Jaccard similarity between A and B: " + trueJaccard);
    }
}

// Breaks text into overlapping word shingles, the basic unit MinHash
// similarity is computed over.
class Shingler {
    public static Set<String> shingle(String text, int shingleSize) {
        String[] words = text.toLowerCase().split("\\s+");
        Set<String> shingles = new HashSet<>();
        for (int i = 0; i + shingleSize <= words.length; i++) {
            shingles.add(String.join(" ", Arrays.copyOfRange(words, i, i + shingleSize)));
        }
        return shingles;
    }
}

// Computes a compact MinHash signature for a set of shingles, approximating
// Jaccard similarity between two documents without comparing every shingle.
class MinHasher {
    private final int[] seedsA;
    private final int[] seedsB;

    public MinHasher(int numHashes, long seed) {
        seedsA = new int[numHashes];
        seedsB = new int[numHashes];
        Random random = new Random(seed); // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) {
            seedsA[i] = random.nextInt();
            seedsB[i] = random.nextInt();
        }
    }

    // For each of several independent hash functions, keeps only the
    // minimum hash value seen across every shingle, producing one compact
    // signature that approximates the document's full shingle set.
    public long[] computeSignature(Set<String> shingles) {
        long[] signature = new long[seedsA.length];
        Arrays.fill(signature, Long.MAX_VALUE);
        for (String shingle : shingles) {
            int baseHash = shingle.hashCode();
            for (int i = 0; i < seedsA.length; i++) {
                long hashed = ((long) seedsA[i] * baseHash + seedsB[i]) & 0x7fffffffL;
                signature[i] = Math.min(signature[i], hashed);
            }
        }
        return signature;
    }
}

// Groups articles into buckets by bands of their MinHash signature, so a
// new article only needs comparing against whatever few other articles
// already share at least one of its bands.
class LshIndex {
    private final int bandSize;
    private final Map<String, List<String>> bucketToArticleIds = new HashMap<>();

    public LshIndex(int bandSize) {
        this.bandSize = bandSize;
    }

    public void index(String articleId, long[] signature) {
        for (String bucketKey : bucketKeysFor(signature)) {
            bucketToArticleIds.computeIfAbsent(bucketKey, k -> new ArrayList<>()).add(articleId);
        }
    }

    // Returns every other article sharing at least one band with this
    // signature, a small candidate set rather than the entire corpus.
    public Set<String> findCandidates(long[] signature) {
        Set<String> candidates = new HashSet<>();
        for (String bucketKey : bucketKeysFor(signature)) {
            candidates.addAll(bucketToArticleIds.getOrDefault(bucketKey, Collections.emptyList()));
        }
        return candidates;
    }

    private List<String> bucketKeysFor(long[] signature) {
        List<String> keys = new ArrayList<>();
        for (int i = 0; i < signature.length; i += bandSize) {
            int end = Math.min(i + bandSize, signature.length);
            keys.add(i + "-" + Arrays.toString(Arrays.copyOfRange(signature, i, end)));
        }
        return keys;
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <map>
#include <set>
#include <sstream>
#include <string>
#include <vector>

// Breaks text into overlapping word shingles, the basic unit MinHash
// similarity is computed over.
class Shingler {
public:
    static std::set<std::string> shingle(const std::string& text, int shingleSize) {
        std::vector<std::string> words;
        std::string lower = text;
        for (auto& c : lower) c = static_cast<char>(::tolower(static_cast<unsigned char>(c)));
        std::istringstream iss(lower);
        std::string w;
        while (iss >> w) words.push_back(w);

        std::set<std::string> shingles;
        for (size_t i = 0; i + shingleSize <= words.size(); i++) {
            std::string joined;
            for (int j = 0; j < shingleSize; j++) {
                if (j) joined += " ";
                joined += words[i + j];
            }
            shingles.insert(joined);
        }
        return shingles;
    }
};

// A 32-bit polynomial string hash (same recurrence used by Java's own
// String.hashCode): deterministic across languages given the same input,
// which is what keeps the MinHash signatures below comparable.
int32_t stringHash(const std::string& s) {
    int32_t h = 0;
    for (unsigned char c : s) h = 31 * h + static_cast<int32_t>(c);
    return h;
}

// A small, fixed linear-congruential generator (not std::mt19937) purely so
// the demo's hash seeds are reproducible byte-for-byte from one run to the next.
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

// Computes a compact MinHash signature for a set of shingles, approximating
// Jaccard similarity between two documents without comparing every shingle.
class MinHasher {
public:
    MinHasher(int numHashes, uint64_t seed) {
        SeededRandom rng(seed);   // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) seedsA_.push_back(rng.nextInt());
        for (int i = 0; i < numHashes; i++) seedsB_.push_back(rng.nextInt());
    }

    // For each of several independent hash functions, keeps only the
    // minimum hash value seen across every shingle, producing one compact
    // signature that approximates the document's full shingle set.
    std::vector<int64_t> computeSignature(const std::set<std::string>& shingles) {
        std::vector<int64_t> signature(seedsA_.size(), -1);
        for (auto& shingle : shingles) {
            int64_t baseHash = stringHash(shingle);
            for (size_t i = 0; i < seedsA_.size(); i++) {
                int64_t hashed = (static_cast<int64_t>(seedsA_[i]) * baseHash + seedsB_[i]) & 0x7fffffffLL;
                signature[i] = signature[i] < 0 ? hashed : std::min(signature[i], hashed);
            }
        }
        return signature;
    }

private:
    std::vector<int32_t> seedsA_;
    std::vector<int32_t> seedsB_;
};

// Groups articles into buckets by bands of their MinHash signature, so a
// new article only needs comparing against whatever few other articles
// already share at least one of its bands.
class LshIndex {
public:
    explicit LshIndex(int bandSize) : bandSize_(bandSize) {}

    void index(const std::string& articleId, const std::vector<int64_t>& signature) {
        for (auto& bucketKey : bucketKeysFor(signature)) bucketToArticleIds_[bucketKey].push_back(articleId);
    }

    // Returns every other article sharing at least one band with this
    // signature, a small candidate set rather than the entire corpus.
    std::set<std::string> findCandidates(const std::vector<int64_t>& signature) {
        std::set<std::string> candidates;
        for (auto& bucketKey : bucketKeysFor(signature)) {
            auto it = bucketToArticleIds_.find(bucketKey);
            if (it != bucketToArticleIds_.end())
                candidates.insert(it->second.begin(), it->second.end());
        }
        return candidates;
    }

private:
    std::vector<std::string> bucketKeysFor(const std::vector<int64_t>& signature) {
        std::vector<std::string> keys;
        for (size_t i = 0; i < signature.size(); i += bandSize_) {
            size_t end = std::min(i + bandSize_, signature.size());
            std::string band = "[";
            for (size_t j = i; j < end; j++) { if (j > i) band += ", "; band += std::to_string(signature[j]); }
            band += "]";
            keys.push_back(std::to_string(i) + "-" + band);
        }
        return keys;
    }

    int bandSize_;
    std::map<std::string, std::vector<std::string>> bucketToArticleIds_;
};

std::string formatSet(const std::set<std::string>& items) {
    std::string s = "[";
    bool first = true;
    for (auto& item : items) { if (!first) s += ", "; s += item; first = false; }
    s += "]";
    return s;
}

int main() {
    std::cout << std::boolalpha;

    // Two different outlets covering the exact same product launch, lightly reworded.
    std::string articleA = "Apple unveiled its new iPhone today at a special event in Cupertino "
        "featuring an improved camera and longer battery life";
    std::string articleB = "Apple unveiled its new iPhone today at a special event in Cupertino "
        "with an improved camera and longer battery life";
    // A genuinely unrelated story.
    std::string articleC = "Scientists announced a breakthrough in fusion energy research that "
        "could pave the way for cleaner power generation";

    int shingleSize = 3;
    int numHashes = 20;
    int bandSize = 4;
    uint64_t seed = 42ULL;

    MinHasher minHasher(numHashes, seed);
    LshIndex lshIndex(bandSize);

    auto shinglesA = Shingler::shingle(articleA, shingleSize);
    auto shinglesB = Shingler::shingle(articleB, shingleSize);
    auto shinglesC = Shingler::shingle(articleC, shingleSize);

    auto signatureA = minHasher.computeSignature(shinglesA);
    auto signatureB = minHasher.computeSignature(shinglesB);
    auto signatureC = minHasher.computeSignature(shinglesC);

    lshIndex.index("article-A", signatureA);

    auto candidatesForB = lshIndex.findCandidates(signatureB);
    std::cout << "Candidates found for article B (near duplicate of A): " << formatSet(candidatesForB) << "\n";
    std::cout << "Article B correctly flags article A as a likely duplicate: " << (candidatesForB.count("article-A") > 0) << "\n";

    auto candidatesForC = lshIndex.findCandidates(signatureC);
    std::cout << "Candidates found for article C (unrelated story): " << formatSet(candidatesForC) << "\n";
    std::cout << "Article C correctly finds no relation to article A: " << candidatesForC.empty() << "\n";

    std::vector<std::string> intersection;
    std::set_intersection(shinglesA.begin(), shinglesA.end(), shinglesB.begin(), shinglesB.end(), std::back_inserter(intersection));
    std::vector<std::string> unionSet;
    std::set_union(shinglesA.begin(), shinglesA.end(), shinglesB.begin(), shinglesB.end(), std::back_inserter(unionSet));
    double trueJaccard = static_cast<double>(intersection.size()) / unionSet.size();
    std::cout << "True Jaccard similarity between A and B: " << std::setprecision(16) << trueJaccard << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List, Set


# Breaks text into overlapping word shingles, the basic unit MinHash
# similarity is computed over.
class Shingler:
    @staticmethod
    def shingle(text: str, shingle_size: int) -> Set[str]:
        words = text.lower().split()
        shingles: Set[str] = set()
        for i in range(0, len(words) - shingle_size + 1):
            shingles.add(" ".join(words[i:i + shingle_size]))
        return shingles


def _string_hash(s: str) -> int:
    # A 32-bit polynomial string hash (same recurrence used by Java's own
    # String.hashCode): deterministic across languages given the same input,
    # which is what keeps the MinHash signatures below comparable.
    h = 0
    for ch in s:
        h = (31 * h + ord(ch)) & 0xFFFFFFFF
    if h >= (1 << 31):
        h -= (1 << 32)
    return h


class _SeededRandom:
    # A small, fixed linear-congruential generator (not Python's own random
    # module) purely so the demo's hash seeds are reproducible byte-for-byte
    # from one run to the next.
    def __init__(self, seed: int):
        self._state = (seed ^ 0x5DEECE66D) & ((1 << 48) - 1)

    def next_int(self) -> int:
        self._state = (self._state * 0x5DEECE66D + 0xB) & ((1 << 48) - 1)
        value = self._state >> 16
        if value >= (1 << 31):
            value -= (1 << 32)
        return value


# Computes a compact MinHash signature for a set of shingles, approximating
# Jaccard similarity between two documents without comparing every shingle.
class MinHasher:
    def __init__(self, num_hashes: int, seed: int):
        rng = _SeededRandom(seed)   # fixed seed, so results are reproducible every run
        self._seeds_a = [rng.next_int() for _ in range(num_hashes)]
        self._seeds_b = [rng.next_int() for _ in range(num_hashes)]

    # For each of several independent hash functions, keeps only the
    # minimum hash value seen across every shingle, producing one compact
    # signature that approximates the document's full shingle set.
    def compute_signature(self, shingles: Set[str]) -> List[int]:
        signature = [None] * len(self._seeds_a)
        for shingle in shingles:
            base_hash = _string_hash(shingle)
            for i in range(len(self._seeds_a)):
                hashed = (self._seeds_a[i] * base_hash + self._seeds_b[i]) & 0x7fffffff
                signature[i] = hashed if signature[i] is None else min(signature[i], hashed)
        return signature


# Groups articles into buckets by bands of their MinHash signature, so a
# new article only needs comparing against whatever few other articles
# already share at least one of its bands.
class LshIndex:
    def __init__(self, band_size: int):
        self._band_size = band_size
        self._bucket_to_article_ids: Dict[str, List[str]] = {}

    def index(self, article_id: str, signature: List[int]) -> None:
        for bucket_key in self._bucket_keys_for(signature):
            self._bucket_to_article_ids.setdefault(bucket_key, []).append(article_id)

    # Returns every other article sharing at least one band with this
    # signature, a small candidate set rather than the entire corpus.
    def find_candidates(self, signature: List[int]) -> Set[str]:
        candidates: Set[str] = set()
        for bucket_key in self._bucket_keys_for(signature):
            candidates.update(self._bucket_to_article_ids.get(bucket_key, []))
        return candidates

    def _bucket_keys_for(self, signature: List[int]) -> List[str]:
        keys = []
        for i in range(0, len(signature), self._band_size):
            end = min(i + self._band_size, len(signature))
            keys.append(f"{i}-{signature[i:end]}")
        return keys


def _format_set(items: Set[str]) -> str:
    return "[" + ", ".join(items) + "]"


if __name__ == "__main__":
    # Two different outlets covering the exact same product launch, lightly reworded.
    article_a = ("Apple unveiled its new iPhone today at a special event in Cupertino "
                 "featuring an improved camera and longer battery life")
    article_b = ("Apple unveiled its new iPhone today at a special event in Cupertino "
                 "with an improved camera and longer battery life")
    # A genuinely unrelated story.
    article_c = ("Scientists announced a breakthrough in fusion energy research that "
                 "could pave the way for cleaner power generation")

    shingle_size = 3
    num_hashes = 20
    band_size = 4
    seed = 42

    min_hasher = MinHasher(num_hashes, seed)
    lsh_index = LshIndex(band_size)

    shingles_a = Shingler.shingle(article_a, shingle_size)
    shingles_b = Shingler.shingle(article_b, shingle_size)
    shingles_c = Shingler.shingle(article_c, shingle_size)

    signature_a = min_hasher.compute_signature(shingles_a)
    signature_b = min_hasher.compute_signature(shingles_b)
    signature_c = min_hasher.compute_signature(shingles_c)

    lsh_index.index("article-A", signature_a)

    candidates_for_b = lsh_index.find_candidates(signature_b)
    print(f"Candidates found for article B (near duplicate of A): {_format_set(candidates_for_b)}")
    print(f"Article B correctly flags article A as a likely duplicate: {str('article-A' in candidates_for_b).lower()}")

    candidates_for_c = lsh_index.find_candidates(signature_c)
    print(f"Candidates found for article C (unrelated story): {_format_set(candidates_for_c)}")
    print(f"Article C correctly finds no relation to article A: {str(len(candidates_for_c) == 0).lower()}")

    intersection = shingles_a & shingles_b
    union = shingles_a | shingles_b
    true_jaccard = len(intersection) / len(union)
    print(f"True Jaccard similarity between A and B: {true_jaccard}")

```

```java
import java.util.*;

// Breaks text into overlapping word shingles, the basic unit MinHash
// similarity is computed over.
class Shingler {
    public static Set<String> shingle(String text, int shingleSize) {
        String[] words = text.toLowerCase().split("\\s+");
        Set<String> shingles = new HashSet<>();
        for (int i = 0; i + shingleSize <= words.length; i++) {
            shingles.add(String.join(" ", Arrays.copyOfRange(words, i, i + shingleSize)));
        }
        return shingles;
    }
}

// Computes a compact MinHash signature for a set of shingles, approximating
// Jaccard similarity between two documents without comparing every shingle.
class MinHasher {
    private final int[] seedsA;
    private final int[] seedsB;

    public MinHasher(int numHashes, long seed) {
        seedsA = new int[numHashes];
        seedsB = new int[numHashes];
        Random random = new Random(seed); // fixed seed, so results are reproducible every run
        for (int i = 0; i < numHashes; i++) {
            seedsA[i] = random.nextInt();
            seedsB[i] = random.nextInt();
        }
    }

    // For each of several independent hash functions, keeps only the
    // minimum hash value seen across every shingle, producing one compact
    // signature that approximates the document's full shingle set.
    public long[] computeSignature(Set<String> shingles) {
        long[] signature = new long[seedsA.length];
        Arrays.fill(signature, Long.MAX_VALUE);
        for (String shingle : shingles) {
            int baseHash = shingle.hashCode();
            for (int i = 0; i < seedsA.length; i++) {
                long hashed = ((long) seedsA[i] * baseHash + seedsB[i]) & 0x7fffffffL;
                signature[i] = Math.min(signature[i], hashed);
            }
        }
        return signature;
    }
}

// Groups articles into buckets by bands of their MinHash signature, so a
// new article only needs comparing against whatever few other articles
// already share at least one of its bands.
class LshIndex {
    private final int bandSize;
    private final Map<String, List<String>> bucketToArticleIds = new HashMap<>();

    public LshIndex(int bandSize) {
        this.bandSize = bandSize;
    }

    public void index(String articleId, long[] signature) {
        for (String bucketKey : bucketKeysFor(signature)) {
            bucketToArticleIds.computeIfAbsent(bucketKey, k -> new ArrayList<>()).add(articleId);
        }
    }

    // Returns every other article sharing at least one band with this
    // signature, a small candidate set rather than the entire corpus.
    public Set<String> findCandidates(long[] signature) {
        Set<String> candidates = new HashSet<>();
        for (String bucketKey : bucketKeysFor(signature)) {
            candidates.addAll(bucketToArticleIds.getOrDefault(bucketKey, Collections.emptyList()));
        }
        return candidates;
    }

    private List<String> bucketKeysFor(long[] signature) {
        List<String> keys = new ArrayList<>();
        for (int i = 0; i < signature.length; i += bandSize) {
            int end = Math.min(i + bandSize, signature.length);
            keys.add(i + "-" + Arrays.toString(Arrays.copyOfRange(signature, i, end)));
        }
        return keys;
    }
}

public class Main {
    public static void main(String[] args) {
        // Two different outlets covering the exact same product launch, lightly reworded.
        String articleA = "Apple unveiled its new iPhone today at a special event in Cupertino "
            + "featuring an improved camera and longer battery life";
        String articleB = "Apple unveiled its new iPhone today at a special event in Cupertino "
            + "with an improved camera and longer battery life";
        // A genuinely unrelated story.
        String articleC = "Scientists announced a breakthrough in fusion energy research that "
            + "could pave the way for cleaner power generation";

        int shingleSize = 3;
        int numHashes = 20;
        int bandSize = 4;
        long seed = 42L; // fixed seed, so this demo's output is identical on every run

        MinHasher minHasher = new MinHasher(numHashes, seed);
        LshIndex lshIndex = new LshIndex(bandSize);

        Set<String> shinglesA = Shingler.shingle(articleA, shingleSize);
        Set<String> shinglesB = Shingler.shingle(articleB, shingleSize);
        Set<String> shinglesC = Shingler.shingle(articleC, shingleSize);

        long[] signatureA = minHasher.computeSignature(shinglesA);
        long[] signatureB = minHasher.computeSignature(shinglesB);
        long[] signatureC = minHasher.computeSignature(shinglesC);

        lshIndex.index("article-A", signatureA);

        Set<String> candidatesForB = lshIndex.findCandidates(signatureB);
        System.out.println("Candidates found for article B (near duplicate of A): " + candidatesForB);
        System.out.println("Article B correctly flags article A as a likely duplicate: " + candidatesForB.contains("article-A"));

        Set<String> candidatesForC = lshIndex.findCandidates(signatureC);
        System.out.println("Candidates found for article C (unrelated story): " + candidatesForC);
        System.out.println("Article C correctly finds no relation to article A: " + candidatesForC.isEmpty());

        Set<String> intersection = new HashSet<>(shinglesA);
        intersection.retainAll(shinglesB);
        Set<String> union = new HashSet<>(shinglesA);
        union.addAll(shinglesB);
        double trueJaccard = (double) intersection.size() / union.size();
        System.out.println("True Jaccard similarity between A and B: " + trueJaccard);
    }
}
```

---

## Deliverables Recap

- Architecture: isolated per-source polling feeding a queued pipeline through normalization and MinHash-and-LSH-based deduplication into a story store, ranked and cached for reads.
- Capacity: tens of thousands of sources, a few million articles ingested daily, and the stark gap between billions of daily comparisons under a naive approach versus a small, bounded candidate set per article under LSH.
- The core technique: MinHash signatures and Locality Sensitive Hashing, worked through with a real, genuinely functional implementation.
- Database: individual articles as the source of truth, with a derived Story aggregate carrying a denormalized source count for fast ranking.
- End-to-end workflows: ingestion-and-deduplication and feed reads, both traced as sequence diagrams.
- Consistency: eventual clustering consistency, a brief window as an unmerged duplicate is an accepted trade for ingestion speed.
- Trade-offs: exact all-pairs comparison versus MinHash and LSH versus naive exact-text matching, compared directly on comparison cost, accuracy, and where each breaks down.
