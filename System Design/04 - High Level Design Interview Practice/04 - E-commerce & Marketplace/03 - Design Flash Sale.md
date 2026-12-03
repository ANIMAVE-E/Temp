# Design Flash Sale

*High Level Design Interview Practice › E-commerce & Marketplace*

Difficulty: **Hard** · Asked: **High** · Companies: Flipkart, Amazon, Alibaba · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-flash-sale

## 1. Problem Statement

Design a flash sale system, the mechanism behind an event where an extremely limited quantity of a single, highly desired product goes on sale at a precise, announced instant, and millions of customers all attempt to buy it within the very same second. This category's general marketplace design already solved everyday, moderate inventory contention across multiple warehouses. This is the far more extreme case: potentially millions of simultaneous attempts to buy from a stock of perhaps only a few thousand units, where letting every single request touch the actual inventory decrement directly would collapse the system instantly.

![Millions of simultaneous requests are absorbed by a virtual waiting room, which admits only a small, sustainable trickle to actually attempt a purchase against a single authoritative stock counter](../images/design-flash-sale/1785230389810-379980861.png)

The two techniques that make this survivable are a virtual waiting room, absorbing an overwhelming spike of demand and admitting only a small, steady, sustainable batch of requests to actually attempt a purchase, and a single, authoritative, extremely fast in-memory stock counter, the one narrow point in the entire system that actually decides who gets the item, kept so simple and fast that it can process admitted attempts far quicker than the raw, unfiltered demand ever could have been handled directly.

---

## 2. Functional Requirements

A customer should be able to attempt to purchase a flash sale item the instant it goes on sale. The system should never sell more units than actually exist, no matter how extreme the simultaneous demand is. A customer who is genuinely admitted to attempt a purchase but finds the stock already gone should be told honestly and immediately that it sold out. The system should resist automated bots and scalpers attempting to unfairly claim a disproportionate share of the extremely limited stock.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second is what makes this a genuinely more extreme problem than this category's general marketplace design.

![Absolutely never oversell, survive an instantaneous massive spike, fair ordering with no unfair advantage, an extremely fast purchase decision, and resistance to automated bots](../images/design-flash-sale/1785230391811-873896076.png)

Absolutely never overselling means a famously scarce item must never be sold to more customers than genuinely exist units for, this is non-negotiable regardless of load. Surviving an instantaneous, massive spike means millions of requests can genuinely arrive within the very same second the sale opens, a load pattern unlike almost anything else in this project. Fair ordering means whoever arrives first, or whoever is chosen through a genuinely fair mechanism, should have a real chance, not whoever happens to have faster or more sophisticated tooling. An extremely fast purchase decision means the one operation actually deciding who gets the item has to complete in a tiny fraction of a second, since it is the single narrowest point the entire system passes through. And resistance to automated bots means scalpers using automated tooling must not be able to unfairly claim a disproportionate share of extremely limited stock away from genuine customers.

---

## 4. Clarifying Questions

- Should waiting room admission be strictly first-come-first-served, or a fair, randomized lottery among everyone who arrived within some initial window?
- Is bot and scalper detection itself in scope in depth, or assumed handled by an upstream trust and safety system?
- How many units are typically involved, and how does that scale of scarcity affect the admission rate the waiting room should target?
- Should a customer be limited to one purchase attempt per sale, and how should that be enforced against someone attempting to game the waiting room with multiple accounts?
- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it once a purchase attempt succeeds?

---

## 5. Assumptions & Constraints

This design assumes waiting room admission is strictly ordered, first-come-first-served among genuinely queued requests, rather than a randomized lottery, though the same underlying architecture supports either policy equally well. Payment processing is assumed to reuse the payment system this project already covers, triggered only after a purchase attempt has already succeeded against the stock counter. Bot and scalper detection is assumed to run as a pre-filter on waiting room entry itself, rather than being layered on afterward, since the entire point is keeping unfair automated traffic from ever meaningfully competing for admission at all.

---

## 6. Capacity Estimation

A real flash sale might see millions of interested customers competing for a stock of only a few thousand units, an extreme scarcity ratio unlike almost any other design in this project. The overwhelming majority of total demand can genuinely arrive within the very first second the sale opens, a load spike far sharper than ordinary, gradually-building traffic. The actual purchase decision itself, checking and decrementing the single authoritative counter, needs to complete in single-digit milliseconds, since it is the one operation every admitted request has to pass through.

