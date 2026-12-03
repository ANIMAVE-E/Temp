# Design Search Autocomplete

*High Level Design Interview Practice › Search & Aggregation Systems*

Difficulty: **Medium** · Asked: **High** · Companies: Google, Amazon, Flipkart · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-search-autocomplete

## 1. Problem Statement

Design the autocomplete, or typeahead, feature underneath a search box, the small dropdown of suggestions that appears and updates with every single keystroke as someone types. This looks deceptively simple, but it hides a genuinely interesting constraint: it has to be fast enough that it feels instant on every keystroke, not just on the final, completed search, and the suggestions it offers need to be ranked by what people actually search for, not just by what strings happen to exist somewhere in a dictionary.The idea that makes this fast is doing almost all of the hard work ahead of time, offline, rather than at request time. Every node in a trie of known query prefixes has its own top suggestions precomputed and cached directly on that node, so answering a live request is nothing more than walking down to the right node and reading off what is already sitting there.

---

## 2. Functional Requirements

Given a prefix a user has typed so far, the system should return a small number of the most relevant completions, ranked by how often people actually search for them. Rankings should reflect real, recent search activity rather than a static, unchanging list. The system should handle prefixes ranging from a single character up to a full phrase gracefully.

---

## 3. Non-Functional Requirements

Five qualities matter, and the first two are really what define this whole problem.

![Extremely low latency, very high read throughput, relevant ranking, acceptable staleness, and high availability](../images/design-search-autocomplete/1785229516235-749309657.png)

Latency has to stay well under a hundred milliseconds, since anything slower feels laggy on every single keystroke, not just occasionally. Throughput is enormous compared to actual searches, since a single five-letter query fires five separate autocomplete requests, one per keystroke, before the user ever presses enter. Rankings need to genuinely reflect what people search for, a suggestion nobody ever actually searches is worse than useless. And critically, this system can tolerate rankings that are a few minutes stale without anyone noticing or caring, which is a much looser freshness bar than almost anything else in this document, and it is exactly what makes the architecture in section 7 so much simpler than a live-updating system would need to be.

---

## 4. Clarifying Questions

- Should suggestions be personalized per user, or is one global ranking shared by everyone acceptable as a starting point?
- Is typo tolerance, correcting or fuzzy-matching a misspelled prefix, in scope for this design?
- How quickly does a newly trending search term need to start appearing in suggestions, within minutes, or is next-day acceptable?
- Should suggestions ever include full multi-word phrases, or only single-word completions?
- Is there a need to filter suggestions for offensive content or accidental personal information that leaked into search logs?

---

## 5. Assumptions & Constraints

This design targets a single, global ranking rather than per-user personalization, with personalization noted as a future layer in section 28. Typo tolerance is treated as a stretch feature, not core to this version. Rankings are rebuilt on a periodic, offline schedule, every few minutes rather than instantly on every single search, which this design leans into deliberately rather than fighting. Suggestions are filtered for policy-violating content and accidental personal information as part of the same offline rebuild process, before they are ever exposed live.

---

## 6. Capacity Estimation

The known universe of distinct query strings, unlike the unbounded item universe in the trending topics problem, is comparatively bounded, tens of millions of distinct queries people have actually searched for historically. The number that actually dominates traffic is keystrokes, not completed searches: a single five-letter query generates five separate autocomplete requests along the way, which is why total request volume can run into the hundreds of thousands per second at peak even though the number of genuinely completed searches is a fraction of that.

![Tens of millions of distinct known query strings, a single five-letter search firing five separate autocomplete requests, and hundreds of thousands of autocomplete requests per second at peak](../images/design-search-autocomplete/1785229518168-858798473.png)

---

## 7. High-Level Architecture

Live traffic and ranking updates run on two entirely separate paths that barely interact. A user's keystrokes hit an autocomplete API, which queries one of several identical, read-only trie replicas, each holding the exact same in-memory trie built from the most recent offline rebuild. Separately, an offline pipeline continuously aggregates raw search logs into query frequency counts, periodically rebuilds the entire trie from scratch with those updated counts, and publishes the result as an immutable snapshot that every replica reloads on its own schedule.

