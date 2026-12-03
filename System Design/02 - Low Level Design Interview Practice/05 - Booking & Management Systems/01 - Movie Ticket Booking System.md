# Movie Ticket Booking System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **High** · Companies: BookMyShow, Amazon, Paytm · Full Access

Source: https://algorithmxlr8.io/lld-problems/movie-ticket-booking-system

## Content

## 1. Problem Statement

Design a **Movie Ticket Booking System** where users can book seats for a specific show. The system must guarantee that a seat is never sold to two different bookings, and must correctly calculate the total price across every seat type in a booking.- **Actors:** users booking one or more seats for a single show.
- **Scope:** one show with a fixed seating layout, seat-type-based pricing, and booking confirmation.
- **Goal:** guarantee no seat is ever double-booked, and every booking’s price exactly matches the seats actually reserved.

The one rule this entire system exists to enforce: **a seat can be part of at most one confirmed booking, ever.** Every other requirement builds on top of that guarantee.

---

## 2. Functional Requirements

1. The system shall let a user request a booking for one or more specific seats on a show.
2. The system shall reject a booking if any requested seat is not currently available.
3. The system shall calculate the total price based on each seat’s type.
4. The system shall mark every seat in a successful booking as permanently booked.
5. The system shall notify listeners of both successful and failed booking attempts.

---

## 3. Non-Functional Requirements

![](../images/movie-ticket-booking-system/1784893673794-286646497.png)

- **No double booking:** a seat must never end up part of two different confirmed bookings, this is the single most important guarantee in the whole system.
- **Consistency:** the price charged must always exactly match the type of every seat actually booked.
- **Extensibility:** new seat types and new pricing rules (like weekday vs weekend pricing) must be addable without rewriting the booking flow.
- **Observability:** every booking outcome, success or failure, must be visible to anything watching the system.
- **Thread Safety:** two users requesting the same seat at nearly the same moment must never both succeed.

---

## 4. Clarifying Questions

1. Should a partial booking be allowed if only some of the requested seats are available, or must the whole request succeed or fail together?
2. How long should a "locked" (mid-checkout) seat remain reserved before automatically releasing if payment is never completed?
3. Should pricing support more than a fixed per-seat-type rate, like demand-based or time-based pricing?
4. Do we need to support cancelling a confirmed booking, releasing its seats back to available?
5. Is a single show enough, or do we need to support many shows and theaters simultaneously?

---

## 5. Assumptions & Constraints

- A booking request for multiple seats is all-or-nothing, if even one requested seat is unavailable, the entire request fails and nothing is locked or charged.
- This design implements a fixed StandardPricingStrategy, the pricing mechanism itself is pluggable for future strategies.
- Seat locking here represents the checkout window, in this simplified design a lock immediately proceeds to booking, a production system would add a timeout and release logic.
- Booking cancellation is discussed as follow-up work, not implemented in the core flow.
- This design covers a single show, a real system would layer Theater and Movie entities above it, discussed in Improvements.

---

## 6. Core Entities

![](../images/movie-ticket-booking-system/1784893675504-703912546.png)

- **Seat:** one physical seat, its type, and its current status.
- **Show:** one screening, holding every seat that belongs to it.
- **PricingStrategy:** however a seat’s price gets decided.
- **BookingObserver:** anything that wants to react to a booking succeeding or failing.
- **BookingService:** the orchestrator running the whole check-lock-price-confirm flow.

---

## 7. Relationships Between Entities

![](../images/movie-ticket-booking-system/1784893677371-300220453.png)

- **Composition:** BookingService composes its Show, the show has no purpose outside the specific booking session using it.
- **Aggregation:** Show aggregates its Seat objects, a seat conceptually exists as part of the show’s layout.
- **Association:** BookingService is associated with a PricingStrategy and zero or more BookingObservers, both swappable independently.
- **Realization:** StandardPricingStrategy realizes PricingStrategy; ConsoleBookingObserver realizes BookingObserver.

---

## 8. UML Class Diagram

![](../images/movie-ticket-booking-system/1784893692232-33293452.png)

Notice that Seat itself has no booking logic at all, all of the check-lock-confirm sequencing lives entirely in BookingService. This keeps Seat a simple, predictable data holder.

---

## 9. Design Patterns Used

Three patterns keep this design correct and genuinely extensible.

---

### 9.1 Strategy Pattern

![](../images/movie-ticket-booking-system/1784893680106-280887454.png)

**Why needed:** pricing rules vary widely between systems, fixed per seat type today, demand-based or time-of-day-based tomorrow. **Why best:** BookingService only ever calls pricingStrategy.getPrice(seat), it never needs to know how that number was decided. **What it solves:** lets pricing evolve independently of the booking flow itself.

---

### 9.2 Observer Pattern

![](../images/movie-ticket-booking-system/1784893681780-427645731.png)

**Why needed:** a real system needs to send confirmation emails, update analytics, and refresh a UI, all in reaction to the same booking outcome, without BookingService needing to know any of them exist. **Why best:** new observer types can be added freely with zero changes to the booking flow itself. **What it solves:** keeps notification concerns fully decoupled from booking logic.

---

### 9.3 Factory Pattern

![](../images/movie-ticket-booking-system/1784893683237-712184145.png)

**Why needed:** manually constructing dozens or hundreds of Seat objects by hand for every show would be repetitive and error-prone. **Why best:** ScreenLayoutFactory centralizes exactly how a layout’s seat ids and types are generated, in one tested place. **What it solves:** makes creating a new show’s seating layout a single, reliable method call.

---

## 10. Class Design

- **Seat:** responsibility is holding an id, type, and current status. Attributes: id, type, status. Methods: getId(), getType(), getStatus(), setStatus().
- **Show:** responsibility is owning every seat for one screening and providing lookup by id. Attributes: id, seats (map). Methods: getSeat().
- **BookingService:** responsibility is running the entire booking workflow correctly. Attributes: show, pricingStrategy, observers, bookingCounter. Methods: bookSeats(), addObserver().

---

## 11. Interface Design

![](../images/movie-ticket-booking-system/1784893685626-127343653.png)

**PricingStrategy** isolates how a price is calculated, letting pricing rules evolve independently. **BookingObserver** isolates reactions to booking outcomes, letting any number of independent systems watch the same booking service.

---

## 12. Sequence Diagrams

Three workflows matter most: a successful booking, a failed booking, and the safety guard preventing a race condition.

---

### 12.1 A Successful Booking

![](../images/movie-ticket-booking-system/1784893694272-514449408.png)

Every step happens in strict order, availability is fully verified before anything is locked, and nothing is locked before pricing is calculated.

---

### 12.2 A Failed Booking

![](../images/movie-ticket-booking-system/1784893696506-234575476.png)

The failure happens at the very first check, before any seat is touched, this is exactly why a failed booking never partially locks or charges anything.

---

### 12.3 Preventing a Double-Booking Race

![](../images/movie-ticket-booking-system/1784893698132-18983809.png)

This is the concurrency guarantee made concrete: whichever request actually acquires the lock first proceeds all the way through, and the second sees the seat as already booked, never as still available.

---

## 13. Important Workflows

![](../images/movie-ticket-booking-system/1784893687206-340567083.png)

- **Happy path:** every requested seat is available, all are locked, priced, and confirmed as one successful booking.
- **Failure, seat unavailable:** at least one requested seat is not AVAILABLE, the entire request is rejected before anything is locked.
- **Failure, unknown seat id:** a requested seat id does not exist on this show at all, treated identically to an unavailable seat.

---

## 14. Public APIs / Methods

- **BookingService.bookSeats(List seatIds):** the single entry point for attempting a booking, returns the new booking id or null/None on failure.
- **BookingService.addObserver(BookingObserver):** registers a new observer for booking outcomes.
- **Show.getSeat(String seatId):** the core lookup every booking check is built on.
- **ScreenLayoutFactory.createLayout(regularCount, premiumCount):** the only way seat layouts are built in this design.

---

## 15. Exception Handling

![](../images/movie-ticket-booking-system/1784893688839-373107452.png)

- **Invalid input:** a seat id that does not exist on the show is treated the same as an unavailable seat, the booking is rejected before anything changes.
- **Resource unavailable:** a seat already LOCKED or BOOKED by another request causes an immediate, safe rejection.
- **Business-rule violation:** a partial booking (some seats available, some not) is never allowed to partially succeed, the all-or-nothing check happens before any locking begins.
- **System failure:** a broken booking observer throwing an exception should be caught per-listener, never allowed to prevent a valid booking from actually confirming.

---

## 16. Concurrency Considerations

![](../images/movie-ticket-booking-system/1784893690539-875732173.png)

bookSeats() reads and writes seat status across multiple steps (check, then lock, then confirm), if two requests for the same seat run concurrently, both could pass the availability check before either locks anything. **The entire check-and-lock sequence must be synchronized** (ideally per-seat locking for better throughput, or a single lock around bookSeats() for simplicity) so only one request can ever transition a given seat out of AVAILABLE.

---

## 17. Extensibility Discussion

- Adding demand-based pricing (prices rising as a show fills up) requires only a new PricingStrategy implementation, zero changes to BookingService.
- Adding an EmailConfirmationObserver that sends a real confirmation email is a pure BookingObserver implementation.
- Supporting seat lock expiry (auto-releasing a LOCKED seat if checkout is abandoned) would add a timestamp to Seat and a background sweep, without changing the core bookSeats() flow.
- Future work: layering Theater and Movie entities on top of Show would let one system manage many screenings across many theaters, reusing this exact booking flow unchanged per show.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Seat only tracks its own state, Show only owns its seat collection, BookingService only orchestrates the booking workflow.
- **Open/Closed:** new pricing strategies and observer types can be added without modifying BookingService’s existing, already-correct logic.
- **Liskov Substitution:** any PricingStrategy or BookingObserver implementation can be substituted freely without BookingService needing to know which one it has.
- **Interface Segregation:** PricingStrategy exposes exactly one method, BookingObserver exposes exactly the two events it genuinely needs.
- **Dependency Inversion:** BookingService depends on the PricingStrategy and BookingObserver abstractions, never on a specific concrete implementation.

