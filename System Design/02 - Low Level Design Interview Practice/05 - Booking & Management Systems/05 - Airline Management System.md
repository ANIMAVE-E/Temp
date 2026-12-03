# Airline Management System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: IndiGo, MakeMyTrip, Amadeus · Full Access

Source: https://algorithmxlr8.io/lld-problems/airline-management-system

## Content

## 1. Problem Statement

Design an **Airline Management System** (the seat-booking core of it) that lets passengers book a seat on a flight by seat class (ECONOMY, BUSINESS), assigns a specific physical seat when one is free, and prices the fare **dynamically based on demand**: the more of a class is already sold, the higher the fare for the next booking. When a class is completely sold out, additional passengers can be placed on a **waitlist** (bounded overbooking) instead of being turned away immediately, and are automatically promoted into any seat that later becomes free through a cancellation.- **Actors:** Passenger (books, cancels), AirlineBookingService (the core orchestrator).
- **Scope:** a single flight with multiple seat classes, demand-based fares, per-class FIFO waitlists, cancellation with automatic waitlist promotion.

This differs from Movie Ticket Booking (which locks a customer-chosen seat) and Concert Ticketing (which is capacity-only, no specific seats) by combining specific seat assignment with demand-based pricing and a waitlist that activates only once physical seats run out.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Seat inventory:** register seats for a flight, grouped by seat class (ECONOMY, BUSINESS).
- **Booking:** a passenger requests a seat class; the system assigns the first available seat in that class.
- **Dynamic pricing:** the fare charged depends on how much of that class is already sold at booking time.
- **Waitlist:** if no seat is free, the passenger joins a per-class FIFO waitlist, bounded by an overbooking limit.
- **Cancellation:** cancelling a confirmed booking frees its seat and automatically promotes the longest-waiting waitlisted passenger, if any.
- **Rejection:** if both the class and its waitlist are full, the booking is rejected with a clear reason.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/airline-management-system/1784901700788-733293340.png)

- **Scalability:** supporting many flights and seat classes must not require touching existing booking logic.
- **Extensibility:** new pricing tiers or seat classes should plug in without rewriting the service.
- **Maintainability:** pricing, notification, and seat-creation concerns are isolated in their own classes.
- **Performance:** seat lookup and booking are O(1) or O(seats-in-class) via in-memory maps.
- **Thread safety:** two passengers booking the last seat of a class concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Can a passenger pick a specific seat (window/aisle), or is any free seat in the class acceptable?
- Should the waitlist be per-class, or should a full BUSINESS request ever fall back to ECONOMY?
- Should the fare be locked at booking time, or recomputed if the passenger is later promoted from a waitlist?
- Is overbooking allowed at all, or must the airline strictly never sell more than physical capacity?
- Should partial refunds be modeled on cancellation, or is refund policy out of scope?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- The system assigns the first available seat in the requested class automatically. **Passenger-chosen exact seat selection is deliberately out of scope** here, since that mechanic is already covered in depth by the Movie Ticket Booking System design.
- Waitlisted bookings are not charged a fare until they are promoted to an actual seat; the fare is computed fresh at promotion time using the demand at that moment.
- Overbooking is modeled as a bounded per-class waitlist (a fixed extra capacity), not unlimited overselling.
- Cancellation refund policy, fuel-level fare adjustments, and multi-leg connecting flights are noted as future extensions, not implemented.

---

## 6. Core Entities

The design centers on **five core entities**:

![](../images/airline-management-system/1784901702241-487210571.png)

- **Flight:** owns a set of seats and a per-class waitlist.
- **Seat:** a physical seat with a class and a status (AVAILABLE, BOOKED).
- **SeatClass:** an enum (ECONOMY, BUSINESS) driving the base fare.
- **Passenger:** the person booking travel.
- **Booking:** ties a passenger to a seat class, possibly a specific seat, a fare, and a status.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/airline-management-system/1784901703871-836337455.png)

- **Flight to Seat** is one-to-many.
- **Flight to Waitlist** is one-to-many, one queue per seat class.
- **Passenger to Booking** is one-to-many.
- **Booking to Seat** is zero-or-one (a waitlisted booking has no seat yet).

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/airline-management-system/1784901719381-411987401.png)

---

## 9. Design Patterns Used

Three patterns keep pricing, notification, and seat creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Dynamic Pricing)

**Why needed:** fares depend on how full a class is, and that demand curve is a business rule that changes independently of the booking workflow.

![](../images/airline-management-system/1784901706360-73580709.png)

**Why it is the best fit:** a new pricing model (seasonal surcharge, loyalty discount) is a new class implementing the same interface, with zero changes to AirlineBookingService. **What it solves:** it isolates a frequently-tuned business rule (pricing) from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** confirmations, waitlisting, cancellations, and promotions are all events other parts of a real system would want to react to.

![](../images/airline-management-system/1784901707905-18935651.png)

**Why it is the best fit:** AirlineBookingService does not need to know who is listening. **What it solves:** it decouples the core booking workflow from side effects like email and SMS.

### 9.3 Factory Pattern (Seat Creation)

**Why needed:** seat id generation per class should not be scattered across setup code.

![](../images/airline-management-system/1784901709527-470464996.png)

**Why it is the best fit:** configuring a new flight becomes a couple of factory calls. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Seat:** attributes seatId, seatClass, status; responsibility: track whether one physical seat is free.
- **SeatFactory:** method createSeats(flight, seatClass, count); responsibility: generate correctly-prefixed seat ids.
- **Booking:** attributes bookingId, passengerId, seatId, seatClass, fare, status; responsibility: capture one booking end-to-end, confirmed or waitlisted.
- **AirlineBookingService:** the orchestrator; responsibility: find or waitlist a seat, compute fares, process cancellations and promotions, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/airline-management-system/1784901712028-644460660.png)

- **FlightPricingStrategy:** calculateFare(seatClass, soldCount, capacity): abstracts away exactly how a fare is derived.
- **BookingObserver:** onBookingConfirmed / onBookingWaitlisted / onBookingCancelled / onWaitlistPromoted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **confirmed booking with demand pricing**, a **waitlisted booking**, and a **cancellation that auto-promotes a waitlisted passenger**.

### 12.1 Confirmed Booking with Demand-Based Fare

![](../images/airline-management-system/1784901723407-31900735.png)

### 12.2 Booking Waitlisted (Class Full)

![](../images/airline-management-system/1784901725323-371180206.png)

### 12.3 Cancellation with Automatic Waitlist Promotion

![](../images/airline-management-system/1784901727089-877364959.png)

---

## 13. Important Workflows

The **end-to-end happy path**, alongside its waitlist and cancellation branches, looks like this:

![](../images/airline-management-system/1784901714245-469012933.png)

- **Happy path:** book → seat found → compute fare from current demand → mark BOOKED → CONFIRMED.
- **Waitlist path:** book → no seat found → waitlist has room → join FIFO queue → WAITLISTED.
- **Cancellation path:** cancel → free seat → if waitlist non-empty, promote the longest-waiting entry into the freed seat.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **bookSeat(passengerId, seatClass):** assigns a free seat and computes its fare, or joins the waitlist, or throws if both are full.
- **cancelBooking(bookingId):** frees a confirmed booking's seat (or removes a waitlisted entry) and triggers waitlist promotion if applicable.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/airline-management-system/1784901715856-17915111.png)

- **SeatClassFullException:** no seat is free and the waitlist for that class is also at capacity.
- **InvalidBookingException:** an unknown seat class or a non-positive count during setup.
- **BookingNotFoundException:** cancelBooking is called with an unknown or already-cancelled booking id.

---

## 16. Concurrency Considerations

The **critical race** is two passengers booking the last available seat in a class at the same moment.

![](../images/airline-management-system/1784901717347-640004024.png)

Synchronizing the seat-search-and-mark step per flight ensures the check and the status update happen **atomically**, so only one booking can ever claim a given seat, and the loser is correctly waitlisted rather than also confirmed.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new pricing scheme (seasonal surcharge, loyalty discount) is a new FlightPricingStrategy implementation, swapped in without touching AirlineBookingService.
- A new notification channel (SMS, push) is a new BookingObserver implementation.
- A new seat class (PREMIUM_ECONOMY) is a new enum value plus a base fare entry, not a structural change.
- Passenger-chosen exact seats can be layered on top by adding an overload that targets a specific seatId instead of just a class.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Seat tracks state, FlightPricingStrategy computes fares, BookingObserver reacts to events, each for one reason to change.
- **Open/Closed:** new pricing or notification behavior extends via new classes, not edits to AirlineBookingService.
- **Liskov Substitution:** any FlightPricingStrategy or BookingObserver implementation can replace another without breaking the service.
- **Interface Segregation:** BookingObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** AirlineBookingService depends on the FlightPricingStrategy and BookingObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- Booking when both the class and its waitlist are completely full throws SeatClassFullException.
- Cancelling a waitlisted (not yet seated) booking simply removes it from the queue, no seat to free.
- Cancelling the same booking twice throws BookingNotFoundException on the second call.
- A promoted waitlist passenger is charged the fare current at promotion time, which may differ from what it would have been at original request time.

---

## 20. Complexity Analysis

- **bookSeat:** O(seats-in-class) to scan for a free seat, or O(1) with a per-class free-seat pool.
- **cancelBooking:** O(1) to free the seat plus O(1) to pop the head of the waitlist queue.
- **Space:** O(seats + bookings + waitlisted) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/airline-management-system/1784901728702-483387562.png)

- An index on Seat(flightId, seatClass, status) speeds up the "find a free seat in this class" query.
- A separate Waitlist table (flightId, seatClass, bookingId, position) would back the FIFO queue in a persistent deployment.

---

## 22. Improvements & Follow-Up Questions

- Support passenger-chosen exact seats layered on top of the class-based assignment.
- Model multi-leg connecting flights as a sequence of bookings tied together.
- Add partial-refund tiers based on how close to departure a cancellation happens.
- In a distributed deployment, move seat-status locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

Seat, SeatClass, SeatStatus and SeatFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        SeatFactory factory = new SeatFactory();
        java.util.List<Seat> seats = new java.util.ArrayList<>();
        seats.addAll(factory.createSeats(SeatClass.ECONOMY, 2));
        seats.addAll(factory.createSeats(SeatClass.BUSINESS, 1));
        seats.addAll(factory.createSeats(SeatClass.ECONOMY, 1));
        seats.get(0).setStatus(SeatStatus.BOOKED);
        for (Seat s : seats) {
            System.out.println(s.getSeatId() + " " + s.getSeatClass() + " " + s.getStatus() + ", available: " + (s.isAvailable() ? "yes" : "no"));
        }
    }
}

// Seat class drives the base fare.
enum SeatClass {
    ECONOMY, // cheaper, larger capacity
    BUSINESS // pricier, smaller capacity
}

// Lifecycle status of a single seat.
enum SeatStatus {
    AVAILABLE, // free to be booked
    BOOKED     // currently assigned to a passenger
}

// A single physical seat on a flight.
class Seat {
    private final String seatId;      // unique id, e.g. E1
    private final SeatClass seatClass; // pricing/class tier
    private SeatStatus status;        // current lifecycle state

    public Seat(String seatId, SeatClass seatClass) {
        this.seatId = seatId;         // store id
        this.seatClass = seatClass;   // store class
        this.status = SeatStatus.AVAILABLE; // new seats start free
    }

    public String getSeatId() { return seatId; }         // id getter
    public SeatClass getSeatClass() { return seatClass; } // class getter
    public SeatStatus getStatus() { return status; }      // status getter
    public void setStatus(SeatStatus status) { this.status = status; } // status setter
    public boolean isAvailable() { return status == SeatStatus.AVAILABLE; } // convenience check
}

// Creates seats with class-prefixed ids for a flight.
class SeatFactory {
    private final java.util.Map<String, Integer> counters = new java.util.HashMap<>(); // prefix -> count so far

    public java.util.List<Seat> createSeats(SeatClass seatClass, int count) {
        String prefix = seatClass == SeatClass.ECONOMY ? "E" : "B"; // pick prefix by class
        java.util.List<Seat> created = new java.util.ArrayList<>(); // result list
        for (int i = 0; i < count; i++) {                            // create 'count' seats
            int n = counters.getOrDefault(prefix, 0) + 1;             // next number for this prefix
            counters.put(prefix, n);                                   // remember it
            created.add(new Seat(prefix + n, seatClass));              // e.g. E1
        }
        return created; // hand back the new seats
    }
}
```

**python**

```python
from enum import Enum

# Seat class drives the base fare.
class SeatClass(Enum):
    ECONOMY = "ECONOMY"   # cheaper, larger capacity
    BUSINESS = "BUSINESS" # pricier, smaller capacity

# Lifecycle status of a single seat.
class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"  # free to be booked
    BOOKED = "BOOKED"        # currently assigned to a passenger

# A single physical seat on a flight.
class Seat:
    def __init__(self, seat_id, seat_class):
        self.seat_id = seat_id       # unique id, e.g. E1
        self.seat_class = seat_class # pricing/class tier
        self.status = SeatStatus.AVAILABLE  # new seats start free

    def is_available(self):
        return self.status == SeatStatus.AVAILABLE  # convenience check

# Creates seats with class-prefixed ids for a flight.
class SeatFactory:
    def __init__(self):
        self.counters = {}  # prefix -> count so far

    def create_seats(self, seat_class, count):
        prefix = "E" if seat_class == SeatClass.ECONOMY else "B"  # pick prefix by class
        created = []                                                # result list
        for _ in range(count):                                      # create 'count' seats
            n = self.counters.get(prefix, 0) + 1                      # next number for this prefix
            self.counters[prefix] = n                                  # remember it
            created.append(Seat(f"{prefix}{n}", seat_class))           # e.g. E1
        return created  # hand back the new seats