![Live queries hit read-only trie replicas built from periodic snapshots; a separate offline pipeline aggregates search logs, rebuilds the trie, and publishes fresh snapshots for replicas to reload](../images/design-search-autocomplete/1785229519923-956558772.png)

### 7.1 A Trie With Precomputed Top Suggestions

The trie itself is an ordinary prefix tree, one node per character along a path from the root. What makes it fast enough for this problem is that every node additionally caches its own top handful of completions, precomputed once during the offline rebuild, rather than being computed by walking every descendant of that node on each live request.

![Each node along the path for a prefix like "how" caches its own precomputed top five completions, so a live query is answered by a single lookup, not a live traversal of every matching word](../images/design-search-autocomplete/1785396013933-415454883.png)

### 7.2 The Offline Rebuild Pipeline

This pipeline is where all of the actual computational work happens, entirely disconnected from the latency-sensitive live query path. Raw search logs are aggregated into counts, the whole trie is rebuilt with those updated counts, and every node's cached top suggestions are recomputed as part of that same rebuild.

![Raw search logs are aggregated into frequency counts, which drive a full trie rebuild recomputing every node's cached suggestions, ending in a fresh, immutable published snapshot](../images/design-search-autocomplete/1785396014488-844790447.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Autocomplete API | Accepts a prefix, queries a trie replica, returns suggestions | A stateless, latency-sensitive front door for every keystroke | Scales horizontally with request volume |
| Trie Read Replica | Holds an identical, read-only copy of the current trie in memory | Answering a query is just a lookup against already-computed data | Scales horizontally, every replica is interchangeable |
| Frequency Aggregator | Batches raw search logs into query frequency counts | Ranking needs real search activity, not a static dictionary | Runs on a fixed schedule, independent of live query volume |
| Trie Builder | Rebuilds the entire trie and recomputes every node's cached top suggestions | This is where all the ranking computation actually happens, offline | Runs periodically, its cost does not affect live query latency at all |
| Trie Snapshot Store | Holds the published, immutable output of each rebuild | Replicas need a durable place to load a fresh trie from | Scales with snapshot size and rebuild frequency, both modest |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /autocomplete | GET | Given a prefix query parameter, return the current top suggestions |

This is deliberately close to the smallest possible API surface in this entire document, one endpoint, because almost all of the genuine complexity in this problem lives in the offline pipeline, not in what a client actually calls.

---

## 10. Database Design

![SearchLog as the raw input, QueryFrequency as the aggregated result the trie is built from, and TrieSnapshot recording each published build](../images/design-search-autocomplete/1785229524516-132270464.png)

SearchLog and QueryFrequency exist purely to feed the offline rebuild pipeline, neither is ever queried directly by a live autocomplete request, which only ever talks to an in-memory trie replica.

---

## 11. Data Modeling Decisions

The decision to precompute each trie node's top suggestions during the offline build, rather than computing them on the fly per request, is the single choice that makes this whole system's latency numbers possible. Computing a prefix's top completions live would mean walking every word beneath that node on every single keystroke, for every user, which simply does not fit inside a hundred-millisecond budget at the request volumes in section 6.

---

## 12. High-Level Data Flow

### 12.1 Live Query Flow

![A typed prefix is looked up directly against a trie replica, which returns that exact node's already-cached top suggestions](../images/design-search-autocomplete/1785229526057-905835478.png)

### 12.2 Offline Rebuild Flow

![Search logs feed a frequency aggregator, which drives a full trie rebuild recomputing every cached suggestion, ending in a freshly published snapshot](../images/design-search-autocomplete/1785229527573-710677082.png)

---

## 13. Detailed Workflows

The happy path is exactly the live query flow above, a single lookup against already-computed data. The workflow worth walking through separately is what happens to a genuinely new, previously unseen query as it grows in popularity over time. The first time anyone searches it, it does not exist in the trie at all, since the trie only reflects what existed as of the last rebuild. As more people search it, it accumulates frequency in the search logs, and at the next scheduled rebuild it enters the trie for the first time, potentially already ranked fairly high if its early volume was substantial, all without requiring any special-cased "new term" handling anywhere in the live query path.

---

## 14. Caching Strategy

![A prefix that has a corresponding trie node returns its already-cached suggestions instantly; a prefix nobody has ever searched simply returns no suggestions](../images/design-search-autocomplete/1785229529271-810688331.png)

In a real sense, the entire trie is a cache, every single value it can return was computed ahead of time, and a live query never triggers any computation beyond a simple tree walk. The most heavily hit, extremely short prefixes, single letters especially, are also good candidates for an additional edge cache layer in front of the trie replicas entirely, since their result sets barely change between rebuilds.

---

## 15. Message Queues & Async Processing

![Completed searches flow into a log stream, consumed on a schedule by a batch frequency aggregator that feeds the trie builder](../images/design-search-autocomplete/1785229531006-368922966.png)

Nothing on this async path ever touches the live query path, a search log arriving late or a rebuild taking a few extra minutes has zero effect on how fast an in-flight autocomplete request is answered.

---

## 16. Load Balancing Strategy

![Every trie replica is an interchangeable, read-only copy, so a request can be routed to any healthy one at all](../images/design-search-autocomplete/1785229532526-38732361.png)

This is about as simple as load balancing gets in this whole project, since there is no write path to protect or any single authoritative instance to route around, every replica is equally valid to answer any request.

---

## 17. Scaling Strategy

![Read QPS approaching current replica capacity triggers adding another identical, read-only replica](../images/design-search-autocomplete/1785396014902-765103959.png)

Scaling this system is almost entirely about scaling the read path, since the offline rebuild pipeline's cost is fixed and modest regardless of how much live query traffic exists.

---

## 18. Database Scaling

Search logs are naturally high-volume and append-only, and scale the way any large, time-ordered log does, partitioned by time. QueryFrequency, the aggregated result, stays comparatively small and bounded by the number of distinct queries people actually search for, which is a far smaller number than raw log volume.

---

## 19. Consistency & Availability

![Serving a suggestion is always instantly available; which suggestions are ranked highest reflects activity as of the last rebuild, a staleness window of a few minutes being entirely acceptable](../images/design-search-autocomplete/1785229535450-172790895.png)

This is a looser freshness bar than almost anything else covered in this document, and leaning into that looseness on purpose is exactly what keeps the live query path so simple, there is no coordination, no single writer, no replication lag to reason about at request time at all, since every replica already holds a complete, self-consistent snapshot.

---

## 20. Reliability & Fault Tolerance

![A crashed trie replica simply reloads the latest published snapshot on restart, returning to serving results identical to every other replica](../images/design-search-autocomplete/1785229536889-79595929.png)

This is a genuinely simpler failure story than the primary-failover scenarios elsewhere in this document, since there is no single authoritative writer anywhere in the live path to fail over at all, only interchangeable, stateless-from-a-write-perspective read replicas.

---

## 21. Security Considerations

![A candidate suggestion containing personal information or policy-violating content is excluded entirely during the offline build; everything else is included normally](../images/design-search-autocomplete/1785396015188-219606906.png)

This is a genuinely autocomplete-specific privacy concern worth naming directly: raw search logs can accidentally contain things like partial account numbers, addresses, or other personal information someone typed into the search box by mistake, and suggesting that back to a completely different user would be a serious privacy failure, which is exactly why this filtering happens during the offline build, before anything ever reaches a live trie.

---

## 22. Monitoring & Observability

Query latency is the metric that matters most day to day, since this feature's entire value proposition depends on staying fast. Rebuild pipeline lag, how far behind the live trie is from the very latest search activity, is the other critical one, since a stalled pipeline silently means every trie replica is serving increasingly stale rankings without any obvious live error to alert on.

---

## 23. Bottlenecks & Single Points of Failure

![The rebuild pipeline falling behind during unusually heavy search volume, an extremely common short prefix having a huge number of matching completions to rank well, and a sudden new trend not yet reflected because the last rebuild predates it](../images/design-search-autocomplete/1785229540974-782878808.png)

None of these are single points of failure in the traditional sense, since the live query path keeps serving perfectly good, if slightly stale, results even while any of them is happening, which is exactly the payoff of decoupling ranking freshness from query availability as thoroughly as this design does.

---

## 24. Trade-Offs

| Approach | Query latency | Freshness | Where it breaks down |
|---|---|---|---|
| Precomputed top-K per trie node, rebuilt offline | Extremely fast, a single lookup | A few minutes stale, by design | A feature genuinely needing sub-minute ranking freshness |
| Compute top-K live, on every request, by scanning matching entries | Slow for common, high-fanout prefixes | Always perfectly fresh | Any request volume beyond a small scale, given the per-request scan cost |
| A general purpose search index with a completion suggester | Fast, comparable to a dedicated trie | Configurable, but adds real infrastructure complexity | Simpler use cases where a dedicated trie would be lighter weight |

> The precomputed trie is the right default here because query latency and read scalability matter far more for this feature than sub-minute ranking freshness, exactly the trade-off this system's non-functional requirements call for.

---

## 25. Cost Optimization

Because the trie is entirely read-only between rebuilds, replica instances can be comparatively small and numerous rather than large and few, since there is no write coordination overhead to amortize across bigger machines. Tuning rebuild frequency to what the product genuinely needs, rather than rebuilding far more often than users would ever notice, keeps the offline pipeline's compute cost proportional to actual value rather than an arbitrarily tight schedule.

---

## 26. Edge Cases

- A prefix has never been searched by anyone, correctly returning an empty suggestion list rather than an error.
- An extremely long, unusual input string is typed, which the trie handles the same as any other prefix, simply returning no suggestions once it walks off the end of any known path.
- A brand-new term goes viral between rebuilds, meaning it will not appear in suggestions until the next scheduled rebuild picks it up, an accepted trade-off given this system's freshness bar.
- Two completions have identical search frequency, requiring a deterministic tie-break, such as alphabetical order, so the displayed order never flickers between requests.

---

## 27. Production Considerations

Rolling out a new trie snapshot should validate the rebuild's output against basic sanity checks, such as a minimum expected node count, before replicas are allowed to load it, since a broken or partial rebuild silently loading into production would degrade every single autocomplete request at once. Replica reloads should be staggered rather than simultaneous, so a bad snapshot is caught by monitoring after affecting only a fraction of traffic rather than all of it immediately.

---

## 28. Future Improvements

Personalized suggestions, blending a user's own search history on top of the global ranking, is the most natural next layer once this global baseline is solid. Typo tolerance, matching a prefix even with a small edit distance from what was actually typed, would meaningfully improve the experience for a real fraction of users, at the cost of a noticeably more complex lookup than a plain trie walk.

---

## 29. Follow-Up Questions

- How would you add typo tolerance without giving up the plain trie's fast, simple lookup?
- How would you layer personalized suggestions on top of this global baseline without duplicating the entire trie per user?
- How would you shorten the staleness window meaningfully if the product suddenly needed near-real-time trending suggestions instead?

---

## 30. Final Architecture Diagram

![The complete system: live queries hit interchangeable trie read replicas, while an entirely separate offline pipeline aggregates search logs, rebuilds the trie, and publishes fresh snapshots for replicas to reload, all watched by monitoring](../images/design-search-autocomplete/1785229542437-722562046.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable trie implementation with precomputed, cached top suggestions per node, exactly as you would actually copy, compile and run it, demonstrating different prefixes correctly returning different, frequency-ranked suggestion lists.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        AutocompleteTrie trie = new AutocompleteTrie(3); // cache the top 3 suggestions per node

        // Build the trie from a set of known queries and their aggregated search frequencies.
        trie.insertQuery("how to code", 100);
        trie.insertQuery("hot dog recipe", 95);
        trie.insertQuery("how are you", 90);
        trie.insertQuery("how to cook", 80);
        trie.insertQuery("how to draw", 60);
        trie.insertQuery("how to dance", 40);

        System.out.println("Suggestions for 'h': " + trie.getSuggestions("h"));
        System.out.println("Suggestions for 'ho': " + trie.getSuggestions("ho"));
        System.out.println("Suggestions for 'how': " + trie.getSuggestions("how"));
        System.out.println("Suggestions for 'hot': " + trie.getSuggestions("hot"));
        System.out.println("Suggestions for 'xyz' (never searched): " + trie.getSuggestions("xyz"));

        List<String> hSuggestions = trie.getSuggestions("h");
        List<String> howSuggestions = trie.getSuggestions("how");
        System.out.println("Top suggestion for 'how' is the highest frequency match: " + howSuggestions.get(0).equals("how to code"));
        System.out.println("'hot dog recipe' appears for the broader prefix 'h': " + hSuggestions.contains("hot dog recipe"));
        System.out.println("'hot dog recipe' correctly excluded once the prefix narrows to 'how': " + !howSuggestions.contains("hot dog recipe"));
    }
}

// One node in the trie, caching its own precomputed top suggestions
// so a live query never needs to traverse its descendants.
class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();       // one child per next character
    List<String> cachedTopSuggestions = new ArrayList<>();         // this node's precomputed top completions
}

