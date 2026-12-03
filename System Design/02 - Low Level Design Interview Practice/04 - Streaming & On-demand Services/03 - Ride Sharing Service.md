# Ride Sharing Service

*Low Level Design Interview Practice › Streaming & On-demand Services*

Difficulty: **N/A** · Asked: **High** · Companies: Uber, Ola, Lyft · Full Access

Source: https://algorithmxlr8.io/lld-problems/ride-sharing-service

## Content

## 1. Problem Statement

Design the core matching engine behind a **ride-sharing service** (the kind that powers Uber Pool or Lyft Shared style carpooling). The distinguishing challenge is **detour-constrained ride pooling**: when a rider requests a shared ride, the system should try to fit them into a driver who already has a passenger, but only if doing so adds an **acceptable detour** to that driver's existing trip, rather than simply matching to whichever driver happens to be nearest.- **Actors:** Rider (requests a solo or pooled ride), RideDispatchService (the core orchestrator).
- **Scope:** driver capacity, detour-constrained pooling for shared rides, solo matching, and fare calculation with a pooled discount.

The distinguishing mechanic is a real route-insertion heuristic: a new rider joins an in-progress driver only if the extra distance their pickup and dropoff would add, compared to that driver's original route, stays within a fixed detour tolerance.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Request a solo ride:** match to the nearest driver who currently has no other riders.
- **Request a pooled ride:** try to insert the rider into an already-occupied driver's route within an acceptable detour, falling back to the nearest empty driver if no pooling opportunity qualifies.
- **Complete a ride:** free up the driver's occupied seat for future matching.
- **Calculate fare:** price a ride from a base fare plus a per-distance rate, discounted if the ride ended up shared with another rider.
- **Reject unreasonable manual pooling:** a direct pooling request that would exceed the detour limit must be rejected.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/ride-sharing-service/1784925632198-387033228.png)

- **Scalability:** supporting thousands of concurrent riders and drivers must not require touching existing matching logic.
- **Extensibility:** a new matching algorithm (multi-stop pooling, surge-aware matching) should plug in without rewriting the service.
- **Maintainability:** matching rules, notification, and id creation are isolated in their own classes.
- **Performance:** evaluating candidate drivers for a new ride request is proportional to the number of tracked drivers.
- **Thread safety:** two riders attempting to pool onto the same driver concurrently must never both slip past that driver's capacity check.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should the detour limit be a fixed distance, a percentage of the original trip length, or a maximum added time?
- Can more than two riders share a single pooled ride, or is pooling capped at two?
- Should a rider be able to opt out of pooling mid-trip if the detour becomes uncomfortable?
- Is real road-network distance required, or is straight-line distance an acceptable simplification?
- Should surge pricing be layered on top of the base fare and per-distance rate?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Distance is computed as straight-line Euclidean distance on a flat coordinate plane, a simplification versus real road-network routing.
- Pooling is capped at two riders per driver in this design, a reasonable starting point that keeps the route-insertion math tractable.
- A driver's active route, once they have picked up their first pooled rider, is represented by that first rider's pickup and dropoff points, the reference segment any further pooling insertion is measured against.
- Fare is calculated at ride completion rather than at match time, so a rider who was picked up before a pool partner joined still receives the pooled discount, since the discount reflects the trip's actual final shared status.
- A rider cannot opt out of pooling mid-trip in this design, that is noted as a follow-up.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/ride-sharing-service/1784925633814-415385447.png)

- **Driver:** a courier with a location, a capacity, and the active route of whichever rider they picked up first.
- **Ride:** one rider's trip request, tracking pickup, dropoff, type, and lifecycle status.
- **Rider:** the person requesting a ride, identified within this design simply by name.
- **Fare:** the computed price for one ride, including any pooled discount.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/ride-sharing-service/1784925635243-497855599.png)

- **Driver to Ride** is one-to-many, bounded by the driver's capacity at any given moment.
- **Ride to Rider** is many-to-one, a rider can place many ride requests over time.
- **Ride to Fare** is a derived, on-demand relationship computed when calculateFare is called.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/ride-sharing-service/1784925648302-593476294.png)

---

## 9. Design Patterns Used

Three patterns keep matching rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Matching Rules)

**Why needed:** a solo ride and a pooled ride fundamentally disagree on which drivers even qualify, empty-only versus detour-constrained sharing, and that decision genuinely varies per ride request.

![](../images/ride-sharing-service/1784925636895-547381830.png)

**Why it is the best fit:** a future multi-stop or surge-aware matching algorithm is a new strategy implementation, with zero changes to the core assignment logic in RideDispatchService. **What it solves:** it isolates ride-type-specific matching rules from the shared, stable assignment and lifecycle-tracking algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a ride being matched, a match failing, or a ride completing are all events a real ride-sharing app would want to react to (rider notifications, driver apps, analytics).

![](../images/ride-sharing-service/1784925638346-626421848.png)

**Why it is the best fit:** RideDispatchService does not need to know who is listening. **What it solves:** it decouples the core matching workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** ride id generation should not be scattered across calling code.

![](../images/ride-sharing-service/1784925639792-223837147.png)

**Why it is the best fit:** every ride is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Driver:** attributes driverId, locationX, locationY, capacity, currentRiders, activePickupX/Y, activeDropoffX/Y; responsibility: track one courier's occupancy and current route reference segment.
- **Ride:** attributes rideId, riderName, pickupX/Y, dropoffX/Y, type, assignedDriverId, status; responsibility: represent one rider's trip through its lifecycle.
- **RideDispatchService:** the orchestrator; responsibility: match rides, enforce detour and capacity limits, calculate fares, and track lifecycle transitions.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/ride-sharing-service/1784925641179-211774192.png)

- **MatchingStrategy:** findDriver(ride, drivers): abstracts away exactly how a driver is selected for a ride request.
- **RideObserver:** onRideMatched / onMatchFailed / onRideCompleted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **fresh assignment to an empty driver**, a **successful pooled match within the detour limit**, and a **manual pooling attempt rejected for exceeding the detour limit**.

### 12.1 Fresh Assignment

![](../images/ride-sharing-service/1784925650239-333075240.png)

### 12.2 Successful Pooled Match

![](../images/ride-sharing-service/1784925651917-362075164.png)

### 12.3 Manual Pooling Rejected

![](../images/ride-sharing-service/1784925653349-848330714.png)

---

## 13. Important Workflows

The **pooled-matching workflow**, alongside its fallback and failure branches, looks like this:

![](../images/ride-sharing-service/1784925642800-787432048.png)

- **Happy path, fresh:** request a pooled ride → no occupied driver qualifies → the nearest empty driver is assigned, becoming this driver's reference route.
- **Happy path, pooled:** request a pooled ride → an occupied driver's insertion detour stays within the limit → the rider joins that driver alongside the existing rider.
- **Failure path:** request a ride → no occupied driver qualifies for pooling and no empty driver exists → the match fails.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **requestRide(riderName, pickupX, pickupY, dropoffX, dropoffY, type):** matches a new ride request using the strategy appropriate to its type.
- **poolManually(rideId, driverId):** directly attempts to pool a ride onto a specific driver, still detour-checked.
- **calculateFare(rideId):** computes the price for a ride, applying the pooled discount if applicable at call time.
- **completeRide(rideId):** transitions a matched ride to completed, freeing its driver's occupied seat.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/ride-sharing-service/1784925645242-218012307.png)

- **NoDriverAvailableException:** neither a qualifying pooled driver nor an empty driver exists.
- **InvalidRideStateException:** completeRide is called on a ride that was never matched.
- **DetourLimitExceededException:** a manual pooling request would add more detour than the configured limit allows.

---

## 16. Concurrency Considerations

The **critical race** is two riders attempting to pool onto the same driver at nearly the same moment.

![](../images/ride-sharing-service/1784925646681-360172109.png)

Synchronizing the check-then-increment step per driver ensures two concurrent pooling attempts can never both read an occupancy just below capacity and both proceed, which would otherwise let a driver exceed their seat capacity.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new matching algorithm (multi-stop pooling beyond two riders, surge-aware matching) is a new MatchingStrategy implementation.
- A new notification channel (rider push notification, driver app alert) is a new RideObserver implementation.
- Mid-trip pooling opt-out can be added as a new lifecycle transition without touching the matching algorithm itself.
- Real road-network distance can replace the straight-line calculation by swapping the distance helper, without touching the matching or fare logic that consumes it.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Driver tracks occupancy and route reference, MatchingStrategy decides driver selection, RideObserver reacts to events, each for one reason to change.
- **Open/Closed:** new matching algorithms or notification behavior extends via new classes, not edits to RideDispatchService.
- **Liskov Substitution:** any MatchingStrategy or RideObserver implementation can replace another without breaking the service.
- **Interface Segregation:** RideObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** RideDispatchService depends on the MatchingStrategy and RideObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A driver exactly at their capacity limit is correctly excluded from further pooling, not just drivers already over it.
- A solo ride request never considers an occupied driver at all, even one whose detour would technically qualify, since SOLO explicitly opts out of sharing by design.
- Completing a ride correctly frees exactly one seat, allowing a driver who dropped one rider off to immediately be eligible again as either an empty driver or still-occupied pooling candidate depending on remaining riders.
- A pooled request when zero drivers are registered at all fails the same way as when every driver is full or detour-ineligible, both reported as NoDriverAvailableException.

---

## 20. Complexity Analysis

- **requestRide:** O(d) where d is the number of registered drivers, scanned to evaluate pooling eligibility and, if needed, the nearest empty driver.
- **completeRide / calculateFare:** O(1).
- **Space:** O(drivers + rides) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/ride-sharing-service/1784925654798-775947721.png)

- An index on Driver(currentRiders, capacity) speeds up scanning for drivers with spare seats.
- Ride stores driverId as a foreign key, capturing the full assignment relationship for one trip.

---

## 22. Improvements & Follow-Up Questions

- Move from straight-line distance to real road-network travel time for both matching and detour calculation.
- Support pooling beyond two riders with a full multi-stop route representation.
- Add mid-trip pooling opt-out with an automatic fare recalculation.
- In a distributed deployment, shard driver tracking by geographic region rather than scanning every driver for every ride request.

---

## Complete Code Implementation

RideType, RideStatus, Driver, Ride, and RideIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        RideIdFactory factory = new RideIdFactory();
        Driver driver = new Driver("D1", 0.0, 0.0, 2);
        Ride first = new Ride(factory.nextRideId(), "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED);
        Ride second = new Ride(factory.nextRideId(), "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED);
        System.out.println("Driver " + driver.getDriverId() + " empty: " + driver.isEmpty() + ", spare seat: " + driver.hasSpareSeat());

        driver.assignFresh(first.getPickupX(), first.getPickupY(), first.getDropoffX(), first.getDropoffY());
        first.setAssignedDriverId(driver.getDriverId());
        first.setStatus(RideStatus.MATCHED);
        System.out.println("Ride " + first.getRideId() + " for " + first.getRiderName() + " is " + first.getStatus() + " with " + first.getAssignedDriverId());

        driver.addPooledRider();
        second.setAssignedDriverId(driver.getDriverId());
        second.setStatus(RideStatus.MATCHED);
        System.out.println("Ride " + second.getRideId() + " for " + second.getRiderName() + " is " + second.getType() + " and " + second.getStatus() + " with " + second.getAssignedDriverId());
        System.out.println("Driver riders now " + driver.getCurrentRiders() + " of " + driver.getCapacity() + ", spare seat: " + driver.hasSpareSeat());

        driver.removeRider();
        first.setStatus(RideStatus.COMPLETED);
        System.out.println("Ride " + first.getRideId() + " is " + first.getStatus() + ", driver riders now " + driver.getCurrentRiders());
    }
}

// Whether a ride is willing to share a driver with another rider.
enum RideType { SOLO, POOLED }

// Lifecycle status of a single ride.
enum RideStatus { REQUESTED, MATCHED, COMPLETED }

// A courier with a location, a capacity, and the active route of whoever they picked up first.
class Driver {
    private final String driverId;   // unique id
    private final double locationX;    // base x coordinate
    private final double locationY;      // base y coordinate
    private final int capacity;            // max concurrent riders this driver can carry
    private int currentRiders;               // riders currently on board
    private double activePickupX;              // reference route: first rider's pickup x
    private double activePickupY;                 // reference route: first rider's pickup y
    private double activeDropoffX;                   // reference route: first rider's dropoff x
    private double activeDropoffY;                       // reference route: first rider's dropoff y

    public Driver(String driverId, double locationX, double locationY, int capacity) {
        this.driverId = driverId; // store id
        this.locationX = locationX; // store base x
        this.locationY = locationY;   // store base y
        this.capacity = capacity;       // store capacity
        this.currentRiders = 0;           // starts empty
    }

    public String getDriverId() { return driverId; }             // id getter
    public double getLocationX() { return locationX; }              // base x getter
    public double getLocationY() { return locationY; }                 // base y getter
    public int getCapacity() { return capacity; }                        // capacity getter
    public int getCurrentRiders() { return currentRiders; }                 // rider count getter
    public boolean isEmpty() { return currentRiders == 0; }                    // true if carrying nobody
    public boolean hasSpareSeat() { return currentRiders < capacity; }            // true if room for one more
    public double getActivePickupX() { return activePickupX; }                       // reference pickup x getter
    public double getActivePickupY() { return activePickupY; }                          // reference pickup y getter
    public double getActiveDropoffX() { return activeDropoffX; }                           // reference dropoff x getter
    public double getActiveDropoffY() { return activeDropoffY; }                              // reference dropoff y getter

    public void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        this.activePickupX = pickupX;     // this becomes the reference route's pickup
        this.activePickupY = pickupY;       // ...
        this.activeDropoffX = dropoffX;       // and its dropoff
        this.activeDropoffY = dropoffY;         // ...
        this.currentRiders = 1;                   // now carrying one rider
    }

    public void addPooledRider() { currentRiders++; } // a second rider joins the existing reference route
    public void removeRider() { currentRiders--; }       // a rider's trip completes, freeing a seat
}

// One rider's trip request, tracked through its lifecycle.
class Ride {
    private final String rideId;         // unique id, e.g. RIDE1
    private final String riderName;        // who requested it
    private final double pickupX;             // pickup x coordinate
    private final double pickupY;                // pickup y coordinate
    private final double dropoffX;                  // dropoff x coordinate
    private final double dropoffY;                     // dropoff y coordinate
    private final RideType type;                          // solo or pooled
    private String assignedDriverId;                         // which driver is carrying it, if any
    private RideStatus status;                                 // current lifecycle state

    public Ride(String rideId, String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type) {
        this.rideId = rideId;               // store id
        this.riderName = riderName;           // store rider
        this.pickupX = pickupX;                 // store pickup x
        this.pickupY = pickupY;                    // store pickup y
        this.dropoffX = dropoffX;                     // store dropoff x
        this.dropoffY = dropoffY;                        // store dropoff y
        this.type = type;                                  // store type
        this.status = RideStatus.REQUESTED;                    // starts requested, unmatched
    }

    public String getRideId() { return rideId; }                            // id getter
    public String getRiderName() { return riderName; }                         // rider getter
    public double getPickupX() { return pickupX; }                               // pickup x getter
    public double getPickupY() { return pickupY; }                                  // pickup y getter
    public double getDropoffX() { return dropoffX; }                                   // dropoff x getter
    public double getDropoffY() { return dropoffY; }                                      // dropoff y getter
    public RideType getType() { return type; }                                              // type getter
    public String getAssignedDriverId() { return assignedDriverId; }                           // assigned driver getter
    public void setAssignedDriverId(String driverId) { this.assignedDriverId = driverId; }        // assign a driver
    public RideStatus getStatus() { return status; }                                                 // status getter
    public void setStatus(RideStatus status) { this.status = status; }                                  // status setter
}

// Creates sequential, correctly-prefixed ids for rides.
class RideIdFactory {
    private int rideCounter = 0; // running id counter

    public String nextRideId() {
        rideCounter++;                // bump id counter
        return "RIDE" + rideCounter;    // e.g. RIDE1
    }
}
```

**python**

```python
from enum import Enum

# Whether a ride is willing to share a driver with another rider.
class RideType(Enum):
    SOLO = "SOLO"
    POOLED = "POOLED"

# Lifecycle status of a single ride.
class RideStatus(Enum):
    REQUESTED = "REQUESTED"
    MATCHED = "MATCHED"
    COMPLETED = "COMPLETED"

# A courier with a location, a capacity, and the active route of whoever they picked up first.
class Driver:
    def __init__(self, driver_id, location_x, location_y, capacity):
        self.driver_id = driver_id      # unique id
        self.location_x = location_x      # base x coordinate
        self.location_y = location_y        # base y coordinate
        self.capacity = capacity              # max concurrent riders this driver can carry
        self.current_riders = 0                 # starts empty
        self.active_pickup_x = 0.0                 # reference route: first rider's pickup x
        self.active_pickup_y = 0.0                    # reference route: first rider's pickup y
        self.active_dropoff_x = 0.0                      # reference route: first rider's dropoff x
        self.active_dropoff_y = 0.0                         # reference route: first rider's dropoff y

    def is_empty(self):
        return self.current_riders == 0  # true if carrying nobody

    def has_spare_seat(self):
        return self.current_riders < self.capacity  # true if room for one more

    def assign_fresh(self, pickup_x, pickup_y, dropoff_x, dropoff_y):
        self.active_pickup_x = pickup_x      # this becomes the reference route's pickup
        self.active_pickup_y = pickup_y        # ...
        self.active_dropoff_x = dropoff_x        # and its dropoff
        self.active_dropoff_y = dropoff_y          # ...
        self.current_riders = 1                      # now carrying one rider

    def add_pooled_rider(self):
        self.current_riders += 1  # a second rider joins the existing reference route

    def remove_rider(self):
        self.current_riders -= 1  # a rider's trip completes, freeing a seat

# One rider's trip request, tracked through its lifecycle.
class Ride:
    def __init__(self, ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type):
        self.ride_id = ride_id            # unique id, e.g. RIDE1
        self.rider_name = rider_name        # who requested it
        self.pickup_x = pickup_x              # pickup x coordinate
        self.pickup_y = pickup_y                # pickup y coordinate
        self.dropoff_x = dropoff_x                # dropoff x coordinate
        self.dropoff_y = dropoff_y                  # dropoff y coordinate
        self.type = ride_type                          # solo or pooled
        self.assigned_driver_id = None                    # which driver is carrying it, if any
        self.status = RideStatus.REQUESTED                   # starts requested, unmatched

# Creates sequential, correctly-prefixed ids for rides.
class RideIdFactory:
    def __init__(self):
        self.ride_counter = 0  # running id counter

    def next_ride_id(self):
        self.ride_counter += 1  # bump id counter
        return f"RIDE{self.ride_counter}"  # e.g. RIDE1

def flag(value):
    return "true" if value else "false"

def main():
    factory = RideIdFactory()
    driver = Driver("D1", 0.0, 0.0, 2)
    first = Ride(factory.next_ride_id(), "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED)
    second = Ride(factory.next_ride_id(), "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED)
    print(f"Driver {driver.driver_id} empty: {flag(driver.is_empty())}, spare seat: {flag(driver.has_spare_seat())}")

    driver.assign_fresh(first.pickup_x, first.pickup_y, first.dropoff_x, first.dropoff_y)
    first.assigned_driver_id = driver.driver_id
    first.status = RideStatus.MATCHED
    print(f"Ride {first.ride_id} for {first.rider_name} is {first.status.value} with {first.assigned_driver_id}")

    driver.add_pooled_rider()
    second.assigned_driver_id = driver.driver_id
    second.status = RideStatus.MATCHED
    print(f"Ride {second.ride_id} for {second.rider_name} is {second.type.value} and {second.status.value} with {second.assigned_driver_id}")
    print(f"Driver riders now {driver.current_riders} of {driver.capacity}, spare seat: {flag(driver.has_spare_seat())}")

    driver.remove_rider()
    first.status = RideStatus.COMPLETED
    print(f"Ride {first.ride_id} is {first.status.value}, driver riders now {driver.current_riders}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Whether a ride is willing to share a driver with another rider.
enum class RideType { SOLO, POOLED };

// Lifecycle status of a single ride.
enum class RideStatus { REQUESTED, MATCHED, COMPLETED };

// A courier with a location, a capacity, and the active route of whoever they picked up first.
class Driver {
public:
    string driverId;        // unique id
    double locationX;          // base x coordinate
    double locationY;             // base y coordinate
    int capacity;                    // max concurrent riders this driver can carry
    int currentRiders;                  // riders currently on board
    double activePickupX;                  // reference route: first rider's pickup x
    double activePickupY;                     // reference route: first rider's pickup y
    double activeDropoffX;                       // reference route: first rider's dropoff x
    double activeDropoffY;                          // reference route: first rider's dropoff y

    Driver() : locationX(0.0), locationY(0.0), capacity(0), currentRiders(0),
               activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}
    Driver(string id, double x, double y, int cap)
        : driverId(id), locationX(x), locationY(y), capacity(cap), currentRiders(0),
          activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}
    // constructor stores id, base location, and capacity, starting empty

    bool isEmpty() { return currentRiders == 0; }              // true if carrying nobody
    bool hasSpareSeat() { return currentRiders < capacity; }      // true if room for one more

    void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        activePickupX = pickupX;     // this becomes the reference route's pickup
        activePickupY = pickupY;       // ...
        activeDropoffX = dropoffX;       // and its dropoff
        activeDropoffY = dropoffY;          // ...
        currentRiders = 1;                     // now carrying one rider
    }

    void addPooledRider() { currentRiders++; } // a second rider joins the existing reference route
    void removeRider() { currentRiders--; }       // a rider's trip completes, freeing a seat
};

// One rider's trip request, tracked through its lifecycle.
class Ride {
public:
    string rideId;              // unique id, e.g. RIDE1
    string riderName;              // who requested it
    double pickupX;                   // pickup x coordinate
    double pickupY;                      // pickup y coordinate
    double dropoffX;                        // dropoff x coordinate
    double dropoffY;                           // dropoff y coordinate
    RideType type;                                // solo or pooled
    string assignedDriverId;                         // which driver is carrying it, if any
    RideStatus status;                                  // current lifecycle state

    Ride() : pickupX(0.0), pickupY(0.0), dropoffX(0.0), dropoffY(0.0), type(RideType::SOLO), status(RideStatus::REQUESTED) {}
    Ride(string id, string rider, double pX, double pY, double dX, double dY, RideType t)
        : rideId(id), riderName(rider), pickupX(pX), pickupY(pY), dropoffX(dX), dropoffY(dY), type(t), status(RideStatus::REQUESTED) {}
    // constructor stores every field and starts the ride as REQUESTED
};

// Creates sequential, correctly-prefixed ids for rides.
class RideIdFactory {
    int rideCounter = 0; // running id counter

public:
    string nextRideId() {
        rideCounter++;                    // bump id counter
        return "RIDE" + to_string(rideCounter); // e.g. RIDE1
    }
};