---

## 19. Edge Cases

- A booking request with an empty seat list: should be rejected or treated as a no-op, never silently "succeed" with a zero-price booking.
- The exact same seat id appearing twice in one booking request: must not be double-counted in pricing or double-locked.
- A show with zero seats: still a technically valid Show, every booking attempt against it simply fails immediately.
- A booking request submitted the instant after a show has already ended: out of scope for this core design, discussed as follow-up work around show lifecycle.

---

## 20. Complexity Analysis

- **Show.getSeat():** O(1), a direct hash map lookup by seat id.
- **BookingService.bookSeats():** O(k) where k is the number of seats in the request, every step (check, lock, price, confirm) is a single pass over the requested seats.
- **ScreenLayoutFactory.createLayout():** O(regularCount plus premiumCount), directly proportional to the layout size.
- **Space:** O(total seats) for the show’s seat map, O(k) additional space per booking request.

---

## 21. Database Design

![](../images/movie-ticket-booking-system/1784893699935-922394852.png)

SHOW stores the screening itself, SEAT tracks every seat’s type and current status for that show, BOOKING records a confirmed transaction with its total price, and BOOKING_SEAT is the join table linking a booking to every seat it actually includes, since one booking can cover multiple seats.

---

## 22. Improvements & Follow-Up Questions

- How would you implement automatic seat lock expiry so an abandoned checkout releases its seats back to available?
- How would you extend this design to support Theater and Movie entities managing many shows across many screens?
- How would you support booking cancellation and refunds, releasing previously booked seats?
- How would you scale seat locking across multiple servers without a single in-memory lock becoming a bottleneck?

---

## Complete Code Implementation

**SeatType, SeatStatus, Seat and ScreenLayoutFactory:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.List<Seat> seats = ScreenLayoutFactory.createLayout(2, 1);
        for (Seat seat : seats) {
            System.out.println(seat.getId() + " " + seat.getType() + " " + seat.getStatus());
        }
    }
}

// The two seat categories this system supports, each with its own price
enum SeatType {
    REGULAR, PREMIUM
}

// Tracks exactly where a seat is in its own lifecycle
enum SeatStatus {
    AVAILABLE, LOCKED, BOOKED
}

// One physical seat, its category, and its current booking status
class Seat {
    private String id;         // e.g. "R1" or "P1"
    private SeatType type;     // REGULAR or PREMIUM
    private SeatStatus status; // AVAILABLE, LOCKED, or BOOKED

    Seat(String id, SeatType type) {
        this.id = id;
        this.type = type;
        this.status = SeatStatus.AVAILABLE; // every seat starts open for booking
    }

    String getId() {
        return id; // simple accessor
    }

    SeatType getType() {
        return type; // simple accessor
    }

    SeatStatus getStatus() {
        return status; // simple accessor
    }

    void setStatus(SeatStatus status) {
        this.status = status; // used to move the seat through its lifecycle
    }
}

// Factory pattern: builds a full seating layout from just two counts,
// instead of every caller manually constructing each Seat by hand
class ScreenLayoutFactory {
    static java.util.List<Seat> createLayout(int regularCount, int premiumCount) {
        java.util.List<Seat> seats = new java.util.ArrayList<>();
        for (int i = 1; i <= regularCount; i++) {
            seats.add(new Seat("R" + i, SeatType.REGULAR)); // R1, R2, ...
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.add(new Seat("P" + i, SeatType.PREMIUM)); // P1, P2, ...
        }
        return seats; // hand back the fully assembled layout
    }
}

```

**python**

```python
from enum import Enum


# The two seat categories this system supports, each with its own price
class SeatType(Enum):
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"


# Tracks exactly where a seat is in its own lifecycle
class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"
    LOCKED = "LOCKED"
    BOOKED = "BOOKED"


# One physical seat, its category, and its current booking status
class Seat:
    def __init__(self, seat_id, seat_type):
        self.id = seat_id        # e.g. "R1" or "P1"
        self.type = seat_type    # REGULAR or PREMIUM
        self.status = SeatStatus.AVAILABLE  # every seat starts open for booking


# Factory pattern: builds a full seating layout from just two counts,
# instead of every caller manually constructing each Seat by hand
class ScreenLayoutFactory:
    @staticmethod
    def create_layout(regular_count, premium_count):
        seats = []
        for i in range(1, regular_count + 1):
            seats.append(Seat(f"R{i}", SeatType.REGULAR))  # R1, R2, ...
        for i in range(1, premium_count + 1):
            seats.append(Seat(f"P{i}", SeatType.PREMIUM))  # P1, P2, ...
        return seats  # hand back the fully assembled layout


def main():
    seats = ScreenLayoutFactory.create_layout(2, 1)
    for seat in seats:
        print(f"{seat.id} {seat.type.name} {seat.status.name}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// The two seat categories this system supports, each with its own price
enum class SeatType { REGULAR, PREMIUM };

// Tracks exactly where a seat is in its own lifecycle
enum class SeatStatus { AVAILABLE, LOCKED, BOOKED };

// One physical seat, its category, and its current booking status
class Seat {
public:
    string id;         // e.g. "R1" or "P1"
    SeatType type;      // REGULAR or PREMIUM
    SeatStatus status;  // AVAILABLE, LOCKED, or BOOKED

    Seat(string id, SeatType type) : id(id), type(type), status(SeatStatus::AVAILABLE) {}
    // status starts AVAILABLE: every seat starts open for booking
};

// Factory pattern: builds a full seating layout from just two counts,
// instead of every caller manually constructing each Seat by hand
class ScreenLayoutFactory {
public:
    static vector<Seat> createLayout(int regularCount, int premiumCount) {
        vector<Seat> seats;
        for (int i = 1; i <= regularCount; i++) {
            seats.push_back(Seat("R" + to_string(i), SeatType::REGULAR)); // R1, R2, ...
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.push_back(Seat("P" + to_string(i), SeatType::PREMIUM)); // P1, P2, ...
        }
        return seats; // hand back the fully assembled layout
    }
};

string seatTypeName(SeatType type) {
    return type == SeatType::PREMIUM ? "PREMIUM" : "REGULAR";
}

string seatStatusName(SeatStatus status) {
    switch (status) {
        case SeatStatus::AVAILABLE: return "AVAILABLE";
        case SeatStatus::LOCKED: return "LOCKED";
        case SeatStatus::BOOKED: return "BOOKED";
    }
    return "UNKNOWN";
}

int main() {
    vector<Seat> seats = ScreenLayoutFactory::createLayout(2, 1);
    for (auto& seat : seats) {
        cout << seat.id << " " << seatTypeName(seat.type) << " " << seatStatusName(seat.status) << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        List<Seat> seats = ScreenLayoutFactory.CreateLayout(2, 1);
        foreach (Seat seat in seats)
        {
            Console.WriteLine(seat.Id + " " + seat.Type + " " + seat.Status);
        }
    }
}

enum SeatType
{
    REGULAR,
    PREMIUM
}

enum SeatStatus
{
    AVAILABLE,
    LOCKED,
    BOOKED
}

class Seat
{
    public string Id { get; private set; }
    public SeatType Type { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string id, SeatType type)
    {
        Id = id;
        Type = type;
        Status = SeatStatus.AVAILABLE;
    }
}

class ScreenLayoutFactory
{
    public static List<Seat> CreateLayout(int regularCount, int premiumCount)
    {
        List<Seat> seats = new List<Seat>();
        for (int i = 1; i <= regularCount; i++)
        {
            seats.Add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++)
        {
            seats.Add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func main() {
	seats := ScreenLayoutFactory{}.CreateLayout(2, 1)
	for _, seat := range seats {
		fmt.Println(seat.ID() + " " + seat.Type().String() + " " + seat.Status().String())
	}
}

type SeatType int

const (
	Regular SeatType = iota
	Premium
)

func (t SeatType) String() string {
	if t == Premium {
		return "PREMIUM"
	}
	return "REGULAR"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Locked
	Booked
)

func (s SeatStatus) String() string {
	switch s {
	case Available:
		return "AVAILABLE"
	case Locked:
		return "LOCKED"
	case Booked:
		return "BOOKED"
	}
	return "UNKNOWN"
}

type Seat struct {
	id       string
	seatType SeatType
	status   SeatStatus
}

func NewSeat(id string, seatType SeatType) *Seat {
	return &Seat{id: id, seatType: seatType, status: Available}
}

func (s *Seat) ID() string {
	return s.id
}

func (s *Seat) Type() SeatType {
	return s.seatType
}

func (s *Seat) Status() SeatStatus {
	return s.status
}

func (s *Seat) SetStatus(status SeatStatus) {
	s.status = status
}

type ScreenLayoutFactory struct{}

func (ScreenLayoutFactory) CreateLayout(regularCount, premiumCount int) []*Seat {
	seats := []*Seat{}
	for i := 1; i <= regularCount; i++ {
		seats = append(seats, NewSeat("R"+strconv.Itoa(i), Regular))
	}
	for i := 1; i <= premiumCount; i++ {
		seats = append(seats, NewSeat("P"+strconv.Itoa(i), Premium))
	}
	return seats
}

```

**PricingStrategy, StandardPricingStrategy and Show:**

**java**

```java
import java.util.Map;
import java.util.HashMap;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Show show = new Show("SHOW-1", ScreenLayoutFactory.createLayout(2, 1));
        PricingStrategy pricing = new StandardPricingStrategy();
        for (String seatId : new String[] {"R1", "P1"}) {
            Seat seat = show.getSeat(seatId);
            System.out.println(seatId + " costs " + pricing.getPrice(seat));
        }
        System.out.println("X9 exists: " + (show.getSeat("X9") != null));
    }
}

// Strategy pattern: the booking service does not care HOW a seat's price
// is decided, only that calling getPrice(seat) returns a number
interface PricingStrategy {
    double getPrice(Seat seat);
}

// Concrete strategy: a fixed price per seat type, no demand awareness
class StandardPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Seat seat) {
        if (seat.getType() == SeatType.PREMIUM) {
            return 350.0; // premium seats cost more
        }
        return 200.0; // regular seats cost the base price
    }
}