// A prefix tree built offline from query frequency data, answering live
// lookups by returning a node's already-computed top suggestions.
class AutocompleteTrie {
    private final TrieNode root = new TrieNode();                          // the empty-prefix starting point
    private final int topK;                                                   // how many suggestions to cache per node
    private final Map<String, Long> queryFrequencies = new HashMap<>();          // query text -> its aggregated frequency

    public AutocompleteTrie(int topK) {
        this.topK = topK; // store how many suggestions each node should cache
    }

    // Called during the offline build, once per known query and its
    // aggregated frequency, inserting it along every prefix of itself.
    public void insertQuery(String query, long frequency) {
        queryFrequencies.put(query, frequency); // remember this query's frequency for ranking
        TrieNode current = root;                   // start walking from the root
        for (char c : query.toCharArray()) {
            current = current.children.computeIfAbsent(c, ch -> new TrieNode()); // create the path as needed
            considerForTopK(current, query, frequency);                             // this node might need to cache this query
        }
    }

    // Keeps a node's cached suggestions sorted by frequency descending,
    // trimmed to the configured top K, recomputed fully during each build.
    private void considerForTopK(TrieNode node, String query, long frequency) {
        if (!node.cachedTopSuggestions.contains(query)) {
            node.cachedTopSuggestions.add(query); // only add once per node, even if inserted multiple times
        }
        node.cachedTopSuggestions.sort((a, b) -> Long.compare(frequencyOf(b), frequencyOf(a))); // highest frequency first
        if (node.cachedTopSuggestions.size() > topK) {
            node.cachedTopSuggestions = new ArrayList<>(node.cachedTopSuggestions.subList(0, topK)); // trim to top K
        }
    }

