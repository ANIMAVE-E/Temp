# Design Airbnb

*High Level Design Interview Practice › Location-Based Services*

Difficulty: **Hard** · Asked: **High** · Companies: Airbnb, Booking.com, OYO · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-airbnb

## 1. Problem Statement

Design a home-sharing marketplace like Airbnb, where hosts list properties and guests search by location and dates and book a stay. This project's earlier calendar system solved conflict-free scheduling for one person's own calendar, rarely contended since only that one person books into it. This problem is the same underlying interval-overlap idea under a genuinely different, harder condition: many different strangers actively compete to book the exact same popular listing for the exact same desirable dates, and getting that race right, so exactly one of them wins, not zero and never two, is the actual hard problem here.

![A guest's search is narrowed by location and by actual date availability, and booking a listing is an atomic reservation against that listing's own calendar, safe under real, multi-guest contention](../images/design-airbnb/1785229924612-389626733.png)

The technique that makes this safe is the same optimistic-concurrency, compare-and-swap pattern this project's digital wallet design used to prevent overdraft, applied here to a listing's calendar: a booking attempt reads the current availability and a version number, and commits only if that version is still unchanged, retrying safely whenever a competing guest won the race first.

---

## 2. Functional Requirements

A guest should be able to search for listings by location and a date range and see only results genuinely available for every one of those dates. A guest should be able to book an available listing, with payment captured as part of a successful booking. Two guests attempting to book the exact same listing for overlapping dates should never both succeed. A host should be notified promptly whenever one of their listings is booked.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the third is what most separates this design from the calendar system this project already covered.

![Never double-book the same dates, relevant and genuinely available search results, correctness under real multi-guest contention, fast search across a huge inventory, and trust between strangers](../images/design-airbnb/1785229926481-432211096.png)

Never double-booking means two guests racing for the exact same listing and dates must never both walk away with a confirmed booking. Relevant, available search results mean a shown result has to actually be free for the requested dates, not merely nearby and appealing. Correctness under real multi-guest contention is the sharpest departure from a personal calendar, many different strangers genuinely compete for the same popular listing, unlike one person's own, largely uncontended schedule. Fast search means staying responsive across a worldwide inventory of millions of listings. And trust between strangers means guests and hosts are transacting real money and real property with people they have never met.

---

## 4. Clarifying Questions

- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it?
- Should a host be able to instantly-book their listing, or does every booking require host approval first?
- Is dynamic, demand-based pricing in scope for this design, or is pricing set statically by the host?
- How stale can search results be before it becomes a real problem, given how quickly availability can change?
- Is a cancellation policy, and its effect on a listing's calendar, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes payment processing reuses the payment system this project already covers, and focuses instead on what is genuinely new here, booking concurrency under real multi-guest contention. Every listing is assumed to support instant booking once availability is confirmed, host-approval workflows are treated as a variant on the same underlying booking mechanism rather than a separate design. Search result staleness of a few seconds to a couple of minutes is assumed acceptable, with the booking step itself, not the search step, being where strong consistency actually has to hold.

---

## 6. Capacity Estimation

A platform at real scale might list millions of properties worldwide, with search requests vastly outnumbering actual bookings, the overwhelming majority of searches are browsing rather than converting into a reservation. Genuine write contention, several guests racing for the exact same listing and dates, is concentrated on a comparatively small fraction of especially popular listings in high-demand locations and dates, rather than spread evenly across the entire inventory.

![Millions of listings worldwide, search requests vastly outnumbering bookings, and genuine multi-guest contention concentrated on a small fraction of especially popular listings](../images/design-airbnb/1785229928149-851943235.png)

---

## 7. High-Level Architecture

A guest's search runs through a geospatial index narrowed by location, then an availability filter checking each candidate listing's calendar for the requested dates. Booking a listing is an atomic reserve against that specific listing's calendar, followed by payment capture and notifications to both guest and host. Trust and safety screening runs over listings and accounts independently of the live search and booking path.

![Search narrows by geography and then by actual date availability; booking a listing is an atomic reserve against its calendar, followed by payment and notification, with trust and safety screening running separately](../images/design-airbnb/1785229929784-425570946.png)

### 7.1 Atomic Booking Under Contention

When two different guests both attempt to book the same listing for overlapping dates at nearly the same instant, each reads the listing's current calendar and version. Whichever commits its reservation first wins, since its compare-and-swap succeeds while the version is still unchanged; the other's attempt is rejected once it re-reads and finds the version has already moved, honestly reporting the dates are now taken rather than silently overwriting the first guest's booking.