// One specific screening of a movie, holding every seat that belongs to it
class Show {
    private String id;               // this show's identifier
    private Map<String, Seat> seats; // seat id -> that seat's object

    Show(String id, List<Seat> seatList) {
        this.id = id;
        this.seats = new HashMap<>();
        for (Seat seat : seatList) {
            seats.put(seat.getId(), seat); // index every seat by its id for O(1) lookup
        }
    }

    Seat getSeat(String seatId) {
        return seats.get(seatId); // returns null if the id does not exist on this show
    }
}

enum SeatType {
    REGULAR, PREMIUM
}

enum SeatStatus {
    AVAILABLE, LOCKED, BOOKED
}

class Seat {
    private String id;
    private SeatType type;
    private SeatStatus status;

    Seat(String id, SeatType type) {
        this.id = id;
        this.type = type;
        this.status = SeatStatus.AVAILABLE;
    }

    String getId() {
        return id;
    }

    SeatType getType() {
        return type;
    }

    SeatStatus getStatus() {
        return status;
    }

    void setStatus(SeatStatus status) {
        this.status = status;
    }
}

class ScreenLayoutFactory {
    static List<Seat> createLayout(int regularCount, int premiumCount) {
        List<Seat> seats = new java.util.ArrayList<>();
        for (int i = 1; i <= regularCount; i++) {
            seats.add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

```

**python**

```python
from enum import Enum


class SeatType(Enum):
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"


class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"
    LOCKED = "LOCKED"
    BOOKED = "BOOKED"


class Seat:
    def __init__(self, seat_id, seat_type):
        self.id = seat_id
        self.type = seat_type
        self.status = SeatStatus.AVAILABLE


class ScreenLayoutFactory:
    @staticmethod
    def create_layout(regular_count, premium_count):
        seats = []
        for i in range(1, regular_count + 1):
            seats.append(Seat(f"R{i}", SeatType.REGULAR))
        for i in range(1, premium_count + 1):
            seats.append(Seat(f"P{i}", SeatType.PREMIUM))
        return seats


# Strategy pattern: the booking service does not care HOW a seat's price
# is decided, only that calling get_price(seat) returns a number
class PricingStrategy:
    def get_price(self, seat):
        raise NotImplementedError


# Concrete strategy: a fixed price per seat type, no demand awareness
class StandardPricingStrategy(PricingStrategy):
    def get_price(self, seat):
        if seat.type == SeatType.PREMIUM:
            return 350.0  # premium seats cost more
        return 200.0  # regular seats cost the base price


# One specific screening of a movie, holding every seat that belongs to it
class Show:
    def __init__(self, show_id, seat_list):
        self.id = show_id  # this show's identifier
        self.seats = {}    # seat id -> that seat's object
        for seat in seat_list:
            self.seats[seat.id] = seat  # index every seat by its id for O(1) lookup

    def get_seat(self, seat_id):
        return self.seats.get(seat_id)  # returns None if the id does not exist on this show


def main():
    show = Show("SHOW-1", ScreenLayoutFactory.create_layout(2, 1))
    pricing = StandardPricingStrategy()
    for seat_id in ["R1", "P1"]:
        seat = show.get_seat(seat_id)
        print(f"{seat_id} costs {pricing.get_price(seat)}")
    print(f"X9 exists: {'true' if show.get_seat('X9') is not None else 'false'}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <unordered_map>
#include <vector>
#include <string>
using namespace std;

enum class SeatType { REGULAR, PREMIUM };
enum class SeatStatus { AVAILABLE, LOCKED, BOOKED };

class Seat {
public:
    string id;
    SeatType type;
    SeatStatus status;

    Seat(string id, SeatType type) : id(id), type(type), status(SeatStatus::AVAILABLE) {}
};

class ScreenLayoutFactory {
public:
    static vector<Seat> createLayout(int regularCount, int premiumCount) {
        vector<Seat> seats;
        for (int i = 1; i <= regularCount; i++) {
            seats.push_back(Seat("R" + to_string(i), SeatType::REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.push_back(Seat("P" + to_string(i), SeatType::PREMIUM));
        }
        return seats;
    }
};

// Strategy pattern: the booking service does not care HOW a seat's price
// is decided, only that calling getPrice(seat) returns a number
class PricingStrategy {
public:
    virtual double getPrice(Seat& seat) = 0;
    virtual ~PricingStrategy() {}
};

// Concrete strategy: a fixed price per seat type, no demand awareness
class StandardPricingStrategy : public PricingStrategy {
public:
    double getPrice(Seat& seat) override {
        if (seat.type == SeatType::PREMIUM) {
            return 350.0; // premium seats cost more
        }
        return 200.0; // regular seats cost the base price
    }
};

// One specific screening of a movie, holding every seat that belongs to it
class Show {
private:
    string id;                          // this show's identifier
    unordered_map<string, Seat> seats;  // seat id -> that seat's object

public:
    Show(string id, vector<Seat> seatList) : id(id) {
        for (auto& seat : seatList) {
            seats.insert({seat.id, seat}); // index every seat by its id for O(1) lookup
        }
    }

    Seat* getSeat(string seatId) {
        auto it = seats.find(seatId);
        if (it == seats.end()) return nullptr; // does not exist on this show
        return &(it->second); // return a pointer so callers can mutate the real seat
    }
};

int main() {
    Show show("SHOW-1", ScreenLayoutFactory::createLayout(2, 1));
    StandardPricingStrategy pricing;
    for (string seatId : {"R1", "P1"}) {
        Seat* seat = show.getSeat(seatId);
        cout << seatId << " costs " << fixed << setprecision(1) << pricing.getPrice(*seat) << endl;
    }
    cout << "X9 exists: " << (show.getSeat("X9") != nullptr ? "true" : "false") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        Show show = new Show("SHOW-1", ScreenLayoutFactory.CreateLayout(2, 1));
        PricingStrategy pricing = new StandardPricingStrategy();
        foreach (string seatId in new string[] { "R1", "P1" })
        {
            Seat seat = show.GetSeat(seatId);
            Console.WriteLine(seatId + " costs " + pricing.GetPrice(seat).ToString("0.0", CultureInfo.InvariantCulture));
        }
        Console.WriteLine("X9 exists: " + (show.GetSeat("X9") != null ? "true" : "false"));
    }
}

enum SeatType
{
    REGULAR,
    PREMIUM
}

enum SeatStatus
{
    AVAILABLE,
    LOCKED,
    BOOKED
}

class Seat
{
    public string Id { get; private set; }
    public SeatType Type { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string id, SeatType type)
    {
        Id = id;
        Type = type;
        Status = SeatStatus.AVAILABLE;
    }
}

class ScreenLayoutFactory
{
    public static List<Seat> CreateLayout(int regularCount, int premiumCount)
    {
        List<Seat> seats = new List<Seat>();
        for (int i = 1; i <= regularCount; i++)
        {
            seats.Add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++)
        {
            seats.Add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

interface PricingStrategy
{
    double GetPrice(Seat seat);
}

class StandardPricingStrategy : PricingStrategy
{
    public double GetPrice(Seat seat)
    {
        if (seat.Type == SeatType.PREMIUM)
        {
            return 350.0;
        }
        return 200.0;
    }
}

class Show
{
    private string id;
    private Dictionary<string, Seat> seats;

    public Show(string id, List<Seat> seatList)
    {
        this.id = id;
        seats = new Dictionary<string, Seat>();
        foreach (Seat seat in seatList)
        {
            seats[seat.Id] = seat;
        }
    }

    public Seat GetSeat(string seatId)
    {
        Seat seat;
        if (seats.TryGetValue(seatId, out seat))
        {
            return seat;
        }
        return null;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func main() {
	show := NewShow("SHOW-1", ScreenLayoutFactory{}.CreateLayout(2, 1))
	var pricing PricingStrategy = StandardPricingStrategy{}
	for _, seatID := range []string{"R1", "P1"} {
		seat := show.GetSeat(seatID)
		fmt.Println(seatID + " costs " + strconv.FormatFloat(pricing.GetPrice(seat), 'f', 1, 64))
	}
	fmt.Println("X9 exists: " + strconv.FormatBool(show.GetSeat("X9") != nil))
}

type SeatType int

const (
	Regular SeatType = iota
	Premium
)

func (t SeatType) String() string {
	if t == Premium {
		return "PREMIUM"
	}
	return "REGULAR"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Locked
	Booked
)

func (s SeatStatus) String() string {
	switch s {
	case Available:
		return "AVAILABLE"
	case Locked:
		return "LOCKED"
	case Booked:
		return "BOOKED"
	}
	return "UNKNOWN"
}

type Seat struct {
	id       string
	seatType SeatType
	status   SeatStatus
}

func NewSeat(id string, seatType SeatType) *Seat {
	return &Seat{id: id, seatType: seatType, status: Available}
}

func (s *Seat) ID() string {
	return s.id
}

func (s *Seat) Type() SeatType {
	return s.seatType
}

func (s *Seat) Status() SeatStatus {
	return s.status
}

func (s *Seat) SetStatus(status SeatStatus) {
	s.status = status
}

type ScreenLayoutFactory struct{}

func (ScreenLayoutFactory) CreateLayout(regularCount, premiumCount int) []*Seat {
	seats := []*Seat{}
	for i := 1; i <= regularCount; i++ {
		seats = append(seats, NewSeat("R"+strconv.Itoa(i), Regular))
	}
	for i := 1; i <= premiumCount; i++ {
		seats = append(seats, NewSeat("P"+strconv.Itoa(i), Premium))
	}
	return seats
}

type PricingStrategy interface {
	GetPrice(seat *Seat) float64
}

type StandardPricingStrategy struct{}

func (StandardPricingStrategy) GetPrice(seat *Seat) float64 {
	if seat.Type() == Premium {
		return 350.0
	}
	return 200.0
}

type Show struct {
	id    string
	seats map[string]*Seat
}

func NewShow(id string, seatList []*Seat) *Show {
	show := &Show{id: id, seats: map[string]*Seat{}}
	for _, seat := range seatList {
		show.seats[seat.ID()] = seat
	}
	return show
}

func (s *Show) GetSeat(seatID string) *Seat {
	return s.seats[seatID]
}

```

**BookingObserver, ConsoleBookingObserver and BookingService:**

**java**

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Map;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        // Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
        List<Seat> seatList = ScreenLayoutFactory.createLayout(2, 1); // R1, R2, P1

        Show show = new Show("SHOW-1", seatList);
        PricingStrategy pricing = new StandardPricingStrategy();
        BookingService bookingService = new BookingService(show, pricing);
        bookingService.addObserver(new ConsoleBookingObserver()); // print every outcome

        bookingService.bookSeats(Arrays.asList("R1", "R2")); // both available, succeeds
        bookingService.bookSeats(Arrays.asList("R1", "P1")); // R1 already booked, fails
    }
}

// Observer pattern: anything that wants to react to a booking outcome implements this
interface BookingObserver {
    void onBookingConfirmed(String bookingId, List<String> seatIds, double totalPrice);
    void onBookingFailed(List<String> seatIds, String reason);
}

// One concrete observer: simply prints every booking outcome to the console
class ConsoleBookingObserver implements BookingObserver {
    @Override
    public void onBookingConfirmed(String bookingId, List<String> seatIds, double totalPrice) {
        // report the booking id, exactly which seats, and the final price
        System.out.println("Booking " + bookingId + " confirmed for seats " + seatIds + ", total: " + totalPrice);
    }

    @Override
    public void onBookingFailed(List<String> seatIds, String reason) {
        // report which seats were requested and exactly why it failed
        System.out.println("Booking failed for seats " + seatIds + ": " + reason);
    }
}

// Orchestrates the whole booking flow: check availability, lock, price, confirm
class BookingService {
    private Show show;                          // the show seats are being booked on
    private PricingStrategy pricingStrategy;     // however prices are decided
    private List<BookingObserver> observers = new ArrayList<>(); // everyone watching for outcomes
    private int bookingCounter = 0;              // used to generate readable booking ids

    public BookingService(Show show, PricingStrategy pricingStrategy) {
        this.show = show;
        this.pricingStrategy = pricingStrategy;
    }

    public void addObserver(BookingObserver observer) {
        observers.add(observer); // register a new observer, does not replace existing ones
    }

    // Attempts to book every seat in seatIds as one atomic operation.
    // Returns the new booking id on success, or null if the booking failed
    public String bookSeats(List<String> seatIds) {
        // Step 1: every single requested seat must actually exist and be AVAILABLE
        for (String seatId : seatIds) {
            Seat seat = show.getSeat(seatId);
            if (seat == null || seat.getStatus() != SeatStatus.AVAILABLE) {
                String reason = "Seat " + seatId + " is not available"; // exact reason for the failure
                for (BookingObserver observer : observers) {
                    observer.onBookingFailed(seatIds, reason);
                }
                return null; // fail fast, nothing has been locked or charged yet
            }
        }

        // Step 2: every check passed, lock every seat so nobody else can grab them mid-checkout
        for (String seatId : seatIds) {
            show.getSeat(seatId).setStatus(SeatStatus.LOCKED);
        }

        // Step 3: total the price across every requested seat
        double totalPrice = 0;
        for (String seatId : seatIds) {
            totalPrice += pricingStrategy.getPrice(show.getSeat(seatId));
        }

        // Step 4: "process payment" here in a real system, always succeeds in this demo

        // Step 5: payment succeeded, seats move from LOCKED to permanently BOOKED
        for (String seatId : seatIds) {
            show.getSeat(seatId).setStatus(SeatStatus.BOOKED);
        }

        bookingCounter++; // used to make each booking id unique and readable
        String bookingId = "BKG-" + bookingCounter;
        for (BookingObserver observer : observers) {
            observer.onBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId; // hand the new booking id back to the caller
    }
}

enum SeatType {
    REGULAR, PREMIUM
}

enum SeatStatus {
    AVAILABLE, LOCKED, BOOKED
}

class Seat {
    private String id;
    private SeatType type;
    private SeatStatus status;

    Seat(String id, SeatType type) {
        this.id = id;
        this.type = type;
        this.status = SeatStatus.AVAILABLE;
    }

    String getId() {
        return id;
    }

    SeatType getType() {
        return type;
    }

    SeatStatus getStatus() {
        return status;
    }

    void setStatus(SeatStatus status) {
        this.status = status;
    }
}

class ScreenLayoutFactory {
    static List<Seat> createLayout(int regularCount, int premiumCount) {
        List<Seat> seats = new ArrayList<>();
        for (int i = 1; i <= regularCount; i++) {
            seats.add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

interface PricingStrategy {
    double getPrice(Seat seat);
}

class StandardPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Seat seat) {
        if (seat.getType() == SeatType.PREMIUM) return 350.0;
        return 200.0;
    }
}

class Show {
    private String id;
    private Map<String, Seat> seats;

    Show(String id, List<Seat> seatList) {
        this.id = id;
        this.seats = new HashMap<>();
        for (Seat seat : seatList) {
            seats.put(seat.getId(), seat);
        }
    }

    Seat getSeat(String seatId) {
        return seats.get(seatId);
    }
}

```

**python**

```python
from enum import Enum


class SeatType(Enum):
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"


class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"
    LOCKED = "LOCKED"
    BOOKED = "BOOKED"


class Seat:
    def __init__(self, seat_id, seat_type):
        self.id = seat_id
        self.type = seat_type
        self.status = SeatStatus.AVAILABLE


class ScreenLayoutFactory:
    @staticmethod
    def create_layout(regular_count, premium_count):
        seats = []
        for i in range(1, regular_count + 1):
            seats.append(Seat(f"R{i}", SeatType.REGULAR))
        for i in range(1, premium_count + 1):
            seats.append(Seat(f"P{i}", SeatType.PREMIUM))
        return seats


class PricingStrategy:
    def get_price(self, seat):
        raise NotImplementedError


class StandardPricingStrategy(PricingStrategy):
    def get_price(self, seat):
        if seat.type == SeatType.PREMIUM:
            return 350.0
        return 200.0


class Show:
    def __init__(self, show_id, seat_list):
        self.id = show_id
        self.seats = {}
        for seat in seat_list:
            self.seats[seat.id] = seat

    def get_seat(self, seat_id):
        return self.seats.get(seat_id)


# Observer pattern: anything that wants to react to a booking outcome implements this
class BookingObserver:
    def on_booking_confirmed(self, booking_id, seat_ids, total_price):
        raise NotImplementedError

    def on_booking_failed(self, seat_ids, reason):
        raise NotImplementedError


# One concrete observer: simply prints every booking outcome to the console
class ConsoleBookingObserver(BookingObserver):
    def on_booking_confirmed(self, booking_id, seat_ids, total_price):
        # report the booking id, exactly which seats, and the final price
        print(f"Booking {booking_id} confirmed for seats [{', '.join(seat_ids)}], total: {total_price}")

    def on_booking_failed(self, seat_ids, reason):
        # report which seats were requested and exactly why it failed
        print(f"Booking failed for seats [{', '.join(seat_ids)}]: {reason}")


# Orchestrates the whole booking flow: check availability, lock, price, confirm
class BookingService:
    def __init__(self, show, pricing_strategy):
        self.show = show                        # the show seats are being booked on
        self.pricing_strategy = pricing_strategy  # however prices are decided
        self.observers = []                      # everyone watching for outcomes
        self.booking_counter = 0                 # used to generate readable booking ids

    def add_observer(self, observer):
        self.observers.append(observer)  # register a new observer, does not replace existing ones

    def book_seats(self, seat_ids):
        # Attempts to book every seat in seat_ids as one atomic operation.
        # Returns the new booking id on success, or None if the booking failed

        # Step 1: every single requested seat must actually exist and be AVAILABLE
        for seat_id in seat_ids:
            seat = self.show.get_seat(seat_id)
            if seat is None or seat.status != SeatStatus.AVAILABLE:
                reason = f"Seat {seat_id} is not available"  # exact reason for the failure
                for listener in self.observers:
                    listener.on_booking_failed(seat_ids, reason)
                return None  # fail fast, nothing has been locked or charged yet

        # Step 2: every check passed, lock every seat so nobody else can grab them mid-checkout
        for seat_id in seat_ids:
            self.show.get_seat(seat_id).status = SeatStatus.LOCKED

        # Step 3: total the price across every requested seat
        total_price = 0
        for seat_id in seat_ids:
            total_price += self.pricing_strategy.get_price(self.show.get_seat(seat_id))

        # Step 4: "process payment" here in a real system, always succeeds in this demo

        # Step 5: payment succeeded, seats move from LOCKED to permanently BOOKED
        for seat_id in seat_ids:
            self.show.get_seat(seat_id).status = SeatStatus.BOOKED

        self.booking_counter += 1  # used to make each booking id unique and readable
        booking_id = f"BKG-{self.booking_counter}"
        for listener in self.observers:
            listener.on_booking_confirmed(booking_id, seat_ids, total_price)
        return booking_id  # hand the new booking id back to the caller


if __name__ == "__main__":
    # Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
    seat_list = ScreenLayoutFactory.create_layout(2, 1)  # R1, R2, P1

    show = Show("SHOW-1", seat_list)
    pricing = StandardPricingStrategy()
    booking_service = BookingService(show, pricing)
    booking_service.add_observer(ConsoleBookingObserver())  # print every outcome

    booking_service.book_seats(["R1", "R2"])  # both available, succeeds
    booking_service.book_seats(["R1", "P1"])  # R1 already booked, fails

```

**cpp**

```cpp
#include <iomanip>
#include <unordered_map>
#include <vector>
#include <string>
#include <iostream>
using namespace std;

enum class SeatType { REGULAR, PREMIUM };
enum class SeatStatus { AVAILABLE, LOCKED, BOOKED };

class Seat {
public:
    string id;
    SeatType type;
    SeatStatus status;

    Seat(string id, SeatType type) : id(id), type(type), status(SeatStatus::AVAILABLE) {}
};

class ScreenLayoutFactory {
public:
    static vector<Seat> createLayout(int regularCount, int premiumCount) {
        vector<Seat> seats;
        for (int i = 1; i <= regularCount; i++) {
            seats.push_back(Seat("R" + to_string(i), SeatType::REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.push_back(Seat("P" + to_string(i), SeatType::PREMIUM));
        }
        return seats;
    }
};

class PricingStrategy {
public:
    virtual double getPrice(Seat& seat) = 0;
    virtual ~PricingStrategy() {}
};

class StandardPricingStrategy : public PricingStrategy {
public:
    double getPrice(Seat& seat) override {
        if (seat.type == SeatType::PREMIUM) return 350.0;
        return 200.0;
    }
};

class Show {
private:
    string id;
    unordered_map<string, Seat> seats;

public:
    Show(string id, vector<Seat> seatList) : id(id) {
        for (auto& seat : seatList) {
            seats.insert({seat.id, seat});
        }
    }

    Seat* getSeat(string seatId) {
        auto it = seats.find(seatId);
        if (it == seats.end()) return nullptr;
        return &(it->second);
    }
};

// Observer pattern: anything that wants to react to a booking outcome implements this
class BookingObserver {
public:
    virtual void onBookingConfirmed(string bookingId, vector<string> seatIds, double totalPrice) = 0;
    virtual void onBookingFailed(vector<string> seatIds, string reason) = 0;
    virtual ~BookingObserver() {}
};

// helper to print a vector of seat ids as "[R1, R2]"
string joinSeatIds(vector<string>& seatIds) {
    string result = "[";
    for (size_t i = 0; i < seatIds.size(); i++) {
        result += seatIds[i];
        if (i + 1 < seatIds.size()) result += ", ";
    }
    result += "]";
    return result;
}

// One concrete observer: simply prints every booking outcome to the console
class ConsoleBookingObserver : public BookingObserver {
public:
    void onBookingConfirmed(string bookingId, vector<string> seatIds, double totalPrice) override {
        // report the booking id, exactly which seats, and the final price
        cout << "Booking " << bookingId << " confirmed for seats " << joinSeatIds(seatIds) << ", total: " << fixed << setprecision(1) << totalPrice << endl;
    }

    void onBookingFailed(vector<string> seatIds, string reason) override {
        // report which seats were requested and exactly why it failed
        cout << "Booking failed for seats " << joinSeatIds(seatIds) << ": " << reason << endl;
    }
};

// Orchestrates the whole booking flow: check availability, lock, price, confirm
class BookingService {
private:
    Show& show;                             // the show seats are being booked on
    PricingStrategy* pricingStrategy;        // however prices are decided
    vector<BookingObserver*> observers;      // everyone watching for outcomes
    int bookingCounter;                      // used to generate readable booking ids

public:
    BookingService(Show& show, PricingStrategy* pricingStrategy)
        : show(show), pricingStrategy(pricingStrategy), bookingCounter(0) {}

    void addObserver(BookingObserver* observer) {
        observers.push_back(observer); // register a new observer, does not replace existing ones
    }

    // Attempts to book every seat in seatIds as one atomic operation.
    // Returns the new booking id on success, or an empty string if the booking failed
    string bookSeats(vector<string> seatIds) {
        // Step 1: every single requested seat must actually exist and be AVAILABLE
        for (auto& seatId : seatIds) {
            Seat* seat = show.getSeat(seatId);
            if (seat == nullptr || seat->status != SeatStatus::AVAILABLE) {
                string reason = "Seat " + seatId + " is not available"; // exact reason for the failure
                for (auto listener : observers) {
                    listener->onBookingFailed(seatIds, reason);
                }
                return ""; // fail fast, nothing has been locked or charged yet
            }
        }

        // Step 2: every check passed, lock every seat so nobody else can grab them mid-checkout
        for (auto& seatId : seatIds) {
            show.getSeat(seatId)->status = SeatStatus::LOCKED;
        }

        // Step 3: total the price across every requested seat
        double totalPrice = 0;
        for (auto& seatId : seatIds) {
            totalPrice += pricingStrategy->getPrice(*show.getSeat(seatId));
        }

        // Step 4: "process payment" here in a real system, always succeeds in this demo

        // Step 5: payment succeeded, seats move from LOCKED to permanently BOOKED
        for (auto& seatId : seatIds) {
            show.getSeat(seatId)->status = SeatStatus::BOOKED;
        }

        bookingCounter++; // used to make each booking id unique and readable
        string bookingId = "BKG-" + to_string(bookingCounter);
        for (auto listener : observers) {
            listener->onBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId; // hand the new booking id back to the caller
    }
};

int main() {
    // Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
    vector<Seat> seatList = ScreenLayoutFactory::createLayout(2, 1); // R1, R2, P1

    Show show("SHOW-1", seatList);
    StandardPricingStrategy pricing;
    BookingService bookingService(show, &pricing);
    ConsoleBookingObserver observer;
    bookingService.addObserver(&observer); // print every outcome

    bookingService.bookSeats({"R1", "R2"}); // both available, succeeds
    bookingService.bookSeats({"R1", "P1"}); // R1 already booked, fails

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        List<Seat> seatList = ScreenLayoutFactory.CreateLayout(2, 1);

        Show show = new Show("SHOW-1", seatList);
        PricingStrategy pricing = new StandardPricingStrategy();
        BookingService bookingService = new BookingService(show, pricing);
        bookingService.AddObserver(new ConsoleBookingObserver());

        bookingService.BookSeats(new List<string> { "R1", "R2" });
        bookingService.BookSeats(new List<string> { "R1", "P1" });
    }
}

enum SeatType
{
    REGULAR,
    PREMIUM
}

enum SeatStatus
{
    AVAILABLE,
    LOCKED,
    BOOKED
}

class Seat
{
    public string Id { get; private set; }
    public SeatType Type { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string id, SeatType type)
    {
        Id = id;
        Type = type;
        Status = SeatStatus.AVAILABLE;
    }
}

class ScreenLayoutFactory
{
    public static List<Seat> CreateLayout(int regularCount, int premiumCount)
    {
        List<Seat> seats = new List<Seat>();
        for (int i = 1; i <= regularCount; i++)
        {
            seats.Add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++)
        {
            seats.Add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

interface PricingStrategy
{
    double GetPrice(Seat seat);
}

class StandardPricingStrategy : PricingStrategy
{
    public double GetPrice(Seat seat)
    {
        if (seat.Type == SeatType.PREMIUM)
        {
            return 350.0;
        }
        return 200.0;
    }
}

class Show
{
    private string id;
    private Dictionary<string, Seat> seats;

    public Show(string id, List<Seat> seatList)
    {
        this.id = id;
        seats = new Dictionary<string, Seat>();
        foreach (Seat seat in seatList)
        {
            seats[seat.Id] = seat;
        }
    }

    public Seat GetSeat(string seatId)
    {
        Seat seat;
        if (seats.TryGetValue(seatId, out seat))
        {
            return seat;
        }
        return null;
    }
}

interface BookingObserver
{
    void OnBookingConfirmed(string bookingId, List<string> seatIds, double totalPrice);
    void OnBookingFailed(List<string> seatIds, string reason);
}

class ConsoleBookingObserver : BookingObserver
{
    public void OnBookingConfirmed(string bookingId, List<string> seatIds, double totalPrice)
    {
        Console.WriteLine("Booking " + bookingId + " confirmed for seats [" + string.Join(", ", seatIds) + "], total: " + totalPrice.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnBookingFailed(List<string> seatIds, string reason)
    {
        Console.WriteLine("Booking failed for seats [" + string.Join(", ", seatIds) + "]: " + reason);
    }
}

class BookingService
{
    private Show show;
    private PricingStrategy pricingStrategy;
    private List<BookingObserver> observers = new List<BookingObserver>();
    private int bookingCounter = 0;

    public BookingService(Show show, PricingStrategy pricingStrategy)
    {
        this.show = show;
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(BookingObserver observer)
    {
        observers.Add(observer);
    }

    public string BookSeats(List<string> seatIds)
    {
        foreach (string seatId in seatIds)
        {
            Seat seat = show.GetSeat(seatId);
            if (seat == null || seat.Status != SeatStatus.AVAILABLE)
            {
                string reason = "Seat " + seatId + " is " + "not available";
                foreach (BookingObserver observer in observers)
                {
                    observer.OnBookingFailed(seatIds, reason);
                }
                return null;
            }
        }

        foreach (string seatId in seatIds)
        {
            show.GetSeat(seatId).Status = SeatStatus.LOCKED;
        }

        double totalPrice = 0;
        foreach (string seatId in seatIds)
        {
            totalPrice += pricingStrategy.GetPrice(show.GetSeat(seatId));
        }

        foreach (string seatId in seatIds)
        {
            show.GetSeat(seatId).Status = SeatStatus.BOOKED;
        }

        bookingCounter++;
        string bookingId = "BKG-" + bookingCounter;
        foreach (BookingObserver observer in observers)
        {
            observer.OnBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func main() {
	seatList := ScreenLayoutFactory{}.CreateLayout(2, 1)

	show := NewShow("SHOW-1", seatList)
	var pricing PricingStrategy = StandardPricingStrategy{}
	bookingService := NewBookingService(show, pricing)
	bookingService.AddObserver(ConsoleBookingObserver{})

	bookingService.BookSeats([]string{"R1", "R2"})
	bookingService.BookSeats([]string{"R1", "P1"})
}

type SeatType int

const (
	Regular SeatType = iota
	Premium
)

func (t SeatType) String() string {
	if t == Premium {
		return "PREMIUM"
	}
	return "REGULAR"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Locked
	Booked
)

func (s SeatStatus) String() string {
	switch s {
	case Available:
		return "AVAILABLE"
	case Locked:
		return "LOCKED"
	case Booked:
		return "BOOKED"
	}
	return "UNKNOWN"
}

type Seat struct {
	id       string
	seatType SeatType
	status   SeatStatus
}

func NewSeat(id string, seatType SeatType) *Seat {
	return &Seat{id: id, seatType: seatType, status: Available}
}

func (s *Seat) ID() string {
	return s.id
}

func (s *Seat) Type() SeatType {
	return s.seatType
}

func (s *Seat) Status() SeatStatus {
	return s.status
}

func (s *Seat) SetStatus(status SeatStatus) {
	s.status = status
}

type ScreenLayoutFactory struct{}

func (ScreenLayoutFactory) CreateLayout(regularCount, premiumCount int) []*Seat {
	seats := []*Seat{}
	for i := 1; i <= regularCount; i++ {
		seats = append(seats, NewSeat("R"+strconv.Itoa(i), Regular))
	}
	for i := 1; i <= premiumCount; i++ {
		seats = append(seats, NewSeat("P"+strconv.Itoa(i), Premium))
	}
	return seats
}

type PricingStrategy interface {
	GetPrice(seat *Seat) float64
}

type StandardPricingStrategy struct{}

func (StandardPricingStrategy) GetPrice(seat *Seat) float64 {
	if seat.Type() == Premium {
		return 350.0
	}
	return 200.0
}

type Show struct {
	id    string
	seats map[string]*Seat
}

func NewShow(id string, seatList []*Seat) *Show {
	show := &Show{id: id, seats: map[string]*Seat{}}
	for _, seat := range seatList {
		show.seats[seat.ID()] = seat
	}
	return show
}

func (s *Show) GetSeat(seatID string) *Seat {
	return s.seats[seatID]
}

type BookingObserver interface {
	OnBookingConfirmed(bookingID string, seatIDs []string, totalPrice float64)
	OnBookingFailed(seatIDs []string, reason string)
}

type ConsoleBookingObserver struct{}

func (ConsoleBookingObserver) OnBookingConfirmed(bookingID string, seatIDs []string, totalPrice float64) {
	fmt.Println("Booking " + bookingID + " confirmed for seats [" + strings.Join(seatIDs, ", ") + "], total: " + strconv.FormatFloat(totalPrice, 'f', 1, 64))
}

func (ConsoleBookingObserver) OnBookingFailed(seatIDs []string, reason string) {
	fmt.Println("Booking failed for seats [" + strings.Join(seatIDs, ", ") + "]: " + reason)
}

type BookingService struct {
	show            *Show
	pricingStrategy PricingStrategy
	observers       []BookingObserver
	bookingCounter  int
}

func NewBookingService(show *Show, pricingStrategy PricingStrategy) *BookingService {
	return &BookingService{show: show, pricingStrategy: pricingStrategy}
}

func (b *BookingService) AddObserver(observer BookingObserver) {
	b.observers = append(b.observers, observer)
}

func (b *BookingService) BookSeats(seatIDs []string) string {
	for _, seatID := range seatIDs {
		seat := b.show.GetSeat(seatID)
		if seat == nil || seat.Status() != Available {
			reason := "Seat " + seatID + " is not available"
			for _, observer := range b.observers {
				observer.OnBookingFailed(seatIDs, reason)
			}
			return ""
		}
	}

	for _, seatID := range seatIDs {
		b.show.GetSeat(seatID).SetStatus(Locked)
	}

	totalPrice := 0.0
	for _, seatID := range seatIDs {
		totalPrice += b.pricingStrategy.GetPrice(b.show.GetSeat(seatID))
	}

	for _, seatID := range seatIDs {
		b.show.GetSeat(seatID).SetStatus(Booked)
	}

	b.bookingCounter++
	bookingID := "BKG-" + strconv.Itoa(b.bookingCounter)
	for _, observer := range b.observers {
		observer.OnBookingConfirmed(bookingID, seatIDs, totalPrice)
	}
	return bookingID
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Map;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        // Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
        List<Seat> seatList = ScreenLayoutFactory.createLayout(2, 1); // R1, R2, P1

        Show show = new Show("SHOW-1", seatList);
        PricingStrategy pricing = new StandardPricingStrategy();
        BookingService bookingService = new BookingService(show, pricing);
        bookingService.addObserver(new ConsoleBookingObserver()); // print every outcome

        bookingService.bookSeats(Arrays.asList("R1", "R2")); // both available, succeeds
        bookingService.bookSeats(Arrays.asList("R1", "P1")); // R1 already booked, fails
    }
}

enum SeatType {
    REGULAR, PREMIUM
}

enum SeatStatus {
    AVAILABLE, LOCKED, BOOKED
}

class Seat {
    private String id;
    private SeatType type;
    private SeatStatus status;

    Seat(String id, SeatType type) {
        this.id = id;
        this.type = type;
        this.status = SeatStatus.AVAILABLE;
    }

    String getId() {
        return id;
    }

    SeatType getType() {
        return type;
    }

    SeatStatus getStatus() {
        return status;
    }

    void setStatus(SeatStatus status) {
        this.status = status;
    }
}

class ScreenLayoutFactory {
    static List<Seat> createLayout(int regularCount, int premiumCount) {
        List<Seat> seats = new ArrayList<>();
        for (int i = 1; i <= regularCount; i++) {
            seats.add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

interface PricingStrategy {
    double getPrice(Seat seat);
}

class StandardPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Seat seat) {
        if (seat.getType() == SeatType.PREMIUM) return 350.0;
        return 200.0;
    }
}

class Show {
    private String id;
    private Map<String, Seat> seats;

    Show(String id, List<Seat> seatList) {
        this.id = id;
        this.seats = new HashMap<>();
        for (Seat seat : seatList) {
            seats.put(seat.getId(), seat);
        }
    }

    Seat getSeat(String seatId) {
        return seats.get(seatId);
    }
}

interface BookingObserver {
    void onBookingConfirmed(String bookingId, List<String> seatIds, double totalPrice);
    void onBookingFailed(List<String> seatIds, String reason);
}

class ConsoleBookingObserver implements BookingObserver {
    @Override
    public void onBookingConfirmed(String bookingId, List<String> seatIds, double totalPrice) {
        System.out.println("Booking " + bookingId + " confirmed for seats " + seatIds + ", total: " + totalPrice);
    }

    @Override
    public void onBookingFailed(List<String> seatIds, String reason) {
        System.out.println("Booking failed for seats " + seatIds + ": " + reason);
    }
}

class BookingService {
    private Show show;
    private PricingStrategy pricingStrategy;
    private List<BookingObserver> observers = new ArrayList<>();
    private int bookingCounter = 0;

    BookingService(Show show, PricingStrategy pricingStrategy) {
        this.show = show;
        this.pricingStrategy = pricingStrategy;
    }

    void addObserver(BookingObserver observer) {
        observers.add(observer);
    }

    String bookSeats(List<String> seatIds) {
        for (String seatId : seatIds) {
            Seat seat = show.getSeat(seatId);
            if (seat == null || seat.getStatus() != SeatStatus.AVAILABLE) {
                String reason = "Seat " + seatId + " is not available";
                for (BookingObserver observer : observers) {
                    observer.onBookingFailed(seatIds, reason);
                }
                return null;
            }
        }

        for (String seatId : seatIds) {
            show.getSeat(seatId).setStatus(SeatStatus.LOCKED);
        }

        double totalPrice = 0;
        for (String seatId : seatIds) {
            totalPrice += pricingStrategy.getPrice(show.getSeat(seatId));
        }

        for (String seatId : seatIds) {
            show.getSeat(seatId).setStatus(SeatStatus.BOOKED);
        }

        bookingCounter++;
        String bookingId = "BKG-" + bookingCounter;
        for (BookingObserver observer : observers) {
            observer.onBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId;
    }
}

```

**python**

```python
from enum import Enum


class SeatType(Enum):
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"


class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"
    LOCKED = "LOCKED"
    BOOKED = "BOOKED"


class Seat:
    def __init__(self, seat_id, seat_type):
        self.id = seat_id
        self.type = seat_type
        self.status = SeatStatus.AVAILABLE


class ScreenLayoutFactory:
    @staticmethod
    def create_layout(regular_count, premium_count):
        seats = []
        for i in range(1, regular_count + 1):
            seats.append(Seat(f"R{i}", SeatType.REGULAR))
        for i in range(1, premium_count + 1):
            seats.append(Seat(f"P{i}", SeatType.PREMIUM))
        return seats


class PricingStrategy:
    def get_price(self, seat):
        raise NotImplementedError


class StandardPricingStrategy(PricingStrategy):
    def get_price(self, seat):
        if seat.type == SeatType.PREMIUM:
            return 350.0
        return 200.0


class Show:
    def __init__(self, show_id, seat_list):
        self.id = show_id
        self.seats = {}
        for seat in seat_list:
            self.seats[seat.id] = seat

    def get_seat(self, seat_id):
        return self.seats.get(seat_id)


class BookingObserver:
    def on_booking_confirmed(self, booking_id, seat_ids, total_price):
        raise NotImplementedError

    def on_booking_failed(self, seat_ids, reason):
        raise NotImplementedError


class ConsoleBookingObserver(BookingObserver):
    def on_booking_confirmed(self, booking_id, seat_ids, total_price):
        print(f"Booking {booking_id} confirmed for seats [{', '.join(seat_ids)}], total: {total_price}")

    def on_booking_failed(self, seat_ids, reason):
        print(f"Booking failed for seats [{', '.join(seat_ids)}]: {reason}")


class BookingService:
    def __init__(self, show, pricing_strategy):
        self.show = show
        self.pricing_strategy = pricing_strategy
        self.observers = []
        self.booking_counter = 0

    def add_observer(self, observer):
        self.observers.append(observer)

    def book_seats(self, seat_ids):
        for seat_id in seat_ids:
            seat = self.show.get_seat(seat_id)
            if seat is None or seat.status != SeatStatus.AVAILABLE:
                reason = f"Seat {seat_id} is not available"
                for listener in self.observers:
                    listener.on_booking_failed(seat_ids, reason)
                return None

        for seat_id in seat_ids:
            self.show.get_seat(seat_id).status = SeatStatus.LOCKED

        total_price = 0
        for seat_id in seat_ids:
            total_price += self.pricing_strategy.get_price(self.show.get_seat(seat_id))

        for seat_id in seat_ids:
            self.show.get_seat(seat_id).status = SeatStatus.BOOKED

        self.booking_counter += 1
        booking_id = f"BKG-{self.booking_counter}"
        for listener in self.observers:
            listener.on_booking_confirmed(booking_id, seat_ids, total_price)
        return booking_id


if __name__ == "__main__":
    # Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
    seat_list = ScreenLayoutFactory.create_layout(2, 1)  # R1, R2, P1

    show = Show("SHOW-1", seat_list)
    pricing = StandardPricingStrategy()
    booking_service = BookingService(show, pricing)
    booking_service.add_observer(ConsoleBookingObserver())  # print every outcome

    booking_service.book_seats(["R1", "R2"])  # both available, succeeds
    booking_service.book_seats(["R1", "P1"])  # R1 already booked, fails

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <vector>
#include <string>
#include <unordered_map>
using namespace std;

enum class SeatType { REGULAR, PREMIUM };
enum class SeatStatus { AVAILABLE, LOCKED, BOOKED };

class Seat {
public:
    string id;
    SeatType type;
    SeatStatus status;

    Seat(string id, SeatType type) : id(id), type(type), status(SeatStatus::AVAILABLE) {}
};

class ScreenLayoutFactory {
public:
    static vector<Seat> createLayout(int regularCount, int premiumCount) {
        vector<Seat> seats;
        for (int i = 1; i <= regularCount; i++) {
            seats.push_back(Seat("R" + to_string(i), SeatType::REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++) {
            seats.push_back(Seat("P" + to_string(i), SeatType::PREMIUM));
        }
        return seats;
    }
};

class PricingStrategy {
public:
    virtual double getPrice(Seat& seat) = 0;
    virtual ~PricingStrategy() {}
};

class StandardPricingStrategy : public PricingStrategy {
public:
    double getPrice(Seat& seat) override {
        if (seat.type == SeatType::PREMIUM) return 350.0;
        return 200.0;
    }
};

class Show {
private:
    string id;
    unordered_map<string, Seat> seats;

public:
    Show(string id, vector<Seat> seatList) : id(id) {
        for (auto& seat : seatList) {
            seats.insert({seat.id, seat});
        }
    }

    Seat* getSeat(string seatId) {
        auto it = seats.find(seatId);
        if (it == seats.end()) return nullptr;
        return &(it->second);
    }
};

class BookingObserver {
public:
    virtual void onBookingConfirmed(string bookingId, vector<string> seatIds, double totalPrice) = 0;
    virtual void onBookingFailed(vector<string> seatIds, string reason) = 0;
    virtual ~BookingObserver() {}
};

string joinSeatIds(vector<string>& seatIds) {
    string result = "[";
    for (size_t i = 0; i < seatIds.size(); i++) {
        result += seatIds[i];
        if (i + 1 < seatIds.size()) result += ", ";
    }
    result += "]";
    return result;
}

class ConsoleBookingObserver : public BookingObserver {
public:
    void onBookingConfirmed(string bookingId, vector<string> seatIds, double totalPrice) override {
        cout << "Booking " << bookingId << " confirmed for seats " << joinSeatIds(seatIds) << ", total: " << fixed << setprecision(1) << totalPrice << endl;
    }

    void onBookingFailed(vector<string> seatIds, string reason) override {
        cout << "Booking failed for seats " << joinSeatIds(seatIds) << ": " << reason << endl;
    }
};

class BookingService {
private:
    Show& show;
    PricingStrategy* pricingStrategy;
    vector<BookingObserver*> observers;
    int bookingCounter;

public:
    BookingService(Show& show, PricingStrategy* pricingStrategy)
        : show(show), pricingStrategy(pricingStrategy), bookingCounter(0) {}

    void addObserver(BookingObserver* observer) {
        observers.push_back(observer);
    }

    string bookSeats(vector<string> seatIds) {
        for (auto& seatId : seatIds) {
            Seat* seat = show.getSeat(seatId);
            if (seat == nullptr || seat->status != SeatStatus::AVAILABLE) {
                string reason = "Seat " + seatId + " is not available";
                for (auto listener : observers) {
                    listener->onBookingFailed(seatIds, reason);
                }
                return "";
            }
        }

        for (auto& seatId : seatIds) {
            show.getSeat(seatId)->status = SeatStatus::LOCKED;
        }

        double totalPrice = 0;
        for (auto& seatId : seatIds) {
            totalPrice += pricingStrategy->getPrice(*show.getSeat(seatId));
        }

        for (auto& seatId : seatIds) {
            show.getSeat(seatId)->status = SeatStatus::BOOKED;
        }

        bookingCounter++;
        string bookingId = "BKG-" + to_string(bookingCounter);
        for (auto listener : observers) {
            listener->onBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId;
    }
};

int main() {
    // Factory pattern builds the seating layout: 2 regular seats, 1 premium seat
    vector<Seat> seatList = ScreenLayoutFactory::createLayout(2, 1); // R1, R2, P1

    Show show("SHOW-1", seatList);
    StandardPricingStrategy pricing;
    BookingService bookingService(show, &pricing);
    ConsoleBookingObserver observer;
    bookingService.addObserver(&observer); // print every outcome

    bookingService.bookSeats({"R1", "R2"}); // both available, succeeds
    bookingService.bookSeats({"R1", "P1"}); // R1 already booked, fails

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        List<Seat> seatList = ScreenLayoutFactory.CreateLayout(2, 1);

        Show show = new Show("SHOW-1", seatList);
        PricingStrategy pricing = new StandardPricingStrategy();
        BookingService bookingService = new BookingService(show, pricing);
        bookingService.AddObserver(new ConsoleBookingObserver());

        bookingService.BookSeats(new List<string> { "R1", "R2" });
        bookingService.BookSeats(new List<string> { "R1", "P1" });
    }
}

enum SeatType
{
    REGULAR,
    PREMIUM
}

enum SeatStatus
{
    AVAILABLE,
    LOCKED,
    BOOKED
}

class Seat
{
    public string Id { get; private set; }
    public SeatType Type { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string id, SeatType type)
    {
        Id = id;
        Type = type;
        Status = SeatStatus.AVAILABLE;
    }
}

class ScreenLayoutFactory
{
    public static List<Seat> CreateLayout(int regularCount, int premiumCount)
    {
        List<Seat> seats = new List<Seat>();
        for (int i = 1; i <= regularCount; i++)
        {
            seats.Add(new Seat("R" + i, SeatType.REGULAR));
        }
        for (int i = 1; i <= premiumCount; i++)
        {
            seats.Add(new Seat("P" + i, SeatType.PREMIUM));
        }
        return seats;
    }
}

interface PricingStrategy
{
    double GetPrice(Seat seat);
}

class StandardPricingStrategy : PricingStrategy
{
    public double GetPrice(Seat seat)
    {
        if (seat.Type == SeatType.PREMIUM)
        {
            return 350.0;
        }
        return 200.0;
    }
}

class Show
{
    private string id;
    private Dictionary<string, Seat> seats;

    public Show(string id, List<Seat> seatList)
    {
        this.id = id;
        seats = new Dictionary<string, Seat>();
        foreach (Seat seat in seatList)
        {
            seats[seat.Id] = seat;
        }
    }

    public Seat GetSeat(string seatId)
    {
        Seat seat;
        if (seats.TryGetValue(seatId, out seat))
        {
            return seat;
        }
        return null;
    }
}

interface BookingObserver
{
    void OnBookingConfirmed(string bookingId, List<string> seatIds, double totalPrice);
    void OnBookingFailed(List<string> seatIds, string reason);
}

class ConsoleBookingObserver : BookingObserver
{
    public void OnBookingConfirmed(string bookingId, List<string> seatIds, double totalPrice)
    {
        Console.WriteLine("Booking " + bookingId + " confirmed for seats [" + string.Join(", ", seatIds) + "], total: " + totalPrice.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnBookingFailed(List<string> seatIds, string reason)
    {
        Console.WriteLine("Booking failed for seats [" + string.Join(", ", seatIds) + "]: " + reason);
    }
}

class BookingService
{
    private Show show;
    private PricingStrategy pricingStrategy;
    private List<BookingObserver> observers = new List<BookingObserver>();
    private int bookingCounter = 0;

    public BookingService(Show show, PricingStrategy pricingStrategy)
    {
        this.show = show;
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(BookingObserver observer)
    {
        observers.Add(observer);
    }

    public string BookSeats(List<string> seatIds)
    {
        foreach (string seatId in seatIds)
        {
            Seat seat = show.GetSeat(seatId);
            if (seat == null || seat.Status != SeatStatus.AVAILABLE)
            {
                string reason = "Seat " + seatId + " is " + "not available";
                foreach (BookingObserver observer in observers)
                {
                    observer.OnBookingFailed(seatIds, reason);
                }
                return null;
            }
        }

        foreach (string seatId in seatIds)
        {
            show.GetSeat(seatId).Status = SeatStatus.LOCKED;
        }

        double totalPrice = 0;
        foreach (string seatId in seatIds)
        {
            totalPrice += pricingStrategy.GetPrice(show.GetSeat(seatId));
        }

        foreach (string seatId in seatIds)
        {
            show.GetSeat(seatId).Status = SeatStatus.BOOKED;
        }

        bookingCounter++;
        string bookingId = "BKG-" + bookingCounter;
        foreach (BookingObserver observer in observers)
        {
            observer.OnBookingConfirmed(bookingId, seatIds, totalPrice);
        }
        return bookingId;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func main() {
	seatList := ScreenLayoutFactory{}.CreateLayout(2, 1)

	show := NewShow("SHOW-1", seatList)
	var pricing PricingStrategy = StandardPricingStrategy{}
	bookingService := NewBookingService(show, pricing)
	bookingService.AddObserver(ConsoleBookingObserver{})

	bookingService.BookSeats([]string{"R1", "R2"})
	bookingService.BookSeats([]string{"R1", "P1"})
}

type SeatType int

const (
	Regular SeatType = iota
	Premium
)

func (t SeatType) String() string {
	if t == Premium {
		return "PREMIUM"
	}
	return "REGULAR"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Locked
	Booked
)

func (s SeatStatus) String() string {
	switch s {
	case Available:
		return "AVAILABLE"
	case Locked:
		return "LOCKED"
	case Booked:
		return "BOOKED"
	}
	return "UNKNOWN"
}

type Seat struct {
	id       string
	seatType SeatType
	status   SeatStatus
}

func NewSeat(id string, seatType SeatType) *Seat {
	return &Seat{id: id, seatType: seatType, status: Available}
}

func (s *Seat) ID() string {
	return s.id
}

func (s *Seat) Type() SeatType {
	return s.seatType
}

func (s *Seat) Status() SeatStatus {
	return s.status
}

func (s *Seat) SetStatus(status SeatStatus) {
	s.status = status
}

type ScreenLayoutFactory struct{}

func (ScreenLayoutFactory) CreateLayout(regularCount, premiumCount int) []*Seat {
	seats := []*Seat{}
	for i := 1; i <= regularCount; i++ {
		seats = append(seats, NewSeat("R"+strconv.Itoa(i), Regular))
	}
	for i := 1; i <= premiumCount; i++ {
		seats = append(seats, NewSeat("P"+strconv.Itoa(i), Premium))
	}
	return seats
}

type PricingStrategy interface {
	GetPrice(seat *Seat) float64
}

type StandardPricingStrategy struct{}

func (StandardPricingStrategy) GetPrice(seat *Seat) float64 {
	if seat.Type() == Premium {
		return 350.0
	}
	return 200.0
}

type Show struct {
	id    string
	seats map[string]*Seat
}

func NewShow(id string, seatList []*Seat) *Show {
	show := &Show{id: id, seats: map[string]*Seat{}}
	for _, seat := range seatList {
		show.seats[seat.ID()] = seat
	}
	return show
}

func (s *Show) GetSeat(seatID string) *Seat {
	return s.seats[seatID]
}

type BookingObserver interface {
	OnBookingConfirmed(bookingID string, seatIDs []string, totalPrice float64)
	OnBookingFailed(seatIDs []string, reason string)
}

type ConsoleBookingObserver struct{}

func (ConsoleBookingObserver) OnBookingConfirmed(bookingID string, seatIDs []string, totalPrice float64) {
	fmt.Println("Booking " + bookingID + " confirmed for seats [" + strings.Join(seatIDs, ", ") + "], total: " + strconv.FormatFloat(totalPrice, 'f', 1, 64))
}

func (ConsoleBookingObserver) OnBookingFailed(seatIDs []string, reason string) {
	fmt.Println("Booking failed for seats [" + strings.Join(seatIDs, ", ") + "]: " + reason)
}

type BookingService struct {
	show            *Show
	pricingStrategy PricingStrategy
	observers       []BookingObserver
	bookingCounter  int
}

func NewBookingService(show *Show, pricingStrategy PricingStrategy) *BookingService {
	return &BookingService{show: show, pricingStrategy: pricingStrategy}
}

func (b *BookingService) AddObserver(observer BookingObserver) {
	b.observers = append(b.observers, observer)
}

func (b *BookingService) BookSeats(seatIDs []string) string {
	for _, seatID := range seatIDs {
		seat := b.show.GetSeat(seatID)
		if seat == nil || seat.Status() != Available {
			reason := "Seat " + seatID + " is not available"
			for _, observer := range b.observers {
				observer.OnBookingFailed(seatIDs, reason)
			}
			return ""
		}
	}

	for _, seatID := range seatIDs {
		b.show.GetSeat(seatID).SetStatus(Locked)
	}

	totalPrice := 0.0
	for _, seatID := range seatIDs {
		totalPrice += b.pricingStrategy.GetPrice(b.show.GetSeat(seatID))
	}

	for _, seatID := range seatIDs {
		b.show.GetSeat(seatID).SetStatus(Booked)
	}

	b.bookingCounter++
	bookingID := "BKG-" + strconv.Itoa(b.bookingCounter)
	for _, observer := range b.observers {
		observer.OnBookingConfirmed(bookingID, seatIDs, totalPrice)
	}
	return bookingID
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      movieticket/
        SeatType.java
        SeatStatus.java
        Seat.java
        ScreenLayoutFactory.java
        PricingStrategy.java
        StandardPricingStrategy.java
        Show.java
        BookingObserver.java
        ConsoleBookingObserver.java
        BookingService.java
        Main.java
```

**python**

```python
movie_ticket/
  seat_type.py
  seat_status.py
  seat.py
  screen_layout_factory.py
  pricing_strategy.py
  show.py
  booking_observer.py
  booking_service.py
  main.py
```

**cpp**

```cpp
movie_ticket/
  Seat.h
  ScreenLayoutFactory.h
  PricingStrategy.h
  Show.h
  BookingObserver.h
  BookingService.h
  main.cpp
```

**csharp**

```csharp
movie_ticket/
  SeatType.cs
  SeatStatus.cs
  Seat.cs
  ScreenLayoutFactory.cs
  PricingStrategy.cs
  Show.cs
  BookingObserver.cs
  BookingService.cs
  Program.cs
```

**go**

```go
movie_ticket/
  seat_type.go
  seat_status.go
  seat.go
  screen_layout_factory.go
  pricing_strategy.go
  show.go
  booking_observer.go
  booking_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/
              main/
                java/
                  movieticket/
                    SeatType.java
                    SeatStatus.java
                    Seat.java
                    ScreenLayoutFactory.java
                    PricingStrategy.java
                    StandardPricingStrategy.java
                    Show.java
                    BookingObserver.java
                    ConsoleBookingObserver.java
                    BookingService.java
                    Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why check availability for ALL requested seats before locking ANY of them? Because locking one seat and then discovering a second is unavailable would leave the first seat pointlessly locked, checking everything upfront keeps the operation cleanly all-or-nothing.
- Why is a LOCKED status needed at all, why not go straight from AVAILABLE to BOOKED? Because a real system needs a window for payment processing, LOCKED represents "reserved but not yet paid," a genuinely necessary intermediate state.
- Why does BookingService hold seat lookups through Show rather than directly holding a list of Seat objects itself? Because Show is the natural owner of "which seats exist for this screening," BookingService should only know how to run the booking workflow, not manage seat inventory itself.

---

## Trade-offs & Alternative Designs

- An alternative could use optimistic locking (a version number per seat, checked and incremented atomically) instead of an explicit LOCKED status, better for high-throughput distributed systems, more complex to reason about for a teaching-oriented design.
- A simpler design could skip the LOCKED intermediate state entirely and go straight to BOOKED, simpler code, but leaves no window to actually process payment before committing the seat.
- Using a message queue to serialize all booking requests for a given show would avoid explicit locking altogether, a legitimate production pattern, but adds infrastructure complexity not needed at this design’s scope.

---

## Production Considerations & Best Practices

- Add a background job that releases LOCKED seats back to AVAILABLE if checkout is not completed within a reasonable timeout.
- Persist every booking and seat status change (already modeled in the ER diagram) so bookings survive a server restart.
- Rate-limit booking attempts per user to prevent a single client from repeatedly locking and abandoning seats.
- Expose a read-only seat map API separately from bookSeats(), so a UI can show live availability without risking accidental mutation.