    private long frequencyOf(String query) {
        return queryFrequencies.getOrDefault(query, 0L); // this query's known frequency, zero if somehow unknown
    }

    // Called live, on every keystroke, walking down to the node for this
    // exact prefix and returning whatever is already cached there.
    public List<String> getSuggestions(String prefix) {
        TrieNode current = root;                    // start walking from the root
        for (char c : prefix.toCharArray()) {
            current = current.children.get(c);          // follow this character's path
            if (current == null) {
                return Collections.emptyList(); // this prefix has never been searched
            }
        }
        return current.cachedTopSuggestions; // already precomputed, no work left to do
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <map>
#include <string>
#include <vector>

// One node in the trie, caching its own precomputed top suggestions
// so a live query never needs to traverse its descendants.
struct TrieNode {
    std::map<char, TrieNode*> children;              // one child per next character
    std::vector<std::string> cachedTopSuggestions;      // this node's precomputed top completions
};

std::string formatList(const std::vector<std::string>& items) {
    std::string s = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i) s += ", ";
        s += items[i];
    }
    s += "]";
    return s;
}

// A prefix tree built offline from query frequency data, answering live
// lookups by returning a node's already-computed top suggestions.
class AutocompleteTrie {
public:
    explicit AutocompleteTrie(int topK) : root_(new TrieNode()), topK_(topK) {}

