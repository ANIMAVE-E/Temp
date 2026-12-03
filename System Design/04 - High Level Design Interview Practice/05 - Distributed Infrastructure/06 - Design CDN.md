# Design CDN

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Medium** · Asked: **High** · Companies: Cloudflare, Amazon, Akamai · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-cdn

## 1. Problem Statement

Design a content delivery network, the system that serves static and semi-static content, images, videos, scripts, and pages, from locations physically close to viewers all over the world, rather than from one distant origin server for every single request. This project already has dedicated designs for a distributed cache and a key-value store, and a CDN reuses similar caching ideas at a genuinely different scale and shape: a multi-tier hierarchy spanning edge locations, regional caches, and an origin, plus the hard problem of invalidating stale content across that entire hierarchy quickly and reliably once it actually changes.

![A request cascades from edge to regional to origin only as far as it needs to on a miss, filling every tier it passed through on the way back so future requests hit closer to the viewer](../images/design-cdn/1785230035626-307099160.png)

The two techniques that make this both fast and correct are cascading multi-tier cache fill, a miss at the edge checks the regional tier before ever reaching origin, and purge propagation, an explicit invalidation broadcast that reaches every tier and node that might be holding stale content once it actually changes at the source.

---

## 2. Functional Requirements

A viewer requesting content should be served from the closest available cache tier that already has it. A cache miss at the edge should check a regional tier before falling all the way back to origin. When content changes at the origin, previously cached copies across every tier should be invalidated so subsequent requests fetch the updated version. Different content types should be able to have different caching freshness rules.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the third is the genuinely hard coordination problem this design centers on.

![Low latency close to every viewer, dramatically reduced origin load, timely and reliable invalidation, massive fan-out from a small number of origins, and content integrity at the edge](../images/design-cdn/1785230037357-785714378.png)

Low latency close to every viewer means content should be served from somewhere physically nearby, not one distant origin regardless of where a viewer actually is. Dramatically reduced origin load means an origin server should never see anywhere close to the platform's full request volume, the caching hierarchy exists specifically to absorb that. Timely, reliable invalidation means updated content must not stay stale at the edge for an unacceptably long time once it actually changes. Massive fan-out from a small number of origins means a comparatively tiny origin footprint can genuinely serve an enormous, globally distributed audience. And content integrity at the edge means a compromised edge node must never be able to silently serve tampered content as if it were genuine.

---

## 4. Clarifying Questions

- Should invalidation rely primarily on explicit purge broadcasts, or on versioned, cache-busting URLs that make purging largely unnecessary?
- Is edge server selection, routing a viewer to their physically nearest POP, itself in scope in depth, or can this design assume the same location-based routing used elsewhere in this project?
- What is the expected cache hit ratio target at the edge tier, and how does that shape acceptable origin load?
- Should different content types be allowed meaningfully different freshness and TTL policies, or is one uniform policy sufficient?
- Is content integrity verification, detecting a compromised or tampered edge response, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes edge-to-viewer routing reuses the same location-based approach this project's other designs use, and focuses instead on what is genuinely new here, the multi-tier cache hierarchy and its invalidation. Both TTL-based expiry and explicit purge broadcasts are assumed supported, TTL for ordinary, gradual freshness needs, explicit purge for content that must be invalidated promptly and reliably once changed. Content integrity verification at the edge is assumed in scope, treating a corrupted or tampered cached copy as equivalent to a genuine cache miss.

---

## 6. Capacity Estimation

A platform at real scale might serve millions of content requests per second across a globally distributed footprint of edge locations, backed by a comparatively tiny number of actual origin servers. The overwhelming majority of requests are expected to be served entirely from edge or regional caches, with origin traffic representing only a small fraction of total volume. Purge events happen far less often than reads, but still need to propagate reliably to every node that might be holding the now-stale content.

![Millions of content requests per second across a global footprint, a comparatively tiny number of actual origin servers, the overwhelming majority of requests served entirely from cache, and comparatively rare but reliability-critical purge events](../images/design-cdn/1785230038972-752044472.png)

---

## 7. High-Level Architecture

