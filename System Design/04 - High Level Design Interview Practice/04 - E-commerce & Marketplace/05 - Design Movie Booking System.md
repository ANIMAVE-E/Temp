# Design Movie Booking System

*High Level Design Interview Practice › E-commerce & Marketplace*

Difficulty: **Medium** · Asked: **Medium** · Companies: BookMyShow, Paytm, Fandango · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-movie-booking-system

## 1. Problem Statement

Design a movie ticket booking system, the mechanism behind selecting one or more specific seats for a given showtime, holding them briefly while payment completes, and permanently booking them on success. This is the final problem in this category, and it introduces a genuinely different shape of inventory than every prior design here. Flash sale managed a single undifferentiated scalar count of one item. Amazon managed a per-product quantity across multiple warehouses. This is a fixed GRID of individually identified seats, and a single customer request can name several specific seats at once that must be reserved together, as one atomic, all-or-nothing group.

![A customer selecting several specific seats triggers a multi-seat atomic lock: every seat free means all are held together, even one seat already taken means the entire request is rejected with none held](../images/design-movie-booking-system/1785230460664-518662851.png)

The two techniques that define this design are multi-seat atomic locking, where a request naming several specific seats either succeeds entirely or fails entirely with none reserved, and a time-limited hold that automatically releases back to available if payment is not completed before its own timer runs out, but converts to a permanent booking, no longer subject to any timer, the instant payment succeeds.

---

## 2. Functional Requirements

A customer should be able to view a showtime's current seat map, seeing which seats are available, held by someone else, or already booked. A customer should be able to request several specific seats together, with the request succeeding only if every one of those seats is currently available. A held group of seats should automatically release back to available if the customer does not complete payment within a bounded time window. Completing payment should convert a held group into a permanent booking that no longer expires. Every viewer of a showtime's seat map should see availability changes reflected in close to real time.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are what most define this problem's core difficulty.

![No two customers ever booked the same seat, a multi-seat selection never partially reserved, real-time seat map updates for every viewer, automatic release of an abandoned hold, and a fast selection experience](../images/design-movie-booking-system/1785230462611-290045555.png)

No two customers ever being booked the same seat is the single most important guarantee, a double-booked seat is a real, visible, embarrassing failure the moment two people arrive at the theater. A multi-seat selection never being partially reserved means a customer choosing three seats together should never end up owning only two of them, that would be a strictly worse outcome than an honest, upfront rejection. Real-time seat map updates mean another shopper looking at the same showtime should see a seat turn unavailable within roughly a second of someone else holding it. Automatic release of an abandoned hold means a customer who selects seats and then simply closes the browser should not permanently deny those seats to everyone else. And a fast selection experience means checking an entire group of requested seats needs to complete in a small fraction of a second.

---

## 4. Clarifying Questions

- How long should a seat hold last before automatically releasing, and is that window fixed platform-wide or configurable per theater?
- Should the system support seat recommendations, such as suggesting the best contiguous block for a group size, or is seat selection entirely manual?
- Is scalping detection, a single actor repeatedly holding and abandoning large blocks of seats, in scope in depth, or assumed handled by an upstream trust and safety system?
- Should a customer be able to modify an active hold, such as adding one more seat, or must they release and re-request the full group?
- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it once a hold is confirmed?

---

## 5. Assumptions & Constraints

This design assumes a fixed, platform-wide hold duration for simplicity, though the same underlying mechanism supports per-theater configuration equally well. Payment processing is assumed to reuse the payment system this project already covers, triggered only once a hold is confirmed by the customer. Modifying an active hold is assumed to require releasing it and submitting a new request for the full desired group, keeping the atomic all-or-nothing guarantee simple rather than layering incremental modification logic on top of it.

---

## 6. Capacity Estimation

A single extremely popular showtime can realistically have hundreds of shoppers viewing and attempting to select seats from its map at once, especially in the moments right after tickets go on sale. Each individual theater's seat map is a fixed, modestly sized grid, rarely more than a few hundred seats, which keeps any single multi-seat lock check small and fast regardless of how many shoppers are competing for it. That check needs to complete in well under a second to keep seat selection itself feeling instant.