    // Called during the offline build, once per known query and its
    // aggregated frequency, inserting it along every prefix of itself.
    void insertQuery(const std::string& query, long frequency) {
        queryFrequencies_[query] = frequency;   // remember this query's frequency for ranking
        TrieNode* current = root_;                 // start walking from the root
        for (char c : query) {
            if (current->children.find(c) == current->children.end()) {
                current->children[c] = new TrieNode();   // create the path as needed
            }
            current = current->children[c];
            considerForTopK(current, query);            // this node might need to cache this query
        }
    }

    // Called live, on every keystroke, walking down to the node for this
    // exact prefix and returning whatever is already cached there.
    std::vector<std::string> getSuggestions(const std::string& prefix) {
        TrieNode* current = root_;                  // start walking from the root
        for (char c : prefix) {
            auto it = current->children.find(c);       // follow this character's path
            if (it == current->children.end()) {
                return {};   // this prefix has never been searched
            }
            current = it->second;
        }
        return current->cachedTopSuggestions;   // already precomputed, no work left to do
    }

private:
    // Keeps a node's cached suggestions sorted by frequency descending,
    // trimmed to the configured top K, recomputed fully during each build.
    void considerForTopK(TrieNode* node, const std::string& query) {
        if (std::find(node->cachedTopSuggestions.begin(), node->cachedTopSuggestions.end(), query)
            == node->cachedTopSuggestions.end()) {
            node->cachedTopSuggestions.push_back(query);   // only add once per node, even if inserted multiple times
        }
        std::stable_sort(node->cachedTopSuggestions.begin(), node->cachedTopSuggestions.end(),
                          [this](const std::string& a, const std::string& b) { return frequencyOf(a) > frequencyOf(b); });   // highest frequency first
        if (static_cast<int>(node->cachedTopSuggestions.size()) > topK_) {
            node->cachedTopSuggestions.resize(topK_);   // trim to top K
        }
    }

