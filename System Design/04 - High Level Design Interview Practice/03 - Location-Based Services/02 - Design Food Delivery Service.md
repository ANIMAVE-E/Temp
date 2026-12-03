# Design Food Delivery Service

*High Level Design Interview Practice › Location-Based Services*

Difficulty: **Medium** · Asked: **High** · Companies: Swiggy, Zomato, DoorDash · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-food-delivery-service

## 1. Problem Statement

Design a food delivery platform like Swiggy, Zomato, or DoorDash, connecting a customer, a restaurant, and a delivery partner around a single order. This project's ride-hailing design already solved matching a rider directly to a nearby driver the instant both are ready to go. Food delivery is a genuinely different coordination problem: an order passes through a restaurant's own preparation time first, and the entire experience depends on dispatching a delivery partner not merely to the nearest available one, but to whichever partner's arrival will line up with the exact moment the food actually becomes ready, since either extreme, a partner waiting idle or food sitting and cooling, is a real, visible failure.

![An accepted order's predicted ready time drives dispatch of whichever available delivery partner will arrive right as the food is actually ready](../images/design-food-delivery-service/1785396016789-537678318.png)

The technique that solves this is dispatch-timing optimization, predicting how much longer an order needs to finish preparing and choosing, among available nearby partners, whichever one's own travel time to the restaurant most closely matches that remaining prep time, minimizing both wasted partner idle time and food quality loss.

---

## 2. Functional Requirements

A customer should be able to place an order with a restaurant and track its status through preparation, pickup, and delivery. A restaurant should be able to accept an order and signal its preparation progress. The system should dispatch a delivery partner timed to arrive close to when the order actually becomes ready, not simply the nearest available partner regardless of timing. A partner already assigned to an order should not be assigned a second, unrelated one at the same time, unless it is a deliberately compatible batched trip. A delivery should be verifiably completed before payment to the delivery partner is finalized.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the defining coordination problem of the entire product.

![Well-timed dispatch, efficient batched deliveries, correct partner assignment, food arriving while still good, and verifiable, honest delivery completion](../images/design-food-delivery-service/1785229967624-462120324.png)

Well-timed dispatch means a partner dispatched too early sits waiting idle at the restaurant, while one dispatched too late leaves food cooling before it even leaves, and the design has to actively minimize both. Efficient batched deliveries mean a single partner's trip can sometimes efficiently cover more than one nearby order rather than always dedicating one partner per order. Correct partner assignment means a busy partner already committed to one order must never be double-assigned to an unrelated second one. Food arriving while still good is really the ultimate point behind well-timed dispatch, quality on arrival is the actual product outcome being optimized for. And verifiable, honest delivery completion means a delivery marked done should genuinely reflect food actually reaching the customer, not merely a partner's own unverified claim.

---

## 4. Clarifying Questions

- Is batching multiple orders into a single delivery partner's trip in scope, or does this design assume one partner per order?
- How is a restaurant's prep time predicted, a simple historical average, or something that adapts in real time to how busy the kitchen currently is?
- Is the actual geospatial nearby-partner lookup itself in scope in depth, or can this design assume the same location-indexing approach used elsewhere in this project?
- Should a customer be able to see a live, continuously updating delivery ETA, or is a periodically refreshed estimate sufficient?
- Is delivery-completion fraud detection, verifying a delivery genuinely happened, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes geospatial candidate discovery for nearby delivery partners reuses the same location-indexing approach this project's other location-based designs use, and focuses instead on what is genuinely new here, dispatch timing and batching. A restaurant's remaining prep time is assumed predictable from its recent order history and current queue depth, refreshed regularly rather than recomputed from scratch on every single order. Batching is assumed in scope, a partner already en route can take on a second, nearby order if the added detour is small enough not to meaningfully delay either delivery.

---

## 6. Capacity Estimation

A platform at real scale might see millions of orders placed per day across many cities, served by hundreds of thousands of active delivery partners at any given moment. A dispatch decision has to happen within seconds of an order being accepted by the restaurant, since every additional second of delay pushes the eventual partner-arrival-versus-food-ready timing further off. A meaningful share of trips can be efficiently batched with a second nearby order, reducing the total number of partner trips needed relative to a strict one-partner-per-order model.

![Millions of orders per day across many cities, hundreds of thousands of active delivery partners at any moment, dispatch decisions needed within seconds, and a meaningful share of trips efficiently batchable](../images/design-food-delivery-service/1785229969575-5539674.png)

---

## 7. High-Level Architecture

Once a restaurant accepts an order, a prep time predictor estimates how much longer it needs, and the dispatch service uses that estimate together with a nearby available-partner index to choose whichever partner's own travel time best lines up with the food actually becoming ready. A batching engine can extend an already-dispatched partner's trip to cover a second, compatible nearby order rather than always assigning a fresh partner per order.

![A restaurant's prep progress feeds a predicted ready time, which the dispatch service uses alongside a nearby partner index to choose the best-timed available partner, with a batching engine able to extend an existing trip](../images/design-food-delivery-service/1785229971191-515185232.png)

### 7.1 Dispatch Timing Optimization

For a given order's predicted remaining prep time, every nearby available partner's own travel time to the restaurant is compared against it, and the partner minimizing the gap between the two, in either direction, is the one actually dispatched, rather than simply whichever partner happens to be geographically closest.

![A partner's dispatch timing is chosen to minimize the gap between their travel time and the order's predicted remaining prep time, not simply raw proximity](../images/design-food-delivery-service/1785396016552-510679479.png)

### 7.2 Batching

A partner already en route to one restaurant for an existing order can be assigned a second order from a nearby restaurant if the added detour is small enough, letting one trip efficiently cover two deliveries rather than requiring a dedicated partner for each.

![A partner already en route can take a second, nearby order if the detour is small; otherwise a different, better-positioned partner is dispatched instead](../images/design-food-delivery-service/1785229974307-581920115.png)

### 7.3 Partner Exclusivity

A partner marked busy for an assigned order is excluded from consideration for a new, unrelated order, unless that new order specifically qualifies as a compatible batch addition to their existing trip.

![A busy partner is excluded from a new, unrelated order's dispatch consideration, unless the new order specifically qualifies as a batched addition](../images/design-food-delivery-service/1785229975811-327072789.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Order Service | Accepts and tracks an order through its full lifecycle | A single, authoritative record of every order's current state | Scales horizontally, stateless |
| Prep Time Predictor | Estimates a restaurant's remaining prep time for an in-progress order | Dispatch timing depends entirely on a genuinely useful ready-time estimate | Scales with order volume, one estimate per restaurant refreshed regularly |
| Dispatch Service | Selects and assigns the best-timed available partner for an order | This is where the core dispatch-timing optimization is actually decided | Scales with order volume, partitioned by delivery zone |
| Nearby Available Partner Index | Tracks which partners are free and roughly where they currently are | Dispatch needs a fast, current view of genuinely available nearby partners | Partitioned by geographic zone |
| Batching Engine | Evaluates whether a second nearby order can extend an existing partner trip | Improves delivery efficiency without requiring a dedicated partner per order | Runs alongside dispatch, scales with order volume |
| Delivery Verification | Confirms a delivery genuinely happened before finalizing partner payout | Payment should reflect an honest, actual delivery, not merely a claimed one | Scales with completed-delivery volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /orders | POST | Place a new order with a restaurant |
| /orders/:orderId/status | GET | Fetch an order's current stage and estimated timing |
| /partners/:partnerId/availability | POST | A delivery partner reports themselves available or busy |
| /deliveries/:orderId/complete | POST | A partner marks a delivery complete, subject to verification |

The order status endpoint deliberately exposes the same predicted timing the dispatch service itself relies on internally, so a customer's expectation and the system's own actual dispatch decision are always built from the same underlying estimate.

---

## 10. Database Design

![Restaurant, Order carrying its estimated prep time, Partner tracking current location and busy status, and Assignment linking an order to its dispatched partner](../images/design-food-delivery-service/1785229977332-535382665.png)

Partner's busy flag is exactly what the dispatch service's exclusivity check reads before considering a partner for a new, non-batched order, keeping that check a fast, simple lookup rather than a more expensive query across active assignments.

---

## 11. Data Modeling Decisions

An order's estimated prep time is stored as a live, periodically-updated field rather than a one-time value fixed at order acceptance, since a restaurant's actual pace can shift as its kitchen gets busier or clears out. An Assignment record deliberately allows more than one active order per partner only when batching applies, keeping ordinary single-order exclusivity the simple, enforced default rather than something checked ad hoc.

---

## 12. High-Level Data Flow

### 12.1 Dispatch Flow

![A restaurant's prep progress feeds a predicted ready time, and the best-timed available partner is dispatched to arrive right as food becomes ready](../images/design-food-delivery-service/1785229978936-921886350.png)

### 12.2 Reassignment Flow

![An assigned partner canceling before pickup triggers immediate redispatch to the next best available partner](../images/design-food-delivery-service/1785229980460-954217502.png)

---

## 13. Detailed Workflows

The happy path is the dispatch flow above, a clean prediction and a well-timed partner arriving right as food is ready. The workflow worth walking through separately is an assigned partner canceling before pickup, the dispatch service does not simply wait and hope, it immediately re-evaluates the current pool of available partners and redispatches to the next best one, since the order's food-ready timing has not changed just because the original partner fell through, and every additional second of delay directly costs food quality.

---

## 14. Caching Strategy

![A restaurant's currently cached prep-queue and average-prep-time estimate is used directly for a new order's prediction; a stale or first-of-the-day estimate triggers a fresh recompute, which is then cached](../images/design-food-delivery-service/1785229982027-80223089.png)

Recomputing a restaurant's pace estimate from its full recent order history for every single new order would be needless repeated work, since that pace changes gradually over the course of a shift rather than instantly with each individual order.

---

## 15. Message Queues & Async Processing

![An order moves through placed, accepted, ready, picked up, and delivered stages, each transition processed asynchronously rather than blocking the customer-facing request](../images/design-food-delivery-service/1785396016553-484131486.png)

Modeling an order's lifecycle as a sequence of asynchronous stage transitions is what lets dispatch timing, prep prediction, and delivery tracking all proceed independently without any one of them blocking the others.

---

## 16. Load Balancing Strategy

![A dispatch decision is routed by the restaurant's delivery zone, so partner availability and dispatch timing for one zone are handled consistently by the same instance](../images/design-food-delivery-service/1785229985715-698103768.png)

Partitioning dispatch by delivery zone keeps a zone's own partner pool and timing decisions local to one instance, letting a busy zone during peak hours scale independently of quieter zones elsewhere.

---

## 17. Scaling Strategy

![Rising dispatch latency or a growing unmatched-order backlog, especially in one busy zone during peak hours, triggers adding more dispatch capacity for exactly that zone](../images/design-food-delivery-service/1785396016791-623810635.png)

Because demand is naturally uneven across both geography and time of day, scaling by zone lets exactly the busiest lunch- or dinner-hour regions get additional dispatch capacity without over-provisioning quieter zones or off-peak hours.

---

## 18. Database Scaling

The partner availability index is partitioned by zone and needs to stay very current, since dispatch timing depends on an accurate, near-real-time view of who is actually free and where. Order history scales as a much larger, append-heavy store, read far more for prep-time prediction and analytics than for any single live dispatch decision.

---

## 19. Consistency & Availability

![Which single partner is assigned to a given order is strongly consistent, exactly one partner unless a batch explicitly allows more; the predicted food-ready and partner-arrival times are best-effort, allowed to be somewhat off in either direction](../images/design-food-delivery-service/1785229989096-21514503.png)

Assignment correctness cannot tolerate ambiguity, a double-assigned partner is a real, disruptive failure, while a prediction being a few minutes off is an ordinary, expected margin of error inherent to estimating how quickly a kitchen will finish cooking.

---

## 20. Reliability & Fault Tolerance

![A partner canceling or going offline before pickup is detected promptly, and the order is immediately redispatched to the next best available partner rather than left stalled](../images/design-food-delivery-service/1785229990676-382183004.png)

Treating a partner cancellation as a routine, immediately-recoverable event, rather than something that stalls an order waiting for a manual fix, is what keeps a single partner's unavailability from becoming a real, visible delay for the customer.

---

## 21. Security Considerations

![A delivery marked complete is checked against location and timing evidence before payout proceeds; a suspicious claim is flagged for review instead](../images/design-food-delivery-service/1785229992291-855374108.png)

Delivery-completion fraud is this design's defining security concern, distinct from every other category's angle in this project, since a partner falsely claiming a completed delivery directly costs both the platform and a real customer who never actually received their food.

---

## 22. Monitoring & Observability

The gap between predicted and actual food-ready time, tracked per restaurant, is the clearest signal of whether prep-time prediction is staying accurate as conditions change. Dispatch-to-pickup timing variance is worth watching too, a consistently early or late pattern for a given restaurant or zone points to a prediction or partner-supply problem worth investigating directly.

---

## 23. Bottlenecks & Single Points of Failure

![A busy zone during peak meal hours with far more orders than available partners, a restaurant's prep-time prediction drifting inaccurate during an unusually busy rush, and fraudulent delivery confirmations attempting to claim payment without a genuine delivery](../images/design-food-delivery-service/1785229993878-332507993.png)

The first of these is a genuine supply-demand imbalance rather than a purely technical bottleneck, mitigated operationally by incentivizing more partners into a surging zone rather than by any dispatch algorithm change alone.

---

## 24. Trade-Offs

| Approach | Partner idle time | Food quality on arrival | Where it breaks down |
|---|---|---|---|
| Dispatch-timing optimization, matched to predicted ready time | Minimized, partners arrive close to when food is actually ready | High, minimal cooling time | Depends entirely on the prep-time prediction being reasonably accurate |
| Dispatch the nearest available partner immediately, ignoring timing | Can be high, a very close partner may sit waiting a long time | Can be poor if a far partner is closer in raw distance but slower overall | Ignores the exact problem this design exists to solve |
| Dispatch only once food is fully ready, never in advance | None, no partner ever waits | Poor, guarantees at least the full partner travel time of cooling before delivery even starts | Systematically slower deliveries than necessary for every single order |

> Dispatch-timing optimization is the right default because it is the only approach that treats both partner idle time and food quality as real, simultaneous costs worth minimizing together, rather than optimizing one at the other's expense.

---

## 25. Cost Optimization

Batching, worked out in section 7.2, is the largest efficiency gain in this design, letting one partner trip cover two nearby deliveries rather than requiring a dedicated partner for each. Caching a restaurant's prep-pace estimate avoids recomputing it from full order history on every single new order placed there.

---

## 26. Edge Cases

- A restaurant's actual prep time runs significantly longer than predicted, correctly resulting in the dispatched partner waiting rather than a broken or stalled order.
- An assigned partner cancels moments before what would have been a perfectly-timed pickup, correctly triggering an immediate redispatch rather than leaving the order stalled.
- A second order's restaurant is only slightly out of the way for an already-en-route partner, correctly evaluated for batching rather than automatically dispatching a fresh partner.
- A delivery is marked complete from a location far from the actual customer address, correctly flagged for review before payout rather than automatically approved.

---

## 27. Production Considerations

A change to the prep-time prediction model needs careful, gradual rollout with real before-and-after accuracy measurement, since a regression here directly throws off dispatch timing for every order at affected restaurants. Batching eligibility rule changes deserve particular caution, since an overly aggressive batching threshold risks meaningfully delaying either order in a pair for the sake of efficiency that was not actually worth the trade.

---

## 28. Future Improvements

A prep-time prediction model that adapts to live signals, such as a kitchen's current order queue depth and staffing, rather than only historical averages, would likely improve dispatch timing accuracy further. Smarter, multi-order batching that considers more than two orders per trip, when route geometry genuinely supports it, would extend today's pairwise batching into a more general efficient-routing problem.

---

## 29. Follow-Up Questions

- How would you make prep-time prediction adapt in real time to a kitchen becoming unusually busy?
- How would you extend batching beyond two orders per trip when route geometry genuinely supports it?
- How would you detect a delivery partner pattern consistent with systematically fraudulent delivery confirmations?

---

## 30. Final Architecture Diagram

![The complete system: an order's predicted ready time drives dispatch of the best-timed available partner, with batching able to extend an existing trip and delivery verification gating final payout, all watched by monitoring](../images/design-food-delivery-service/1785229995892-896512677.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of dispatch-timing optimization and partner exclusivity, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating the best-timed partner correctly selected over a merely closer or a much farther one, and a busy partner correctly excluded from a second, unrelated dispatch.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DispatchService dispatchService = new DispatchService();
        dispatchService.registerPartner("partner-A", 15); // 15 minutes travel time to this restaurant
        dispatchService.registerPartner("partner-B", 10); // 10 minutes travel time
        dispatchService.registerPartner("partner-C", 30); // 30 minutes travel time, far away

        // Order 1: 12 minutes of prep remaining.
        DispatchResult result1 = dispatchService.dispatch("order-1", 12);
        System.out.println("Order 1 (prep remaining 12 min) dispatched to: " + result1.partnerId + ", waste=" + result1.waste + " min");

        // Order 2: 20 minutes of prep remaining. partner-B is now busy from order 1.
        DispatchResult result2 = dispatchService.dispatch("order-2", 20);
        System.out.println("Order 2 (prep remaining 20 min) dispatched to: " + result2.partnerId + ", waste=" + result2.waste + " min");

        System.out.println("partner-B correctly excluded from order 2 (already busy): " + !result2.partnerId.equals("partner-B"));
    }
}

// The outcome of a dispatch decision: which partner was chosen, and how much
// "waste", the mismatch between their travel time and the food's ready time.
class DispatchResult {
    String partnerId;
    int waste;

    DispatchResult(String partnerId, int waste) {
        this.partnerId = partnerId;
        this.waste = waste;
    }
}

// Chooses, among currently available partners, whichever one's own travel
// time to the restaurant best matches an order's predicted remaining prep
// time, minimizing wasted partner idle time or food cooling time.
class DispatchService {
    private final Map<String, Integer> travelTimeMinutesByPartner = new LinkedHashMap<>(); // partnerId -> ETA to restaurant
    private final Set<String> busyPartners = new HashSet<>();

    void registerPartner(String partnerId, int travelTimeMinutes) {
        travelTimeMinutesByPartner.put(partnerId, travelTimeMinutes);
    }

    DispatchResult dispatch(String orderId, int remainingPrepMinutes) {
        String bestPartnerId = null;
        int bestWaste = Integer.MAX_VALUE;

        for (Map.Entry<String, Integer> entry : travelTimeMinutesByPartner.entrySet()) {
            String partnerId = entry.getKey();
            if (busyPartners.contains(partnerId)) continue; // excluded: already assigned elsewhere

            int travelTime = entry.getValue();
            int waste = Math.abs(travelTime - remainingPrepMinutes); // how far off arrival is from food-ready time
            if (waste < bestWaste) {
                bestWaste = waste;
                bestPartnerId = partnerId;
            }
        }

        busyPartners.add(bestPartnerId); // mark this partner busy, excluding them from future dispatches
        return new DispatchResult(bestPartnerId, bestWaste);
    }
}
```

**python**

```python
class DispatchResult:
    # The outcome of a dispatch decision: which partner was chosen, and how
    # much "waste", the mismatch between their travel time and the food's
    # ready time.
    def __init__(self, partner_id, waste):
        self.partner_id = partner_id
        self.waste = waste


class DispatchService:
    # Chooses, among currently available partners, whichever one's own travel
    # time to the restaurant best matches an order's predicted remaining prep
    # time, minimizing wasted partner idle time or food cooling time.
    def __init__(self):
        self.travel_time_minutes_by_partner = {}  # partnerId -> ETA to restaurant
        self.busy_partners = set()

    def register_partner(self, partner_id, travel_time_minutes):
        self.travel_time_minutes_by_partner[partner_id] = travel_time_minutes

    def dispatch(self, order_id, remaining_prep_minutes):
        best_partner_id = None
        best_waste = float('inf')

        for partner_id, travel_time in self.travel_time_minutes_by_partner.items():
            if partner_id in self.busy_partners:
                continue  # excluded: already assigned elsewhere

            waste = abs(travel_time - remaining_prep_minutes)  # how far off arrival is from food-ready time
            if waste < best_waste:
                best_waste = waste
                best_partner_id = partner_id

        self.busy_partners.add(best_partner_id)  # mark this partner busy, excluding them from future dispatches
        return DispatchResult(best_partner_id, best_waste)


def main():
    dispatch_service = DispatchService()
    dispatch_service.register_partner("partner-A", 15)  # 15 minutes travel time to this restaurant
    dispatch_service.register_partner("partner-B", 10)  # 10 minutes travel time
    dispatch_service.register_partner("partner-C", 30)  # 30 minutes travel time, far away

    # Order 1: 12 minutes of prep remaining.
    result1 = dispatch_service.dispatch("order-1", 12)
    print(f"Order 1 (prep remaining 12 min) dispatched to: {result1.partner_id}, waste={result1.waste} min")

    # Order 2: 20 minutes of prep remaining. partner-B is now busy from order 1.
    result2 = dispatch_service.dispatch("order-2", 20)
    print(f"Order 2 (prep remaining 20 min) dispatched to: {result2.partner_id}, waste={result2.waste} min")

    print("partner-B correctly excluded from order 2 (already busy):", result2.partner_id != "partner-B")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <set>
#include <string>
#include <climits>
#include <cstdlib>
using namespace std;

// The outcome of a dispatch decision: which partner was chosen, and how much
// "waste", the mismatch between their travel time and the food's ready time.
struct DispatchResult {
    string partnerId;
    int waste;
};

// Chooses, among currently available partners, whichever one's own travel
// time to the restaurant best matches an order's predicted remaining prep
// time, minimizing wasted partner idle time or food cooling time.
class DispatchService {
public:
    void registerPartner(const string& partnerId, int travelTimeMinutes) {
        travelTimeMinutesByPartner[partnerId] = travelTimeMinutes;
        partnerOrder.push_back(partnerId); // preserve registration order for deterministic iteration
    }

    DispatchResult dispatch(const string& orderId, int remainingPrepMinutes) {
        string bestPartnerId = "";
        int bestWaste = INT_MAX;

        for (const auto& partnerId : partnerOrder) {
            if (busyPartners.count(partnerId)) continue; // excluded: already assigned elsewhere

            int travelTime = travelTimeMinutesByPartner[partnerId];
            int waste = abs(travelTime - remainingPrepMinutes); // how far off arrival is from food-ready time
            if (waste < bestWaste) {
                bestWaste = waste;
                bestPartnerId = partnerId;
            }
        }

        busyPartners.insert(bestPartnerId); // mark this partner busy, excluding them from future dispatches
        return {bestPartnerId, bestWaste};
    }

private:
    map<string, int> travelTimeMinutesByPartner; // partnerId -> ETA to restaurant
    vector<string> partnerOrder;
    set<string> busyPartners;
};

int main() {
    DispatchService dispatchService;
    dispatchService.registerPartner("partner-A", 15); // 15 minutes travel time to this restaurant
    dispatchService.registerPartner("partner-B", 10); // 10 minutes travel time
    dispatchService.registerPartner("partner-C", 30); // 30 minutes travel time, far away

    // Order 1: 12 minutes of prep remaining.
    DispatchResult result1 = dispatchService.dispatch("order-1", 12);
    cout << "Order 1 (prep remaining 12 min) dispatched to: " << result1.partnerId << ", waste=" << result1.waste << " min" << endl;

    // Order 2: 20 minutes of prep remaining. partner-B is now busy from order 1.
    DispatchResult result2 = dispatchService.dispatch("order-2", 20);
    cout << "Order 2 (prep remaining 20 min) dispatched to: " << result2.partnerId << ", waste=" << result2.waste << " min" << endl;

    cout << "partner-B correctly excluded from order 2 (already busy): " << (result2.partnerId != "partner-B" ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a prep-time predictor feeding a dispatch service that selects the best-timed available partner, with a batching engine able to extend an existing trip and delivery verification gating payout.
- Capacity: millions of orders per day across many cities, hundreds of thousands of active partners, and dispatch decisions needed within seconds.
- The core techniques: dispatch-timing optimization minimizing partner-arrival-versus-food-ready mismatch, and partner exclusivity, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a zone-partitioned, near-real-time partner availability index alongside an order store carrying a live, periodically-updated prep-time estimate.
- End-to-end workflows: a normal dispatch flow and a partner-cancellation redispatch flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, exclusive partner assignment per order paired with a best-effort, approximate prep-time and arrival prediction.
- Trade-offs: dispatch-timing optimization versus dispatching the nearest partner immediately versus waiting until food is fully ready, compared directly on partner idle time and food quality on arrival.