string rideTypeName(RideType type) {
    return type == RideType::SOLO ? "SOLO" : "POOLED";
}

string rideStatusName(RideStatus status) {
    if (status == RideStatus::REQUESTED) return "REQUESTED";
    if (status == RideStatus::MATCHED) return "MATCHED";
    return "COMPLETED";
}

int main() {
    cout << boolalpha;
    RideIdFactory factory;
    Driver driver("D1", 0.0, 0.0, 2);
    Ride first(factory.nextRideId(), "Alice", 1.0, 1.0, 3.0, 3.0, RideType::POOLED);
    Ride second(factory.nextRideId(), "Bob", 2.0, 2.0, 4.0, 2.0, RideType::POOLED);
    cout << "Driver " << driver.driverId << " empty: " << driver.isEmpty() << ", spare seat: " << driver.hasSpareSeat() << endl;

    driver.assignFresh(first.pickupX, first.pickupY, first.dropoffX, first.dropoffY);
    first.assignedDriverId = driver.driverId;
    first.status = RideStatus::MATCHED;
    cout << "Ride " << first.rideId << " for " << first.riderName << " is " << rideStatusName(first.status) << " with " << first.assignedDriverId << endl;

    driver.addPooledRider();
    second.assignedDriverId = driver.driverId;
    second.status = RideStatus::MATCHED;
    cout << "Ride " << second.rideId << " for " << second.riderName << " is " << rideTypeName(second.type) << " and " << rideStatusName(second.status) << " with " << second.assignedDriverId << endl;
    cout << "Driver riders now " << driver.currentRiders << " of " << driver.capacity << ", spare seat: " << driver.hasSpareSeat() << endl;

    driver.removeRider();
    first.status = RideStatus::COMPLETED;
    cout << "Ride " << first.rideId << " is " << rideStatusName(first.status) << ", driver riders now " << driver.currentRiders << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
)

type RideType string

const (
	Solo   RideType = "SOLO"
	Pooled RideType = "POOLED"
)

type RideStatus string

const (
	Requested RideStatus = "REQUESTED"
	Matched   RideStatus = "MATCHED"
	Completed RideStatus = "COMPLETED"
)

type Driver struct {
	driverID       string
	locationX      float64
	locationY      float64
	capacity       int
	currentRiders  int
	activePickupX  float64
	activePickupY  float64
	activeDropoffX float64
	activeDropoffY float64
}

