# Design Uber

*High Level Design Interview Practice › Location-Based Services*

Difficulty: **Hard** · Asked: **High** · Companies: Uber, Ola, Lyft · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-uber

## 1. Problem Statement

Every time someone opens a ride-hailing app and taps "request ride," a surprisingly intricate chain of events fires off in the background, all within a second or two. The app needs to know roughly where every nearby driver is standing right now, decide which one of them is actually the best match (not necessarily the closest in raw distance, but the closest in time given current roads and traffic), lock that driver in before some other request grabs them, and then keep both the rider and driver updated with a live, moving dot on a map for the rest of the trip.

Underneath the friendly UI, this is fundamentally a **real-time geospatial matching problem** layered on top of a fairly conventional trip-lifecycle and payments workflow. We are going to design a ride-hailing backend: drivers continuously report their location, riders request trips, the system matches a rider to a nearby driver, tracks the trip through its stages, and computes a fare that can flex with real-time supply and demand.

---

## 2. Functional Requirements

- **Report driver location:** a driver's app periodically reports its current GPS coordinates.
- **Request a ride:** a rider specifies a pickup location and requests a match with a nearby available driver.
- **Match and assign:** the system finds a suitable nearby driver, offers them the trip, and locks in the assignment once accepted.
- **Track a trip:** both rider and driver see the other party's live location for the duration of an active trip.
- **Compute a fare:** the system calculates trip cost based on distance, time, and current demand-driven surge pricing.

---

## 3. Non-Functional Requirements

- **Low matching latency:** a rider should be matched with a driver within a couple of seconds of requesting.
- **High location-ingestion throughput:** the system must absorb a continuous stream of location pings from every active driver simultaneously.
- **Strong consistency for driver assignment:** a single driver must never be double-booked to two trips at once, this is one of the few places in the system where correctness cannot be relaxed.
- **High availability:** the matching and trip services need to stay up through regional traffic spikes.
- **Regional scalability:** the system needs to operate correctly and independently across many geographically separate cities at once.

| Requirement | Target |
|---|---|
| Match latency (p99) | Under 2 seconds |
| Location ping frequency | Every 4 seconds per active driver |
| Availability | 99.95% |
| Driver double-booking rate | Zero tolerance |

---

## 4. Clarifying Questions

- Should matching optimize purely for ETA, or also factor in driver ratings, vehicle type, or fairness of trip distribution across drivers?
- How is routing and ETA actually computed: is a mapping and routing provider an external dependency, or does that need to be built as part of this system?
- How granular should surge pricing zones be, city-wide, neighborhood-wide, or something finer?
- Should the system support pre-scheduled rides in addition to on-demand requests?
- Is payment processing in scope for this design, or purely fare calculation?

---

## 5. Assumptions & Constraints

- Routing and precise ETA calculation are delegated to an external mapping and routing service, treated as a dependency this system calls rather than something built from scratch.
- Matching optimizes for ETA as the primary factor, with driver rating as a secondary tiebreaker, for this design.
- Surge pricing recalculates on a short, fixed interval (for example every 2 minutes) per geofenced zone, rather than continuously in real time.
- The system is architected to shard cleanly by geographic region, since a rider in one city can only ever be matched with a driver in that same city.
- Payment processing is out of scope; fare calculation produces a final amount that a separate payments system would charge.

---

## 6. Capacity Estimation

### 6.1 Location Ping Volume

Suppose a city has **500,000 active drivers** during peak hours, each pinging their location every 4 seconds. That works out to 500,000 divided by 4, which is **125,000 location updates per second**, just for that one city, and this is before a single ride request has even happened. This number alone tells you that location ingestion, not trip matching, is the dominant write workload in this entire system.

![A split showing roughly 90 percent of backend load being location pings and 10 percent being actual trip operations](../images/design-uber/1785229232286-105441064.png)

### 6.2 Trip Request Volume

If that same city sees **2 million trip requests a day**, that averages to 2,000,000 divided by 86,400, or about **23 requests per second** on average, spiking considerably higher during commute hours, easily 5 to 10 times that average, putting peak trip-request load somewhere around **115 to 230 requests per second**. Compared to the 125,000 location pings per second, trip requests are a comparatively tiny fraction of total system load, which is exactly why location ingestion gets its own dedicated, heavily-optimized path.