![Millions of interested customers competing for a stock of only a few thousand units, the overwhelming majority of demand arriving within the first second, a single-digit-millisecond purchase decision, and a waiting room absorbing demand the purchase path could never handle directly](../images/design-flash-sale/1785230393514-552287364.png)

---

## 7. High-Level Architecture

An incoming request the instant the sale opens is absorbed by a virtual waiting room, which admits only a small, steady batch per tick to the purchase service. Each admitted request attempts to buy against a single, authoritative in-memory stock counter, the one narrow point deciding success or sold-out, with a successful attempt handed off to the order service. Bot and scalper detection screens requests before they ever enter the waiting room at all.

![Incoming requests are absorbed by a virtual waiting room, admitted in small batches to the purchase service, which decides success or sold-out against a single authoritative stock counter](../images/design-flash-sale/1785396018264-726081832.png)

### 7.1 The Virtual Waiting Room

Every incoming request the instant the sale opens is placed into a fair, ordered waiting room rather than being allowed to touch the actual purchase logic directly. Only a small, sustainable batch is admitted per tick to actually attempt a purchase, while everyone else simply keeps waiting, never adding load to the one narrow, critical path deciding who gets the item.

![An incoming request is placed into a fair, ordered waiting room, with only a small, sustainable batch admitted per tick to actually attempt a purchase](../images/design-flash-sale/1785396018265-927018172.png)

### 7.2 The Single Authoritative Counter

An admitted request attempts to buy against one single, authoritative, extremely fast in-memory counter. If stock remains, it is decremented atomically and the purchase succeeds; if the counter has already reached zero, the attempt fails immediately, this is the one point in the entire system where overselling would actually happen if it were ever allowed to.

![An admitted request checks and atomically decrements a single authoritative counter; stock remaining means success, an already-zero counter means an immediate, honest sold-out](../images/design-flash-sale/1785230398468-850758148.png)

### 7.3 Admitted But Sold Out

Being admitted from the waiting room is not itself a guarantee of success, an admitted request still has to race the single counter against every other admitted request ahead of it. A request that loses that race is told honestly and immediately that the item sold out, a genuinely different, more informative outcome than never having been admitted at all.

