# Design Amazon

*High Level Design Interview Practice › E-commerce & Marketplace*

Difficulty: **Hard** · Asked: **High** · Companies: Amazon, Flipkart, Shopify · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-amazon

## 1. Problem Statement

Design a general e-commerce marketplace like Amazon, letting customers browse an enormous catalog, add items to a cart, and check out, while a single product can be fulfilled from any of several independent warehouses. The hard problem this design centers on is neither browsing nor payment, both largely solved elsewhere in this project, it is inventory itself: reserving stock across multiple warehouses without ever overselling a product, while still giving a genuine, in-progress checkout a fair window to complete, without letting an abandoned cart permanently lock away stock other customers could have bought.

![Adding an item to a cart reserves it from whichever warehouse has sufficient stock, with a time-limited hold that either converts to a real sale on checkout or releases the stock back automatically if it expires unclaimed](../images/design-amazon/1785207927929-769897064.png)

The two techniques that solve this are multi-warehouse inventory selection, checking candidate warehouses for a product in priority order and reserving from the first one with sufficient stock, and time-limited cart holds, reserving stock the moment it enters a cart but only for a bounded window, converting to a permanent sale on successful checkout or automatically releasing back to inventory if that window passes unclaimed.

---

## 2. Functional Requirements

A customer should be able to browse a catalog and add items to a cart. Adding an item to a cart should reserve its inventory from an appropriate warehouse, without allowing the product to be oversold across all warehouses combined. A cart reservation that is never converted into a completed checkout within a reasonable window should automatically release its held inventory back. A completed checkout should convert its held reservation into a real, permanent order that is never released.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are in direct tension with each other for exactly the same underlying inventory.

![Never oversell a product, fair access with no cart hoarding, correctness across many warehouses and sellers, fast browsing at enormous catalog scale, and trustworthy sellers and listings](../images/design-amazon/1785207931862-20011181.png)

Never overselling means two different customers must never both successfully complete a purchase for the very last unit of something. Fair access, no cart hoarding means simply adding an item to a cart and never actually checking out must not permanently block other customers from buying stock that is, in reality, still available. Correctness across many warehouses and sellers means the same product can genuinely be fulfilled from any of several independent inventory pools, not just one. Fast browsing at enormous catalog scale means viewing product listings has to stay fast regardless of how large the total catalog and inventory actually are. And trustworthy sellers and listings means a marketplace hosting many independent sellers needs real, active protection against fraudulent or counterfeit listings reaching real customers.

---

## 4. Clarifying Questions

- How long should a cart hold last before expiring unclaimed, and should that window vary by product demand?
- How should the best candidate warehouse be chosen for a given customer, purely by proximity, by cost, or some combination?
- Is an extreme, single-instant surge of demand, such as a flash sale, in scope for this design, or handled by a separate, dedicated design for that scenario?
- Is seller verification and counterfeit listing detection itself in scope in depth, or assumed handled by an upstream trust and safety system?
- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it?

---

## 5. Assumptions & Constraints

This design assumes payment processing reuses the payment system this project already covers, and focuses instead on what is genuinely central here, multi-warehouse inventory reservation. An extreme, single-instant demand surge, such as a flash sale for one specific, scarce item, is assumed out of scope, treated as a separate, dedicated design elsewhere in this category built around that far more extreme contention pattern. A cart hold is assumed to last a fixed, modest window, long enough for a genuine checkout attempt, short enough that an abandoned cart does not meaningfully lock away real stock.

---

## 6. Capacity Estimation

A platform at real scale might list hundreds of millions of distinct products, with a single popular product often stocked across many independent warehouses. Cart additions vastly outnumber completed checkouts, since browsing and cart abandonment are both far more common than an actual purchase. A typical cart hold lasts on the order of minutes before expiring unclaimed if checkout never completes, long enough for a real customer to finish paying, short enough to avoid meaningfully starving other buyers of genuinely available stock.

![Hundreds of millions of distinct products, a single popular product stocked across many independent warehouses, cart additions vastly outnumbering completed checkouts, and cart holds lasting on the order of minutes before expiring unclaimed](../images/design-amazon/1785207934979-577351371.png)

---

## 7. High-Level Architecture

A customer browses the catalog service and adds an item to their cart through the cart service, which asks the multi-warehouse inventory selector to reserve the needed quantity, checking candidate warehouses in priority order until one has sufficient stock. That reservation becomes a time-limited hold; completing checkout, through the payment system, converts it into a permanent order via fulfillment, while letting the hold simply expire releases the reserved stock back automatically.

![A cart addition triggers the inventory selector to reserve stock from the best candidate warehouse as a time-limited hold, converting to a permanent order on checkout or releasing back automatically if it expires unclaimed](../images/design-amazon/1785207941062-836511523.png)

