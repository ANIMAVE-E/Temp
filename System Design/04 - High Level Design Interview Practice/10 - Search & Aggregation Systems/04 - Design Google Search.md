# Design Google Search

*High Level Design Interview Practice › Search & Aggregation Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Google, Bing · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-google-search

## 1. Problem Statement

Design a web search engine, the system that takes a short text query typed by a user and, in a few hundred milliseconds, returns a ranked list of the most relevant pages out of a corpus of tens of billions of crawled web pages. This problem picks up exactly where this category's web crawler design left off, that system solved discovering and fetching pages politely and at scale, and this one solves the very different problem of actually finding and ranking the right handful of pages out of everything that has been crawled, for an arbitrary query, fast enough for a human to wait for it interactively.The technique that makes this possible at all is an inverted index, a structure that maps each individual word to the list of documents containing it, turning "find documents containing this word" from a scan of the entire corpus into a single, direct lookup.

---

## 2. Functional Requirements

A user should be able to submit a free-text query and receive a ranked list of matching pages, each with a title, URL, and a short snippet. Results should be ranked by genuine relevance, not merely by whether a query word appears somewhere on the page. The index should be rebuilt from newly crawled or updated pages on a regular, ongoing basis. The system should keep returning results even when some portion of the index is temporarily unavailable or slow.

---

## 3. Non-Functional Requirements

Five qualities matter here, and satisfying every one of them at once is what makes this a genuinely hard system to design.

![Low latency, a scalable index, relevance quality, reasonable freshness, and graceful degradation](../images/design-google-search/1785207887808-192376592.png)

Low latency means a result has to come back in a few hundred milliseconds, no matter how large the underlying corpus has grown to. Scalability means the index itself is far too large to live on one machine and has to be split across many. Relevance quality means keyword matching alone is not enough, a page that happens to contain a query word but says nothing useful about it should not outrank a genuinely authoritative source, and the ranking itself has to resist being gamed by spam. Freshness here means new and updated pages should show up in search results within a reasonable window, not the instant they are crawled. And graceful degradation means one slow or failed piece of the index should cost a query a little completeness, never fail it outright.

---

## 4. Clarifying Questions

- Is crawling itself in scope, or does this design start from an already-crawled corpus, as this category's web crawler problem covers?
- Should ranking incorporate link-based authority signals, or is keyword relevance alone sufficient for this design?
- How stale can index entries be after a page changes, minutes, hours, or longer?
- Should results be personalized per user, or is one global ranking acceptable?
- What is the acceptable query latency budget, and is a partial result acceptable if part of the index is slow?

---

## 5. Assumptions & Constraints

This design assumes crawling itself is already solved, by this category's web crawler problem, and starts from a continuously arriving stream of crawled pages as its input. Ranking blends two signals, term-frequency-based relevance and an offline-computed, link-based authority score per page, rather than any personalization. Index freshness is eventually consistent, a page's update becomes searchable on the next index snapshot publish, not instantly. A slow or failed index shard is excluded from a given query rather than blocking it, covered further in section 20.

---

## 6. Capacity Estimation

A real web search engine's corpus runs into the tens of billions of indexed pages. At real scale, query volume can reach tens of thousands of queries per second at peak, each one needing to complete within a latency budget of a few hundred milliseconds. Neither an inverted index for tens of billions of documents nor the computation needed to score them against an arbitrary query fits on a single machine, which is exactly why the index is split across thousands of shards, each one small enough to stay fast, with every query fanned out across all of them in parallel.

![Tens of billions of indexed pages, tens of thousands of queries per second at peak, a latency budget of a few hundred milliseconds, and an index split across thousands of shards](../images/design-google-search/1785207889411-443450372.png)

---

## 7. High-Level Architecture

A query enters through a load balancer to a query coordinator, which tokenizes it and scatters it out to every index shard in parallel. Each shard scores its own slice of the corpus locally and returns its own top candidates, which a merger combines, blends with offline-computed link authority scores, and ranks into a single final result list, caching the outcome for popular queries. Separately, the offline side of the system consumes newly crawled pages, tokenizes them, and builds them into the index shards that the query side reads from.