![A genuinely admitted request can still lose the race against the single counter if stock already reached zero, honestly told sold out rather than left wondering what happened](../images/design-flash-sale/1785396018031-738470510.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Virtual Waiting Room | Absorbs the initial demand spike and admits requests in small, steady batches | Protects the narrow purchase path from being overwhelmed directly | Scales its own capacity independently of the fixed admission rate |
| Purchase Service | Coordinates an admitted request's attempt against the stock counter | The bridge between admission and the actual purchase decision | Scales with admission rate, which is deliberately capped |
| Single Authoritative Stock Counter | The one, fast, in-memory source of truth for remaining stock | This is where the no-overselling guarantee is actually enforced | Deliberately never parallelized for one scarce item, made highly available instead |
| Order Service | Converts a successful purchase attempt into a real order | What actually happens once a customer has genuinely secured the item | Scales with successful-purchase volume, which is inherently bounded by total stock |
| Bot and Scalper Detection | Screens requests for automated, unfair purchasing patterns before waiting room entry | Keeps automated tooling from unfairly dominating extremely limited admission slots | Runs as a pre-filter, scales with total incoming request volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /flashsale/:itemId/join | POST | Join the waiting room for a flash sale item |
| /flashsale/:itemId/status | GET | Check whether this customer has been admitted yet |
| /flashsale/:itemId/purchase | POST | Attempt an actual purchase, only callable once admitted |

The purchase endpoint is deliberately only reachable once a customer has actually been admitted, enforcing the waiting room's protective role directly in the API design rather than merely as an internal implementation detail.

---

## 10. Database Design

![FlashSaleItem, StockCounter holding the single authoritative remaining count, and PurchaseAttempt recording every attempt and whether it succeeded](../images/design-flash-sale/1785230402021-708348807.png)

StockCounter is deliberately a single row per flash sale item, never sharded or partitioned, since the entire point of this design is that exactly one authoritative decision point exists for a single, extremely scarce resource.

---

## 11. Data Modeling Decisions

The stock counter is modeled as a single, in-memory value rather than a traditional, disk-backed database row updated per request, since the extreme throughput and latency requirements here rule out a per-request database transaction entirely. Every purchase attempt, successful or not, is still durably recorded, giving a complete, honest record of who attempted to buy and who actually succeeded, useful both for customer support and for detecting unusual, potentially bot-driven patterns after the fact.

---

## 12. High-Level Data Flow

### 12.1 Admission Flow

![A request is enqueued fairly, admitted in a small batch, and succeeds against the stock counter while it still has remaining units](../images/design-flash-sale/1785230403727-167405909.png)

### 12.2 Sold Out Flow

![A request admitted after the stock counter already reached zero is honestly told sold out, despite having genuinely been admitted](../images/design-flash-sale/1785230405443-228187638.png)

---

## 13. Detailed Workflows

The happy path is the admission flow above, a request cleanly enqueued, admitted, and successfully purchasing while stock remains. The workflow worth walking through separately is a request admitted after the stock has already run out, being admitted from the waiting room is deliberately not itself a promise of success, it is only a fair chance to actually compete for the remaining stock, and a request that loses that final race against the single counter is told honestly, immediately, and without ambiguity that the item is gone.

---

## 14. Caching Strategy

![The sale's countdown and product page, viewed by an enormous number of customers before the sale even opens, is served entirely from CDN cache, never touching the purchase path at all](../images/design-flash-sale/1785230407033-165138868.png)

Caching the pre-sale countdown page as aggressively as possible is what keeps the enormous volume of customers simply waiting for the sale to start from ever adding any load at all to the actual, far more sensitive purchase infrastructure.

---

## 15. Message Queues & Async Processing

![Every incoming request is placed into a strictly ordered waiting room queue, with fixed-size batches admitted on a steady tick](../images/design-flash-sale/1785230408592-996182434.png)

The waiting room queue itself is the entire mechanism converting an impossible, instantaneous flood of demand into a manageable, steady trickle the single authoritative counter can actually keep up with.

---

## 16. Load Balancing Strategy

![Every admitted purchase attempt for this one flash sale item is routed to the exact same single authoritative counter, deliberately never split or partitioned](../images/design-flash-sale/1785230410192-307278229.png)

This is the sharpest departure from almost every other design in this project, there is no load balancing across the actual decision point at all, one scarce item genuinely needs exactly one authoritative source of truth, and splitting it would directly reintroduce the overselling risk this entire design exists to prevent.

---

## 17. Scaling Strategy

![A waiting room queue growing far beyond what admission ticks can drain triggers adding more waiting room capacity, while the admission rate into the single counter deliberately stays fixed](../images/design-flash-sale/1785396018265-695598330.png)

Scaling here means growing the waiting room's own capacity to hold and fairly order an enormous queue, never scaling the single authoritative counter itself, which is deliberately kept as one, simple, unparallelized decision point by design.

---

## 18. Database Scaling

The stock counter deliberately does not scale in the ordinary, horizontal sense at all, it stays a single, in-memory value made highly available through fast replication and failover rather than partitioned for throughput. Purchase attempt records, by contrast, scale as an ordinary, append-heavy audit log, read far more for analysis than for any single live purchase decision.

---

## 19. Consistency & Availability

![The single authoritative stock counter's exact remaining value is strongly consistent, zero tolerance for overselling; a specific customer's own displayed position in the waiting room is approximate, a brief display lag is acceptable](../images/design-flash-sale/1785230413411-40724821.png)

The one piece of state this entire design cannot compromise on is the stock counter itself, while a customer seeing their own queue position update every few seconds rather than instantly is a completely acceptable, ordinary user-experience trade-off.

---

## 20. Reliability & Fault Tolerance

![The single stock counter's own host becoming unavailable mid-sale fails over immediately to a hot standby holding the exact same, already-synchronized count, continuing the sale without ever risking a double-sold unit](../images/design-flash-sale/1785230415212-276941362.png)

Because the counter is deliberately a single, unparallelized decision point, its own availability is uniquely critical, and it needs real, fast, hot-standby failover, not merely the ordinary replication used elsewhere in this project, since even a brief gap here directly risks either an outage or a double-sold unit.

---

## 21. Security Considerations

![A request matching known automated bot or scalper patterns is blocked or deprioritized before ever entering the waiting room; an ordinary customer request is treated normally](../images/design-flash-sale/1785230417547-969705189.png)

Bot and scalper resistance is this design's defining security concern, distinct from every other category's angle in this project, since an extremely scarce item is a uniquely attractive target for automated tooling specifically built to unfairly claim a disproportionate share of it away from genuine customers.

---

## 22. Monitoring & Observability

The single stock counter's own health and latency is the single most important thing to watch in the entire system, since every admitted request depends on it directly and it has no parallel fallback by design. Waiting room queue depth and admission rate are worth tracking too, a queue growing far faster than it drains signals demand genuinely outpacing what the design was sized for.

---

## 23. Bottlenecks & Single Points of Failure

![The single authoritative stock counter itself, since it fundamentally cannot be parallelized for one scarce item, the waiting room being overwhelmed by demand beyond even its own absorption capacity, and automated bots attempting to claim a disproportionate share of extremely limited stock](../images/design-flash-sale/1785230419322-704809194.png)

The first of these is not a flaw to be engineered away, it is a structural, deliberate property of this design, exactly like the stock exchange's single-writer-per-symbol constraint elsewhere in this project, fairness and correctness for one scarce resource genuinely require exactly one authoritative decision point, not more parallelism.

---

## 24. Trade-Offs

| Approach | Overselling risk | Fairness under extreme demand | Where it breaks down |
|---|---|---|---|
| Virtual waiting room with a single authoritative counter | None, exactly one decision point enforces the limit | Strong, admission order is fair and the purchase decision is honest | The counter's own availability becomes uniquely critical |
| Let every request hit the inventory directly, no waiting room at all | High, massive contention risks both overselling and outright system collapse | Poor, whoever has faster tooling wins regardless of fairness | Cannot survive anywhere close to the actual demand spike |
| Randomized lottery among all requests received within a fixed window | None, same single counter enforcement | Different notion of fairness, equal chance rather than first-come-first-served | Requires collecting a full window of requests before resolving any of them |

> A virtual waiting room feeding a single authoritative counter is the right default because it is the only approach that survives an instantaneous, massive demand spike at all while still guaranteeing the one thing that actually matters, the exact scarce stock is never oversold.

---

## 25. Cost Optimization

The virtual waiting room itself is the largest cost optimization in this design, converting what would otherwise require provisioning for an impossible, instantaneous full-demand spike into a bounded, sustainable admission rate. Aggressively caching the pre-sale countdown page avoids the enormous volume of pre-sale traffic ever reaching, or needing to be provisioned for, the far more sensitive purchase infrastructure at all.

---

## 26. Edge Cases

- A customer is admitted from the waiting room but the stock counter has already reached zero, correctly told sold out honestly rather than left in an ambiguous or erroring state.
- The stock counter's own host fails at the exact moment of a purchase attempt, correctly failed over to a hot standby with the identical, already-synchronized count, never risking a double sale.
- An automated bot attempts to join the waiting room many times from different accounts, correctly detected and blocked or deprioritized rather than gaining a disproportionate share of admission slots.
- Demand for the sale turns out to be far lower than the stock available, correctly resulting in every genuine request succeeding, the waiting room mechanism simply never becomes a bottleneck at all.

---

## 27. Production Considerations

A change to the single stock counter's own logic needs the most rigorous possible testing in the entire system, since any bug there risks either an outright oversell or a customer being wrongly denied a genuinely available unit, both real, high-visibility failures for a high-profile event. Waiting room admission rate tuning deserves careful, data-driven calibration ahead of a real sale, an admission rate set too low frustrates customers with unnecessary waiting, while one set too high risks overwhelming the single counter after all.

---

## 28. Future Improvements

A randomized lottery admission policy, rather than strict first-come-first-served, could be layered on top of this same architecture for events where an even playing field matters more than raw arrival speed. Real-time, adaptive admission rate tuning, adjusting the batch size per tick based on the single counter's own observed live latency, would let the system safely admit faster when the counter has headroom and more conservatively when it does not.

---

## 29. Follow-Up Questions

- How would you extend this design to support a randomized lottery admission policy instead of strict first-come-first-served?
- How would you design real-time, adaptive admission rate tuning based on the single counter's own observed live latency?
- How would you detect a sophisticated bot that closely mimics genuine human request timing and behavior?

---

## 30. Final Architecture Diagram

![The complete system: incoming requests are absorbed by a virtual waiting room and admitted in small batches to race a single authoritative stock counter, with bot detection screening entry and monitoring watching the one critical decision point closely](../images/design-flash-sale/1785230420983-849485705.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the virtual waiting room and single authoritative stock counter, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating fair, batched admission, the counter correctly selling exactly the available stock and no more, and later-admitted customers being honestly told sold out.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        FlashSale sale = new FlashSale(3); // only 3 units available

        // 10 customers join the waiting room in arrival order.
        for (int i = 1; i <= 10; i++) {
            sale.joinWaitingRoom("customer-" + i);
        }

        // Admission proceeds in fixed-size batches of 5 per tick.
        List<String> tick1 = sale.admitNextBatch(5);
        System.out.println("Tick 1 admitted: " + tick1);
        for (String customerId : tick1) {
            System.out.println("  " + customerId + ": " + (sale.attemptPurchase(customerId) ? "SUCCESS" : "SOLD_OUT"));
        }

        List<String> tick2 = sale.admitNextBatch(5);
        System.out.println("Tick 2 admitted: " + tick2);
        for (String customerId : tick2) {
            System.out.println("  " + customerId + ": " + (sale.attemptPurchase(customerId) ? "SUCCESS" : "SOLD_OUT"));
        }

        System.out.println("Total successful purchases (should be exactly 3, matching available stock): " + sale.successfulPurchaseCount());
        System.out.println("Remaining stock (should be exactly 0): " + sale.remainingStock());
    }
}

// A flash sale: a virtual waiting room admitting requests in fair, ordered
// batches, and a single authoritative in-memory stock counter that every
// admitted request races against, never selling more than the available stock.
class FlashSale {
    private final Queue<String> waitingRoom = new LinkedList<>(); // strictly ordered, first-come-first-served
    private int remainingStock;
    private int successfulPurchases = 0;

    FlashSale(int initialStock) {
        this.remainingStock = initialStock;
    }

    void joinWaitingRoom(String customerId) {
        waitingRoom.add(customerId);
    }

    // Admits up to batchSize customers from the front of the waiting room.
    List<String> admitNextBatch(int batchSize) {
        List<String> admitted = new ArrayList<>();
        for (int i = 0; i < batchSize && !waitingRoom.isEmpty(); i++) {
            admitted.add(waitingRoom.poll());
        }
        return admitted;
    }

    // The single authoritative decision: succeeds only if stock genuinely remains.
    boolean attemptPurchase(String customerId) {
        if (remainingStock <= 0) {
            return false; // sold out, even though this customer was genuinely admitted
        }
        remainingStock--; // atomic decrement, the one operation that actually enforces the limit
        successfulPurchases++;
        return true;
    }

    int remainingStock() {
        return remainingStock;
    }

    int successfulPurchaseCount() {
        return successfulPurchases;
    }
}
```

**python**

```python
from collections import deque


class FlashSale:
    # A flash sale: a virtual waiting room admitting requests in fair, ordered
    # batches, and a single authoritative in-memory stock counter that every
    # admitted request races against, never selling more than the available stock.
    def __init__(self, initial_stock):
        self.waiting_room = deque()  # strictly ordered, first-come-first-served
        self.remaining_stock = initial_stock
        self.successful_purchases = 0

    def join_waiting_room(self, customer_id):
        self.waiting_room.append(customer_id)

    def admit_next_batch(self, batch_size):
        admitted = []
        for _ in range(batch_size):
            if not self.waiting_room:
                break
            admitted.append(self.waiting_room.popleft())
        return admitted

    def attempt_purchase(self, customer_id):
        if self.remaining_stock <= 0:
            return False  # sold out, even though this customer was genuinely admitted
        self.remaining_stock -= 1  # atomic decrement, the one operation that actually enforces the limit
        self.successful_purchases += 1
        return True

    def remaining_stock_count(self):
        return self.remaining_stock

    def successful_purchase_count(self):
        return self.successful_purchases


def main():
    sale = FlashSale(3)  # only 3 units available

    # 10 customers join the waiting room in arrival order.
    for i in range(1, 11):
        sale.join_waiting_room(f"customer-{i}")

    # Admission proceeds in fixed-size batches of 5 per tick.
    tick1 = sale.admit_next_batch(5)
    print("Tick 1 admitted:", tick1)
    for customer_id in tick1:
        print(f"  {customer_id}:", "SUCCESS" if sale.attempt_purchase(customer_id) else "SOLD_OUT")

    tick2 = sale.admit_next_batch(5)
    print("Tick 2 admitted:", tick2)
    for customer_id in tick2:
        print(f"  {customer_id}:", "SUCCESS" if sale.attempt_purchase(customer_id) else "SOLD_OUT")

    print("Total successful purchases (should be exactly 3, matching available stock):", sale.successful_purchase_count())
    print("Remaining stock (should be exactly 0):", sale.remaining_stock_count())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <deque>
#include <vector>
#include <string>
using namespace std;

// A flash sale: a virtual waiting room admitting requests in fair, ordered
// batches, and a single authoritative in-memory stock counter that every
// admitted request races against, never selling more than the available stock.
class FlashSale {
public:
    FlashSale(int initialStock) : remainingStock(initialStock), successfulPurchases(0) {}

    void joinWaitingRoom(const string& customerId) {
        waitingRoom.push_back(customerId); // strictly ordered, first-come-first-served
    }

    vector<string> admitNextBatch(int batchSize) {
        vector<string> admitted;
        for (int i = 0; i < batchSize && !waitingRoom.empty(); i++) {
            admitted.push_back(waitingRoom.front());
            waitingRoom.pop_front();
        }
        return admitted;
    }

    bool attemptPurchase(const string& customerId) {
        if (remainingStock <= 0) {
            return false; // sold out, even though this customer was genuinely admitted
        }
        remainingStock--; // atomic decrement, the one operation that actually enforces the limit
        successfulPurchases++;
        return true;
    }

    int remainingStockCount() {
        return remainingStock;
    }

    int successfulPurchaseCount() {
        return successfulPurchases;
    }

private:
    deque<string> waitingRoom;
    int remainingStock;
    int successfulPurchases;
};

int main() {
    FlashSale sale(3); // only 3 units available

    // 10 customers join the waiting room in arrival order.
    for (int i = 1; i <= 10; i++) {
        sale.joinWaitingRoom("customer-" + to_string(i));
    }

    // Admission proceeds in fixed-size batches of 5 per tick.
    vector<string> tick1 = sale.admitNextBatch(5);
    cout << "Tick 1 admitted: ";
    for (const auto& c : tick1) cout << c << " ";
    cout << endl;
    for (const auto& customerId : tick1) {
        cout << "  " << customerId << ": " << (sale.attemptPurchase(customerId) ? "SUCCESS" : "SOLD_OUT") << endl;
    }

    vector<string> tick2 = sale.admitNextBatch(5);
    cout << "Tick 2 admitted: ";
    for (const auto& c : tick2) cout << c << " ";
    cout << endl;
    for (const auto& customerId : tick2) {
        cout << "  " << customerId << ": " << (sale.attemptPurchase(customerId) ? "SUCCESS" : "SOLD_OUT") << endl;
    }

    cout << "Total successful purchases (should be exactly 3, matching available stock): " << sale.successfulPurchaseCount() << endl;
    cout << "Remaining stock (should be exactly 0): " << sale.remainingStockCount() << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a virtual waiting room absorbing an extreme demand spike and admitting requests in small, steady batches to race a single authoritative in-memory stock counter.
- Capacity: millions of customers competing for a stock of only a few thousand units, with the overwhelming majority of demand arriving within the first second.
- The core techniques: fair, batched admission control and a single authoritative stock counter, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a single, in-memory, unparallelized stock counter made highly available through fast failover, alongside a durable, append-heavy purchase attempt log.
- End-to-end workflows: a normal admission-and-purchase flow and an admitted-but-sold-out flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, zero-tolerance-for-overselling stock counter, paired with an approximate, display-only waiting room position.
- Trade-offs: a virtual waiting room with a single counter versus letting every request hit inventory directly versus a randomized lottery admission policy, compared directly on overselling risk and fairness under extreme demand.