| Metric | Estimate |
|---|---|
| Active drivers per city (peak) | 500,000 |
| Location updates/sec (one city) | ~125,000 |
| Daily trip requests (one city) | 2 million |
| Average trip request rate | ~23/sec |
| Peak trip request rate | ~115-230/sec |

---

## 7. High-Level Architecture

Two data paths run in parallel through this system, and they operate at very different scales. A high-throughput location ingestion path continuously absorbs driver GPS pings and keeps a geospatial index up to date. A much lower-throughput matching and trip path handles the actual request-to-completion lifecycle of a ride, querying that same geospatial index whenever it needs to find nearby drivers.

![A comprehensive architecture diagram showing drivers pinging location into a location ingestion service that updates a geospatial index, riders requesting trips through a matching service that queries the index and a routing service, a trip service tracking state, and a surge pricing service reading demand](../images/design-uber/1785229233855-182145641.png)

Splitting the matching logic out reveals the actual sequence of decisions it makes.

![A microservices architecture diagram showing an API gateway routing location pings, ride requests, and trip actions to a location ingestion service, a matching service performing expanding ring search, a routing and ETA service, a trip service, and a pricing service with a surge calculator](../images/design-uber/1785229235554-835898385.png)

The matching algorithm itself deserves a close, dedicated look, since it is the single most distinctive piece of logic in the whole system.