func NewDriver(driverID string, locationX, locationY float64, capacity int) *Driver {
	return &Driver{driverID: driverID, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (d *Driver) DriverID() string        { return d.driverID }
func (d *Driver) LocationX() float64      { return d.locationX }
func (d *Driver) LocationY() float64      { return d.locationY }
func (d *Driver) Capacity() int           { return d.capacity }
func (d *Driver) CurrentRiders() int      { return d.currentRiders }
func (d *Driver) IsEmpty() bool           { return d.currentRiders == 0 }
func (d *Driver) HasSpareSeat() bool      { return d.currentRiders < d.capacity }
func (d *Driver) ActivePickupX() float64  { return d.activePickupX }
func (d *Driver) ActivePickupY() float64  { return d.activePickupY }
func (d *Driver) ActiveDropoffX() float64 { return d.activeDropoffX }
func (d *Driver) ActiveDropoffY() float64 { return d.activeDropoffY }

func (d *Driver) AssignFresh(pickupX, pickupY, dropoffX, dropoffY float64) {
	d.activePickupX = pickupX
	d.activePickupY = pickupY
	d.activeDropoffX = dropoffX
	d.activeDropoffY = dropoffY
	d.currentRiders = 1
}

func (d *Driver) AddPooledRider() { d.currentRiders++ }
func (d *Driver) RemoveRider()    { d.currentRiders-- }

type Ride struct {
	rideID           string
	riderName        string
	pickupX          float64
	pickupY          float64
	dropoffX         float64
	dropoffY         float64
	rideType         RideType
	assignedDriverID string
	status           RideStatus
}

func NewRide(rideID, riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType) *Ride {
	return &Ride{rideID: rideID, riderName: riderName, pickupX: pickupX, pickupY: pickupY, dropoffX: dropoffX, dropoffY: dropoffY, rideType: rideType, status: Requested}
}

func (r *Ride) RideID() string                      { return r.rideID }
func (r *Ride) RiderName() string                   { return r.riderName }
func (r *Ride) PickupX() float64                    { return r.pickupX }
func (r *Ride) PickupY() float64                    { return r.pickupY }
func (r *Ride) DropoffX() float64                   { return r.dropoffX }
func (r *Ride) DropoffY() float64                   { return r.dropoffY }
func (r *Ride) Type() RideType                      { return r.rideType }
func (r *Ride) AssignedDriverID() string            { return r.assignedDriverID }
func (r *Ride) SetAssignedDriverID(driverID string) { r.assignedDriverID = driverID }
func (r *Ride) Status() RideStatus                  { return r.status }
func (r *Ride) SetStatus(status RideStatus)         { r.status = status }

type RideIDFactory struct {
	rideCounter int
}

func (f *RideIDFactory) NextRideID() string {
	f.rideCounter++
	return fmt.Sprintf("RIDE%d", f.rideCounter)
}

func main() {
	factory := &RideIDFactory{}
	driver := NewDriver("D1", 0.0, 0.0, 2)
	first := NewRide(factory.NextRideID(), "Alice", 1.0, 1.0, 3.0, 3.0, Pooled)
	second := NewRide(factory.NextRideID(), "Bob", 2.0, 2.0, 4.0, 2.0, Pooled)
	fmt.Printf("Driver %s empty: %t, spare seat: %t\n", driver.DriverID(), driver.IsEmpty(), driver.HasSpareSeat())

	driver.AssignFresh(first.PickupX(), first.PickupY(), first.DropoffX(), first.DropoffY())
	first.SetAssignedDriverID(driver.DriverID())
	first.SetStatus(Matched)
	fmt.Printf("Ride %s for %s is %s with %s\n", first.RideID(), first.RiderName(), first.Status(), first.AssignedDriverID())

	driver.AddPooledRider()
	second.SetAssignedDriverID(driver.DriverID())
	second.SetStatus(Matched)
	fmt.Printf("Ride %s for %s is %s and %s with %s\n", second.RideID(), second.RiderName(), second.Type(), second.Status(), second.AssignedDriverID())
	fmt.Printf("Driver riders now %d of %d, spare seat: %t\n", driver.CurrentRiders(), driver.Capacity(), driver.HasSpareSeat())

	driver.RemoveRider()
	first.SetStatus(Completed)
	fmt.Printf("Ride %s is %s, driver riders now %d\n", first.RideID(), first.Status(), driver.CurrentRiders())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static string Flag(bool value)
    {
        return value ? "true" : "false";
    }

    public static void Main(string[] args)
    {
        RideIdFactory factory = new RideIdFactory();
        Driver driver = new Driver("D1", 0.0, 0.0, 2);
        Ride first = new Ride(factory.NextRideId(), "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED);
        Ride second = new Ride(factory.NextRideId(), "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED);
        Console.WriteLine("Driver " + driver.DriverId + " empty: " + Flag(driver.IsEmpty()) + ", spare seat: " + Flag(driver.HasSpareSeat()));

        driver.AssignFresh(first.PickupX, first.PickupY, first.DropoffX, first.DropoffY);
        first.AssignedDriverId = driver.DriverId;
        first.Status = RideStatus.MATCHED;
        Console.WriteLine("Ride " + first.RideId + " for " + first.RiderName + " is " + first.Status + " with " + first.AssignedDriverId);

        driver.AddPooledRider();
        second.AssignedDriverId = driver.DriverId;
        second.Status = RideStatus.MATCHED;
        Console.WriteLine("Ride " + second.RideId + " for " + second.RiderName + " is " + second.Type + " and " + second.Status + " with " + second.AssignedDriverId);
        Console.WriteLine("Driver riders now " + driver.CurrentRiders + " of " + driver.Capacity + ", spare seat: " + Flag(driver.HasSpareSeat()));

        driver.RemoveRider();
        first.Status = RideStatus.COMPLETED;
        Console.WriteLine("Ride " + first.RideId + " is " + first.Status + ", driver riders now " + driver.CurrentRiders);
    }
}

enum RideType { SOLO, POOLED }

enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver
{
    public string DriverId { get; private set; }
    public double LocationX { get; private set; }
    public double LocationY { get; private set; }
    public int Capacity { get; private set; }
    public int CurrentRiders { get; private set; }
    public double ActivePickupX { get; private set; }
    public double ActivePickupY { get; private set; }
    public double ActiveDropoffX { get; private set; }
    public double ActiveDropoffY { get; private set; }

    public Driver(string driverId, double locationX, double locationY, int capacity)
    {
        DriverId = driverId;
        LocationX = locationX;
        LocationY = locationY;
        Capacity = capacity;
        CurrentRiders = 0;
    }

    public bool IsEmpty() { return CurrentRiders == 0; }
    public bool HasSpareSeat() { return CurrentRiders < Capacity; }

    public void AssignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY)
    {
        ActivePickupX = pickupX;
        ActivePickupY = pickupY;
        ActiveDropoffX = dropoffX;
        ActiveDropoffY = dropoffY;
        CurrentRiders = 1;
    }

    public void AddPooledRider() { CurrentRiders++; }
    public void RemoveRider() { CurrentRiders--; }
}

class Ride
{
    public string RideId { get; private set; }
    public string RiderName { get; private set; }
    public double PickupX { get; private set; }
    public double PickupY { get; private set; }
    public double DropoffX { get; private set; }
    public double DropoffY { get; private set; }
    public RideType Type { get; private set; }
    public string AssignedDriverId { get; set; }
    public RideStatus Status { get; set; }

    public Ride(string rideId, string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type)
    {
        RideId = rideId;
        RiderName = riderName;
        PickupX = pickupX;
        PickupY = pickupY;
        DropoffX = dropoffX;
        DropoffY = dropoffY;
        Type = type;
        Status = RideStatus.REQUESTED;
    }
}

class RideIdFactory
{
    private int rideCounter = 0;

    public string NextRideId()
    {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

```

MatchingStrategy, DirectMatchingStrategy, PooledMatchingStrategy, RideObserver and ConsoleRideObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Driver d1 = new Driver("D1", 0.0, 0.0, 2);
        Driver d2 = new Driver("D2", 10.0, 10.0, 2);
        java.util.List<Driver> drivers = new java.util.ArrayList<>();
        drivers.add(d1);
        drivers.add(d2);
        RideObserver observer = new ConsoleRideObserver();
        MatchingStrategy direct = new DirectMatchingStrategy();
        PooledMatchingStrategy pooled = new PooledMatchingStrategy(3.0);

        Ride alice = new Ride("RIDE1", "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED);
        Driver first = pooled.findDriver(alice, drivers);
        first.assignFresh(alice.getPickupX(), alice.getPickupY(), alice.getDropoffX(), alice.getDropoffY());
        observer.onRideMatched(alice, first);

        Ride bob = new Ride("RIDE2", "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED);
        System.out.println("Detour for Bob on D1: " + pooled.computeDetour(d1, bob));
        Driver second = pooled.findDriver(bob, drivers);
        second.addPooledRider();
        observer.onRideMatched(bob, second);

        Ride carol = new Ride("RIDE3", "Carol", 1.5, 1.5, 2.0, 2.0, RideType.SOLO);
        Driver third = direct.findDriver(carol, drivers);
        third.assignFresh(carol.getPickupX(), carol.getPickupY(), carol.getDropoffX(), carol.getDropoffY());
        observer.onRideMatched(carol, third);

        Ride dave = new Ride("RIDE4", "Dave", 0.5, 0.5, 1.0, 1.0, RideType.SOLO);
        Driver fourth = direct.findDriver(dave, drivers);
        if (fourth == null) observer.onMatchFailed(dave.getRideId(), "No driver available");

        alice.setStatus(RideStatus.COMPLETED);
        d1.removeRider();
        observer.onRideCompleted(alice);
    }
}

// Reusable straight line distance helper.
class DistanceUtil {
    public static double distance(double x1, double y1, double x2, double y2) {
        double dx = x2-x1;               // x difference
        double dy = y2-y1;                  // y difference
        return Math.sqrt(dx * dx + dy * dy);  // Euclidean distance
    }
}

// Strategy interface: how a driver is chosen for a ride request.
interface MatchingStrategy {
    Driver findDriver(Ride ride, java.util.Collection<Driver> drivers); // returns the chosen driver, or null if none qualifies
}

// Only matches empty drivers, never shares a ride, choosing the nearest one to the pickup.
class DirectMatchingStrategy implements MatchingStrategy {
    @Override
    public Driver findDriver(Ride ride, java.util.Collection<Driver> drivers) {
        Driver best = null;                                                    // best empty candidate found so far
        double bestDistance = Double.MAX_VALUE;                                    // distance of the best candidate
        for (Driver driver : drivers) {                                               // scan every registered driver
            if (!driver.isEmpty()) continue;                                             // solo never shares, skip occupied drivers
            double distance = DistanceUtil.distance(driver.getLocationX(), driver.getLocationY(), ride.getPickupX(), ride.getPickupY());
            if (distance < bestDistance) {                                                   // closer than anything seen so far
                bestDistance = distance;                                                        // remember the new best distance
                best = driver;                                                                    // remember the new best driver
            }
        }
        return best; // the nearest empty driver, or null if none exist
    }
}

// Tries a detour constrained insertion into an occupied driver first, falls back to the nearest empty driver.
class PooledMatchingStrategy implements MatchingStrategy {
    private final double maxDetourDistance; // how much extra distance a pooling insertion may add

    public PooledMatchingStrategy(double maxDetourDistance) {
        this.maxDetourDistance = maxDetourDistance; // store the detour tolerance
    }

    public double getMaxDetourDistance() { return maxDetourDistance; }

    // Computes the extra distance inserting this ride into the driver's existing route would add.
    public double computeDetour(Driver driver, Ride ride) {
        double originalDistance = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double toNewPickup = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), ride.getPickupX(), ride.getPickupY());
        double acrossNewRide = DistanceUtil.distance(ride.getPickupX(), ride.getPickupY(), ride.getDropoffX(), ride.getDropoffY());
        double toOriginalDropoff = DistanceUtil.distance(ride.getDropoffX(), ride.getDropoffY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff; // full route with the insertion
        return newDistance-originalDistance; // the extra distance this insertion would add
    }

    @Override
    public Driver findDriver(Ride ride, java.util.Collection<Driver> drivers) {
        Driver bestPoolCandidate = null;                                          // best occupied candidate found so far
        double bestDetour = Double.MAX_VALUE;                                        // detour of the best candidate
        for (Driver driver : drivers) {                                                 // scan every registered driver
            if (driver.isEmpty() || !driver.hasSpareSeat()) continue;                      // only consider occupied drivers with room
            double detour = computeDetour(driver, ride);                                     // extra distance this insertion would add
            if (detour <= maxDetourDistance && detour < bestDetour) {                           // within tolerance and better than seen so far
                bestDetour = detour;                                                               // remember the new best detour
                bestPoolCandidate = driver;                                                           // remember the new best pool candidate
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate; // a pooling opportunity qualified
        return new DirectMatchingStrategy().findDriver(ride, drivers); // otherwise fall back to the nearest empty driver
    }
}

// Observer interface: reacts to ride lifecycle events.
interface RideObserver {
    void onRideMatched(Ride ride, Driver driver);         // a ride was successfully matched
    void onMatchFailed(String rideId, String reason);        // a match attempt found no driver
    void onRideCompleted(Ride ride);                            // a ride finished
}

// Simple observer that prints events to the console.
class ConsoleRideObserver implements RideObserver {
    @Override
    public void onRideMatched(Ride ride, Driver driver) {
        System.out.println("Ride " + ride.getRideId() + " matched to " + driver.getDriverId() + ", riders now " + driver.getCurrentRiders());
    }

    @Override
    public void onMatchFailed(String rideId, String reason) {
        System.out.println("Match failed for " + rideId + ": " + reason);
    }

    @Override
    public void onRideCompleted(Ride ride) {
        System.out.println("Ride " + ride.getRideId() + " completed");
    }
}

enum RideType { SOLO, POOLED }
enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver {
    private final String driverId;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentRiders;
    private double activePickupX;
    private double activePickupY;
    private double activeDropoffX;
    private double activeDropoffY;

    public Driver(String driverId, double locationX, double locationY, int capacity) {
        this.driverId = driverId;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentRiders = 0;
    }

    public String getDriverId() { return driverId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentRiders() { return currentRiders; }
    public boolean isEmpty() { return currentRiders == 0; }
    public boolean hasSpareSeat() { return currentRiders < capacity; }
    public double getActivePickupX() { return activePickupX; }
    public double getActivePickupY() { return activePickupY; }
    public double getActiveDropoffX() { return activeDropoffX; }
    public double getActiveDropoffY() { return activeDropoffY; }

    public void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        this.activePickupX = pickupX;
        this.activePickupY = pickupY;
        this.activeDropoffX = dropoffX;
        this.activeDropoffY = dropoffY;
        this.currentRiders = 1;
    }

    public void addPooledRider() { currentRiders++; }
    public void removeRider() { currentRiders--; }
}

class Ride {
    private final String rideId;
    private final String riderName;
    private final double pickupX;
    private final double pickupY;
    private final double dropoffX;
    private final double dropoffY;
    private final RideType type;
    private String assignedDriverId;
    private RideStatus status;

    public Ride(String rideId, String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type) {
        this.rideId = rideId;
        this.riderName = riderName;
        this.pickupX = pickupX;
        this.pickupY = pickupY;
        this.dropoffX = dropoffX;
        this.dropoffY = dropoffY;
        this.type = type;
        this.status = RideStatus.REQUESTED;
    }

    public String getRideId() { return rideId; }
    public String getRiderName() { return riderName; }
    public double getPickupX() { return pickupX; }
    public double getPickupY() { return pickupY; }
    public double getDropoffX() { return dropoffX; }
    public double getDropoffY() { return dropoffY; }
    public RideType getType() { return type; }
    public String getAssignedDriverId() { return assignedDriverId; }
    public void setAssignedDriverId(String driverId) { this.assignedDriverId = driverId; }
    public RideStatus getStatus() { return status; }
    public void setStatus(RideStatus status) { this.status = status; }
}

class RideIdFactory {
    private int rideCounter = 0;

    public String nextRideId() {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

```

**python**

```python
import math

# Reusable straight line distance helper.
def distance(x1, y1, x2, y2):
    dx = x2-x1  # x difference
    dy = y2-y1  # y difference
    return math.sqrt(dx * dx + dy * dy)  # Euclidean distance

# Strategy interface: how a driver is chosen for a ride request.
class MatchingStrategy:
    def find_driver(self, ride, drivers): raise NotImplementedError

# Only matches empty drivers, never shares a ride, choosing the nearest one to the pickup.
class DirectMatchingStrategy(MatchingStrategy):
    def find_driver(self, ride, drivers):
        best = None                     # best empty candidate found so far
        best_distance = float("inf")      # distance of the best candidate
        for driver in drivers:              # scan every registered driver
            if not driver.is_empty():
                continue  # solo never shares, skip occupied drivers
            d = distance(driver.location_x, driver.location_y, ride.pickup_x, ride.pickup_y)
            if d < best_distance:  # closer than anything seen so far
                best_distance = d  # remember the new best distance
                best = driver  # remember the new best driver
        return best  # the nearest empty driver, or None if none exist

# Tries a detour constrained insertion into an occupied driver first, falls back to the nearest empty driver.
class PooledMatchingStrategy(MatchingStrategy):
    def __init__(self, max_detour_distance):
        self.max_detour_distance = max_detour_distance  # how much extra distance a pooling insertion may add

    def compute_detour(self, driver, ride):
        original_distance = distance(driver.active_pickup_x, driver.active_pickup_y, driver.active_dropoff_x, driver.active_dropoff_y)
        to_new_pickup = distance(driver.active_pickup_x, driver.active_pickup_y, ride.pickup_x, ride.pickup_y)
        across_new_ride = distance(ride.pickup_x, ride.pickup_y, ride.dropoff_x, ride.dropoff_y)
        to_original_dropoff = distance(ride.dropoff_x, ride.dropoff_y, driver.active_dropoff_x, driver.active_dropoff_y)
        new_distance = to_new_pickup + across_new_ride + to_original_dropoff  # full route with the insertion
        return new_distance-original_distance  # the extra distance this insertion would add

    def find_driver(self, ride, drivers):
        best_pool_candidate = None      # best occupied candidate found so far
        best_detour = float("inf")        # detour of the best candidate
        for driver in drivers:               # scan every registered driver
            if driver.is_empty() or not driver.has_spare_seat():
                continue  # only consider occupied drivers with room
            detour = self.compute_detour(driver, ride)  # extra distance this insertion would add
            if detour <= self.max_detour_distance and detour < best_detour:  # within tolerance and better than seen so far
                best_detour = detour  # remember the new best detour
                best_pool_candidate = driver  # remember the new best pool candidate
        if best_pool_candidate is not None:
            return best_pool_candidate  # a pooling opportunity qualified
        return DirectMatchingStrategy().find_driver(ride, drivers)  # otherwise fall back to the nearest empty driver

# Observer interface: reacts to ride lifecycle events.
class RideObserver:
    def on_ride_matched(self, ride, driver): raise NotImplementedError
    def on_match_failed(self, ride_id, reason): raise NotImplementedError
    def on_ride_completed(self, ride): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleRideObserver(RideObserver):
    def on_ride_matched(self, ride, driver):
        print(f"Ride {ride.ride_id} matched to {driver.driver_id}, riders now {driver.current_riders}")

    def on_match_failed(self, ride_id, reason):
        print(f"Match failed for {ride_id}: {reason}")

    def on_ride_completed(self, ride):
        print(f"Ride {ride.ride_id} completed")

class RideType:
    SOLO = "SOLO"
    POOLED = "POOLED"

class RideStatus:
    REQUESTED = "REQUESTED"
    MATCHED = "MATCHED"
    COMPLETED = "COMPLETED"

class Driver:
    def __init__(self, driver_id, location_x, location_y, capacity):
        self.driver_id = driver_id
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_riders = 0
        self.active_pickup_x = 0.0
        self.active_pickup_y = 0.0
        self.active_dropoff_x = 0.0
        self.active_dropoff_y = 0.0

    def is_empty(self):
        return self.current_riders == 0

    def has_spare_seat(self):
        return self.current_riders < self.capacity

    def assign_fresh(self, pickup_x, pickup_y, dropoff_x, dropoff_y):
        self.active_pickup_x = pickup_x
        self.active_pickup_y = pickup_y
        self.active_dropoff_x = dropoff_x
        self.active_dropoff_y = dropoff_y
        self.current_riders = 1

    def add_pooled_rider(self):
        self.current_riders += 1

    def remove_rider(self):
        self.current_riders -= 1

class Ride:
    def __init__(self, ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type):
        self.ride_id = ride_id
        self.rider_name = rider_name
        self.pickup_x = pickup_x
        self.pickup_y = pickup_y
        self.dropoff_x = dropoff_x
        self.dropoff_y = dropoff_y
        self.type = ride_type
        self.assigned_driver_id = None
        self.status = RideStatus.REQUESTED

class RideIdFactory:
    def __init__(self):
        self.ride_counter = 0

    def next_ride_id(self):
        self.ride_counter += 1
        return f"RIDE{self.ride_counter}"

def main():
    d1 = Driver("D1", 0.0, 0.0, 2)
    d2 = Driver("D2", 10.0, 10.0, 2)
    drivers = [d1, d2]
    observer = ConsoleRideObserver()
    direct = DirectMatchingStrategy()
    pooled = PooledMatchingStrategy(3.0)

    alice = Ride("RIDE1", "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED)
    first = pooled.find_driver(alice, drivers)
    first.assign_fresh(alice.pickup_x, alice.pickup_y, alice.dropoff_x, alice.dropoff_y)
    observer.on_ride_matched(alice, first)

    bob = Ride("RIDE2", "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED)
    print(f"Detour for Bob on D1: {pooled.compute_detour(d1, bob)}")
    second = pooled.find_driver(bob, drivers)
    second.add_pooled_rider()
    observer.on_ride_matched(bob, second)

    carol = Ride("RIDE3", "Carol", 1.5, 1.5, 2.0, 2.0, RideType.SOLO)
    third = direct.find_driver(carol, drivers)
    third.assign_fresh(carol.pickup_x, carol.pickup_y, carol.dropoff_x, carol.dropoff_y)
    observer.on_ride_matched(carol, third)

    dave = Ride("RIDE4", "Dave", 0.5, 0.5, 1.0, 1.0, RideType.SOLO)
    fourth = direct.find_driver(dave, drivers)
    if fourth is None:
        observer.on_match_failed(dave.ride_id, "No driver available")

    alice.status = RideStatus.COMPLETED
    d1.remove_rider()
    observer.on_ride_completed(alice)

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
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using namespace std;

enum class RideType { SOLO, POOLED };
enum class RideStatus { REQUESTED, MATCHED, COMPLETED };

class Driver {
public:
    string driverId;
    double locationX;
    double locationY;
    int capacity;
    int currentRiders;
    double activePickupX;
    double activePickupY;
    double activeDropoffX;
    double activeDropoffY;

    Driver() : locationX(0.0), locationY(0.0), capacity(0), currentRiders(0),
               activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}
    Driver(string id, double x, double y, int cap)
        : driverId(id), locationX(x), locationY(y), capacity(cap), currentRiders(0),
          activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}

    bool isEmpty() { return currentRiders == 0; }
    bool hasSpareSeat() { return currentRiders < capacity; }

    void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        activePickupX = pickupX;
        activePickupY = pickupY;
        activeDropoffX = dropoffX;
        activeDropoffY = dropoffY;
        currentRiders = 1;
    }

    void addPooledRider() { currentRiders++; }
    void removeRider() { currentRiders--; }
};

class Ride {
public:
    string rideId;
    string riderName;
    double pickupX;
    double pickupY;
    double dropoffX;
    double dropoffY;
    RideType type;
    string assignedDriverId;
    RideStatus status;

    Ride() : pickupX(0.0), pickupY(0.0), dropoffX(0.0), dropoffY(0.0), type(RideType::SOLO), status(RideStatus::REQUESTED) {}
    Ride(string id, string rider, double pX, double pY, double dX, double dY, RideType t)
        : rideId(id), riderName(rider), pickupX(pX), pickupY(pY), dropoffX(dX), dropoffY(dY), type(t), status(RideStatus::REQUESTED) {}
};

class RideIdFactory {
    int rideCounter = 0;

public:
    string nextRideId() {
        rideCounter++;
        return "RIDE" + to_string(rideCounter);
    }
};

// Reusable straight line distance helper.
double distanceBetween(double x1, double y1, double x2, double y2) {
    double dx = x2-x1;               // x difference
    double dy = y2-y1;                  // y difference
    return sqrt(dx * dx + dy * dy);       // Euclidean distance
}

// Strategy interface: how a driver is chosen for a ride request.
class MatchingStrategy {
public:
    virtual Driver* findDriver(Ride& ride, vector<Driver*>& drivers) = 0;
    virtual ~MatchingStrategy() {}
};

// Only matches empty drivers, never shares a ride, choosing the nearest one to the pickup.
class DirectMatchingStrategy : public MatchingStrategy {
public:
    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* best = nullptr;                                                  // best empty candidate found so far
        double bestDistance = 1e18;                                                 // distance of the best candidate
        for (auto* driver : drivers) {                                                 // scan every registered driver
            if (!driver->isEmpty()) continue;                                             // solo never shares, skip occupied drivers
            double d = distanceBetween(driver->locationX, driver->locationY, ride.pickupX, ride.pickupY);
            if (d < bestDistance) {                                                          // closer than anything seen so far
                bestDistance = d;                                                               // remember the new best distance
                best = driver;                                                                    // remember the new best driver
            }
        }
        return best; // the nearest empty driver, or nullptr if none exist
    }
};

// Tries a detour constrained insertion into an occupied driver first, falls back to the nearest empty driver.
class PooledMatchingStrategy : public MatchingStrategy {
    double maxDetourDistance; // how much extra distance a pooling insertion may add

public:
    PooledMatchingStrategy(double maxDetour) : maxDetourDistance(maxDetour) {} // store the detour tolerance

    double getMaxDetourDistance() { return maxDetourDistance; }

    double computeDetour(Driver& driver, Ride& ride) {
        double originalDistance = distanceBetween(driver.activePickupX, driver.activePickupY, driver.activeDropoffX, driver.activeDropoffY);
        double toNewPickup = distanceBetween(driver.activePickupX, driver.activePickupY, ride.pickupX, ride.pickupY);
        double acrossNewRide = distanceBetween(ride.pickupX, ride.pickupY, ride.dropoffX, ride.dropoffY);
        double toOriginalDropoff = distanceBetween(ride.dropoffX, ride.dropoffY, driver.activeDropoffX, driver.activeDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff; // full route with the insertion
        return newDistance-originalDistance; // the extra distance this insertion would add
    }

    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* bestPoolCandidate = nullptr;                                       // best occupied candidate found so far
        double bestDetour = 1e18;                                                     // detour of the best candidate
        for (auto* driver : drivers) {                                                   // scan every registered driver
            if (driver->isEmpty() || !driver->hasSpareSeat()) continue;                     // only consider occupied drivers with room
            double detour = computeDetour(*driver, ride);                                     // extra distance this insertion would add
            if (detour <= maxDetourDistance && detour < bestDetour) {                            // within tolerance and better than seen so far
                bestDetour = detour;                                                                // remember the new best detour
                bestPoolCandidate = driver;                                                            // remember the new best pool candidate
            }
        }
        if (bestPoolCandidate != nullptr) return bestPoolCandidate; // a pooling opportunity qualified
        DirectMatchingStrategy direct;                                    // otherwise fall back to the nearest empty driver
        return direct.findDriver(ride, drivers);
    }
};

// Observer interface: reacts to ride lifecycle events.
class RideObserver {
public:
    virtual void onRideMatched(const Ride& ride, const Driver& driver) = 0;
    virtual void onMatchFailed(const string& rideId, const string& reason) = 0;
    virtual void onRideCompleted(const Ride& ride) = 0;
    virtual ~RideObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleRideObserver : public RideObserver {
public:
    void onRideMatched(const Ride& ride, const Driver& driver) override {
        cout << "Ride " << ride.rideId << " matched to " << driver.driverId << ", riders now " << driver.currentRiders << endl;
    }
    void onMatchFailed(const string& rideId, const string& reason) override {
        cout << "Match failed for " << rideId << ": " << reason << endl;
    }
    void onRideCompleted(const Ride& ride) override {
        cout << "Ride " << ride.rideId << " completed" << endl;
    }
};

string formatDouble(double value) {
    char buffer[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buffer, sizeof(buffer), "%.*g", precision, value);
        if (strtod(buffer, nullptr) == value) break;
    }
    string text = buffer;
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

int main() {
    Driver d1("D1", 0.0, 0.0, 2);
    Driver d2("D2", 10.0, 10.0, 2);
    vector<Driver*> drivers = {&d1, &d2};
    ConsoleRideObserver consoleObserver;
    RideObserver& observer = consoleObserver;
    DirectMatchingStrategy direct;
    PooledMatchingStrategy pooled(3.0);

    Ride alice("RIDE1", "Alice", 1.0, 1.0, 3.0, 3.0, RideType::POOLED);
    Driver* first = pooled.findDriver(alice, drivers);
    first->assignFresh(alice.pickupX, alice.pickupY, alice.dropoffX, alice.dropoffY);
    observer.onRideMatched(alice, *first);

    Ride bob("RIDE2", "Bob", 2.0, 2.0, 4.0, 2.0, RideType::POOLED);
    cout << "Detour for Bob on D1: " << formatDouble(pooled.computeDetour(d1, bob)) << endl;
    Driver* second = pooled.findDriver(bob, drivers);
    second->addPooledRider();
    observer.onRideMatched(bob, *second);

    Ride carol("RIDE3", "Carol", 1.5, 1.5, 2.0, 2.0, RideType::SOLO);
    Driver* third = direct.findDriver(carol, drivers);
    third->assignFresh(carol.pickupX, carol.pickupY, carol.dropoffX, carol.dropoffY);
    observer.onRideMatched(carol, *third);

    Ride dave("RIDE4", "Dave", 0.5, 0.5, 1.0, 1.0, RideType::SOLO);
    Driver* fourth = direct.findDriver(dave, drivers);
    if (fourth == nullptr) observer.onMatchFailed(dave.rideId, "No driver available");

    alice.status = RideStatus::COMPLETED;
    d1.removeRider();
    observer.onRideCompleted(alice);
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type RideType string

const (
	Solo   RideType = "SOLO"
	Pooled RideType = "POOLED"
)

type RideStatus string

const (
	Requested RideStatus = "REQUESTED"
	Matched   RideStatus = "MATCHED"
	Completed RideStatus = "COMPLETED"
)

type Driver struct {
	driverID       string
	locationX      float64
	locationY      float64
	capacity       int
	currentRiders  int
	activePickupX  float64
	activePickupY  float64
	activeDropoffX float64
	activeDropoffY float64
}

func NewDriver(driverID string, locationX, locationY float64, capacity int) *Driver {
	return &Driver{driverID: driverID, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (d *Driver) DriverID() string        { return d.driverID }
func (d *Driver) LocationX() float64      { return d.locationX }
func (d *Driver) LocationY() float64      { return d.locationY }
func (d *Driver) Capacity() int           { return d.capacity }
func (d *Driver) CurrentRiders() int      { return d.currentRiders }
func (d *Driver) IsEmpty() bool           { return d.currentRiders == 0 }
func (d *Driver) HasSpareSeat() bool      { return d.currentRiders < d.capacity }
func (d *Driver) ActivePickupX() float64  { return d.activePickupX }
func (d *Driver) ActivePickupY() float64  { return d.activePickupY }
func (d *Driver) ActiveDropoffX() float64 { return d.activeDropoffX }
func (d *Driver) ActiveDropoffY() float64 { return d.activeDropoffY }

func (d *Driver) AssignFresh(pickupX, pickupY, dropoffX, dropoffY float64) {
	d.activePickupX = pickupX
	d.activePickupY = pickupY
	d.activeDropoffX = dropoffX
	d.activeDropoffY = dropoffY
	d.currentRiders = 1
}

func (d *Driver) AddPooledRider() { d.currentRiders++ }
func (d *Driver) RemoveRider()    { d.currentRiders-- }

type Ride struct {
	rideID           string
	riderName        string
	pickupX          float64
	pickupY          float64
	dropoffX         float64
	dropoffY         float64
	rideType         RideType
	assignedDriverID string
	status           RideStatus
}

func NewRide(rideID, riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType) *Ride {
	return &Ride{rideID: rideID, riderName: riderName, pickupX: pickupX, pickupY: pickupY, dropoffX: dropoffX, dropoffY: dropoffY, rideType: rideType, status: Requested}
}

func (r *Ride) RideID() string                      { return r.rideID }
func (r *Ride) RiderName() string                   { return r.riderName }
func (r *Ride) PickupX() float64                    { return r.pickupX }
func (r *Ride) PickupY() float64                    { return r.pickupY }
func (r *Ride) DropoffX() float64                   { return r.dropoffX }
func (r *Ride) DropoffY() float64                   { return r.dropoffY }
func (r *Ride) Type() RideType                      { return r.rideType }
func (r *Ride) AssignedDriverID() string            { return r.assignedDriverID }
func (r *Ride) SetAssignedDriverID(driverID string) { r.assignedDriverID = driverID }
func (r *Ride) Status() RideStatus                  { return r.status }
func (r *Ride) SetStatus(status RideStatus)         { r.status = status }

type RideIDFactory struct {
	rideCounter int
}

func (f *RideIDFactory) NextRideID() string {
	f.rideCounter++
	return fmt.Sprintf("RIDE%d", f.rideCounter)
}

func Distance(x1, y1, x2, y2 float64) float64 {
	dx := x2 - x1
	dy := y2 - y1
	return math.Sqrt(float64(dx*dx) + float64(dy*dy))
}

type MatchingStrategy interface {
	FindDriver(ride *Ride, drivers []*Driver) *Driver
}

type DirectMatchingStrategy struct{}

func (s DirectMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var best *Driver
	bestDistance := math.MaxFloat64
	for _, driver := range drivers {
		if !driver.IsEmpty() {
			continue
		}
		distance := Distance(driver.LocationX(), driver.LocationY(), ride.PickupX(), ride.PickupY())
		if distance < bestDistance {
			bestDistance = distance
			best = driver
		}
	}
	return best
}

type PooledMatchingStrategy struct {
	maxDetourDistance float64
}

func NewPooledMatchingStrategy(maxDetourDistance float64) *PooledMatchingStrategy {
	return &PooledMatchingStrategy{maxDetourDistance: maxDetourDistance}
}

func (s *PooledMatchingStrategy) ComputeDetour(driver *Driver, ride *Ride) float64 {
	originalDistance := Distance(driver.ActivePickupX(), driver.ActivePickupY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	toNewPickup := Distance(driver.ActivePickupX(), driver.ActivePickupY(), ride.PickupX(), ride.PickupY())
	acrossNewRide := Distance(ride.PickupX(), ride.PickupY(), ride.DropoffX(), ride.DropoffY())
	toOriginalDropoff := Distance(ride.DropoffX(), ride.DropoffY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	newDistance := toNewPickup + acrossNewRide + toOriginalDropoff
	return newDistance - originalDistance
}

func (s *PooledMatchingStrategy) MaxDetourDistance() float64 { return s.maxDetourDistance }

func (s *PooledMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var bestPoolCandidate *Driver
	bestDetour := math.MaxFloat64
	for _, driver := range drivers {
		if driver.IsEmpty() || !driver.HasSpareSeat() {
			continue
		}
		detour := s.ComputeDetour(driver, ride)
		if detour <= s.maxDetourDistance && detour < bestDetour {
			bestDetour = detour
			bestPoolCandidate = driver
		}
	}
	if bestPoolCandidate != nil {
		return bestPoolCandidate
	}
	return DirectMatchingStrategy{}.FindDriver(ride, drivers)
}

type RideObserver interface {
	OnRideMatched(ride *Ride, driver *Driver)
	OnMatchFailed(rideID, reason string)
	OnRideCompleted(ride *Ride)
}

type ConsoleRideObserver struct{}

func (o ConsoleRideObserver) OnRideMatched(ride *Ride, driver *Driver) {
	fmt.Printf("Ride %s matched to %s, riders now %d\n", ride.RideID(), driver.DriverID(), driver.CurrentRiders())
}

func (o ConsoleRideObserver) OnMatchFailed(rideID, reason string) {
	fmt.Printf("Match failed for %s: %s\n", rideID, reason)
}

func (o ConsoleRideObserver) OnRideCompleted(ride *Ride) {
	fmt.Printf("Ride %s completed\n", ride.RideID())
}

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

func main() {
	d1 := NewDriver("D1", 0.0, 0.0, 2)
	d2 := NewDriver("D2", 10.0, 10.0, 2)
	drivers := []*Driver{d1, d2}
	var observer RideObserver = ConsoleRideObserver{}
	var direct MatchingStrategy = DirectMatchingStrategy{}
	pooled := NewPooledMatchingStrategy(3.0)

	alice := NewRide("RIDE1", "Alice", 1.0, 1.0, 3.0, 3.0, Pooled)
	first := pooled.FindDriver(alice, drivers)
	first.AssignFresh(alice.PickupX(), alice.PickupY(), alice.DropoffX(), alice.DropoffY())
	observer.OnRideMatched(alice, first)

	bob := NewRide("RIDE2", "Bob", 2.0, 2.0, 4.0, 2.0, Pooled)
	fmt.Println("Detour for Bob on D1: " + formatDouble(pooled.ComputeDetour(d1, bob)))
	second := pooled.FindDriver(bob, drivers)
	second.AddPooledRider()
	observer.OnRideMatched(bob, second)

	carol := NewRide("RIDE3", "Carol", 1.5, 1.5, 2.0, 2.0, Solo)
	third := direct.FindDriver(carol, drivers)
	third.AssignFresh(carol.PickupX(), carol.PickupY(), carol.DropoffX(), carol.DropoffY())
	observer.OnRideMatched(carol, third)

	dave := NewRide("RIDE4", "Dave", 0.5, 0.5, 1.0, 1.0, Solo)
	fourth := direct.FindDriver(dave, drivers)
	if fourth == nil {
		observer.OnMatchFailed(dave.RideID(), "No driver available")
	}

	alice.SetStatus(Completed)
	d1.RemoveRider()
	observer.OnRideCompleted(alice)
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Driver d1 = new Driver("D1", 0.0, 0.0, 2);
        Driver d2 = new Driver("D2", 10.0, 10.0, 2);
        List<Driver> drivers = new List<Driver>();
        drivers.Add(d1);
        drivers.Add(d2);
        RideObserver observer = new ConsoleRideObserver();
        MatchingStrategy direct = new DirectMatchingStrategy();
        PooledMatchingStrategy pooled = new PooledMatchingStrategy(3.0);

        Ride alice = new Ride("RIDE1", "Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED);
        Driver first = pooled.FindDriver(alice, drivers);
        first.AssignFresh(alice.PickupX, alice.PickupY, alice.DropoffX, alice.DropoffY);
        observer.OnRideMatched(alice, first);

        Ride bob = new Ride("RIDE2", "Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED);
        Console.WriteLine("Detour for Bob on D1: " + NumberFormat.Format(pooled.ComputeDetour(d1, bob)));
        Driver second = pooled.FindDriver(bob, drivers);
        second.AddPooledRider();
        observer.OnRideMatched(bob, second);

        Ride carol = new Ride("RIDE3", "Carol", 1.5, 1.5, 2.0, 2.0, RideType.SOLO);
        Driver third = direct.FindDriver(carol, drivers);
        third.AssignFresh(carol.PickupX, carol.PickupY, carol.DropoffX, carol.DropoffY);
        observer.OnRideMatched(carol, third);

        Ride dave = new Ride("RIDE4", "Dave", 0.5, 0.5, 1.0, 1.0, RideType.SOLO);
        Driver fourth = direct.FindDriver(dave, drivers);
        if (fourth == null) observer.OnMatchFailed(dave.RideId, "No driver available");

        alice.Status = RideStatus.COMPLETED;
        d1.RemoveRider();
        observer.OnRideCompleted(alice);
    }
}

enum RideType { SOLO, POOLED }

enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver
{
    public string DriverId { get; private set; }
    public double LocationX { get; private set; }
    public double LocationY { get; private set; }
    public int Capacity { get; private set; }
    public int CurrentRiders { get; private set; }
    public double ActivePickupX { get; private set; }
    public double ActivePickupY { get; private set; }
    public double ActiveDropoffX { get; private set; }
    public double ActiveDropoffY { get; private set; }

    public Driver(string driverId, double locationX, double locationY, int capacity)
    {
        DriverId = driverId;
        LocationX = locationX;
        LocationY = locationY;
        Capacity = capacity;
        CurrentRiders = 0;
    }

    public bool IsEmpty() { return CurrentRiders == 0; }
    public bool HasSpareSeat() { return CurrentRiders < Capacity; }

    public void AssignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY)
    {
        ActivePickupX = pickupX;
        ActivePickupY = pickupY;
        ActiveDropoffX = dropoffX;
        ActiveDropoffY = dropoffY;
        CurrentRiders = 1;
    }

    public void AddPooledRider() { CurrentRiders++; }
    public void RemoveRider() { CurrentRiders--; }
}

class Ride
{
    public string RideId { get; private set; }
    public string RiderName { get; private set; }
    public double PickupX { get; private set; }
    public double PickupY { get; private set; }
    public double DropoffX { get; private set; }
    public double DropoffY { get; private set; }
    public RideType Type { get; private set; }
    public string AssignedDriverId { get; set; }
    public RideStatus Status { get; set; }

    public Ride(string rideId, string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type)
    {
        RideId = rideId;
        RiderName = riderName;
        PickupX = pickupX;
        PickupY = pickupY;
        DropoffX = dropoffX;
        DropoffY = dropoffY;
        Type = type;
        Status = RideStatus.REQUESTED;
    }
}

class RideIdFactory
{
    private int rideCounter = 0;

    public string NextRideId()
    {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

static class DistanceUtil
{
    public static double Distance(double x1, double y1, double x2, double y2)
    {
        double dx = x2 - x1;
        double dy = y2 - y1;
        return Math.Sqrt(dx * dx + dy * dy);
    }
}

static class NumberFormat
{
    public static string Format(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        for (int precision = 1; precision <= 17; precision++)
        {
            string candidate = value.ToString("G" + precision, CultureInfo.InvariantCulture);
            if (double.Parse(candidate, CultureInfo.InvariantCulture) == value)
            {
                text = candidate;
                break;
            }
        }
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0) text += ".0";
        return text;
    }
}

interface MatchingStrategy
{
    Driver FindDriver(Ride ride, IEnumerable<Driver> drivers);
}

class DirectMatchingStrategy : MatchingStrategy
{
    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver best = null;
        double bestDistance = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (!driver.IsEmpty()) continue;
            double distance = DistanceUtil.Distance(driver.LocationX, driver.LocationY, ride.PickupX, ride.PickupY);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = driver;
            }
        }
        return best;
    }
}

class PooledMatchingStrategy : MatchingStrategy
{
    private readonly double maxDetourDistance;

    public PooledMatchingStrategy(double maxDetourDistance)
    {
        this.maxDetourDistance = maxDetourDistance;
    }

    public double MaxDetourDistance { get { return maxDetourDistance; } }

    public double ComputeDetour(Driver driver, Ride ride)
    {
        double originalDistance = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double toNewPickup = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, ride.PickupX, ride.PickupY);
        double acrossNewRide = DistanceUtil.Distance(ride.PickupX, ride.PickupY, ride.DropoffX, ride.DropoffY);
        double toOriginalDropoff = DistanceUtil.Distance(ride.DropoffX, ride.DropoffY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance - originalDistance;
    }

    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver bestPoolCandidate = null;
        double bestDetour = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (driver.IsEmpty() || !driver.HasSpareSeat()) continue;
            double detour = ComputeDetour(driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour)
            {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate;
        return new DirectMatchingStrategy().FindDriver(ride, drivers);
    }
}

interface RideObserver
{
    void OnRideMatched(Ride ride, Driver driver);
    void OnMatchFailed(string rideId, string reason);
    void OnRideCompleted(Ride ride);
}

class ConsoleRideObserver : RideObserver
{
    public void OnRideMatched(Ride ride, Driver driver)
    {
        Console.WriteLine("Ride " + ride.RideId + " matched to " + driver.DriverId + ", riders now " + driver.CurrentRiders);
    }

    public void OnMatchFailed(string rideId, string reason)
    {
        Console.WriteLine("Match failed for " + rideId + ": " + reason);
    }

    public void OnRideCompleted(Ride ride)
    {
        Console.WriteLine("Ride " + ride.RideId + " completed");
    }
}

```

RideDispatchService, including requestRide, poolManually, calculateFare and completeRide:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RideDispatchService service = new RideDispatchService(3.0);
        service.addObserver(new ConsoleRideObserver());
        RideIdFactory factory = new RideIdFactory();
        service.addDriver(new Driver("D1", 0.0, 0.0, 2));
        service.addDriver(new Driver("D2", 20.0, 20.0, 1));

        Ride alice = service.requestRide("Alice", 1.0, 1.0, 5.0, 5.0, RideType.POOLED, factory);
        service.requestRide("Bob", 20.0, 20.0, 25.0, 20.0, RideType.SOLO, factory);

        try {
            service.requestRide("Carol", 2.0, 2.0, 4.0, 4.0, RideType.SOLO, factory);
        } catch (NoDriverAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        Ride carol = service.poolManually("RIDE3", "D1", factory);

        try {
            service.requestRide("Dan", 21.0, 21.0, 22.0, 22.0, RideType.POOLED, factory);
        } catch (NoDriverAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            service.poolManually("RIDE4", "D2", factory);
        } catch (DetourLimitExceededException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Alice fare: " + service.calculateFare(alice.getRideId()));
        System.out.println("Carol fare: " + service.calculateFare(carol.getRideId()));

        service.completeRide(alice.getRideId());
        try {
            service.completeRide(alice.getRideId());
        } catch (InvalidRideStateException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        System.out.println("Carol fare after Alice left: " + service.calculateFare(carol.getRideId()));
    }
}

// Custom exceptions for the realistic failure modes.
class NoDriverAvailableException extends RuntimeException {
    public NoDriverAvailableException(String msg) { super(msg); }
}
class InvalidRideStateException extends RuntimeException {
    public InvalidRideStateException(String msg) { super(msg); }
}
class DetourLimitExceededException extends RuntimeException {
    public DetourLimitExceededException(String msg) { super(msg); }
}

// The core ride matching engine tying every piece together.
class RideDispatchService {
    private static final double BASE_FARE = 5.0;                                                     // flat fare component
    private static final double PER_KM_RATE = 2.0;                                                       // distance based fare component
    private static final double POOL_DISCOUNT = 0.8;                                                        // multiplier applied when a ride ends up shared
    private final java.util.Map<String, Driver> drivers = new java.util.HashMap<>();                          // driverId -> Driver
    private final java.util.Map<String, Ride> rides = new java.util.HashMap<>();                                 // rideId -> Ride
    private final PooledMatchingStrategy pooledMatchingStrategy;                                                    // shared instance, so its detour limit is reused
    private final java.util.List<RideObserver> observers = new java.util.ArrayList<>();                               // listeners

    public RideDispatchService(double maxDetourDistance) {
        this.pooledMatchingStrategy = new PooledMatchingStrategy(maxDetourDistance); // configure the detour tolerance once
    }

    public void addDriver(Driver driver) { drivers.put(driver.getDriverId(), driver); } // register a driver
    public void addObserver(RideObserver observer) { observers.add(observer); }            // register a listener

    private MatchingStrategy strategyFor(RideType type) {
        return type == RideType.SOLO ? new DirectMatchingStrategy() : pooledMatchingStrategy; // solo never pools, pooled tries to
    }

    // Matches a new ride request using the strategy appropriate to its type.
    public synchronized Ride requestRide(String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory factory) {
        String rideId = factory.nextRideId();                                             // build id
        Ride ride = new Ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);  // build the ride
        rides.put(rideId, ride);                                                               // register it
        MatchingStrategy strategy = strategyFor(type);                                           // pick the matching algorithm for this type
        Driver driver = strategy.findDriver(ride, drivers.values());                               // ask it for a driver
        if (driver == null) {                                                                        // nobody qualifies
            for (RideObserver obs : observers) obs.onMatchFailed(rideId, "No driver available");
            throw new NoDriverAvailableException("No driver available for ride " + rideId);
        }
        if (driver.isEmpty()) driver.assignFresh(pickupX, pickupY, dropoffX, dropoffY); // this driver's first rider defines the reference route
        else driver.addPooledRider();                                                     // otherwise this rider joins the existing reference route
        ride.setAssignedDriverId(driver.getDriverId());                                     // record the assignment
        ride.setStatus(RideStatus.MATCHED);                                                   // advance the lifecycle
        for (RideObserver obs : observers) obs.onRideMatched(ride, driver);                      // notify
        return ride; // hand back the now-matched ride
    }

    // Directly attempts to pool a ride onto a specific driver, still detour-checked.
    public synchronized Ride poolManually(String rideId, String driverId, RideIdFactory factory) {
        Ride ride = rides.get(rideId);                                                // the ride to pool
        Driver driver = drivers.get(driverId);                                           // the requested driver
        if (driver.isEmpty() || !driver.hasSpareSeat()) {                                   // must already be occupied with room, or this is not a pooling case
            throw new DetourLimitExceededException("Driver " + driverId + " is not a valid pooling target");
        }
        double detour = pooledMatchingStrategy.computeDetour(driver, ride);                    // extra distance this insertion would add
        if (detour > pooledMatchingStrategy.getMaxDetourDistance()) {
            throw new DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + detour);
        }
        driver.addPooledRider();                                                                 // this rider joins the existing reference route
        ride.setAssignedDriverId(driverId);                                                         // record the assignment
        ride.setStatus(RideStatus.MATCHED);                                                           // advance the lifecycle
        for (RideObserver obs : observers) obs.onRideMatched(ride, driver);                              // notify
        return ride; // hand back the now-matched ride
    }

    // Computes the price for a ride, applying the pooled discount if the ride's driver currently carries more than one rider.
    public double calculateFare(String rideId) {
        Ride ride = rides.get(rideId);                                                    // the ride to price
        Driver driver = drivers.get(ride.getAssignedDriverId());                              // its assigned driver
        double distance = DistanceUtil.distance(ride.getPickupX(), ride.getPickupY(), ride.getDropoffX(), ride.getDropoffY()); // direct trip distance
        double fare = BASE_FARE + PER_KM_RATE * distance;                                         // base plus distance based component
        if (driver.getCurrentRiders() > 1) fare *= POOL_DISCOUNT;                                     // apply the pooled discount if actually shared
        return fare; // the computed price
    }

    // Transitions a matched ride to completed, freeing its driver's occupied seat.
    public Ride completeRide(String rideId) {
        Ride ride = rides.get(rideId);                                        // the ride to complete
        if (ride.getStatus() != RideStatus.MATCHED) {                            // must currently be matched
            throw new InvalidRideStateException("Ride " + rideId + " is not matched, cannot be completed");
        }
        Driver driver = drivers.get(ride.getAssignedDriverId());                    // its assigned driver
        driver.removeRider();                                                          // free up their seat
        ride.setStatus(RideStatus.COMPLETED);                                            // advance the lifecycle
        for (RideObserver obs : observers) obs.onRideCompleted(ride);                       // notify
        return ride; // hand back the updated ride
    }
}

enum RideType { SOLO, POOLED }
enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver {
    private final String driverId;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentRiders;
    private double activePickupX;
    private double activePickupY;
    private double activeDropoffX;
    private double activeDropoffY;

    public Driver(String driverId, double locationX, double locationY, int capacity) {
        this.driverId = driverId;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentRiders = 0;
    }

    public String getDriverId() { return driverId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentRiders() { return currentRiders; }
    public boolean isEmpty() { return currentRiders == 0; }
    public boolean hasSpareSeat() { return currentRiders < capacity; }
    public double getActivePickupX() { return activePickupX; }
    public double getActivePickupY() { return activePickupY; }
    public double getActiveDropoffX() { return activeDropoffX; }
    public double getActiveDropoffY() { return activeDropoffY; }

    public void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        this.activePickupX = pickupX;
        this.activePickupY = pickupY;
        this.activeDropoffX = dropoffX;
        this.activeDropoffY = dropoffY;
        this.currentRiders = 1;
    }

    public void addPooledRider() { currentRiders++; }
    public void removeRider() { currentRiders--; }
}

class Ride {
    private final String rideId;
    private final String riderName;
    private final double pickupX;
    private final double pickupY;
    private final double dropoffX;
    private final double dropoffY;
    private final RideType type;
    private String assignedDriverId;
    private RideStatus status;

    public Ride(String rideId, String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type) {
        this.rideId = rideId;
        this.riderName = riderName;
        this.pickupX = pickupX;
        this.pickupY = pickupY;
        this.dropoffX = dropoffX;
        this.dropoffY = dropoffY;
        this.type = type;
        this.status = RideStatus.REQUESTED;
    }

    public String getRideId() { return rideId; }
    public String getRiderName() { return riderName; }
    public double getPickupX() { return pickupX; }
    public double getPickupY() { return pickupY; }
    public double getDropoffX() { return dropoffX; }
    public double getDropoffY() { return dropoffY; }
    public RideType getType() { return type; }
    public String getAssignedDriverId() { return assignedDriverId; }
    public void setAssignedDriverId(String driverId) { this.assignedDriverId = driverId; }
    public RideStatus getStatus() { return status; }
    public void setStatus(RideStatus status) { this.status = status; }
}

class RideIdFactory {
    private int rideCounter = 0;

    public String nextRideId() {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

class DistanceUtil {
    public static double distance(double x1, double y1, double x2, double y2) {
        double dx = x2-x1;
        double dy = y2-y1;
        return Math.sqrt(dx * dx + dy * dy);
    }
}

interface MatchingStrategy {
    Driver findDriver(Ride ride, Collection<Driver> drivers);
}

class DirectMatchingStrategy implements MatchingStrategy {
    @Override
    public Driver findDriver(Ride ride, Collection<Driver> drivers) {
        Driver best = null;
        double bestDistance = Double.MAX_VALUE;
        for (Driver driver : drivers) {
            if (!driver.isEmpty()) continue;
            double distance = DistanceUtil.distance(driver.getLocationX(), driver.getLocationY(), ride.getPickupX(), ride.getPickupY());
            if (distance < bestDistance) {
                bestDistance = distance;
                best = driver;
            }
        }
        return best;
    }
}

class PooledMatchingStrategy implements MatchingStrategy {
    private final double maxDetourDistance;

    public PooledMatchingStrategy(double maxDetourDistance) {
        this.maxDetourDistance = maxDetourDistance;
    }

    public double computeDetour(Driver driver, Ride ride) {
        double originalDistance = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double toNewPickup = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), ride.getPickupX(), ride.getPickupY());
        double acrossNewRide = DistanceUtil.distance(ride.getPickupX(), ride.getPickupY(), ride.getDropoffX(), ride.getDropoffY());
        double toOriginalDropoff = DistanceUtil.distance(ride.getDropoffX(), ride.getDropoffY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance-originalDistance;
    }

    public double getMaxDetourDistance() { return maxDetourDistance; }

    @Override
    public Driver findDriver(Ride ride, Collection<Driver> drivers) {
        Driver bestPoolCandidate = null;
        double bestDetour = Double.MAX_VALUE;
        for (Driver driver : drivers) {
            if (driver.isEmpty() || !driver.hasSpareSeat()) continue;
            double detour = computeDetour(driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour) {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate;
        return new DirectMatchingStrategy().findDriver(ride, drivers);
    }
}

interface RideObserver {
    void onRideMatched(Ride ride, Driver driver);
    void onMatchFailed(String rideId, String reason);
    void onRideCompleted(Ride ride);
}

class ConsoleRideObserver implements RideObserver {
    @Override
    public void onRideMatched(Ride ride, Driver driver) {
        System.out.println("Ride " + ride.getRideId() + " matched to " + driver.getDriverId() + ", riders now " + driver.getCurrentRiders());
    }

    @Override
    public void onMatchFailed(String rideId, String reason) {
        System.out.println("Match failed for " + rideId + ": " + reason);
    }

    @Override
    public void onRideCompleted(Ride ride) {
        System.out.println("Ride " + ride.getRideId() + " completed");
    }
}

```

**python**

```python
import math

# Custom exceptions for the realistic failure modes.
class NoDriverAvailableException(Exception): pass
class InvalidRideStateException(Exception): pass
class DetourLimitExceededException(Exception): pass

# The core ride matching engine tying every piece together.
class RideDispatchService:
    BASE_FARE = 5.0        # flat fare component
    PER_KM_RATE = 2.0        # distance based fare component
    POOL_DISCOUNT = 0.8        # multiplier applied when a ride ends up shared

    def __init__(self, max_detour_distance):
        self.drivers = {}    # driverId -> Driver
        self.rides = {}         # rideId -> Ride
        self.pooled_matching_strategy = PooledMatchingStrategy(max_detour_distance)  # shared instance, so its detour limit is reused
        self.observers = []                                                              # listeners

    def add_driver(self, driver):
        self.drivers[driver.driver_id] = driver  # register a driver

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _strategy_for(self, ride_type):
        return DirectMatchingStrategy() if ride_type == RideType.SOLO else self.pooled_matching_strategy  # solo never pools, pooled tries to

    def request_ride(self, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type, factory):
        ride_id = factory.next_ride_id()  # build id
        ride = Ride(ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type)  # build the ride
        self.rides[ride_id] = ride  # register it
        strategy = self._strategy_for(ride_type)  # pick the matching algorithm for this type
        driver = strategy.find_driver(ride, self.drivers.values())  # ask it for a driver
        if driver is None:  # nobody qualifies
            for obs in self.observers:
                obs.on_match_failed(ride_id, "No driver available")
            raise NoDriverAvailableException(f"No driver available for ride {ride_id}")
        if driver.is_empty():
            driver.assign_fresh(pickup_x, pickup_y, dropoff_x, dropoff_y)  # this driver's first rider defines the reference route
        else:
            driver.add_pooled_rider()  # otherwise this rider joins the existing reference route
        ride.assigned_driver_id = driver.driver_id  # record the assignment
        ride.status = RideStatus.MATCHED  # advance the lifecycle
        for obs in self.observers:
            obs.on_ride_matched(ride, driver)  # notify
        return ride  # hand back the now-matched ride

    def pool_manually(self, ride_id, driver_id, factory):
        ride = self.rides[ride_id]  # the ride to pool
        driver = self.drivers[driver_id]  # the requested driver
        if driver.is_empty() or not driver.has_spare_seat():  # must already be occupied with room, or this is not a pooling case
            raise DetourLimitExceededException(f"Driver {driver_id} is not a valid pooling target")
        detour = self.pooled_matching_strategy.compute_detour(driver, ride)  # extra distance this insertion would add
        if detour > self.pooled_matching_strategy.max_detour_distance:
            raise DetourLimitExceededException(f"Pooling onto {driver_id} would add a detour of {detour}")
        driver.add_pooled_rider()  # this rider joins the existing reference route
        ride.assigned_driver_id = driver_id  # record the assignment
        ride.status = RideStatus.MATCHED  # advance the lifecycle
        for obs in self.observers:
            obs.on_ride_matched(ride, driver)  # notify
        return ride  # hand back the now-matched ride

    def calculate_fare(self, ride_id):
        ride = self.rides[ride_id]  # the ride to price
        driver = self.drivers[ride.assigned_driver_id]  # its assigned driver
        trip_distance = distance(ride.pickup_x, ride.pickup_y, ride.dropoff_x, ride.dropoff_y)  # direct trip distance
        fare = RideDispatchService.BASE_FARE + RideDispatchService.PER_KM_RATE * trip_distance  # base plus distance based component
        if driver.current_riders > 1:
            fare *= RideDispatchService.POOL_DISCOUNT  # apply the pooled discount if actually shared
        return fare  # the computed price

    def complete_ride(self, ride_id):
        ride = self.rides[ride_id]  # the ride to complete
        if ride.status != RideStatus.MATCHED:  # must currently be matched
            raise InvalidRideStateException(f"Ride {ride_id} is not matched, cannot be completed")
        driver = self.drivers[ride.assigned_driver_id]  # its assigned driver
        driver.remove_rider()  # free up their seat
        ride.status = RideStatus.COMPLETED  # advance the lifecycle
        for obs in self.observers:
            obs.on_ride_completed(ride)  # notify
        return ride  # hand back the updated ride

class RideType:
    SOLO = "SOLO"
    POOLED = "POOLED"

class RideStatus:
    REQUESTED = "REQUESTED"
    MATCHED = "MATCHED"
    COMPLETED = "COMPLETED"

class Driver:
    def __init__(self, driver_id, location_x, location_y, capacity):
        self.driver_id = driver_id
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_riders = 0
        self.active_pickup_x = 0.0
        self.active_pickup_y = 0.0
        self.active_dropoff_x = 0.0
        self.active_dropoff_y = 0.0

    def is_empty(self):
        return self.current_riders == 0

    def has_spare_seat(self):
        return self.current_riders < self.capacity

    def assign_fresh(self, pickup_x, pickup_y, dropoff_x, dropoff_y):
        self.active_pickup_x = pickup_x
        self.active_pickup_y = pickup_y
        self.active_dropoff_x = dropoff_x
        self.active_dropoff_y = dropoff_y
        self.current_riders = 1

    def add_pooled_rider(self):
        self.current_riders += 1

    def remove_rider(self):
        self.current_riders -= 1

class Ride:
    def __init__(self, ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type):
        self.ride_id = ride_id
        self.rider_name = rider_name
        self.pickup_x = pickup_x
        self.pickup_y = pickup_y
        self.dropoff_x = dropoff_x
        self.dropoff_y = dropoff_y
        self.type = ride_type
        self.assigned_driver_id = None
        self.status = RideStatus.REQUESTED

class RideIdFactory:
    def __init__(self):
        self.ride_counter = 0

    def next_ride_id(self):
        self.ride_counter += 1
        return f"RIDE{self.ride_counter}"

def distance(x1, y1, x2, y2):
    dx = x2-x1
    dy = y2-y1
    return math.sqrt(dx * dx + dy * dy)

class MatchingStrategy:
    def find_driver(self, ride, drivers): raise NotImplementedError

class DirectMatchingStrategy(MatchingStrategy):
    def find_driver(self, ride, drivers):
        best = None
        best_distance = float("inf")
        for driver in drivers:
            if not driver.is_empty():
                continue
            d = distance(driver.location_x, driver.location_y, ride.pickup_x, ride.pickup_y)
            if d < best_distance:
                best_distance = d
                best = driver
        return best

class PooledMatchingStrategy(MatchingStrategy):
    def __init__(self, max_detour_distance):
        self.max_detour_distance = max_detour_distance

    def compute_detour(self, driver, ride):
        original_distance = distance(driver.active_pickup_x, driver.active_pickup_y, driver.active_dropoff_x, driver.active_dropoff_y)
        to_new_pickup = distance(driver.active_pickup_x, driver.active_pickup_y, ride.pickup_x, ride.pickup_y)
        across_new_ride = distance(ride.pickup_x, ride.pickup_y, ride.dropoff_x, ride.dropoff_y)
        to_original_dropoff = distance(ride.dropoff_x, ride.dropoff_y, driver.active_dropoff_x, driver.active_dropoff_y)
        new_distance = to_new_pickup + across_new_ride + to_original_dropoff
        return new_distance-original_distance

    def find_driver(self, ride, drivers):
        best_pool_candidate = None
        best_detour = float("inf")
        for driver in drivers:
            if driver.is_empty() or not driver.has_spare_seat():
                continue
            detour = self.compute_detour(driver, ride)
            if detour <= self.max_detour_distance and detour < best_detour:
                best_detour = detour
                best_pool_candidate = driver
        if best_pool_candidate is not None:
            return best_pool_candidate
        return DirectMatchingStrategy().find_driver(ride, drivers)

class RideObserver:
    def on_ride_matched(self, ride, driver): raise NotImplementedError
    def on_match_failed(self, ride_id, reason): raise NotImplementedError
    def on_ride_completed(self, ride): raise NotImplementedError

class ConsoleRideObserver(RideObserver):
    def on_ride_matched(self, ride, driver):
        print(f"Ride {ride.ride_id} matched to {driver.driver_id}, riders now {driver.current_riders}")

    def on_match_failed(self, ride_id, reason):
        print(f"Match failed for {ride_id}: {reason}")

    def on_ride_completed(self, ride):
        print(f"Ride {ride.ride_id} completed")

def main():
    service = RideDispatchService(3.0)
    service.add_observer(ConsoleRideObserver())
    factory = RideIdFactory()
    service.add_driver(Driver("D1", 0.0, 0.0, 2))
    service.add_driver(Driver("D2", 20.0, 20.0, 1))

    alice = service.request_ride("Alice", 1.0, 1.0, 5.0, 5.0, RideType.POOLED, factory)
    service.request_ride("Bob", 20.0, 20.0, 25.0, 20.0, RideType.SOLO, factory)

    try:
        service.request_ride("Carol", 2.0, 2.0, 4.0, 4.0, RideType.SOLO, factory)
    except NoDriverAvailableException as e:
        print(f"Caught expected: {e}")
    carol = service.pool_manually("RIDE3", "D1", factory)

    try:
        service.request_ride("Dan", 21.0, 21.0, 22.0, 22.0, RideType.POOLED, factory)
    except NoDriverAvailableException as e:
        print(f"Caught expected: {e}")
    try:
        service.pool_manually("RIDE4", "D2", factory)
    except DetourLimitExceededException as e:
        print(f"Caught expected: {e}")

    print(f"Alice fare: {service.calculate_fare(alice.ride_id)}")
    print(f"Carol fare: {service.calculate_fare(carol.ride_id)}")

    service.complete_ride(alice.ride_id)
    try:
        service.complete_ride(alice.ride_id)
    except InvalidRideStateException as e:
        print(f"Caught expected: {e}")
    print(f"Carol fare after Alice left: {service.calculate_fare(carol.ride_id)}")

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
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using namespace std;

enum class RideType { SOLO, POOLED };
enum class RideStatus { REQUESTED, MATCHED, COMPLETED };

class Driver {
public:
    string driverId;
    double locationX;
    double locationY;
    int capacity;
    int currentRiders;
    double activePickupX;
    double activePickupY;
    double activeDropoffX;
    double activeDropoffY;

    Driver() : locationX(0.0), locationY(0.0), capacity(0), currentRiders(0),
               activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}
    Driver(string id, double x, double y, int cap)
        : driverId(id), locationX(x), locationY(y), capacity(cap), currentRiders(0),
          activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}

    bool isEmpty() { return currentRiders == 0; }
    bool hasSpareSeat() { return currentRiders < capacity; }

    void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        activePickupX = pickupX;
        activePickupY = pickupY;
        activeDropoffX = dropoffX;
        activeDropoffY = dropoffY;
        currentRiders = 1;
    }

    void addPooledRider() { currentRiders++; }
    void removeRider() { currentRiders--; }
};

class Ride {
public:
    string rideId;
    string riderName;
    double pickupX;
    double pickupY;
    double dropoffX;
    double dropoffY;
    RideType type;
    string assignedDriverId;
    RideStatus status;

    Ride() : pickupX(0.0), pickupY(0.0), dropoffX(0.0), dropoffY(0.0), type(RideType::SOLO), status(RideStatus::REQUESTED) {}
    Ride(string id, string rider, double pX, double pY, double dX, double dY, RideType t)
        : rideId(id), riderName(rider), pickupX(pX), pickupY(pY), dropoffX(dX), dropoffY(dY), type(t), status(RideStatus::REQUESTED) {}
};

class RideIdFactory {
    int rideCounter = 0;

public:
    string nextRideId() {
        rideCounter++;
        return "RIDE" + to_string(rideCounter);
    }
};

double distanceBetween(double x1, double y1, double x2, double y2) {
    double dx = x2-x1;
    double dy = y2-y1;
    return sqrt(dx * dx + dy * dy);
}

class MatchingStrategy {
public:
    virtual Driver* findDriver(Ride& ride, vector<Driver*>& drivers) = 0;
    virtual ~MatchingStrategy() {}
};

class DirectMatchingStrategy : public MatchingStrategy {
public:
    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* best = nullptr;
        double bestDistance = 1e18;
        for (auto* driver : drivers) {
            if (!driver->isEmpty()) continue;
            double d = distanceBetween(driver->locationX, driver->locationY, ride.pickupX, ride.pickupY);
            if (d < bestDistance) {
                bestDistance = d;
                best = driver;
            }
        }
        return best;
    }
};

class PooledMatchingStrategy : public MatchingStrategy {
    double maxDetourDistance;

public:
    PooledMatchingStrategy(double maxDetour) : maxDetourDistance(maxDetour) {}

    double getMaxDetourDistance() { return maxDetourDistance; }

    double computeDetour(Driver& driver, Ride& ride) {
        double originalDistance = distanceBetween(driver.activePickupX, driver.activePickupY, driver.activeDropoffX, driver.activeDropoffY);
        double toNewPickup = distanceBetween(driver.activePickupX, driver.activePickupY, ride.pickupX, ride.pickupY);
        double acrossNewRide = distanceBetween(ride.pickupX, ride.pickupY, ride.dropoffX, ride.dropoffY);
        double toOriginalDropoff = distanceBetween(ride.dropoffX, ride.dropoffY, driver.activeDropoffX, driver.activeDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance-originalDistance;
    }

    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* bestPoolCandidate = nullptr;
        double bestDetour = 1e18;
        for (auto* driver : drivers) {
            if (driver->isEmpty() || !driver->hasSpareSeat()) continue;
            double detour = computeDetour(*driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour) {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != nullptr) return bestPoolCandidate;
        DirectMatchingStrategy direct;
        return direct.findDriver(ride, drivers);
    }
};

class RideObserver {
public:
    virtual void onRideMatched(const Ride& ride, const Driver& driver) = 0;
    virtual void onMatchFailed(const string& rideId, const string& reason) = 0;
    virtual void onRideCompleted(const Ride& ride) = 0;
    virtual ~RideObserver() {}
};

class ConsoleRideObserver : public RideObserver {
public:
    void onRideMatched(const Ride& ride, const Driver& driver) override {
        cout << "Ride " << ride.rideId << " matched to " << driver.driverId << ", riders now " << driver.currentRiders << endl;
    }
    void onMatchFailed(const string& rideId, const string& reason) override {
        cout << "Match failed for " << rideId << ": " << reason << endl;
    }
    void onRideCompleted(const Ride& ride) override {
        cout << "Ride " << ride.rideId << " completed" << endl;
    }
};

string formatDouble(double value) {
    char buffer[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buffer, sizeof(buffer), "%.*g", precision, value);
        if (strtod(buffer, nullptr) == value) break;
    }
    string text = buffer;
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

// Custom exceptions for the realistic failure modes.
class NoDriverAvailableException : public runtime_error {
public: NoDriverAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidRideStateException : public runtime_error {
public: InvalidRideStateException(const string& msg) : runtime_error(msg) {}
};
class DetourLimitExceededException : public runtime_error {
public: DetourLimitExceededException(const string& msg) : runtime_error(msg) {}
};

// The core ride matching engine tying every piece together.
class RideDispatchService {
    static constexpr double BASE_FARE = 5.0;             // flat fare component
    static constexpr double PER_KM_RATE = 2.0;              // distance based fare component
    static constexpr double POOL_DISCOUNT = 0.8;               // multiplier applied when a ride ends up shared
    map<string, Driver> drivers;                                  // driverId -> Driver
    map<string, Ride> rides;                                         // rideId -> Ride
    PooledMatchingStrategy pooledMatchingStrategy;                      // shared instance, so its detour limit is reused
    vector<shared_ptr<RideObserver>> observers;                            // listeners

    shared_ptr<MatchingStrategy> strategyFor(RideType type) {
        if (type == RideType::SOLO) return make_shared<DirectMatchingStrategy>(); // solo never pools
        return shared_ptr<MatchingStrategy>(&pooledMatchingStrategy, [](MatchingStrategy*){}); // pooled reuses the shared instance, no-op deleter since it is not heap owned
    }

public:
    RideDispatchService(double maxDetourDistance) : pooledMatchingStrategy(maxDetourDistance) {} // configure the detour tolerance once

    void addDriver(Driver driver) { drivers[driver.driverId] = driver; }        // register a driver
    void addObserver(shared_ptr<RideObserver> observer) { observers.push_back(observer); } // register a listener

    Ride requestRide(string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory& factory) {
        string rideId = factory.nextRideId();                                                // build id
        Ride ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);               // build the ride
        rides[rideId] = ride;                                                                      // register it
        auto strategy = strategyFor(type);                                                           // pick the matching algorithm for this type
        vector<Driver*> pointers;                                                                        // strategy needs pointers so it can mutate occupancy
        for (auto& pair : drivers) pointers.push_back(&pair.second);                                        // collect every registered driver
        Driver* driver = strategy->findDriver(ride, pointers);                                                // ask it for a driver
        if (driver == nullptr) {                                                                                // nobody qualifies
            for (auto& obs : observers) obs->onMatchFailed(rideId, "No driver available");
            throw NoDriverAvailableException("No driver available for ride " + rideId);
        }
        if (driver->isEmpty()) driver->assignFresh(pickupX, pickupY, dropoffX, dropoffY); // this driver's first rider defines the reference route
        else driver->addPooledRider();                                                      // otherwise this rider joins the existing reference route
        Ride& storedRide = rides.at(rideId);                                                  // work against the stored copy
        storedRide.assignedDriverId = driver->driverId;                                          // record the assignment
        storedRide.status = RideStatus::MATCHED;                                                    // advance the lifecycle
        for (auto& obs : observers) obs->onRideMatched(storedRide, *driver);                           // notify
        return storedRide; // hand back the now-matched ride
    }

    Ride poolManually(string rideId, string driverId, RideIdFactory& factory) {
        Ride& ride = rides.at(rideId);                                                // the ride to pool
        Driver& driver = drivers.at(driverId);                                           // the requested driver
        if (driver.isEmpty() || !driver.hasSpareSeat()) {                                   // must already be occupied with room, or this is not a pooling case
            throw DetourLimitExceededException("Driver " + driverId + " is not a valid pooling target");
        }
        double detour = pooledMatchingStrategy.computeDetour(driver, ride);                    // extra distance this insertion would add
        if (detour > pooledMatchingStrategy.getMaxDetourDistance()) {
            throw DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + formatDouble(detour));
        }
        driver.addPooledRider();                                                                 // this rider joins the existing reference route
        ride.assignedDriverId = driverId;                                                           // record the assignment
        ride.status = RideStatus::MATCHED;                                                            // advance the lifecycle
        for (auto& obs : observers) obs->onRideMatched(ride, driver);                                    // notify
        return ride; // hand back the now-matched ride
    }

    double calculateFare(string rideId) {
        Ride& ride = rides.at(rideId);                                                    // the ride to price
        Driver& driver = drivers.at(ride.assignedDriverId);                                   // its assigned driver
        double tripDistance = distanceBetween(ride.pickupX, ride.pickupY, ride.dropoffX, ride.dropoffY); // direct trip distance
        double fare = BASE_FARE + PER_KM_RATE * tripDistance;                                       // base plus distance based component
        if (driver.currentRiders > 1) fare *= POOL_DISCOUNT;                                            // apply the pooled discount if actually shared
        return fare; // the computed price
    }

    Ride completeRide(string rideId) {
        Ride& ride = rides.at(rideId);                                        // the ride to complete
        if (ride.status != RideStatus::MATCHED) {                                // must currently be matched
            throw InvalidRideStateException("Ride " + rideId + " is not matched, cannot be completed");
        }
        Driver& driver = drivers.at(ride.assignedDriverId);                        // its assigned driver
        driver.removeRider();                                                         // free up their seat
        ride.status = RideStatus::COMPLETED;                                             // advance the lifecycle
        for (auto& obs : observers) obs->onRideCompleted(ride);                             // notify
        return ride; // hand back the updated ride
    }
};

int main() {
    RideDispatchService service(3.0);
    service.addObserver(make_shared<ConsoleRideObserver>());
    RideIdFactory factory;
    service.addDriver(Driver("D1", 0.0, 0.0, 2));
    service.addDriver(Driver("D2", 20.0, 20.0, 1));

    Ride alice = service.requestRide("Alice", 1.0, 1.0, 5.0, 5.0, RideType::POOLED, factory);
    service.requestRide("Bob", 20.0, 20.0, 25.0, 20.0, RideType::SOLO, factory);

    try {
        service.requestRide("Carol", 2.0, 2.0, 4.0, 4.0, RideType::SOLO, factory);
    } catch (NoDriverAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    Ride carol = service.poolManually("RIDE3", "D1", factory);

    try {
        service.requestRide("Dan", 21.0, 21.0, 22.0, 22.0, RideType::POOLED, factory);
    } catch (NoDriverAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        service.poolManually("RIDE4", "D2", factory);
    } catch (DetourLimitExceededException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Alice fare: " << formatDouble(service.calculateFare(alice.rideId)) << endl;
    cout << "Carol fare: " << formatDouble(service.calculateFare(carol.rideId)) << endl;

    service.completeRide(alice.rideId);
    try {
        service.completeRide(alice.rideId);
    } catch (InvalidRideStateException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    cout << "Carol fare after Alice left: " << formatDouble(service.calculateFare(carol.rideId)) << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
	"sync"
)

type RideType string

const (
	Solo   RideType = "SOLO"
	Pooled RideType = "POOLED"
)

type RideStatus string

const (
	Requested RideStatus = "REQUESTED"
	Matched   RideStatus = "MATCHED"
	Completed RideStatus = "COMPLETED"
)

type Driver struct {
	driverID       string
	locationX      float64
	locationY      float64
	capacity       int
	currentRiders  int
	activePickupX  float64
	activePickupY  float64
	activeDropoffX float64
	activeDropoffY float64
}

func NewDriver(driverID string, locationX, locationY float64, capacity int) *Driver {
	return &Driver{driverID: driverID, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (d *Driver) DriverID() string        { return d.driverID }
func (d *Driver) LocationX() float64      { return d.locationX }
func (d *Driver) LocationY() float64      { return d.locationY }
func (d *Driver) Capacity() int           { return d.capacity }
func (d *Driver) CurrentRiders() int      { return d.currentRiders }
func (d *Driver) IsEmpty() bool           { return d.currentRiders == 0 }
func (d *Driver) HasSpareSeat() bool      { return d.currentRiders < d.capacity }
func (d *Driver) ActivePickupX() float64  { return d.activePickupX }
func (d *Driver) ActivePickupY() float64  { return d.activePickupY }
func (d *Driver) ActiveDropoffX() float64 { return d.activeDropoffX }
func (d *Driver) ActiveDropoffY() float64 { return d.activeDropoffY }

func (d *Driver) AssignFresh(pickupX, pickupY, dropoffX, dropoffY float64) {
	d.activePickupX = pickupX
	d.activePickupY = pickupY
	d.activeDropoffX = dropoffX
	d.activeDropoffY = dropoffY
	d.currentRiders = 1
}

func (d *Driver) AddPooledRider() { d.currentRiders++ }
func (d *Driver) RemoveRider()    { d.currentRiders-- }

type Ride struct {
	rideID           string
	riderName        string
	pickupX          float64
	pickupY          float64
	dropoffX         float64
	dropoffY         float64
	rideType         RideType
	assignedDriverID string
	status           RideStatus
}

func NewRide(rideID, riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType) *Ride {
	return &Ride{rideID: rideID, riderName: riderName, pickupX: pickupX, pickupY: pickupY, dropoffX: dropoffX, dropoffY: dropoffY, rideType: rideType, status: Requested}
}

func (r *Ride) RideID() string                      { return r.rideID }
func (r *Ride) RiderName() string                   { return r.riderName }
func (r *Ride) PickupX() float64                    { return r.pickupX }
func (r *Ride) PickupY() float64                    { return r.pickupY }
func (r *Ride) DropoffX() float64                   { return r.dropoffX }
func (r *Ride) DropoffY() float64                   { return r.dropoffY }
func (r *Ride) Type() RideType                      { return r.rideType }
func (r *Ride) AssignedDriverID() string            { return r.assignedDriverID }
func (r *Ride) SetAssignedDriverID(driverID string) { r.assignedDriverID = driverID }
func (r *Ride) Status() RideStatus                  { return r.status }
func (r *Ride) SetStatus(status RideStatus)         { r.status = status }

type RideIDFactory struct {
	rideCounter int
}

func (f *RideIDFactory) NextRideID() string {
	f.rideCounter++
	return fmt.Sprintf("RIDE%d", f.rideCounter)
}

func Distance(x1, y1, x2, y2 float64) float64 {
	dx := x2 - x1
	dy := y2 - y1
	return math.Sqrt(float64(dx*dx) + float64(dy*dy))
}

type MatchingStrategy interface {
	FindDriver(ride *Ride, drivers []*Driver) *Driver
}

type DirectMatchingStrategy struct{}

func (s DirectMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var best *Driver
	bestDistance := math.MaxFloat64
	for _, driver := range drivers {
		if !driver.IsEmpty() {
			continue
		}
		distance := Distance(driver.LocationX(), driver.LocationY(), ride.PickupX(), ride.PickupY())
		if distance < bestDistance {
			bestDistance = distance
			best = driver
		}
	}
	return best
}

type PooledMatchingStrategy struct {
	maxDetourDistance float64
}

func NewPooledMatchingStrategy(maxDetourDistance float64) *PooledMatchingStrategy {
	return &PooledMatchingStrategy{maxDetourDistance: maxDetourDistance}
}

func (s *PooledMatchingStrategy) ComputeDetour(driver *Driver, ride *Ride) float64 {
	originalDistance := Distance(driver.ActivePickupX(), driver.ActivePickupY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	toNewPickup := Distance(driver.ActivePickupX(), driver.ActivePickupY(), ride.PickupX(), ride.PickupY())
	acrossNewRide := Distance(ride.PickupX(), ride.PickupY(), ride.DropoffX(), ride.DropoffY())
	toOriginalDropoff := Distance(ride.DropoffX(), ride.DropoffY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	newDistance := toNewPickup + acrossNewRide + toOriginalDropoff
	return newDistance - originalDistance
}

func (s *PooledMatchingStrategy) MaxDetourDistance() float64 { return s.maxDetourDistance }

func (s *PooledMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var bestPoolCandidate *Driver
	bestDetour := math.MaxFloat64
	for _, driver := range drivers {
		if driver.IsEmpty() || !driver.HasSpareSeat() {
			continue
		}
		detour := s.ComputeDetour(driver, ride)
		if detour <= s.maxDetourDistance && detour < bestDetour {
			bestDetour = detour
			bestPoolCandidate = driver
		}
	}
	if bestPoolCandidate != nil {
		return bestPoolCandidate
	}
	return DirectMatchingStrategy{}.FindDriver(ride, drivers)
}

type RideObserver interface {
	OnRideMatched(ride *Ride, driver *Driver)
	OnMatchFailed(rideID, reason string)
	OnRideCompleted(ride *Ride)
}

type ConsoleRideObserver struct{}

func (o ConsoleRideObserver) OnRideMatched(ride *Ride, driver *Driver) {
	fmt.Printf("Ride %s matched to %s, riders now %d\n", ride.RideID(), driver.DriverID(), driver.CurrentRiders())
}

func (o ConsoleRideObserver) OnMatchFailed(rideID, reason string) {
	fmt.Printf("Match failed for %s: %s\n", rideID, reason)
}

func (o ConsoleRideObserver) OnRideCompleted(ride *Ride) {
	fmt.Printf("Ride %s completed\n", ride.RideID())
}

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type NoDriverAvailableException struct{ msg string }

func (e *NoDriverAvailableException) Error() string { return e.msg }

type InvalidRideStateException struct{ msg string }

func (e *InvalidRideStateException) Error() string { return e.msg }

type DetourLimitExceededException struct{ msg string }

func (e *DetourLimitExceededException) Error() string { return e.msg }

const (
	baseFare     = 5.0
	perKmRate    = 2.0
	poolDiscount = 0.8
)

type RideDispatchService struct {
	mu                     sync.Mutex
	drivers                map[string]*Driver
	driverOrder            []string
	rides                  map[string]*Ride
	pooledMatchingStrategy *PooledMatchingStrategy
	observers              []RideObserver
}

func NewRideDispatchService(maxDetourDistance float64) *RideDispatchService {
	return &RideDispatchService{
		drivers:                map[string]*Driver{},
		rides:                  map[string]*Ride{},
		pooledMatchingStrategy: NewPooledMatchingStrategy(maxDetourDistance),
	}
}

func (s *RideDispatchService) AddDriver(driver *Driver) {
	if _, ok := s.drivers[driver.DriverID()]; !ok {
		s.driverOrder = append(s.driverOrder, driver.DriverID())
	}
	s.drivers[driver.DriverID()] = driver
}

func (s *RideDispatchService) AddObserver(observer RideObserver) {
	s.observers = append(s.observers, observer)
}

func (s *RideDispatchService) driverList() []*Driver {
	list := make([]*Driver, 0, len(s.driverOrder))
	for _, id := range s.driverOrder {
		list = append(list, s.drivers[id])
	}
	return list
}

func (s *RideDispatchService) strategyFor(rideType RideType) MatchingStrategy {
	if rideType == Solo {
		return DirectMatchingStrategy{}
	}
	return s.pooledMatchingStrategy
}

func (s *RideDispatchService) RequestRide(riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType, factory *RideIDFactory) (*Ride, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rideID := factory.NextRideID()
	ride := NewRide(rideID, riderName, pickupX, pickupY, dropoffX, dropoffY, rideType)
	s.rides[rideID] = ride
	strategy := s.strategyFor(rideType)
	driver := strategy.FindDriver(ride, s.driverList())
	if driver == nil {
		for _, obs := range s.observers {
			obs.OnMatchFailed(rideID, "No driver available")
		}
		return nil, &NoDriverAvailableException{"No driver available for ride " + rideID}
	}
	if driver.IsEmpty() {
		driver.AssignFresh(pickupX, pickupY, dropoffX, dropoffY)
	} else {
		driver.AddPooledRider()
	}
	ride.SetAssignedDriverID(driver.DriverID())
	ride.SetStatus(Matched)
	for _, obs := range s.observers {
		obs.OnRideMatched(ride, driver)
	}
	return ride, nil
}

func (s *RideDispatchService) PoolManually(rideID, driverID string, factory *RideIDFactory) (*Ride, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	ride := s.rides[rideID]
	driver := s.drivers[driverID]
	if driver.IsEmpty() || !driver.HasSpareSeat() {
		return nil, &DetourLimitExceededException{"Driver " + driverID + " is not a valid pooling target"}
	}
	detour := s.pooledMatchingStrategy.ComputeDetour(driver, ride)
	if detour > s.pooledMatchingStrategy.MaxDetourDistance() {
		return nil, &DetourLimitExceededException{"Pooling onto " + driverID + " would add a detour of " + formatDouble(detour)}
	}
	driver.AddPooledRider()
	ride.SetAssignedDriverID(driverID)
	ride.SetStatus(Matched)
	for _, obs := range s.observers {
		obs.OnRideMatched(ride, driver)
	}
	return ride, nil
}

func (s *RideDispatchService) CalculateFare(rideID string) float64 {
	ride := s.rides[rideID]
	driver := s.drivers[ride.AssignedDriverID()]
	distance := Distance(ride.PickupX(), ride.PickupY(), ride.DropoffX(), ride.DropoffY())
	fare := baseFare + float64(perKmRate*distance)
	if driver.CurrentRiders() > 1 {
		fare *= poolDiscount
	}
	return fare
}

func (s *RideDispatchService) CompleteRide(rideID string) (*Ride, error) {
	ride := s.rides[rideID]
	if ride.Status() != Matched {
		return nil, &InvalidRideStateException{"Ride " + rideID + " is not matched, cannot be completed"}
	}
	driver := s.drivers[ride.AssignedDriverID()]
	driver.RemoveRider()
	ride.SetStatus(Completed)
	for _, obs := range s.observers {
		obs.OnRideCompleted(ride)
	}
	return ride, nil
}

func main() {
	service := NewRideDispatchService(3.0)
	service.AddObserver(ConsoleRideObserver{})
	factory := &RideIDFactory{}
	service.AddDriver(NewDriver("D1", 0.0, 0.0, 2))
	service.AddDriver(NewDriver("D2", 20.0, 20.0, 1))

	alice, _ := service.RequestRide("Alice", 1.0, 1.0, 5.0, 5.0, Pooled, factory)
	service.RequestRide("Bob", 20.0, 20.0, 25.0, 20.0, Solo, factory)

	if _, err := service.RequestRide("Carol", 2.0, 2.0, 4.0, 4.0, Solo, factory); err != nil {
		if e, ok := err.(*NoDriverAvailableException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
	carol, _ := service.PoolManually("RIDE3", "D1", factory)

	if _, err := service.RequestRide("Dan", 21.0, 21.0, 22.0, 22.0, Pooled, factory); err != nil {
		if e, ok := err.(*NoDriverAvailableException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
	if _, err := service.PoolManually("RIDE4", "D2", factory); err != nil {
		if e, ok := err.(*DetourLimitExceededException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	fmt.Println("Alice fare: " + formatDouble(service.CalculateFare(alice.RideID())))
	fmt.Println("Carol fare: " + formatDouble(service.CalculateFare(carol.RideID())))

	service.CompleteRide(alice.RideID())
	if _, err := service.CompleteRide(alice.RideID()); err != nil {
		if e, ok := err.(*InvalidRideStateException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
	fmt.Println("Carol fare after Alice left: " + formatDouble(service.CalculateFare(carol.RideID())))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        RideDispatchService service = new RideDispatchService(3.0);
        service.AddObserver(new ConsoleRideObserver());
        RideIdFactory factory = new RideIdFactory();
        service.AddDriver(new Driver("D1", 0.0, 0.0, 2));
        service.AddDriver(new Driver("D2", 20.0, 20.0, 1));

        Ride alice = service.RequestRide("Alice", 1.0, 1.0, 5.0, 5.0, RideType.POOLED, factory);
        service.RequestRide("Bob", 20.0, 20.0, 25.0, 20.0, RideType.SOLO, factory);

        try
        {
            service.RequestRide("Carol", 2.0, 2.0, 4.0, 4.0, RideType.SOLO, factory);
        }
        catch (NoDriverAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        Ride carol = service.PoolManually("RIDE3", "D1", factory);

        try
        {
            service.RequestRide("Dan", 21.0, 21.0, 22.0, 22.0, RideType.POOLED, factory);
        }
        catch (NoDriverAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            service.PoolManually("RIDE4", "D2", factory);
        }
        catch (DetourLimitExceededException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Alice fare: " + NumberFormat.Format(service.CalculateFare(alice.RideId)));
        Console.WriteLine("Carol fare: " + NumberFormat.Format(service.CalculateFare(carol.RideId)));

        service.CompleteRide(alice.RideId);
        try
        {
            service.CompleteRide(alice.RideId);
        }
        catch (InvalidRideStateException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        Console.WriteLine("Carol fare after Alice left: " + NumberFormat.Format(service.CalculateFare(carol.RideId)));
    }
}

enum RideType { SOLO, POOLED }

enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver
{
    public string DriverId { get; private set; }
    public double LocationX { get; private set; }
    public double LocationY { get; private set; }
    public int Capacity { get; private set; }
    public int CurrentRiders { get; private set; }
    public double ActivePickupX { get; private set; }
    public double ActivePickupY { get; private set; }
    public double ActiveDropoffX { get; private set; }
    public double ActiveDropoffY { get; private set; }

    public Driver(string driverId, double locationX, double locationY, int capacity)
    {
        DriverId = driverId;
        LocationX = locationX;
        LocationY = locationY;
        Capacity = capacity;
        CurrentRiders = 0;
    }

    public bool IsEmpty() { return CurrentRiders == 0; }
    public bool HasSpareSeat() { return CurrentRiders < Capacity; }

    public void AssignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY)
    {
        ActivePickupX = pickupX;
        ActivePickupY = pickupY;
        ActiveDropoffX = dropoffX;
        ActiveDropoffY = dropoffY;
        CurrentRiders = 1;
    }

    public void AddPooledRider() { CurrentRiders++; }
    public void RemoveRider() { CurrentRiders--; }
}

class Ride
{
    public string RideId { get; private set; }
    public string RiderName { get; private set; }
    public double PickupX { get; private set; }
    public double PickupY { get; private set; }
    public double DropoffX { get; private set; }
    public double DropoffY { get; private set; }
    public RideType Type { get; private set; }
    public string AssignedDriverId { get; set; }
    public RideStatus Status { get; set; }

    public Ride(string rideId, string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type)
    {
        RideId = rideId;
        RiderName = riderName;
        PickupX = pickupX;
        PickupY = pickupY;
        DropoffX = dropoffX;
        DropoffY = dropoffY;
        Type = type;
        Status = RideStatus.REQUESTED;
    }
}

class RideIdFactory
{
    private int rideCounter = 0;

    public string NextRideId()
    {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

static class DistanceUtil
{
    public static double Distance(double x1, double y1, double x2, double y2)
    {
        double dx = x2 - x1;
        double dy = y2 - y1;
        return Math.Sqrt(dx * dx + dy * dy);
    }
}

static class NumberFormat
{
    public static string Format(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        for (int precision = 1; precision <= 17; precision++)
        {
            string candidate = value.ToString("G" + precision, CultureInfo.InvariantCulture);
            if (double.Parse(candidate, CultureInfo.InvariantCulture) == value)
            {
                text = candidate;
                break;
            }
        }
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0) text += ".0";
        return text;
    }
}

interface MatchingStrategy
{
    Driver FindDriver(Ride ride, IEnumerable<Driver> drivers);
}

class DirectMatchingStrategy : MatchingStrategy
{
    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver best = null;
        double bestDistance = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (!driver.IsEmpty()) continue;
            double distance = DistanceUtil.Distance(driver.LocationX, driver.LocationY, ride.PickupX, ride.PickupY);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = driver;
            }
        }
        return best;
    }
}

class PooledMatchingStrategy : MatchingStrategy
{
    private readonly double maxDetourDistance;

    public PooledMatchingStrategy(double maxDetourDistance)
    {
        this.maxDetourDistance = maxDetourDistance;
    }

    public double MaxDetourDistance { get { return maxDetourDistance; } }

    public double ComputeDetour(Driver driver, Ride ride)
    {
        double originalDistance = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double toNewPickup = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, ride.PickupX, ride.PickupY);
        double acrossNewRide = DistanceUtil.Distance(ride.PickupX, ride.PickupY, ride.DropoffX, ride.DropoffY);
        double toOriginalDropoff = DistanceUtil.Distance(ride.DropoffX, ride.DropoffY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance - originalDistance;
    }

    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver bestPoolCandidate = null;
        double bestDetour = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (driver.IsEmpty() || !driver.HasSpareSeat()) continue;
            double detour = ComputeDetour(driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour)
            {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate;
        return new DirectMatchingStrategy().FindDriver(ride, drivers);
    }
}

interface RideObserver
{
    void OnRideMatched(Ride ride, Driver driver);
    void OnMatchFailed(string rideId, string reason);
    void OnRideCompleted(Ride ride);
}

class ConsoleRideObserver : RideObserver
{
    public void OnRideMatched(Ride ride, Driver driver)
    {
        Console.WriteLine("Ride " + ride.RideId + " matched to " + driver.DriverId + ", riders now " + driver.CurrentRiders);
    }

    public void OnMatchFailed(string rideId, string reason)
    {
        Console.WriteLine("Match failed for " + rideId + ": " + reason);
    }

    public void OnRideCompleted(Ride ride)
    {
        Console.WriteLine("Ride " + ride.RideId + " completed");
    }
}

class NoDriverAvailableException : Exception
{
    public NoDriverAvailableException(string msg) : base(msg) { }
}

class InvalidRideStateException : Exception
{
    public InvalidRideStateException(string msg) : base(msg) { }
}

class DetourLimitExceededException : Exception
{
    public DetourLimitExceededException(string msg) : base(msg) { }
}

class RideDispatchService
{
    private const double BASE_FARE = 5.0;
    private const double PER_KM_RATE = 2.0;
    private const double POOL_DISCOUNT = 0.8;
    private readonly SortedDictionary<string, Driver> drivers = new SortedDictionary<string, Driver>(StringComparer.Ordinal);
    private readonly Dictionary<string, Ride> rides = new Dictionary<string, Ride>();
    private readonly PooledMatchingStrategy pooledMatchingStrategy;
    private readonly List<RideObserver> observers = new List<RideObserver>();
    private readonly object syncRoot = new object();

    public RideDispatchService(double maxDetourDistance)
    {
        pooledMatchingStrategy = new PooledMatchingStrategy(maxDetourDistance);
    }

    public void AddDriver(Driver driver) { drivers[driver.DriverId] = driver; }
    public void AddObserver(RideObserver observer) { observers.Add(observer); }

    private MatchingStrategy StrategyFor(RideType type)
    {
        if (type == RideType.SOLO) return new DirectMatchingStrategy();
        return pooledMatchingStrategy;
    }

    public Ride RequestRide(string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory factory)
    {
        lock (syncRoot)
        {
            string rideId = factory.NextRideId();
            Ride ride = new Ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);
            rides[rideId] = ride;
            MatchingStrategy strategy = StrategyFor(type);
            Driver driver = strategy.FindDriver(ride, drivers.Values);
            if (driver == null)
            {
                foreach (RideObserver obs in observers) obs.OnMatchFailed(rideId, "No driver available");
                throw new NoDriverAvailableException("No driver available for ride " + rideId);
            }
            if (driver.IsEmpty()) driver.AssignFresh(pickupX, pickupY, dropoffX, dropoffY);
            else driver.AddPooledRider();
            ride.AssignedDriverId = driver.DriverId;
            ride.Status = RideStatus.MATCHED;
            foreach (RideObserver obs in observers) obs.OnRideMatched(ride, driver);
            return ride;
        }
    }

    public Ride PoolManually(string rideId, string driverId, RideIdFactory factory)
    {
        lock (syncRoot)
        {
            Ride ride = rides[rideId];
            Driver driver = drivers[driverId];
            if (driver.IsEmpty() || !driver.HasSpareSeat())
            {
                throw new DetourLimitExceededException("Driver " + driverId + " is" + " not a valid pooling target");
            }
            double detour = pooledMatchingStrategy.ComputeDetour(driver, ride);
            if (detour > pooledMatchingStrategy.MaxDetourDistance)
            {
                throw new DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + NumberFormat.Format(detour));
            }
            driver.AddPooledRider();
            ride.AssignedDriverId = driverId;
            ride.Status = RideStatus.MATCHED;
            foreach (RideObserver obs in observers) obs.OnRideMatched(ride, driver);
            return ride;
        }
    }

    public double CalculateFare(string rideId)
    {
        Ride ride = rides[rideId];
        Driver driver = drivers[ride.AssignedDriverId];
        double distance = DistanceUtil.Distance(ride.PickupX, ride.PickupY, ride.DropoffX, ride.DropoffY);
        double fare = BASE_FARE + PER_KM_RATE * distance;
        if (driver.CurrentRiders > 1) fare *= POOL_DISCOUNT;
        return fare;
    }

    public Ride CompleteRide(string rideId)
    {
        Ride ride = rides[rideId];
        if (ride.Status != RideStatus.MATCHED)
        {
            throw new InvalidRideStateException("Ride " + rideId + " is" + " not matched, cannot be completed");
        }
        Driver driver = drivers[ride.AssignedDriverId];
        driver.RemoveRider();
        ride.Status = RideStatus.COMPLETED;
        foreach (RideObserver obs in observers) obs.OnRideCompleted(ride);
        return ride;
    }
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a fresh assignment, a successful pooled match, a solo rejection when only an occupied driver remains, a manual pooling rejection for exceeding the detour limit, and fare calculation with the pooled discount applied:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RideDispatchService service = new RideDispatchService(3.0);
        service.addObserver(new ConsoleRideObserver());
        RideIdFactory factory = new RideIdFactory();

        Driver d1 = new Driver("D1", 0.0, 0.0, 2);
        Driver d2 = new Driver("D2", 10.0, 10.0, 2);
        service.addDriver(d1);
        service.addDriver(d2);

        Ride alice = service.requestRide("Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED, factory);
        Ride bob = service.requestRide("Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED, factory);
        Ride carol = service.requestRide("Carol", 11.0, 11.0, 13.0, 13.0, RideType.POOLED, factory);

        try {
            service.requestRide("Dave", 10.5, 10.5, 12.0, 12.0, RideType.SOLO, factory);
        } catch (NoDriverAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Alice fare: " + service.calculateFare(alice.getRideId()));
        System.out.println("Bob fare: " + service.calculateFare(bob.getRideId()));
        System.out.println("Carol fare: " + service.calculateFare(carol.getRideId()));

        Driver d3 = new Driver("D3", 50.0, 50.0, 2);
        service.addDriver(d3);

        Ride eve = service.requestRide("Eve", 50.0, 50.0, 60.0, 60.0, RideType.POOLED, factory);
        try {
            service.poolManually(eve.getRideId(), "D2", factory);
        } catch (DetourLimitExceededException e) {
            System.out.println("Caught expected: detour limit exceeded");
        }

        service.completeRide(alice.getRideId());
    }
}

enum RideType { SOLO, POOLED }
enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver {
    private final String driverId;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentRiders;
    private double activePickupX;
    private double activePickupY;
    private double activeDropoffX;
    private double activeDropoffY;

    public Driver(String driverId, double locationX, double locationY, int capacity) {
        this.driverId = driverId;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentRiders = 0;
    }

    public String getDriverId() { return driverId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentRiders() { return currentRiders; }
    public boolean isEmpty() { return currentRiders == 0; }
    public boolean hasSpareSeat() { return currentRiders < capacity; }
    public double getActivePickupX() { return activePickupX; }
    public double getActivePickupY() { return activePickupY; }
    public double getActiveDropoffX() { return activeDropoffX; }
    public double getActiveDropoffY() { return activeDropoffY; }

    public void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        this.activePickupX = pickupX;
        this.activePickupY = pickupY;
        this.activeDropoffX = dropoffX;
        this.activeDropoffY = dropoffY;
        this.currentRiders = 1;
    }

    public void addPooledRider() { currentRiders++; }
    public void removeRider() { currentRiders--; }
}

class Ride {
    private final String rideId;
    private final String riderName;
    private final double pickupX;
    private final double pickupY;
    private final double dropoffX;
    private final double dropoffY;
    private final RideType type;
    private String assignedDriverId;
    private RideStatus status;

    public Ride(String rideId, String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type) {
        this.rideId = rideId;
        this.riderName = riderName;
        this.pickupX = pickupX;
        this.pickupY = pickupY;
        this.dropoffX = dropoffX;
        this.dropoffY = dropoffY;
        this.type = type;
        this.status = RideStatus.REQUESTED;
    }

    public String getRideId() { return rideId; }
    public String getRiderName() { return riderName; }
    public double getPickupX() { return pickupX; }
    public double getPickupY() { return pickupY; }
    public double getDropoffX() { return dropoffX; }
    public double getDropoffY() { return dropoffY; }
    public RideType getType() { return type; }
    public String getAssignedDriverId() { return assignedDriverId; }
    public void setAssignedDriverId(String driverId) { this.assignedDriverId = driverId; }
    public RideStatus getStatus() { return status; }
    public void setStatus(RideStatus status) { this.status = status; }
}

class RideIdFactory {
    private int rideCounter = 0;

    public String nextRideId() {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

class DistanceUtil {
    public static double distance(double x1, double y1, double x2, double y2) {
        double dx = x2-x1;
        double dy = y2-y1;
        return Math.sqrt(dx * dx + dy * dy);
    }
}

interface MatchingStrategy {
    Driver findDriver(Ride ride, Collection<Driver> drivers);
}

class DirectMatchingStrategy implements MatchingStrategy {
    @Override
    public Driver findDriver(Ride ride, Collection<Driver> drivers) {
        Driver best = null;
        double bestDistance = Double.MAX_VALUE;
        for (Driver driver : drivers) {
            if (!driver.isEmpty()) continue;
            double distance = DistanceUtil.distance(driver.getLocationX(), driver.getLocationY(), ride.getPickupX(), ride.getPickupY());
            if (distance < bestDistance) {
                bestDistance = distance;
                best = driver;
            }
        }
        return best;
    }
}

class PooledMatchingStrategy implements MatchingStrategy {
    private final double maxDetourDistance;

    public PooledMatchingStrategy(double maxDetourDistance) {
        this.maxDetourDistance = maxDetourDistance;
    }

    public double computeDetour(Driver driver, Ride ride) {
        double originalDistance = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double toNewPickup = DistanceUtil.distance(driver.getActivePickupX(), driver.getActivePickupY(), ride.getPickupX(), ride.getPickupY());
        double acrossNewRide = DistanceUtil.distance(ride.getPickupX(), ride.getPickupY(), ride.getDropoffX(), ride.getDropoffY());
        double toOriginalDropoff = DistanceUtil.distance(ride.getDropoffX(), ride.getDropoffY(), driver.getActiveDropoffX(), driver.getActiveDropoffY());
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance-originalDistance;
    }

    public double getMaxDetourDistance() { return maxDetourDistance; }

    @Override
    public Driver findDriver(Ride ride, Collection<Driver> drivers) {
        Driver bestPoolCandidate = null;
        double bestDetour = Double.MAX_VALUE;
        for (Driver driver : drivers) {
            if (driver.isEmpty() || !driver.hasSpareSeat()) continue;
            double detour = computeDetour(driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour) {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate;
        return new DirectMatchingStrategy().findDriver(ride, drivers);
    }
}

interface RideObserver {
    void onRideMatched(Ride ride, Driver driver);
    void onMatchFailed(String rideId, String reason);
    void onRideCompleted(Ride ride);
}

class ConsoleRideObserver implements RideObserver {
    @Override
    public void onRideMatched(Ride ride, Driver driver) {
        System.out.println("Ride " + ride.getRideId() + " matched to " + driver.getDriverId() + ", riders now " + driver.getCurrentRiders());
    }

    @Override
    public void onMatchFailed(String rideId, String reason) {
        System.out.println("Match failed for " + rideId + ": " + reason);
    }

    @Override
    public void onRideCompleted(Ride ride) {
        System.out.println("Ride " + ride.getRideId() + " completed");
    }
}

class NoDriverAvailableException extends RuntimeException {
    public NoDriverAvailableException(String msg) { super(msg); }
}
class InvalidRideStateException extends RuntimeException {
    public InvalidRideStateException(String msg) { super(msg); }
}
class DetourLimitExceededException extends RuntimeException {
    public DetourLimitExceededException(String msg) { super(msg); }
}

class RideDispatchService {
    private static final double BASE_FARE = 5.0;
    private static final double PER_KM_RATE = 2.0;
    private static final double POOL_DISCOUNT = 0.8;
    private final Map<String, Driver> drivers = new HashMap<>();
    private final Map<String, Ride> rides = new HashMap<>();
    private final PooledMatchingStrategy pooledMatchingStrategy;
    private final List<RideObserver> observers = new ArrayList<>();

    public RideDispatchService(double maxDetourDistance) {
        this.pooledMatchingStrategy = new PooledMatchingStrategy(maxDetourDistance);
    }

    public void addDriver(Driver driver) { drivers.put(driver.getDriverId(), driver); }
    public void addObserver(RideObserver observer) { observers.add(observer); }

    private MatchingStrategy strategyFor(RideType type) {
        return type == RideType.SOLO ? new DirectMatchingStrategy() : pooledMatchingStrategy;
    }

    public synchronized Ride requestRide(String riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory factory) {
        String rideId = factory.nextRideId();
        Ride ride = new Ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);
        rides.put(rideId, ride);
        MatchingStrategy strategy = strategyFor(type);
        Driver driver = strategy.findDriver(ride, drivers.values());
        if (driver == null) {
            for (RideObserver obs : observers) obs.onMatchFailed(rideId, "No driver available");
            throw new NoDriverAvailableException("No driver available for ride " + rideId);
        }
        if (driver.isEmpty()) driver.assignFresh(pickupX, pickupY, dropoffX, dropoffY);
        else driver.addPooledRider();
        ride.setAssignedDriverId(driver.getDriverId());
        ride.setStatus(RideStatus.MATCHED);
        for (RideObserver obs : observers) obs.onRideMatched(ride, driver);
        return ride;
    }

    public synchronized Ride poolManually(String rideId, String driverId, RideIdFactory factory) {
        Ride ride = rides.get(rideId);
        Driver driver = drivers.get(driverId);
        if (driver.isEmpty() || !driver.hasSpareSeat()) {
            throw new DetourLimitExceededException("Driver " + driverId + " is not a valid pooling target");
        }
        double detour = pooledMatchingStrategy.computeDetour(driver, ride);
        if (detour > pooledMatchingStrategy.getMaxDetourDistance()) {
            throw new DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + detour);
        }
        driver.addPooledRider();
        ride.setAssignedDriverId(driverId);
        ride.setStatus(RideStatus.MATCHED);
        for (RideObserver obs : observers) obs.onRideMatched(ride, driver);
        return ride;
    }

    public double calculateFare(String rideId) {
        Ride ride = rides.get(rideId);
        Driver driver = drivers.get(ride.getAssignedDriverId());
        double distance = DistanceUtil.distance(ride.getPickupX(), ride.getPickupY(), ride.getDropoffX(), ride.getDropoffY());
        double fare = BASE_FARE + PER_KM_RATE * distance;
        if (driver.getCurrentRiders() > 1) fare *= POOL_DISCOUNT;
        return fare;
    }

    public Ride completeRide(String rideId) {
        Ride ride = rides.get(rideId);
        if (ride.getStatus() != RideStatus.MATCHED) {
            throw new InvalidRideStateException("Ride " + rideId + " is not matched, cannot be completed");
        }
        Driver driver = drivers.get(ride.getAssignedDriverId());
        driver.removeRider();
        ride.setStatus(RideStatus.COMPLETED);
        for (RideObserver obs : observers) obs.onRideCompleted(ride);
        return ride;
    }
}
```

**python**

```python
class RideType:
    SOLO = "SOLO"
    POOLED = "POOLED"

class RideStatus:
    REQUESTED = "REQUESTED"
    MATCHED = "MATCHED"
    COMPLETED = "COMPLETED"

class Driver:
    def __init__(self, driver_id, location_x, location_y, capacity):
        self.driver_id = driver_id
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_riders = 0
        self.active_pickup_x = 0.0
        self.active_pickup_y = 0.0
        self.active_dropoff_x = 0.0
        self.active_dropoff_y = 0.0

    def is_empty(self):
        return self.current_riders == 0

    def has_spare_seat(self):
        return self.current_riders < self.capacity

    def assign_fresh(self, pickup_x, pickup_y, dropoff_x, dropoff_y):
        self.active_pickup_x = pickup_x
        self.active_pickup_y = pickup_y
        self.active_dropoff_x = dropoff_x
        self.active_dropoff_y = dropoff_y
        self.current_riders = 1

    def add_pooled_rider(self):
        self.current_riders += 1

    def remove_rider(self):
        self.current_riders -= 1

class Ride:
    def __init__(self, ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type):
        self.ride_id = ride_id
        self.rider_name = rider_name
        self.pickup_x = pickup_x
        self.pickup_y = pickup_y
        self.dropoff_x = dropoff_x
        self.dropoff_y = dropoff_y
        self.type = ride_type
        self.assigned_driver_id = None
        self.status = RideStatus.REQUESTED

class RideIdFactory:
    def __init__(self):
        self.ride_counter = 0

    def next_ride_id(self):
        self.ride_counter += 1
        return f"RIDE{self.ride_counter}"

import math

def distance(x1, y1, x2, y2):
    dx = x2-x1
    dy = y2-y1
    return math.sqrt(dx * dx + dy * dy)

class MatchingStrategy:
    def find_driver(self, ride, drivers): raise NotImplementedError

class DirectMatchingStrategy(MatchingStrategy):
    def find_driver(self, ride, drivers):
        best = None
        best_distance = float("inf")
        for driver in drivers:
            if not driver.is_empty():
                continue
            d = distance(driver.location_x, driver.location_y, ride.pickup_x, ride.pickup_y)
            if d < best_distance:
                best_distance = d
                best = driver
        return best

class PooledMatchingStrategy(MatchingStrategy):
    def __init__(self, max_detour_distance):
        self.max_detour_distance = max_detour_distance

    def compute_detour(self, driver, ride):
        original_distance = distance(driver.active_pickup_x, driver.active_pickup_y, driver.active_dropoff_x, driver.active_dropoff_y)
        to_new_pickup = distance(driver.active_pickup_x, driver.active_pickup_y, ride.pickup_x, ride.pickup_y)
        across_new_ride = distance(ride.pickup_x, ride.pickup_y, ride.dropoff_x, ride.dropoff_y)
        to_original_dropoff = distance(ride.dropoff_x, ride.dropoff_y, driver.active_dropoff_x, driver.active_dropoff_y)
        new_distance = to_new_pickup + across_new_ride + to_original_dropoff
        return new_distance-original_distance

    def find_driver(self, ride, drivers):
        best_pool_candidate = None
        best_detour = float("inf")
        for driver in drivers:
            if driver.is_empty() or not driver.has_spare_seat():
                continue
            detour = self.compute_detour(driver, ride)
            if detour <= self.max_detour_distance and detour < best_detour:
                best_detour = detour
                best_pool_candidate = driver
        if best_pool_candidate is not None:
            return best_pool_candidate
        return DirectMatchingStrategy().find_driver(ride, drivers)

class RideObserver:
    def on_ride_matched(self, ride, driver): raise NotImplementedError
    def on_match_failed(self, ride_id, reason): raise NotImplementedError
    def on_ride_completed(self, ride): raise NotImplementedError

class ConsoleRideObserver(RideObserver):
    def on_ride_matched(self, ride, driver):
        print(f"Ride {ride.ride_id} matched to {driver.driver_id}, riders now {driver.current_riders}")

    def on_match_failed(self, ride_id, reason):
        print(f"Match failed for {ride_id}: {reason}")

    def on_ride_completed(self, ride):
        print(f"Ride {ride.ride_id} completed")

class NoDriverAvailableException(Exception): pass
class InvalidRideStateException(Exception): pass
class DetourLimitExceededException(Exception): pass

class RideDispatchService:
    BASE_FARE = 5.0
    PER_KM_RATE = 2.0
    POOL_DISCOUNT = 0.8

    def __init__(self, max_detour_distance):
        self.drivers = {}
        self.rides = {}
        self.pooled_matching_strategy = PooledMatchingStrategy(max_detour_distance)
        self.observers = []

    def add_driver(self, driver):
        self.drivers[driver.driver_id] = driver

    def add_observer(self, observer):
        self.observers.append(observer)

    def _strategy_for(self, ride_type):
        return DirectMatchingStrategy() if ride_type == RideType.SOLO else self.pooled_matching_strategy

    def request_ride(self, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type, factory):
        ride_id = factory.next_ride_id()
        ride = Ride(ride_id, rider_name, pickup_x, pickup_y, dropoff_x, dropoff_y, ride_type)
        self.rides[ride_id] = ride
        strategy = self._strategy_for(ride_type)
        driver = strategy.find_driver(ride, self.drivers.values())
        if driver is None:
            for obs in self.observers:
                obs.on_match_failed(ride_id, "No driver available")
            raise NoDriverAvailableException(f"No driver available for ride {ride_id}")
        if driver.is_empty():
            driver.assign_fresh(pickup_x, pickup_y, dropoff_x, dropoff_y)
        else:
            driver.add_pooled_rider()
        ride.assigned_driver_id = driver.driver_id
        ride.status = RideStatus.MATCHED
        for obs in self.observers:
            obs.on_ride_matched(ride, driver)
        return ride

    def pool_manually(self, ride_id, driver_id, factory):
        ride = self.rides[ride_id]
        driver = self.drivers[driver_id]
        if driver.is_empty() or not driver.has_spare_seat():
            raise DetourLimitExceededException(f"Driver {driver_id} is not a valid pooling target")
        detour = self.pooled_matching_strategy.compute_detour(driver, ride)
        if detour > self.pooled_matching_strategy.max_detour_distance:
            raise DetourLimitExceededException(f"Pooling onto {driver_id} would add a detour of {detour}")
        driver.add_pooled_rider()
        ride.assigned_driver_id = driver_id
        ride.status = RideStatus.MATCHED
        for obs in self.observers:
            obs.on_ride_matched(ride, driver)
        return ride

    def calculate_fare(self, ride_id):
        ride = self.rides[ride_id]
        driver = self.drivers[ride.assigned_driver_id]
        trip_distance = distance(ride.pickup_x, ride.pickup_y, ride.dropoff_x, ride.dropoff_y)
        fare = RideDispatchService.BASE_FARE + RideDispatchService.PER_KM_RATE * trip_distance
        if driver.current_riders > 1:
            fare *= RideDispatchService.POOL_DISCOUNT
        return fare

    def complete_ride(self, ride_id):
        ride = self.rides[ride_id]
        if ride.status != RideStatus.MATCHED:
            raise InvalidRideStateException(f"Ride {ride_id} is not matched, cannot be completed")
        driver = self.drivers[ride.assigned_driver_id]
        driver.remove_rider()
        ride.status = RideStatus.COMPLETED
        for obs in self.observers:
            obs.on_ride_completed(ride)
        return ride

def main():
    service = RideDispatchService(3.0)
    service.add_observer(ConsoleRideObserver())
    factory = RideIdFactory()

    d1 = Driver("D1", 0.0, 0.0, 2)
    d2 = Driver("D2", 10.0, 10.0, 2)
    service.add_driver(d1)
    service.add_driver(d2)

    alice = service.request_ride("Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED, factory)
    bob = service.request_ride("Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED, factory)
    carol = service.request_ride("Carol", 11.0, 11.0, 13.0, 13.0, RideType.POOLED, factory)

    try:
        service.request_ride("Dave", 10.5, 10.5, 12.0, 12.0, RideType.SOLO, factory)
    except NoDriverAvailableException as e:
        print(f"Caught expected: {e}")

    print(f"Alice fare: {service.calculate_fare(alice.ride_id)}")
    print(f"Bob fare: {service.calculate_fare(bob.ride_id)}")
    print(f"Carol fare: {service.calculate_fare(carol.ride_id)}")

    d3 = Driver("D3", 50.0, 50.0, 2)
    service.add_driver(d3)

    eve = service.request_ride("Eve", 50.0, 50.0, 60.0, 60.0, RideType.POOLED, factory)
    try:
        service.pool_manually(eve.ride_id, "D2", factory)
    except DetourLimitExceededException as e:
        print(f"Caught expected: detour limit exceeded")

    service.complete_ride(alice.ride_id)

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
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using namespace std;

enum class RideType { SOLO, POOLED };
enum class RideStatus { REQUESTED, MATCHED, COMPLETED };

class Driver {
public:
    string driverId;
    double locationX;
    double locationY;
    int capacity;
    int currentRiders;
    double activePickupX;
    double activePickupY;
    double activeDropoffX;
    double activeDropoffY;

    Driver() : locationX(0.0), locationY(0.0), capacity(0), currentRiders(0),
               activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}
    Driver(string id, double x, double y, int cap)
        : driverId(id), locationX(x), locationY(y), capacity(cap), currentRiders(0),
          activePickupX(0.0), activePickupY(0.0), activeDropoffX(0.0), activeDropoffY(0.0) {}

    bool isEmpty() { return currentRiders == 0; }
    bool hasSpareSeat() { return currentRiders < capacity; }

    void assignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY) {
        activePickupX = pickupX;
        activePickupY = pickupY;
        activeDropoffX = dropoffX;
        activeDropoffY = dropoffY;
        currentRiders = 1;
    }

    void addPooledRider() { currentRiders++; }
    void removeRider() { currentRiders--; }
};

class Ride {
public:
    string rideId;
    string riderName;
    double pickupX;
    double pickupY;
    double dropoffX;
    double dropoffY;
    RideType type;
    string assignedDriverId;
    RideStatus status;

    Ride() : pickupX(0.0), pickupY(0.0), dropoffX(0.0), dropoffY(0.0), type(RideType::SOLO), status(RideStatus::REQUESTED) {}
    Ride(string id, string rider, double pX, double pY, double dX, double dY, RideType t)
        : rideId(id), riderName(rider), pickupX(pX), pickupY(pY), dropoffX(dX), dropoffY(dY), type(t), status(RideStatus::REQUESTED) {}
};

class RideIdFactory {
    int rideCounter = 0;

public:
    string nextRideId() {
        rideCounter++;
        return "RIDE" + to_string(rideCounter);
    }
};

double distanceBetween(double x1, double y1, double x2, double y2) {
    double dx = x2-x1;
    double dy = y2-y1;
    return sqrt(dx * dx + dy * dy);
}

class MatchingStrategy {
public:
    virtual Driver* findDriver(Ride& ride, vector<Driver*>& drivers) = 0;
    virtual ~MatchingStrategy() {}
};

class DirectMatchingStrategy : public MatchingStrategy {
public:
    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* best = nullptr;
        double bestDistance = 1e18;
        for (auto* driver : drivers) {
            if (!driver->isEmpty()) continue;
            double d = distanceBetween(driver->locationX, driver->locationY, ride.pickupX, ride.pickupY);
            if (d < bestDistance) {
                bestDistance = d;
                best = driver;
            }
        }
        return best;
    }
};

class PooledMatchingStrategy : public MatchingStrategy {
    double maxDetourDistance;

public:
    PooledMatchingStrategy(double maxDetour) : maxDetourDistance(maxDetour) {}

    double getMaxDetourDistance() { return maxDetourDistance; }

    double computeDetour(Driver& driver, Ride& ride) {
        double originalDistance = distanceBetween(driver.activePickupX, driver.activePickupY, driver.activeDropoffX, driver.activeDropoffY);
        double toNewPickup = distanceBetween(driver.activePickupX, driver.activePickupY, ride.pickupX, ride.pickupY);
        double acrossNewRide = distanceBetween(ride.pickupX, ride.pickupY, ride.dropoffX, ride.dropoffY);
        double toOriginalDropoff = distanceBetween(ride.dropoffX, ride.dropoffY, driver.activeDropoffX, driver.activeDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance-originalDistance;
    }

    Driver* findDriver(Ride& ride, vector<Driver*>& drivers) override {
        Driver* bestPoolCandidate = nullptr;
        double bestDetour = 1e18;
        for (auto* driver : drivers) {
            if (driver->isEmpty() || !driver->hasSpareSeat()) continue;
            double detour = computeDetour(*driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour) {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != nullptr) return bestPoolCandidate;
        DirectMatchingStrategy direct;
        return direct.findDriver(ride, drivers);
    }
};

class RideObserver {
public:
    virtual void onRideMatched(const Ride& ride, const Driver& driver) = 0;
    virtual void onMatchFailed(const string& rideId, const string& reason) = 0;
    virtual void onRideCompleted(const Ride& ride) = 0;
    virtual ~RideObserver() {}
};

class ConsoleRideObserver : public RideObserver {
public:
    void onRideMatched(const Ride& ride, const Driver& driver) override {
        cout << "Ride " << ride.rideId << " matched to " << driver.driverId << ", riders now " << driver.currentRiders << endl;
    }
    void onMatchFailed(const string& rideId, const string& reason) override {
        cout << "Match failed for " << rideId << ": " << reason << endl;
    }
    void onRideCompleted(const Ride& ride) override {
        cout << "Ride " << ride.rideId << " completed" << endl;
    }
};

string formatDouble(double value) {
    char buffer[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buffer, sizeof(buffer), "%.*g", precision, value);
        if (strtod(buffer, nullptr) == value) break;
    }
    string text = buffer;
    if (text.find('.') == string::npos && text.find('e') == string::npos) text += ".0";
    return text;
}

class NoDriverAvailableException : public runtime_error {
public: NoDriverAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidRideStateException : public runtime_error {
public: InvalidRideStateException(const string& msg) : runtime_error(msg) {}
};
class DetourLimitExceededException : public runtime_error {
public: DetourLimitExceededException(const string& msg) : runtime_error(msg) {}
};

class RideDispatchService {
    static constexpr double BASE_FARE = 5.0;
    static constexpr double PER_KM_RATE = 2.0;
    static constexpr double POOL_DISCOUNT = 0.8;
    map<string, Driver> drivers;
    map<string, Ride> rides;
    PooledMatchingStrategy pooledMatchingStrategy;
    vector<shared_ptr<RideObserver>> observers;

    shared_ptr<MatchingStrategy> strategyFor(RideType type) {
        if (type == RideType::SOLO) return make_shared<DirectMatchingStrategy>();
        return shared_ptr<MatchingStrategy>(&pooledMatchingStrategy, [](MatchingStrategy*){});
    }

public:
    RideDispatchService(double maxDetourDistance) : pooledMatchingStrategy(maxDetourDistance) {}

    void addDriver(Driver driver) { drivers[driver.driverId] = driver; }
    void addObserver(shared_ptr<RideObserver> observer) { observers.push_back(observer); }

    Ride requestRide(string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory& factory) {
        string rideId = factory.nextRideId();
        Ride ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);
        rides[rideId] = ride;
        auto strategy = strategyFor(type);
        vector<Driver*> pointers;
        for (auto& pair : drivers) pointers.push_back(&pair.second);
        Driver* driver = strategy->findDriver(ride, pointers);
        if (driver == nullptr) {
            for (auto& obs : observers) obs->onMatchFailed(rideId, "No driver available");
            throw NoDriverAvailableException("No driver available for ride " + rideId);
        }
        if (driver->isEmpty()) driver->assignFresh(pickupX, pickupY, dropoffX, dropoffY);
        else driver->addPooledRider();
        Ride& storedRide = rides.at(rideId);
        storedRide.assignedDriverId = driver->driverId;
        storedRide.status = RideStatus::MATCHED;
        for (auto& obs : observers) obs->onRideMatched(storedRide, *driver);
        return storedRide;
    }

    Ride poolManually(string rideId, string driverId, RideIdFactory& factory) {
        Ride& ride = rides.at(rideId);
        Driver& driver = drivers.at(driverId);
        if (driver.isEmpty() || !driver.hasSpareSeat()) {
            throw DetourLimitExceededException("Driver " + driverId + " is not a valid pooling target");
        }
        double detour = pooledMatchingStrategy.computeDetour(driver, ride);
        if (detour > pooledMatchingStrategy.getMaxDetourDistance()) {
            throw DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + formatDouble(detour));
        }
        driver.addPooledRider();
        ride.assignedDriverId = driverId;
        ride.status = RideStatus::MATCHED;
        for (auto& obs : observers) obs->onRideMatched(ride, driver);
        return ride;
    }

    double calculateFare(string rideId) {
        Ride& ride = rides.at(rideId);
        Driver& driver = drivers.at(ride.assignedDriverId);
        double tripDistance = distanceBetween(ride.pickupX, ride.pickupY, ride.dropoffX, ride.dropoffY);
        double fare = BASE_FARE + PER_KM_RATE * tripDistance;
        if (driver.currentRiders > 1) fare *= POOL_DISCOUNT;
        return fare;
    }

    Ride completeRide(string rideId) {
        Ride& ride = rides.at(rideId);
        if (ride.status != RideStatus::MATCHED) {
            throw InvalidRideStateException("Ride " + rideId + " is not matched, cannot be completed");
        }
        Driver& driver = drivers.at(ride.assignedDriverId);
        driver.removeRider();
        ride.status = RideStatus::COMPLETED;
        for (auto& obs : observers) obs->onRideCompleted(ride);
        return ride;
    }
};

int main() {
    RideDispatchService service(3.0);
    service.addObserver(make_shared<ConsoleRideObserver>());
    RideIdFactory factory;

    Driver d1("D1", 0.0, 0.0, 2);
    Driver d2("D2", 10.0, 10.0, 2);
    service.addDriver(d1);
    service.addDriver(d2);

    Ride alice = service.requestRide("Alice", 1.0, 1.0, 3.0, 3.0, RideType::POOLED, factory);
    Ride bob = service.requestRide("Bob", 2.0, 2.0, 4.0, 2.0, RideType::POOLED, factory);
    Ride carol = service.requestRide("Carol", 11.0, 11.0, 13.0, 13.0, RideType::POOLED, factory);

    try {
        service.requestRide("Dave", 10.5, 10.5, 12.0, 12.0, RideType::SOLO, factory);
    } catch (NoDriverAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Alice fare: " << formatDouble(service.calculateFare(alice.rideId)) << endl;
    cout << "Bob fare: " << formatDouble(service.calculateFare(bob.rideId)) << endl;
    cout << "Carol fare: " << formatDouble(service.calculateFare(carol.rideId)) << endl;

    Driver d3("D3", 50.0, 50.0, 2);
    service.addDriver(d3);

    Ride eve = service.requestRide("Eve", 50.0, 50.0, 60.0, 60.0, RideType::POOLED, factory);
    try {
        service.poolManually(eve.rideId, "D2", factory);
    } catch (DetourLimitExceededException& e) {
        cout << "Caught expected: detour limit exceeded" << endl;
    }

    service.completeRide(alice.rideId);

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
	"sync"
)

type RideType string

const (
	Solo   RideType = "SOLO"
	Pooled RideType = "POOLED"
)

type RideStatus string

const (
	Requested RideStatus = "REQUESTED"
	Matched   RideStatus = "MATCHED"
	Completed RideStatus = "COMPLETED"
)

type Driver struct {
	driverID       string
	locationX      float64
	locationY      float64
	capacity       int
	currentRiders  int
	activePickupX  float64
	activePickupY  float64
	activeDropoffX float64
	activeDropoffY float64
}

func NewDriver(driverID string, locationX, locationY float64, capacity int) *Driver {
	return &Driver{driverID: driverID, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (d *Driver) DriverID() string        { return d.driverID }
func (d *Driver) LocationX() float64      { return d.locationX }
func (d *Driver) LocationY() float64      { return d.locationY }
func (d *Driver) Capacity() int           { return d.capacity }
func (d *Driver) CurrentRiders() int      { return d.currentRiders }
func (d *Driver) IsEmpty() bool           { return d.currentRiders == 0 }
func (d *Driver) HasSpareSeat() bool      { return d.currentRiders < d.capacity }
func (d *Driver) ActivePickupX() float64  { return d.activePickupX }
func (d *Driver) ActivePickupY() float64  { return d.activePickupY }
func (d *Driver) ActiveDropoffX() float64 { return d.activeDropoffX }
func (d *Driver) ActiveDropoffY() float64 { return d.activeDropoffY }

func (d *Driver) AssignFresh(pickupX, pickupY, dropoffX, dropoffY float64) {
	d.activePickupX = pickupX
	d.activePickupY = pickupY
	d.activeDropoffX = dropoffX
	d.activeDropoffY = dropoffY
	d.currentRiders = 1
}

func (d *Driver) AddPooledRider() { d.currentRiders++ }
func (d *Driver) RemoveRider()    { d.currentRiders-- }

type Ride struct {
	rideID           string
	riderName        string
	pickupX          float64
	pickupY          float64
	dropoffX         float64
	dropoffY         float64
	rideType         RideType
	assignedDriverID string
	status           RideStatus
}

func NewRide(rideID, riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType) *Ride {
	return &Ride{rideID: rideID, riderName: riderName, pickupX: pickupX, pickupY: pickupY, dropoffX: dropoffX, dropoffY: dropoffY, rideType: rideType, status: Requested}
}

func (r *Ride) RideID() string                      { return r.rideID }
func (r *Ride) RiderName() string                   { return r.riderName }
func (r *Ride) PickupX() float64                    { return r.pickupX }
func (r *Ride) PickupY() float64                    { return r.pickupY }
func (r *Ride) DropoffX() float64                   { return r.dropoffX }
func (r *Ride) DropoffY() float64                   { return r.dropoffY }
func (r *Ride) Type() RideType                      { return r.rideType }
func (r *Ride) AssignedDriverID() string            { return r.assignedDriverID }
func (r *Ride) SetAssignedDriverID(driverID string) { r.assignedDriverID = driverID }
func (r *Ride) Status() RideStatus                  { return r.status }
func (r *Ride) SetStatus(status RideStatus)         { r.status = status }

type RideIDFactory struct {
	rideCounter int
}

func (f *RideIDFactory) NextRideID() string {
	f.rideCounter++
	return fmt.Sprintf("RIDE%d", f.rideCounter)
}

func Distance(x1, y1, x2, y2 float64) float64 {
	dx := x2 - x1
	dy := y2 - y1
	return math.Sqrt(float64(dx*dx) + float64(dy*dy))
}

type MatchingStrategy interface {
	FindDriver(ride *Ride, drivers []*Driver) *Driver
}

type DirectMatchingStrategy struct{}

func (s DirectMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var best *Driver
	bestDistance := math.MaxFloat64
	for _, driver := range drivers {
		if !driver.IsEmpty() {
			continue
		}
		distance := Distance(driver.LocationX(), driver.LocationY(), ride.PickupX(), ride.PickupY())
		if distance < bestDistance {
			bestDistance = distance
			best = driver
		}
	}
	return best
}

type PooledMatchingStrategy struct {
	maxDetourDistance float64
}

func NewPooledMatchingStrategy(maxDetourDistance float64) *PooledMatchingStrategy {
	return &PooledMatchingStrategy{maxDetourDistance: maxDetourDistance}
}

func (s *PooledMatchingStrategy) ComputeDetour(driver *Driver, ride *Ride) float64 {
	originalDistance := Distance(driver.ActivePickupX(), driver.ActivePickupY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	toNewPickup := Distance(driver.ActivePickupX(), driver.ActivePickupY(), ride.PickupX(), ride.PickupY())
	acrossNewRide := Distance(ride.PickupX(), ride.PickupY(), ride.DropoffX(), ride.DropoffY())
	toOriginalDropoff := Distance(ride.DropoffX(), ride.DropoffY(), driver.ActiveDropoffX(), driver.ActiveDropoffY())
	newDistance := toNewPickup + acrossNewRide + toOriginalDropoff
	return newDistance - originalDistance
}

func (s *PooledMatchingStrategy) MaxDetourDistance() float64 { return s.maxDetourDistance }

func (s *PooledMatchingStrategy) FindDriver(ride *Ride, drivers []*Driver) *Driver {
	var bestPoolCandidate *Driver
	bestDetour := math.MaxFloat64
	for _, driver := range drivers {
		if driver.IsEmpty() || !driver.HasSpareSeat() {
			continue
		}
		detour := s.ComputeDetour(driver, ride)
		if detour <= s.maxDetourDistance && detour < bestDetour {
			bestDetour = detour
			bestPoolCandidate = driver
		}
	}
	if bestPoolCandidate != nil {
		return bestPoolCandidate
	}
	return DirectMatchingStrategy{}.FindDriver(ride, drivers)
}

type RideObserver interface {
	OnRideMatched(ride *Ride, driver *Driver)
	OnMatchFailed(rideID, reason string)
	OnRideCompleted(ride *Ride)
}

type ConsoleRideObserver struct{}

func (o ConsoleRideObserver) OnRideMatched(ride *Ride, driver *Driver) {
	fmt.Printf("Ride %s matched to %s, riders now %d\n", ride.RideID(), driver.DriverID(), driver.CurrentRiders())
}

func (o ConsoleRideObserver) OnMatchFailed(rideID, reason string) {
	fmt.Printf("Match failed for %s: %s\n", rideID, reason)
}

func (o ConsoleRideObserver) OnRideCompleted(ride *Ride) {
	fmt.Printf("Ride %s completed\n", ride.RideID())
}

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type NoDriverAvailableException struct{ msg string }

func (e *NoDriverAvailableException) Error() string { return e.msg }

type InvalidRideStateException struct{ msg string }

func (e *InvalidRideStateException) Error() string { return e.msg }

type DetourLimitExceededException struct{ msg string }

func (e *DetourLimitExceededException) Error() string { return e.msg }

const (
	baseFare     = 5.0
	perKmRate    = 2.0
	poolDiscount = 0.8
)

type RideDispatchService struct {
	mu                     sync.Mutex
	drivers                map[string]*Driver
	driverOrder            []string
	rides                  map[string]*Ride
	pooledMatchingStrategy *PooledMatchingStrategy
	observers              []RideObserver
}

func NewRideDispatchService(maxDetourDistance float64) *RideDispatchService {
	return &RideDispatchService{
		drivers:                map[string]*Driver{},
		rides:                  map[string]*Ride{},
		pooledMatchingStrategy: NewPooledMatchingStrategy(maxDetourDistance),
	}
}

func (s *RideDispatchService) AddDriver(driver *Driver) {
	if _, ok := s.drivers[driver.DriverID()]; !ok {
		s.driverOrder = append(s.driverOrder, driver.DriverID())
	}
	s.drivers[driver.DriverID()] = driver
}

func (s *RideDispatchService) AddObserver(observer RideObserver) {
	s.observers = append(s.observers, observer)
}

func (s *RideDispatchService) driverList() []*Driver {
	list := make([]*Driver, 0, len(s.driverOrder))
	for _, id := range s.driverOrder {
		list = append(list, s.drivers[id])
	}
	return list
}

func (s *RideDispatchService) strategyFor(rideType RideType) MatchingStrategy {
	if rideType == Solo {
		return DirectMatchingStrategy{}
	}
	return s.pooledMatchingStrategy
}

func (s *RideDispatchService) RequestRide(riderName string, pickupX, pickupY, dropoffX, dropoffY float64, rideType RideType, factory *RideIDFactory) (*Ride, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rideID := factory.NextRideID()
	ride := NewRide(rideID, riderName, pickupX, pickupY, dropoffX, dropoffY, rideType)
	s.rides[rideID] = ride
	strategy := s.strategyFor(rideType)
	driver := strategy.FindDriver(ride, s.driverList())
	if driver == nil {
		for _, obs := range s.observers {
			obs.OnMatchFailed(rideID, "No driver available")
		}
		return nil, &NoDriverAvailableException{"No driver available for ride " + rideID}
	}
	if driver.IsEmpty() {
		driver.AssignFresh(pickupX, pickupY, dropoffX, dropoffY)
	} else {
		driver.AddPooledRider()
	}
	ride.SetAssignedDriverID(driver.DriverID())
	ride.SetStatus(Matched)
	for _, obs := range s.observers {
		obs.OnRideMatched(ride, driver)
	}
	return ride, nil
}

func (s *RideDispatchService) PoolManually(rideID, driverID string, factory *RideIDFactory) (*Ride, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	ride := s.rides[rideID]
	driver := s.drivers[driverID]
	if driver.IsEmpty() || !driver.HasSpareSeat() {
		return nil, &DetourLimitExceededException{"Driver " + driverID + " is not a valid pooling target"}
	}
	detour := s.pooledMatchingStrategy.ComputeDetour(driver, ride)
	if detour > s.pooledMatchingStrategy.MaxDetourDistance() {
		return nil, &DetourLimitExceededException{"Pooling onto " + driverID + " would add a detour of " + formatDouble(detour)}
	}
	driver.AddPooledRider()
	ride.SetAssignedDriverID(driverID)
	ride.SetStatus(Matched)
	for _, obs := range s.observers {
		obs.OnRideMatched(ride, driver)
	}
	return ride, nil
}

func (s *RideDispatchService) CalculateFare(rideID string) float64 {
	ride := s.rides[rideID]
	driver := s.drivers[ride.AssignedDriverID()]
	distance := Distance(ride.PickupX(), ride.PickupY(), ride.DropoffX(), ride.DropoffY())
	fare := baseFare + float64(perKmRate*distance)
	if driver.CurrentRiders() > 1 {
		fare *= poolDiscount
	}
	return fare
}

func (s *RideDispatchService) CompleteRide(rideID string) (*Ride, error) {
	ride := s.rides[rideID]
	if ride.Status() != Matched {
		return nil, &InvalidRideStateException{"Ride " + rideID + " is not matched, cannot be completed"}
	}
	driver := s.drivers[ride.AssignedDriverID()]
	driver.RemoveRider()
	ride.SetStatus(Completed)
	for _, obs := range s.observers {
		obs.OnRideCompleted(ride)
	}
	return ride, nil
}

func main() {
	service := NewRideDispatchService(3.0)
	service.AddObserver(ConsoleRideObserver{})
	factory := &RideIDFactory{}

	d1 := NewDriver("D1", 0.0, 0.0, 2)
	d2 := NewDriver("D2", 10.0, 10.0, 2)
	service.AddDriver(d1)
	service.AddDriver(d2)

	alice, _ := service.RequestRide("Alice", 1.0, 1.0, 3.0, 3.0, Pooled, factory)
	bob, _ := service.RequestRide("Bob", 2.0, 2.0, 4.0, 2.0, Pooled, factory)
	carol, _ := service.RequestRide("Carol", 11.0, 11.0, 13.0, 13.0, Pooled, factory)

	if _, err := service.RequestRide("Dave", 10.5, 10.5, 12.0, 12.0, Solo, factory); err != nil {
		if e, ok := err.(*NoDriverAvailableException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	fmt.Println("Alice fare: " + formatDouble(service.CalculateFare(alice.RideID())))
	fmt.Println("Bob fare: " + formatDouble(service.CalculateFare(bob.RideID())))
	fmt.Println("Carol fare: " + formatDouble(service.CalculateFare(carol.RideID())))

	d3 := NewDriver("D3", 50.0, 50.0, 2)
	service.AddDriver(d3)

	eve, _ := service.RequestRide("Eve", 50.0, 50.0, 60.0, 60.0, Pooled, factory)
	if _, err := service.PoolManually(eve.RideID(), "D2", factory); err != nil {
		if _, ok := err.(*DetourLimitExceededException); ok {
			fmt.Println("Caught expected: detour limit exceeded")
		}
	}

	service.CompleteRide(alice.RideID())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        RideDispatchService service = new RideDispatchService(3.0);
        service.AddObserver(new ConsoleRideObserver());
        RideIdFactory factory = new RideIdFactory();

        Driver d1 = new Driver("D1", 0.0, 0.0, 2);
        Driver d2 = new Driver("D2", 10.0, 10.0, 2);
        service.AddDriver(d1);
        service.AddDriver(d2);

        Ride alice = service.RequestRide("Alice", 1.0, 1.0, 3.0, 3.0, RideType.POOLED, factory);
        Ride bob = service.RequestRide("Bob", 2.0, 2.0, 4.0, 2.0, RideType.POOLED, factory);
        Ride carol = service.RequestRide("Carol", 11.0, 11.0, 13.0, 13.0, RideType.POOLED, factory);

        try
        {
            service.RequestRide("Dave", 10.5, 10.5, 12.0, 12.0, RideType.SOLO, factory);
        }
        catch (NoDriverAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Alice fare: " + NumberFormat.Format(service.CalculateFare(alice.RideId)));
        Console.WriteLine("Bob fare: " + NumberFormat.Format(service.CalculateFare(bob.RideId)));
        Console.WriteLine("Carol fare: " + NumberFormat.Format(service.CalculateFare(carol.RideId)));

        Driver d3 = new Driver("D3", 50.0, 50.0, 2);
        service.AddDriver(d3);

        Ride eve = service.RequestRide("Eve", 50.0, 50.0, 60.0, 60.0, RideType.POOLED, factory);
        try
        {
            service.PoolManually(eve.RideId, "D2", factory);
        }
        catch (DetourLimitExceededException)
        {
            Console.WriteLine("Caught expected: detour limit exceeded");
        }

        service.CompleteRide(alice.RideId);
    }
}

enum RideType { SOLO, POOLED }

enum RideStatus { REQUESTED, MATCHED, COMPLETED }

class Driver
{
    public string DriverId { get; private set; }
    public double LocationX { get; private set; }
    public double LocationY { get; private set; }
    public int Capacity { get; private set; }
    public int CurrentRiders { get; private set; }
    public double ActivePickupX { get; private set; }
    public double ActivePickupY { get; private set; }
    public double ActiveDropoffX { get; private set; }
    public double ActiveDropoffY { get; private set; }

    public Driver(string driverId, double locationX, double locationY, int capacity)
    {
        DriverId = driverId;
        LocationX = locationX;
        LocationY = locationY;
        Capacity = capacity;
        CurrentRiders = 0;
    }

    public bool IsEmpty() { return CurrentRiders == 0; }
    public bool HasSpareSeat() { return CurrentRiders < Capacity; }

    public void AssignFresh(double pickupX, double pickupY, double dropoffX, double dropoffY)
    {
        ActivePickupX = pickupX;
        ActivePickupY = pickupY;
        ActiveDropoffX = dropoffX;
        ActiveDropoffY = dropoffY;
        CurrentRiders = 1;
    }

    public void AddPooledRider() { CurrentRiders++; }
    public void RemoveRider() { CurrentRiders--; }
}

class Ride
{
    public string RideId { get; private set; }
    public string RiderName { get; private set; }
    public double PickupX { get; private set; }
    public double PickupY { get; private set; }
    public double DropoffX { get; private set; }
    public double DropoffY { get; private set; }
    public RideType Type { get; private set; }
    public string AssignedDriverId { get; set; }
    public RideStatus Status { get; set; }

    public Ride(string rideId, string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type)
    {
        RideId = rideId;
        RiderName = riderName;
        PickupX = pickupX;
        PickupY = pickupY;
        DropoffX = dropoffX;
        DropoffY = dropoffY;
        Type = type;
        Status = RideStatus.REQUESTED;
    }
}

class RideIdFactory
{
    private int rideCounter = 0;

    public string NextRideId()
    {
        rideCounter++;
        return "RIDE" + rideCounter;
    }
}

static class DistanceUtil
{
    public static double Distance(double x1, double y1, double x2, double y2)
    {
        double dx = x2 - x1;
        double dy = y2 - y1;
        return Math.Sqrt(dx * dx + dy * dy);
    }
}

static class NumberFormat
{
    public static string Format(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        for (int precision = 1; precision <= 17; precision++)
        {
            string candidate = value.ToString("G" + precision, CultureInfo.InvariantCulture);
            if (double.Parse(candidate, CultureInfo.InvariantCulture) == value)
            {
                text = candidate;
                break;
            }
        }
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0) text += ".0";
        return text;
    }
}

interface MatchingStrategy
{
    Driver FindDriver(Ride ride, IEnumerable<Driver> drivers);
}

class DirectMatchingStrategy : MatchingStrategy
{
    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver best = null;
        double bestDistance = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (!driver.IsEmpty()) continue;
            double distance = DistanceUtil.Distance(driver.LocationX, driver.LocationY, ride.PickupX, ride.PickupY);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = driver;
            }
        }
        return best;
    }
}

class PooledMatchingStrategy : MatchingStrategy
{
    private readonly double maxDetourDistance;

    public PooledMatchingStrategy(double maxDetourDistance)
    {
        this.maxDetourDistance = maxDetourDistance;
    }

    public double MaxDetourDistance { get { return maxDetourDistance; } }

    public double ComputeDetour(Driver driver, Ride ride)
    {
        double originalDistance = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double toNewPickup = DistanceUtil.Distance(driver.ActivePickupX, driver.ActivePickupY, ride.PickupX, ride.PickupY);
        double acrossNewRide = DistanceUtil.Distance(ride.PickupX, ride.PickupY, ride.DropoffX, ride.DropoffY);
        double toOriginalDropoff = DistanceUtil.Distance(ride.DropoffX, ride.DropoffY, driver.ActiveDropoffX, driver.ActiveDropoffY);
        double newDistance = toNewPickup + acrossNewRide + toOriginalDropoff;
        return newDistance - originalDistance;
    }

    public Driver FindDriver(Ride ride, IEnumerable<Driver> drivers)
    {
        Driver bestPoolCandidate = null;
        double bestDetour = double.MaxValue;
        foreach (Driver driver in drivers)
        {
            if (driver.IsEmpty() || !driver.HasSpareSeat()) continue;
            double detour = ComputeDetour(driver, ride);
            if (detour <= maxDetourDistance && detour < bestDetour)
            {
                bestDetour = detour;
                bestPoolCandidate = driver;
            }
        }
        if (bestPoolCandidate != null) return bestPoolCandidate;
        return new DirectMatchingStrategy().FindDriver(ride, drivers);
    }
}

interface RideObserver
{
    void OnRideMatched(Ride ride, Driver driver);
    void OnMatchFailed(string rideId, string reason);
    void OnRideCompleted(Ride ride);
}

class ConsoleRideObserver : RideObserver
{
    public void OnRideMatched(Ride ride, Driver driver)
    {
        Console.WriteLine("Ride " + ride.RideId + " matched to " + driver.DriverId + ", riders now " + driver.CurrentRiders);
    }

    public void OnMatchFailed(string rideId, string reason)
    {
        Console.WriteLine("Match failed for " + rideId + ": " + reason);
    }

    public void OnRideCompleted(Ride ride)
    {
        Console.WriteLine("Ride " + ride.RideId + " completed");
    }
}

class NoDriverAvailableException : Exception
{
    public NoDriverAvailableException(string msg) : base(msg) { }
}

class InvalidRideStateException : Exception
{
    public InvalidRideStateException(string msg) : base(msg) { }
}

class DetourLimitExceededException : Exception
{
    public DetourLimitExceededException(string msg) : base(msg) { }
}

class RideDispatchService
{
    private const double BASE_FARE = 5.0;
    private const double PER_KM_RATE = 2.0;
    private const double POOL_DISCOUNT = 0.8;
    private readonly SortedDictionary<string, Driver> drivers = new SortedDictionary<string, Driver>(StringComparer.Ordinal);
    private readonly Dictionary<string, Ride> rides = new Dictionary<string, Ride>();
    private readonly PooledMatchingStrategy pooledMatchingStrategy;
    private readonly List<RideObserver> observers = new List<RideObserver>();
    private readonly object syncRoot = new object();

    public RideDispatchService(double maxDetourDistance)
    {
        pooledMatchingStrategy = new PooledMatchingStrategy(maxDetourDistance);
    }

    public void AddDriver(Driver driver) { drivers[driver.DriverId] = driver; }
    public void AddObserver(RideObserver observer) { observers.Add(observer); }

    private MatchingStrategy StrategyFor(RideType type)
    {
        if (type == RideType.SOLO) return new DirectMatchingStrategy();
        return pooledMatchingStrategy;
    }

    public Ride RequestRide(string riderName, double pickupX, double pickupY, double dropoffX, double dropoffY, RideType type, RideIdFactory factory)
    {
        lock (syncRoot)
        {
            string rideId = factory.NextRideId();
            Ride ride = new Ride(rideId, riderName, pickupX, pickupY, dropoffX, dropoffY, type);
            rides[rideId] = ride;
            MatchingStrategy strategy = StrategyFor(type);
            Driver driver = strategy.FindDriver(ride, drivers.Values);
            if (driver == null)
            {
                foreach (RideObserver obs in observers) obs.OnMatchFailed(rideId, "No driver available");
                throw new NoDriverAvailableException("No driver available for ride " + rideId);
            }
            if (driver.IsEmpty()) driver.AssignFresh(pickupX, pickupY, dropoffX, dropoffY);
            else driver.AddPooledRider();
            ride.AssignedDriverId = driver.DriverId;
            ride.Status = RideStatus.MATCHED;
            foreach (RideObserver obs in observers) obs.OnRideMatched(ride, driver);
            return ride;
        }
    }

    public Ride PoolManually(string rideId, string driverId, RideIdFactory factory)
    {
        lock (syncRoot)
        {
            Ride ride = rides[rideId];
            Driver driver = drivers[driverId];
            if (driver.IsEmpty() || !driver.HasSpareSeat())
            {
                throw new DetourLimitExceededException("Driver " + driverId + " is" + " not a valid pooling target");
            }
            double detour = pooledMatchingStrategy.ComputeDetour(driver, ride);
            if (detour > pooledMatchingStrategy.MaxDetourDistance)
            {
                throw new DetourLimitExceededException("Pooling onto " + driverId + " would add a detour of " + NumberFormat.Format(detour));
            }
            driver.AddPooledRider();
            ride.AssignedDriverId = driverId;
            ride.Status = RideStatus.MATCHED;
            foreach (RideObserver obs in observers) obs.OnRideMatched(ride, driver);
            return ride;
        }
    }

    public double CalculateFare(string rideId)
    {
        Ride ride = rides[rideId];
        Driver driver = drivers[ride.AssignedDriverId];
        double distance = DistanceUtil.Distance(ride.PickupX, ride.PickupY, ride.DropoffX, ride.DropoffY);
        double fare = BASE_FARE + PER_KM_RATE * distance;
        if (driver.CurrentRiders > 1) fare *= POOL_DISCOUNT;
        return fare;
    }

    public Ride CompleteRide(string rideId)
    {
        Ride ride = rides[rideId];
        if (ride.Status != RideStatus.MATCHED)
        {
            throw new InvalidRideStateException("Ride " + rideId + " is" + " not matched, cannot be completed");
        }
        Driver driver = drivers[ride.AssignedDriverId];
        driver.RemoveRider();
        ride.Status = RideStatus.COMPLETED;
        foreach (RideObserver obs in observers) obs.OnRideCompleted(ride);
        return ride;
    }
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/ridesharing/
  RideType.java
  RideStatus.java
  Driver.java
  Ride.java
  RideIdFactory.java
  DistanceUtil.java
  MatchingStrategy.java
  DirectMatchingStrategy.java
  PooledMatchingStrategy.java
  RideObserver.java
  ConsoleRideObserver.java
  RideDispatchService.java
  exceptions/
    NoDriverAvailableException.java
    InvalidRideStateException.java
    DetourLimitExceededException.java
  Main.java
```

**python**

```python
ridesharing/
  __init__.py
  driver.py
  ride.py
  ride_id_factory.py
  distance_util.py
  matching_strategy.py
  ride_observer.py
  exceptions.py
  ride_dispatch_service.py
  main.py
```

**cpp**

```cpp
ridesharing/
  include/
    Driver.h
    Ride.h
    RideIdFactory.h
    DistanceUtil.h
    MatchingStrategy.h
    RideObserver.h
    Exceptions.h
    RideDispatchService.h
  src/
    RideIdFactory.cpp
    PooledMatchingStrategy.cpp
    RideDispatchService.cpp
    main.cpp
```

**csharp**

```csharp
ridesharing/
  Driver.cs
  Ride.cs
  RideIdFactory.cs
  DistanceUtil.cs
  MatchingStrategy.cs
  RideObserver.cs
  Exceptions.cs
  RideDispatchService.cs
  Program.cs
```

**go**

```go
ridesharing/
  driver.go
  ride.go
  ride_id_factory.go
  distance_util.go
  matching_strategy.go
  ride_observer.go
  exceptions.go
  ride_dispatch_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/ridesharing/",
            "  RideType.java",
            "  RideStatus.java",
            "  Driver.java",
            "  Ride.java",
            "  RideIdFactory.java",
            "  DistanceUtil.java",
            "  MatchingStrategy.java",
            "  DirectMatchingStrategy.java",
            "  PooledMatchingStrategy.java",
            "  RideObserver.java",
            "  ConsoleRideObserver.java",
            "  RideDispatchService.java",
            "  exceptions/",
            "    NoDriverAvailableException.java",
            "    InvalidRideStateException.java",
            "    DetourLimitExceededException.java",
            "  Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why measure detour as the extra distance a route-insertion adds, rather than simply the distance from the driver to the new rider's pickup? Because a driver could be close to a new pickup yet the insertion could still force a large, unacceptable backtrack before reaching their original destination, the insertion-based detour captures the full cost the existing rider actually experiences.
- Why does SOLO refuse to even consider an occupied driver whose detour would technically qualify? Because a rider explicitly choosing not to share is a business rule, not a performance optimization, and DirectMatchingStrategy encodes that rule directly rather than leaving it as an afterthought.
- How would you extend this beyond two riders per driver? Represent the driver's route as an ordered list of stops instead of a single pickup and dropoff pair, and generalize the detour calculation to test every valid insertion position for the new stop pair.

---

## Trade-offs & Alternative Designs

- **Detour-constrained greedy insertion vs a full route-optimization solver:** greedy insertion is simple, fast, and easy to reason about, at the cost of not finding the globally optimal pooling arrangement across every driver and rider at once; a full solver could do better but is far more complex and slower to compute at scale.
- **Capping pooling at two riders vs a full multi-stop route:** a two-rider cap keeps the detour math tractable and easy to verify, at the cost of missing pooling opportunities across three or more riders that a full route representation could capture.
- **Fare computed at completion vs fare locked in at match time:** computing at completion correctly rewards early poolers if someone joins them later, at the cost of a rider not knowing their exact final fare the moment they are matched.

---

## Production Considerations & Best Practices

- Persist drivers and rides in a database using the schema in the Database Design section, with driver location and occupancy also cached in a fast key-value store for low-latency matching.
- Emit match and completion events to a message queue so downstream systems (rider notifications, driver apps, analytics) can consume them asynchronously instead of via in-process observers.
- Shard driver tracking by geographic region in a large-scale deployment, so a ride request only scans nearby drivers instead of every driver system-wide.
- Track driver location via periodic GPS updates rather than a static coordinate, and re-run detour calculations against the freshest available location.