    long frequencyOf(const std::string& query) {
        auto it = queryFrequencies_.find(query);
        return it != queryFrequencies_.end() ? it->second : 0;   // this query's known frequency, zero if somehow unknown
    }

    TrieNode* root_;                                  // the empty-prefix starting point
    int topK_;                                            // how many suggestions to cache per node
    std::map<std::string, long> queryFrequencies_;            // query text -> its aggregated frequency
};

int main() {
    std::cout << std::boolalpha;
    AutocompleteTrie trie(3);   // cache the top 3 suggestions per node

    // Build the trie from a set of known queries and their aggregated search frequencies.
    trie.insertQuery("how to code", 100);
    trie.insertQuery("hot dog recipe", 95);
    trie.insertQuery("how are you", 90);
    trie.insertQuery("how to cook", 80);
    trie.insertQuery("how to draw", 60);
    trie.insertQuery("how to dance", 40);

    std::cout << "Suggestions for 'h': " << formatList(trie.getSuggestions("h")) << "\n";
    std::cout << "Suggestions for 'ho': " << formatList(trie.getSuggestions("ho")) << "\n";
    std::cout << "Suggestions for 'how': " << formatList(trie.getSuggestions("how")) << "\n";
    std::cout << "Suggestions for 'hot': " << formatList(trie.getSuggestions("hot")) << "\n";
    std::cout << "Suggestions for 'xyz' (never searched): " << formatList(trie.getSuggestions("xyz")) << "\n";

    auto hSuggestions = trie.getSuggestions("h");
    auto howSuggestions = trie.getSuggestions("how");
    std::cout << "Top suggestion for 'how' is the highest frequency match: " << (howSuggestions[0] == "how to code") << "\n";
    bool hContains = std::find(hSuggestions.begin(), hSuggestions.end(), "hot dog recipe") != hSuggestions.end();
    std::cout << "'hot dog recipe' appears for the broader prefix 'h': " << hContains << "\n";
    bool howContains = std::find(howSuggestions.begin(), howSuggestions.end(), "hot dog recipe") != howSuggestions.end();
    std::cout << "'hot dog recipe' correctly excluded once the prefix narrows to 'how': " << !howContains << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List, Optional


# One node in the trie, caching its own precomputed top suggestions
# so a live query never needs to traverse its descendants.
class TrieNode:
    def __init__(self):
        self.children: Dict[str, "TrieNode"] = {}         # one child per next character
        self.cached_top_suggestions: List[str] = []          # this node's precomputed top completions


def _format_list(items: List[str]) -> str:
    return "[" + ", ".join(items) + "]"


# A prefix tree built offline from query frequency data, answering live
# lookups by returning a node's already-computed top suggestions.
class AutocompleteTrie:
    def __init__(self, top_k: int):
        self._root = TrieNode()                                   # the empty-prefix starting point
        self._top_k = top_k                                          # how many suggestions to cache per node
        self._query_frequencies: Dict[str, int] = {}                    # query text -> its aggregated frequency

    # Called during the offline build, once per known query and its
    # aggregated frequency, inserting it along every prefix of itself.
    def insert_query(self, query: str, frequency: int) -> None:
        self._query_frequencies[query] = frequency   # remember this query's frequency for ranking
        current = self._root                            # start walking from the root
        for c in query:
            if c not in current.children:
                current.children[c] = TrieNode()   # create the path as needed
            current = current.children[c]
            self._consider_for_top_k(current, query)   # this node might need to cache this query

    # Keeps a node's cached suggestions sorted by frequency descending,
    # trimmed to the configured top K, recomputed fully during each build.
    def _consider_for_top_k(self, node: TrieNode, query: str) -> None:
        if query not in node.cached_top_suggestions:
            node.cached_top_suggestions.append(query)   # only add once per node, even if inserted multiple times
        node.cached_top_suggestions.sort(key=lambda q: -self._frequency_of(q))   # highest frequency first
        if len(node.cached_top_suggestions) > self._top_k:
            node.cached_top_suggestions = node.cached_top_suggestions[: self._top_k]   # trim to top K

    def _frequency_of(self, query: str) -> int:
        return self._query_frequencies.get(query, 0)   # this query's known frequency, zero if somehow unknown

    # Called live, on every keystroke, walking down to the node for this
    # exact prefix and returning whatever is already cached there.
    def get_suggestions(self, prefix: str) -> List[str]:
        current: Optional[TrieNode] = self._root   # start walking from the root
        for c in prefix:
            current = current.children.get(c)          # follow this character's path
            if current is None:
                return []   # this prefix has never been searched
        return current.cached_top_suggestions   # already precomputed, no work left to do


if __name__ == "__main__":
    trie = AutocompleteTrie(3)   # cache the top 3 suggestions per node

    # Build the trie from a set of known queries and their aggregated search frequencies.
    trie.insert_query("how to code", 100)
    trie.insert_query("hot dog recipe", 95)
    trie.insert_query("how are you", 90)
    trie.insert_query("how to cook", 80)
    trie.insert_query("how to draw", 60)
    trie.insert_query("how to dance", 40)

    print(f"Suggestions for 'h': {_format_list(trie.get_suggestions('h'))}")
    print(f"Suggestions for 'ho': {_format_list(trie.get_suggestions('ho'))}")
    print(f"Suggestions for 'how': {_format_list(trie.get_suggestions('how'))}")
    print(f"Suggestions for 'hot': {_format_list(trie.get_suggestions('hot'))}")
    print(f"Suggestions for 'xyz' (never searched): {_format_list(trie.get_suggestions('xyz'))}")

    h_suggestions = trie.get_suggestions("h")
    how_suggestions = trie.get_suggestions("how")
    top_is_highest = str(how_suggestions[0] == "how to code").lower()
    print(f"Top suggestion for 'how' is the highest frequency match: {top_is_highest}")
    print(f"'hot dog recipe' appears for the broader prefix 'h': {str('hot dog recipe' in h_suggestions).lower()}")
    print(f"'hot dog recipe' correctly excluded once the prefix narrows to 'how': {str('hot dog recipe' not in how_suggestions).lower()}")

```

```java
import java.util.*;

// One node in the trie, caching its own precomputed top suggestions
// so a live query never needs to traverse its descendants.
class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();       // one child per next character
    List<String> cachedTopSuggestions = new ArrayList<>();         // this node's precomputed top completions
}