def main():
    factory = SeatFactory()
    seats = []
    seats.extend(factory.create_seats(SeatClass.ECONOMY, 2))
    seats.extend(factory.create_seats(SeatClass.BUSINESS, 1))
    seats.extend(factory.create_seats(SeatClass.ECONOMY, 1))
    seats[0].status = SeatStatus.BOOKED
    for s in seats:
        available = "yes" if s.is_available() else "no"
        print(f"{s.seat_id} {s.seat_class.value} {s.status.value}, available: {available}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <iostream>
using namespace std;

// Seat class drives the base fare.
enum class SeatClass { ECONOMY, BUSINESS };

// Lifecycle status of a single seat.
enum class SeatStatus { AVAILABLE, BOOKED };

// A single physical seat on a flight.
class Seat {
public:
    string seatId;       // unique id, e.g. E1
    SeatClass seatClass; // pricing/class tier
    SeatStatus status;   // current lifecycle state

    Seat() {}
    Seat(string id, SeatClass cls) : seatId(id), seatClass(cls), status(SeatStatus::AVAILABLE) {}
    // constructor stores fields and starts the seat as AVAILABLE

    bool isAvailable() const { return status == SeatStatus::AVAILABLE; } // convenience check
};

// Creates seats with class-prefixed ids for a flight.
class SeatFactory {
    map<string, int> counters; // prefix -> count so far

public:
    vector<Seat> createSeats(SeatClass seatClass, int count) {
        string prefix = (seatClass == SeatClass::ECONOMY) ? "E" : "B"; // pick prefix by class
        vector<Seat> created;                                           // result list
        for (int i = 0; i < count; i++) {                                // create 'count' seats
            int n = counters[prefix] + 1;                                 // next number for this prefix
            counters[prefix] = n;                                          // remember it
            created.push_back(Seat(prefix + to_string(n), seatClass));     // e.g. E1
        }
        return created; // hand back the new seats
    }
};

string seatClassName(SeatClass seatClass) {
    return seatClass == SeatClass::ECONOMY ? "ECONOMY" : "BUSINESS";
}

string seatStatusName(SeatStatus status) {
    return status == SeatStatus::AVAILABLE ? "AVAILABLE" : "BOOKED";
}

int main() {
    SeatFactory factory;
    vector<Seat> seats;
    vector<Seat> economy = factory.createSeats(SeatClass::ECONOMY, 2);
    seats.insert(seats.end(), economy.begin(), economy.end());
    vector<Seat> business = factory.createSeats(SeatClass::BUSINESS, 1);
    seats.insert(seats.end(), business.begin(), business.end());
    vector<Seat> more = factory.createSeats(SeatClass::ECONOMY, 1);
    seats.insert(seats.end(), more.begin(), more.end());
    seats[0].status = SeatStatus::BOOKED;
    for (const Seat& s : seats) {
        cout << s.seatId << " " << seatClassName(s.seatClass) << " " << seatStatusName(s.status) << ", available: " << (s.isAvailable() ? "yes" : "no") << endl;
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
        SeatFactory factory = new SeatFactory();
        List<Seat> seats = new List<Seat>();
        seats.AddRange(factory.CreateSeats(SeatClass.ECONOMY, 2));
        seats.AddRange(factory.CreateSeats(SeatClass.BUSINESS, 1));
        seats.AddRange(factory.CreateSeats(SeatClass.ECONOMY, 1));
        seats[0].Status = SeatStatus.BOOKED;
        foreach (Seat s in seats)
        {
            Console.WriteLine(s.SeatId + " " + s.SeatClass + " " + s.Status + ", available: " + (s.IsAvailable() ? "yes" : "no"));
        }
    }
}

enum SeatClass
{
    ECONOMY,
    BUSINESS
}

enum SeatStatus
{
    AVAILABLE,
    BOOKED
}

class Seat
{
    public string SeatId { get; private set; }
    public SeatClass SeatClass { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string seatId, SeatClass seatClass)
    {
        SeatId = seatId;
        SeatClass = seatClass;
        Status = SeatStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == SeatStatus.AVAILABLE;
    }
}

class SeatFactory
{
    private readonly Dictionary<string, int> counters = new Dictionary<string, int>();

    public List<Seat> CreateSeats(SeatClass seatClass, int count)
    {
        string prefix = seatClass == SeatClass.ECONOMY ? "E" : "B";
        List<Seat> created = new List<Seat>();
        for (int i = 0; i < count; i++)
        {
            int n;
            counters.TryGetValue(prefix, out n);
            n = n + 1;
            counters[prefix] = n;
            created.Add(new Seat(prefix + n, seatClass));
        }
        return created;
    }
}

```

**go**

```go
package main

import "fmt"

type SeatClass int

const (
	Economy SeatClass = iota
	Business
)

func (c SeatClass) String() string {
	if c == Economy {
		return "ECONOMY"
	}
	return "BUSINESS"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Booked
)

func (s SeatStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "BOOKED"
}

type Seat struct {
	seatID    string
	seatClass SeatClass
	status    SeatStatus
}

func NewSeat(seatID string, seatClass SeatClass) *Seat {
	return &Seat{seatID: seatID, seatClass: seatClass, status: Available}
}

func (s *Seat) SeatID() string              { return s.seatID }
func (s *Seat) SeatClass() SeatClass        { return s.seatClass }
func (s *Seat) Status() SeatStatus          { return s.status }
func (s *Seat) SetStatus(status SeatStatus) { s.status = status }
func (s *Seat) IsAvailable() bool           { return s.status == Available }

type SeatFactory struct {
	counters map[string]int
}

func NewSeatFactory() *SeatFactory {
	return &SeatFactory{counters: make(map[string]int)}
}

func (f *SeatFactory) CreateSeats(seatClass SeatClass, count int) []*Seat {
	prefix := "B"
	if seatClass == Economy {
		prefix = "E"
	}
	created := []*Seat{}
	for i := 0; i < count; i++ {
		n := f.counters[prefix] + 1
		f.counters[prefix] = n
		created = append(created, NewSeat(fmt.Sprintf("%s%d", prefix, n), seatClass))
	}
	return created
}

func main() {
	factory := NewSeatFactory()
	seats := []*Seat{}
	seats = append(seats, factory.CreateSeats(Economy, 2)...)
	seats = append(seats, factory.CreateSeats(Business, 1)...)
	seats = append(seats, factory.CreateSeats(Economy, 1)...)
	seats[0].SetStatus(Booked)
	for _, s := range seats {
		available := "no"
		if s.IsAvailable() {
			available = "yes"
		}
		fmt.Printf("%s %s %s, available: %s\n", s.SeatID(), s.SeatClass(), s.Status(), available)
	}
}

```

FlightPricingStrategy, DemandBasedPricingStrategy, Passenger and Booking:

**java**

```java
public class Main {
    public static void main(String[] args) {
        FlightPricingStrategy pricing = new DemandBasedPricingStrategy();
        System.out.println("Economy fare with 0 of 10 sold: " + pricing.calculateFare(SeatClass.ECONOMY, 0, 10));
        System.out.println("Economy fare with 5 of 10 sold: " + pricing.calculateFare(SeatClass.ECONOMY, 5, 10));
        System.out.println("Economy fare with 8 of 10 sold: " + pricing.calculateFare(SeatClass.ECONOMY, 8, 10));
        System.out.println("Business fare with 1 of 4 sold: " + pricing.calculateFare(SeatClass.BUSINESS, 1, 4));

        Passenger alice = new Passenger("P1", "Alice");
        Booking booking = new Booking("BK-1", alice.getPassengerId(), SeatClass.ECONOMY);
        System.out.println("Booking " + booking.getBookingId() + " for " + alice.getName() + " starts as " + booking.getStatus());
        booking.setSeatId("E1");
        booking.setFare(pricing.calculateFare(booking.getSeatClass(), 0, 10));
        booking.setStatus("CONFIRMED");
        System.out.println("Booking " + booking.getBookingId() + " is " + booking.getStatus() + " for " + booking.getPassengerId() + ", seat " + booking.getSeatId() + ", fare " + booking.getFare());
    }
}

enum SeatClass { ECONOMY, BUSINESS }

// Strategy interface: how a fare is computed from current demand.
interface FlightPricingStrategy {
    double calculateFare(SeatClass seatClass, int soldCount, int capacity);
}

// Demand-based pricing: higher fare as a class fills up.
class DemandBasedPricingStrategy implements FlightPricingStrategy {
    private double baseFare(SeatClass seatClass) {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0; // base fare per class
    }

    @Override
    public double calculateFare(SeatClass seatClass, int soldCount, int capacity) {
        double base = baseFare(seatClass);           // starting fare
        double soldRatio = (double) soldCount / capacity; // how full the class is before this booking
        double multiplier;                             // demand multiplier
        if (soldRatio < 0.5) {                          // low demand tier
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {                    // medium demand tier
            multiplier = 1.2;
        } else {                                          // high demand tier
            multiplier = 1.5;
        }
        return base * multiplier; // final fare
    }
}

// A person booking travel.
class Passenger {
    private final String passengerId; // unique id
    private final String name;        // display name

    public Passenger(String passengerId, String name) {
        this.passengerId = passengerId; // store id
        this.name = name;                // store name
    }

    public String getPassengerId() { return passengerId; } // id getter
    public String getName() { return name; }               // name getter
}

// A single booking, confirmed or waitlisted.
class Booking {
    private final String bookingId;     // unique id
    private final String passengerId;   // who booked it
    private String seatId;              // assigned seat, null while waitlisted
    private final SeatClass seatClass;  // requested class
    private double fare;                // charged fare, 0 while waitlisted
    private String status;              // CONFIRMED, WAITLISTED, CANCELLED

    public Booking(String bookingId, String passengerId, SeatClass seatClass) {
        this.bookingId = bookingId;     // store id
        this.passengerId = passengerId; // store passenger
        this.seatClass = seatClass;     // store requested class
        this.seatId = null;              // no seat yet
        this.fare = 0.0;                 // no fare yet
        this.status = "PENDING";         // set properly right after construction
    }

    public String getBookingId() { return bookingId; }       // id getter
    public String getPassengerId() { return passengerId; }   // passenger getter
    public String getSeatId() { return seatId; }              // seat getter
    public void setSeatId(String seatId) { this.seatId = seatId; } // seat setter
    public SeatClass getSeatClass() { return seatClass; }     // class getter
    public double getFare() { return fare; }                  // fare getter
    public void setFare(double fare) { this.fare = fare; }     // fare setter
    public String getStatus() { return status; }               // status getter
    public void setStatus(String status) { this.status = status; } // status setter
}
```

**python**

```python
from enum import Enum


class SeatClass(Enum):
    ECONOMY = "ECONOMY"
    BUSINESS = "BUSINESS"


# Strategy interface: how a fare is computed from current demand.
class FlightPricingStrategy:
    def calculate_fare(self, seat_class, sold_count, capacity):
        raise NotImplementedError  # concrete strategies must implement this

# Demand-based pricing: higher fare as a class fills up.
class DemandBasedPricingStrategy(FlightPricingStrategy):
    def _base_fare(self, seat_class):
        return 100.0 if seat_class == SeatClass.ECONOMY else 300.0  # base fare per class

    def calculate_fare(self, seat_class, sold_count, capacity):
        base = self._base_fare(seat_class)          # starting fare
        sold_ratio = sold_count / capacity            # how full the class is before this booking
        if sold_ratio < 0.5:                            # low demand tier
            multiplier = 1.0
        elif sold_ratio < 0.8:                           # medium demand tier
            multiplier = 1.2
        else:                                             # high demand tier
            multiplier = 1.5
        return base * multiplier  # final fare

# A person booking travel.
class Passenger:
    def __init__(self, passenger_id, name):
        self.passenger_id = passenger_id  # unique id
        self.name = name                   # display name

# A single booking, confirmed or waitlisted.
class Booking:
    def __init__(self, booking_id, passenger_id, seat_class):
        self.booking_id = booking_id      # unique id
        self.passenger_id = passenger_id  # who booked it
        self.seat_id = None                 # assigned seat, None while waitlisted
        self.seat_class = seat_class       # requested class
        self.fare = 0.0                     # charged fare, 0 while waitlisted
        self.status = "PENDING"             # set properly right after construction


def main():
    pricing = DemandBasedPricingStrategy()
    print(f"Economy fare with 0 of 10 sold: {pricing.calculate_fare(SeatClass.ECONOMY, 0, 10)}")
    print(f"Economy fare with 5 of 10 sold: {pricing.calculate_fare(SeatClass.ECONOMY, 5, 10)}")
    print(f"Economy fare with 8 of 10 sold: {pricing.calculate_fare(SeatClass.ECONOMY, 8, 10)}")
    print(f"Business fare with 1 of 4 sold: {pricing.calculate_fare(SeatClass.BUSINESS, 1, 4)}")

    alice = Passenger("P1", "Alice")
    booking = Booking("BK-1", alice.passenger_id, SeatClass.ECONOMY)
    print(f"Booking {booking.booking_id} for {alice.name} starts as {booking.status}")
    booking.seat_id = "E1"
    booking.fare = pricing.calculate_fare(booking.seat_class, 0, 10)
    booking.status = "CONFIRMED"
    print(f"Booking {booking.booking_id} is {booking.status} for {booking.passenger_id}, seat {booking.seat_id}, fare {booking.fare}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

enum class SeatClass { ECONOMY, BUSINESS };

// Strategy interface: how a fare is computed from current demand.
class FlightPricingStrategy {
public:
    virtual double calculateFare(SeatClass seatClass, int soldCount, int capacity) = 0;
    virtual ~FlightPricingStrategy() {}
};

// Demand-based pricing: higher fare as a class fills up.
class DemandBasedPricingStrategy : public FlightPricingStrategy {
    double baseFare(SeatClass seatClass) {
        return (seatClass == SeatClass::ECONOMY) ? 100.0 : 300.0; // base fare per class
    }

public:
    double calculateFare(SeatClass seatClass, int soldCount, int capacity) override {
        double base = baseFare(seatClass);              // starting fare
        double soldRatio = (double)soldCount / capacity;  // how full the class is before this booking
        double multiplier;                                 // demand multiplier
        if (soldRatio < 0.5) {                              // low demand tier
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {                        // medium demand tier
            multiplier = 1.2;
        } else {                                              // high demand tier
            multiplier = 1.5;
        }
        return base * multiplier; // final fare
    }
};

// A person booking travel.
class Passenger {
public:
    string passengerId; // unique id
    string name;         // display name

    Passenger() {}
    Passenger(string id, string n) : passengerId(id), name(n) {}
    // constructor stores id and name
};

// A single booking, confirmed or waitlisted.
class Booking {
public:
    string bookingId;     // unique id
    string passengerId;   // who booked it
    string seatId;         // assigned seat, empty while waitlisted
    SeatClass seatClass;   // requested class
    double fare;           // charged fare, 0 while waitlisted
    string status;         // CONFIRMED, WAITLISTED, CANCELLED

    Booking() : fare(0.0) {}
    Booking(string id, string passId, SeatClass cls)
        : bookingId(id), passengerId(passId), seatId(""), seatClass(cls), fare(0.0), status("PENDING") {}
    // constructor stores all fields and starts with no seat and no fare
};

string formatFare(double fare) {
    ostringstream out;
    out << fare;
    string text = out.str();
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

int main() {
    DemandBasedPricingStrategy demand;
    FlightPricingStrategy& pricing = demand;
    cout << "Economy fare with 0 of 10 sold: " << formatFare(pricing.calculateFare(SeatClass::ECONOMY, 0, 10)) << endl;
    cout << "Economy fare with 5 of 10 sold: " << formatFare(pricing.calculateFare(SeatClass::ECONOMY, 5, 10)) << endl;
    cout << "Economy fare with 8 of 10 sold: " << formatFare(pricing.calculateFare(SeatClass::ECONOMY, 8, 10)) << endl;
    cout << "Business fare with 1 of 4 sold: " << formatFare(pricing.calculateFare(SeatClass::BUSINESS, 1, 4)) << endl;

    Passenger alice("P1", "Alice");
    Booking booking("BK-1", alice.passengerId, SeatClass::ECONOMY);
    cout << "Booking " << booking.bookingId << " for " << alice.name << " starts as " << booking.status << endl;
    booking.seatId = "E1";
    booking.fare = pricing.calculateFare(booking.seatClass, 0, 10);
    booking.status = "CONFIRMED";
    cout << "Booking " << booking.bookingId << " is " << booking.status << " for " << booking.passengerId << ", seat " << booking.seatId << ", fare " << formatFare(booking.fare) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static string FormatFare(double fare)
    {
        string text = fare.ToString(CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0)
        {
            text += ".0";
        }
        return text;
    }

    static void Main(string[] args)
    {
        FlightPricingStrategy pricing = new DemandBasedPricingStrategy();
        Console.WriteLine("Economy fare with 0 of 10 sold: " + FormatFare(pricing.CalculateFare(SeatClass.ECONOMY, 0, 10)));
        Console.WriteLine("Economy fare with 5 of 10 sold: " + FormatFare(pricing.CalculateFare(SeatClass.ECONOMY, 5, 10)));
        Console.WriteLine("Economy fare with 8 of 10 sold: " + FormatFare(pricing.CalculateFare(SeatClass.ECONOMY, 8, 10)));
        Console.WriteLine("Business fare with 1 of 4 sold: " + FormatFare(pricing.CalculateFare(SeatClass.BUSINESS, 1, 4)));

        Passenger alice = new Passenger("P1", "Alice");
        Booking booking = new Booking("BK-1", alice.PassengerId, SeatClass.ECONOMY);
        Console.WriteLine("Booking " + booking.BookingId + " for " + alice.Name + " starts as " + booking.Status);
        booking.SeatId = "E1";
        booking.Fare = pricing.CalculateFare(booking.SeatClass, 0, 10);
        booking.Status = "CONFIRMED";
        Console.WriteLine("Booking " + booking.BookingId + " is " + booking.Status + " for " + booking.PassengerId + ", seat " + booking.SeatId + ", fare " + FormatFare(booking.Fare));
    }
}

enum SeatClass
{
    ECONOMY,
    BUSINESS
}

interface FlightPricingStrategy
{
    double CalculateFare(SeatClass seatClass, int soldCount, int capacity);
}

class DemandBasedPricingStrategy : FlightPricingStrategy
{
    private double BaseFare(SeatClass seatClass)
    {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0;
    }

    public double CalculateFare(SeatClass seatClass, int soldCount, int capacity)
    {
        double baseFare = BaseFare(seatClass);
        double soldRatio = (double)soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5)
        {
            multiplier = 1.0;
        }
        else if (soldRatio < 0.8)
        {
            multiplier = 1.2;
        }
        else
        {
            multiplier = 1.5;
        }
        return baseFare * multiplier;
    }
}

class Passenger
{
    public string PassengerId { get; private set; }
    public string Name { get; private set; }

    public Passenger(string passengerId, string name)
    {
        PassengerId = passengerId;
        Name = name;
    }
}

class Booking
{
    public string BookingId { get; private set; }
    public string PassengerId { get; private set; }
    public string SeatId { get; set; }
    public SeatClass SeatClass { get; private set; }
    public double Fare { get; set; }
    public string Status { get; set; }

    public Booking(string bookingId, string passengerId, SeatClass seatClass)
    {
        BookingId = bookingId;
        PassengerId = passengerId;
        SeatClass = seatClass;
        SeatId = null;
        Fare = 0.0;
        Status = "PENDING";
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

type SeatClass int

const (
	Economy SeatClass = iota
	Business
)

func (c SeatClass) String() string {
	if c == Economy {
		return "ECONOMY"
	}
	return "BUSINESS"
}

type FlightPricingStrategy interface {
	CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64
}

type DemandBasedPricingStrategy struct{}

func (p DemandBasedPricingStrategy) baseFare(seatClass SeatClass) float64 {
	if seatClass == Economy {
		return 100.0
	}
	return 300.0
}

func (p DemandBasedPricingStrategy) CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64 {
	base := p.baseFare(seatClass)
	soldRatio := float64(soldCount) / float64(capacity)
	var multiplier float64
	if soldRatio < 0.5 {
		multiplier = 1.0
	} else if soldRatio < 0.8 {
		multiplier = 1.2
	} else {
		multiplier = 1.5
	}
	return base * multiplier
}

type Passenger struct {
	passengerID string
	name        string
}

func NewPassenger(passengerID string, name string) *Passenger {
	return &Passenger{passengerID: passengerID, name: name}
}

func (p *Passenger) PassengerID() string { return p.passengerID }
func (p *Passenger) Name() string        { return p.name }

type Booking struct {
	bookingID   string
	passengerID string
	seatID      string
	seatClass   SeatClass
	fare        float64
	status      string
}

func NewBooking(bookingID string, passengerID string, seatClass SeatClass) *Booking {
	return &Booking{bookingID: bookingID, passengerID: passengerID, seatClass: seatClass, fare: 0.0, status: "PENDING"}
}

func (b *Booking) BookingID() string       { return b.bookingID }
func (b *Booking) PassengerID() string     { return b.passengerID }
func (b *Booking) SeatID() string          { return b.seatID }
func (b *Booking) SetSeatID(seatID string) { b.seatID = seatID }
func (b *Booking) SeatClass() SeatClass    { return b.seatClass }
func (b *Booking) Fare() float64           { return b.fare }
func (b *Booking) SetFare(fare float64)    { b.fare = fare }
func (b *Booking) Status() string          { return b.status }
func (b *Booking) SetStatus(status string) { b.status = status }

func formatFare(fare float64) string {
	text := strconv.FormatFloat(fare, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

func main() {
	var pricing FlightPricingStrategy = DemandBasedPricingStrategy{}
	fmt.Println("Economy fare with 0 of 10 sold: " + formatFare(pricing.CalculateFare(Economy, 0, 10)))
	fmt.Println("Economy fare with 5 of 10 sold: " + formatFare(pricing.CalculateFare(Economy, 5, 10)))
	fmt.Println("Economy fare with 8 of 10 sold: " + formatFare(pricing.CalculateFare(Economy, 8, 10)))
	fmt.Println("Business fare with 1 of 4 sold: " + formatFare(pricing.CalculateFare(Business, 1, 4)))

	alice := NewPassenger("P1", "Alice")
	booking := NewBooking("BK-1", alice.PassengerID(), Economy)
	fmt.Println("Booking " + booking.BookingID() + " for " + alice.Name() + " starts as " + booking.Status())
	booking.SetSeatID("E1")
	booking.SetFare(pricing.CalculateFare(booking.SeatClass(), 0, 10))
	booking.SetStatus("CONFIRMED")
	fmt.Println("Booking " + booking.BookingID() + " is " + booking.Status() + " for " + booking.PassengerID() + ", seat " + booking.SeatID() + ", fare " + formatFare(booking.Fare()))
}

```

BookingObserver, ConsoleBookingObserver and AirlineBookingService:

**java**

```java
public class Main {
    public static void main(String[] args) {
        AirlineBookingService service = new AirlineBookingService(new DemandBasedPricingStrategy(), 1);
        service.addObserver(new ConsoleBookingObserver());
        java.util.List<Seat> seats = new java.util.ArrayList<>();
        seats.add(new Seat("B1", SeatClass.BUSINESS));
        service.addSeats(seats);

        Booking alice = service.bookSeat("Alice", SeatClass.BUSINESS);
        service.bookSeat("Bob", SeatClass.BUSINESS);
        try {
            service.bookSeat("Carol", SeatClass.BUSINESS);
        } catch (SeatClassFullException e) {
            System.out.println("Error: " + e.getMessage());
        }

        service.cancelBooking(alice.getBookingId());
        Booking dave = service.bookSeat("Dave", SeatClass.BUSINESS);
        service.cancelBooking(dave.getBookingId());
        try {
            service.cancelBooking(alice.getBookingId());
        } catch (BookingNotFoundException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

// Observer interface: reacts to booking lifecycle events.
interface BookingObserver {
    void onBookingConfirmed(Booking booking);   // seat assigned
    void onBookingWaitlisted(Booking booking);  // no seat, joined waitlist
    void onBookingCancelled(Booking booking);   // booking cancelled
    void onWaitlistPromoted(Booking booking);   // waitlisted booking got a seat
}

// Simple observer that prints events to the console.
class ConsoleBookingObserver implements BookingObserver {
    @Override
    public void onBookingConfirmed(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " confirmed for " + booking.getPassengerId() + ", seat " + booking.getSeatId() + ", fare " + booking.getFare());
    }

    @Override
    public void onBookingWaitlisted(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " waitlisted for " + booking.getPassengerId());
    }

    @Override
    public void onBookingCancelled(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " cancelled for " + booking.getPassengerId());
    }

    @Override
    public void onWaitlistPromoted(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " promoted for " + booking.getPassengerId() + ", seat " + booking.getSeatId() + ", fare " + booking.getFare());
    }
}

// Custom exceptions for the realistic failure modes.
class SeatClassFullException extends RuntimeException {
    public SeatClassFullException(String msg) { super(msg); }
}
class InvalidBookingException extends RuntimeException {
    public InvalidBookingException(String msg) { super(msg); }
}
class BookingNotFoundException extends RuntimeException {
    public BookingNotFoundException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class AirlineBookingService {
    private final java.util.Map<String, Seat> seats = new java.util.HashMap<>();          // seatId -> Seat
    private final java.util.Map<String, Booking> bookings = new java.util.HashMap<>();    // bookingId -> Booking
    private final java.util.Map<SeatClass, java.util.List<Booking>> waitlists = new java.util.HashMap<>(); // per-class FIFO queue
    private final java.util.Map<SeatClass, Integer> capacity = new java.util.HashMap<>();  // total seats per class
    private final int waitlistLimit;                     // max waitlisted per class
    private final FlightPricingStrategy pricingStrategy;  // pluggable pricing
    private final java.util.List<BookingObserver> observers = new java.util.ArrayList<>(); // listeners
    private int bookingCounter = 0; // simple id generator

    public AirlineBookingService(FlightPricingStrategy pricingStrategy, int waitlistLimit) {
        this.pricingStrategy = pricingStrategy; // store chosen strategy
        this.waitlistLimit = waitlistLimit;      // store waitlist bound
        waitlists.put(SeatClass.ECONOMY, new java.util.ArrayList<>()); // init economy queue
        waitlists.put(SeatClass.BUSINESS, new java.util.ArrayList<>()); // init business queue
    }

    public void addSeats(java.util.List<Seat> newSeats) {
        for (Seat s : newSeats) {                          // register each seat
            seats.put(s.getSeatId(), s);                     // store by id
            capacity.merge(s.getSeatClass(), 1, Integer::sum); // bump class capacity
        }
    }

    public void addObserver(BookingObserver observer) { observers.add(observer); } // register a listener

    private int soldCount(SeatClass seatClass) {
        int count = 0;                                      // running total
        for (Seat s : seats.values()) {                       // scan all seats
            if (s.getSeatClass() == seatClass && s.getStatus() == SeatStatus.BOOKED) count++; // count booked ones
        }
        return count; // total sold in this class
    }

    // Books a seat if one is free, else waitlists, else throws.
    public synchronized Booking bookSeat(String passengerId, SeatClass seatClass) {
        Seat freeSeat = null;                                // will hold a free seat if found
        for (Seat s : seats.values()) {                       // scan all seats
            if (s.getSeatClass() == seatClass && s.isAvailable()) { // match class and free
                freeSeat = s;                                   // remember it
                break;                                            // stop at first match
            }
        }
        bookingCounter++;                                     // bump id counter
        String bookingId = "BK-" + bookingCounter;              // build id
        Booking booking = new Booking(bookingId, passengerId, seatClass); // build booking
        if (freeSeat != null) {                                // a seat is free
            int sold = soldCount(seatClass);                     // demand before this booking
            double fare = pricingStrategy.calculateFare(seatClass, sold, capacity.get(seatClass)); // compute fare
            freeSeat.setStatus(SeatStatus.BOOKED);                // claim the seat
            booking.setSeatId(freeSeat.getSeatId());               // link seat
            booking.setFare(fare);                                  // set fare
            booking.setStatus("CONFIRMED");                         // confirmed
            bookings.put(bookingId, booking);                       // store it
            for (BookingObserver obs : observers) obs.onBookingConfirmed(booking); // notify
            return booking; // hand back to caller
        }
        java.util.List<Booking> queue = waitlists.get(seatClass); // this class's waitlist
        if (queue.size() >= waitlistLimit) {                       // waitlist also full
            for (BookingObserver obs : observers) obs.onBookingCancelled(booking); // treat as immediately failed
            throw new SeatClassFullException("No " + seatClass + " seat or waitlist slot available");
        }
        booking.setStatus("WAITLISTED");                           // waitlisted
        bookings.put(bookingId, booking);                           // store it
        queue.add(booking);                                          // enqueue FIFO
        for (BookingObserver obs : observers) obs.onBookingWaitlisted(booking); // notify
        return booking; // hand back to caller
    }

    // Cancels a booking; if it held a seat, promotes the next waitlisted passenger into it.
    public synchronized void cancelBooking(String bookingId) {
        Booking booking = bookings.get(bookingId);                 // look up booking
        if (booking == null || booking.getStatus().equals("CANCELLED")) {
            throw new BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
        }
        if ("WAITLISTED".equals(booking.getStatus())) {              // simple case: just dequeue
            waitlists.get(booking.getSeatClass()).remove(booking);    // remove from queue
            booking.setStatus("CANCELLED");                           // mark cancelled
            for (BookingObserver obs : observers) obs.onBookingCancelled(booking); // notify
            return;
        }
        Seat seat = seats.get(booking.getSeatId());                  // the seat this booking held
        seat.setStatus(SeatStatus.AVAILABLE);                         // free it
        booking.setStatus("CANCELLED");                                // mark cancelled
        for (BookingObserver obs : observers) obs.onBookingCancelled(booking); // notify
        java.util.List<Booking> queue = waitlists.get(booking.getSeatClass()); // this class's waitlist
        if (!queue.isEmpty()) {                                        // someone is waiting
            Booking promoted = queue.remove(0);                          // longest-waiting entry
            int sold = soldCount(booking.getSeatClass());                 // demand right now
            double fare = pricingStrategy.calculateFare(booking.getSeatClass(), sold, capacity.get(booking.getSeatClass())); // fresh fare
            seat.setStatus(SeatStatus.BOOKED);                            // claim the freed seat
            promoted.setSeatId(seat.getSeatId());                          // link seat
            promoted.setFare(fare);                                         // set fare
            promoted.setStatus("CONFIRMED");                                // confirmed
            for (BookingObserver obs : observers) obs.onWaitlistPromoted(promoted); // notify
        }
    }
}

enum SeatClass { ECONOMY, BUSINESS }
enum SeatStatus { AVAILABLE, BOOKED }

class Seat {
    private final String seatId;
    private final SeatClass seatClass;
    private SeatStatus status;

    public Seat(String seatId, SeatClass seatClass) {
        this.seatId = seatId;
        this.seatClass = seatClass;
        this.status = SeatStatus.AVAILABLE;
    }

    public String getSeatId() { return seatId; }
    public SeatClass getSeatClass() { return seatClass; }
    public SeatStatus getStatus() { return status; }
    public void setStatus(SeatStatus status) { this.status = status; }
    public boolean isAvailable() { return status == SeatStatus.AVAILABLE; }
}

interface FlightPricingStrategy {
    double calculateFare(SeatClass seatClass, int soldCount, int capacity);
}

class DemandBasedPricingStrategy implements FlightPricingStrategy {
    private double baseFare(SeatClass seatClass) {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0;
    }

    @Override
    public double calculateFare(SeatClass seatClass, int soldCount, int capacity) {
        double base = baseFare(seatClass);
        double soldRatio = (double) soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5) {
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {
            multiplier = 1.2;
        } else {
            multiplier = 1.5;
        }
        return base * multiplier;
    }
}

class Booking {
    private final String bookingId;
    private final String passengerId;
    private String seatId;
    private final SeatClass seatClass;
    private double fare;
    private String status;

    public Booking(String bookingId, String passengerId, SeatClass seatClass) {
        this.bookingId = bookingId;
        this.passengerId = passengerId;
        this.seatClass = seatClass;
        this.seatId = null;
        this.fare = 0.0;
        this.status = "PENDING";
    }

    public String getBookingId() { return bookingId; }
    public String getPassengerId() { return passengerId; }
    public String getSeatId() { return seatId; }
    public void setSeatId(String seatId) { this.seatId = seatId; }
    public SeatClass getSeatClass() { return seatClass; }
    public double getFare() { return fare; }
    public void setFare(double fare) { this.fare = fare; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

```

**python**

```python
from enum import Enum


class SeatClass(Enum):
    ECONOMY = "ECONOMY"
    BUSINESS = "BUSINESS"


class SeatStatus(Enum):
    AVAILABLE = "AVAILABLE"
    BOOKED = "BOOKED"


class Seat:
    def __init__(self, seat_id, seat_class):
        self.seat_id = seat_id
        self.seat_class = seat_class
        self.status = SeatStatus.AVAILABLE

    def is_available(self):
        return self.status == SeatStatus.AVAILABLE


class FlightPricingStrategy:
    def calculate_fare(self, seat_class, sold_count, capacity):
        raise NotImplementedError


class DemandBasedPricingStrategy(FlightPricingStrategy):
    def _base_fare(self, seat_class):
        return 100.0 if seat_class == SeatClass.ECONOMY else 300.0

    def calculate_fare(self, seat_class, sold_count, capacity):
        base = self._base_fare(seat_class)
        sold_ratio = sold_count / capacity
        if sold_ratio < 0.5:
            multiplier = 1.0
        elif sold_ratio < 0.8:
            multiplier = 1.2
        else:
            multiplier = 1.5
        return base * multiplier


class Booking:
    def __init__(self, booking_id, passenger_id, seat_class):
        self.booking_id = booking_id
        self.passenger_id = passenger_id
        self.seat_id = None
        self.seat_class = seat_class
        self.fare = 0.0
        self.status = "PENDING"


# Observer interface: reacts to booking lifecycle events.
class BookingObserver:
    def on_booking_confirmed(self, booking): raise NotImplementedError
    def on_booking_waitlisted(self, booking): raise NotImplementedError
    def on_booking_cancelled(self, booking): raise NotImplementedError
    def on_waitlist_promoted(self, booking): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleBookingObserver(BookingObserver):
    def on_booking_confirmed(self, booking):
        print(f"Booking {booking.booking_id} confirmed for {booking.passenger_id}, seat {booking.seat_id}, fare {booking.fare}")

    def on_booking_waitlisted(self, booking):
        print(f"Booking {booking.booking_id} waitlisted for {booking.passenger_id}")

    def on_booking_cancelled(self, booking):
        print(f"Booking {booking.booking_id} cancelled for {booking.passenger_id}")

    def on_waitlist_promoted(self, booking):
        print(f"Booking {booking.booking_id} promoted for {booking.passenger_id}, seat {booking.seat_id}, fare {booking.fare}")

# Custom exceptions for the realistic failure modes.
class SeatClassFullException(Exception): pass
class InvalidBookingException(Exception): pass
class BookingNotFoundException(Exception): pass

# The core orchestrator tying every piece together.
class AirlineBookingService:
    def __init__(self, pricing_strategy, waitlist_limit):
        self.seats = {}          # seatId -> Seat
        self.bookings = {}       # bookingId -> Booking
        self.waitlists = {SeatClass.ECONOMY: [], SeatClass.BUSINESS: []}  # per-class FIFO queue
        self.capacity = {}        # class -> total seats
        self.waitlist_limit = waitlist_limit  # max waitlisted per class
        self.pricing_strategy = pricing_strategy  # pluggable pricing
        self.observers = []        # listeners
        self.booking_counter = 0   # simple id generator

    def add_seats(self, new_seats):
        for s in new_seats:                                     # register each seat
            self.seats[s.seat_id] = s                              # store by id
            self.capacity[s.seat_class] = self.capacity.get(s.seat_class, 0) + 1  # bump class capacity

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _sold_count(self, seat_class):
        count = 0                                                 # running total
        for s in self.seats.values():                              # scan all seats
            if s.seat_class == seat_class and s.status == SeatStatus.BOOKED:
                count += 1                                           # count booked ones
        return count  # total sold in this class

    def book_seat(self, passenger_id, seat_class):
        free_seat = None                                           # will hold a free seat if found
        for s in self.seats.values():                                # scan all seats
            if s.seat_class == seat_class and s.is_available():        # match class and free
                free_seat = s                                           # remember it
                break                                                    # stop at first match
        self.booking_counter += 1                                    # bump id counter
        booking_id = f"BK-{self.booking_counter}"                     # build id
        booking = Booking(booking_id, passenger_id, seat_class)        # build booking
        if free_seat is not None:                                    # a seat is free
            sold = self._sold_count(seat_class)                         # demand before this booking
            fare = self.pricing_strategy.calculate_fare(seat_class, sold, self.capacity[seat_class])  # compute fare
            free_seat.status = SeatStatus.BOOKED                         # claim the seat
            booking.seat_id = free_seat.seat_id                            # link seat
            booking.fare = fare                                              # set fare
            booking.status = "CONFIRMED"                                     # confirmed
            self.bookings[booking_id] = booking                              # store it
            for obs in self.observers:
                obs.on_booking_confirmed(booking)  # notify
            return booking  # hand back to caller
        queue = self.waitlists[seat_class]  # this class's waitlist
        if len(queue) >= self.waitlist_limit:  # waitlist also full
            for obs in self.observers:
                obs.on_booking_cancelled(booking)  # treat as immediately failed
            raise SeatClassFullException(f"No {seat_class.value} seat or waitlist slot available")
        booking.status = "WAITLISTED"        # waitlisted
        self.bookings[booking_id] = booking   # store it
        queue.append(booking)                  # enqueue FIFO
        for obs in self.observers:
            obs.on_booking_waitlisted(booking)  # notify
        return booking  # hand back to caller

    def cancel_booking(self, booking_id):
        booking = self.bookings.get(booking_id)  # look up booking
        if booking is None or booking.status == "CANCELLED":
            raise BookingNotFoundException(f"Unknown or already-cancelled booking: {booking_id}")
        if booking.status == "WAITLISTED":  # simple case: just dequeue
            self.waitlists[booking.seat_class].remove(booking)  # remove from queue
            booking.status = "CANCELLED"                          # mark cancelled
            for obs in self.observers:
                obs.on_booking_cancelled(booking)  # notify
            return
        seat = self.seats[booking.seat_id]  # the seat this booking held
        seat.status = SeatStatus.AVAILABLE   # free it
        booking.status = "CANCELLED"          # mark cancelled
        for obs in self.observers:
            obs.on_booking_cancelled(booking)  # notify
        queue = self.waitlists[booking.seat_class]  # this class's waitlist
        if queue:                                     # someone is waiting
            promoted = queue.pop(0)                     # longest-waiting entry
            sold = self._sold_count(booking.seat_class)   # demand right now
            fare = self.pricing_strategy.calculate_fare(booking.seat_class, sold, self.capacity[booking.seat_class])  # fresh fare
            seat.status = SeatStatus.BOOKED                # claim the freed seat
            promoted.seat_id = seat.seat_id                  # link seat
            promoted.fare = fare                               # set fare
            promoted.status = "CONFIRMED"                       # confirmed
            for obs in self.observers:
                obs.on_waitlist_promoted(promoted)  # notify


def main():
    service = AirlineBookingService(DemandBasedPricingStrategy(), 1)
    service.add_observer(ConsoleBookingObserver())
    service.add_seats([Seat("B1", SeatClass.BUSINESS)])

    alice = service.book_seat("Alice", SeatClass.BUSINESS)
    service.book_seat("Bob", SeatClass.BUSINESS)
    try:
        service.book_seat("Carol", SeatClass.BUSINESS)
    except SeatClassFullException as e:
        print(f"Error: {e}")

    service.cancel_booking(alice.booking_id)
    dave = service.book_seat("Dave", SeatClass.BUSINESS)
    service.cancel_booking(dave.booking_id)
    try:
        service.cancel_booking(alice.booking_id)
    except BookingNotFoundException as e:
        print(f"Error: {e}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <iostream>
#include <sstream>
using namespace std;

enum class SeatClass { ECONOMY, BUSINESS };
enum class SeatStatus { AVAILABLE, BOOKED };

string seatClassName(SeatClass seatClass) {
    return seatClass == SeatClass::ECONOMY ? "ECONOMY" : "BUSINESS";
}

string formatFare(double fare) {
    ostringstream out;
    out << fare;
    string text = out.str();
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

class Seat {
public:
    string seatId;
    SeatClass seatClass;
    SeatStatus status;

    Seat() {}
    Seat(string id, SeatClass cls) : seatId(id), seatClass(cls), status(SeatStatus::AVAILABLE) {}

    bool isAvailable() const { return status == SeatStatus::AVAILABLE; }
};

class FlightPricingStrategy {
public:
    virtual double calculateFare(SeatClass seatClass, int soldCount, int capacity) = 0;
    virtual ~FlightPricingStrategy() {}
};

class DemandBasedPricingStrategy : public FlightPricingStrategy {
    double baseFare(SeatClass seatClass) {
        return (seatClass == SeatClass::ECONOMY) ? 100.0 : 300.0;
    }

public:
    double calculateFare(SeatClass seatClass, int soldCount, int capacity) override {
        double base = baseFare(seatClass);
        double soldRatio = (double)soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5) {
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {
            multiplier = 1.2;
        } else {
            multiplier = 1.5;
        }
        return base * multiplier;
    }
};

class Booking {
public:
    string bookingId;
    string passengerId;
    string seatId;
    SeatClass seatClass;
    double fare;
    string status;

    Booking() : fare(0.0) {}
    Booking(string id, string passId, SeatClass cls)
        : bookingId(id), passengerId(passId), seatId(""), seatClass(cls), fare(0.0), status("PENDING") {}
};

// Observer interface: reacts to booking lifecycle events.
class BookingObserver {
public:
    virtual void onBookingConfirmed(const Booking& booking) = 0;
    virtual void onBookingWaitlisted(const Booking& booking) = 0;
    virtual void onBookingCancelled(const Booking& booking) = 0;
    virtual void onWaitlistPromoted(const Booking& booking) = 0;
    virtual ~BookingObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleBookingObserver : public BookingObserver {
public:
    void onBookingConfirmed(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " confirmed for " << booking.passengerId << ", seat " << booking.seatId << ", fare " << formatFare(booking.fare) << endl;
    }
    void onBookingWaitlisted(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " waitlisted for " << booking.passengerId << endl;
    }
    void onBookingCancelled(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " cancelled for " << booking.passengerId << endl;
    }
    void onWaitlistPromoted(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " promoted for " << booking.passengerId << ", seat " << booking.seatId << ", fare " << formatFare(booking.fare) << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class SeatClassFullException : public runtime_error {
public: SeatClassFullException(const string& msg) : runtime_error(msg) {}
};
class InvalidBookingException : public runtime_error {
public: InvalidBookingException(const string& msg) : runtime_error(msg) {}
};
class BookingNotFoundException : public runtime_error {
public: BookingNotFoundException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class AirlineBookingService {
    map<string, Seat> seats;                       // seatId -> Seat
    map<string, Booking> bookings;                 // bookingId -> Booking
    map<SeatClass, vector<string>> waitlists;      // per-class FIFO queue of bookingIds
    map<SeatClass, int> capacity;                   // total seats per class
    int waitlistLimit;                               // max waitlisted per class
    shared_ptr<FlightPricingStrategy> pricingStrategy; // pluggable pricing
    vector<shared_ptr<BookingObserver>> observers;    // listeners
    int bookingCounter = 0;                            // simple id generator

    int soldCount(SeatClass seatClass) {
        int count = 0;                                  // running total
        for (auto& entry : seats) {                       // scan all seats
            if (entry.second.seatClass == seatClass && entry.second.status == SeatStatus::BOOKED) count++; // count booked ones
        }
        return count; // total sold in this class
    }

public:
    AirlineBookingService(shared_ptr<FlightPricingStrategy> strategy, int limit)
        : waitlistLimit(limit), pricingStrategy(strategy) {
        waitlists[SeatClass::ECONOMY] = {};  // init economy queue
        waitlists[SeatClass::BUSINESS] = {}; // init business queue
    }

    void addSeats(vector<Seat> newSeats) {
        for (auto& s : newSeats) {                        // register each seat
            seats.insert({s.seatId, s});                    // store by id
            capacity[s.seatClass] = capacity[s.seatClass]+1; // bump class capacity
        }
    }

    void addObserver(shared_ptr<BookingObserver> observer) { observers.push_back(observer); } // register a listener

    Booking bookSeat(string passengerId, SeatClass seatClass) {
        string freeSeatId = "";                            // will hold a free seat id if found
        for (auto& entry : seats) {                          // scan all seats
            if (entry.second.seatClass == seatClass && entry.second.isAvailable()) { // match class and free
                freeSeatId = entry.first;                       // remember it
                break;                                             // stop at first match
            }
        }
        bookingCounter++;                                    // bump id counter
        string bookingId = "BK-" + to_string(bookingCounter);  // build id
        Booking booking(bookingId, passengerId, seatClass);     // build booking
        if (!freeSeatId.empty()) {                              // a seat is free
            int sold = soldCount(seatClass);                       // demand before this booking
            double fare = pricingStrategy->calculateFare(seatClass, sold, capacity[seatClass]); // compute fare
            seats.at(freeSeatId).status = SeatStatus::BOOKED;       // claim the seat
            booking.seatId = freeSeatId;                              // link seat
            booking.fare = fare;                                        // set fare
            booking.status = "CONFIRMED";                                // confirmed
            bookings.insert({bookingId, booking});                        // store it
            for (auto& obs : observers) obs->onBookingConfirmed(booking); // notify
            return booking; // hand back to caller
        }
        auto& queue = waitlists[seatClass]; // this class's waitlist
        if ((int)queue.size() >= waitlistLimit) { // waitlist also full
            for (auto& obs : observers) obs->onBookingCancelled(booking); // treat as immediately failed
            throw SeatClassFullException("No " + seatClassName(seatClass) + " seat or waitlist slot available");
        }
        booking.status = "WAITLISTED";       // waitlisted
        bookings.insert({bookingId, booking}); // store it
        queue.push_back(bookingId);             // enqueue FIFO
        for (auto& obs : observers) obs->onBookingWaitlisted(booking); // notify
        return booking; // hand back to caller
    }

    void cancelBooking(string bookingId) {
        auto it = bookings.find(bookingId); // look up booking
        if (it == bookings.end() || it->second.status == "CANCELLED") {
            throw BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
        }
        Booking& booking = it->second;
        if (booking.status == "WAITLISTED") { // simple case: just dequeue
            auto& queue = waitlists[booking.seatClass];
            queue.erase(remove(queue.begin(), queue.end(), bookingId), queue.end()); // remove from queue
            booking.status = "CANCELLED";                                              // mark cancelled
            for (auto& obs : observers) obs->onBookingCancelled(booking); // notify
            return;
        }
        Seat& seat = seats.at(booking.seatId); // the seat this booking held
        seat.status = SeatStatus::AVAILABLE;     // free it
        booking.status = "CANCELLED";             // mark cancelled
        for (auto& obs : observers) obs->onBookingCancelled(booking); // notify
        auto& queue = waitlists[booking.seatClass]; // this class's waitlist
        if (!queue.empty()) {                          // someone is waiting
            string promotedId = queue.front();            // longest-waiting entry
            queue.erase(queue.begin());                     // dequeue it
            Booking& promoted = bookings.at(promotedId);
            int sold = soldCount(booking.seatClass);          // demand right now
            double fare = pricingStrategy->calculateFare(booking.seatClass, sold, capacity[booking.seatClass]); // fresh fare
            seat.status = SeatStatus::BOOKED;                  // claim the freed seat
            promoted.seatId = seat.seatId;                       // link seat
            promoted.fare = fare;                                  // set fare
            promoted.status = "CONFIRMED";                          // confirmed
            for (auto& obs : observers) obs->onWaitlistPromoted(promoted); // notify
        }
    }
};

int main() {
    AirlineBookingService service(make_shared<DemandBasedPricingStrategy>(), 1);
    service.addObserver(make_shared<ConsoleBookingObserver>());
    service.addSeats({Seat("B1", SeatClass::BUSINESS)});

    Booking alice = service.bookSeat("Alice", SeatClass::BUSINESS);
    service.bookSeat("Bob", SeatClass::BUSINESS);
    try {
        service.bookSeat("Carol", SeatClass::BUSINESS);
    } catch (const SeatClassFullException& e) {
        cout << "Error: " << e.what() << endl;
    }

    service.cancelBooking(alice.bookingId);
    Booking dave = service.bookSeat("Dave", SeatClass::BUSINESS);
    service.cancelBooking(dave.bookingId);
    try {
        service.cancelBooking(alice.bookingId);
    } catch (const BookingNotFoundException& e) {
        cout << "Error: " << e.what() << endl;
    }
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"sync"
)

type SeatClass int

const (
	Economy SeatClass = iota
	Business
)

func (c SeatClass) String() string {
	if c == Economy {
		return "ECONOMY"
	}
	return "BUSINESS"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Booked
)

func (s SeatStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "BOOKED"
}

type Seat struct {
	seatID    string
	seatClass SeatClass
	status    SeatStatus
}

func NewSeat(seatID string, seatClass SeatClass) *Seat {
	return &Seat{seatID: seatID, seatClass: seatClass, status: Available}
}

func (s *Seat) SeatID() string              { return s.seatID }
func (s *Seat) SeatClass() SeatClass        { return s.seatClass }
func (s *Seat) Status() SeatStatus          { return s.status }
func (s *Seat) SetStatus(status SeatStatus) { s.status = status }
func (s *Seat) IsAvailable() bool           { return s.status == Available }

type FlightPricingStrategy interface {
	CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64
}

type DemandBasedPricingStrategy struct{}

func (p DemandBasedPricingStrategy) baseFare(seatClass SeatClass) float64 {
	if seatClass == Economy {
		return 100.0
	}
	return 300.0
}

func (p DemandBasedPricingStrategy) CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64 {
	base := p.baseFare(seatClass)
	soldRatio := float64(soldCount) / float64(capacity)
	var multiplier float64
	if soldRatio < 0.5 {
		multiplier = 1.0
	} else if soldRatio < 0.8 {
		multiplier = 1.2
	} else {
		multiplier = 1.5
	}
	return base * multiplier
}

type Booking struct {
	bookingID   string
	passengerID string
	seatID      string
	seatClass   SeatClass
	fare        float64
	status      string
}

func NewBooking(bookingID string, passengerID string, seatClass SeatClass) *Booking {
	return &Booking{bookingID: bookingID, passengerID: passengerID, seatClass: seatClass, fare: 0.0, status: "PENDING"}
}

func (b *Booking) BookingID() string       { return b.bookingID }
func (b *Booking) PassengerID() string     { return b.passengerID }
func (b *Booking) SeatID() string          { return b.seatID }
func (b *Booking) SetSeatID(seatID string) { b.seatID = seatID }
func (b *Booking) SeatClass() SeatClass    { return b.seatClass }
func (b *Booking) Fare() float64           { return b.fare }
func (b *Booking) SetFare(fare float64)    { b.fare = fare }
func (b *Booking) Status() string          { return b.status }
func (b *Booking) SetStatus(status string) { b.status = status }

func formatFare(fare float64) string {
	text := strconv.FormatFloat(fare, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type BookingObserver interface {
	OnBookingConfirmed(booking *Booking)
	OnBookingWaitlisted(booking *Booking)
	OnBookingCancelled(booking *Booking)
	OnWaitlistPromoted(booking *Booking)
}

type ConsoleBookingObserver struct{}

func (o ConsoleBookingObserver) OnBookingConfirmed(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " confirmed for " + booking.PassengerID() + ", seat " + booking.SeatID() + ", fare " + formatFare(booking.Fare()))
}

func (o ConsoleBookingObserver) OnBookingWaitlisted(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " waitlisted for " + booking.PassengerID())
}

func (o ConsoleBookingObserver) OnBookingCancelled(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " cancelled for " + booking.PassengerID())
}

func (o ConsoleBookingObserver) OnWaitlistPromoted(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " promoted for " + booking.PassengerID() + ", seat " + booking.SeatID() + ", fare " + formatFare(booking.Fare()))
}

type SeatClassFullException struct{ message string }

func (e *SeatClassFullException) Error() string { return e.message }

type InvalidBookingException struct{ message string }

func (e *InvalidBookingException) Error() string { return e.message }

type BookingNotFoundException struct{ message string }

func (e *BookingNotFoundException) Error() string { return e.message }

type AirlineBookingService struct {
	mu              sync.Mutex
	seats           map[string]*Seat
	seatOrder       []string
	bookings        map[string]*Booking
	waitlists       map[SeatClass][]*Booking
	capacity        map[SeatClass]int
	waitlistLimit   int
	pricingStrategy FlightPricingStrategy
	observers       []BookingObserver
	bookingCounter  int
}

func NewAirlineBookingService(pricingStrategy FlightPricingStrategy, waitlistLimit int) *AirlineBookingService {
	s := &AirlineBookingService{
		seats:           make(map[string]*Seat),
		bookings:        make(map[string]*Booking),
		waitlists:       make(map[SeatClass][]*Booking),
		capacity:        make(map[SeatClass]int),
		waitlistLimit:   waitlistLimit,
		pricingStrategy: pricingStrategy,
	}
	s.waitlists[Economy] = []*Booking{}
	s.waitlists[Business] = []*Booking{}
	return s
}

func (s *AirlineBookingService) AddSeats(newSeats []*Seat) {
	for _, seat := range newSeats {
		if _, exists := s.seats[seat.SeatID()]; !exists {
			s.seatOrder = append(s.seatOrder, seat.SeatID())
		}
		s.seats[seat.SeatID()] = seat
		s.capacity[seat.SeatClass()]++
	}
}

func (s *AirlineBookingService) AddObserver(observer BookingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *AirlineBookingService) soldCount(seatClass SeatClass) int {
	count := 0
	for _, seat := range s.seats {
		if seat.SeatClass() == seatClass && seat.Status() == Booked {
			count++
		}
	}
	return count
}

func (s *AirlineBookingService) BookSeat(passengerID string, seatClass SeatClass) (*Booking, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	var freeSeat *Seat
	for _, id := range s.seatOrder {
		seat := s.seats[id]
		if seat.SeatClass() == seatClass && seat.IsAvailable() {
			freeSeat = seat
			break
		}
	}
	s.bookingCounter++
	bookingID := fmt.Sprintf("BK-%d", s.bookingCounter)
	booking := NewBooking(bookingID, passengerID, seatClass)
	if freeSeat != nil {
		sold := s.soldCount(seatClass)
		fare := s.pricingStrategy.CalculateFare(seatClass, sold, s.capacity[seatClass])
		freeSeat.SetStatus(Booked)
		booking.SetSeatID(freeSeat.SeatID())
		booking.SetFare(fare)
		booking.SetStatus("CONFIRMED")
		s.bookings[bookingID] = booking
		for _, obs := range s.observers {
			obs.OnBookingConfirmed(booking)
		}
		return booking, nil
	}
	queue := s.waitlists[seatClass]
	if len(queue) >= s.waitlistLimit {
		for _, obs := range s.observers {
			obs.OnBookingCancelled(booking)
		}
		return nil, &SeatClassFullException{message: "No " + seatClass.String() + " seat or waitlist slot available"}
	}
	booking.SetStatus("WAITLISTED")
	s.bookings[bookingID] = booking
	s.waitlists[seatClass] = append(queue, booking)
	for _, obs := range s.observers {
		obs.OnBookingWaitlisted(booking)
	}
	return booking, nil
}

func (s *AirlineBookingService) CancelBooking(bookingID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	booking, ok := s.bookings[bookingID]
	if !ok || booking.Status() == "CANCELLED" {
		return &BookingNotFoundException{message: "Unknown or already-cancelled booking: " + bookingID}
	}
	if booking.Status() == "WAITLISTED" {
		queue := s.waitlists[booking.SeatClass()]
		for i, waiting := range queue {
			if waiting == booking {
				s.waitlists[booking.SeatClass()] = append(queue[:i], queue[i+1:]...)
				break
			}
		}
		booking.SetStatus("CANCELLED")
		for _, obs := range s.observers {
			obs.OnBookingCancelled(booking)
		}
		return nil
	}
	seat := s.seats[booking.SeatID()]
	seat.SetStatus(Available)
	booking.SetStatus("CANCELLED")
	for _, obs := range s.observers {
		obs.OnBookingCancelled(booking)
	}
	queue := s.waitlists[booking.SeatClass()]
	if len(queue) > 0 {
		promoted := queue[0]
		s.waitlists[booking.SeatClass()] = queue[1:]
		sold := s.soldCount(booking.SeatClass())
		fare := s.pricingStrategy.CalculateFare(booking.SeatClass(), sold, s.capacity[booking.SeatClass()])
		seat.SetStatus(Booked)
		promoted.SetSeatID(seat.SeatID())
		promoted.SetFare(fare)
		promoted.SetStatus("CONFIRMED")
		for _, obs := range s.observers {
			obs.OnWaitlistPromoted(promoted)
		}
	}
	return nil
}

func main() {
	service := NewAirlineBookingService(DemandBasedPricingStrategy{}, 1)
	service.AddObserver(ConsoleBookingObserver{})
	service.AddSeats([]*Seat{NewSeat("B1", Business)})

	alice, _ := service.BookSeat("Alice", Business)
	service.BookSeat("Bob", Business)
	if _, err := service.BookSeat("Carol", Business); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	service.CancelBooking(alice.BookingID())
	dave, _ := service.BookSeat("Dave", Business)
	service.CancelBooking(dave.BookingID())
	if err := service.CancelBooking(alice.BookingID()); err != nil {
		fmt.Println("Error: " + err.Error())
	}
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
        AirlineBookingService service = new AirlineBookingService(new DemandBasedPricingStrategy(), 1);
        service.AddObserver(new ConsoleBookingObserver());
        List<Seat> seats = new List<Seat>();
        seats.Add(new Seat("B1", SeatClass.BUSINESS));
        service.AddSeats(seats);

        Booking alice = service.BookSeat("Alice", SeatClass.BUSINESS);
        service.BookSeat("Bob", SeatClass.BUSINESS);
        try
        {
            service.BookSeat("Carol", SeatClass.BUSINESS);
        }
        catch (SeatClassFullException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        service.CancelBooking(alice.BookingId);
        Booking dave = service.BookSeat("Dave", SeatClass.BUSINESS);
        service.CancelBooking(dave.BookingId);
        try
        {
            service.CancelBooking(alice.BookingId);
        }
        catch (BookingNotFoundException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}

enum SeatClass
{
    ECONOMY,
    BUSINESS
}

enum SeatStatus
{
    AVAILABLE,
    BOOKED
}

class Seat
{
    public string SeatId { get; private set; }
    public SeatClass SeatClass { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string seatId, SeatClass seatClass)
    {
        SeatId = seatId;
        SeatClass = seatClass;
        Status = SeatStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == SeatStatus.AVAILABLE;
    }
}

interface FlightPricingStrategy
{
    double CalculateFare(SeatClass seatClass, int soldCount, int capacity);
}

class DemandBasedPricingStrategy : FlightPricingStrategy
{
    private double BaseFare(SeatClass seatClass)
    {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0;
    }

    public double CalculateFare(SeatClass seatClass, int soldCount, int capacity)
    {
        double baseFare = BaseFare(seatClass);
        double soldRatio = (double)soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5)
        {
            multiplier = 1.0;
        }
        else if (soldRatio < 0.8)
        {
            multiplier = 1.2;
        }
        else
        {
            multiplier = 1.5;
        }
        return baseFare * multiplier;
    }
}

class Booking
{
    public string BookingId { get; private set; }
    public string PassengerId { get; private set; }
    public string SeatId { get; set; }
    public SeatClass SeatClass { get; private set; }
    public double Fare { get; set; }
    public string Status { get; set; }

    public Booking(string bookingId, string passengerId, SeatClass seatClass)
    {
        BookingId = bookingId;
        PassengerId = passengerId;
        SeatClass = seatClass;
        SeatId = null;
        Fare = 0.0;
        Status = "PENDING";
    }
}

interface BookingObserver
{
    void OnBookingConfirmed(Booking booking);
    void OnBookingWaitlisted(Booking booking);
    void OnBookingCancelled(Booking booking);
    void OnWaitlistPromoted(Booking booking);
}

class ConsoleBookingObserver : BookingObserver
{
    private static string FormatFare(double fare)
    {
        string text = fare.ToString(CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0)
        {
            text += ".0";
        }
        return text;
    }

    public void OnBookingConfirmed(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " confirmed for " + booking.PassengerId + ", seat " + booking.SeatId + ", fare " + FormatFare(booking.Fare));
    }

    public void OnBookingWaitlisted(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " waitlisted for " + booking.PassengerId);
    }

    public void OnBookingCancelled(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " cancelled for " + booking.PassengerId);
    }

    public void OnWaitlistPromoted(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " promoted for " + booking.PassengerId + ", seat " + booking.SeatId + ", fare " + FormatFare(booking.Fare));
    }
}

class SeatClassFullException : Exception
{
    public SeatClassFullException(string message) : base(message)
    {
    }
}

class InvalidBookingException : Exception
{
    public InvalidBookingException(string message) : base(message)
    {
    }
}

class BookingNotFoundException : Exception
{
    public BookingNotFoundException(string message) : base(message)
    {
    }
}

class AirlineBookingService
{
    private readonly Dictionary<string, Seat> seats = new Dictionary<string, Seat>();
    private readonly Dictionary<string, Booking> bookings = new Dictionary<string, Booking>();
    private readonly Dictionary<SeatClass, List<Booking>> waitlists = new Dictionary<SeatClass, List<Booking>>();
    private readonly Dictionary<SeatClass, int> capacity = new Dictionary<SeatClass, int>();
    private readonly int waitlistLimit;
    private readonly FlightPricingStrategy pricingStrategy;
    private readonly List<BookingObserver> observers = new List<BookingObserver>();
    private readonly object padlock = new object();
    private int bookingCounter = 0;

    public AirlineBookingService(FlightPricingStrategy pricingStrategy, int waitlistLimit)
    {
        this.pricingStrategy = pricingStrategy;
        this.waitlistLimit = waitlistLimit;
        waitlists[SeatClass.ECONOMY] = new List<Booking>();
        waitlists[SeatClass.BUSINESS] = new List<Booking>();
    }

    public void AddSeats(List<Seat> newSeats)
    {
        foreach (Seat s in newSeats)
        {
            seats[s.SeatId] = s;
            int current;
            capacity.TryGetValue(s.SeatClass, out current);
            capacity[s.SeatClass] = current + 1;
        }
    }

    public void AddObserver(BookingObserver observer)
    {
        observers.Add(observer);
    }

    private int SoldCount(SeatClass seatClass)
    {
        int count = 0;
        foreach (Seat s in seats.Values)
        {
            if (s.SeatClass == seatClass && s.Status == SeatStatus.BOOKED)
            {
                count++;
            }
        }
        return count;
    }

    public Booking BookSeat(string passengerId, SeatClass seatClass)
    {
        lock (padlock)
        {
            Seat freeSeat = null;
            foreach (Seat s in seats.Values)
            {
                if (s.SeatClass == seatClass && s.IsAvailable())
                {
                    freeSeat = s;
                    break;
                }
            }
            bookingCounter++;
            string bookingId = "BK-" + bookingCounter;
            Booking booking = new Booking(bookingId, passengerId, seatClass);
            if (freeSeat != null)
            {
                int sold = SoldCount(seatClass);
                double fare = pricingStrategy.CalculateFare(seatClass, sold, capacity[seatClass]);
                freeSeat.Status = SeatStatus.BOOKED;
                booking.SeatId = freeSeat.SeatId;
                booking.Fare = fare;
                booking.Status = "CONFIRMED";
                bookings[bookingId] = booking;
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingConfirmed(booking);
                }
                return booking;
            }
            List<Booking> queue = waitlists[seatClass];
            if (queue.Count >= waitlistLimit)
            {
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingCancelled(booking);
                }
                throw new SeatClassFullException("No " + seatClass + " seat or waitlist slot available");
            }
            booking.Status = "WAITLISTED";
            bookings[bookingId] = booking;
            queue.Add(booking);
            foreach (BookingObserver obs in observers)
            {
                obs.OnBookingWaitlisted(booking);
            }
            return booking;
        }
    }

    public void CancelBooking(string bookingId)
    {
        lock (padlock)
        {
            Booking booking;
            if (!bookings.TryGetValue(bookingId, out booking) || booking.Status == "CANCELLED")
            {
                throw new BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
            }
            if (booking.Status == "WAITLISTED")
            {
                waitlists[booking.SeatClass].Remove(booking);
                booking.Status = "CANCELLED";
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingCancelled(booking);
                }
                return;
            }
            Seat seat = seats[booking.SeatId];
            seat.Status = SeatStatus.AVAILABLE;
            booking.Status = "CANCELLED";
            foreach (BookingObserver obs in observers)
            {
                obs.OnBookingCancelled(booking);
            }
            List<Booking> queue = waitlists[booking.SeatClass];
            if (queue.Count > 0)
            {
                Booking promoted = queue[0];
                queue.RemoveAt(0);
                int sold = SoldCount(booking.SeatClass);
                double fare = pricingStrategy.CalculateFare(booking.SeatClass, sold, capacity[booking.SeatClass]);
                seat.Status = SeatStatus.BOOKED;
                promoted.SeatId = seat.SeatId;
                promoted.Fare = fare;
                promoted.Status = "CONFIRMED";
                foreach (BookingObserver obs in observers)
                {
                    obs.OnWaitlistPromoted(promoted);
                }
            }
        }
    }
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a confirmed booking with demand pricing, a waitlisted booking, and a cancellation that auto-promotes the waitlisted passenger:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        AirlineBookingService service = new AirlineBookingService(new DemandBasedPricingStrategy(), 1);
        service.addObserver(new ConsoleBookingObserver());

        SeatFactory factory = new SeatFactory();
        service.addSeats(factory.createSeats(SeatClass.ECONOMY, 2));
        service.addSeats(factory.createSeats(SeatClass.BUSINESS, 1));

        Booking b1 = service.bookSeat("Alice", SeatClass.ECONOMY);
        Booking b2 = service.bookSeat("Bob", SeatClass.ECONOMY);
        Booking b3 = service.bookSeat("Carol", SeatClass.ECONOMY);

        service.cancelBooking(b1.getBookingId());
    }
}

enum SeatClass { ECONOMY, BUSINESS }
enum SeatStatus { AVAILABLE, BOOKED }

class Seat {
    private final String seatId;
    private final SeatClass seatClass;
    private SeatStatus status;

    public Seat(String seatId, SeatClass seatClass) {
        this.seatId = seatId;
        this.seatClass = seatClass;
        this.status = SeatStatus.AVAILABLE;
    }

    public String getSeatId() { return seatId; }
    public SeatClass getSeatClass() { return seatClass; }
    public SeatStatus getStatus() { return status; }
    public void setStatus(SeatStatus status) { this.status = status; }
    public boolean isAvailable() { return status == SeatStatus.AVAILABLE; }
}

class SeatFactory {
    private final Map<String, Integer> counters = new HashMap<>();

    public List<Seat> createSeats(SeatClass seatClass, int count) {
        String prefix = seatClass == SeatClass.ECONOMY ? "E" : "B";
        List<Seat> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int n = counters.getOrDefault(prefix, 0) + 1;
            counters.put(prefix, n);
            created.add(new Seat(prefix + n, seatClass));
        }
        return created;
    }
}

interface FlightPricingStrategy {
    double calculateFare(SeatClass seatClass, int soldCount, int capacity);
}

class DemandBasedPricingStrategy implements FlightPricingStrategy {
    private double baseFare(SeatClass seatClass) {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0;
    }

    @Override
    public double calculateFare(SeatClass seatClass, int soldCount, int capacity) {
        double base = baseFare(seatClass);
        double soldRatio = (double) soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5) {
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {
            multiplier = 1.2;
        } else {
            multiplier = 1.5;
        }
        return base * multiplier;
    }
}

class Passenger {
    private final String passengerId;
    private final String name;

    public Passenger(String passengerId, String name) {
        this.passengerId = passengerId;
        this.name = name;
    }

    public String getPassengerId() { return passengerId; }
    public String getName() { return name; }
}

class Booking {
    private final String bookingId;
    private final String passengerId;
    private String seatId;
    private final SeatClass seatClass;
    private double fare;
    private String status;

    public Booking(String bookingId, String passengerId, SeatClass seatClass) {
        this.bookingId = bookingId;
        this.passengerId = passengerId;
        this.seatClass = seatClass;
        this.seatId = null;
        this.fare = 0.0;
        this.status = "PENDING";
    }

    public String getBookingId() { return bookingId; }
    public String getPassengerId() { return passengerId; }
    public String getSeatId() { return seatId; }
    public void setSeatId(String seatId) { this.seatId = seatId; }
    public SeatClass getSeatClass() { return seatClass; }
    public double getFare() { return fare; }
    public void setFare(double fare) { this.fare = fare; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

interface BookingObserver {
    void onBookingConfirmed(Booking booking);
    void onBookingWaitlisted(Booking booking);
    void onBookingCancelled(Booking booking);
    void onWaitlistPromoted(Booking booking);
}

class ConsoleBookingObserver implements BookingObserver {
    @Override
    public void onBookingConfirmed(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " confirmed for " + booking.getPassengerId() + ", seat " + booking.getSeatId() + ", fare " + booking.getFare());
    }

    @Override
    public void onBookingWaitlisted(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " waitlisted for " + booking.getPassengerId());
    }

    @Override
    public void onBookingCancelled(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " cancelled for " + booking.getPassengerId());
    }

    @Override
    public void onWaitlistPromoted(Booking booking) {
        System.out.println("Booking " + booking.getBookingId() + " promoted for " + booking.getPassengerId() + ", seat " + booking.getSeatId() + ", fare " + booking.getFare());
    }
}

class SeatClassFullException extends RuntimeException {
    public SeatClassFullException(String msg) { super(msg); }
}
class InvalidBookingException extends RuntimeException {
    public InvalidBookingException(String msg) { super(msg); }
}
class BookingNotFoundException extends RuntimeException {
    public BookingNotFoundException(String msg) { super(msg); }
}

class AirlineBookingService {
    private final Map<String, Seat> seats = new HashMap<>();
    private final Map<String, Booking> bookings = new HashMap<>();
    private final Map<SeatClass, List<Booking>> waitlists = new HashMap<>();
    private final Map<SeatClass, Integer> capacity = new HashMap<>();
    private final int waitlistLimit;
    private final FlightPricingStrategy pricingStrategy;
    private final List<BookingObserver> observers = new ArrayList<>();
    private int bookingCounter = 0;

    public AirlineBookingService(FlightPricingStrategy pricingStrategy, int waitlistLimit) {
        this.pricingStrategy = pricingStrategy;
        this.waitlistLimit = waitlistLimit;
        waitlists.put(SeatClass.ECONOMY, new ArrayList<>());
        waitlists.put(SeatClass.BUSINESS, new ArrayList<>());
    }

    public void addSeats(List<Seat> newSeats) {
        for (Seat s : newSeats) {
            seats.put(s.getSeatId(), s);
            capacity.merge(s.getSeatClass(), 1, Integer::sum);
        }
    }

    public void addObserver(BookingObserver observer) { observers.add(observer); }

    private int soldCount(SeatClass seatClass) {
        int count = 0;
        for (Seat s : seats.values()) {
            if (s.getSeatClass() == seatClass && s.getStatus() == SeatStatus.BOOKED) count++;
        }
        return count;
    }

    public synchronized Booking bookSeat(String passengerId, SeatClass seatClass) {
        Seat freeSeat = null;
        for (Seat s : seats.values()) {
            if (s.getSeatClass() == seatClass && s.isAvailable()) {
                freeSeat = s;
                break;
            }
        }
        bookingCounter++;
        String bookingId = "BK-" + bookingCounter;
        Booking booking = new Booking(bookingId, passengerId, seatClass);
        if (freeSeat != null) {
            int sold = soldCount(seatClass);
            double fare = pricingStrategy.calculateFare(seatClass, sold, capacity.get(seatClass));
            freeSeat.setStatus(SeatStatus.BOOKED);
            booking.setSeatId(freeSeat.getSeatId());
            booking.setFare(fare);
            booking.setStatus("CONFIRMED");
            bookings.put(bookingId, booking);
            for (BookingObserver obs : observers) obs.onBookingConfirmed(booking);
            return booking;
        }
        List<Booking> queue = waitlists.get(seatClass);
        if (queue.size() >= waitlistLimit) {
            for (BookingObserver obs : observers) obs.onBookingCancelled(booking);
            throw new SeatClassFullException("No " + seatClass + " seat or waitlist slot available");
        }
        booking.setStatus("WAITLISTED");
        bookings.put(bookingId, booking);
        queue.add(booking);
        for (BookingObserver obs : observers) obs.onBookingWaitlisted(booking);
        return booking;
    }

    public synchronized void cancelBooking(String bookingId) {
        Booking booking = bookings.get(bookingId);
        if (booking == null || booking.getStatus().equals("CANCELLED")) {
            throw new BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
        }
        if ("WAITLISTED".equals(booking.getStatus())) {
            waitlists.get(booking.getSeatClass()).remove(booking);
            booking.setStatus("CANCELLED");
            for (BookingObserver obs : observers) obs.onBookingCancelled(booking);
            return;
        }
        Seat seat = seats.get(booking.getSeatId());
        seat.setStatus(SeatStatus.AVAILABLE);
        booking.setStatus("CANCELLED");
        for (BookingObserver obs : observers) obs.onBookingCancelled(booking);
        List<Booking> queue = waitlists.get(booking.getSeatClass());
        if (!queue.isEmpty()) {
            Booking promoted = queue.remove(0);
            int sold = soldCount(booking.getSeatClass());
            double fare = pricingStrategy.calculateFare(booking.getSeatClass(), sold, capacity.get(booking.getSeatClass()));
            seat.setStatus(SeatStatus.BOOKED);
            promoted.setSeatId(seat.getSeatId());
            promoted.setFare(fare);
            promoted.setStatus("CONFIRMED");
            for (BookingObserver obs : observers) obs.onWaitlistPromoted(promoted);
        }
    }
}
```

**python**

```python
class SeatClass:
    ECONOMY = "ECONOMY"
    BUSINESS = "BUSINESS"

class SeatStatus:
    AVAILABLE = "AVAILABLE"
    BOOKED = "BOOKED"

class Seat:
    def __init__(self, seat_id, seat_class):
        self.seat_id = seat_id
        self.seat_class = seat_class
        self.status = SeatStatus.AVAILABLE

    def is_available(self):
        return self.status == SeatStatus.AVAILABLE

class SeatFactory:
    def __init__(self):
        self.counters = {}

    def create_seats(self, seat_class, count):
        prefix = "E" if seat_class == SeatClass.ECONOMY else "B"
        created = []
        for _ in range(count):
            n = self.counters.get(prefix, 0) + 1
            self.counters[prefix] = n
            created.append(Seat(f"{prefix}{n}", seat_class))
        return created

class FlightPricingStrategy:
    def calculate_fare(self, seat_class, sold_count, capacity):
        raise NotImplementedError

class DemandBasedPricingStrategy(FlightPricingStrategy):
    def _base_fare(self, seat_class):
        return 100.0 if seat_class == SeatClass.ECONOMY else 300.0

    def calculate_fare(self, seat_class, sold_count, capacity):
        base = self._base_fare(seat_class)
        sold_ratio = sold_count / capacity
        if sold_ratio < 0.5:
            multiplier = 1.0
        elif sold_ratio < 0.8:
            multiplier = 1.2
        else:
            multiplier = 1.5
        return base * multiplier

class Passenger:
    def __init__(self, passenger_id, name):
        self.passenger_id = passenger_id
        self.name = name

class Booking:
    def __init__(self, booking_id, passenger_id, seat_class):
        self.booking_id = booking_id
        self.passenger_id = passenger_id
        self.seat_id = None
        self.seat_class = seat_class
        self.fare = 0.0
        self.status = "PENDING"

class BookingObserver:
    def on_booking_confirmed(self, booking): raise NotImplementedError
    def on_booking_waitlisted(self, booking): raise NotImplementedError
    def on_booking_cancelled(self, booking): raise NotImplementedError
    def on_waitlist_promoted(self, booking): raise NotImplementedError

class ConsoleBookingObserver(BookingObserver):
    def on_booking_confirmed(self, booking):
        print(f"Booking {booking.booking_id} confirmed for {booking.passenger_id}, seat {booking.seat_id}, fare {booking.fare}")

    def on_booking_waitlisted(self, booking):
        print(f"Booking {booking.booking_id} waitlisted for {booking.passenger_id}")

    def on_booking_cancelled(self, booking):
        print(f"Booking {booking.booking_id} cancelled for {booking.passenger_id}")

    def on_waitlist_promoted(self, booking):
        print(f"Booking {booking.booking_id} promoted for {booking.passenger_id}, seat {booking.seat_id}, fare {booking.fare}")

class SeatClassFullException(Exception): pass
class InvalidBookingException(Exception): pass
class BookingNotFoundException(Exception): pass

class AirlineBookingService:
    def __init__(self, pricing_strategy, waitlist_limit):
        self.seats = {}
        self.bookings = {}
        self.waitlists = {SeatClass.ECONOMY: [], SeatClass.BUSINESS: []}
        self.capacity = {}
        self.waitlist_limit = waitlist_limit
        self.pricing_strategy = pricing_strategy
        self.observers = []
        self.booking_counter = 0

    def add_seats(self, new_seats):
        for s in new_seats:
            self.seats[s.seat_id] = s
            self.capacity[s.seat_class] = self.capacity.get(s.seat_class, 0) + 1

    def add_observer(self, observer):
        self.observers.append(observer)

    def _sold_count(self, seat_class):
        count = 0
        for s in self.seats.values():
            if s.seat_class == seat_class and s.status == SeatStatus.BOOKED:
                count += 1
        return count

    def book_seat(self, passenger_id, seat_class):
        free_seat = None
        for s in self.seats.values():
            if s.seat_class == seat_class and s.is_available():
                free_seat = s
                break
        self.booking_counter += 1
        booking_id = f"BK-{self.booking_counter}"
        booking = Booking(booking_id, passenger_id, seat_class)
        if free_seat is not None:
            sold = self._sold_count(seat_class)
            fare = self.pricing_strategy.calculate_fare(seat_class, sold, self.capacity[seat_class])
            free_seat.status = SeatStatus.BOOKED
            booking.seat_id = free_seat.seat_id
            booking.fare = fare
            booking.status = "CONFIRMED"
            self.bookings[booking_id] = booking
            for obs in self.observers:
                obs.on_booking_confirmed(booking)
            return booking
        queue = self.waitlists[seat_class]
        if len(queue) >= self.waitlist_limit:
            for obs in self.observers:
                obs.on_booking_cancelled(booking)
            raise SeatClassFullException(f"No {seat_class} seat or waitlist slot available")
        booking.status = "WAITLISTED"
        self.bookings[booking_id] = booking
        queue.append(booking)
        for obs in self.observers:
            obs.on_booking_waitlisted(booking)
        return booking

    def cancel_booking(self, booking_id):
        booking = self.bookings.get(booking_id)
        if booking is None or booking.status == "CANCELLED":
            raise BookingNotFoundException(f"Unknown or already-cancelled booking: {booking_id}")
        if booking.status == "WAITLISTED":
            self.waitlists[booking.seat_class].remove(booking)
            booking.status = "CANCELLED"
            for obs in self.observers:
                obs.on_booking_cancelled(booking)
            return
        seat = self.seats[booking.seat_id]
        seat.status = SeatStatus.AVAILABLE
        booking.status = "CANCELLED"
        for obs in self.observers:
            obs.on_booking_cancelled(booking)
        queue = self.waitlists[booking.seat_class]
        if queue:
            promoted = queue.pop(0)
            sold = self._sold_count(booking.seat_class)
            fare = self.pricing_strategy.calculate_fare(booking.seat_class, sold, self.capacity[booking.seat_class])
            seat.status = SeatStatus.BOOKED
            promoted.seat_id = seat.seat_id
            promoted.fare = fare
            promoted.status = "CONFIRMED"
            for obs in self.observers:
                obs.on_waitlist_promoted(promoted)

def main():
    service = AirlineBookingService(DemandBasedPricingStrategy(), 1)
    service.add_observer(ConsoleBookingObserver())

    factory = SeatFactory()
    service.add_seats(factory.create_seats(SeatClass.ECONOMY, 2))
    service.add_seats(factory.create_seats(SeatClass.BUSINESS, 1))

    b1 = service.book_seat("Alice", SeatClass.ECONOMY)
    b2 = service.book_seat("Bob", SeatClass.ECONOMY)
    b3 = service.book_seat("Carol", SeatClass.ECONOMY)

    service.cancel_booking(b1.booking_id)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <sstream>
using namespace std;

enum class SeatClass { ECONOMY, BUSINESS };
enum class SeatStatus { AVAILABLE, BOOKED };

string seatClassName(SeatClass seatClass) {
    return seatClass == SeatClass::ECONOMY ? "ECONOMY" : "BUSINESS";
}

string formatFare(double fare) {
    ostringstream out;
    out << fare;
    string text = out.str();
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

class Seat {
public:
    string seatId;
    SeatClass seatClass;
    SeatStatus status;

    Seat() {}
    Seat(string id, SeatClass cls) : seatId(id), seatClass(cls), status(SeatStatus::AVAILABLE) {}

    bool isAvailable() const { return status == SeatStatus::AVAILABLE; }
};

class SeatFactory {
    map<string, int> counters;

public:
    vector<Seat> createSeats(SeatClass seatClass, int count) {
        string prefix = (seatClass == SeatClass::ECONOMY) ? "E" : "B";
        vector<Seat> created;
        for (int i = 0; i < count; i++) {
            int n = counters[prefix] + 1;
            counters[prefix] = n;
            created.push_back(Seat(prefix + to_string(n), seatClass));
        }
        return created;
    }
};

class FlightPricingStrategy {
public:
    virtual double calculateFare(SeatClass seatClass, int soldCount, int capacity) = 0;
    virtual ~FlightPricingStrategy() {}
};

class DemandBasedPricingStrategy : public FlightPricingStrategy {
    double baseFare(SeatClass seatClass) {
        return (seatClass == SeatClass::ECONOMY) ? 100.0 : 300.0;
    }

public:
    double calculateFare(SeatClass seatClass, int soldCount, int capacity) override {
        double base = baseFare(seatClass);
        double soldRatio = (double)soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5) {
            multiplier = 1.0;
        } else if (soldRatio < 0.8) {
            multiplier = 1.2;
        } else {
            multiplier = 1.5;
        }
        return base * multiplier;
    }
};

class Passenger {
public:
    string passengerId;
    string name;

    Passenger() {}
    Passenger(string id, string n) : passengerId(id), name(n) {}
};

class Booking {
public:
    string bookingId;
    string passengerId;
    string seatId;
    SeatClass seatClass;
    double fare;
    string status;

    Booking() : fare(0.0) {}
    Booking(string id, string passId, SeatClass cls)
        : bookingId(id), passengerId(passId), seatId(""), seatClass(cls), fare(0.0), status("PENDING") {}
};

class BookingObserver {
public:
    virtual void onBookingConfirmed(const Booking& booking) = 0;
    virtual void onBookingWaitlisted(const Booking& booking) = 0;
    virtual void onBookingCancelled(const Booking& booking) = 0;
    virtual void onWaitlistPromoted(const Booking& booking) = 0;
    virtual ~BookingObserver() {}
};

class ConsoleBookingObserver : public BookingObserver {
public:
    void onBookingConfirmed(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " confirmed for " << booking.passengerId << ", seat " << booking.seatId << ", fare " << formatFare(booking.fare) << endl;
    }
    void onBookingWaitlisted(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " waitlisted for " << booking.passengerId << endl;
    }
    void onBookingCancelled(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " cancelled for " << booking.passengerId << endl;
    }
    void onWaitlistPromoted(const Booking& booking) override {
        cout << "Booking " << booking.bookingId << " promoted for " << booking.passengerId << ", seat " << booking.seatId << ", fare " << formatFare(booking.fare) << endl;
    }
};

class SeatClassFullException : public runtime_error {
public: SeatClassFullException(const string& msg) : runtime_error(msg) {}
};
class InvalidBookingException : public runtime_error {
public: InvalidBookingException(const string& msg) : runtime_error(msg) {}
};
class BookingNotFoundException : public runtime_error {
public: BookingNotFoundException(const string& msg) : runtime_error(msg) {}
};

class AirlineBookingService {
    map<string, Seat> seats;
    map<string, Booking> bookings;
    map<SeatClass, vector<string>> waitlists;
    map<SeatClass, int> capacity;
    int waitlistLimit;
    shared_ptr<FlightPricingStrategy> pricingStrategy;
    vector<shared_ptr<BookingObserver>> observers;
    int bookingCounter = 0;

    int soldCount(SeatClass seatClass) {
        int count = 0;
        for (auto& entry : seats) {
            if (entry.second.seatClass == seatClass && entry.second.status == SeatStatus::BOOKED) count++;
        }
        return count;
    }

public:
    AirlineBookingService(shared_ptr<FlightPricingStrategy> strategy, int limit)
        : waitlistLimit(limit), pricingStrategy(strategy) {
        waitlists[SeatClass::ECONOMY] = {};
        waitlists[SeatClass::BUSINESS] = {};
    }

    void addSeats(vector<Seat> newSeats) {
        for (auto& s : newSeats) {
            seats.insert({s.seatId, s});
            capacity[s.seatClass] = capacity[s.seatClass]+1;
        }
    }

    void addObserver(shared_ptr<BookingObserver> observer) { observers.push_back(observer); }

    Booking bookSeat(string passengerId, SeatClass seatClass) {
        string freeSeatId = "";
        for (auto& entry : seats) {
            if (entry.second.seatClass == seatClass && entry.second.isAvailable()) {
                freeSeatId = entry.first;
                break;
            }
        }
        bookingCounter++;
        string bookingId = "BK-" + to_string(bookingCounter);
        Booking booking(bookingId, passengerId, seatClass);
        if (!freeSeatId.empty()) {
            int sold = soldCount(seatClass);
            double fare = pricingStrategy->calculateFare(seatClass, sold, capacity[seatClass]);
            seats.at(freeSeatId).status = SeatStatus::BOOKED;
            booking.seatId = freeSeatId;
            booking.fare = fare;
            booking.status = "CONFIRMED";
            bookings.insert({bookingId, booking});
            for (auto& obs : observers) obs->onBookingConfirmed(booking);
            return booking;
        }
        auto& queue = waitlists[seatClass];
        if ((int)queue.size() >= waitlistLimit) {
            for (auto& obs : observers) obs->onBookingCancelled(booking);
            throw SeatClassFullException("No " + seatClassName(seatClass) + " seat or waitlist slot available");
        }
        booking.status = "WAITLISTED";
        bookings.insert({bookingId, booking});
        queue.push_back(bookingId);
        for (auto& obs : observers) obs->onBookingWaitlisted(booking);
        return booking;
    }

    void cancelBooking(string bookingId) {
        auto it = bookings.find(bookingId);
        if (it == bookings.end() || it->second.status == "CANCELLED") {
            throw BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
        }
        Booking& booking = it->second;
        if (booking.status == "WAITLISTED") {
            auto& queue = waitlists[booking.seatClass];
            queue.erase(remove(queue.begin(), queue.end(), bookingId), queue.end());
            booking.status = "CANCELLED";
            for (auto& obs : observers) obs->onBookingCancelled(booking);
            return;
        }
        Seat& seat = seats.at(booking.seatId);
        seat.status = SeatStatus::AVAILABLE;
        booking.status = "CANCELLED";
        for (auto& obs : observers) obs->onBookingCancelled(booking);
        auto& queue = waitlists[booking.seatClass];
        if (!queue.empty()) {
            string promotedId = queue.front();
            queue.erase(queue.begin());
            Booking& promoted = bookings.at(promotedId);
            int sold = soldCount(booking.seatClass);
            double fare = pricingStrategy->calculateFare(booking.seatClass, sold, capacity[booking.seatClass]);
            seat.status = SeatStatus::BOOKED;
            promoted.seatId = seat.seatId;
            promoted.fare = fare;
            promoted.status = "CONFIRMED";
            for (auto& obs : observers) obs->onWaitlistPromoted(promoted);
        }
    }
};

int main() {
    auto service = AirlineBookingService(make_shared<DemandBasedPricingStrategy>(), 1);
    service.addObserver(make_shared<ConsoleBookingObserver>());

    SeatFactory factory;
    service.addSeats(factory.createSeats(SeatClass::ECONOMY, 2));
    service.addSeats(factory.createSeats(SeatClass::BUSINESS, 1));

    Booking b1 = service.bookSeat("Alice", SeatClass::ECONOMY);
    Booking b2 = service.bookSeat("Bob", SeatClass::ECONOMY);
    Booking b3 = service.bookSeat("Carol", SeatClass::ECONOMY);

    service.cancelBooking(b1.bookingId);

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"sync"
)

type SeatClass int

const (
	Economy SeatClass = iota
	Business
)

func (c SeatClass) String() string {
	if c == Economy {
		return "ECONOMY"
	}
	return "BUSINESS"
}

type SeatStatus int

const (
	Available SeatStatus = iota
	Booked
)

func (s SeatStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "BOOKED"
}

type Seat struct {
	seatID    string
	seatClass SeatClass
	status    SeatStatus
}

func NewSeat(seatID string, seatClass SeatClass) *Seat {
	return &Seat{seatID: seatID, seatClass: seatClass, status: Available}
}

func (s *Seat) SeatID() string              { return s.seatID }
func (s *Seat) SeatClass() SeatClass        { return s.seatClass }
func (s *Seat) Status() SeatStatus          { return s.status }
func (s *Seat) SetStatus(status SeatStatus) { s.status = status }
func (s *Seat) IsAvailable() bool           { return s.status == Available }

type SeatFactory struct {
	counters map[string]int
}

func NewSeatFactory() *SeatFactory {
	return &SeatFactory{counters: make(map[string]int)}
}

func (f *SeatFactory) CreateSeats(seatClass SeatClass, count int) []*Seat {
	prefix := "B"
	if seatClass == Economy {
		prefix = "E"
	}
	created := []*Seat{}
	for i := 0; i < count; i++ {
		n := f.counters[prefix] + 1
		f.counters[prefix] = n
		created = append(created, NewSeat(fmt.Sprintf("%s%d", prefix, n), seatClass))
	}
	return created
}

type FlightPricingStrategy interface {
	CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64
}

type DemandBasedPricingStrategy struct{}

func (p DemandBasedPricingStrategy) baseFare(seatClass SeatClass) float64 {
	if seatClass == Economy {
		return 100.0
	}
	return 300.0
}

func (p DemandBasedPricingStrategy) CalculateFare(seatClass SeatClass, soldCount int, capacity int) float64 {
	base := p.baseFare(seatClass)
	soldRatio := float64(soldCount) / float64(capacity)
	var multiplier float64
	if soldRatio < 0.5 {
		multiplier = 1.0
	} else if soldRatio < 0.8 {
		multiplier = 1.2
	} else {
		multiplier = 1.5
	}
	return base * multiplier
}

type Passenger struct {
	passengerID string
	name        string
}

func NewPassenger(passengerID string, name string) *Passenger {
	return &Passenger{passengerID: passengerID, name: name}
}

func (p *Passenger) PassengerID() string { return p.passengerID }
func (p *Passenger) Name() string        { return p.name }

type Booking struct {
	bookingID   string
	passengerID string
	seatID      string
	seatClass   SeatClass
	fare        float64
	status      string
}

func NewBooking(bookingID string, passengerID string, seatClass SeatClass) *Booking {
	return &Booking{bookingID: bookingID, passengerID: passengerID, seatClass: seatClass, fare: 0.0, status: "PENDING"}
}

func (b *Booking) BookingID() string       { return b.bookingID }
func (b *Booking) PassengerID() string     { return b.passengerID }
func (b *Booking) SeatID() string          { return b.seatID }
func (b *Booking) SetSeatID(seatID string) { b.seatID = seatID }
func (b *Booking) SeatClass() SeatClass    { return b.seatClass }
func (b *Booking) Fare() float64           { return b.fare }
func (b *Booking) SetFare(fare float64)    { b.fare = fare }
func (b *Booking) Status() string          { return b.status }
func (b *Booking) SetStatus(status string) { b.status = status }

func formatFare(fare float64) string {
	text := strconv.FormatFloat(fare, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type BookingObserver interface {
	OnBookingConfirmed(booking *Booking)
	OnBookingWaitlisted(booking *Booking)
	OnBookingCancelled(booking *Booking)
	OnWaitlistPromoted(booking *Booking)
}

type ConsoleBookingObserver struct{}

func (o ConsoleBookingObserver) OnBookingConfirmed(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " confirmed for " + booking.PassengerID() + ", seat " + booking.SeatID() + ", fare " + formatFare(booking.Fare()))
}

func (o ConsoleBookingObserver) OnBookingWaitlisted(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " waitlisted for " + booking.PassengerID())
}

func (o ConsoleBookingObserver) OnBookingCancelled(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " cancelled for " + booking.PassengerID())
}

func (o ConsoleBookingObserver) OnWaitlistPromoted(booking *Booking) {
	fmt.Println("Booking " + booking.BookingID() + " promoted for " + booking.PassengerID() + ", seat " + booking.SeatID() + ", fare " + formatFare(booking.Fare()))
}

type SeatClassFullException struct{ message string }

func (e *SeatClassFullException) Error() string { return e.message }

type InvalidBookingException struct{ message string }

func (e *InvalidBookingException) Error() string { return e.message }

type BookingNotFoundException struct{ message string }

func (e *BookingNotFoundException) Error() string { return e.message }

type AirlineBookingService struct {
	mu              sync.Mutex
	seats           map[string]*Seat
	seatOrder       []string
	bookings        map[string]*Booking
	waitlists       map[SeatClass][]*Booking
	capacity        map[SeatClass]int
	waitlistLimit   int
	pricingStrategy FlightPricingStrategy
	observers       []BookingObserver
	bookingCounter  int
}

func NewAirlineBookingService(pricingStrategy FlightPricingStrategy, waitlistLimit int) *AirlineBookingService {
	s := &AirlineBookingService{
		seats:           make(map[string]*Seat),
		bookings:        make(map[string]*Booking),
		waitlists:       make(map[SeatClass][]*Booking),
		capacity:        make(map[SeatClass]int),
		waitlistLimit:   waitlistLimit,
		pricingStrategy: pricingStrategy,
	}
	s.waitlists[Economy] = []*Booking{}
	s.waitlists[Business] = []*Booking{}
	return s
}

func (s *AirlineBookingService) AddSeats(newSeats []*Seat) {
	for _, seat := range newSeats {
		if _, exists := s.seats[seat.SeatID()]; !exists {
			s.seatOrder = append(s.seatOrder, seat.SeatID())
		}
		s.seats[seat.SeatID()] = seat
		s.capacity[seat.SeatClass()]++
	}
}

func (s *AirlineBookingService) AddObserver(observer BookingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *AirlineBookingService) soldCount(seatClass SeatClass) int {
	count := 0
	for _, seat := range s.seats {
		if seat.SeatClass() == seatClass && seat.Status() == Booked {
			count++
		}
	}
	return count
}

func (s *AirlineBookingService) BookSeat(passengerID string, seatClass SeatClass) (*Booking, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	var freeSeat *Seat
	for _, id := range s.seatOrder {
		seat := s.seats[id]
		if seat.SeatClass() == seatClass && seat.IsAvailable() {
			freeSeat = seat
			break
		}
	}
	s.bookingCounter++
	bookingID := fmt.Sprintf("BK-%d", s.bookingCounter)
	booking := NewBooking(bookingID, passengerID, seatClass)
	if freeSeat != nil {
		sold := s.soldCount(seatClass)
		fare := s.pricingStrategy.CalculateFare(seatClass, sold, s.capacity[seatClass])
		freeSeat.SetStatus(Booked)
		booking.SetSeatID(freeSeat.SeatID())
		booking.SetFare(fare)
		booking.SetStatus("CONFIRMED")
		s.bookings[bookingID] = booking
		for _, obs := range s.observers {
			obs.OnBookingConfirmed(booking)
		}
		return booking, nil
	}
	queue := s.waitlists[seatClass]
	if len(queue) >= s.waitlistLimit {
		for _, obs := range s.observers {
			obs.OnBookingCancelled(booking)
		}
		return nil, &SeatClassFullException{message: "No " + seatClass.String() + " seat or waitlist slot available"}
	}
	booking.SetStatus("WAITLISTED")
	s.bookings[bookingID] = booking
	s.waitlists[seatClass] = append(queue, booking)
	for _, obs := range s.observers {
		obs.OnBookingWaitlisted(booking)
	}
	return booking, nil
}

func (s *AirlineBookingService) CancelBooking(bookingID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	booking, ok := s.bookings[bookingID]
	if !ok || booking.Status() == "CANCELLED" {
		return &BookingNotFoundException{message: "Unknown or already-cancelled booking: " + bookingID}
	}
	if booking.Status() == "WAITLISTED" {
		queue := s.waitlists[booking.SeatClass()]
		for i, waiting := range queue {
			if waiting == booking {
				s.waitlists[booking.SeatClass()] = append(queue[:i], queue[i+1:]...)
				break
			}
		}
		booking.SetStatus("CANCELLED")
		for _, obs := range s.observers {
			obs.OnBookingCancelled(booking)
		}
		return nil
	}
	seat := s.seats[booking.SeatID()]
	seat.SetStatus(Available)
	booking.SetStatus("CANCELLED")
	for _, obs := range s.observers {
		obs.OnBookingCancelled(booking)
	}
	queue := s.waitlists[booking.SeatClass()]
	if len(queue) > 0 {
		promoted := queue[0]
		s.waitlists[booking.SeatClass()] = queue[1:]
		sold := s.soldCount(booking.SeatClass())
		fare := s.pricingStrategy.CalculateFare(booking.SeatClass(), sold, s.capacity[booking.SeatClass()])
		seat.SetStatus(Booked)
		promoted.SetSeatID(seat.SeatID())
		promoted.SetFare(fare)
		promoted.SetStatus("CONFIRMED")
		for _, obs := range s.observers {
			obs.OnWaitlistPromoted(promoted)
		}
	}
	return nil
}

func main() {
	service := NewAirlineBookingService(DemandBasedPricingStrategy{}, 1)
	service.AddObserver(ConsoleBookingObserver{})

	factory := NewSeatFactory()
	service.AddSeats(factory.CreateSeats(Economy, 2))
	service.AddSeats(factory.CreateSeats(Business, 1))

	b1, _ := service.BookSeat("Alice", Economy)
	service.BookSeat("Bob", Economy)
	service.BookSeat("Carol", Economy)

	service.CancelBooking(b1.BookingID())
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
        AirlineBookingService service = new AirlineBookingService(new DemandBasedPricingStrategy(), 1);
        service.AddObserver(new ConsoleBookingObserver());

        SeatFactory factory = new SeatFactory();
        service.AddSeats(factory.CreateSeats(SeatClass.ECONOMY, 2));
        service.AddSeats(factory.CreateSeats(SeatClass.BUSINESS, 1));

        Booking b1 = service.BookSeat("Alice", SeatClass.ECONOMY);
        Booking b2 = service.BookSeat("Bob", SeatClass.ECONOMY);
        Booking b3 = service.BookSeat("Carol", SeatClass.ECONOMY);

        service.CancelBooking(b1.BookingId);
    }
}

enum SeatClass
{
    ECONOMY,
    BUSINESS
}

enum SeatStatus
{
    AVAILABLE,
    BOOKED
}

class Seat
{
    public string SeatId { get; private set; }
    public SeatClass SeatClass { get; private set; }
    public SeatStatus Status { get; set; }

    public Seat(string seatId, SeatClass seatClass)
    {
        SeatId = seatId;
        SeatClass = seatClass;
        Status = SeatStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == SeatStatus.AVAILABLE;
    }
}

class SeatFactory
{
    private readonly Dictionary<string, int> counters = new Dictionary<string, int>();

    public List<Seat> CreateSeats(SeatClass seatClass, int count)
    {
        string prefix = seatClass == SeatClass.ECONOMY ? "E" : "B";
        List<Seat> created = new List<Seat>();
        for (int i = 0; i < count; i++)
        {
            int n;
            counters.TryGetValue(prefix, out n);
            n = n + 1;
            counters[prefix] = n;
            created.Add(new Seat(prefix + n, seatClass));
        }
        return created;
    }
}

interface FlightPricingStrategy
{
    double CalculateFare(SeatClass seatClass, int soldCount, int capacity);
}

class DemandBasedPricingStrategy : FlightPricingStrategy
{
    private double BaseFare(SeatClass seatClass)
    {
        return seatClass == SeatClass.ECONOMY ? 100.0 : 300.0;
    }

    public double CalculateFare(SeatClass seatClass, int soldCount, int capacity)
    {
        double baseFare = BaseFare(seatClass);
        double soldRatio = (double)soldCount / capacity;
        double multiplier;
        if (soldRatio < 0.5)
        {
            multiplier = 1.0;
        }
        else if (soldRatio < 0.8)
        {
            multiplier = 1.2;
        }
        else
        {
            multiplier = 1.5;
        }
        return baseFare * multiplier;
    }
}

class Passenger
{
    public string PassengerId { get; private set; }
    public string Name { get; private set; }

    public Passenger(string passengerId, string name)
    {
        PassengerId = passengerId;
        Name = name;
    }
}

class Booking
{
    public string BookingId { get; private set; }
    public string PassengerId { get; private set; }
    public string SeatId { get; set; }
    public SeatClass SeatClass { get; private set; }
    public double Fare { get; set; }
    public string Status { get; set; }

    public Booking(string bookingId, string passengerId, SeatClass seatClass)
    {
        BookingId = bookingId;
        PassengerId = passengerId;
        SeatClass = seatClass;
        SeatId = null;
        Fare = 0.0;
        Status = "PENDING";
    }
}

interface BookingObserver
{
    void OnBookingConfirmed(Booking booking);
    void OnBookingWaitlisted(Booking booking);
    void OnBookingCancelled(Booking booking);
    void OnWaitlistPromoted(Booking booking);
}

class ConsoleBookingObserver : BookingObserver
{
    private static string FormatFare(double fare)
    {
        string text = fare.ToString(CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0)
        {
            text += ".0";
        }
        return text;
    }

    public void OnBookingConfirmed(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " confirmed for " + booking.PassengerId + ", seat " + booking.SeatId + ", fare " + FormatFare(booking.Fare));
    }

    public void OnBookingWaitlisted(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " waitlisted for " + booking.PassengerId);
    }

    public void OnBookingCancelled(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " cancelled for " + booking.PassengerId);
    }

    public void OnWaitlistPromoted(Booking booking)
    {
        Console.WriteLine("Booking " + booking.BookingId + " promoted for " + booking.PassengerId + ", seat " + booking.SeatId + ", fare " + FormatFare(booking.Fare));
    }
}