A viewer's request reaches their nearest edge POP first; a miss there checks a shared regional cache tier before ever reaching the origin, filling every tier it passed through on the way back. When content changes at the origin, a purge service broadcasts an invalidation to the regional tier and every edge node that might be holding the now-stale copy.

![A request cascades from the nearest edge POP through a shared regional tier to origin only as far as it needs to, while a purge service broadcasts invalidations across the hierarchy whenever origin content changes](../images/design-cdn/1785230040559-624182175.png)

### 7.1 Cascading Multi-Tier Fill

A miss at the edge does not go straight to origin, it first checks the regional tier, which may already have the content from an earlier request by an entirely different edge node in the same region. Only a miss at both tiers actually reaches origin, and that response fills both the regional and edge tiers on its way back.

![An edge miss checks the regional tier before ever reaching origin, and an origin fetch fills both the regional and edge tiers on the way back](../images/design-cdn/1785230042171-21673006.png)

### 7.2 Cross-Edge Sharing Through The Regional Tier

Because the regional tier is shared across every edge node in that region, one edge node's original fetch from origin directly benefits every other nearby edge node's later request for the same content, letting them hit the regional tier instead of each independently going all the way back to origin.

![One edge node's origin fetch fills the shared regional tier, letting a different edge node in the same region later hit regional directly, without ever touching origin itself](../images/design-cdn/1785230043772-422046180.png)

### 7.3 Purge Propagation

When origin content changes, a purge event for that content's key is broadcast to the regional tier and every edge node that might be caching it, so the very next request for that content anywhere in the hierarchy correctly misses and refetches the updated version.

![A purge event for an updated piece of content is broadcast across the regional tier and every edge node that might hold it, ensuring the next request anywhere fetches the fresh version](../images/design-cdn/1785396016792-445436240.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Edge POP | Serves content directly to nearby viewers from its own local cache | The closest possible point to an actual viewer | Scales by adding more POPs in more locations |
| Regional Cache Tier | A shared cache layer serving a whole region's edge nodes on a miss | Absorbs cross-edge-node cache misses before they ever reach origin | Scales per region, shared across that region's edge nodes |
| Origin Server | The authoritative source of truth for all content | Every cache tier ultimately defers to this for genuinely fresh content | Scales modestly, protected by the caching hierarchy in front of it |
| Purge Service | Broadcasts an invalidation for a content key across every relevant tier | Keeps updated content from staying stale at the edge for too long | Scales with purge event volume |
| Content Integrity Verification | Confirms a cached response has not been tampered with before serving it | A compromised edge must never silently serve altered content as genuine | Runs per served request, lightweight verification |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /content/:key | GET | Fetch a piece of content, served from the nearest available cache tier |
| /purge/:key | POST | Invalidate a content key across the regional tier and every relevant edge node |

The content-fetch endpoint is identical from a client's point of view regardless of which tier actually ends up serving it, the entire multi-tier cascade is invisible outside the CDN's own internal request path.

---

## 10. Database Design

![Content tracking when it was last updated at origin, CacheEntry recording a specific cached copy's tier, node, and TTL, and PurgeEvent recording each invalidation issued](../images/design-cdn/1785230046889-751271090.png)

CacheEntry's own tier and nodeId columns are what let the purge service and monitoring both reason precisely about exactly where a stale copy of a given piece of content might still be sitting at any given moment.

---

## 11. Data Modeling Decisions

Cache entries are modeled per tier and per node, rather than as one flat, undifferentiated cache, since the cascading fill and purge propagation logic both genuinely depend on knowing which specific tier and node a copy lives at. Content that rarely changes is modeled with long TTLs and often versioned URLs, making purge broadcasts largely unnecessary for it, while frequently-updated content relies on shorter TTLs and explicit purges instead.

---

## 12. High-Level Data Flow

### 12.1 Cascading Fill Flow

![A request misses at the edge, misses at regional, fetches from origin, and fills both tiers on the way back](../images/design-cdn/1785230048447-438514315.png)

### 12.2 Purge Flow

![An origin content update triggers a purge broadcast across the regional tier and every relevant edge node, so the next request anywhere refetches fresh content](../images/design-cdn/1785230049993-996405638.png)

---

## 13. Detailed Workflows

The happy path is the cascading fill flow above, a full miss cascading exactly once through regional to origin, filling both tiers so future requests, from any edge node in that region, hit closer to the viewer. The workflow worth walking through separately is a second, different edge node in the very same region requesting that same content shortly after, it never touches origin at all, its own miss at the edge is satisfied directly by the regional tier the first node's earlier fetch already filled, which is exactly the cross-edge sharing this hierarchy is built to provide.

---

## 14. Caching Strategy

![Rarely-changing content, often versioned, gets a long TTL and is cached aggressively; frequently-updated content gets a short TTL and is revalidated often](../images/design-cdn/1785230051574-791330489.png)

Choosing TTL per content type, rather than one platform-wide default, is what lets a static, versioned asset be cached for a very long time with no invalidation cost at all, while a frequently-changing page still stays reasonably fresh without needing an explicit purge for every single update.

---

## 15. Message Queues & Async Processing

![A purge request is queued and fanned out by workers to every regional and edge node that might be holding the affected content](../images/design-cdn/1785230053122-684193922.png)

Queuing purge fan-out is what lets a single invalidation request reliably reach a potentially enormous number of geographically distributed nodes without the request that issued it having to wait synchronously on every single one of them.

---

## 16. Load Balancing Strategy

![An incoming request is routed to whichever edge POP is physically closest to the viewer](../images/design-cdn/1785396017182-749784712.png)

This is the same location-based routing idea this project's other designs use, applied here to selecting an edge POP rather than a service instance or a delivery partner, physical proximity is what actually drives the latency benefit a CDN exists to provide.

---

## 17. Scaling Strategy

![Origin request volume climbing higher than expected, or a declining cache hit ratio, triggers adding regional cache capacity or investigating the cause directly](../images/design-cdn/1785396017183-102391567.png)

Because the entire point of the hierarchy is absorbing load before it reaches origin, the real scaling signal to watch is hit ratio and origin load, not raw edge request volume alone, a healthy CDN scales primarily by adding more edge and regional capacity, rarely by scaling origin itself.

---

## 18. Database Scaling

The regional cache tier is partitioned by region and sized to hold that region's own working set of popular content. Origin storage itself scales the ordinary way a large, authoritative content store does, since the caching hierarchy in front of it is specifically what keeps its own read load modest regardless of total platform traffic.

---

## 19. Consistency & Availability

![What a given edge or regional cache is currently serving is eventually consistent, a purge takes a little time to fully propagate everywhere; the origin's own content is strongly authoritative, the one true source every cache ultimately defers to](../images/design-cdn/1785230058202-402089517.png)

This is an inherent, accepted trade of any caching hierarchy at this scale, a brief window where some viewers see slightly stale content immediately after an update is a normal, bounded cost of the dramatic latency and origin-load benefits the hierarchy provides the rest of the time.

---

## 20. Reliability & Fault Tolerance

![A specific edge node becoming unavailable routes its viewers to the next nearest healthy edge node, still serving content from a slightly less optimal but healthy location](../images/design-cdn/1785230059792-865510121.png)

Treating an unavailable edge node as a routing decision rather than a hard failure is what keeps a single location's outage from actually denying service to the viewers it would otherwise have served, they simply get a slightly less ideally-located, but still healthy, edge instead.

---

## 21. Security Considerations

![A cached response failing an integrity check against the origin's signed version is refetched fresh rather than served; a verified response is delivered normally](../images/design-cdn/1785230061340-6290165.png)

Content integrity at the edge is this design's defining security concern, distinct from every other category's angle in this project, since a CDN's edge nodes are physically distributed and operated at massive scale, making them a meaningfully different attack surface than a small, tightly controlled set of origin servers, and a single compromised edge node could otherwise silently serve tampered content to every viewer it happens to be closest to.

---

## 22. Monitoring & Observability

Cache hit ratio, tracked per tier, is the clearest signal of whether the hierarchy is doing its job, a declining edge or regional hit ratio directly foreshadows rising origin load before it actually becomes a problem. Purge propagation latency, how long an invalidation actually takes to reach every relevant node, is worth its own dedicated monitoring, since it directly bounds how long stale content can realistically be served after an update.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely popular piece of content overwhelming one specific edge node, purge propagation lagging so far that stale content is served longer than acceptable, and a regional tier outage forcing an unusually large volume of traffic straight to origin](../images/design-cdn/1785230062868-78357194.png)

The third of these is exactly why the regional tier itself needs real redundancy, a single regional tier going down should degrade gracefully toward origin for that region rather than becoming an outright outage for every edge node depending on it.

---

## 24. Trade-Offs

| Approach | Invalidation speed | Operational complexity | Where it breaks down |
|---|---|---|---|
| Explicit purge broadcast | Fast, directly targets exactly the changed content | Requires reliable fan-out to every relevant node | A missed or delayed broadcast leaves some nodes serving stale content longer than intended |
| TTL expiry only, no explicit purge | Bounded by the configured TTL, not immediate | Simple, no fan-out infrastructure needed at all | Content can stay stale for the full TTL duration after a real update |
| Versioned, cache-busting URLs | Effectively instant, a new version is simply a new, uncached URL | Requires every reference to content to be updated to the new URL | Does not help for content addressed by a fixed, unversioned URL |

> Supporting both TTL expiry and explicit purge broadcasts together is the right default because different content genuinely has different freshness needs, a rarely-changing, versioned asset is well served by long TTLs alone, while content that must be corrected promptly needs the fast, targeted guarantee only an explicit purge actually provides.

---

## 25. Cost Optimization

The entire multi-tier hierarchy is itself the largest cost optimization in this design, an origin server sized for a small fraction of total platform traffic is dramatically cheaper to operate than one sized for the full, global request volume. Long TTLs and versioned URLs for rarely-changing content avoid needing any purge infrastructure at all for the majority of a typical platform's total content volume.

---

## 26. Edge Cases

- Two different edge nodes in the same region both experience a genuine cache miss for the same content at nearly the same instant, correctly resulting in only one actual origin fetch, with the regional tier serving whichever request arrives second.
- A purge is issued for content that no cache currently holds at all, correctly a harmless no-op rather than an error.
- An edge node fails right as it is about to serve a viewer, correctly failing over to the next nearest healthy edge rather than the viewer receiving an outright error.
- A cached response fails its integrity check, correctly treated as equivalent to a genuine cache miss and refetched from origin, rather than served as-is.

---

## 27. Production Considerations

A change to purge fan-out logic needs careful, gradual rollout with real monitoring of end-to-end propagation latency, since a regression here directly extends how long stale content can be served after a genuine update. Changes to TTL defaults for a given content type deserve caution too, since an overly aggressive increase risks serving stale content longer than acceptable, while an overly conservative one unnecessarily increases origin load.

---

## 28. Future Improvements

Predictive pre-warming, proactively pushing newly published, expected-to-be-popular content out to edge nodes ahead of real demand rather than waiting for the first viewer's cache miss, would reduce the cold-start latency for brand-new content. Finer-grained, per-viewer-segment purge targeting, invalidating only the specific edge regions actually serving affected viewers rather than always broadcasting globally, would reduce unnecessary purge fan-out cost for genuinely regional content updates.

---

## 29. Follow-Up Questions

- How would you design predictive pre-warming for newly published, expected-to-be-popular content?
- How would you measure and guarantee an upper bound on purge propagation latency across a truly global edge footprint?
- How would you extend content integrity verification to detect a subtly, rather than obviously, tampered cached response?

---

## 30. Final Architecture Diagram

![The complete system: requests cascade from edge through a shared regional tier to origin only as far as needed, filling every tier passed through, while a purge service broadcasts invalidations across the hierarchy whenever content changes, all watched by monitoring](../images/design-cdn/1785230064353-38981928.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the cascading multi-tier cache and purge propagation, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating an initial origin fetch filling both tiers, a different edge node benefiting from the shared regional tier without touching origin, and a purge correctly forcing the next request back to origin.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        CDN cdn = new CDN();

        // Edge node E1's first request for this content: misses everywhere, fetches from origin.
        System.out.println("E1 requests 'video123': " + cdn.get("edge-1", "video123"));

        // E1 requests it again: now a fast edge hit.
        System.out.println("E1 requests 'video123' again: " + cdn.get("edge-1", "video123"));

        // A different edge node, E2, in the same region requests the same content for the first time.
        // It misses at its own edge, but hits the shared regional tier E1's earlier fetch already filled.
        System.out.println("E2 (different edge, same region) requests 'video123': " + cdn.get("edge-2", "video123"));

        // E2 requests it again: now a fast edge hit at E2 too.
        System.out.println("E2 requests 'video123' again: " + cdn.get("edge-2", "video123"));

        // The content is updated at origin, and purged across the whole hierarchy.
        cdn.purge("video123");

        // E1 requests it again after the purge: correctly misses everywhere and refetches from origin.
        System.out.println("E1 requests 'video123' after purge: " + cdn.get("edge-1", "video123"));
    }
}

// A multi-tier CDN: each edge node has its own local cache, all edge nodes in
// this simplified single-region demo share one regional cache tier, and a
// miss at both cascades all the way to origin, filling both tiers on the way back.
class CDN {
    private final Map<String, Map<String, String>> edgeCaches = new HashMap<>(); // edgeNodeId -> (key -> content)
    private final Map<String, String> regionalCache = new HashMap<>();               // shared across all edge nodes
    private final Map<String, String> origin = new HashMap<>();                         // the authoritative source

    CDN() {
        origin.put("video123", "original content v1");
    }

    // Returns both the content and which tier actually served it, to make the
    // cascading fill and cross-edge sharing behavior directly observable.
    String get(String edgeNodeId, String key) {
        Map<String, String> edgeCache = edgeCaches.computeIfAbsent(edgeNodeId, id -> new HashMap<>());

        if (edgeCache.containsKey(key)) {
            return edgeCache.get(key) + " [EDGE HIT]";
        }

        if (regionalCache.containsKey(key)) {
            String content = regionalCache.get(key);
            edgeCache.put(key, content); // fill this edge node's own cache for next time
            return content + " [REGIONAL HIT]";
        }

        String content = origin.get(key); // full miss: go all the way to origin
        regionalCache.put(key, content);      // fill the shared regional tier
        edgeCache.put(key, content);              // fill this edge node's own cache too
        return content + " [ORIGIN FETCH]";
    }

    // Invalidates a content key across the regional tier and every edge node's cache.
    void purge(String key) {
        regionalCache.remove(key);
        for (Map<String, String> edgeCache : edgeCaches.values()) {
            edgeCache.remove(key);
        }
    }
}
```

**python**

```python
class CDN:
    # A multi-tier CDN: each edge node has its own local cache, all edge nodes
    # in this simplified single-region demo share one regional cache tier, and
    # a miss at both cascades all the way to origin, filling both tiers on
    # the way back.
    def __init__(self):
        self.edge_caches = {}     # edgeNodeId -> {key: content}
        self.regional_cache = {}  # shared across all edge nodes
        self.origin = {"video123": "original content v1"}  # the authoritative source

    def get(self, edge_node_id, key):
        edge_cache = self.edge_caches.setdefault(edge_node_id, {})

        if key in edge_cache:
            return edge_cache[key] + " [EDGE HIT]"

        if key in self.regional_cache:
            content = self.regional_cache[key]
            edge_cache[key] = content  # fill this edge node's own cache for next time
            return content + " [REGIONAL HIT]"

        content = self.origin[key]  # full miss: go all the way to origin
        self.regional_cache[key] = content  # fill the shared regional tier
        edge_cache[key] = content              # fill this edge node's own cache too
        return content + " [ORIGIN FETCH]"

    def purge(self, key):
        self.regional_cache.pop(key, None)
        for edge_cache in self.edge_caches.values():
            edge_cache.pop(key, None)


def main():
    cdn = CDN()

    # Edge node E1's first request for this content: misses everywhere, fetches from origin.
    print("E1 requests 'video123':", cdn.get("edge-1", "video123"))

    # E1 requests it again: now a fast edge hit.
    print("E1 requests 'video123' again:", cdn.get("edge-1", "video123"))

    # A different edge node, E2, in the same region requests the same content for the first time.
    # It misses at its own edge, but hits the shared regional tier E1's earlier fetch already filled.
    print("E2 (different edge, same region) requests 'video123':", cdn.get("edge-2", "video123"))

    # E2 requests it again: now a fast edge hit at E2 too.
    print("E2 requests 'video123' again:", cdn.get("edge-2", "video123"))

    # The content is updated at origin, and purged across the whole hierarchy.
    cdn.purge("video123")

    # E1 requests it again after the purge: correctly misses everywhere and refetches from origin.
    print("E1 requests 'video123' after purge:", cdn.get("edge-1", "video123"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

// A multi-tier CDN: each edge node has its own local cache, all edge nodes in
// this simplified single-region demo share one regional cache tier, and a
// miss at both cascades all the way to origin, filling both tiers on the way back.
class CDN {
public:
    CDN() {
        origin["video123"] = "original content v1";
    }

    string get(const string& edgeNodeId, const string& key) {
        map<string, string>& edgeCache = edgeCaches[edgeNodeId];

        if (edgeCache.count(key)) {
            return edgeCache[key] + " [EDGE HIT]";
        }

        if (regionalCache.count(key)) {
            string content = regionalCache[key];
            edgeCache[key] = content; // fill this edge node's own cache for next time
            return content + " [REGIONAL HIT]";
        }

        string content = origin[key]; // full miss: go all the way to origin
        regionalCache[key] = content;    // fill the shared regional tier
        edgeCache[key] = content;            // fill this edge node's own cache too
        return content + " [ORIGIN FETCH]";
    }

    void purge(const string& key) {
        regionalCache.erase(key);
        for (auto& entry : edgeCaches) {
            entry.second.erase(key);
        }
    }

private:
    map<string, map<string, string>> edgeCaches; // edgeNodeId -> (key -> content)
    map<string, string> regionalCache;               // shared across all edge nodes
    map<string, string> origin;                          // the authoritative source
};

int main() {
    CDN cdn;

    // Edge node E1's first request for this content: misses everywhere, fetches from origin.
    cout << "E1 requests 'video123': " << cdn.get("edge-1", "video123") << endl;

    // E1 requests it again: now a fast edge hit.
    cout << "E1 requests 'video123' again: " << cdn.get("edge-1", "video123") << endl;

    // A different edge node, E2, in the same region requests the same content for the first time.
    // It misses at its own edge, but hits the shared regional tier E1's earlier fetch already filled.
    cout << "E2 (different edge, same region) requests 'video123': " << cdn.get("edge-2", "video123") << endl;

    // E2 requests it again: now a fast edge hit at E2 too.
    cout << "E2 requests 'video123' again: " << cdn.get("edge-2", "video123") << endl;

    // The content is updated at origin, and purged across the whole hierarchy.
    cdn.purge("video123");

    // E1 requests it again after the purge: correctly misses everywhere and refetches from origin.
    cout << "E1 requests 'video123' after purge: " << cdn.get("edge-1", "video123") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a cascading, multi-tier cache hierarchy, edge through a shared regional tier to origin, with a purge service broadcasting invalidations whenever content changes.
- Capacity: millions of requests per second across a global footprint, served overwhelmingly from cache, against a comparatively tiny origin footprint.
- The core techniques: cascading multi-tier fill and purge propagation, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: cache entries modeled per tier and node, alongside a small, authoritative origin store the entire hierarchy ultimately defers to.
- End-to-end workflows: a cascading fill flow and a purge flow, both traced as sequence diagrams.
- Consistency: an eventually consistent cache hierarchy, converging quickly after a purge, paired with a strongly authoritative origin.
- Trade-offs: explicit purge broadcasts versus TTL expiry alone versus versioned, cache-busting URLs, compared directly on invalidation speed and operational complexity.