// A prefix tree built offline from query frequency data, answering live
// lookups by returning a node's already-computed top suggestions.
class AutocompleteTrie {
    private final TrieNode root = new TrieNode();                          // the empty-prefix starting point
    private final int topK;                                                   // how many suggestions to cache per node
    private final Map<String, Long> queryFrequencies = new HashMap<>();          // query text -> its aggregated frequency

    public AutocompleteTrie(int topK) {
        this.topK = topK; // store how many suggestions each node should cache
    }

    // Called during the offline build, once per known query and its
    // aggregated frequency, inserting it along every prefix of itself.
    public void insertQuery(String query, long frequency) {
        queryFrequencies.put(query, frequency); // remember this query's frequency for ranking
        TrieNode current = root;                   // start walking from the root
        for (char c : query.toCharArray()) {
            current = current.children.computeIfAbsent(c, ch -> new TrieNode()); // create the path as needed
            considerForTopK(current, query, frequency);                             // this node might need to cache this query
        }
    }

    // Keeps a node's cached suggestions sorted by frequency descending,
    // trimmed to the configured top K, recomputed fully during each build.
    private void considerForTopK(TrieNode node, String query, long frequency) {
        if (!node.cachedTopSuggestions.contains(query)) {
            node.cachedTopSuggestions.add(query); // only add once per node, even if inserted multiple times
        }
        node.cachedTopSuggestions.sort((a, b) -> Long.compare(frequencyOf(b), frequencyOf(a))); // highest frequency first
        if (node.cachedTopSuggestions.size() > topK) {
            node.cachedTopSuggestions = new ArrayList<>(node.cachedTopSuggestions.subList(0, topK)); // trim to top K
        }
    }