class SeatClassFullException : Exception
{
    public SeatClassFullException(string message) : base(message)
    {
    }
}

class InvalidBookingException : Exception
{
    public InvalidBookingException(string message) : base(message)
    {
    }
}

class BookingNotFoundException : Exception
{
    public BookingNotFoundException(string message) : base(message)
    {
    }
}

class AirlineBookingService
{
    private readonly Dictionary<string, Seat> seats = new Dictionary<string, Seat>();
    private readonly Dictionary<string, Booking> bookings = new Dictionary<string, Booking>();
    private readonly Dictionary<SeatClass, List<Booking>> waitlists = new Dictionary<SeatClass, List<Booking>>();
    private readonly Dictionary<SeatClass, int> capacity = new Dictionary<SeatClass, int>();
    private readonly int waitlistLimit;
    private readonly FlightPricingStrategy pricingStrategy;
    private readonly List<BookingObserver> observers = new List<BookingObserver>();
    private readonly object padlock = new object();
    private int bookingCounter = 0;

    public AirlineBookingService(FlightPricingStrategy pricingStrategy, int waitlistLimit)
    {
        this.pricingStrategy = pricingStrategy;
        this.waitlistLimit = waitlistLimit;
        waitlists[SeatClass.ECONOMY] = new List<Booking>();
        waitlists[SeatClass.BUSINESS] = new List<Booking>();
    }