![Two guests racing for the same listing and overlapping dates each read the current version; whichever commits first wins, and the other correctly re-reads and finds the dates already taken](../images/design-airbnb/1785396016280-960758718.png)

### 7.2 Search-Availability Intersection

A search first narrows candidates geographically, then further narrows that smaller set down to only listings whose own calendar is genuinely free for every date in the requested range, so a result a guest sees is never merely nearby, it is actually available.

![A search narrows first by location, then further by genuine date availability, so every final result is both nearby and actually bookable](../images/design-airbnb/1785229933707-529223059.png)

### 7.3 Per-Listing Isolation

Every listing owns its own independent calendar and version number, so contention on one especially popular listing never has any effect on booking activity for any other listing at all, however busy that one listing gets.

![Each listing's calendar and version are fully independent, so contention on one popular listing never affects booking activity for any other listing](../images/design-airbnb/1785229935744-379409525.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Search Service | Finds listings matching a location and genuinely available for requested dates | The entry point for how a guest actually discovers a bookable listing | Scales with search volume, partitioned by region |
| Geospatial Index | Indexes listings by location for fast nearby lookups | Search has to genuinely reflect a guest's desired area | Partitioned by geographic region |
| Booking Service | Atomically reserves a listing's calendar for confirmed dates | This is where the no-double-booking guarantee is actually enforced | Scales with booking attempt volume, partitioned by listing |
| Listing Calendars | Durably holds each listing's reservations and version number | The authoritative record a booking attempt's compare-and-swap reads and writes against | Partitioned by listing id, strongly consistent per listing |
| Trust and Safety | Screens listings and accounts for fraud independently of live search and booking | Guests and hosts are transacting with strangers, real trust signals matter | Runs asynchronously, does not block ordinary search or booking |
| Host and Guest Notifier | Alerts both parties once a booking is confirmed | A host needs to know promptly that their listing was just reserved | Scales with booking volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /search?location=&checkIn=&checkOut= | GET | Find listings near a location, genuinely available for the given dates |
| /listings/:listingId/book | POST | Attempt to book a listing for a specific date range |
| /listings/:listingId/calendar | GET | Fetch a listing's current availability calendar |

The booking endpoint deliberately returns a clear, honest denial when a compare-and-swap loses a race, rather than a generic error, so a guest immediately understands the dates they wanted were just taken rather than something being technically broken.

---

## 10. Database Design

![Host, Listing carrying its location and version, and Reservation recording a confirmed guest booking's date range](../images/design-airbnb/1785396016788-305337833.png)

Listing's version column is exactly what the booking service's compare-and-swap depends on, every reservation-changing write must check and increment it as part of the same atomic operation, precisely mirroring the digital wallet design's own versioned-balance pattern.

---

## 11. Data Modeling Decisions

A listing's reservations are modeled the same way a personal calendar's own events are, a sorted, non-overlapping set checked via immediate neighbors rather than a full scan, since the interval-overlap technique itself does not need to change, only the concurrency control wrapped around it does. Search results are deliberately allowed a small staleness window, unlike the strongly consistent booking step itself, since a slightly outdated availability shown in search is corrected the moment an actual booking attempt runs its own live, authoritative check.

---

## 12. High-Level Data Flow

### 12.1 Booking Flow

![A booking attempt checks availability and version, commits via compare-and-swap, then captures payment and confirms](../images/design-airbnb/1785229939714-892670200.png)

### 12.2 Contention Flow

![Two guests racing for the same listing and dates: the first to commit wins, and the second correctly re-reads and finds the dates already taken](../images/design-airbnb/1785229941265-799051262.png)

---

## 13. Detailed Workflows

The happy path is the booking flow above, an uncontended reservation committing cleanly on the first attempt. The workflow worth walking through separately is genuine contention on a popular listing, both guests' clients believed the dates were open when they started, but only one compare-and-swap can possibly succeed against a single, shared version number, and the guest whose attempt loses that race is told honestly and immediately that the dates are no longer available, rather than being shown a confusing, generic failure.

---

## 14. Caching Strategy

![A popular search is served from a recently cached result set understood as approximate; a fresh or expired search runs live against the current index, then caches its own result briefly](../images/design-airbnb/1785229943164-504488785.png)

Search caching is deliberately short-lived and explicitly understood as approximate, exactly why the actual booking attempt always re-checks live, authoritative availability rather than trusting whatever a cached search result happened to show.

---

## 15. Message Queues & Async Processing

![A confirmed booking triggers asynchronous notifications to both the guest and the host](../images/design-airbnb/1785229945213-763685889.png)

Queuing notifications keeps the booking transaction itself fast and focused purely on the calendar reservation and payment capture, with delivery details handled independently afterward.

---

## 16. Load Balancing Strategy

![A search, availability check, or booking attempt is routed by hashing the listing id, so every operation on one listing is always handled consistently](../images/design-airbnb/1785229948610-357408536.png)

Partitioning by listing, exactly like the calendar system's own per-calendar partitioning, keeps one listing's reservation logic strictly local to one partition, letting an especially contended listing's activity never spill over into any other listing's handling.

---

## 17. Scaling Strategy

![Rising booking retry rates or search latency, especially for one very popular listing or region, triggers adding more capacity for exactly that listing's partition or that region's search index](../images/design-airbnb/1785396016281-520122571.png)

Because contention concentrates on a small fraction of especially popular listings and regions, scaling out targets exactly where real pressure shows up, rather than uniformly provisioning for a worst case across the entire worldwide inventory.

---

## 18. Database Scaling

Listing calendars are partitioned by listing id and replicated for durability, since a lost or duplicated reservation is a genuine, disruptive failure for a real guest and host. The geospatial search index is partitioned by region and can tolerate a small amount of staleness, since it only ever feeds discovery, never the authoritative booking decision itself.

---

## 19. Consistency & Availability

![Whether a specific listing is booked for specific dates is strongly consistent, an atomic compare-and-swap that never lets two guests win the same dates; what a search result set currently shows is eventually consistent, a brief staleness window is acceptable](../images/design-airbnb/1785229953073-270465957.png)

This mirrors the digital wallet design's exact same consistency split, the state a hard correctness guarantee actually depends on is strongly consistent, while a secondary, display-oriented view can tolerate the small, ordinary lag that keeps the whole system fast.

---

## 20. Reliability & Fault Tolerance

![A booking attempt whose compare-and-swap fails because a competing guest already committed re-reads the listing's now-current calendar and correctly reports the dates as no longer available](../images/design-airbnb/1785229955007-481878730.png)

This retry-and-honest-recheck behavior is what keeps a lost race a normal, well-handled outcome rather than either a silent double-booking or a confusing, unexplained failure for the guest who did not win.

---

## 21. Security Considerations

![A listing or account showing signals of fraud is flagged for review before a transaction between two strangers completes; an ordinary, verified listing proceeds normally](../images/design-airbnb/1785229956777-417570511.png)

Trust between strangers transacting real money and real property is this design's defining security concern, distinct from every other category's angle in this project, a fraudulent listing or a stolen host account is a direct, tangible harm to a real guest showing up somewhere expecting a genuine place to stay.

---

## 22. Monitoring & Observability

Booking compare-and-swap retry rate, per listing, is the clearest signal of genuine, real-world contention worth watching, a listing retrying constantly during a specific date window is a meaningful, actionable signal rather than noise. Search-to-booking conversion rate, watched by region, helps distinguish a genuine demand surge from a search or availability data problem.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely popular listing seeing many simultaneous booking attempts for the same dates, a major city's search index during a peak travel season surge, and payment processing latency directly delaying booking confirmation](../images/design-airbnb/1785229958311-96010212.png)

The first of these is the one real case where optimistic concurrency's retry-under-contention cost genuinely shows up, exactly mirroring the digital wallet design's own hot-account discussion, applied here to an especially popular listing instead of an especially active wallet.

---

## 24. Trade-Offs

| Approach | Cost when uncontended | Behavior under real contention | Where it breaks down |
|---|---|---|---|
| Optimistic concurrency, compare-and-swap per listing | Very low, no lock held at all | A losing attempt retries or honestly reports unavailability | An extremely popular listing sees real, if modest, retry overhead |
| Pessimistic per-listing locking | Slightly higher, always acquires a lock | Serializes booking attempts on that listing, no wasted retries | The overwhelming majority of ordinary, uncontended listings pay lock overhead they never needed |
| No concurrency control at all | Lowest | Not applicable | A genuine race condition can double-book the same listing for the same dates, unacceptable |

> Optimistic concurrency is the right default for exactly the same reason it was in the digital wallet design, the overwhelming majority of listings are touched by one booking attempt at a time, and paying a real lock's overhead everywhere to guard against contention that is concentrated on a small fraction of popular listings is the wrong trade for the common case.

---

## 25. Cost Optimization

Optimistic concurrency itself is the largest cost optimization in this design, avoiding a lock acquisition on the overwhelming majority of bookings that never actually contend with anything. Short-lived, explicitly approximate search result caching avoids re-running a full geospatial-plus-availability query for every single search of a popular destination.

---

## 26. Edge Cases

- Two guests attempt to book the exact same listing for overlapping dates within milliseconds of each other, correctly resolved so exactly one succeeds.
- A search shows a listing as available, but by the time the guest actually attempts to book it, someone else has already taken those dates, correctly and honestly denied rather than double-booked.
- A host cancels an already-confirmed reservation, correctly reopening those exact dates for future search and booking.
- A listing sits at the exact boundary between two adjacent, non-overlapping reservations, correctly bookable for the gap between them, exactly like the calendar system's own adjacent-events edge case.

---

## 27. Production Considerations

A change to the booking compare-and-swap logic needs careful testing under simulated concurrent load, not just a single-guest happy path, since a subtle bug here risks either a false unavailability rejection or, far worse, an actual double booking slipping through. Trust and safety rule changes deserve real caution around false positives, incorrectly flagging a genuine host or guest directly and visibly harms a real person's ability to transact.

---

## 28. Future Improvements

Dynamic, demand-based pricing, adjusting a listing's price based on real-time search and booking demand for its specific dates, would be a natural extension layered on top of today's static host-set pricing. A smarter, ranking-aware search result ordering, weighing signals like host responsiveness and review quality alongside pure location and availability, would likely improve booking conversion over today's simpler filtering.

---

## 29. Follow-Up Questions

- How would you extend this design to support dynamic, demand-based pricing per listing?
- How would you detect and handle a listing that has become a genuine booking-contention hotspot for a specific set of dates?
- How would you design a cancellation policy that correctly reopens a listing's calendar without creating its own race conditions?

---

## 30. Final Architecture Diagram

![The complete system: search narrows by geography and availability, booking is an atomic, versioned reservation against a listing's own calendar followed by payment and notification, with trust and safety screening running independently, all watched by monitoring](../images/design-airbnb/1785229960060-99810412.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of atomic, optimistic-concurrency booking against a listing's calendar, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a conflicting booking correctly denied, a booking that fits exactly in a gap correctly accepted, a simulated concurrent race correctly resolved with a retry, and two different listings correctly booked independently of each other.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        BookingService bookingService = new BookingService();
        bookingService.createListing("listing-1");
        bookingService.createListing("listing-2");

        // A guest books listing-1 for days 10 to 15.
        System.out.println("Book listing-1 [10,15): " + bookingService.tryReserve("listing-1", 10, 15).status);

        // A conflicting booking attempt on the same listing: [12,18) overlaps [10,15).
        System.out.println("Book listing-1 [12,18), should conflict: " + bookingService.tryReserve("listing-1", 12, 18).status);

        // A booking that fits exactly in the gap right after the first: [15,20).
        System.out.println("Book listing-1 [15,20), should succeed: " + bookingService.tryReserve("listing-1", 15, 20).status);

        // A completely unrelated listing books its own, independent dates with no interference at all.
        System.out.println("Book listing-2 [10,15), independent of listing-1: " + bookingService.tryReserve("listing-2", 10, 15).status);

        // Simulate a genuinely concurrent competing booking landing between this attempt's read and its own commit.
        bookingService.debugInjectConcurrentBookingOnce("listing-1", 25, 30);
        BookingResult raceResult = bookingService.tryReserve("listing-1", 20, 24);
        System.out.println("Book listing-1 [20,24) with a simulated concurrent race: " + raceResult.status + ", attempts=" + raceResult.attemptsUsed);

        System.out.println("listing-1's final reservations: " + bookingService.reservationsFor("listing-1"));
        System.out.println("listing-2's final reservations: " + bookingService.reservationsFor("listing-2"));
    }
}

// The outcome of a booking attempt, including how many compare-and-swap
// attempts it took, to make the retry-under-contention behavior visible.
class BookingResult {
    String status;
    int attemptsUsed;

    BookingResult(String status, int attemptsUsed) {
        this.status = status;
        this.attemptsUsed = attemptsUsed;
    }
}

// One listing's durable state: its reservations, sorted by start day, and a
// version number used for optimistic concurrency control.
class Listing {
    TreeMap<Integer, int[]> reservationsByStart = new TreeMap<>(); // startDay -> [startDay, endDay]
    int version = 0;
}

// Manages listings with optimistic concurrency control: a booking attempt
// reads the current version, checks for a date overlap, and commits only if
// the version is still unchanged, retrying against fresh state otherwise.
class BookingService {
    private final Map<String, Listing> listings = new HashMap<>();
    private String pendingRaceListingId = null; // one-shot hook, armed by debugInjectConcurrentBookingOnce
    private int pendingRaceStart, pendingRaceEnd;

    void createListing(String listingId) {
        listings.put(listingId, new Listing());
    }

    // Arms a one-time simulated concurrent booking, purely to deterministically
    // demonstrate the compare-and-swap retry path in this single-threaded demo.
    void debugInjectConcurrentBookingOnce(String listingId, int startDay, int endDay) {
        this.pendingRaceListingId = listingId;
        this.pendingRaceStart = startDay;
        this.pendingRaceEnd = endDay;
    }

    BookingResult tryReserve(String listingId, int startDay, int endDay) {
        int attempts = 0;
        while (true) {
            attempts++;
            Listing listing = listings.get(listingId);
            int seenVersion = listing.version;

            if (hasConflict(listing, startDay, endDay)) {
                return new BookingResult("DENIED_DATES_UNAVAILABLE", attempts);
            }

            // Deterministically simulate a concurrent booking landing between this
            // read and this attempt's own commit, exactly once, if armed for this listing.
            if (listingId.equals(pendingRaceListingId)) {
                listing.reservationsByStart.put(pendingRaceStart, new int[]{pendingRaceStart, pendingRaceEnd});
                listing.version += 1;
                pendingRaceListingId = null; // fire only once
            }

            boolean committed = compareAndSwapReserve(listingId, seenVersion, startDay, endDay);
            if (committed) {
                return new BookingResult("CONFIRMED", attempts);
            }
            // Version mismatch: someone else committed first. Loop and retry with fresh state.
        }
    }

    private boolean hasConflict(Listing listing, int startDay, int endDay) {
        Map.Entry<Integer, int[]> before = listing.reservationsByStart.floorEntry(startDay);
        if (before != null && before.getValue()[1] > startDay) return true; // preceding reservation ends after this starts
        Map.Entry<Integer, int[]> after = listing.reservationsByStart.ceilingEntry(startDay);
        if (after != null && after.getKey() < endDay) return true; // following reservation starts before this ends
        return false;
    }

    private boolean compareAndSwapReserve(String listingId, int expectedVersion, int startDay, int endDay) {
        Listing listing = listings.get(listingId);
        if (listing.version != expectedVersion) {
            return false; // the version changed since this attempt's read; reject, caller will retry
        }
        listing.reservationsByStart.put(startDay, new int[]{startDay, endDay});
        listing.version++;
        return true;
    }

    List<String> reservationsFor(String listingId) {
        List<String> result = new ArrayList<>();
        for (int[] r : listings.get(listingId).reservationsByStart.values()) {
            result.add(r[0] + "-" + r[1]);
        }
        return result;
    }
}
```

**python**

```python
class BookingResult:
    # The outcome of a booking attempt, including how many compare-and-swap
    # attempts it took, to make the retry-under-contention behavior visible.
    def __init__(self, status, attempts_used):
        self.status = status
        self.attempts_used = attempts_used


class Listing:
    # One listing's durable state: its reservations, sorted by start day, and
    # a version number used for optimistic concurrency control.
    def __init__(self):
        self.reservations_by_start = {}  # startDay -> (startDay, endDay)
        self.version = 0


class BookingService:
    # Manages listings with optimistic concurrency control: a booking attempt
    # reads the current version, checks for a date overlap, and commits only
    # if the version is still unchanged, retrying against fresh state otherwise.
    def __init__(self):
        self.listings = {}
        self.pending_race_listing_id = None  # one-shot hook, armed by debug_inject_concurrent_booking_once
        self.pending_race_start = None
        self.pending_race_end = None

    def create_listing(self, listing_id):
        self.listings[listing_id] = Listing()

    def debug_inject_concurrent_booking_once(self, listing_id, start_day, end_day):
        self.pending_race_listing_id = listing_id
        self.pending_race_start = start_day
        self.pending_race_end = end_day

    def try_reserve(self, listing_id, start_day, end_day):
        attempts = 0
        while True:
            attempts += 1
            listing = self.listings[listing_id]
            seen_version = listing.version

            if self._has_conflict(listing, start_day, end_day):
                return BookingResult("DENIED_DATES_UNAVAILABLE", attempts)

            # Deterministically simulate a concurrent booking landing between this
            # read and this attempt's own commit, exactly once, if armed for this listing.
            if listing_id == self.pending_race_listing_id:
                listing.reservations_by_start[self.pending_race_start] = (self.pending_race_start, self.pending_race_end)
                listing.version += 1
                self.pending_race_listing_id = None  # fire only once

            if self._compare_and_swap_reserve(listing_id, seen_version, start_day, end_day):
                return BookingResult("CONFIRMED", attempts)
            # Version mismatch: someone else committed first. Loop and retry with fresh state.

    def _has_conflict(self, listing, start_day, end_day):
        starts = sorted(listing.reservations_by_start.keys())
        before = max((s for s in starts if s <= start_day), default=None)
        if before is not None and listing.reservations_by_start[before][1] > start_day:
            return True  # preceding reservation ends after this starts
        after = min((s for s in starts if s >= start_day), default=None)
        if after is not None and after < end_day:
            return True  # following reservation starts before this ends
        return False

    def _compare_and_swap_reserve(self, listing_id, expected_version, start_day, end_day):
        listing = self.listings[listing_id]
        if listing.version != expected_version:
            return False  # the version changed since this attempt's read; reject, caller will retry
        listing.reservations_by_start[start_day] = (start_day, end_day)
        listing.version += 1
        return True

    def reservations_for(self, listing_id):
        starts = sorted(self.listings[listing_id].reservations_by_start.keys())
        return [f"{self.listings[listing_id].reservations_by_start[s][0]}-{self.listings[listing_id].reservations_by_start[s][1]}" for s in starts]


def main():
    booking_service = BookingService()
    booking_service.create_listing("listing-1")
    booking_service.create_listing("listing-2")

    # A guest books listing-1 for days 10 to 15.
    print("Book listing-1 [10,15):", booking_service.try_reserve("listing-1", 10, 15).status)

    # A conflicting booking attempt on the same listing: [12,18) overlaps [10,15).
    print("Book listing-1 [12,18), should conflict:", booking_service.try_reserve("listing-1", 12, 18).status)

    # A booking that fits exactly in the gap right after the first: [15,20).
    print("Book listing-1 [15,20), should succeed:", booking_service.try_reserve("listing-1", 15, 20).status)

    # A completely unrelated listing books its own, independent dates with no interference at all.
    print("Book listing-2 [10,15), independent of listing-1:", booking_service.try_reserve("listing-2", 10, 15).status)

    # Simulate a genuinely concurrent competing booking landing between this attempt's read and its own commit.
    booking_service.debug_inject_concurrent_booking_once("listing-1", 25, 30)
    race_result = booking_service.try_reserve("listing-1", 20, 24)
    print(f"Book listing-1 [20,24) with a simulated concurrent race: {race_result.status}, attempts={race_result.attempts_used}")

    print("listing-1's final reservations:", booking_service.reservations_for("listing-1"))
    print("listing-2's final reservations:", booking_service.reservations_for("listing-2"))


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

// The outcome of a booking attempt, including how many compare-and-swap
// attempts it took, to make the retry-under-contention behavior visible.
struct BookingResult {
    string status;
    int attemptsUsed;
};

// One listing's durable state: its reservations, sorted by start day, and a
// version number used for optimistic concurrency control.
struct Listing {
    map<int, pair<int, int>> reservationsByStart; // startDay -> (startDay, endDay)
    int version = 0;
};

// Manages listings with optimistic concurrency control: a booking attempt
// reads the current version, checks for a date overlap, and commits only if
// the version is still unchanged, retrying against fresh state otherwise.
class BookingService {
public:
    void createListing(const string& listingId) {
        listings[listingId] = Listing();
    }

    void debugInjectConcurrentBookingOnce(const string& listingId, int startDay, int endDay) {
        pendingRaceListingId = listingId;
        pendingRaceStart = startDay;
        pendingRaceEnd = endDay;
    }

    BookingResult tryReserve(const string& listingId, int startDay, int endDay) {
        int attempts = 0;
        while (true) {
            attempts++;
            Listing& listing = listings[listingId];
            int seenVersion = listing.version;

            if (hasConflict(listing, startDay, endDay)) {
                return {"DENIED_DATES_UNAVAILABLE", attempts};
            }

            // Deterministically simulate a concurrent booking landing between this
            // read and this attempt's own commit, exactly once, if armed for this listing.
            if (listingId == pendingRaceListingId) {
                listing.reservationsByStart[pendingRaceStart] = {pendingRaceStart, pendingRaceEnd};
                listing.version += 1;
                pendingRaceListingId = ""; // fire only once
            }

            if (compareAndSwapReserve(listingId, seenVersion, startDay, endDay)) {
                return {"CONFIRMED", attempts};
            }
            // Version mismatch: someone else committed first. Loop and retry with fresh state.
        }
    }

    vector<string> reservationsFor(const string& listingId) {
        vector<string> result;
        for (const auto& entry : listings[listingId].reservationsByStart) {
            result.push_back(to_string(entry.second.first) + "-" + to_string(entry.second.second));
        }
        return result;
    }

private:
    map<string, Listing> listings;
    string pendingRaceListingId = "";
    int pendingRaceStart = 0, pendingRaceEnd = 0;

    bool hasConflict(const Listing& listing, int startDay, int endDay) {
        auto before = listing.reservationsByStart.upper_bound(startDay);
        if (before != listing.reservationsByStart.begin()) {
            --before;
            if (before->second.second > startDay) return true; // preceding reservation ends after this starts
        }
        auto after = listing.reservationsByStart.lower_bound(startDay);
        if (after != listing.reservationsByStart.end() && after->first < endDay) return true; // following reservation starts before this ends
        return false;
    }

    bool compareAndSwapReserve(const string& listingId, int expectedVersion, int startDay, int endDay) {
        Listing& listing = listings[listingId];
        if (listing.version != expectedVersion) {
            return false; // the version changed since this attempt's read; reject, caller will retry
        }
        listing.reservationsByStart[startDay] = {startDay, endDay};
        listing.version++;
        return true;
    }
};

int main() {
    BookingService bookingService;
    bookingService.createListing("listing-1");
    bookingService.createListing("listing-2");

    cout << "Book listing-1 [10,15): " << bookingService.tryReserve("listing-1", 10, 15).status << endl;
    cout << "Book listing-1 [12,18), should conflict: " << bookingService.tryReserve("listing-1", 12, 18).status << endl;
    cout << "Book listing-1 [15,20), should succeed: " << bookingService.tryReserve("listing-1", 15, 20).status << endl;
    cout << "Book listing-2 [10,15), independent of listing-1: " << bookingService.tryReserve("listing-2", 10, 15).status << endl;

    bookingService.debugInjectConcurrentBookingOnce("listing-1", 25, 30);
    BookingResult raceResult = bookingService.tryReserve("listing-1", 20, 24);
    cout << "Book listing-1 [20,24) with a simulated concurrent race: " << raceResult.status << ", attempts=" << raceResult.attemptsUsed << endl;

    cout << "listing-1's final reservations: ";
    for (const auto& r : bookingService.reservationsFor("listing-1")) cout << r << " ";
    cout << endl;

    cout << "listing-2's final reservations: ";
    for (const auto& r : bookingService.reservationsFor("listing-2")) cout << r << " ";
    cout << endl;

    return 0;
}
```

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        BookingService bookingService = new BookingService();
        bookingService.createListing("listing-1");
        bookingService.createListing("listing-2");

        // A guest books listing-1 for days 10 to 15.
        System.out.println("Book listing-1 [10,15): " + bookingService.tryReserve("listing-1", 10, 15));

        // A conflicting booking attempt on the same listing: [12,18) overlaps [10,15).
        System.out.println("Book listing-1 [12,18), should conflict: " + bookingService.tryReserve("listing-1", 12, 18));

        // A booking that fits exactly in the gap right after the first: [15,20).
        System.out.println("Book listing-1 [15,20), should succeed: " + bookingService.tryReserve("listing-1", 15, 20));

        // A completely unrelated listing books its own, independent dates with no interference at all.
        System.out.println("Book listing-2 [10,15), independent of listing-1: " + bookingService.tryReserve("listing-2", 10, 15));

        // Simulate a genuinely concurrent competing booking landing between this attempt's read and its own commit.
        bookingService.debugInjectConcurrentBookingOnce("listing-1", 25, 30);
        BookingResult raceResult = bookingService.tryReserve("listing-1", 20, 24);
        System.out.println("Book listing-1 [20,24) with a simulated concurrent race: " + raceResult.status + ", attempts=" + raceResult.attemptsUsed);

        System.out.println("listing-1's final reservations: " + bookingService.reservationsFor("listing-1"));
        System.out.println("listing-2's final reservations: " + bookingService.reservationsFor("listing-2"));
    }
}

// The outcome of a booking attempt, including how many compare-and-swap
// attempts it took, to make the retry-under-contention behavior visible.
class BookingResult {
    String status;
    int attemptsUsed;

    BookingResult(String status, int attemptsUsed) {
        this.status = status;
        this.attemptsUsed = attemptsUsed;
    }
}

// One listing's durable state: its reservations, sorted by start day, and a
// version number used for optimistic concurrency control.
class Listing {
    TreeMap<Integer, int[]> reservationsByStart = new TreeMap<>(); // startDay -> [startDay, endDay]
    int version = 0;
}

// Manages listings with optimistic concurrency control: a booking attempt
// reads the current version, checks for a date overlap, and commits only if
// the version is still unchanged, retrying against fresh state otherwise.
class BookingService {
    private final Map<String, Listing> listings = new HashMap<>();
    private String pendingRaceListingId = null; // one-shot hook, armed by debugInjectConcurrentBookingOnce
    private int pendingRaceStart, pendingRaceEnd;

    void createListing(String listingId) {
        listings.put(listingId, new Listing());
    }

    // Arms a one-time simulated concurrent booking, purely to deterministically
    // demonstrate the compare-and-swap retry path in this single-threaded demo.
    void debugInjectConcurrentBookingOnce(String listingId, int startDay, int endDay) {
        this.pendingRaceListingId = listingId;
        this.pendingRaceStart = startDay;
        this.pendingRaceEnd = endDay;
    }

    BookingResult tryReserve(String listingId, int startDay, int endDay) {
        int attempts = 0;
        while (true) {
            attempts++;
            Listing listing = listings.get(listingId);
            int seenVersion = listing.version;

            if (hasConflict(listing, startDay, endDay)) {
                return new BookingResult("DENIED_DATES_UNAVAILABLE", attempts);
            }

            // Deterministically simulate a concurrent booking landing between this
            // read and this attempt's own commit, exactly once, if armed for this listing.
            if (listingId.equals(pendingRaceListingId)) {
                listing.reservationsByStart.put(pendingRaceStart, new int[]{pendingRaceStart, pendingRaceEnd});
                listing.version += 1;
                pendingRaceListingId = null; // fire only once
            }

            boolean committed = compareAndSwapReserve(listingId, seenVersion, startDay, endDay);
            if (committed) {
                return new BookingResult("CONFIRMED", attempts);
            }
            // Version mismatch: someone else committed first. Loop and retry with fresh state.
        }
    }

    private boolean hasConflict(Listing listing, int startDay, int endDay) {
        Map.Entry<Integer, int[]> before = listing.reservationsByStart.floorEntry(startDay);
        if (before != null && before.getValue()[1] > startDay) return true; // preceding reservation ends after this starts
        Map.Entry<Integer, int[]> after = listing.reservationsByStart.ceilingEntry(startDay);
        if (after != null && after.getKey() < endDay) return true; // following reservation starts before this ends
        return false;
    }

    private boolean compareAndSwapReserve(String listingId, int expectedVersion, int startDay, int endDay) {
        Listing listing = listings.get(listingId);
        if (listing.version != expectedVersion) {
            return false; // the version changed since this attempt's read; reject, caller will retry
        }
        listing.reservationsByStart.put(startDay, new int[]{startDay, endDay});
        listing.version++;
        return true;
    }

    List<String> reservationsFor(String listingId) {
        List<String> result = new ArrayList<>();
        for (int[] r : listings.get(listingId).reservationsByStart.values()) {
            result.add(r[0] + "-" + r[1]);
        }
        return result;
    }
}
```

---

## Deliverables Recap

- Architecture: geospatial-plus-availability search, and atomic, optimistically-concurrent booking against each listing's own independent calendar and version.
- Capacity: millions of listings worldwide, searches vastly outnumbering bookings, and real contention concentrated on a small fraction of especially popular listings.
- The core techniques: interval-overlap availability checking wrapped in compare-and-swap concurrency control, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a listing-partitioned, versioned calendar store as the strongly consistent source of truth, alongside a region-partitioned, staleness-tolerant geospatial search index.
- End-to-end workflows: a normal booking flow and a genuine multi-guest contention flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, atomic booking guarantee per listing, paired with an eventually consistent, approximate search result set.
- Trade-offs: optimistic concurrency versus pessimistic per-listing locking versus no concurrency control at all, compared directly on uncontended cost and behavior under real contention.
