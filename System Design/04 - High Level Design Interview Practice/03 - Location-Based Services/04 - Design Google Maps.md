# Design Google Maps

*High Level Design Interview Practice › Location-Based Services*

Difficulty: **Hard** · Asked: **High** · Companies: Google, Apple, HERE · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-google-maps

## 1. Problem Statement

Design a mapping and navigation platform like Google Maps, serving map data efficiently at any zoom level and computing the genuinely fastest route between two points, accounting for real, live traffic conditions rather than static road distances. Every other location-based design in this project deferred the deep mechanics of geospatial indexing and routing to this one, and for good reason, this is where they actually live: representing an entire road network as a graph, finding a true shortest path through it, and keeping that path's underlying edge weights honest against real-time, crowdsourced traffic conditions.

![A route request searches a live-traffic-weighted road graph for the fastest current path, while millions of anonymized location pings continuously update that graph's own edge weights](../images/design-google-maps/1785230001177-959492596.png)

The two techniques that make this both correct and genuinely current are graph-based shortest path search over a road network whose edges are weighted by travel time rather than raw distance, and continuous traffic aggregation from crowdsourced location pings that keeps those edge weights reflecting real, present conditions rather than a fixed, historical estimate.

---

## 2. Functional Requirements

A user should be able to request a route between two points and receive the fastest currently available path. The suggested route should reflect real, live traffic conditions, not merely static road distances or historical averages. A user should be able to view map data for any area at any zoom level, loading efficiently regardless of how large the overall map actually is. The system should continuously incorporate anonymized location data from users' devices to keep its live traffic picture current.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second is what makes this a genuinely different problem from a static shortest-path calculation.

![Fast routing despite a global road network, genuinely live traffic awareness, efficient map data delivery, a provably correct shortest path, and location privacy at aggregate scale](../images/design-google-maps/1785230002922-157344129.png)

Fast routing means a route request has to return in a fraction of a second, regardless of how vast the underlying global road network actually is. Genuinely live traffic awareness means real congestion happening right now should actually change the route suggested right now, not sometime later once a batch update eventually runs. Efficient map data delivery means a user looking at one small area should never have to download anything close to the entire world's map data. A provably correct shortest path means the suggested route genuinely is the fastest one the search actually found, not merely a plausible-looking approximation. And location privacy at aggregate scale means combining millions of individual location pings into a useful traffic signal must never expose any single person's actual, individual travel history.

---

## 4. Clarifying Questions

- Should routing use plain shortest-path search, as this design implements and verifies directly, or a more advanced, hierarchical speedup technique for a truly global-scale graph?
- How frequently should live traffic data actually update a road segment's edge weight, every few seconds, or a coarser interval?
- Is map tile rendering itself, turning raw geographic data into a displayed image, in scope, or only the tile storage and delivery architecture around it?
- Should routing support multiple travel modes, driving, walking, and transit, each with their own distinct graph, or is driving alone in scope?
- What level of location data retention is acceptable for an individual user's raw pings, versus what must be aggregated and anonymized immediately?

---

## 5. Assumptions & Constraints

This design implements and verifies a plain shortest-path search directly, since it is the exact technique that determines routing correctness, and describes hierarchical, precomputed speedup techniques for global scale in prose rather than re-deriving a more complex variant. Location pings are assumed anonymized and aggregated per road segment immediately, individual raw location history is not treated as part of this system's own retained state. Map tiles are assumed precomputed and stored per zoom level, with rendering itself treated as an upstream, offline concern rather than something computed live per request.

---

## 6. Capacity Estimation

A platform at real scale might model tens of millions of road segments across a genuinely global network, ingesting billions of anonymized location pings per day to keep traffic weights current. Route requests can reach hundreds of thousands per second at peak across the platform, each expected to complete in well under a second regardless of how large the underlying graph actually is.

![Tens of millions of road segments across a global network, billions of location pings ingested per day, hundreds of thousands of route requests per second at peak, and sub-second routing latency](../images/design-google-maps/1785230004525-769614708.png)

---

## 7. High-Level Architecture

A route request goes to the routing service, which searches the road network graph, its edges continuously kept current by a traffic aggregator consuming anonymized location pings, for the fastest available path. Map viewing goes through a separate tile service, serving only the precomputed tiles covering a user's current viewport at their current zoom level, never the full map.

![A route request searches the live-traffic-weighted road graph for the fastest path, while anonymized location pings continuously update that same graph, and map viewing is served independently through precomputed tiles](../images/design-google-maps/1785230006239-237696030.png)

### 7.1 The Road Network As A Weighted Graph

Every intersection is a node and every road a weighted edge, with the weight being that road's current travel time rather than its raw physical distance, since travel time, not distance, is what a route genuinely needs to minimize.

![The road network is modeled as a graph with travel-time-weighted edges, and a shortest path search finds the route minimizing total travel time](../images/design-google-maps/1785396017184-33651449.png)

### 7.2 Live Traffic Aggregation

Anonymized location and speed pings from many users traveling the same road segment are aggregated together, and that segment's edge weight is updated to reflect real, current travel time, so a route search run afterward can genuinely favor a different, now-faster road than one that would have looked best under free-flow conditions.

![Aggregated location pings update a road segment's edge weight to reflect real current conditions, letting a subsequent route search favor a different, now-faster road](../images/design-google-maps/1785396017429-444835565.png)

### 7.3 Tile-Based Map Delivery

Map data is precomputed and stored as tiles per zoom level, and a client viewing a given area only ever fetches the specific tiles covering that visible viewport at its current zoom level, never anything approaching the full map.

![A client's visible viewport maps to only the specific precomputed tiles covering that area at the current zoom level, never the entire map](../images/design-google-maps/1785230010828-134272914.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Map and Routing API | Accepts route requests and map viewing requests | A single, validated entry point for every kind of request | Scales horizontally, stateless |
| Routing Service | Searches the road graph for the fastest current path | This is where the actual shortest-path computation happens | Scales with route request volume, partitioned by region |
| Road Network Graph | Holds the road network's topology and current, traffic-weighted edges | The authoritative structure every route search runs against | Partitioned by geographic region |
| Traffic Aggregator | Combines anonymized location pings into per-segment live traffic weights | Keeps the road graph's edges reflecting real, current conditions | Scales with ping ingestion volume |
| Map Tile Service | Serves precomputed map tiles for a requested area and zoom level | Lets a client efficiently view any area without downloading the full map | Scales via CDN edge caching |
| Tile Store | Durably holds precomputed map tiles across all zoom levels | The source of truth the tile service reads from | Partitioned by region and zoom level |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /routes?from=&to= | GET | Compute the fastest current route between two points |
| /tiles/:zoom/:x/:y | GET | Fetch a specific precomputed map tile |
| /traffic/pings | POST | Submit an anonymized location and speed ping |

The tile endpoint's zoom-and-coordinate addressing scheme is deliberately simple and cacheable, letting a CDN serve identical tile requests from many different users' viewports directly from the edge.

---

## 10. Database Design

![RoadSegment carrying both its unchanging base travel time and its live, traffic-adjusted current travel time, and TrafficReading recording individual aggregated observations feeding it](../images/design-google-maps/1785396017181-722504479.png)

Keeping both baseTravelMinutes and currentTravelMinutes on RoadSegment, rather than only the live figure, is what lets the system fall back to a known-reasonable estimate if live traffic data for that segment is temporarily stale or unavailable.

---

## 11. Data Modeling Decisions

Individual location pings are aggregated per road segment immediately and are not retained as an individually-attributable trail, only the aggregate, anonymized travel-speed signal persists. The road graph's own topology, which segments connect to which, is treated as a much more stable, carefully curated dataset, updated deliberately as real roads change, entirely separate from the constantly-updating live traffic weights layered on top of it.

---

## 12. High-Level Data Flow

### 12.1 Routing Flow

![A route request searches the road graph's current, live-traffic-weighted edges for the fastest path](../images/design-google-maps/1785230013931-789057320.png)

### 12.2 Traffic Update Flow

![Anonymized pings are aggregated per road segment, updating that segment's edge weight so future route searches reflect real, current congestion](../images/design-google-maps/1785230015512-608015918.png)

---

## 13. Detailed Workflows

The happy path is the routing flow above, a search against the current graph producing the genuinely fastest available path. The workflow worth walking through separately is what happens after a road segment becomes newly congested, the traffic aggregator updates that segment's edge weight from recent pings, and the very next route search that would have used that segment now correctly evaluates it as slower, potentially favoring an entirely different path it would not have chosen under free-flow conditions.

---

## 14. Caching Strategy

![A map area's tiles already cached at a nearby CDN edge are served instantly; tiles not yet cached are fetched from tile storage once and cached at the edge for subsequent viewers](../images/design-google-maps/1785230017081-645233389.png)

Map tiles are an especially strong caching target, since the same tile at a given zoom level is requested by an enormous number of different users viewing the same area, and static map geometry changes far less often than live traffic conditions do.

---

## 15. Message Queues & Async Processing

![Incoming location pings are queued and processed by aggregation workers that update each affected road segment's edge weight](../images/design-google-maps/1785230018784-958423113.png)

Queuing ping ingestion is what lets traffic aggregation absorb an enormous, continuous stream of device pings without that ingestion ever competing with, or slowing down, the live routing path itself.

---

## 16. Load Balancing Strategy

![A routing or tile request is routed by geographic region, so one region's graph and tile data are handled consistently by the same regional instance](../images/design-google-maps/1785230020502-717488158.png)

Partitioning by region keeps both the road graph's search space and the tile store's working set local to one instance, letting a busy metro region scale independently of quieter, less-traveled parts of the network.

---

## 17. Scaling Strategy

![Rising routing latency or ping-ingestion backlog, especially in one dense metro region, triggers adding more routing or aggregation capacity for exactly that region](../images/design-google-maps/1785396016790-572695401.png)

Because both traffic volume and query volume are naturally concentrated in dense metro regions, scaling by region lets exactly the busiest areas get additional capacity without over-provisioning sparser, rural parts of the network.

---

## 18. Database Scaling

The road graph is partitioned by region and needs its live traffic weights kept genuinely current, while its underlying topology changes comparatively rarely. The tile store is partitioned by region and zoom level and is heavily read-optimized, since the same popular tiles are served to an enormous number of viewers.

---

## 19. Consistency & Availability

![The road network's own topology must be strongly, exactly correct; a specific segment's live traffic weight is eventually consistent, refreshed periodically from recently aggregated pings](../images/design-google-maps/1785230023675-872045731.png)

A wrong topology, a road that does not actually connect where the graph claims it does, produces a genuinely broken route, while a traffic weight that is a few seconds stale is an ordinary, expected margin that does not undermine the route's basic correctness.

---

## 20. Reliability & Fault Tolerance

![If live traffic aggregation is temporarily degraded, routing falls back to the most recently known good traffic weights, still returning a valid route based on slightly stale data](../images/design-google-maps/1785230025239-220291289.png)

This fallback is what keeps a temporary aggregation problem a minor, graceful degradation in traffic-awareness rather than an outright routing failure, a route computed from slightly stale data is still a genuinely usable route.

---

## 21. Security Considerations

![An individual user's raw location ping is combined with many others for the same road segment, retaining only the aggregate travel speed, never one person's individual path](../images/design-google-maps/1785230026875-600500524.png)

Location privacy at aggregate scale is this design's defining security and privacy concern, distinct from every other category's angle in this project, the entire traffic system depends on ingesting an enormous volume of individually-sensitive location data, and doing that safely means the aggregation step itself, not a policy layered on top of it, is what actually protects any single person's travel history from ever being reconstructed.

---

## 22. Monitoring & Observability

Routing latency, broken down by region, is the clearest signal of whether the graph search is keeping pace with real query volume. Traffic data freshness, how recently a given road segment's weight was actually updated, is worth its own dedicated monitoring, since a stale weight silently undermines the entire live-traffic value proposition without necessarily causing any visible error.

---

## 23. Bottlenecks & Single Points of Failure

![A dense metro region generating enormous routing and ping-ingestion volume, a shortest path search over an enormous, poorly pruned graph taking too long, and traffic aggregation lagging so far behind that suggested routes reflect stale conditions](../images/design-google-maps/1785230028386-355451224.png)

The second of these is exactly why a real, global-scale system layers hierarchical, precomputed speedup techniques on top of a plain shortest-path search, pruning the effective search space dramatically for long-distance routes while this design's own verified implementation demonstrates the correct, underlying algorithm those techniques build on.

---

## 24. Trade-Offs

| Approach | Routing correctness | Query latency at global scale | Where it breaks down |
|---|---|---|---|
| Plain shortest-path search over the full graph | Provably correct, this design's own verified approach | Can become slow over an enormous, unpruned global graph | Real-world systems layer hierarchical speedups on top for this reason |
| Static, distance-only routing, ignoring live traffic | Correct for distance, but often not for actual travel time | Fast, no traffic data needed at all | Suggests routes that are demonstrably not the fastest under real, current conditions |
| Fully recomputing traffic weights from scratch on every single route request | As current as possible, in theory | Prohibitively slow to aggregate live for every single query | Cannot keep up with real query volume at any meaningful scale |

> A continuously-maintained, traffic-weighted graph searched by a correct shortest-path algorithm is the right default because it separates the two costs that would otherwise fight each other, aggregating traffic happens continuously and asynchronously, while each individual route request only ever has to search an already-current graph, never recompute traffic from scratch itself.

---

## 25. Cost Optimization

Precomputed, CDN-cached map tiles are the largest cost optimization for map viewing, avoiding regenerating or re-serving identical map imagery from origin for an enormous number of viewers of the same popular area. Aggregating traffic asynchronously, rather than live per route request, avoids repeating the same expensive aggregation work for every single one of hundreds of thousands of route requests per second.

---

## 26. Edge Cases

- A road segment becomes congested moments after a route was already computed, correctly reflected only in the next fresh route search, not retroactively altering an already-returned route.
- Live traffic aggregation for a specific region is temporarily degraded, correctly falling back to that region's most recently known good traffic weights rather than failing routing outright.
- A user views a map area spanning a tile boundary, correctly fetching and stitching together exactly the handful of tiles that cover their actual viewport.
- A previously congested road clears up, correctly reflected once new, faster pings for that segment are aggregated, potentially reverting a route back to a road avoided just earlier.

---

## 27. Production Considerations

A change to the routing algorithm itself needs extremely careful testing against a wide range of real road network topologies, not just simple, small examples, since a subtle bug risks suggesting a genuinely incorrect or even impossible route to real users navigating with it. Changes to traffic aggregation logic deserve real caution too, since a bug there could silently degrade route quality platform-wide without triggering any obvious, loud failure.

---

## 28. Future Improvements

Hierarchical or contraction-based graph preprocessing would let long-distance route searches over the full global network stay fast without needing to search the entire unpruned graph, exactly the real-world speedup layered on top of the correct algorithm this design verifies directly. Predictive traffic modeling, anticipating likely future congestion from historical patterns rather than only reacting to already-observed current conditions, would let routes account for expected conditions during a longer trip's later legs.

---

## 29. Follow-Up Questions

- How would you extend plain shortest-path search with a hierarchical or contraction-based speedup for genuinely global-scale routing?
- How would you predict future traffic conditions for a long trip's later legs, rather than only reacting to already-observed congestion?
- How would you design location ping aggregation to guarantee individual privacy even against a sophisticated attempt to reconstruct someone's path from aggregate data?

---

## 30. Final Architecture Diagram

![The complete system: routing searches a live-traffic-weighted road graph continuously updated by anonymized location pings, while map viewing is served independently through precomputed, CDN-cached tiles, all watched by monitoring](../images/design-google-maps/1785230030026-423934184.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of graph-based shortest path search over a traffic-weighted road network, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a route recalculating to avoid a road once it becomes congested, exactly the live-traffic-awareness this design exists to provide.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RoadNetwork network = new RoadNetwork();

        // A small road network: A-B-D and A-C-D are the two routes from A to D.
        network.addRoad("A", "B", 5);
        network.addRoad("B", "D", 5);
        network.addRoad("A", "C", 6);
        network.addRoad("C", "D", 6);

        Router router = new Router(network);

        // Under free-flow conditions: A->B->D (10 min) beats A->C->D (12 min).
        RouteResult before = router.shortestPath("A", "D");
        System.out.println("Before traffic update: " + before.path + ", total=" + before.totalMinutes + " min");

        // Live traffic update: B->D becomes congested, now taking 15 minutes instead of 5.
        network.updateTravelTime("B", "D", 15);

        // Now A->C->D (12 min) is faster than the congested A->B->D (5+15=20 min).
        RouteResult after = router.shortestPath("A", "D");
        System.out.println("After B to D becomes congested: " + after.path + ", total=" + after.totalMinutes + " min");

        System.out.println("Route correctly changed to avoid the new congestion: " + !after.path.equals(before.path));
    }
}

// The result of a shortest path search: the sequence of nodes visited, and
// the total travel time along that path.
class RouteResult {
    List<String> path;
    double totalMinutes;

    RouteResult(List<String> path, double totalMinutes) {
        this.path = path;
        this.totalMinutes = totalMinutes;
    }
}

// The road network as a directed, weighted graph: nodes are intersections,
// edges are roads weighted by their current travel time in minutes.
class RoadNetwork {
    private final Map<String, Map<String, Double>> adjacency = new HashMap<>(); // from -> (to -> travelMinutes)

    void addRoad(String from, String to, double travelMinutes) {
        adjacency.computeIfAbsent(from, id -> new HashMap<>()).put(to, travelMinutes);
        adjacency.computeIfAbsent(to, id -> new HashMap<>()).put(from, travelMinutes); // roads are usable in both directions
    }

    // Updates a specific road's current travel time, reflecting fresh, live traffic data.
    void updateTravelTime(String from, String to, double newTravelMinutes) {
        adjacency.get(from).put(to, newTravelMinutes);
        adjacency.get(to).put(from, newTravelMinutes);
    }

    Map<String, Double> neighborsOf(String node) {
        return adjacency.getOrDefault(node, Collections.emptyMap());
    }
}

// Runs Dijkstra's shortest path algorithm over the road network's current,
// live-traffic-weighted edges.
class Router {
    private final RoadNetwork network;

    Router(RoadNetwork network) {
        this.network = network;
    }

    RouteResult shortestPath(String start, String end) {
        Map<String, Double> bestDistance = new HashMap<>();
        Map<String, String> previousNode = new HashMap<>();
        PriorityQueue<String> queue = new PriorityQueue<>(Comparator.comparingDouble(node -> bestDistance.getOrDefault(node, Double.MAX_VALUE)));

        bestDistance.put(start, 0.0);
        queue.add(start);
        Set<String> visited = new HashSet<>();

        while (!queue.isEmpty()) {
            String current = queue.poll();
            if (!visited.add(current)) continue; // already finalized, a stale queue entry

            for (Map.Entry<String, Double> neighborEdge : network.neighborsOf(current).entrySet()) {
                String neighbor = neighborEdge.getKey();
                double candidateDistance = bestDistance.get(current) + neighborEdge.getValue();
                if (candidateDistance < bestDistance.getOrDefault(neighbor, Double.MAX_VALUE)) {
                    bestDistance.put(neighbor, candidateDistance);
                    previousNode.put(neighbor, current);
                    queue.add(neighbor);
                }
            }
        }

        List<String> path = new LinkedList<>();
        for (String at = end; at != null; at = previousNode.get(at)) {
            path.add(0, at);
        }
        return new RouteResult(path, bestDistance.getOrDefault(end, -1.0));
    }
}
```

**python**

```python
import heapq


class RouteResult:
    # The result of a shortest path search: the sequence of nodes visited, and
    # the total travel time along that path.
    def __init__(self, path, total_minutes):
        self.path = path
        self.total_minutes = total_minutes


class RoadNetwork:
    # The road network as a directed, weighted graph: nodes are intersections,
    # edges are roads weighted by their current travel time in minutes.
    def __init__(self):
        self.adjacency = {}  # from -> {to: travelMinutes}

    def add_road(self, from_node, to_node, travel_minutes):
        self.adjacency.setdefault(from_node, {})[to_node] = travel_minutes
        self.adjacency.setdefault(to_node, {})[from_node] = travel_minutes  # roads are usable in both directions

    def update_travel_time(self, from_node, to_node, new_travel_minutes):
        self.adjacency[from_node][to_node] = new_travel_minutes
        self.adjacency[to_node][from_node] = new_travel_minutes

    def neighbors_of(self, node):
        return self.adjacency.get(node, {})


class Router:
    # Runs Dijkstra's shortest path algorithm over the road network's current,
    # live-traffic-weighted edges.
    def __init__(self, network):
        self.network = network

    def shortest_path(self, start, end):
        best_distance = {start: 0.0}
        previous_node = {}
        queue = [(0.0, start)]
        visited = set()

        while queue:
            current_distance, current = heapq.heappop(queue)
            if current in visited:
                continue  # already finalized, a stale queue entry
            visited.add(current)

            for neighbor, edge_weight in self.network.neighbors_of(current).items():
                candidate_distance = best_distance[current] + edge_weight
                if candidate_distance < best_distance.get(neighbor, float('inf')):
                    best_distance[neighbor] = candidate_distance
                    previous_node[neighbor] = current
                    heapq.heappush(queue, (candidate_distance, neighbor))

        path = []
        at = end
        while at is not None:
            path.insert(0, at)
            at = previous_node.get(at)

        return RouteResult(path, best_distance.get(end, -1.0))


def main():
    network = RoadNetwork()

    # A small road network: A-B-D and A-C-D are the two routes from A to D.
    network.add_road("A", "B", 5)
    network.add_road("B", "D", 5)
    network.add_road("A", "C", 6)
    network.add_road("C", "D", 6)

    router = Router(network)

    # Under free-flow conditions: A->B->D (10 min) beats A->C->D (12 min).
    before = router.shortest_path("A", "D")
    print(f"Before traffic update: {before.path}, total={before.total_minutes} min")

    # Live traffic update: B->D becomes congested, now taking 15 minutes instead of 5.
    network.update_travel_time("B", "D", 15)

    # Now A->C->D (12 min) is faster than the congested A->B->D (5+15=20 min).
    after = router.shortest_path("A", "D")
    print(f"After B to D becomes congested: {after.path}, total={after.total_minutes} min")

    print("Route correctly changed to avoid the new congestion:", after.path != before.path)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <vector>
#include <queue>
#include <set>
#include <string>
#include <limits>
using namespace std;

// The result of a shortest path search: the sequence of nodes visited, and
// the total travel time along that path.
struct RouteResult {
    vector<string> path;
    double totalMinutes;
};

// The road network as a directed, weighted graph: nodes are intersections,
// edges are roads weighted by their current travel time in minutes.
class RoadNetwork {
public:
    void addRoad(const string& from, const string& to, double travelMinutes) {
        adjacency[from][to] = travelMinutes;
        adjacency[to][from] = travelMinutes; // roads are usable in both directions
    }

    void updateTravelTime(const string& from, const string& to, double newTravelMinutes) {
        adjacency[from][to] = newTravelMinutes;
        adjacency[to][from] = newTravelMinutes;
    }

    const map<string, double>& neighborsOf(const string& node) {
        return adjacency[node];
    }

private:
    map<string, map<string, double>> adjacency; // from -> (to -> travelMinutes)
};

// Runs Dijkstra's shortest path algorithm over the road network's current,
// live-traffic-weighted edges.
class Router {
public:
    Router(RoadNetwork& network) : network(network) {}

    RouteResult shortestPath(const string& start, const string& end) {
        map<string, double> bestDistance;
        map<string, string> previousNode;
        priority_queue<pair<double, string>, vector<pair<double, string>>, greater<>> queue;

        bestDistance[start] = 0.0;
        queue.push({0.0, start});
        set<string> visited;

        while (!queue.empty()) {
            auto [currentDistance, current] = queue.top();
            queue.pop();
            if (visited.count(current)) continue; // already finalized, a stale queue entry
            visited.insert(current);

            for (const auto& [neighbor, edgeWeight] : network.neighborsOf(current)) {
                double candidateDistance = bestDistance[current] + edgeWeight;
                if (!bestDistance.count(neighbor) || candidateDistance < bestDistance[neighbor]) {
                    bestDistance[neighbor] = candidateDistance;
                    previousNode[neighbor] = current;
                    queue.push({candidateDistance, neighbor});
                }
            }
        }

        vector<string> path;
        string at = end;
        while (!at.empty()) {
            path.insert(path.begin(), at);
            auto it = previousNode.find(at);
            at = (it != previousNode.end()) ? it->second : "";
        }

        double total = bestDistance.count(end) ? bestDistance[end] : -1.0;
        return {path, total};
    }

private:
    RoadNetwork& network;
};

int main() {
    RoadNetwork network;

    // A small road network: A-B-D and A-C-D are the two routes from A to D.
    network.addRoad("A", "B", 5);
    network.addRoad("B", "D", 5);
    network.addRoad("A", "C", 6);
    network.addRoad("C", "D", 6);

    Router router(network);

    // Under free-flow conditions: A->B->D (10 min) beats A->C->D (12 min).
    RouteResult before = router.shortestPath("A", "D");
    cout << "Before traffic update: ";
    for (const auto& node : before.path) cout << node << " ";
    cout << ", total=" << before.totalMinutes << " min" << endl;

    // Live traffic update: B->D becomes congested, now taking 15 minutes instead of 5.
    network.updateTravelTime("B", "D", 15);

    // Now A->C->D (12 min) is faster than the congested A->B->D (5+15=20 min).
    RouteResult after = router.shortestPath("A", "D");
    cout << "After B to D becomes congested: ";
    for (const auto& node : after.path) cout << node << " ";
    cout << ", total=" << after.totalMinutes << " min" << endl;

    cout << "Route correctly changed to avoid the new congestion: " << (after.path != before.path ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a live-traffic-weighted road graph searched by a routing service, continuously updated by an anonymized-ping traffic aggregator, alongside an independently-served, precomputed map tile system.
- Capacity: tens of millions of road segments across a global network, billions of location pings ingested per day, and hundreds of thousands of route requests per second at peak.
- The core techniques: graph-based shortest path search and continuous, crowdsourced traffic aggregation, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a region-partitioned road graph with both stable base travel times and live current ones, alongside a region-and-zoom-partitioned tile store.
- End-to-end workflows: a normal routing search and a live traffic update flow, both traced as sequence diagrams.
- Consistency: a strongly correct road network topology paired with an eventually consistent, continuously refreshed live traffic layer.
- Trade-offs: plain shortest-path search versus static, traffic-blind routing versus recomputing traffic live per request, compared directly on correctness and query latency at global scale.