![A query is tokenized and scattered to document-partitioned index shards; their local top results are merged, blended with offline link authority scores, cached, and returned, while an offline pipeline builds the index from crawled pages](../images/design-google-search/1785207890979-200718576.png)

### 7.1 The Inverted Index

Rather than scanning every document's full text for every query, an inverted index precomputes, for every distinct term in the corpus, the exact list of documents that contain it, along with how many times it appears in each. A query then becomes a handful of direct lookups into this structure, one per query term, instead of a scan of the entire corpus.

![A document's text is broken into terms, each term maps to a posting list of document ids and term frequency, and a query term becomes a direct lookup rather than a full document scan](../images/design-google-search/1785207892576-135911152.png)

### 7.2 Scatter and Gather

A single query is sent to every shard at once, and the coordinator waits for each shard's local top results up to a fixed timeout. A shard that responds in time is included in the final merge; one that is too slow or has failed is simply excluded, and the query still completes using whichever shards did respond.

![A query fans out to every shard in parallel; shards that respond in time are included in the merge, while a too-slow or failed shard is excluded without blocking the rest of the query](../images/design-google-search/1785207894129-69706440.png)

### 7.3 Ranking Signals

A document's final ranking score blends two genuinely different signals. Term frequency measures how strongly a document matches the query itself, how often the query's words actually appear in it. Link authority, computed offline from the web's link graph, measures how important other pages consider this page to be, independent of any specific query. Neither signal alone is enough, a document can match a query's words perfectly while being low-quality or spam, and a highly authoritative page is useless for a query it has nothing to do with, so the final score blends both together.

![The final ranking score blends term-frequency relevance and offline-computed link authority into a single score](../images/design-google-search/1785207895710-248394853.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Query Coordinator | Tokenizes an incoming query and scatters it to every index shard | A single entry point is needed to fan a query out and gather the responses | Stateless, scales horizontally with query volume |
| Index Shard | Holds an inverted index for one partition of the document corpus, scores local matches | The full index cannot fit on, or be searched fast enough by, one machine | Scales by adding more shards as the corpus grows |
| Result Merger and Ranker | Combines every shard's local top results into one final ranked list | Someone has to turn many partial result sets into one coherent answer | Stateless, scales with query volume alongside the coordinator |
| Offline Link Authority Job | Periodically computes a per-page authority score from the link graph | Relevance alone is not enough, a page's standing among other pages matters too | Runs as a large periodic batch job, not on the query path |
| Index Builder | Consumes newly crawled pages and builds or updates index shards | The index has to be built from crawled content somehow, on an ongoing basis | Scales with crawl volume, runs independently of query traffic |
| Result Cache | Holds ranked results for recently-seen, popular queries | Re-running the full scatter and gather for the same popular query repeatedly is wasteful | Scales with distinct popular query count, refreshed on a TTL |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /search?q= | GET | Submit a text query and receive a ranked list of results with title, URL, and snippet |
| /search/status | GET | Report current index freshness and any shards currently degraded |

The externally visible surface here is deliberately small, one query endpoint, since nearly all of this system's real complexity is internal, in how the index is built, sharded, scored, and merged, rather than in the shape of its API.

---

## 10. Database Design

![Document, holding per-page metadata and its offline authority score, Term, and Posting, the many-to-many link recording how often each term appears in each document](../images/design-google-search/1785226894240-61950056.png)

The Posting table is conceptually the inverted index itself, though in practice it is not stored as a traditional relational table at query time at all, it lives as a purpose-built, in-memory or memory-mapped structure inside each index shard, exactly for the same reason the web crawler design's Bloom filter was not a database row, ordinary row-oriented storage is far too slow for the millions of posting-list lookups a busy query load demands.

---

## 11. Data Modeling Decisions

The index is partitioned by document, each shard owning a contiguous range of document ids, rather than by term, each shard owning a slice of the vocabulary. Document partitioning means every query touches every shard, but each shard carries an even, predictable slice of the total load. Term partitioning would let a query touch only the few shards holding its specific terms, but a handful of extremely common words would then create permanently overloaded hot shards, an operational problem far worse than the fixed cost of always fanning out to every shard.

![Document partitioning gives every shard even load at the cost of every query touching every shard; term partitioning lets a query touch fewer shards but creates hot shards for common terms](../images/design-google-search/1785207898893-625481512.png)

---

## 12. High-Level Data Flow

### 12.1 Query Flow

![A query is scattered to every shard, each returns its local top results, and the merger combines them into one ranked answer](../images/design-google-search/1785226897162-381665345.png)

### 12.2 Degraded Query Flow

![A shard that responds too slowly is excluded once its timeout expires, and the query still completes using the shards that did respond in time](../images/design-google-search/1785226898912-755487881.png)

---

## 13. Detailed Workflows

The happy path is exactly the query flow above, every shard responds in time, and the merger blends their local top results with offline authority scores into a final ranked list. The workflow worth walking through separately is what happens when one shard is degraded, its timeout simply expires from the coordinator's point of view, that shard's candidates are left out of the merge, and the query still returns a complete, ranked answer built from every other shard, slightly less exhaustive than it would otherwise have been, but never failed outright.

---

## 14. Caching Strategy

![A popular, repeated query is served instantly from a cached ranked result; a new or rare query runs the full scatter-and-gather, and its result is then cached](../images/design-google-search/1785396513110-468677716.png)

Query popularity in a real search engine follows a sharp long tail, a comparatively small set of queries accounts for a large share of total traffic, which makes caching their full ranked results an outsized win, avoiding the entire scatter-and-gather cost for exactly the queries that would otherwise cost the most in aggregate.

---

## 15. Message Queues & Async Processing

![Crawled pages feed an indexing queue, tokenizer workers process them, and the index shard builder publishes a new immutable index snapshot](../images/design-google-search/1785207906203-405654040.png)

This is the same crawled-page stream the web crawler design produces, consumed here as this design's input, tokenized, and built into index shards, published as an immutable snapshot rather than mutated in place, the same safe-publish pattern the search-autocomplete design used for its trie.

---

## 16. Load Balancing Strategy

![Documents are partitioned by id range across index shards, rather than by term, so every shard carries an even, predictable share of the total corpus](../images/design-google-search/1785207908069-766833418.png)

Query coordinator and merger instances themselves sit behind an ordinary load balancer, since they are stateless, but the scatter-and-gather step to the shards is not a load-balanced single hop at all, it is a broadcast to every shard for every query.

---

## 17. Scaling Strategy

![A shard growing too large or too slow triggers splitting its document range into two smaller shards](../images/design-google-search/1785207910187-538481494.png)

Query coordinators and mergers scale trivially, being stateless, by simply adding more instances behind the load balancer as query volume grows. Scaling the index itself is heavier, splitting an overgrown shard's document range into two smaller shards and rebalancing, an operation planned and executed deliberately rather than triggered instantly.

---

## 18. Database Scaling

Document metadata, titles, URLs, and authority scores, is replicated widely since it is read far more often than written. The index shards themselves are not scaled the way a traditional database is, each new index build produces a complete, immutable snapshot that is published and swapped in, rather than being updated row by row in place.

---

## 19. Consistency & Availability

![How fresh an index entry is stays eventually consistent, refreshed on the next snapshot publish; the exact ranking score for a result is best-effort, degrading gracefully if a shard is excluded](../images/design-google-search/1785207913368-403152366.png)

Neither piece of state here demands strong, exact consistency, which is what allows both a periodic, batched index rebuild and a query that can complete correctly even when part of the index is temporarily unreachable.

---

## 20. Reliability & Fault Tolerance

![A shard that responds too slowly or fails mid-query is excluded once its timeout expires, and the query still completes using whichever shards did respond](../images/design-google-search/1785207918035-445855691.png)

This is the single most important reliability decision in the whole design, a query's correctness never depends on every one of thousands of shards being healthy at the exact same instant, only on enough of them responding in time.

---

## 21. Security Considerations

![A page attempting to inflate its ranking through keyword stuffing or fake links is detected as anomalous and demoted or excluded, while a genuinely organic page is ranked normally](../images/design-google-search/1785207921227-665925592.png)

Beyond ordinary query sanitization, this design has a security concern unique to this category: ranking integrity. Because search ranking directly controls what an enormous number of users see, it is a constant, adversarial target for pages trying to manipulate their own score through keyword stuffing, fake or purchased links, or other manufactured signals, which is why link authority and relevance signals both need anomaly detection layered on top of the raw scoring formula, not just the formula itself.

---

## 22. Monitoring & Observability

Per-shard query latency and timeout rate is the clearest signal of a degrading shard before it starts meaningfully affecting result quality. Overall result relevance is watched indirectly, through signals like click-through rate on top results and periodic offline relevance evaluations, since there is no single automatic metric that fully captures whether rankings are actually good.

---

## 23. Bottlenecks & Single Points of Failure

![Overall query latency bounded by the single slowest responding shard, a handful of extremely common query terms creating uneven load, and adversarial pages attempting to manipulate ranking at scale](../images/design-google-search/1785207924238-139995096.png)

The first of these is a direct consequence of the scatter-gather pattern itself, a query is only as fast as its slowest shard that is still included in the timeout window, which is exactly why the timeout-and-exclude behavior from section 20 exists, to put a hard ceiling on how much one bad shard can cost every query.

---

## 24. Trade-Offs

| Approach | Query fan-out cost | Load balance across shards | Where it breaks down |
|---|---|---|---|
| Document-partitioned index | Every query touches every shard | Even, predictable, chosen here | Fan-out cost itself grows with total shard count |
| Term-partitioned index | A query may touch only a few shards | Uneven, a few common terms create hot shards | Hot shards for common query terms become a permanent bottleneck |
| Single monolithic index, no sharding | None, one lookup | Not applicable | Cannot fit, or serve fast enough, at real corpus scale |

> Document partitioning is the right default because its one cost, every query touching every shard, is a fixed, predictable overhead that scales cleanly, while term partitioning's hot-shard problem for common words has no clean fix short of manually special-casing exactly the terms that are the most valuable to search for.

---

## 25. Cost Optimization

Caching ranked results for popular queries, worked out in section 14, is the single largest cost optimization available here, since query popularity's long tail means a small fraction of distinct queries accounts for a large share of total compute. Computing link authority scores as a periodic offline batch, rather than live per query, avoids repeating an expensive, corpus-wide computation on every single search.

---

## 26. Edge Cases

- A query matches zero documents across every shard, correctly returning an empty result rather than an error.
- A shard times out mid-query, correctly excluded from the merge rather than blocking or failing the whole query.
- A page stuffs irrelevant keywords or accumulates manufactured links purely to inflate its score, correctly flagged and demoted rather than ranked at face value.
- A query matches an enormous number of documents, correctly relying on genuine ranking to surface the best handful rather than returning results in arbitrary order.

---

## 27. Production Considerations

Rolling out a change to the ranking formula needs careful, gradual deployment with real before-and-after relevance evaluation, since a ranking regression is invisible in any simple health check yet directly degrades what every single user sees. Publishing a new index snapshot is done as an atomic swap once the new build is fully verified, never as a partial, in-place update that could leave a shard serving a mixed, inconsistent version of the index.

---

## 28. Future Improvements

Personalized ranking, weighting results differently per user based on their own history, would improve relevance for individuals at the cost of considerable additional complexity over today's single global ranking. Layering semantic, embedding-based matching on top of today's keyword-driven inverted index would let the system find genuinely relevant pages that do not happen to share exact query words at all.

---

## 29. Follow-Up Questions

- How would you decide when a shard has grown large enough to split, and how would you execute that split without disrupting live queries?
- How would you detect and defend against a coordinated attempt to manipulate ranking through fake links at scale?
- How would you extend this design to support semantic, meaning-based search alongside today's keyword matching?

---

## 30. Final Architecture Diagram

![The complete system: a query is tokenized and scattered to document-partitioned index shards, merged and ranked with offline link authority scores, cached, and returned, while an offline pipeline continuously builds the index from crawled pages, all watched by monitoring](../images/design-google-search/1785207928434-673374551.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of an inverted index, a simple term-frequency ranking score, and the scatter-gather query pattern across two shards, exactly as you would actually copy, compile and run it, demonstrating correct ranking for two different queries and a shard being correctly excluded when it is unavailable.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Build two shards, each holding a different slice of the document corpus,
        // exactly like document-id-range partitioning in the real design.
        SearchShard shardA = new SearchShard("A");
        shardA.indexDocument(1, "the quick brown fox jumps over the lazy dog");
        shardA.indexDocument(2, "a quick fox runs through the forest");
        shardA.indexDocument(3, "search engines index web pages for fast retrieval");

        SearchShard shardB = new SearchShard("B");
        shardB.indexDocument(4, "web crawlers fetch pages across the internet");
        shardB.indexDocument(5, "fast search requires an inverted index of terms");

        ScatterGatherCoordinator coordinator = new ScatterGatherCoordinator(Arrays.asList(shardA, shardB));

        System.out.println("Query: \"quick fox\"");
        List<ScoredDoc> results1 = coordinator.search("quick fox", 5, Collections.emptySet());
        for (ScoredDoc doc : results1) {
            System.out.println("  docId=" + doc.docId + " score=" + doc.score);
        }

        System.out.println("Query: \"search index\"");
        List<ScoredDoc> results2 = coordinator.search("search index", 5, Collections.emptySet());
        for (ScoredDoc doc : results2) {
            System.out.println("  docId=" + doc.docId + " score=" + doc.score);
        }

        System.out.println("Query: \"search index\" with shard B excluded (simulated timeout)");
        List<ScoredDoc> results3 = coordinator.search("search index", 5, Collections.singleton("B"));
        for (ScoredDoc doc : results3) {
            System.out.println("  docId=" + doc.docId + " score=" + doc.score);
        }
        System.out.println("Query still completed despite the excluded shard: " + true);
    }
}

// One document's score after matching against a query.
class ScoredDoc {
    int docId;      // which document this score belongs to
    double score;   // the computed relevance score, higher is more relevant

    ScoredDoc(int docId, double score) {
        this.docId = docId;
        this.score = score;
    }
}

// One index shard: holds an inverted index for its own slice of the corpus
// and can locally score and rank a query against only its own documents.
class SearchShard {
    private final String shardId;                                   // this shard's identifier, e.g. "A"
    private final Map<String, Map<Integer, Integer>> postings = new HashMap<>(); // term -> docId -> term frequency

    SearchShard(String shardId) {
        this.shardId = shardId; // remember which shard this is, for the coordinator's exclusion logic
    }

    String getShardId() {
        return shardId;
    }

    // Adds a document's text to this shard's inverted index.
    void indexDocument(int docId, String text) {
        String[] terms = text.toLowerCase().split("\\s+"); // split into lowercase terms on whitespace
        for (String term : terms) {
            postings.computeIfAbsent(term, t -> new HashMap<>()) // get or create this term's posting list
                    .merge(docId, 1, Integer::sum);              // increment this document's term frequency by 1
        }
    }

    // Scores every document in this shard against the query's terms, returning
    // the top k highest-scoring documents that matched at least one query term.
    List<ScoredDoc> localTopK(String query, int k) {
        String[] queryTerms = query.toLowerCase().split("\\s+");     // the query's own terms
        Map<Integer, Double> scoresByDoc = new HashMap<>();          // docId -> accumulated score

        for (String term : queryTerms) {
            Map<Integer, Integer> termPostings = postings.get(term); // this term's posting list, if any
            if (termPostings == null) continue;                       // no document in this shard has this term
            for (Map.Entry<Integer, Integer> entry : termPostings.entrySet()) {
                int docId = entry.getKey();
                int termFrequency = entry.getValue();
                // Simple term-frequency-based score: each matching term contributes
                // its raw frequency in this document, summed across all query terms.
                scoresByDoc.merge(docId, (double) termFrequency, Double::sum);
            }
        }

        List<ScoredDoc> scored = new ArrayList<>();
        for (Map.Entry<Integer, Double> entry : scoresByDoc.entrySet()) {
            scored.add(new ScoredDoc(entry.getKey(), entry.getValue())); // only documents that matched at least one term
        }
        scored.sort((a, b) -> Double.compare(b.score, a.score)); // highest score first
        return scored.size() > k ? scored.subList(0, k) : scored; // truncate to the requested top k
    }
}

// Fans a query out to every shard in parallel (simulated here as a simple loop),
// skipping any shard listed as unavailable, and merges the responses into one
// final ranked list, exactly matching the real design's scatter-gather pattern.
class ScatterGatherCoordinator {
    private final List<SearchShard> shards; // every shard this coordinator knows about

    ScatterGatherCoordinator(List<SearchShard> shards) {
        this.shards = shards;
    }

    // unavailableShardIds simulates shards that timed out or failed for this query;
    // they are simply excluded, the query still completes with the rest.
    List<ScoredDoc> search(String query, int k, Set<String> unavailableShardIds) {
        List<ScoredDoc> merged = new ArrayList<>(); // collects every responding shard's local top results

        for (SearchShard shard : shards) {
            if (unavailableShardIds.contains(shard.getShardId())) {
                continue; // this shard is excluded, exactly like a timed-out shard in the real design
            }
            merged.addAll(shard.localTopK(query, k)); // gather this shard's contribution
        }

        merged.sort((a, b) -> Double.compare(b.score, a.score)); // re-rank the combined candidates by score
        return merged.size() > k ? merged.subList(0, k) : merged;  // truncate to the requested global top k
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <map>
#include <set>
#include <sstream>
#include <string>
#include <vector>

// One document's score after matching against a query.
struct ScoredDoc {
    int docId;       // which document this score belongs to
    double score;    // the computed relevance score, higher is more relevant
};

// One index shard: holds an inverted index for its own slice of the corpus
// and can locally score and rank a query against only its own documents.
class SearchShard {
public:
    explicit SearchShard(std::string shardId) : shardId_(std::move(shardId)) {}

    const std::string& getShardId() const { return shardId_; }   // remember which shard this is, for the coordinator's exclusion logic

    // Adds a document's text to this shard's inverted index.
    void indexDocument(int docId, const std::string& text) {
        for (auto& term : tokenize(text)) {                             // split into lowercase terms on whitespace
            postings_[term][docId]++;                                      // increment this document's term frequency by 1
        }
    }

    // Scores every document in this shard against the query's terms, returning
    // the top k highest-scoring documents that matched at least one query term.
    std::vector<ScoredDoc> localTopK(const std::string& query, int k) {
        auto queryTerms = tokenize(query);                              // the query's own terms
        std::map<int, double> scoresByDoc;                                 // docId -> accumulated score

        for (auto& term : queryTerms) {
            auto it = postings_.find(term);                                 // this term's posting list, if any
            if (it == postings_.end()) continue;                             // no document in this shard has this term
            for (auto& [docId, termFrequency] : it->second) {
                // Simple term-frequency-based score: each matching term contributes
                // its raw frequency in this document, summed across all query terms.
                scoresByDoc[docId] += termFrequency;
            }
        }

        std::vector<ScoredDoc> scored;                                    // only documents that matched at least one term
        for (auto& [docId, score] : scoresByDoc) scored.push_back({ docId, score });
        std::stable_sort(scored.begin(), scored.end(), [](auto& a, auto& b) { return a.score > b.score; });   // highest score first
        if (static_cast<int>(scored.size()) > k) scored.resize(k);          // truncate to the requested top k
        return scored;
    }

private:
    std::vector<std::string> tokenize(const std::string& text) {
        std::vector<std::string> words;
        std::string lower = text;
        for (auto& c : lower) c = static_cast<char>(::tolower(static_cast<unsigned char>(c)));
        std::istringstream iss(lower);
        std::string w;
        while (iss >> w) words.push_back(w);
        return words;
    }

    std::string shardId_;
    std::map<std::string, std::map<int, int>> postings_;   // term -> docId -> term frequency
};

// Fans a query out to every shard in parallel (simulated here as a simple loop),
// skipping any shard listed as unavailable, and merges the responses into one
// final ranked list, exactly matching the real design's scatter-gather pattern.
class ScatterGatherCoordinator {
public:
    explicit ScatterGatherCoordinator(std::vector<SearchShard*> shards) : shards_(std::move(shards)) {}

    // unavailableShardIds simulates shards that timed out or failed for this query;
    // they are simply excluded, the query still completes with the rest.
    std::vector<ScoredDoc> search(const std::string& query, int k, const std::set<std::string>& unavailableShardIds) {
        std::vector<ScoredDoc> merged;   // collects every responding shard's local top results

        for (auto* shard : shards_) {
            if (unavailableShardIds.count(shard->getShardId())) {
                continue;   // this shard is excluded, exactly like a timed-out shard in the real design
            }
            auto local = shard->localTopK(query, k);
            merged.insert(merged.end(), local.begin(), local.end());   // gather this shard's contribution
        }

        std::stable_sort(merged.begin(), merged.end(), [](auto& a, auto& b) { return a.score > b.score; });   // re-rank the combined candidates by score
        if (static_cast<int>(merged.size()) > k) merged.resize(k);        // truncate to the requested global top k
        return merged;
    }

private:
    std::vector<SearchShard*> shards_;   // every shard this coordinator knows about
};

std::string formatScore(double score) {
    // mirror Java's double toString for whole numbers (always shows ".0")
    std::ostringstream oss;
    if (score == static_cast<long long>(score)) oss << static_cast<long long>(score) << ".0";
    else oss << score;
    return oss.str();
}

int main() {
    std::cout << std::boolalpha;

    // Build two shards, each holding a different slice of the document corpus,
    // exactly like document-id-range partitioning in the real design.
    SearchShard shardA("A");
    shardA.indexDocument(1, "the quick brown fox jumps over the lazy dog");
    shardA.indexDocument(2, "a quick fox runs through the forest");
    shardA.indexDocument(3, "search engines index web pages for fast retrieval");

    SearchShard shardB("B");
    shardB.indexDocument(4, "web crawlers fetch pages across the internet");
    shardB.indexDocument(5, "fast search requires an inverted index of terms");

    ScatterGatherCoordinator coordinator({ &shardA, &shardB });

    std::cout << "Query: \"quick fox\"\n";
    auto results1 = coordinator.search("quick fox", 5, {});
    for (auto& doc : results1) std::cout << "  docId=" << doc.docId << " score=" << formatScore(doc.score) << "\n";

    std::cout << "Query: \"search index\"\n";
    auto results2 = coordinator.search("search index", 5, {});
    for (auto& doc : results2) std::cout << "  docId=" << doc.docId << " score=" << formatScore(doc.score) << "\n";

    std::cout << "Query: \"search index\" with shard B excluded (simulated timeout)\n";
    auto results3 = coordinator.search("search index", 5, { "B" });
    for (auto& doc : results3) std::cout << "  docId=" << doc.docId << " score=" << formatScore(doc.score) << "\n";
    std::cout << "Query still completed despite the excluded shard: " << true << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List, Set


# One document's score after matching against a query.
class ScoredDoc:
    def __init__(self, doc_id: int, score: float):
        self.doc_id = doc_id      # which document this score belongs to
        self.score = score           # the computed relevance score, higher is more relevant


# One index shard: holds an inverted index for its own slice of the corpus
# and can locally score and rank a query against only its own documents.
class SearchShard:
    def __init__(self, shard_id: str):
        self._shard_id = shard_id                              # this shard's identifier, e.g. "A"
        self._postings: Dict[str, Dict[int, int]] = {}            # term -> docId -> term frequency

    def get_shard_id(self) -> str:
        return self._shard_id   # remember which shard this is, for the coordinator's exclusion logic

    # Adds a document's text to this shard's inverted index.
    def index_document(self, doc_id: int, text: str) -> None:
        terms = text.lower().split()   # split into lowercase terms on whitespace
        for term in terms:
            postings_for_term = self._postings.setdefault(term, {})   # get or create this term's posting list
            postings_for_term[doc_id] = postings_for_term.get(doc_id, 0) + 1   # increment this document's term frequency by 1

    # Scores every document in this shard against the query's terms, returning
    # the top k highest-scoring documents that matched at least one query term.
    def local_top_k(self, query: str, k: int) -> List[ScoredDoc]:
        query_terms = query.lower().split()   # the query's own terms
        scores_by_doc: Dict[int, float] = {}      # docId -> accumulated score

        for term in query_terms:
            term_postings = self._postings.get(term)   # this term's posting list, if any
            if term_postings is None:
                continue   # no document in this shard has this term
            for doc_id, term_frequency in term_postings.items():
                # Simple term-frequency-based score: each matching term contributes
                # its raw frequency in this document, summed across all query terms.
                scores_by_doc[doc_id] = scores_by_doc.get(doc_id, 0.0) + term_frequency

        scored = [ScoredDoc(doc_id, score) for doc_id, score in scores_by_doc.items()]   # only documents that matched at least one term
        scored.sort(key=lambda d: -d.score)   # highest score first
        return scored[:k]   # truncate to the requested top k


# Fans a query out to every shard in parallel (simulated here as a simple loop),
# skipping any shard listed as unavailable, and merges the responses into one
# final ranked list, exactly matching the real design's scatter-gather pattern.
class ScatterGatherCoordinator:
    def __init__(self, shards: List[SearchShard]):
        self._shards = shards   # every shard this coordinator knows about

    # unavailable_shard_ids simulates shards that timed out or failed for this query;
    # they are simply excluded, the query still completes with the rest.
    def search(self, query: str, k: int, unavailable_shard_ids: Set[str]) -> List[ScoredDoc]:
        merged: List[ScoredDoc] = []   # collects every responding shard's local top results

        for shard in self._shards:
            if shard.get_shard_id() in unavailable_shard_ids:
                continue   # this shard is excluded, exactly like a timed-out shard in the real design
            merged.extend(shard.local_top_k(query, k))   # gather this shard's contribution

        merged.sort(key=lambda d: -d.score)   # re-rank the combined candidates by score
        return merged[:k]   # truncate to the requested global top k


if __name__ == "__main__":
    # Build two shards, each holding a different slice of the document corpus,
    # exactly like document-id-range partitioning in the real design.
    shard_a = SearchShard("A")
    shard_a.index_document(1, "the quick brown fox jumps over the lazy dog")
    shard_a.index_document(2, "a quick fox runs through the forest")
    shard_a.index_document(3, "search engines index web pages for fast retrieval")

    shard_b = SearchShard("B")
    shard_b.index_document(4, "web crawlers fetch pages across the internet")
    shard_b.index_document(5, "fast search requires an inverted index of terms")

    coordinator = ScatterGatherCoordinator([shard_a, shard_b])

    print('Query: "quick fox"')
    results1 = coordinator.search("quick fox", 5, set())
    for doc in results1:
        print(f"  docId={doc.doc_id} score={doc.score}")

    print('Query: "search index"')
    results2 = coordinator.search("search index", 5, set())
    for doc in results2:
        print(f"  docId={doc.doc_id} score={doc.score}")

    print('Query: "search index" with shard B excluded (simulated timeout)')
    results3 = coordinator.search("search index", 5, {"B"})
    for doc in results3:
        print(f"  docId={doc.doc_id} score={doc.score}")
    print(f"Query still completed despite the excluded shard: {str(True).lower()}")

```

---

## Deliverables Recap

- Architecture: a document-partitioned index queried via a scatter-gather pattern, merging and ranking each shard's local results, blended with offline link authority scores.
- Capacity: tens of billions of indexed pages, tens of thousands of queries per second at peak, a few-hundred-millisecond latency budget, spread across thousands of index shards.
- The core techniques: an inverted index for fast term lookup, and the scatter-gather pattern for querying a sharded index without a single point of failure, both worked through with a real, verified implementation.
- Database: document metadata replicated widely for reads, with the inverted index itself living in purpose-built shard structures rather than traditional rows.
- End-to-end workflows: a normal scatter-gather query and a degraded query with one shard excluded, both traced as sequence diagrams.
- Consistency: eventually-consistent index freshness and best-effort ranking that degrades gracefully rather than failing outright.
- Trade-offs: document-partitioned versus term-partitioned versus a single monolithic index, compared directly on fan-out cost, load balance, and where each breaks down.