### 7.1 Multi-Warehouse Inventory Selection

When a customer needs a quantity of a product reserved, the best candidate warehouse, such as the nearest one to them, is checked first; if it has sufficient stock, the reservation is made there, otherwise the next best candidate warehouse is tried instead, continuing until one succeeds or every warehouse has been exhausted.

![A reservation checks the best candidate warehouse first and falls through to the next best one if it lacks sufficient stock, continuing until one succeeds or all have been exhausted](../images/design-amazon/1785396513110-819876219.png)

### 7.2 Time-Limited Cart Holds

Adding an item to a cart reserves its inventory immediately, but only as a time-limited hold, not an outright, permanent sale. If checkout completes before that hold expires, the reservation converts into a real order; if it never completes, the hold expires and its reserved stock is automatically released back, available for other customers again.

![A cart addition reserves inventory as a time-limited hold, converting to a permanent sale on timely checkout or releasing the stock back automatically if the hold expires unclaimed](../images/design-amazon/1785207955155-407005029.png)

### 7.3 Checkout Conversion

Completing checkout for a held reservation converts it into a genuine, permanent order, that specific inventory is never released back, since it has actually, truly been sold, distinct from an expired hold's stock, which returns to being available.

![Completing checkout converts a temporary hold into a genuine, permanent order, and that inventory is never released back since it has actually been sold](../images/design-amazon/1785207967332-767563925.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Catalog Service | Serves product listing and search pages | The entry point for how customers actually discover a product | Scales with browsing volume, heavily cached |
| Cart Service | Manages a customer's cart and coordinates inventory holds | Where a customer's in-progress purchase intent is actually tracked | Scales with cart activity, partitioned by customer |
| Multi-Warehouse Inventory Selector | Chooses and reserves from the best candidate warehouse with sufficient stock | This is where the no-overselling guarantee is actually enforced | Scales with reservation volume, partitioned by product |
| Cart Hold Store | Durably tracks each active hold's quantity, warehouse, and expiry | The record a background sweep and checkout completion both depend on | Partitioned by product, short retention per hold |
| Order Fulfillment | Converts a completed checkout into packing, shipping, and delivery | What actually turns a paid order into a real, delivered package | Scales with completed order volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /cart/items | POST | Add an item to the cart, reserving inventory as a time-limited hold |
| /cart/checkout | POST | Complete checkout, converting active holds into a permanent order |
| /products/:productId/availability | GET | Check a product's combined available stock across all its warehouses |

The availability endpoint deliberately reports combined stock across every warehouse a product is stocked in, reflecting the same multi-warehouse view the reservation logic itself actually reasons about.

---

## 10. Database Design

![Product, WarehouseInventory tracking each warehouse's own available stock and version, and CartHold recording an active, time-limited reservation](../images/design-amazon/1785396018265-903555783.png)

WarehouseInventory's own version column is exactly what the multi-warehouse selector's reservation check depends on, an optimistic compare-and-swap per warehouse, the same pattern this project's digital wallet and Airbnb designs already established for a different kind of contended resource.

---

## 11. Data Modeling Decisions

Inventory is modeled per warehouse, per product, rather than as one combined, platform-wide stock count, since a reservation genuinely has to commit to one specific fulfilling warehouse, not an abstract, aggregated number. Cart holds are modeled as their own, separate, short-lived records rather than directly mutating a permanent order table, since a hold is explicitly a tentative, reversible state, unlike a completed order.

---

## 12. High-Level Data Flow

### 12.1 Add To Cart Flow

![Adding an item to the cart reserves it from the best candidate warehouse as a time-limited hold](../images/design-amazon/1785209277935-605751639.png)

### 12.2 Hold Expiry Flow

![An unclaimed hold's time limit elapsing releases its reserved quantity back to the warehouse, available to other customers again](../images/design-amazon/1785209312438-32601754.png)

---

## 13. Detailed Workflows

The happy path is the add-to-cart flow above, a clean reservation from the best available warehouse, held until checkout. The workflow worth walking through separately is a customer who adds an item to their cart and never returns, their hold sits reserved for its full duration, genuinely unavailable to anyone else during that window, but the moment it expires, the exact quantity they had held becomes available to other customers again, exactly the fairness guarantee that keeps an abandoned cart from permanently locking away real stock.

---

## 14. Caching Strategy

![A product listing page is served from a recent cache when available; an expired or first view reads fresh from the catalog service, then caches the result](../images/design-amazon/1785208013208-276955802.png)

Catalog browsing is an ideal, heavy caching target, since the same popular product's listing page is viewed by an enormous number of different customers far more often than its underlying details actually change, unlike the inventory reservation decision itself, which always needs to read live, current stock.

---

## 15. Message Queues & Async Processing

![A completed checkout is queued for fulfillment, processed by workers that pack, ship, and notify the customer](../images/design-amazon/1785208025720-537130799.png)

Queuing fulfillment keeps checkout itself fast and focused purely on payment and inventory conversion, with the actual physical packing and shipping process handled independently afterward.

---

## 16. Load Balancing Strategy

![An inventory reservation request is routed by hashing the product id, so every operation on one product's inventory is handled consistently](../images/design-amazon/1785208034307-750723540.png)

Partitioning by product keeps a specific product's reservation logic, across all its warehouses, strictly local to one partition, letting an especially popular product be handled without needing coordination across every other product on the platform.

---

## 17. Scaling Strategy

![Rising reservation retry rates or catalog read latency, especially for one very popular product, triggers adding more inventory or catalog capacity for exactly that product](../images/design-amazon/1785208046441-970582250.png)

Because reservation contention concentrates on a small fraction of especially popular products, scaling out targets exactly where real pressure shows up, rather than uniformly provisioning for a worst case across the entire catalog.

---

## 18. Database Scaling

Warehouse inventory is partitioned by product and warehouse, and replicated for durability, since a lost or duplicated reservation is a genuine, disruptive failure for a real customer. The catalog store is partitioned by product and heavily read-optimized, since it is read far more often than any single product's details actually change.

---

## 19. Consistency & Availability

![Exactly how much stock a specific warehouse currently has reserved or available is strongly consistent, an atomic reservation check; what a product's listing page currently shows is eventually consistent, a brief staleness window for browsing is acceptable](../images/design-amazon/1785208055560-777040091.png)

This mirrors the same consistency split this project's Airbnb design used for booking versus search, the state a hard no-overselling guarantee actually depends on is strongly consistent, while a secondary, display-oriented catalog view can tolerate the small, ordinary lag that keeps browsing fast.

---

## 20. Reliability & Fault Tolerance

![An expired hold that an active timer failed to release is still found and released by a periodic background sweep, rather than staying reserved forever](../images/design-amazon/1785208067152-105689803.png)

Relying on a background sweep as a safety net, rather than only an active, per-hold timer that could itself fail, is what guarantees an expired hold's stock is eventually released even if the primary expiry mechanism has some kind of transient failure.

---

## 21. Security Considerations

![A new or updated seller listing is checked against seller verification and counterfeit detection before it reaches real customers; a suspicious one is flagged or blocked instead](../images/design-amazon/1785208079073-824303025.png)

Seller and listing trust is this design's defining security concern, distinct from every other category's angle in this project, since a marketplace hosting many independent, sometimes-unknown sellers has a real, ongoing risk of counterfeit goods or fraudulent listings that a single-seller retail model would never need to guard against.

---

## 22. Monitoring & Observability

Reservation retry and failure rate, per product, is the clearest signal of genuine, real-world inventory contention worth watching, a product retrying constantly during a specific window is a meaningful, actionable signal. Hold expiry rate is worth tracking too, an unusually high rate of unclaimed, expired holds for a specific product might point to a checkout friction problem worth investigating separately from inventory itself.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely popular product seeing many simultaneous reservation attempts across all its warehouses, a background sweep falling behind and leaving expired holds unreleased longer than intended, and fraudulent or counterfeit listings from a bad-actor seller reaching real customers](../images/design-amazon/1785208085622-62422854.png)

The first of these, while real, is deliberately not this design's primary focus, an extreme, single-instant demand spike for one scarce item is treated as a separate, dedicated design elsewhere in this category, built specifically around that far more extreme contention pattern.

---

## 24. Trade-Offs

| Approach | Protection against overselling | Fairness against cart hoarding | Where it breaks down |
|---|---|---|---|
| Time-limited cart holds with multi-warehouse selection | Strong, reservation happens atomically per warehouse at add-to-cart time | Good, an abandoned cart releases its hold automatically | Requires a sensible hold duration, too short frustrates genuine slow checkouts |
| Reserve inventory only at checkout, never at add-to-cart | Weaker, an item can be in many carts at once with no reservation until the last moment | Excellent, nothing is ever locked by an abandoned cart | A customer can add an item to their cart and then be told it is unavailable at checkout, a poor experience |
| Permanently reserve at add-to-cart, never expire | Strong | Poor, an abandoned cart can lock away real stock indefinitely | Genuinely available stock becomes artificially unavailable to real, ready-to-buy customers |

> Time-limited cart holds are the right default because they are the only approach that gives a genuine, in-progress checkout real inventory protection while still guaranteeing an abandoned cart cannot lock stock away from other customers forever.

---

## 25. Cost Optimization

Heavy catalog caching is the largest read-side cost optimization here, since browsing volume vastly outweighs actual inventory-changing activity. Partitioning reservation logic by product, rather than a single, platform-wide inventory lock, avoids unnecessary coordination overhead for the overwhelming majority of products that never see genuine contention at all.

---

## 26. Edge Cases

- A product's combined stock across all warehouses is just barely enough for one more customer's cart addition, correctly reserved from whichever warehouse actually has it, even if that is not the customer's nearest one.
- A customer abandons their cart entirely, correctly resulting in their hold expiring and its reserved quantity becoming available to other customers again.
- A customer completes checkout in the final moments before their hold would have expired, correctly converting into a permanent order rather than racing against an untimely expiry.
- Two customers each add the last available unit of a product to their carts at nearly the same instant, correctly resulting in only one of them actually succeeding in reserving it.

---

## 27. Production Considerations

A change to cart hold duration needs careful, gradual rollout with real monitoring of both hold expiry rate and checkout completion rate, since too short a window frustrates genuine, slower checkouts, while too long a window worsens fairness for popular, contended products. Multi-warehouse selection logic changes deserve equal caution, a bug there risks either failing to find genuinely available stock or, worse, double-reserving the same units across two different warehouses.

---

## 28. Future Improvements

Demand-aware, dynamic hold durations, shortening the window for an especially popular, low-stock product while keeping a longer, more forgiving window for ordinary items, would balance fairness and checkout friction more precisely than one fixed platform-wide duration. Smarter warehouse selection, weighing shipping cost and delivery speed alongside raw proximity, would improve fulfillment efficiency beyond today's simpler nearest-warehouse-first approach.

---

## 29. Follow-Up Questions

- How would you design demand-aware, dynamic cart hold durations that shorten for especially popular, low-stock products?
- How would you extend warehouse selection to weigh shipping cost and delivery speed alongside raw proximity?
- How would you detect and respond to a coordinated wave of fraudulent or counterfeit listings from a bad-actor seller account?

---

## 30. Final Architecture Diagram

![The complete system: cart additions reserve inventory from the best candidate warehouse as a time-limited hold, converting to a permanent order through payment and fulfillment or releasing back automatically if unclaimed, all watched by monitoring](../images/design-amazon/1785208092448-883351980.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of multi-warehouse inventory reservation and time-limited cart holds, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a reservation correctly falling through to a second warehouse when the first lacks sufficient stock, an out-of-stock condition correctly detected across all warehouses combined, a hold correctly expiring and releasing stock back, and a completed checkout correctly never releasing its inventory.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        InventoryService inventory = new InventoryService();
        inventory.addWarehouse("product-1", "warehouse-east", 5);
        inventory.addWarehouse("product-1", "warehouse-west", 3);

        // Customer A reserves 4 units: warehouse-east has enough (5 >= 4).
        ReservationResult resultA = inventory.reserveForCart("product-1", 4, 0, 900000);
        System.out.println("Customer A reserves 4 units: " + resultA);

        // Customer B reserves 3 units: warehouse-east now only has 1 left (insufficient),
        // falls through to warehouse-west, which has exactly enough (3 >= 3).
        ReservationResult resultB = inventory.reserveForCart("product-1", 3, 100, 900000);
        System.out.println("Customer B reserves 3 units: " + resultB);

        // Customer C tries to reserve 2 units: warehouse-east has 1, warehouse-west has 0. Out of stock.
        ReservationResult resultC = inventory.reserveForCart("product-1", 2, 200, 900000);
        System.out.println("Customer C tries to reserve 2 units (should be out of stock): " + resultC);

        // Time passes past Customer A's hold expiry (900000) but NOT yet past Customer B's (900100),
        // since they never checked out either, only A's window has actually closed.
        inventory.expireHoldsBefore(900050);
        System.out.println("Combined available stock after A's hold expires (B's hold is still active): " + inventory.combinedAvailableStock("product-1"));

        // Customer C tries again, now that A's released stock is available.
        ReservationResult resultC2 = inventory.reserveForCart("product-1", 2, 900060, 900000);
        System.out.println("Customer C retries after A's expiry: " + resultC2);

        // Customer B completes checkout while their hold is still genuinely active: converts to a permanent sale.
        inventory.completeCheckout(resultB.holdId);
        System.out.println("Combined available stock after B's checkout (should not restore B's units): " + inventory.combinedAvailableStock("product-1"));
    }
}

// The outcome of a reservation attempt: whether it succeeded, which
// warehouse fulfilled it, and the hold id created for a successful reservation.
class ReservationResult {
    boolean success;
    String warehouseId;
    String holdId;

    ReservationResult(boolean success, String warehouseId, String holdId) {
        this.success = success;
        this.warehouseId = warehouseId;
        this.holdId = holdId;
    }

    public String toString() {
        return success ? ("RESERVED from " + warehouseId + ", hold=" + holdId) : "OUT_OF_STOCK";
    }
}

// One warehouse's stock for one product.
class WarehouseStock {
    String warehouseId;
    int availableStock;

    WarehouseStock(String warehouseId, int availableStock) {
        this.warehouseId = warehouseId;
        this.availableStock = availableStock;
    }
}

// A time-limited cart hold: a reserved quantity from a specific warehouse,
// expiring automatically if checkout is never completed.
class CartHold {
    String productId;
    String warehouseId;
    int quantity;
    long expiresAt;

    CartHold(String productId, String warehouseId, int quantity, long expiresAt) {
        this.productId = productId;
        this.warehouseId = warehouseId;
        this.quantity = quantity;
        this.expiresAt = expiresAt;
    }
}

// Manages multi-warehouse inventory reservation with time-limited cart holds:
// a reservation tries candidate warehouses in order until one has enough
// stock, and an unclaimed hold's stock is released back once it expires.
class InventoryService {
    private final Map<String, List<WarehouseStock>> warehousesByProduct = new LinkedHashMap<>();
    private final Map<String, CartHold> activeHolds = new LinkedHashMap<>();
    private int nextHoldId = 1;

    void addWarehouse(String productId, String warehouseId, int stock) {
        warehousesByProduct.computeIfAbsent(productId, id -> new ArrayList<>()).add(new WarehouseStock(warehouseId, stock));
    }

    ReservationResult reserveForCart(String productId, int quantity, long now, long holdDurationMillis) {
        for (WarehouseStock warehouse : warehousesByProduct.get(productId)) {
            if (warehouse.availableStock >= quantity) {
                warehouse.availableStock -= quantity; // reserve atomically from this warehouse
                String holdId = "hold-" + (nextHoldId++);
                activeHolds.put(holdId, new CartHold(productId, warehouse.warehouseId, quantity, now + holdDurationMillis));
                return new ReservationResult(true, warehouse.warehouseId, holdId);
            }
        }
        return new ReservationResult(false, null, null); // no warehouse had enough, out of stock
    }

    // Releases every hold whose expiry has already passed, returning their stock.
    void expireHoldsBefore(long now) {
        List<String> toRelease = new ArrayList<>();
        for (Map.Entry<String, CartHold> entry : activeHolds.entrySet()) {
            if (entry.getValue().expiresAt <= now) toRelease.add(entry.getKey());
        }
        for (String holdId : toRelease) {
            CartHold hold = activeHolds.remove(holdId);
            for (WarehouseStock warehouse : warehousesByProduct.get(hold.productId)) {
                if (warehouse.warehouseId.equals(hold.warehouseId)) {
                    warehouse.availableStock += hold.quantity; // released back, available again
                }
            }
        }
    }

    // Converts a hold into a permanent sale: the hold record is removed, but
    // its reserved stock is never restored, since it has genuinely been sold.
    void completeCheckout(String holdId) {
        activeHolds.remove(holdId);
    }

    int combinedAvailableStock(String productId) {
        int total = 0;
        for (WarehouseStock warehouse : warehousesByProduct.get(productId)) total += warehouse.availableStock;
        return total;
    }
}
```

**python**

```python
class ReservationResult:
    # The outcome of a reservation attempt: whether it succeeded, which
    # warehouse fulfilled it, and the hold id created for a successful reservation.
    def __init__(self, success, warehouse_id, hold_id):
        self.success = success
        self.warehouse_id = warehouse_id
        self.hold_id = hold_id

    def __repr__(self):
        return f"RESERVED from {self.warehouse_id}, hold={self.hold_id}" if self.success else "OUT_OF_STOCK"


class WarehouseStock:
    # One warehouse's stock for one product.
    def __init__(self, warehouse_id, available_stock):
        self.warehouse_id = warehouse_id
        self.available_stock = available_stock


class CartHold:
    # A time-limited cart hold: a reserved quantity from a specific
    # warehouse, expiring automatically if checkout is never completed.
    def __init__(self, product_id, warehouse_id, quantity, expires_at):
        self.product_id = product_id
        self.warehouse_id = warehouse_id
        self.quantity = quantity
        self.expires_at = expires_at


class InventoryService:
    # Manages multi-warehouse inventory reservation with time-limited cart
    # holds: a reservation tries candidate warehouses in order until one has
    # enough stock, and an unclaimed hold's stock is released back once it expires.
    def __init__(self):
        self.warehouses_by_product = {}
        self.active_holds = {}
        self.next_hold_id = 1

    def add_warehouse(self, product_id, warehouse_id, stock):
        self.warehouses_by_product.setdefault(product_id, []).append(WarehouseStock(warehouse_id, stock))

    def reserve_for_cart(self, product_id, quantity, now, hold_duration_millis):
        for warehouse in self.warehouses_by_product[product_id]:
            if warehouse.available_stock >= quantity:
                warehouse.available_stock -= quantity  # reserve atomically from this warehouse
                hold_id = f"hold-{self.next_hold_id}"
                self.next_hold_id += 1
                self.active_holds[hold_id] = CartHold(product_id, warehouse.warehouse_id, quantity, now + hold_duration_millis)
                return ReservationResult(True, warehouse.warehouse_id, hold_id)
        return ReservationResult(False, None, None)  # no warehouse had enough, out of stock

    def expire_holds_before(self, now):
        to_release = [hold_id for hold_id, hold in self.active_holds.items() if hold.expires_at <= now]
        for hold_id in to_release:
            hold = self.active_holds.pop(hold_id)
            for warehouse in self.warehouses_by_product[hold.product_id]:
                if warehouse.warehouse_id == hold.warehouse_id:
                    warehouse.available_stock += hold.quantity  # released back, available again

    def complete_checkout(self, hold_id):
        self.active_holds.pop(hold_id, None)

    def combined_available_stock(self, product_id):
        return sum(w.available_stock for w in self.warehouses_by_product[product_id])


def main():
    inventory = InventoryService()
    inventory.add_warehouse("product-1", "warehouse-east", 5)
    inventory.add_warehouse("product-1", "warehouse-west", 3)

    # Customer A reserves 4 units: warehouse-east has enough (5 >= 4).
    result_a = inventory.reserve_for_cart("product-1", 4, 0, 900000)
    print("Customer A reserves 4 units:", result_a)

    # Customer B reserves 3 units: warehouse-east now only has 1 left (insufficient),
    # falls through to warehouse-west, which has exactly enough (3 >= 3).
    result_b = inventory.reserve_for_cart("product-1", 3, 100, 900000)
    print("Customer B reserves 3 units:", result_b)

    # Customer C tries to reserve 2 units: warehouse-east has 1, warehouse-west has 0. Out of stock.
    result_c = inventory.reserve_for_cart("product-1", 2, 200, 900000)
    print("Customer C tries to reserve 2 units (should be out of stock):", result_c)

    # Time passes past Customer A's hold expiry (900000) but NOT yet past Customer B's (900100),
    # since they never checked out either, only A's window has actually closed.
    inventory.expire_holds_before(900050)
    print("Combined available stock after A's hold expires (B's hold is still active):", inventory.combined_available_stock("product-1"))

    # Customer C tries again, now that A's released stock is available.
    result_c2 = inventory.reserve_for_cart("product-1", 2, 900060, 900000)
    print("Customer C retries after A's expiry:", result_c2)

    # Customer B completes checkout while their hold is still genuinely active: converts to a permanent sale.
    inventory.complete_checkout(result_b.hold_id)
    print("Combined available stock after B's checkout (should not restore B's units):", inventory.combined_available_stock("product-1"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <vector>
#include <string>
using namespace std;

// One warehouse's stock for one product.
struct WarehouseStock {
    string warehouseId;
    int availableStock;
};

// A time-limited cart hold: a reserved quantity from a specific warehouse,
// expiring automatically if checkout is never completed.
struct CartHold {
    string productId;
    string warehouseId;
    int quantity;
    long expiresAt;
};

// The outcome of a reservation attempt: whether it succeeded, which
// warehouse fulfilled it, and the hold id created for a successful reservation.
struct ReservationResult {
    bool success;
    string warehouseId;
    string holdId;
};

ostream& operator<<(ostream& os, const ReservationResult& r) {
    if (r.success) os << "RESERVED from " << r.warehouseId << ", hold=" << r.holdId;
    else os << "OUT_OF_STOCK";
    return os;
}

// Manages multi-warehouse inventory reservation with time-limited cart holds:
// a reservation tries candidate warehouses in order until one has enough
// stock, and an unclaimed hold's stock is released back once it expires.
class InventoryService {
public:
    void addWarehouse(const string& productId, const string& warehouseId, int stock) {
        warehousesByProduct[productId].push_back({warehouseId, stock});
    }

    ReservationResult reserveForCart(const string& productId, int quantity, long now, long holdDurationMillis) {
        for (auto& warehouse : warehousesByProduct[productId]) {
            if (warehouse.availableStock >= quantity) {
                warehouse.availableStock -= quantity; // reserve atomically from this warehouse
                string holdId = "hold-" + to_string(nextHoldId++);
                activeHolds[holdId] = {productId, warehouse.warehouseId, quantity, now + holdDurationMillis};
                return {true, warehouse.warehouseId, holdId};
            }
        }
        return {false, "", ""}; // no warehouse had enough, out of stock
    }

    void expireHoldsBefore(long now) {
        vector<string> toRelease;
        for (const auto& entry : activeHolds) {
            if (entry.second.expiresAt <= now) toRelease.push_back(entry.first);
        }
        for (const auto& holdId : toRelease) {
            CartHold hold = activeHolds[holdId];
            activeHolds.erase(holdId);
            for (auto& warehouse : warehousesByProduct[hold.productId]) {
                if (warehouse.warehouseId == hold.warehouseId) {
                    warehouse.availableStock += hold.quantity; // released back, available again
                }
            }
        }
    }

    void completeCheckout(const string& holdId) {
        activeHolds.erase(holdId);
    }

    int combinedAvailableStock(const string& productId) {
        int total = 0;
        for (const auto& warehouse : warehousesByProduct[productId]) total += warehouse.availableStock;
        return total;
    }

private:
    map<string, vector<WarehouseStock>> warehousesByProduct;
    map<string, CartHold> activeHolds;
    int nextHoldId = 1;
};

int main() {
    InventoryService inventory;
    inventory.addWarehouse("product-1", "warehouse-east", 5);
    inventory.addWarehouse("product-1", "warehouse-west", 3);

    // Customer A reserves 4 units: warehouse-east has enough (5 >= 4).
    ReservationResult resultA = inventory.reserveForCart("product-1", 4, 0, 900000);
    cout << "Customer A reserves 4 units: " << resultA << endl;

    // Customer B reserves 3 units: warehouse-east now only has 1 left (insufficient),
    // falls through to warehouse-west, which has exactly enough (3 >= 3).
    ReservationResult resultB = inventory.reserveForCart("product-1", 3, 100, 900000);
    cout << "Customer B reserves 3 units: " << resultB << endl;

    // Customer C tries to reserve 2 units: warehouse-east has 1, warehouse-west has 0. Out of stock.
    ReservationResult resultC = inventory.reserveForCart("product-1", 2, 200, 900000);
    cout << "Customer C tries to reserve 2 units (should be out of stock): " << resultC << endl;

    // Time passes past Customer A's hold expiry (900000) but NOT yet past Customer B's (900100),
    // since they never checked out either, only A's window has actually closed.
    inventory.expireHoldsBefore(900050);
    cout << "Combined available stock after A's hold expires (B's hold is still active): " << inventory.combinedAvailableStock("product-1") << endl;

    // Customer C tries again, now that A's released stock is available.
    ReservationResult resultC2 = inventory.reserveForCart("product-1", 2, 900060, 900000);
    cout << "Customer C retries after A's expiry: " << resultC2 << endl;

    // Customer B completes checkout while their hold is still genuinely active: converts to a permanent sale.
    inventory.completeCheckout(resultB.holdId);
    cout << "Combined available stock after B's checkout (should not restore B's units): " << inventory.combinedAvailableStock("product-1") << endl;

    return 0;
}
```

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        InventoryService inventory = new InventoryService();
        inventory.addWarehouse("product-1", "warehouse-east", 5);
        inventory.addWarehouse("product-1", "warehouse-west", 3);

        // Customer A reserves 4 units: warehouse-east has enough (5 >= 4).
        ReservationResult resultA = inventory.reserveForCart("product-1", 4, 0, 900000);
        System.out.println("Customer A reserves 4 units: " + resultA);

        // Customer B reserves 3 units: warehouse-east now only has 1 left (insufficient),
        // falls through to warehouse-west, which has exactly enough (3 >= 3).
        ReservationResult resultB = inventory.reserveForCart("product-1", 3, 100, 900000);
        System.out.println("Customer B reserves 3 units: " + resultB);

        // Customer C tries to reserve 2 units: warehouse-east has 1, warehouse-west has 0. Out of stock.
        ReservationResult resultC = inventory.reserveForCart("product-1", 2, 200, 900000);
        System.out.println("Customer C tries to reserve 2 units (should be out of stock): " + resultC);

        // Time passes well beyond Customer A's hold duration, and they never checked out.
        inventory.expireHoldsBefore(1000000);
        System.out.println("Combined available stock after A's hold expires: " + inventory.combinedAvailableStock("product-1"));

        // Customer C tries again, now that A's released stock is available.
        ReservationResult resultC2 = inventory.reserveForCart("product-1", 2, 1000100, 900000);
        System.out.println("Customer C retries after A's expiry: " + resultC2);

        // Customer B completes checkout before their hold would have expired: converts to a permanent sale.
        inventory.completeCheckout(resultB.holdId);
        System.out.println("Combined available stock after B's checkout (should not restore B's units): " + inventory.combinedAvailableStock("product-1"));
    }
}

// The outcome of a reservation attempt: whether it succeeded, which
// warehouse fulfilled it, and the hold id created for a successful reservation.
class ReservationResult {
    boolean success;
    String warehouseId;
    String holdId;

    ReservationResult(boolean success, String warehouseId, String holdId) {
        this.success = success;
        this.warehouseId = warehouseId;
        this.holdId = holdId;
    }

    public String toString() {
        return success ? ("RESERVED from " + warehouseId + ", hold=" + holdId) : "OUT_OF_STOCK";
    }
}

// One warehouse's stock for one product.
class WarehouseStock {
    String warehouseId;
    int availableStock;

    WarehouseStock(String warehouseId, int availableStock) {
        this.warehouseId = warehouseId;
        this.availableStock = availableStock;
    }
}

// A time-limited cart hold: a reserved quantity from a specific warehouse,
// expiring automatically if checkout is never completed.
class CartHold {
    String productId;
    String warehouseId;
    int quantity;
    long expiresAt;

    CartHold(String productId, String warehouseId, int quantity, long expiresAt) {
        this.productId = productId;
        this.warehouseId = warehouseId;
        this.quantity = quantity;
        this.expiresAt = expiresAt;
    }
}

// Manages multi-warehouse inventory reservation with time-limited cart holds:
// a reservation tries candidate warehouses in order until one has enough
// stock, and an unclaimed hold's stock is released back once it expires.
class InventoryService {
    private final Map<String, List<WarehouseStock>> warehousesByProduct = new LinkedHashMap<>();
    private final Map<String, CartHold> activeHolds = new LinkedHashMap<>();
    private int nextHoldId = 1;

    void addWarehouse(String productId, String warehouseId, int stock) {
        warehousesByProduct.computeIfAbsent(productId, id -> new ArrayList<>()).add(new WarehouseStock(warehouseId, stock));
    }

    ReservationResult reserveForCart(String productId, int quantity, long now, long holdDurationMillis) {
        for (WarehouseStock warehouse : warehousesByProduct.get(productId)) {
            if (warehouse.availableStock >= quantity) {
                warehouse.availableStock -= quantity; // reserve atomically from this warehouse
                String holdId = "hold-" + (nextHoldId++);
                activeHolds.put(holdId, new CartHold(productId, warehouse.warehouseId, quantity, now + holdDurationMillis));
                return new ReservationResult(true, warehouse.warehouseId, holdId);
            }
        }
        return new ReservationResult(false, null, null); // no warehouse had enough, out of stock
    }

    // Releases every hold whose expiry has already passed, returning their stock.
    void expireHoldsBefore(long now) {
        List<String> toRelease = new ArrayList<>();
        for (Map.Entry<String, CartHold> entry : activeHolds.entrySet()) {
            if (entry.getValue().expiresAt <= now) toRelease.add(entry.getKey());
        }
        for (String holdId : toRelease) {
            CartHold hold = activeHolds.remove(holdId);
            for (WarehouseStock warehouse : warehousesByProduct.get(hold.productId)) {
                if (warehouse.warehouseId.equals(hold.warehouseId)) {
                    warehouse.availableStock += hold.quantity; // released back, available again
                }
            }
        }
    }

    // Converts a hold into a permanent sale: the hold record is removed, but
    // its reserved stock is never restored, since it has genuinely been sold.
    void completeCheckout(String holdId) {
        activeHolds.remove(holdId);
    }

    int combinedAvailableStock(String productId) {
        int total = 0;
        for (WarehouseStock warehouse : warehousesByProduct.get(productId)) total += warehouse.availableStock;
        return total;
    }
}
```

---

## Deliverables Recap

- Architecture: multi-warehouse inventory reservation with time-limited cart holds, converting to a permanent order on checkout or releasing back automatically if unclaimed.
- Capacity: hundreds of millions of products, a single popular product stocked across many warehouses, and cart additions vastly outnumbering completed checkouts.
- The core techniques: multi-warehouse candidate fallback and time-limited cart holds, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a product-and-warehouse-partitioned inventory store alongside a short-lived cart hold store.
- End-to-end workflows: a normal add-to-cart flow and an unclaimed hold expiry flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, atomic reservation per warehouse, paired with an eventually consistent, cached catalog browsing experience.
- Trade-offs: time-limited cart holds versus reserving only at checkout versus permanent, never-expiring reservations, compared directly on overselling protection and fairness against cart hoarding.