    private long frequencyOf(String query) {
        return queryFrequencies.getOrDefault(query, 0L); // this query's known frequency, zero if somehow unknown
    }

    // Called live, on every keystroke, walking down to the node for this
    // exact prefix and returning whatever is already cached there.
    public List<String> getSuggestions(String prefix) {
        TrieNode current = root;                    // start walking from the root
        for (char c : prefix.toCharArray()) {
            current = current.children.get(c);          // follow this character's path
            if (current == null) {
                return Collections.emptyList(); // this prefix has never been searched
            }
        }
        return current.cachedTopSuggestions; // already precomputed, no work left to do
    }
}

public class Main {
    public static void main(String[] args) {
        AutocompleteTrie trie = new AutocompleteTrie(3); // cache the top 3 suggestions per node

        // Build the trie from a set of known queries and their aggregated search frequencies.
        trie.insertQuery("how to code", 100);
        trie.insertQuery("hot dog recipe", 95);
        trie.insertQuery("how are you", 90);
        trie.insertQuery("how to cook", 80);
        trie.insertQuery("how to draw", 60);
        trie.insertQuery("how to dance", 40);

        System.out.println("Suggestions for 'h': " + trie.getSuggestions("h"));
        System.out.println("Suggestions for 'ho': " + trie.getSuggestions("ho"));
        System.out.println("Suggestions for 'how': " + trie.getSuggestions("how"));
        System.out.println("Suggestions for 'hot': " + trie.getSuggestions("hot"));
        System.out.println("Suggestions for 'xyz' (never searched): " + trie.getSuggestions("xyz"));

        List<String> hSuggestions = trie.getSuggestions("h");
        List<String> howSuggestions = trie.getSuggestions("how");
        System.out.println("Top suggestion for 'how' is the highest frequency match: " + howSuggestions.get(0).equals("how to code"));
        System.out.println("'hot dog recipe' appears for the broader prefix 'h': " + hSuggestions.contains("hot dog recipe"));
        System.out.println("'hot dog recipe' correctly excluded once the prefix narrows to 'how': " + !howSuggestions.contains("hot dog recipe"));
    }
}
```

---

## Deliverables Recap

- Architecture: a completely separate live query path and offline rebuild pipeline, connected only through periodically published, immutable trie snapshots.
- Capacity: tens of millions of distinct known queries, hundreds of thousands of autocomplete requests per second at peak, driven mostly by per-keystroke volume rather than completed searches.
- The core technique: a trie with precomputed, cached top suggestions per node, eliminating any live computation from the request path entirely.
- Database: raw search logs feeding an aggregated frequency table that exists purely to drive the offline rebuild, never queried directly by a live request.
- End-to-end workflows: the live query lookup and the offline rebuild pipeline, both traced as sequence diagrams.
- Consistency: a deliberately loose freshness bar, rankings a few minutes stale are completely acceptable, which is exactly what keeps the live path simple and fast.
- Trade-offs: precomputed trie versus live per-request computation versus a general purpose search index, compared directly on latency, freshness, and where each breaks down.