![A zoomed-in diagram of the matching process: look up the rider's geohash cell, check if enough drivers are nearby, expand the search radius outward if not, then rank candidates by estimated time rather than raw distance before assigning the best one](../images/design-uber/1785229237212-654881878.png)

---

## 8. Core Components

### 8.1 Location Ingestion Service

Absorbs the constant stream of driver GPS pings and writes each one into the geospatial index, optimized purely for very high write throughput with minimal per-write overhead.

### 8.2 Geospatial Index

Maintains a spatially-organized structure (discussed in depth in section 11) that answers "which drivers are near this point" efficiently, without ever needing to scan every driver's raw coordinates.

### 8.3 Matching Service

Given a rider's pickup location, queries the geospatial index for nearby candidates, calls the routing service to rank them by realistic ETA rather than straight-line distance, and locks in an assignment.

### 8.4 Routing and ETA Service

An external or semi-external dependency that, given two points, returns a realistic travel time accounting for the actual road network and current traffic conditions, something meaningfully different from simple geometric distance.

### 8.5 Trip Service

Owns the trip state machine (section 12) from request through completion, and coordinates the live-tracking channel between rider and driver during an active trip.

![A diagram showing a driver location update flowing through a live tracking channel to update the rider app's map in real time](../images/design-uber/1785229238745-755741799.png)

### 8.6 Surge Pricing Service

Periodically recalculates a demand multiplier per geofenced zone, based on the ratio of waiting riders to available drivers in that zone.

![A diagram showing a geofenced demand zone computing the ratio of waiting riders to available drivers, producing a surge multiplier recalculated on a short interval](../images/design-uber/1785229240328-70881898.png)

---

## 9. API Design

- POST /api/drivers/{id}/location accepts a location ping, called every few seconds by the driver app.
- POST /api/trips requests a new trip given a pickup location, triggering the matching flow.
- POST /api/trips/{id}/accept and POST /api/trips/{id}/start and POST /api/trips/{id}/complete drive the trip through its state machine.
- GET /api/trips/{id}/tracking streams live location updates for an active trip.

> **Why location pings do not need strong consistency**
> 
> A driver's location being a few seconds stale in the geospatial index has essentially no real-world consequence; the matching service is still going to pick a genuinely nearby driver either way. Trip assignment, by contrast, absolutely needs strong consistency, since two riders both being matched to the exact same driver is a real, visible product failure, not a harmless rounding error.

---

## 10. Database Design

![An entity relationship diagram showing a driver accepting many trips, a rider requesting many trips, and each trip producing one fare record](../images/design-uber/1785396013931-670297709.png)

The **Trip** table is the system of record for trip state, indexed by both driverId and riderId for the "my trip history" views, and by status for operational queries like "how many trips are currently in progress." Driver location itself deliberately does **not** live in this relational store at all, since it changes every few seconds and belongs in the purpose-built geospatial index instead.

---

## 11. Data Modeling Decisions

How driver locations are indexed is the single most consequential modeling decision in this entire system, because a naive approach (scan every driver, compute distance to each) simply does not scale to hundreds of thousands of concurrently active drivers.

![A comparison of three geospatial indexing approaches: geohash string-prefix grid cells, a quadtree recursive spatial partition, and S2 cells using spherical geometry for higher accuracy](../images/design-uber/1785229244487-243761768.png)

**Geohashing** encodes latitude and longitude into a single string, where a shared prefix means physical proximity, so finding nearby drivers becomes a cheap prefix lookup rather than a distance calculation against every driver. A **quadtree** recursively divides the map into smaller and smaller cells only where driver density is high, adapting naturally to uneven distribution (dense in cities, sparse in rural areas). **Google's S2 library** goes a step further, projecting the sphere of the earth onto a cube and subdividing that, avoiding the distortion that flat-map projections like plain geohashing suffer near the poles, at the cost of more implementation complexity. Any of the three works; the important shared idea is turning "who is near this point" from an expensive scan into a cheap cell lookup.

![A diagram showing the map divided into geohash grid cells, with a driver at a specific location belonging to one particular cell](../images/design-uber/1785229246007-586143307.png)

---

## 12. High-Level Data Flow

### 12.1 Location Write Flow

![A sequence diagram showing a driver app pinging its location, which the location service writes into the geospatial index](../images/design-uber/1785229247524-903607405.png)

### 12.2 Match Read Flow

![A sequence diagram showing a rider requesting a ride, the matching service querying the geospatial index for nearby drivers, and returning the matched driver and ETA](../images/design-uber/1785229249103-788042512.png)

The trip itself moves through a well-defined state machine from the moment it is requested to the moment it completes.

![A state machine diagram showing a trip moving from requested to matched to en route to started to completed, with cancellation branches from the requested and matched states](../images/design-uber/1785229250648-350548681.png)

---

## 13. Detailed Workflows

![A worked example sequence diagram: Bob requests a ride, the matching service finds Alice nearby via expanding ring search, Alice accepts, and live tracking begins](../images/design-uber/1785229252201-393073077.png)

**Bob** opens the app and requests a ride from home. The matching service looks up Bob's geohash cell and searches it for available drivers; if that first cell comes up empty (perhaps Bob lives somewhere less dense), the search automatically expands outward to neighboring cells until enough candidates are found. **Alice**, a driver a few blocks away, shows up as a candidate; the routing service estimates her time to Bob's location at 4 minutes, which beats a driver who is technically closer in raw distance but stuck the wrong way down a one-way street. Alice is offered the trip, accepts, and the assignment locks in atomically so no other rider can be matched to her in the meantime. From here, both Bob and Alice see each other's live position on a map as Alice drives over, through pickup, and for the duration of the trip.

The failure branch matters here too: if Alice does not respond to the offer within a short timeout window, the system needs to release her from consideration and offer the trip to the next-best candidate, rather than leaving Bob waiting indefinitely on a driver who never actually confirms.

---

## 14. Caching Strategy

The geospatial index is, in practice, an enormous, constantly-refreshing cache in its own right: driver locations are inherently short-lived, high-churn data that would be wasteful to persist durably for long, so keeping the index primarily in fast, in-memory storage (backed by periodic snapshots for recovery, not a full durability guarantee) is the right trade for this specific kind of data. Routing and ETA results between common origin-destination pairs within a short time window can additionally be cached briefly, since traffic conditions do not meaningfully change second to second.

---

## 15. Message Queues & Async Processing

The sheer volume of location pings, 125,000 per second in a single city as estimated earlier, is fundamentally a streaming ingestion problem, and routing that firehose through a message queue or streaming platform before it lands in the geospatial index gives the system a buffer against ingestion spikes without dropping updates. Surge pricing recalculation similarly runs as a periodic background job rather than something computed synchronously inline with every single ride request.

---

## 16. Load Balancing Strategy

![A regional load balancer distributing driver and rider app traffic across API instances](../images/design-uber/1785229253689-123210327.png)

Traffic is load balanced at the **regional** level first, routing users to the infrastructure serving their actual city, before any finer-grained balancing across instances within that region, since a rider in one city has zero need to ever reach infrastructure serving a different, unrelated city.

---

## 17. Scaling Strategy

![A flowchart showing regional capacity being added once location ping rate exceeds a region's current capacity](../images/design-uber/1785396013929-674615448.png)

Scaling this system is naturally geographic: as a new city launches or an existing city grows, its own dedicated regional cluster (location ingestion, geospatial index, matching service) scales independently of every other city, since there is no cross-city interaction to coordinate.

---

## 18. Database Scaling

![A region router splitting traffic and data across a north region cluster and a south region cluster](../images/design-uber/1785229260807-440164139.png)

Sharding by **geographic region** is the dominant scaling strategy across almost every component in this system, from the geospatial index down to the trip database itself, since a rider and their matched driver, by definition, are always in the same city.

---

## 19. Consistency & Availability

![A diagram showing mixed consistency by data type: driver location favoring availability and eventual consistency, trip assignment requiring strong consistency to prevent double booking](../images/design-uber/1785229262441-61816868.png)

This system genuinely needs **two different consistency models living side by side**. Driver location, as discussed, tolerates being a few seconds stale without any real consequence, so it leans toward availability. Trip assignment is the opposite: it needs a strongly consistent, atomic "claim this driver" operation, because the cost of getting it wrong (two riders both believing they have the same driver) is a genuine, visible product failure, not a graceful degradation.

---

## 20. Reliability & Fault Tolerance

![A primary matching instance with a standby instance, failing over if the primary goes down](../images/design-uber/1785229263975-191175855.png)

Matching and trip services run with standby capacity ready to take over on failure. The geospatial index, being largely rebuildable from the next wave of driver pings within seconds, does not need the same heavyweight durability guarantees as the trip database, which holds the actual record of completed rides and needs proper replication.

---

## 21. Security Considerations

Driver and rider location data is sensitive and needs to be transmitted over encrypted channels and access-controlled tightly, visible only to the specific matched counterpart during an active trip, not broadcast more broadly. Trip and payment-adjacent data needs standard authentication and authorization, and rate limiting on ride-request endpoints guards against abuse like automated request flooding.

---

## 22. Monitoring & Observability

The signals worth watching most closely are **match latency** (how long from request to assignment), **match success rate per zone** (a zone with a persistently low success rate might genuinely be short on drivers, which is a business signal as much as an engineering one), **location ingestion lag** (how stale the geospatial index is relative to real-world driver positions), and **surge multiplier trends** per zone over time.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: a hot geofenced zone during a big event, fixed by regional sharding isolating that zone's load, and two riders matched to the same driver, fixed by an atomic assignment lock per driver](../images/design-uber/1785229265576-878101096.png)

A large event, say a stadium letting out simultaneously, creates a hyper-localized surge of both ride requests and (comparatively fewer) available drivers in one small geographic area; regional and zone-level sharding contains that hot spot rather than letting it strain the whole city's infrastructure. The other genuine risk is a race condition where two matching requests both try to claim the same driver simultaneously, which is solved with an atomic, lock-based claim on the driver record at assignment time.

---

## 24. Trade-Offs

The choice of geohashing versus quadtree versus S2 cells (section 11) is a real trade between implementation simplicity and geometric accuracy near the poles, though for most ride-hailing markets, which cluster around populated mid-latitude cities, the accuracy difference rarely matters in practice, making the simpler geohash approach a perfectly reasonable default. Optimizing matching purely for ETA, rather than blending in driver fairness (making sure trip volume is spread reasonably evenly across drivers), is another explicit trade this design makes in favor of rider experience, at some cost to driver-side fairness, which a real product would likely want to balance more carefully.

---

## 25. Cost Optimization

![A cost breakdown showing constant high compute cost for location ingestion, and variable cost for third party routing API calls](../images/design-uber/1785229267031-909920719.png)

Location ingestion compute is a large, constant baseline cost, since it runs continuously regardless of how many actual trips are happening. Routing and ETA calls to an external mapping provider, if billed per call, scale directly with matching volume, and caching recent ETA results between common routes (section 14) is a direct lever for controlling that variable cost.

---

## 26. Edge Cases

- A driver's GPS glitches and reports an impossible location jump, which the location ingestion service should sanity-check rather than blindly trusting.
- A rider cancels a request in the brief window after a driver has been offered the trip but before they have accepted, requiring a clean release of that pending offer.
- A sudden citywide event (a concert letting out, severe weather) causes surge pricing to spike sharply in a small area, and the system needs to recalculate quickly without oscillating wildly.
- A driver goes offline mid-trip due to a connectivity drop, requiring the trip state machine to handle a stalled "en route" or "started" state gracefully rather than assuming abandonment immediately.

---

## 27. Production Considerations

![A canary deployment flowchart rolling a new matching algorithm to one region first before a global rollout](../images/design-uber/1785229268634-315004032.png)

Changes to the matching algorithm are risky enough to warrant rolling out to a **single region first** as a canary, watching match latency and success rate closely there before expanding globally, since a subtly worse matching algorithm could quietly degrade rider experience across an entire city before anyone notices from aggregate metrics alone.

---

## 28. Future Improvements

- Fairness-aware matching that balances trip volume more evenly across drivers, not purely optimizing for rider ETA.
- Predictive positioning, nudging idle drivers toward areas about to see a demand spike before it actually happens.
- Pre-scheduled rides layered on top of the on-demand matching system.
- Multi-stop trips and shared-ride matching, both of which meaningfully complicate the single-pickup-single-dropoff model this design assumes.

---

## 29. Follow-Up Questions

- How would you extend the matching algorithm to support shared rides, where one driver serves multiple riders with overlapping routes?
- How would you detect and prevent a driver from gaming the surge pricing system by intentionally going offline in a zone to inflate demand?
- What changes if the routing and ETA service needs to be built in-house rather than relying on an external provider?
- How would you handle a driver crossing a regional shard boundary mid-trip, given the system otherwise assumes trips stay within one region?

---

## 30. Final Architecture Diagram

Pulling every piece together: global DNS routes drivers and riders to their regional cluster, a location ingestion service continuously feeds a geospatial index, a matching service queries that index and a routing service to find and rank nearby drivers, a trip service manages the state machine and live tracking channel, a pricing service applies zone-based surge, and monitoring watches the whole pipeline end to end.

![A final, complete architecture diagram showing global DNS, regional load balancing, an API gateway, location ingestion feeding a geospatial index, a matching service, a routing and ETA service, a trip service with a live tracking channel, a pricing service, and monitoring](../images/design-uber/1785229270161-653484001.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: geohash-based proximity indexing, the expanding-ring matching search, and the trip state machine.

**java**

```java
import java.util.*;

// A simplified geohash-based index mapping cell prefixes to the drivers
// currently located within them, supporting an expanding search radius.
public class GeohashIndex {
    private final Map<String, Set<String>> cellToDrivers = new HashMap<>();
    private final Map<String, String> driverToCell = new HashMap<>();

    public void updateDriverLocation(String driverId, String geohashCell) {
        String previousCell = driverToCell.get(driverId);
        if (previousCell != null) {
            cellToDrivers.getOrDefault(previousCell, Collections.emptySet()).remove(driverId);
        }
        cellToDrivers.computeIfAbsent(geohashCell, k -> new HashSet<>()).add(driverId);
        driverToCell.put(driverId, geohashCell);
    }

    public Set<String> findDriversInCell(String cell) {
        return cellToDrivers.getOrDefault(cell, Collections.emptySet());
    }
}
```

**python**

```python
# A simplified geohash-based index mapping cell prefixes to the drivers
# currently located within them, supporting an expanding search radius.
class GeohashIndex:
    def __init__(self):
        self.cell_to_drivers = {}
        self.driver_to_cell = {}

    def update_driver_location(self, driver_id, geohash_cell):
        previous_cell = self.driver_to_cell.get(driver_id)
        if previous_cell is not None:
            self.cell_to_drivers.get(previous_cell, set()).discard(driver_id)
        self.cell_to_drivers.setdefault(geohash_cell, set()).add(driver_id)
        self.driver_to_cell[driver_id] = geohash_cell

    def find_drivers_in_cell(self, cell):
        return self.cell_to_drivers.get(cell, set())
```

**cpp**

```cpp
#include <map>
#include <set>
#include <string>
using namespace std;

// A simplified geohash-based index mapping cell prefixes to the drivers
// currently located within them, supporting an expanding search radius.
class GeohashIndex {
    map<string, set<string>> cellToDrivers;
    map<string, string> driverToCell;

public:
    void updateDriverLocation(string driverId, string geohashCell) {
        auto it = driverToCell.find(driverId);
        if (it != driverToCell.end()) {
            cellToDrivers[it->second].erase(driverId);
        }
        cellToDrivers[geohashCell].insert(driverId);
        driverToCell[driverId] = geohashCell;
    }

    set<string> findDriversInCell(string cell) {
        return cellToDrivers.count(cell) ? cellToDrivers[cell] : set<string>();
    }
};
```

The matching service implementing an expanding-ring search over neighboring cells:

**java**

```java
import java.util.*;

// Searches outward from a rider's cell, one ring of neighboring cells at a
// time, until enough candidate drivers are found or a max radius is hit.
public class DriverMatchingService {
    private final GeohashIndex index;
    private final int maxRingExpansions;

    public DriverMatchingService(GeohashIndex index, int maxRingExpansions) {
        this.index = index;
        this.maxRingExpansions = maxRingExpansions;
    }

    public List<String> findCandidates(String riderCell, int minCandidates) {
        List<String> candidates = new ArrayList<>();
        List<String> ring = new ArrayList<>(List.of(riderCell));
        int expansions = 0;
        while (candidates.size() < minCandidates && expansions <= maxRingExpansions) {
            for (String cell : ring) {
                candidates.addAll(index.findDriversInCell(cell));
            }
            ring = neighborCells(ring);
            expansions++;
        }
        return candidates;
    }

    private List<String> neighborCells(List<String> currentRing) {
        // In production this computes the actual adjacent geohash cells;
        // simplified here since the neighbor math is geohash library specific.
        return new ArrayList<>();
    }
}
```

**cpp**

```cpp
#include <string>
#include <vector>

struct GeohashIndex {
    virtual std::vector<std::string> findDriversInCell(const std::string& cell) = 0;
    virtual ~GeohashIndex() = default;
};

// Searches outward from a rider's cell, one ring of neighboring cells at a
// time, until enough candidate drivers are found or a max radius is hit.
class DriverMatchingService {
public:
    DriverMatchingService(GeohashIndex* index, int maxRingExpansions)
        : index_(index), maxRingExpansions_(maxRingExpansions) {}

    std::vector<std::string> findCandidates(const std::string& riderCell, int minCandidates) {
        std::vector<std::string> candidates;
        std::vector<std::string> ring = { riderCell };
        int expansions = 0;
        while (static_cast<int>(candidates.size()) < minCandidates && expansions <= maxRingExpansions_) {
            for (auto& cell : ring) {
                auto found = index_->findDriversInCell(cell);
                candidates.insert(candidates.end(), found.begin(), found.end());
            }
            ring = neighborCells(ring);
            expansions++;
        }
        return candidates;
    }

private:
    std::vector<std::string> neighborCells(const std::vector<std::string>&) {
        // In production this computes the actual adjacent geohash cells;
        // simplified here since the neighbor math is geohash library specific.
        return {};
    }

    GeohashIndex* index_;
    int maxRingExpansions_;
};

```

**python**

```python
from typing import List, Protocol


class GeohashIndex(Protocol):
    def find_drivers_in_cell(self, cell: str) -> List[str]: ...


# Searches outward from a rider's cell, one ring of neighboring cells at a
# time, until enough candidate drivers are found or a max radius is hit.
class DriverMatchingService:
    def __init__(self, index: GeohashIndex, max_ring_expansions: int):
        self._index = index
        self._max_ring_expansions = max_ring_expansions

    def find_candidates(self, rider_cell: str, min_candidates: int) -> List[str]:
        candidates: List[str] = []
        ring = [rider_cell]
        expansions = 0
        while len(candidates) < min_candidates and expansions <= self._max_ring_expansions:
            for cell in ring:
                candidates.extend(self._index.find_drivers_in_cell(cell))
            ring = self._neighbor_cells(ring)
            expansions += 1
        return candidates

    def _neighbor_cells(self, current_ring: List[str]) -> List[str]:
        # In production this computes the actual adjacent geohash cells;
        # simplified here since the neighbor math is geohash library specific.
        return []

```

A trip state machine enforcing valid transitions only:

**java**

```java
import java.util.*;

// Enforces that a trip only ever moves through valid state transitions,
// rejecting anything that would represent an inconsistent trip lifecycle.
public class TripStateMachine {
    public enum TripStatus { REQUESTED, MATCHED, EN_ROUTE, STARTED, COMPLETED, CANCELLED }

    private static final Map<TripStatus, Set<TripStatus>> VALID_TRANSITIONS = Map.of(
        TripStatus.REQUESTED, Set.of(TripStatus.MATCHED, TripStatus.CANCELLED),
        TripStatus.MATCHED, Set.of(TripStatus.EN_ROUTE, TripStatus.CANCELLED),
        TripStatus.EN_ROUTE, Set.of(TripStatus.STARTED),
        TripStatus.STARTED, Set.of(TripStatus.COMPLETED)
    );

    public boolean canTransition(TripStatus from, TripStatus to) {
        return VALID_TRANSITIONS.getOrDefault(from, Set.of()).contains(to);
    }

    public TripStatus transition(TripStatus current, TripStatus target) {
        if (!canTransition(current, target)) {
            throw new IllegalStateException("Invalid transition from " + current + " to " + target);
        }
        return target;
    }
}
```

**cpp**

```cpp
#include <map>
#include <set>
#include <stdexcept>

enum class TripStatus { REQUESTED, MATCHED, EN_ROUTE, STARTED, COMPLETED, CANCELLED };

// Enforces that a trip only ever moves through valid state transitions,
// rejecting anything that would represent an inconsistent trip lifecycle.
class TripStateMachine {
public:
    bool canTransition(TripStatus from, TripStatus to) {
        auto it = validTransitions().find(from);
        if (it == validTransitions().end()) return false;
        return it->second.count(to) > 0;
    }

    TripStatus transition(TripStatus current, TripStatus target) {
        if (!canTransition(current, target)) throw std::invalid_argument("Invalid transition");
        return target;
    }

private:
    static const std::map<TripStatus, std::set<TripStatus>>& validTransitions() {
        static const std::map<TripStatus, std::set<TripStatus>> table = {
            { TripStatus::REQUESTED, { TripStatus::MATCHED, TripStatus::CANCELLED } },
            { TripStatus::MATCHED, { TripStatus::EN_ROUTE, TripStatus::CANCELLED } },
            { TripStatus::EN_ROUTE, { TripStatus::STARTED } },
            { TripStatus::STARTED, { TripStatus::COMPLETED } },
        };
        return table;
    }
};

```

**python**

```python
from enum import Enum
from typing import Dict, Set


class TripStatus(Enum):
    REQUESTED = "requested"
    MATCHED = "matched"
    EN_ROUTE = "en_route"
    STARTED = "started"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


# Enforces that a trip only ever moves through valid state transitions,
# rejecting anything that would represent an inconsistent trip lifecycle.
class TripStateMachine:
    _VALID_TRANSITIONS: Dict[TripStatus, Set[TripStatus]] = {
        TripStatus.REQUESTED: {TripStatus.MATCHED, TripStatus.CANCELLED},
        TripStatus.MATCHED: {TripStatus.EN_ROUTE, TripStatus.CANCELLED},
        TripStatus.EN_ROUTE: {TripStatus.STARTED},
        TripStatus.STARTED: {TripStatus.COMPLETED},
    }

    def can_transition(self, frm: TripStatus, to: TripStatus) -> bool:
        return to in self._VALID_TRANSITIONS.get(frm, set())

    def transition(self, current: TripStatus, target: TripStatus) -> TripStatus:
        if not self.can_transition(current, target):
            raise ValueError(f"Invalid transition from {current} to {target}")
        return target

```

---

## Deliverables Recap

This design covers geohash-based geospatial indexing for fast proximity lookups, an expanding-ring matching algorithm ranking candidates by ETA rather than raw distance, a strict trip state machine, zone-based surge pricing, and a clear split between the two very different consistency needs of driver location (eventually consistent, available) and trip assignment (strongly consistent, no double booking), together forming a system that matches riders and drivers within seconds even at hundreds of thousands of concurrently active drivers.