![A single popular showtime can have hundreds of simultaneous shoppers, each theater's seat map is a fixed, modestly sized grid, and a multi-seat lock check needs to complete in well under a second](../images/design-movie-booking-system/1785230464147-592387122.png)

---

## 7. High-Level Architecture

A customer's requested group of seats reaches the seat selection service, which hands it to the multi-seat lock manager to evaluate against that showtime's single authoritative seat map. If every requested seat is currently available, all of them are held together; if even one is not, the entire request fails with none held. The hold expiry scheduler independently tracks each active hold's own timer, releasing seats automatically if payment is not completed in time, while a completed payment converts a hold into a permanent booking through the payment service.

![A seat request flows through the seat selection service to the lock manager, which updates the single authoritative seat map, watched by a hold expiry scheduler, with a completed payment converting a hold to a permanent booking](../images/design-movie-booking-system/1785230465700-271316361.png)

### 7.1 Multi-Seat Atomic Locking

A customer's request names several specific seats to be reserved together. The lock manager checks every one of those seats at once: if all are currently available, every one of them is held as a single atomic group; if even one is already held or booked, none of them are reserved at all, and the customer is told honestly that their exact selection is no longer fully available.

![A request naming several specific seats either holds every one of them together, if all are available, or holds none of them at all, if even a single one is not](../images/design-movie-booking-system/1785230467281-82709882.png)

### 7.2 The Hold Lifecycle

A held group of seats exists in a bounded, temporary state tied to one customer. If that customer completes payment before the hold's own timer runs out, the seats convert to a permanent booking that no longer expires under any circumstance. If the timer runs out first, the seats are automatically released back to available for any other shopper to select.

![A held group of seats either converts to a permanent booking if payment completes in time, or is automatically released back to available if the hold's own timer runs out first](../images/design-movie-booking-system/1785230468838-113065040.png)

### 7.3 Real-Time Seat Map Propagation

Any time a seat's status changes, whether newly held, newly booked, or newly released, that change is broadcast to everyone currently viewing that showtime's seat map, updating their screens within roughly a second without requiring a manual refresh.

![A seat status change is broadcast to everyone currently viewing that showtime, with their screens updating within roughly a second](../images/design-movie-booking-system/1785230470421-914338576.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Seat Selection Service | Accepts a customer's requested group of seats and coordinates its evaluation | The entry point every seat request passes through | Scales horizontally across many different showtimes |
| Multi-Seat Lock Manager | Checks and holds an entire requested group atomically, all-or-nothing | This is where the no-partial-reservation guarantee is actually enforced | Owns exactly one showtime at a time, never parallelized per showtime |
| Single Authoritative Seat Map | The one, fast source of truth for a showtime's seat statuses | Prevents two customers from ever simultaneously believing they hold the same seat | Deliberately single-writer per showtime, made highly available instead |
| Hold Expiry Scheduler | Tracks every active hold's own timer and releases seats automatically when it lapses | What actually returns an abandoned hold's seats to circulation | Scales with number of concurrently active holds across all showtimes |
| Payment Service | Charges the customer and confirms the booking once a hold is completed | What actually converts a temporary hold into a permanent sale | Reuses the existing payment system this project already covers |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /showtimes/:showtimeId/seats | GET | View the current seat map: available, held, or booked |
| /showtimes/:showtimeId/hold | POST | Request several specific seats together as one atomic hold |
| /holds/:holdId/confirm | POST | Complete payment and convert an active hold into a permanent booking |

The hold endpoint deliberately accepts a full list of seats in a single call rather than one seat at a time, enforcing the atomic, all-or-nothing guarantee directly at the API boundary rather than as an internal implementation detail alone.

---

## 10. Database Design

![Showtime containing many Seats, each Seat currently held by at most one Hold, and Showtime receiving many Holds over its lifetime](../images/design-movie-booking-system/1785396018495-164047628.png)

A showtime's full seat map is deliberately owned by a single authoritative writer, never sharded across seats within the same showtime, since a request spanning multiple seats needs to be evaluated against a single, consistent view of all of them at once.

---

## 11. Data Modeling Decisions

Each seat's current status is modeled as a single, fast, in-memory-backed value per showtime rather than being derived from a scan of booking history on every request, since a multi-seat check needs to complete in well under a second even for a large group. Every hold and its eventual outcome, confirmed or expired, is still durably recorded, useful both for customer support and for detecting scalping patterns after the fact.

---

## 12. High-Level Data Flow

### 12.1 Atomic Hold Flow

![A request for three specific seats is checked all at once and, finding every one available, holds all three together as a single group](../images/design-movie-booking-system/1785230473836-459604467.png)

### 12.2 Partial Conflict Flow

![A request for two seats where only one is already held by someone else is rejected in its entirety, leaving even the genuinely free seat unreserved](../images/design-movie-booking-system/1785230475456-694884411.png)

---

## 13. Detailed Workflows

The happy path is the atomic hold flow above, a group of seats cleanly checked and held together. The workflow worth walking through separately is the partial-conflict case, where a customer requests a mix of available and unavailable seats: rather than silently granting only the available subset, which would surprise the customer with fewer seats than they chose, the entire request is rejected, and the customer sees an honest, accurate seat map to make a new selection from.

---

## 14. Caching Strategy

![Movie details, showtime listings, and theater information are served from cache, while only the live seat map itself is refreshed frequently](../images/design-movie-booking-system/1785230477172-679276039.png)

Movie descriptions, showtime schedules, and theater details change rarely and are viewed far more often than any single seat map, caching that content aggressively keeps that browsing traffic from ever adding load to the far more sensitive, frequently-changing seat map path.

---

## 15. Message Queues & Async Processing

![Every incoming seat hold request for one showtime is placed into a strictly ordered, per-showtime queue, applied one at a time by that showtime's lock manager](../images/design-movie-booking-system/1785230478803-683469975.png)

Processing every showtime's requests through its own strictly ordered queue is what guarantees the lock manager always evaluates a multi-seat check against a single, consistent snapshot of that showtime's seat map, never racing two overlapping requests against each other.

---

## 16. Load Balancing Strategy

![Every seat hold request for one specific showtime is routed to that showtime's own single authoritative writer, while a request for a different showtime is routed independently to its own separate writer](../images/design-movie-booking-system/1785230480406-647701222.png)

This mirrors the structural, single-writer-per-resource pattern this project has already used for flash sale's single stock counter and the online auction's single item state, applied here per showtime, one showtime's seat map cannot be split across multiple writers without risking a double-booked seat, but because each of many different showtimes owns its own independent writer, the system as a whole still scales horizontally.

---

## 17. Scaling Strategy

![A growing number of concurrently on-sale showtimes triggers adding more independent per-showtime writers, while any single showtime still always keeps exactly one](../images/design-movie-booking-system/1785396018264-686863605.png)

Scaling here means adding capacity for more simultaneously active showtimes, each still owned by exactly one authoritative writer, never attempting to parallelize the seat map for any single showtime itself.

---

## 18. Database Scaling

Seat map state scales the same way the writer layer does, horizontally across many independent showtimes, never by splitting a single showtime's seat map across multiple partitions. Hold and booking history, by contrast, scales as an ordinary, append-heavy log, read far more often for analysis, refunds, and dispute resolution than for any single live seat check.

---

## 19. Consistency & Availability

![One showtime's exact seat map is strongly consistent, zero tolerance for a double-booked seat; what a browsing shopper currently sees rendered on screen is only eventually consistent](../images/design-movie-booking-system/1785230483586-977426559.png)

The one piece of state this design cannot compromise on is a single showtime's own authoritative seat map, while a shopper's screen lagging the true state by a second or so is a completely ordinary, acceptable trade-off.

---

## 20. Reliability & Fault Tolerance

![A showtime's seat map host failing over immediately to a replica holding the exact same synchronized seat map, continuing booking without ever risking two customers booking the same seat](../images/design-movie-booking-system/1785230485258-76370354.png)

Because a single showtime's writer is deliberately never parallelized, its own availability is uniquely important, and it needs fast, hot-standby failover with already-synchronized state, not merely ordinary replication, since even a brief gap here directly risks two customers being told they each hold the same seat.

---

## 21. Security Considerations

![A customer or script repeatedly holding and abandoning large blocks of seats is rate limited or flagged for a cooldown period; an ordinary shopper is treated normally](../images/design-movie-booking-system/1785230487020-804703254.png)

Scalping and denial-of-seating abuse, a single actor repeatedly holding large blocks of seats purely to deny them to genuine shoppers or resell them, is this design's defining security concern, distinct from every other category's angle in this project, since the hold mechanism that makes checkout convenient is exactly the mechanism such abuse would exploit.

---

## 22. Monitoring & Observability

A showtime's single authoritative writer latency is the most important thing to watch, since every seat request for that showtime depends on it directly with no parallel fallback by design. The rate of holds that expire without ever converting to a booking is also worth tracking, an unusually high abandonment rate on one showtime can signal either a confusing checkout flow or genuine scalping activity worth investigating.

---

## 23. Bottlenecks & Single Points of Failure

![The single authoritative seat map writer for one showtime, since the group lock check fundamentally cannot be parallelized, an extremely popular showtime drawing an enormous number of simultaneous seat selection attempts, and a malicious actor repeatedly holding and abandoning seats to deny genuine shoppers](../images/design-movie-booking-system/1785230488720-36733011.png)

The first of these is not a flaw to be engineered away, exactly like flash sale's single stock counter and the online auction's single item state elsewhere in this project, a single showtime's seat map genuinely requires exactly one authoritative decision point, not more parallelism, since a request can span several seats at once that must all be checked against the same consistent view.

---

## 24. Trade-Offs

| Approach | Risk of a double-booked seat | Customer experience for multi-seat requests | Where it breaks down |
|---|---|---|---|
| Multi-seat atomic locking with a time-limited hold | None, exactly one authoritative decision point per showtime enforces it | Honest, a request either fully succeeds or fails with a clear reason, never partial | A very popular showtime concentrates load on one writer |
| Lock and hold each seat independently, one at a time | Low, but a customer can end up owning a partial, undesired subset of their selection | Poor, silently granting only some of the requested seats surprises the customer | Requires a separate, error-prone step to release the partial subset if the customer declines it |
| No hold at all, seats booked instantly on selection | High, no time exists for payment to complete before the seat is claimed elsewhere | Fast, but effectively forces payment details to already be captured before selection | Cannot accommodate any real-world checkout flow with a payment step |

> Multi-seat atomic locking paired with a time-limited hold is the right default because it is the only approach that gives a customer an honest, all-or-nothing answer for their exact selection while still leaving enough time for a genuine payment flow to complete.

---

## 25. Cost Optimization

Caching movie details, showtime listings, and theater information aggressively is the largest cost optimization here, since that mostly static content is viewed far more often than any single seat map changes. Processing seat requests through a per-showtime queue rather than provisioning for worst-case simultaneous writes across every showtime in the catalog also keeps the authoritative writer layer's resource footprint proportional to genuinely on-sale showtimes rather than the platform's entire schedule.

---

## 26. Edge Cases

- A customer requests a group where one seat is already booked and the rest are free, correctly rejected in its entirety, none of the free seats are silently granted.
- A customer's hold expires at the exact instant they submit payment, correctly resolved by whichever event the scheduler processes first, with the customer clearly told to reselect if the hold lapsed just before payment landed.
- Two different customers request overlapping but not identical seat groups at nearly the same instant, correctly resolved one at a time in strict arrival order through the showtime's own serial queue, never evaluated concurrently.
- A previously held group of seats expires and is later requested again by a different customer, correctly available again for a fresh atomic hold once the expiry scheduler has released it.

---

## 27. Production Considerations

A change to the multi-seat lock manager's own all-or-nothing logic needs the most rigorous possible testing in this system, since any bug there risks either a double-booked seat or a customer being wrongly denied a genuinely available selection, both real, high-visibility failures for a business built on a physical, in-person experience. Hold duration deserves careful tuning against real checkout completion data, a duration too short frustrates genuine customers mid-payment, while one set too long lets seats sit needlessly unavailable for other shoppers.

---

## 28. Future Improvements

Smart seat recommendations, suggesting the best contiguous block of seats for a requested group size, could be layered on top of this same atomic locking architecture without changing its core guarantees. Dynamic, demand-based hold durations, shortening the window automatically for an extremely popular showtime under heavy contention, would let the system recover unclaimed seats faster exactly when they are most valuable.

---

## 29. Follow-Up Questions

- How would you extend this design to support smart seat recommendations for a requested group size?
- How would you detect a scalping actor whose holds are spread across many different accounts to avoid an obvious pattern?
- How would you design a dynamic hold duration that shortens automatically under heavy contention for one showtime?

---

## 30. Final Architecture Diagram

![The complete system: a seat request flows through the seat selection service and lock manager into a single authoritative seat map, watched by a hold expiry scheduler and handed to payment on success, with scalping detection and monitoring watching the critical path closely](../images/design-movie-booking-system/1785230490453-782507784.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of multi-seat atomic locking and the hold lifecycle, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating an all-or-nothing group hold, an entire request correctly failing when even one seat is unavailable, a hold converting to a permanent booking, an abandoned hold expiring automatically, and a permanently booked seat remaining unavailable forever.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SeatMap seatMap = new SeatMap(Arrays.asList("A1", "A2", "A3", "A4", "A5"), 300); // 300-second hold window

        SeatMap.HoldResult xResult = seatMap.requestHold("X", Arrays.asList("A1", "A2", "A3"), 100); // all free, held together
        System.out.println(xResult.message);
        SeatMap.HoldResult yResult1 = seatMap.requestHold("Y", Arrays.asList("A3", "A4"), 150);       // A3 already held, entire request fails
        System.out.println(yResult1.message);
        SeatMap.HoldResult yResult2 = seatMap.requestHold("Y", Arrays.asList("A4", "A5"), 160);       // both free, held together
        System.out.println(yResult2.message);

        System.out.println(seatMap.confirmBooking(xResult.holdId, 200)); // confirms X's actual hold by its real id

        SeatMap.HoldResult zResult1 = seatMap.requestHold("Z", Arrays.asList("A4", "A5"), 500); // Y's hold expired by now, available again
        System.out.println(zResult1.message);
        SeatMap.HoldResult zResult2 = seatMap.requestHold("Z", Arrays.asList("A1"), 500);        // A1 permanently booked, never available again
        System.out.println(zResult2.message);

        System.out.println("Final seat map: " + seatMap.describe());
    }
}

// A movie showtime's seat map: a customer requesting several specific seats
// together either holds every one of them, if all are available, or none of
// them at all, if even a single one is not. A held group auto-releases if its
// own timer runs out before payment confirms it as a permanent booking.
class SeatMap {
    enum Status { AVAILABLE, HELD, BOOKED }

    static class HoldResult {
        boolean success;
        String holdId; // null when rejected
        String message;
        HoldResult(boolean success, String holdId, String message) {
            this.success = success; this.holdId = holdId; this.message = message;
        }
    }

    private final int holdTtlSeconds;
    private final Map<String, Status> seatStatus = new LinkedHashMap<>();
    private final Map<String, String> seatHeldBy = new HashMap<>(); // seatId -> holdId
    private final Map<String, Hold> holds = new HashMap<>(); // holdId -> Hold
    private int holdCounter = 0;

    private static class Hold {
        List<String> seats;
        long expiresAt;
        Hold(List<String> seats, long expiresAt) { this.seats = seats; this.expiresAt = expiresAt; }
    }

    SeatMap(List<String> seatIds, int holdTtlSeconds) {
        this.holdTtlSeconds = holdTtlSeconds;
        for (String seatId : seatIds) seatStatus.put(seatId, Status.AVAILABLE);
    }

    private void releaseExpiredHolds(long currentTime) {
        List<String> expired = new ArrayList<>();
        for (Map.Entry<String, Hold> e : holds.entrySet()) {
            if (e.getValue().expiresAt <= currentTime) expired.add(e.getKey());
        }
        for (String holdId : expired) {
            Hold h = holds.remove(holdId);
            for (String seatId : h.seats) {
                seatStatus.put(seatId, Status.AVAILABLE);
                seatHeldBy.remove(seatId);
            }
        }
    }

    HoldResult requestHold(String customerId, List<String> seatIds, long currentTime) {
        releaseExpiredHolds(currentTime);

        for (String seatId : seatIds) {
            if (seatStatus.get(seatId) != Status.AVAILABLE) {
                String msg = customerId + ": REJECTED, entire group failed because " + seatId + " is not available (none held)";
                return new HoldResult(false, null, msg);
            }
        }

        String holdId = "hold-" + (++holdCounter);
        long expiresAt = currentTime + holdTtlSeconds;
        holds.put(holdId, new Hold(new ArrayList<>(seatIds), expiresAt));
        for (String seatId : seatIds) {
            seatStatus.put(seatId, Status.HELD);
            seatHeldBy.put(seatId, holdId);
        }
        String msg = customerId + ": HELD " + seatIds + " as " + holdId + " (expires at " + expiresAt + ")";
        return new HoldResult(true, holdId, msg);
    }

    String confirmBooking(String holdId, long currentTime) {
        releaseExpiredHolds(currentTime);
        Hold h = holds.remove(holdId);
        if (h == null) {
            return "CONFIRM FAILED: hold no longer exists (already expired)";
        }
        for (String seatId : h.seats) {
            seatStatus.put(seatId, Status.BOOKED);
            seatHeldBy.remove(seatId);
        }
        return "CONFIRMED " + h.seats + " as permanent booking (holdId " + holdId + ")";
    }

    String describe() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, Status> e : seatStatus.entrySet()) {
            sb.append(e.getKey()).append("=").append(e.getValue()).append(" ");
        }
        return sb.toString().trim();
    }
}
```

**python**

```python
class SeatMap:
    # A movie showtime's seat map: a customer requesting several specific seats
    # together either holds every one of them, if all are available, or none of
    # them at all, if even a single one is not. A held group auto-releases if its
    # own timer runs out before payment confirms it as a permanent booking.
    AVAILABLE = "AVAILABLE"
    HELD = "HELD"
    BOOKED = "BOOKED"

    def __init__(self, seat_ids, hold_ttl_seconds):
        self.hold_ttl_seconds = hold_ttl_seconds
        self.seat_status = {seat_id: self.AVAILABLE for seat_id in seat_ids}
        self.seat_held_by = {}  # seatId -> holdId
        self.holds = {}  # holdId -> {"seats": [...], "expiresAt": ...}
        self.hold_counter = 0

    def _release_expired_holds(self, current_time):
        expired = [hold_id for hold_id, h in self.holds.items() if h["expiresAt"] <= current_time]
        for hold_id in expired:
            h = self.holds.pop(hold_id)
            for seat_id in h["seats"]:
                self.seat_status[seat_id] = self.AVAILABLE
                self.seat_held_by.pop(seat_id, None)

    def request_hold(self, customer_id, seat_ids, current_time):
        self._release_expired_holds(current_time)

        for seat_id in seat_ids:
            if self.seat_status[seat_id] != self.AVAILABLE:
                message = f"{customer_id}: REJECTED, entire group failed because {seat_id} is not available (none held)"
                return {"success": False, "holdId": None, "message": message}

        self.hold_counter += 1
        hold_id = f"hold-{self.hold_counter}"
        expires_at = current_time + self.hold_ttl_seconds
        self.holds[hold_id] = {"seats": list(seat_ids), "expiresAt": expires_at}
        for seat_id in seat_ids:
            self.seat_status[seat_id] = self.HELD
            self.seat_held_by[seat_id] = hold_id
        message = f"{customer_id}: HELD {seat_ids} as {hold_id} (expires at {expires_at})"
        return {"success": True, "holdId": hold_id, "message": message}

    def confirm_booking(self, hold_id, current_time):
        self._release_expired_holds(current_time)
        h = self.holds.pop(hold_id, None)
        if h is None:
            return "CONFIRM FAILED: hold no longer exists (already expired)"
        for seat_id in h["seats"]:
            self.seat_status[seat_id] = self.BOOKED
            self.seat_held_by.pop(seat_id, None)
        return f"CONFIRMED {h['seats']} as permanent booking (holdId {hold_id})"

    def describe(self):
        return " ".join(f"{seat_id}={status}" for seat_id, status in self.seat_status.items())


def main():
    seat_map = SeatMap(["A1", "A2", "A3", "A4", "A5"], 300)  # 300-second hold window

    x_result = seat_map.request_hold("X", ["A1", "A2", "A3"], 100)  # all free, held together
    print(x_result["message"])
    y_result1 = seat_map.request_hold("Y", ["A3", "A4"], 150)       # A3 already held, entire request fails
    print(y_result1["message"])
    y_result2 = seat_map.request_hold("Y", ["A4", "A5"], 160)       # both free, held together
    print(y_result2["message"])

    print(seat_map.confirm_booking(x_result["holdId"], 200))  # confirms X's actual hold by its real id

    z_result1 = seat_map.request_hold("Z", ["A4", "A5"], 500)  # Y's hold expired by now, available again
    print(z_result1["message"])
    z_result2 = seat_map.request_hold("Z", ["A1"], 500)        # A1 permanently booked, never available again
    print(z_result2["message"])

    print("Final seat map:", seat_map.describe())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <map>
#include <unordered_map>
using namespace std;

// A movie showtime's seat map: a customer requesting several specific seats
// together either holds every one of them, if all are available, or none of
// them at all, if even a single one is not. A held group auto-releases if its
// own timer runs out before payment confirms it as a permanent booking.
class SeatMap {
public:
    enum Status { AVAILABLE, HELD, BOOKED };

    struct HoldResult {
        bool success;
        string holdId; // empty when rejected
        string message;
    };

    SeatMap(const vector<string>& seatIds, int holdTtlSeconds) : holdTtlSeconds(holdTtlSeconds), holdCounter(0) {
        for (const auto& seatId : seatIds) seatStatus[seatId] = AVAILABLE;
    }

    HoldResult requestHold(const string& customerId, const vector<string>& seatIds, long long currentTime) {
        releaseExpiredHolds(currentTime);

        for (const auto& seatId : seatIds) {
            if (seatStatus[seatId] != AVAILABLE) {
                string msg = customerId + ": REJECTED, entire group failed because " + seatId + " is not available (none held)";
                return HoldResult{false, "", msg};
            }
        }

        holdCounter++;
        string holdId = "hold-" + to_string(holdCounter);
        long long expiresAt = currentTime + holdTtlSeconds;
        holds[holdId] = Hold{seatIds, expiresAt};
        for (const auto& seatId : seatIds) {
            seatStatus[seatId] = HELD;
            seatHeldBy[seatId] = holdId;
        }
        string msg = customerId + ": HELD " + joinSeats(seatIds) + " as " + holdId + " (expires at " + to_string(expiresAt) + ")";
        return HoldResult{true, holdId, msg};
    }

    string confirmBooking(const string& holdId, long long currentTime) {
        releaseExpiredHolds(currentTime);
        auto it = holds.find(holdId);
        if (it == holds.end()) {
            return "CONFIRM FAILED: hold no longer exists (already expired)";
        }
        Hold h = it->second;
        holds.erase(it);
        for (const auto& seatId : h.seats) {
            seatStatus[seatId] = BOOKED;
            seatHeldBy.erase(seatId);
        }
        return "CONFIRMED " + joinSeats(h.seats) + " as permanent booking (holdId " + holdId + ")";
    }

    string describe() {
        string result;
        for (const auto& entry : seatStatus) {
            result += entry.first + "=" + statusName(entry.second) + " ";
        }
        if (!result.empty()) result.pop_back();
        return result;
    }

private:
    struct Hold {
        vector<string> seats;
        long long expiresAt;
    };

    int holdTtlSeconds;
    map<string, Status> seatStatus; // ordered, mirrors insertion-like iteration for consistent output
    unordered_map<string, string> seatHeldBy;
    unordered_map<string, Hold> holds;
    int holdCounter;

    void releaseExpiredHolds(long long currentTime) {
        vector<string> expired;
        for (const auto& e : holds) {
            if (e.second.expiresAt <= currentTime) expired.push_back(e.first);
        }
        for (const auto& holdId : expired) {
            Hold h = holds[holdId];
            holds.erase(holdId);
            for (const auto& seatId : h.seats) {
                seatStatus[seatId] = AVAILABLE;
                seatHeldBy.erase(seatId);
            }
        }
    }

    static string statusName(Status s) {
        switch (s) {
            case AVAILABLE: return "AVAILABLE";
            case HELD: return "HELD";
            case BOOKED: return "BOOKED";
        }
        return "UNKNOWN";
    }

    static string joinSeats(const vector<string>& seats) {
        string result = "[";
        for (size_t i = 0; i < seats.size(); i++) {
            result += seats[i];
            if (i + 1 < seats.size()) result += ", ";
        }
        result += "]";
        return result;
    }
};

int main() {
    SeatMap seatMap({"A1", "A2", "A3", "A4", "A5"}, 300); // 300-second hold window

    SeatMap::HoldResult xResult = seatMap.requestHold("X", {"A1", "A2", "A3"}, 100); // all free, held together
    cout << xResult.message << endl;
    SeatMap::HoldResult yResult1 = seatMap.requestHold("Y", {"A3", "A4"}, 150);       // A3 already held, entire request fails
    cout << yResult1.message << endl;
    SeatMap::HoldResult yResult2 = seatMap.requestHold("Y", {"A4", "A5"}, 160);       // both free, held together
    cout << yResult2.message << endl;

    cout << seatMap.confirmBooking(xResult.holdId, 200) << endl; // confirms X's actual hold by its real id

    SeatMap::HoldResult zResult1 = seatMap.requestHold("Z", {"A4", "A5"}, 500); // Y's hold expired by now, available again
    cout << zResult1.message << endl;
    SeatMap::HoldResult zResult2 = seatMap.requestHold("Z", {"A1"}, 500);       // A1 permanently booked, never available again
    cout << zResult2.message << endl;

    cout << "Final seat map: " << seatMap.describe() << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: multi-seat atomic locking that reserves an entire requested group of seats together or none at all, paired with a time-limited hold that converts to a permanent booking on payment or auto-releases on timeout.
- Capacity: a single popular showtime attracting hundreds of simultaneous shoppers against a fixed, modestly sized seat grid.
- The core techniques: all-or-nothing multi-seat locking and the hold-to-booking lifecycle, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a single, unparallelized authoritative seat map per showtime made highly available through fast failover, alongside a durable, append-heavy hold and booking history log.
- End-to-end workflows: a normal atomic-hold flow and a partial-conflict flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, zero-tolerance-for-double-booking seat map, paired with an eventually consistent shopper-facing display.
- Trade-offs: multi-seat atomic locking with a time-limited hold versus locking seats independently versus no hold at all, compared directly on double-booking risk and customer experience.