    public void AddSeats(List<Seat> newSeats)
    {
        foreach (Seat s in newSeats)
        {
            seats[s.SeatId] = s;
            int current;
            capacity.TryGetValue(s.SeatClass, out current);
            capacity[s.SeatClass] = current + 1;
        }
    }

    public void AddObserver(BookingObserver observer)
    {
        observers.Add(observer);
    }

    private int SoldCount(SeatClass seatClass)
    {
        int count = 0;
        foreach (Seat s in seats.Values)
        {
            if (s.SeatClass == seatClass && s.Status == SeatStatus.BOOKED)
            {
                count++;
            }
        }
        return count;
    }

    public Booking BookSeat(string passengerId, SeatClass seatClass)
    {
        lock (padlock)
        {
            Seat freeSeat = null;
            foreach (Seat s in seats.Values)
            {
                if (s.SeatClass == seatClass && s.IsAvailable())
                {
                    freeSeat = s;
                    break;
                }
            }
            bookingCounter++;
            string bookingId = "BK-" + bookingCounter;
            Booking booking = new Booking(bookingId, passengerId, seatClass);
            if (freeSeat != null)
            {
                int sold = SoldCount(seatClass);
                double fare = pricingStrategy.CalculateFare(seatClass, sold, capacity[seatClass]);
                freeSeat.Status = SeatStatus.BOOKED;
                booking.SeatId = freeSeat.SeatId;
                booking.Fare = fare;
                booking.Status = "CONFIRMED";
                bookings[bookingId] = booking;
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingConfirmed(booking);
                }
                return booking;
            }
            List<Booking> queue = waitlists[seatClass];
            if (queue.Count >= waitlistLimit)
            {
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingCancelled(booking);
                }
                throw new SeatClassFullException("No " + seatClass + " seat or waitlist slot available");
            }
            booking.Status = "WAITLISTED";
            bookings[bookingId] = booking;
            queue.Add(booking);
            foreach (BookingObserver obs in observers)
            {
                obs.OnBookingWaitlisted(booking);
            }
            return booking;
        }
    }

    public void CancelBooking(string bookingId)
    {
        lock (padlock)
        {
            Booking booking;
            if (!bookings.TryGetValue(bookingId, out booking) || booking.Status == "CANCELLED")
            {
                throw new BookingNotFoundException("Unknown or already-cancelled booking: " + bookingId);
            }
            if (booking.Status == "WAITLISTED")
            {
                waitlists[booking.SeatClass].Remove(booking);
                booking.Status = "CANCELLED";
                foreach (BookingObserver obs in observers)
                {
                    obs.OnBookingCancelled(booking);
                }
                return;
            }
            Seat seat = seats[booking.SeatId];
            seat.Status = SeatStatus.AVAILABLE;
            booking.Status = "CANCELLED";
            foreach (BookingObserver obs in observers)
            {
                obs.OnBookingCancelled(booking);
            }
            List<Booking> queue = waitlists[booking.SeatClass];
            if (queue.Count > 0)
            {
                Booking promoted = queue[0];
                queue.RemoveAt(0);
                int sold = SoldCount(booking.SeatClass);
                double fare = pricingStrategy.CalculateFare(booking.SeatClass, sold, capacity[booking.SeatClass]);
                seat.Status = SeatStatus.BOOKED;
                promoted.SeatId = seat.SeatId;
                promoted.Fare = fare;
                promoted.Status = "CONFIRMED";
                foreach (BookingObserver obs in observers)
                {
                    obs.OnWaitlistPromoted(promoted);
                }
            }
        }
    }
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/airline/
  Seat.java
  SeatClass.java
  SeatStatus.java
  SeatFactory.java
  FlightPricingStrategy.java
  DemandBasedPricingStrategy.java
  Passenger.java
  Booking.java
  BookingObserver.java
  ConsoleBookingObserver.java
  AirlineBookingService.java
  exceptions/
    SeatClassFullException.java
    InvalidBookingException.java
    BookingNotFoundException.java
  Main.java
```

**python**

```python
airline/
  __init__.py
  seat.py
  seat_factory.py
  pricing_strategy.py
  passenger.py
  booking.py
  booking_observer.py
  exceptions.py
  airline_booking_service.py
  main.py
```

**cpp**

```cpp
airline/
  include/
    Seat.h
    SeatFactory.h
    FlightPricingStrategy.h
    Passenger.h
    Booking.h
    BookingObserver.h
    Exceptions.h
    AirlineBookingService.h
  src/
    SeatFactory.cpp
    DemandBasedPricingStrategy.cpp
    AirlineBookingService.cpp
    main.cpp
```

**csharp**

```csharp
airline/
  Seat.cs
  SeatFactory.cs
  PricingStrategy.cs
  Passenger.cs
  Booking.cs
  BookingObserver.cs
  Exceptions.cs
  AirlineBookingService.cs
  Program.cs
```

**go**

```go
airline/
  seat.go
  seat_factory.go
  pricing_strategy.go
  passenger.go
  booking.go
  booking_observer.go
  exceptions.go
  airline_booking_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/airline/
              Seat.java
              SeatClass.java
              SeatStatus.java
              SeatFactory.java
              FlightPricingStrategy.java
              DemandBasedPricingStrategy.java
              Passenger.java
              Booking.java
              BookingObserver.java
              ConsoleBookingObserver.java
              AirlineBookingService.java
              exceptions/
                SeatClassFullException.java
                InvalidBookingException.java
                BookingNotFoundException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why compute the fare at booking time instead of storing a fixed per-seat price? Because demand-based pricing needs the current sold ratio, which only exists at the moment of the booking attempt.
- Why does a promoted waitlist passenger get a freshly computed fare rather than the fare quoted when they joined the waitlist? Because no fare was ever quoted at waitlist time in this design, only a queue position; quoting a fare then honoring it later is a reasonable alternative worth discussing.
- How would you support passenger-chosen exact seats? Add an overload that takes a specific seatId and checks only that seat, falling back to the class-based logic if not specified.

---

## Trade-offs & Alternative Designs

- **First-available seat assignment vs passenger choice:** first-available is simpler and faster to book, at the cost of not letting passengers pick window or aisle; a production system would layer choice on top.
- **Demand-tier pricing vs continuous pricing curve:** discrete tiers are easy to reason about and test, while a continuous formula (e.g., exponential in sold ratio) would price more smoothly but is harder to explain to customers.
- **In-memory synchronized lock vs database transaction:** in-memory is fine for a single-process demo; a distributed deployment would need a database-level unique constraint or distributed lock on seat assignment.

---

## Production Considerations & Best Practices

- Persist seats, bookings, and waitlists in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit booking/waitlist/cancellation events to a message queue so downstream systems (payments, notifications, analytics) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to bookSeat so retried network requests cannot create duplicate bookings.
- Expose metrics on sold ratio per class per flight to guide dynamic pricing tuning and overbooking limits.
