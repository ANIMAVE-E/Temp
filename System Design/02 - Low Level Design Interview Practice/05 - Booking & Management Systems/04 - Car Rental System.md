# Car Rental System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: Ola, Uber, Rapido · Full Access

Source: https://algorithmxlr8.io/lld-problems/car-rental-system

## Content

## 1. Problem Statement

Design a **Car Rental System** that lets customers reserve a vehicle at one branch, pick it up, drive it, and return it at any branch in the network (a **one-way rental**). The system must track vehicle availability in real time, price rentals by vehicle category and duration, charge a fee when a vehicle is dropped off at a different branch than it was picked up from, and charge a late fee when a vehicle is returned after its planned rental period ends.- **Actors:** Customer (reserves, picks up, returns a vehicle), Branch Staff (implicitly, via the system marking vehicle status), CarRentalService (the core orchestrator).
- **Scope:** single rental company with multiple branches, vehicle categories with per-day pricing, one-way transfers, late-return fees.

This is a smaller cousin of the Hotel Management System: instead of a date-range calendar per room, a vehicle simply has one active reservation at a time, but adds cross-branch transfer billing that hotel-management-system does not need.

---

## 2. Functional Requirements

The system must support the following **core capabilities** for customers and the rental operator:

- **Vehicle inventory:** register vehicles at branches, grouped by category (ECONOMY, SUV, LUXURY).
- **Reservation:** a customer requests a vehicle category, a pickup branch, a dropoff branch, and a number of planned days.
- **Pickup:** once at the pickup branch, the customer collects the reserved vehicle and the rental clock starts.
- **Return:** the customer drops the vehicle off (possibly at a different branch) and a bill is generated.
- **Billing:** base cost by category and duration, a one-way fee if pickup and dropoff branches differ, and a late fee if the vehicle is returned after the planned duration.
- **Rejection:** if no vehicle of the requested category is available at the pickup branch, the reservation is rejected with a clear reason.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/car-rental-system/1784901293724-999753754.png)

- **Scalability:** adding new branches or vehicles must not require touching existing reservation logic.
- **Extensibility:** new pricing tiers (weekend rates, loyalty discounts) or vehicle categories should plug in without rewriting the service.
- **Maintainability:** pricing, notification, and vehicle-creation concerns are isolated in their own classes.
- **Performance:** vehicle lookup and availability checks are O(1) via an in-memory map.
- **Thread safety:** two customers reserving the same last available vehicle concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Can a customer reserve a specific vehicle, or only a category (with any matching vehicle assigned at pickup)?
- Is a reservation locked to a specific date range in advance, or is it always "starting now" (walk-in style)?
- Should we support cancellations before pickup?
- Is there a fixed one-way fee, or does it vary by distance between branches?
- Should damage/fuel charges be modeled, or is billing limited to time and location fees?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- A reservation is category-based (ECONOMY/SUV/LUXURY), not a specific vehicle id, and is created at "now" rather than against a future date-range calendar. **Advance date-range booking with overlap checking is deliberately out of scope** here since that exact mechanic is already covered in depth by the Hotel Management System design; this problem instead focuses on cross-branch transfer and time-based billing.
- Each vehicle can be involved in at most one active reservation at a time (RESERVED or RENTED); it becomes AVAILABLE again only after return.
- The one-way fee is a flat fee (for simplicity) charged whenever pickup and dropoff branches differ, rather than a distance-computed fee.
- The late fee is charged at 1.5x the daily rate for every day beyond the planned duration.
- Cancellations, damage assessment, and fuel-level charges are noted as future extensions, not implemented.

---

## 6. Core Entities

The design centers on **six core entities**:

![](../images/car-rental-system/1784901295233-266350837.png)

- **Branch:** a physical location that stocks vehicles.
- **Vehicle:** a rentable unit with a category and a status (AVAILABLE, RESERVED, RENTED).
- **VehicleCategory:** an enum (ECONOMY, SUV, LUXURY) driving the daily rate.
- **Customer:** the person renting the vehicle.
- **Reservation:** a request tying a customer to a vehicle, a pickup branch, a dropoff branch, and a planned duration.
- **Bill:** the computed charge for a completed rental.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/car-rental-system/1784901297157-196571653.png)

- **Branch to Vehicle** is one-to-many (composition-like: vehicles belong to whichever branch currently holds them).
- **Customer to Reservation** is one-to-many.
- **Reservation to Vehicle** is many-to-one (many reservations over time reference the same vehicle, never concurrently).
- **Reservation to Bill** is one-to-one, created at return time.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/car-rental-system/1784901311070-754865551.png)

---

## 9. Design Patterns Used

Three patterns keep pricing, notification, and vehicle creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Pricing)

**Why needed:** the daily rate depends on vehicle category, and duration-based discounts may change independently of the rest of the system.

![](../images/car-rental-system/1784901298669-553239582.png)

**Why it is the best fit:** a new pricing scheme (e.g., weekend surcharge) can be added as a new class implementing the same interface, with zero changes to CarRentalService. **What it solves:** it isolates a business rule that changes often (pricing) from a component that should stay stable (the orchestration logic).

### 9.2 Observer Pattern (Notifications)

**Why needed:** reservation confirmations, rejections, pickups, and returns are all events other parts of a real system (email, SMS, analytics) would want to react to.

![](../images/car-rental-system/1784901300280-562847875.png)

**Why it is the best fit:** CarRentalService does not need to know who is listening or why. **What it solves:** it decouples the core rental workflow from side effects.

### 9.3 Factory Pattern (Vehicle Creation)

**Why needed:** vehicle id generation and category-based defaults should not be scattered across setup code.

![](../images/car-rental-system/1784901301787-95431092.png)

**Why it is the best fit:** onboarding a new branch with a batch of vehicles becomes a single factory call. **What it solves:** centralizes id-generation rules so they cannot drift or collide across branches.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Branch:** attributes branchId, city; responsibility: identify a physical location.
- **Vehicle:** attributes vehicleId, category, currentBranchId, status; responsibility: track where a vehicle is and whether it can be rented.
- **VehicleFactory:** method createVehicles(branch, category, count); responsibility: generate correctly-prefixed vehicle ids.
- **Reservation:** attributes reservationId, customerId, vehicleId, pickupBranchId, dropoffBranchId, plannedDays, status; responsibility: capture a single rental request end-to-end.
- **Bill:** attributes baseCost, oneWayFee, lateFee; method getTotal(); responsibility: represent a finalized charge.
- **CarRentalService:** the orchestrator; responsibility: find an available vehicle, create reservations, process pickup and return, compute bills, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/car-rental-system/1784901303460-652977131.png)

- **VehiclePricingStrategy:** calculateCost(vehicle, days, pickupBranch, dropoffBranch): abstracts away exactly how a price is derived.
- **RentalObserver:** onReservationConfirmed / onReservationRejected / onVehiclePickedUp / onVehicleReturned: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover the **successful one-way rental**, a **rejection due to unavailability**, and a **late return**.

### 12.1 Successful One-Way Rental

![](../images/car-rental-system/1784901313631-236405988.png)

### 12.2 Reservation Rejected (No Vehicle Available)

![](../images/car-rental-system/1784901315406-589962294.png)

### 12.3 Late Return

![](../images/car-rental-system/1784901316955-529294154.png)

---

## 13. Important Workflows

The **end-to-end happy path**, alongside its failure branch, looks like this:

![](../images/car-rental-system/1784901305070-152407002.png)

- **Happy path:** reserve → vehicle found → mark RESERVED → pick up → mark RENTED → return → compute bill → mark AVAILABLE at dropoff branch.
- **Failure path:** reserve → no matching vehicle at pickup branch → reject with reason, no state change.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **reserveVehicle(customerId, category, pickupBranchId, dropoffBranchId, plannedDays):** finds an available vehicle of the requested category at the pickup branch and creates a reservation, or throws if none is free.
- **pickUp(reservationId):** transitions the vehicle to RENTED and records the pickup moment.
- **returnVehicle(reservationId, actualDays):** computes and returns the Bill, and frees the vehicle at the dropoff branch.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/car-rental-system/1784901307964-151852447.png)

- **VehicleNotAvailableException:** no vehicle of the requested category is free at the pickup branch.
- **InvalidReservationException:** an unknown reservation id, customer id, or a non-positive planned duration.
- **VehicleNotRentedException:** returnVehicle is called on a reservation whose vehicle was never picked up.

---

## 16. Concurrency Considerations

The **critical race** is two customers reserving the last available vehicle of a category at the same branch simultaneously.

![](../images/car-rental-system/1784901309439-828949551.png)

Synchronizing the availability-check-and-mark step (per vehicle, or per branch-category bucket) ensures the check and the status update happen **atomically**, so only one reservation can ever claim a given vehicle.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new pricing scheme (weekend surcharge, loyalty discount) is a new VehiclePricingStrategy implementation, swapped in without touching CarRentalService.
- A new notification channel (SMS, push) is a new RentalObserver implementation.
- A new vehicle category is a new enum value plus a rate entry, not a structural change.
- Distance-based one-way fees can replace the flat fee inside the pricing strategy alone.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Vehicle tracks state, VehiclePricingStrategy computes cost, RentalObserver reacts to events, each for one reason to change.
- **Open/Closed:** new pricing or notification behavior extends via new classes, not edits to CarRentalService.
- **Liskov Substitution:** any VehiclePricingStrategy or RentalObserver implementation can replace another without breaking the service.
- **Interface Segregation:** RentalObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** CarRentalService depends on the VehiclePricingStrategy and RentalObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- Customer returns the vehicle at the same branch it was picked up from, so no one-way fee applies.
- Customer returns exactly on the planned day, so no late fee applies.
- Requested category has vehicles at other branches but none free at the requested pickup branch, so the reservation is still rejected (no cross-branch auto-transfer).
- returnVehicle called twice for the same reservation: the second call throws VehicleNotRentedException.

---

## 20. Complexity Analysis

- **reserveVehicle:** O(V) to scan vehicles at a branch for a free match in category, where V is vehicles at that branch (or O(1) with a per-branch-category free-list).
- **pickUp / returnVehicle:** O(1) map lookups by reservationId and vehicleId.
- **Space:** O(V + R) for V vehicles and R reservations held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/car-rental-system/1784901318578-824320288.png)

- An index on Vehicle(currentBranchId, category, status) speeds up the "find a free vehicle at this branch" query.
- Bill is a one-to-one child of Reservation, created only at return time.

---

## 22. Improvements & Follow-Up Questions

- Support advance date-range reservations with overlap checking (as in Hotel Management System) instead of walk-in-only bookings.
- Replace the flat one-way fee with a real distance/route-based calculation between branches.
- Add cancellation and no-show handling.
- Add damage assessment and fuel-level charges at return time.
- In a distributed deployment, move vehicle-status locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

Vehicle, VehicleCategory, VehicleStatus and VehicleFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        VehicleFactory factory = new VehicleFactory();
        java.util.List<Vehicle> fleet = new java.util.ArrayList<>();
        fleet.addAll(factory.createVehicles("BR1", VehicleCategory.ECONOMY, 2));
        fleet.addAll(factory.createVehicles("BR1", VehicleCategory.SUV, 1));
        fleet.addAll(factory.createVehicles("BR2", VehicleCategory.ECONOMY, 1));
        fleet.addAll(factory.createVehicles("BR2", VehicleCategory.LUXURY, 1));
        for (Vehicle v : fleet) {
            System.out.println(v.getVehicleId() + " " + v.getCategory() + " at " + v.getCurrentBranchId() + " is " + v.getStatus());
        }

        Vehicle first = fleet.get(0);
        first.setStatus(VehicleStatus.RESERVED);
        System.out.println(first.getVehicleId() + " available after reserve: " + first.isAvailable());
        first.setStatus(VehicleStatus.RENTED);
        System.out.println(first.getVehicleId() + " is " + first.getStatus());
        first.setStatus(VehicleStatus.AVAILABLE);
        first.setCurrentBranchId("BR2");
        System.out.println(first.getVehicleId() + " returned to " + first.getCurrentBranchId() + ", available: " + first.isAvailable());
    }
}

// Vehicle category drives the daily rental rate.
enum VehicleCategory {
    ECONOMY, // cheapest tier
    SUV,     // mid tier
    LUXURY   // premium tier
}

// Lifecycle status of a single vehicle.
enum VehicleStatus {
    AVAILABLE, // free to be reserved
    RESERVED,  // claimed but not yet picked up
    RENTED     // currently with a customer
}

// A single rentable vehicle.
class Vehicle {
    private final String vehicleId;       // unique id, e.g. ECO1
    private final VehicleCategory category; // pricing tier
    private String currentBranchId;       // branch that currently holds it
    private VehicleStatus status;         // current lifecycle state

    public Vehicle(String vehicleId, VehicleCategory category, String branchId) {
        this.vehicleId = vehicleId;       // store id
        this.category = category;         // store category
        this.currentBranchId = branchId;  // store starting branch
        this.status = VehicleStatus.AVAILABLE; // new vehicles start free
    }

    public String getVehicleId() { return vehicleId; }             // id getter
    public VehicleCategory getCategory() { return category; }      // category getter
    public String getCurrentBranchId() { return currentBranchId; } // branch getter
    public VehicleStatus getStatus() { return status; }            // status getter

    public void setStatus(VehicleStatus status) { this.status = status; } // status setter
    public void setCurrentBranchId(String branchId) { this.currentBranchId = branchId; } // branch setter

    public boolean isAvailable() { return status == VehicleStatus.AVAILABLE; } // convenience check
}

// Creates vehicles with category-prefixed ids for a branch.
class VehicleFactory {
    // count how many of each prefix already exist so ids never collide
    private final java.util.Map<String, Integer> counters = new java.util.HashMap<>();

    public java.util.List<Vehicle> createVehicles(String branchId, VehicleCategory category, int count) {
        String prefix = prefixFor(category);              // e.g. "ECO"
        java.util.List<Vehicle> created = new java.util.ArrayList<>(); // result list
        for (int i = 0; i < count; i++) {                  // create 'count' vehicles
            int n = counters.getOrDefault(prefix, 0) + 1;   // next number for this prefix
            counters.put(prefix, n);                        // remember it
            created.add(new Vehicle(prefix + n, category, branchId)); // e.g. ECO1
        }
        return created; // hand back the new vehicles
    }

    private String prefixFor(VehicleCategory category) {
        switch (category) {                 // pick prefix by category
            case ECONOMY: return "ECO";
            case SUV: return "SUV";
            default: return "LUX";
        }
    }
}

```

**python**

```python
from enum import Enum

# Vehicle category drives the daily rental rate.
class VehicleCategory(Enum):
    ECONOMY = "ECONOMY"  # cheapest tier
    SUV = "SUV"          # mid tier
    LUXURY = "LUXURY"    # premium tier

# Lifecycle status of a single vehicle.
class VehicleStatus(Enum):
    AVAILABLE = "AVAILABLE"  # free to be reserved
    RESERVED = "RESERVED"    # claimed but not yet picked up
    RENTED = "RENTED"        # currently with a customer

# A single rentable vehicle.
class Vehicle:
    def __init__(self, vehicle_id, category, branch_id):
        self.vehicle_id = vehicle_id        # unique id, e.g. ECO1
        self.category = category            # pricing tier
        self.current_branch_id = branch_id  # branch that currently holds it
        self.status = VehicleStatus.AVAILABLE  # new vehicles start free

    def is_available(self):
        return self.status == VehicleStatus.AVAILABLE  # convenience check

# Creates vehicles with category-prefixed ids for a branch.
class VehicleFactory:
    def __init__(self):
        self.counters = {}  # prefix -> how many already created

    def create_vehicles(self, branch_id, category, count):
        prefix = self._prefix_for(category)  # e.g. "ECO"
        created = []                          # result list
        for _ in range(count):                # create 'count' vehicles
            n = self.counters.get(prefix, 0) + 1  # next number for this prefix
            self.counters[prefix] = n              # remember it
            created.append(Vehicle(f"{prefix}{n}", category, branch_id))  # e.g. ECO1
        return created  # hand back the new vehicles

    def _prefix_for(self, category):
        if category == VehicleCategory.ECONOMY:  # economy prefix
            return "ECO"
        if category == VehicleCategory.SUV:       # suv prefix
            return "SUV"
        return "LUX"                               # luxury prefix


def main():
    factory = VehicleFactory()
    fleet = []
    fleet.extend(factory.create_vehicles("BR1", VehicleCategory.ECONOMY, 2))
    fleet.extend(factory.create_vehicles("BR1", VehicleCategory.SUV, 1))
    fleet.extend(factory.create_vehicles("BR2", VehicleCategory.ECONOMY, 1))
    fleet.extend(factory.create_vehicles("BR2", VehicleCategory.LUXURY, 1))
    for v in fleet:
        print(f"{v.vehicle_id} {v.category.value} at {v.current_branch_id} is {v.status.value}")

    first = fleet[0]
    first.status = VehicleStatus.RESERVED
    print(f"{first.vehicle_id} available after reserve: {str(first.is_available()).lower()}")
    first.status = VehicleStatus.RENTED
    print(f"{first.vehicle_id} is {first.status.value}")
    first.status = VehicleStatus.AVAILABLE
    first.current_branch_id = "BR2"
    print(f"{first.vehicle_id} returned to {first.current_branch_id}, available: {str(first.is_available()).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
using namespace std;

// Vehicle category drives the daily rental rate.
enum class VehicleCategory { ECONOMY, SUV, LUXURY };

// Lifecycle status of a single vehicle.
enum class VehicleStatus { AVAILABLE, RESERVED, RENTED };

// A single rentable vehicle.
class Vehicle {
public:
    string vehicleId;          // unique id, e.g. ECO1
    VehicleCategory category;  // pricing tier
    string currentBranchId;    // branch that currently holds it
    VehicleStatus status;      // current lifecycle state

    Vehicle(string id, VehicleCategory cat, string branchId)
        : vehicleId(id), category(cat), currentBranchId(branchId), status(VehicleStatus::AVAILABLE) {}
    // constructor stores fields and starts the vehicle as AVAILABLE

    bool isAvailable() const { return status == VehicleStatus::AVAILABLE; } // convenience check
};

// Creates vehicles with category-prefixed ids for a branch.
class VehicleFactory {
    map<string, int> counters; // prefix -> how many already created

    string prefixFor(VehicleCategory category) {
        if (category == VehicleCategory::ECONOMY) return "ECO"; // economy prefix
        if (category == VehicleCategory::SUV) return "SUV";     // suv prefix
        return "LUX";                                            // luxury prefix
    }

public:
    vector<Vehicle> createVehicles(string branchId, VehicleCategory category, int count) {
        string prefix = prefixFor(category);  // e.g. "ECO"
        vector<Vehicle> created;               // result list
        for (int i = 0; i < count; i++) {       // create 'count' vehicles
            int n = counters[prefix] + 1;        // next number for this prefix
            counters[prefix] = n;                // remember it
            created.push_back(Vehicle(prefix + to_string(n), category, branchId)); // e.g. ECO1
        }
        return created; // hand back the new vehicles
    }
};

string categoryName(VehicleCategory category) {
    if (category == VehicleCategory::ECONOMY) return "ECONOMY";
    if (category == VehicleCategory::SUV) return "SUV";
    return "LUXURY";
}

string statusName(VehicleStatus status) {
    if (status == VehicleStatus::AVAILABLE) return "AVAILABLE";
    if (status == VehicleStatus::RESERVED) return "RESERVED";
    return "RENTED";
}

int main() {
    VehicleFactory factory;
    vector<Vehicle> fleet;
    for (auto& v : factory.createVehicles("BR1", VehicleCategory::ECONOMY, 2)) fleet.push_back(v);
    for (auto& v : factory.createVehicles("BR1", VehicleCategory::SUV, 1)) fleet.push_back(v);
    for (auto& v : factory.createVehicles("BR2", VehicleCategory::ECONOMY, 1)) fleet.push_back(v);
    for (auto& v : factory.createVehicles("BR2", VehicleCategory::LUXURY, 1)) fleet.push_back(v);
    for (const Vehicle& v : fleet) {
        cout << v.vehicleId << " " << categoryName(v.category) << " at " << v.currentBranchId << " is " << statusName(v.status) << endl;
    }

    Vehicle& first = fleet[0];
    first.status = VehicleStatus::RESERVED;
    cout << first.vehicleId << " available after reserve: " << boolalpha << first.isAvailable() << endl;
    first.status = VehicleStatus::RENTED;
    cout << first.vehicleId << " is " << statusName(first.status) << endl;
    first.status = VehicleStatus::AVAILABLE;
    first.currentBranchId = "BR2";
    cout << first.vehicleId << " returned to " << first.currentBranchId << ", available: " << first.isAvailable() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        VehicleFactory factory = new VehicleFactory();
        List<Vehicle> fleet = new List<Vehicle>();
        fleet.AddRange(factory.CreateVehicles("BR1", VehicleCategory.ECONOMY, 2));
        fleet.AddRange(factory.CreateVehicles("BR1", VehicleCategory.SUV, 1));
        fleet.AddRange(factory.CreateVehicles("BR2", VehicleCategory.ECONOMY, 1));
        fleet.AddRange(factory.CreateVehicles("BR2", VehicleCategory.LUXURY, 1));
        foreach (Vehicle v in fleet)
        {
            Console.WriteLine(v.VehicleId + " " + v.Category + " at " + v.CurrentBranchId + " is " + v.Status);
        }

        Vehicle first = fleet[0];
        first.Status = VehicleStatus.RESERVED;
        Console.WriteLine(first.VehicleId + " available after reserve: " + (first.IsAvailable() ? "true" : "false"));
        first.Status = VehicleStatus.RENTED;
        Console.WriteLine(first.VehicleId + " is " + first.Status);
        first.Status = VehicleStatus.AVAILABLE;
        first.CurrentBranchId = "BR2";
        Console.WriteLine(first.VehicleId + " returned to " + first.CurrentBranchId + ", available: " + (first.IsAvailable() ? "true" : "false"));
    }
}

enum VehicleCategory { ECONOMY, SUV, LUXURY }

enum VehicleStatus { AVAILABLE, RESERVED, RENTED }

class Vehicle
{
    public string VehicleId { get; private set; }
    public VehicleCategory Category { get; private set; }
    public string CurrentBranchId { get; set; }
    public VehicleStatus Status { get; set; }

    public Vehicle(string vehicleId, VehicleCategory category, string branchId)
    {
        VehicleId = vehicleId;
        Category = category;
        CurrentBranchId = branchId;
        Status = VehicleStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == VehicleStatus.AVAILABLE;
    }
}

class VehicleFactory
{
    private readonly Dictionary<string, int> counters = new Dictionary<string, int>();

    public List<Vehicle> CreateVehicles(string branchId, VehicleCategory category, int count)
    {
        string prefix = PrefixFor(category);
        List<Vehicle> created = new List<Vehicle>();
        for (int i = 0; i < count; i++)
        {
            int current;
            counters.TryGetValue(prefix, out current);
            int n = current + 1;
            counters[prefix] = n;
            created.Add(new Vehicle(prefix + n, category, branchId));
        }
        return created;
    }

    private string PrefixFor(VehicleCategory category)
    {
        switch (category)
        {
            case VehicleCategory.ECONOMY:
                return "ECO";
            case VehicleCategory.SUV:
                return "SUV";
            default:
                return "LUX";
        }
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

type VehicleCategory int

const (
	ECONOMY VehicleCategory = iota
	SUV
	LUXURY
)

func (c VehicleCategory) String() string {
	switch c {
	case ECONOMY:
		return "ECONOMY"
	case SUV:
		return "SUV"
	}
	return "LUXURY"
}

type VehicleStatus int

const (
	AVAILABLE VehicleStatus = iota
	RESERVED
	RENTED
)

func (s VehicleStatus) String() string {
	switch s {
	case AVAILABLE:
		return "AVAILABLE"
	case RESERVED:
		return "RESERVED"
	}
	return "RENTED"
}

type Vehicle struct {
	vehicleId       string
	category        VehicleCategory
	currentBranchId string
	status          VehicleStatus
}

func NewVehicle(vehicleId string, category VehicleCategory, branchId string) *Vehicle {
	return &Vehicle{
		vehicleId:       vehicleId,
		category:        category,
		currentBranchId: branchId,
		status:          AVAILABLE,
	}
}

func (v *Vehicle) GetVehicleId() string { return v.vehicleId }

func (v *Vehicle) GetCategory() VehicleCategory { return v.category }

func (v *Vehicle) GetCurrentBranchId() string { return v.currentBranchId }

func (v *Vehicle) GetStatus() VehicleStatus { return v.status }

func (v *Vehicle) SetStatus(status VehicleStatus) { v.status = status }

func (v *Vehicle) SetCurrentBranchId(branchId string) { v.currentBranchId = branchId }

func (v *Vehicle) IsAvailable() bool { return v.status == AVAILABLE }

type VehicleFactory struct {
	counters map[string]int
}

func NewVehicleFactory() *VehicleFactory {
	return &VehicleFactory{counters: make(map[string]int)}
}

func (f *VehicleFactory) CreateVehicles(branchId string, category VehicleCategory, count int) []*Vehicle {
	prefix := f.prefixFor(category)
	created := []*Vehicle{}
	for i := 0; i < count; i++ {
		n := f.counters[prefix] + 1
		f.counters[prefix] = n
		created = append(created, NewVehicle(prefix+strconv.Itoa(n), category, branchId))
	}
	return created
}

func (f *VehicleFactory) prefixFor(category VehicleCategory) string {
	switch category {
	case ECONOMY:
		return "ECO"
	case SUV:
		return "SUV"
	}
	return "LUX"
}

func main() {
	factory := NewVehicleFactory()
	fleet := []*Vehicle{}
	fleet = append(fleet, factory.CreateVehicles("BR1", ECONOMY, 2)...)
	fleet = append(fleet, factory.CreateVehicles("BR1", SUV, 1)...)
	fleet = append(fleet, factory.CreateVehicles("BR2", ECONOMY, 1)...)
	fleet = append(fleet, factory.CreateVehicles("BR2", LUXURY, 1)...)
	for _, v := range fleet {
		fmt.Println(v.GetVehicleId() + " " + v.GetCategory().String() + " at " + v.GetCurrentBranchId() + " is " + v.GetStatus().String())
	}

	first := fleet[0]
	first.SetStatus(RESERVED)
	fmt.Printf("%s available after reserve: %t\n", first.GetVehicleId(), first.IsAvailable())
	first.SetStatus(RENTED)
	fmt.Println(first.GetVehicleId() + " is " + first.GetStatus().String())
	first.SetStatus(AVAILABLE)
	first.SetCurrentBranchId("BR2")
	fmt.Printf("%s returned to %s, available: %t\n", first.GetVehicleId(), first.GetCurrentBranchId(), first.IsAvailable())
}

```

VehiclePricingStrategy, StandardVehiclePricingStrategy, Reservation and Bill:

**java**

```java
public class Main {
    public static void main(String[] args) {
        VehiclePricingStrategy pricing = new StandardVehiclePricingStrategy();
        Vehicle economy = new Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1");
        Vehicle suv = new Vehicle("SUV1", VehicleCategory.SUV, "BR1");
        Vehicle luxury = new Vehicle("LUX1", VehicleCategory.LUXURY, "BR2");
        System.out.println("ECONOMY for 3 days: " + pricing.calculateCost(economy, 3, "BR1", "BR2"));
        System.out.println("SUV for 2 days: " + pricing.calculateCost(suv, 2, "BR1", "BR1"));
        System.out.println("LUXURY for 7 days with discount: " + pricing.calculateCost(luxury, 7, "BR2", "BR2"));

        Reservation reservation = new Reservation("RES-1", "Alice", "ECO1", "BR1", "BR2", 3);
        System.out.println("Reservation " + reservation.getReservationId() + " for " + reservation.getCustomerId()
                + ": " + reservation.getVehicleId() + " from " + reservation.getPickupBranchId()
                + " to " + reservation.getDropoffBranchId() + " for " + reservation.getPlannedDays()
                + " days, status " + reservation.getStatus());
        reservation.setStatus("RETURNED");
        System.out.println("Reservation " + reservation.getReservationId() + " status " + reservation.getStatus());

        Bill oneWay = new Bill(120.0, 25.0, 0.0);
        System.out.println("One way bill: base " + oneWay.getBaseCost() + ", one way " + oneWay.getOneWayFee()
                + ", late " + oneWay.getLateFee() + ", total " + oneWay.getTotal());
        Bill late = new Bill(140.0, 0.0, 105.0);
        System.out.println("Late bill: base " + late.getBaseCost() + ", one way " + late.getOneWayFee()
                + ", late " + late.getLateFee() + ", total " + late.getTotal());
    }
}

// Strategy interface: how a rental's cost is computed.
interface VehiclePricingStrategy {
    double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId);
}

// Standard pricing: per-category daily rate, discount for long rentals.
class StandardVehiclePricingStrategy implements VehiclePricingStrategy {
    private double dailyRate(VehicleCategory category) {
        switch (category) {               // rate table
            case ECONOMY: return 40.0;
            case SUV: return 70.0;
            default: return 120.0;
        }
    }

    @Override
    public double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId) {
        double rate = dailyRate(vehicle.getCategory()); // base per-day rate
        double base = rate * days;                       // total before discount
        if (days >= 7) {                                  // long-duration discount
            base = base * 0.9;                             // 10 percent off
        }
        return base; // final base cost (fees added separately)
    }
}

// A single rental request end-to-end.
class Reservation {
    private final String reservationId;   // unique id
    private final String customerId;      // who booked it
    private final String vehicleId;       // which vehicle
    private final String pickupBranchId;  // where it starts
    private final String dropoffBranchId; // where it ends
    private final int plannedDays;        // how long it was planned for
    private String status;                // CONFIRMED, RETURNED

    public Reservation(String reservationId, String customerId, String vehicleId,
                        String pickupBranchId, String dropoffBranchId, int plannedDays) {
        this.reservationId = reservationId;   // store id
        this.customerId = customerId;         // store customer
        this.vehicleId = vehicleId;           // store vehicle
        this.pickupBranchId = pickupBranchId; // store pickup branch
        this.dropoffBranchId = dropoffBranchId; // store dropoff branch
        this.plannedDays = plannedDays;       // store planned duration
        this.status = "CONFIRMED";            // starts confirmed
    }

    public String getReservationId() { return reservationId; }     // id getter
    public String getCustomerId() { return customerId; }           // customer getter
    public String getVehicleId() { return vehicleId; }             // vehicle getter
    public String getPickupBranchId() { return pickupBranchId; }   // pickup getter
    public String getDropoffBranchId() { return dropoffBranchId; } // dropoff getter
    public int getPlannedDays() { return plannedDays; }            // planned days getter
    public String getStatus() { return status; }                  // status getter
    public void setStatus(String status) { this.status = status; } // status setter
}

// The final computed charge for a completed rental.
class Bill {
    private final double baseCost;  // rate times days (minus discount)
    private final double oneWayFee; // charged if pickup != dropoff branch
    private final double lateFee;   // charged if returned late

    public Bill(double baseCost, double oneWayFee, double lateFee) {
        this.baseCost = baseCost;   // store base
        this.oneWayFee = oneWayFee; // store one-way fee
        this.lateFee = lateFee;     // store late fee
    }

    public double getTotal() { return baseCost + oneWayFee + lateFee; } // sum of all charges
    public double getBaseCost() { return baseCost; }   // base getter
    public double getOneWayFee() { return oneWayFee; } // one-way getter
    public double getLateFee() { return lateFee; }     // late getter
}

enum VehicleCategory {
    ECONOMY,
    SUV,
    LUXURY
}

enum VehicleStatus {
    AVAILABLE,
    RESERVED,
    RENTED
}

class Vehicle {
    private final String vehicleId;
    private final VehicleCategory category;
    private String currentBranchId;
    private VehicleStatus status;

    public Vehicle(String vehicleId, VehicleCategory category, String branchId) {
        this.vehicleId = vehicleId;
        this.category = category;
        this.currentBranchId = branchId;
        this.status = VehicleStatus.AVAILABLE;
    }

    public String getVehicleId() { return vehicleId; }
    public VehicleCategory getCategory() { return category; }
    public String getCurrentBranchId() { return currentBranchId; }
    public VehicleStatus getStatus() { return status; }

    public void setStatus(VehicleStatus status) { this.status = status; }
    public void setCurrentBranchId(String branchId) { this.currentBranchId = branchId; }

    public boolean isAvailable() { return status == VehicleStatus.AVAILABLE; }
}

```

**python**

```python
from enum import Enum

class VehicleCategory(Enum):
    ECONOMY = "ECONOMY"
    SUV = "SUV"
    LUXURY = "LUXURY"

class VehicleStatus(Enum):
    AVAILABLE = "AVAILABLE"
    RESERVED = "RESERVED"
    RENTED = "RENTED"

class Vehicle:
    def __init__(self, vehicle_id, category, branch_id):
        self.vehicle_id = vehicle_id
        self.category = category
        self.current_branch_id = branch_id
        self.status = VehicleStatus.AVAILABLE

    def is_available(self):
        return self.status == VehicleStatus.AVAILABLE


# Strategy interface: how a rental's cost is computed.
class VehiclePricingStrategy:
    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        raise NotImplementedError  # concrete strategies must implement this

# Standard pricing: per-category daily rate, discount for long rentals.
class StandardVehiclePricingStrategy(VehiclePricingStrategy):
    def _daily_rate(self, category):
        if category == VehicleCategory.ECONOMY:  # economy rate
            return 40.0
        if category == VehicleCategory.SUV:       # suv rate
            return 70.0
        return 120.0                               # luxury rate

    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        rate = self._daily_rate(vehicle.category)  # base per-day rate
        base = rate * days                          # total before discount
        if days >= 7:                                # long-duration discount
            base = base * 0.9                         # 10 percent off
        return base  # final base cost (fees added separately)

# A single rental request end-to-end.
class Reservation:
    def __init__(self, reservation_id, customer_id, vehicle_id,
                 pickup_branch_id, dropoff_branch_id, planned_days):
        self.reservation_id = reservation_id      # unique id
        self.customer_id = customer_id            # who booked it
        self.vehicle_id = vehicle_id              # which vehicle
        self.pickup_branch_id = pickup_branch_id  # where it starts
        self.dropoff_branch_id = dropoff_branch_id  # where it ends
        self.planned_days = planned_days          # how long it was planned for
        self.status = "CONFIRMED"                 # starts confirmed

# The final computed charge for a completed rental.
class Bill:
    def __init__(self, base_cost, one_way_fee, late_fee):
        self.base_cost = base_cost    # rate times days (minus discount)
        self.one_way_fee = one_way_fee  # charged if pickup != dropoff branch
        self.late_fee = late_fee      # charged if returned late

    def get_total(self):
        return self.base_cost + self.one_way_fee + self.late_fee  # sum of all charges


def main():
    pricing = StandardVehiclePricingStrategy()
    economy = Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1")
    suv = Vehicle("SUV1", VehicleCategory.SUV, "BR1")
    luxury = Vehicle("LUX1", VehicleCategory.LUXURY, "BR2")
    print(f"ECONOMY for 3 days: {pricing.calculate_cost(economy, 3, 'BR1', 'BR2')}")
    print(f"SUV for 2 days: {pricing.calculate_cost(suv, 2, 'BR1', 'BR1')}")
    print(f"LUXURY for 7 days with discount: {pricing.calculate_cost(luxury, 7, 'BR2', 'BR2')}")

    reservation = Reservation("RES-1", "Alice", "ECO1", "BR1", "BR2", 3)
    print(f"Reservation {reservation.reservation_id} for {reservation.customer_id}: "
          f"{reservation.vehicle_id} from {reservation.pickup_branch_id} to {reservation.dropoff_branch_id} "
          f"for {reservation.planned_days} days, status {reservation.status}")
    reservation.status = "RETURNED"
    print(f"Reservation {reservation.reservation_id} status {reservation.status}")

    one_way = Bill(120.0, 25.0, 0.0)
    print(f"One way bill: base {one_way.base_cost}, one way {one_way.one_way_fee}, "
          f"late {one_way.late_fee}, total {one_way.get_total()}")
    late = Bill(140.0, 0.0, 105.0)
    print(f"Late bill: base {late.base_cost}, one way {late.one_way_fee}, "
          f"late {late.late_fee}, total {late.get_total()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

enum class VehicleCategory { ECONOMY, SUV, LUXURY };

enum class VehicleStatus { AVAILABLE, RESERVED, RENTED };

class Vehicle {
public:
    string vehicleId;
    VehicleCategory category;
    string currentBranchId;
    VehicleStatus status;

    Vehicle(string id, VehicleCategory cat, string branchId)
        : vehicleId(id), category(cat), currentBranchId(branchId), status(VehicleStatus::AVAILABLE) {}

    bool isAvailable() const { return status == VehicleStatus::AVAILABLE; }
};

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string s = out.str();
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

// Strategy interface: how a rental's cost is computed.
class VehiclePricingStrategy {
public:
    virtual double calculateCost(const Vehicle& vehicle, int days,
                                  const string& pickupBranchId, const string& dropoffBranchId) = 0;
    virtual ~VehiclePricingStrategy() {}
};

// Standard pricing: per-category daily rate, discount for long rentals.
class StandardVehiclePricingStrategy : public VehiclePricingStrategy {
    double dailyRate(VehicleCategory category) {
        if (category == VehicleCategory::ECONOMY) return 40.0; // economy rate
        if (category == VehicleCategory::SUV) return 70.0;     // suv rate
        return 120.0;                                            // luxury rate
    }

public:
    double calculateCost(const Vehicle& vehicle, int days,
                          const string& pickupBranchId, const string& dropoffBranchId) override {
        double rate = dailyRate(vehicle.category); // base per-day rate
        double base = rate * days;                  // total before discount
        if (days >= 7) {                             // long-duration discount
            base = base * 0.9;                        // 10 percent off
        }
        return base; // final base cost (fees added separately)
    }
};

// A single rental request end-to-end.
class Reservation {
public:
    string reservationId;   // unique id
    string customerId;      // who booked it
    string vehicleId;       // which vehicle
    string pickupBranchId;  // where it starts
    string dropoffBranchId; // where it ends
    int plannedDays;        // how long it was planned for
    string status;          // CONFIRMED, RETURNED

    Reservation(string resId, string custId, string vehId,
                string pickup, string dropoff, int days)
        : reservationId(resId), customerId(custId), vehicleId(vehId),
          pickupBranchId(pickup), dropoffBranchId(dropoff), plannedDays(days), status("CONFIRMED") {}
    // constructor stores all fields and starts the reservation as CONFIRMED
};

// The final computed charge for a completed rental.
class Bill {
public:
    double baseCost;  // rate times days (minus discount)
    double oneWayFee;  // charged if pickup != dropoff branch
    double lateFee;    // charged if returned late

    Bill(double base, double oneWay, double late) : baseCost(base), oneWayFee(oneWay), lateFee(late) {}
    // constructor stores the three charge components

    double getTotal() const { return baseCost + oneWayFee + lateFee; } // sum of all charges
};

int main() {
    StandardVehiclePricingStrategy standard;
    VehiclePricingStrategy& pricing = standard;
    Vehicle economy("ECO1", VehicleCategory::ECONOMY, "BR1");
    Vehicle suv("SUV1", VehicleCategory::SUV, "BR1");
    Vehicle luxury("LUX1", VehicleCategory::LUXURY, "BR2");
    cout << "ECONOMY for 3 days: " << formatAmount(pricing.calculateCost(economy, 3, "BR1", "BR2")) << endl;
    cout << "SUV for 2 days: " << formatAmount(pricing.calculateCost(suv, 2, "BR1", "BR1")) << endl;
    cout << "LUXURY for 7 days with discount: " << formatAmount(pricing.calculateCost(luxury, 7, "BR2", "BR2")) << endl;

    Reservation reservation("RES-1", "Alice", "ECO1", "BR1", "BR2", 3);
    cout << "Reservation " << reservation.reservationId << " for " << reservation.customerId
         << ": " << reservation.vehicleId << " from " << reservation.pickupBranchId
         << " to " << reservation.dropoffBranchId << " for " << reservation.plannedDays
         << " days, status " << reservation.status << endl;
    reservation.status = "RETURNED";
    cout << "Reservation " << reservation.reservationId << " status " << reservation.status << endl;

    Bill oneWay(120.0, 25.0, 0.0);
    cout << "One way bill: base " << formatAmount(oneWay.baseCost) << ", one way " << formatAmount(oneWay.oneWayFee)
         << ", late " << formatAmount(oneWay.lateFee) << ", total " << formatAmount(oneWay.getTotal()) << endl;
    Bill late(140.0, 0.0, 105.0);
    cout << "Late bill: base " << formatAmount(late.baseCost) << ", one way " << formatAmount(late.oneWayFee)
         << ", late " << formatAmount(late.lateFee) << ", total " << formatAmount(late.getTotal()) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        VehiclePricingStrategy pricing = new StandardVehiclePricingStrategy();
        Vehicle economy = new Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1");
        Vehicle suv = new Vehicle("SUV1", VehicleCategory.SUV, "BR1");
        Vehicle luxury = new Vehicle("LUX1", VehicleCategory.LUXURY, "BR2");
        Console.WriteLine("ECONOMY for 3 days: " + Amount.Format(pricing.CalculateCost(economy, 3, "BR1", "BR2")));
        Console.WriteLine("SUV for 2 days: " + Amount.Format(pricing.CalculateCost(suv, 2, "BR1", "BR1")));
        Console.WriteLine("LUXURY for 7 days with discount: " + Amount.Format(pricing.CalculateCost(luxury, 7, "BR2", "BR2")));

        Reservation reservation = new Reservation("RES-1", "Alice", "ECO1", "BR1", "BR2", 3);
        Console.WriteLine("Reservation " + reservation.ReservationId + " for " + reservation.CustomerId
                + ": " + reservation.VehicleId + " from " + reservation.PickupBranchId
                + " to " + reservation.DropoffBranchId + " for " + reservation.PlannedDays
                + " days, status " + reservation.Status);
        reservation.Status = "RETURNED";
        Console.WriteLine("Reservation " + reservation.ReservationId + " status " + reservation.Status);

        Bill oneWay = new Bill(120.0, 25.0, 0.0);
        Console.WriteLine("One way bill: base " + Amount.Format(oneWay.BaseCost) + ", one way " + Amount.Format(oneWay.OneWayFee)
                + ", late " + Amount.Format(oneWay.LateFee) + ", total " + Amount.Format(oneWay.GetTotal()));
        Bill late = new Bill(140.0, 0.0, 105.0);
        Console.WriteLine("Late bill: base " + Amount.Format(late.BaseCost) + ", one way " + Amount.Format(late.OneWayFee)
                + ", late " + Amount.Format(late.LateFee) + ", total " + Amount.Format(late.GetTotal()));
    }
}

enum VehicleCategory { ECONOMY, SUV, LUXURY }

enum VehicleStatus { AVAILABLE, RESERVED, RENTED }

class Vehicle
{
    public string VehicleId { get; private set; }
    public VehicleCategory Category { get; private set; }
    public string CurrentBranchId { get; set; }
    public VehicleStatus Status { get; set; }

    public Vehicle(string vehicleId, VehicleCategory category, string branchId)
    {
        VehicleId = vehicleId;
        Category = category;
        CurrentBranchId = branchId;
        Status = VehicleStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == VehicleStatus.AVAILABLE;
    }
}

interface VehiclePricingStrategy
{
    double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId);
}

class StandardVehiclePricingStrategy : VehiclePricingStrategy
{
    private double DailyRate(VehicleCategory category)
    {
        switch (category)
        {
            case VehicleCategory.ECONOMY:
                return 40.0;
            case VehicleCategory.SUV:
                return 70.0;
            default:
                return 120.0;
        }
    }

    public double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId)
    {
        double rate = DailyRate(vehicle.Category);
        double baseCost = rate * days;
        if (days >= 7)
        {
            baseCost = baseCost * 0.9;
        }
        return baseCost;
    }
}

class Reservation
{
    public string ReservationId { get; private set; }
    public string CustomerId { get; private set; }
    public string VehicleId { get; private set; }
    public string PickupBranchId { get; private set; }
    public string DropoffBranchId { get; private set; }
    public int PlannedDays { get; private set; }
    public string Status { get; set; }

    public Reservation(string reservationId, string customerId, string vehicleId,
                       string pickupBranchId, string dropoffBranchId, int plannedDays)
    {
        ReservationId = reservationId;
        CustomerId = customerId;
        VehicleId = vehicleId;
        PickupBranchId = pickupBranchId;
        DropoffBranchId = dropoffBranchId;
        PlannedDays = plannedDays;
        Status = "CONFIRMED";
    }
}

class Bill
{
    public double BaseCost { get; private set; }
    public double OneWayFee { get; private set; }
    public double LateFee { get; private set; }

    public Bill(double baseCost, double oneWayFee, double lateFee)
    {
        BaseCost = baseCost;
        OneWayFee = oneWayFee;
        LateFee = lateFee;
    }

    public double GetTotal()
    {
        return BaseCost + OneWayFee + LateFee;
    }
}

static class Amount
{
    public static string Format(double value)
    {
        string s = value.ToString(CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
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

type VehicleCategory int

const (
	ECONOMY VehicleCategory = iota
	SUV
	LUXURY
)

func (c VehicleCategory) String() string {
	switch c {
	case ECONOMY:
		return "ECONOMY"
	case SUV:
		return "SUV"
	}
	return "LUXURY"
}

type VehicleStatus int

const (
	AVAILABLE VehicleStatus = iota
	RESERVED
	RENTED
)

func (s VehicleStatus) String() string {
	switch s {
	case AVAILABLE:
		return "AVAILABLE"
	case RESERVED:
		return "RESERVED"
	}
	return "RENTED"
}

type Vehicle struct {
	vehicleId       string
	category        VehicleCategory
	currentBranchId string
	status          VehicleStatus
}

func NewVehicle(vehicleId string, category VehicleCategory, branchId string) *Vehicle {
	return &Vehicle{
		vehicleId:       vehicleId,
		category:        category,
		currentBranchId: branchId,
		status:          AVAILABLE,
	}
}

func (v *Vehicle) GetVehicleId() string { return v.vehicleId }

func (v *Vehicle) GetCategory() VehicleCategory { return v.category }

func (v *Vehicle) GetCurrentBranchId() string { return v.currentBranchId }

func (v *Vehicle) GetStatus() VehicleStatus { return v.status }

func (v *Vehicle) SetStatus(status VehicleStatus) { v.status = status }

func (v *Vehicle) SetCurrentBranchId(branchId string) { v.currentBranchId = branchId }

func (v *Vehicle) IsAvailable() bool { return v.status == AVAILABLE }

type VehiclePricingStrategy interface {
	CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64
}

type StandardVehiclePricingStrategy struct{}

func (s *StandardVehiclePricingStrategy) dailyRate(category VehicleCategory) float64 {
	switch category {
	case ECONOMY:
		return 40.0
	case SUV:
		return 70.0
	}
	return 120.0
}

func (s *StandardVehiclePricingStrategy) CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64 {
	rate := s.dailyRate(vehicle.GetCategory())
	base := rate * float64(days)
	if days >= 7 {
		base = base * 0.9
	}
	return base
}

type Reservation struct {
	reservationId   string
	customerId      string
	vehicleId       string
	pickupBranchId  string
	dropoffBranchId string
	plannedDays     int
	status          string
}

func NewReservation(reservationId, customerId, vehicleId, pickupBranchId, dropoffBranchId string, plannedDays int) *Reservation {
	return &Reservation{
		reservationId:   reservationId,
		customerId:      customerId,
		vehicleId:       vehicleId,
		pickupBranchId:  pickupBranchId,
		dropoffBranchId: dropoffBranchId,
		plannedDays:     plannedDays,
		status:          "CONFIRMED",
	}
}

func (r *Reservation) GetReservationId() string { return r.reservationId }

func (r *Reservation) GetCustomerId() string { return r.customerId }

func (r *Reservation) GetVehicleId() string { return r.vehicleId }

func (r *Reservation) GetPickupBranchId() string { return r.pickupBranchId }

func (r *Reservation) GetDropoffBranchId() string { return r.dropoffBranchId }

func (r *Reservation) GetPlannedDays() int { return r.plannedDays }

func (r *Reservation) GetStatus() string { return r.status }

func (r *Reservation) SetStatus(status string) { r.status = status }

type Bill struct {
	baseCost  float64
	oneWayFee float64
	lateFee   float64
}

func NewBill(baseCost, oneWayFee, lateFee float64) *Bill {
	return &Bill{baseCost: baseCost, oneWayFee: oneWayFee, lateFee: lateFee}
}

func (b *Bill) GetTotal() float64 { return b.baseCost + b.oneWayFee + b.lateFee }

func (b *Bill) GetBaseCost() float64 { return b.baseCost }

func (b *Bill) GetOneWayFee() float64 { return b.oneWayFee }

func (b *Bill) GetLateFee() float64 { return b.lateFee }

func formatAmount(value float64) string {
	s := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

func main() {
	var pricing VehiclePricingStrategy = &StandardVehiclePricingStrategy{}
	economy := NewVehicle("ECO1", ECONOMY, "BR1")
	suv := NewVehicle("SUV1", SUV, "BR1")
	luxury := NewVehicle("LUX1", LUXURY, "BR2")
	fmt.Println("ECONOMY for 3 days: " + formatAmount(pricing.CalculateCost(economy, 3, "BR1", "BR2")))
	fmt.Println("SUV for 2 days: " + formatAmount(pricing.CalculateCost(suv, 2, "BR1", "BR1")))
	fmt.Println("LUXURY for 7 days with discount: " + formatAmount(pricing.CalculateCost(luxury, 7, "BR2", "BR2")))

	reservation := NewReservation("RES-1", "Alice", "ECO1", "BR1", "BR2", 3)
	fmt.Printf("Reservation %s for %s: %s from %s to %s for %d days, status %s\n",
		reservation.GetReservationId(), reservation.GetCustomerId(), reservation.GetVehicleId(),
		reservation.GetPickupBranchId(), reservation.GetDropoffBranchId(), reservation.GetPlannedDays(),
		reservation.GetStatus())
	reservation.SetStatus("RETURNED")
	fmt.Println("Reservation " + reservation.GetReservationId() + " status " + reservation.GetStatus())

	oneWay := NewBill(120.0, 25.0, 0.0)
	fmt.Println("One way bill: base " + formatAmount(oneWay.GetBaseCost()) + ", one way " + formatAmount(oneWay.GetOneWayFee()) +
		", late " + formatAmount(oneWay.GetLateFee()) + ", total " + formatAmount(oneWay.GetTotal()))
	late := NewBill(140.0, 0.0, 105.0)
	fmt.Println("Late bill: base " + formatAmount(late.GetBaseCost()) + ", one way " + formatAmount(late.GetOneWayFee()) +
		", late " + formatAmount(late.GetLateFee()) + ", total " + formatAmount(late.GetTotal()))
}

```

RentalObserver, ConsoleRentalObserver and CarRentalService:

**java**

```java
public class Main {
    public static void main(String[] args) {
        CarRentalService service = new CarRentalService(new StandardVehiclePricingStrategy());
        service.addObserver(new ConsoleRentalObserver());
        service.addVehicle(new Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1"));
        service.addVehicle(new Vehicle("SUV1", VehicleCategory.SUV, "BR1"));

        Reservation r1 = service.reserveVehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3);
        service.pickUp(r1.getReservationId());
        Bill bill1 = service.returnVehicle(r1.getReservationId(), 3);
        System.out.println("Bill " + r1.getReservationId() + ": base " + bill1.getBaseCost() + ", one way "
                + bill1.getOneWayFee() + ", late " + bill1.getLateFee());

        try {
            service.reserveVehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2);
        } catch (VehicleNotAvailableException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        Reservation r2 = service.reserveVehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2);
        service.pickUp(r2.getReservationId());
        Bill bill2 = service.returnVehicle(r2.getReservationId(), 3);
        System.out.println("Bill " + r2.getReservationId() + ": base " + bill2.getBaseCost() + ", one way "
                + bill2.getOneWayFee() + ", late " + bill2.getLateFee());

        try {
            service.returnVehicle(r2.getReservationId(), 3);
        } catch (VehicleNotRentedException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        try {
            service.reserveVehicle("Dave", VehicleCategory.SUV, "BR1", "BR1", 0);
        } catch (InvalidReservationException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        try {
            service.pickUp("RES-99");
        } catch (InvalidReservationException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

// Observer interface: reacts to rental lifecycle events.
interface RentalObserver {
    void onReservationConfirmed(Reservation reservation);          // reservation created
    void onReservationRejected(String customerId, String reason);  // reservation refused
    void onVehiclePickedUp(Reservation reservation);                // customer took the vehicle
    void onVehicleReturned(Reservation reservation, Bill bill);     // customer returned it
}

// Simple observer that prints events to the console.
class ConsoleRentalObserver implements RentalObserver {
    @Override
    public void onReservationConfirmed(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " confirmed for customer " + reservation.getCustomerId());
    }

    @Override
    public void onReservationRejected(String customerId, String reason) {
        System.out.println("Reservation rejected for customer " + customerId + ": " + reason);
    }

    @Override
    public void onVehiclePickedUp(Reservation reservation) {
        System.out.println("Vehicle " + reservation.getVehicleId() + " picked up by " + reservation.getCustomerId());
    }

    @Override
    public void onVehicleReturned(Reservation reservation, Bill bill) {
        System.out.println("Vehicle " + reservation.getVehicleId() + " returned by " + reservation.getCustomerId() + ", total: " + bill.getTotal());
    }
}

// Custom exceptions for the realistic failure modes.
class VehicleNotAvailableException extends RuntimeException {
    public VehicleNotAvailableException(String msg) { super(msg); }
}
class InvalidReservationException extends RuntimeException {
    public InvalidReservationException(String msg) { super(msg); }
}
class VehicleNotRentedException extends RuntimeException {
    public VehicleNotRentedException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class CarRentalService {
    private final java.util.Map<String, Vehicle> vehicles = new java.util.HashMap<>();       // vehicleId -> Vehicle
    private final java.util.Map<String, Reservation> reservations = new java.util.HashMap<>(); // reservationId -> Reservation
    private final VehiclePricingStrategy pricingStrategy;   // pluggable pricing
    private final java.util.List<RentalObserver> observers = new java.util.ArrayList<>(); // listeners
    private int reservationCounter = 0; // simple id generator

    public CarRentalService(VehiclePricingStrategy pricingStrategy) {
        this.pricingStrategy = pricingStrategy; // store chosen strategy
    }

    public void addVehicle(Vehicle vehicle) { vehicles.put(vehicle.getVehicleId(), vehicle); } // register a vehicle
    public void addObserver(RentalObserver observer) { observers.add(observer); }               // register a listener

    // Finds a free vehicle of the given category at the pickup branch, or throws.
    public synchronized Reservation reserveVehicle(String customerId, VehicleCategory category,
                                                     String pickupBranchId, String dropoffBranchId, int plannedDays) {
        if (plannedDays <= 0) {                                    // guard against bad input
            throw new InvalidReservationException("plannedDays must be positive");
        }
        Vehicle found = null;                                      // will hold the matching vehicle
        for (Vehicle v : vehicles.values()) {                       // scan all vehicles
            if (v.getCategory() == category
                    && v.getCurrentBranchId().equals(pickupBranchId)
                    && v.isAvailable()) {                            // match category, branch, and free
                found = v;                                           // remember it
                break;                                                // stop at first match
            }
        }
        if (found == null) {                                        // nothing matched
            for (RentalObserver obs : observers) obs.onReservationRejected(customerId, "Vehicle not available"); // notify
            throw new VehicleNotAvailableException("No " + category + " vehicle available at " + pickupBranchId);
        }
        found.setStatus(VehicleStatus.RESERVED);                    // claim the vehicle
        reservationCounter++;                                        // bump id counter
        String reservationId = "RES-" + reservationCounter;          // build id
        Reservation reservation = new Reservation(reservationId, customerId, found.getVehicleId(),
                pickupBranchId, dropoffBranchId, plannedDays);        // build reservation
        reservations.put(reservationId, reservation);                // store it
        for (RentalObserver obs : observers) obs.onReservationConfirmed(reservation); // notify
        return reservation; // hand back to caller
    }

    // Marks a reserved vehicle as picked up (RENTED).
    public void pickUp(String reservationId) {
        Reservation reservation = reservations.get(reservationId);   // look up reservation
        if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle vehicle = vehicles.get(reservation.getVehicleId());   // look up vehicle
        vehicle.setStatus(VehicleStatus.RENTED);                      // mark rented
        for (RentalObserver obs : observers) obs.onVehiclePickedUp(reservation); // notify
    }

    // Computes the bill, frees the vehicle at the dropoff branch, and notifies observers.
    public Bill returnVehicle(String reservationId, int actualDays) {
        Reservation reservation = reservations.get(reservationId);    // look up reservation
        if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle vehicle = vehicles.get(reservation.getVehicleId());    // look up vehicle
        if (vehicle.getStatus() != VehicleStatus.RENTED) {              // must currently be rented
            throw new VehicleNotRentedException("Vehicle " + vehicle.getVehicleId() + " is not currently rented");
        }
        double base = pricingStrategy.calculateCost(vehicle, reservation.getPlannedDays(),
                reservation.getPickupBranchId(), reservation.getDropoffBranchId()); // base cost
        double oneWayFee = reservation.getPickupBranchId().equals(reservation.getDropoffBranchId()) ? 0.0 : 25.0; // flat fee if branches differ
        int lateDays = Math.max(0, actualDays-reservation.getPlannedDays());        // days beyond plan
        double dailyRate = base / Math.max(1, reservation.getPlannedDays());        // approximate per-day rate for late fee
        double lateFee = lateDays * dailyRate * 1.5;                                  // 1.5x rate per late day
        Bill bill = new Bill(base, oneWayFee, lateFee);                              // build bill
        vehicle.setStatus(VehicleStatus.AVAILABLE);                                   // free the vehicle
        vehicle.setCurrentBranchId(reservation.getDropoffBranchId());                 // it now lives at the dropoff branch
        reservation.setStatus("RETURNED");                                            // mark reservation done
        for (RentalObserver obs : observers) obs.onVehicleReturned(reservation, bill); // notify
        return bill; // hand back to caller
    }
}

enum VehicleCategory {
    ECONOMY,
    SUV,
    LUXURY
}

enum VehicleStatus {
    AVAILABLE,
    RESERVED,
    RENTED
}

class Vehicle {
    private final String vehicleId;
    private final VehicleCategory category;
    private String currentBranchId;
    private VehicleStatus status;

    public Vehicle(String vehicleId, VehicleCategory category, String branchId) {
        this.vehicleId = vehicleId;
        this.category = category;
        this.currentBranchId = branchId;
        this.status = VehicleStatus.AVAILABLE;
    }

    public String getVehicleId() { return vehicleId; }
    public VehicleCategory getCategory() { return category; }
    public String getCurrentBranchId() { return currentBranchId; }
    public VehicleStatus getStatus() { return status; }

    public void setStatus(VehicleStatus status) { this.status = status; }
    public void setCurrentBranchId(String branchId) { this.currentBranchId = branchId; }

    public boolean isAvailable() { return status == VehicleStatus.AVAILABLE; }
}

interface VehiclePricingStrategy {
    double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId);
}

class StandardVehiclePricingStrategy implements VehiclePricingStrategy {
    private double dailyRate(VehicleCategory category) {
        switch (category) {
            case ECONOMY: return 40.0;
            case SUV: return 70.0;
            default: return 120.0;
        }
    }

    @Override
    public double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId) {
        double rate = dailyRate(vehicle.getCategory());
        double base = rate * days;
        if (days >= 7) {
            base = base * 0.9;
        }
        return base;
    }
}

class Reservation {
    private final String reservationId;
    private final String customerId;
    private final String vehicleId;
    private final String pickupBranchId;
    private final String dropoffBranchId;
    private final int plannedDays;
    private String status;

    public Reservation(String reservationId, String customerId, String vehicleId,
                        String pickupBranchId, String dropoffBranchId, int plannedDays) {
        this.reservationId = reservationId;
        this.customerId = customerId;
        this.vehicleId = vehicleId;
        this.pickupBranchId = pickupBranchId;
        this.dropoffBranchId = dropoffBranchId;
        this.plannedDays = plannedDays;
        this.status = "CONFIRMED";
    }

    public String getReservationId() { return reservationId; }
    public String getCustomerId() { return customerId; }
    public String getVehicleId() { return vehicleId; }
    public String getPickupBranchId() { return pickupBranchId; }
    public String getDropoffBranchId() { return dropoffBranchId; }
    public int getPlannedDays() { return plannedDays; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

class Bill {
    private final double baseCost;
    private final double oneWayFee;
    private final double lateFee;

    public Bill(double baseCost, double oneWayFee, double lateFee) {
        this.baseCost = baseCost;
        this.oneWayFee = oneWayFee;
        this.lateFee = lateFee;
    }

    public double getTotal() { return baseCost + oneWayFee + lateFee; }
    public double getBaseCost() { return baseCost; }
    public double getOneWayFee() { return oneWayFee; }
    public double getLateFee() { return lateFee; }
}

```

**python**

```python
import threading
from enum import Enum

class VehicleCategory(Enum):
    ECONOMY = "ECONOMY"
    SUV = "SUV"
    LUXURY = "LUXURY"

class VehicleStatus(Enum):
    AVAILABLE = "AVAILABLE"
    RESERVED = "RESERVED"
    RENTED = "RENTED"

class Vehicle:
    def __init__(self, vehicle_id, category, branch_id):
        self.vehicle_id = vehicle_id
        self.category = category
        self.current_branch_id = branch_id
        self.status = VehicleStatus.AVAILABLE

    def is_available(self):
        return self.status == VehicleStatus.AVAILABLE


class VehiclePricingStrategy:
    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        raise NotImplementedError

class StandardVehiclePricingStrategy(VehiclePricingStrategy):
    def _daily_rate(self, category):
        if category == VehicleCategory.ECONOMY:
            return 40.0
        if category == VehicleCategory.SUV:
            return 70.0
        return 120.0

    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        rate = self._daily_rate(vehicle.category)
        base = rate * days
        if days >= 7:
            base = base * 0.9
        return base

class Reservation:
    def __init__(self, reservation_id, customer_id, vehicle_id,
                 pickup_branch_id, dropoff_branch_id, planned_days):
        self.reservation_id = reservation_id
        self.customer_id = customer_id
        self.vehicle_id = vehicle_id
        self.pickup_branch_id = pickup_branch_id
        self.dropoff_branch_id = dropoff_branch_id
        self.planned_days = planned_days
        self.status = "CONFIRMED"

class Bill:
    def __init__(self, base_cost, one_way_fee, late_fee):
        self.base_cost = base_cost
        self.one_way_fee = one_way_fee
        self.late_fee = late_fee

    def get_total(self):
        return self.base_cost + self.one_way_fee + self.late_fee


# Observer interface: reacts to rental lifecycle events.
class RentalObserver:
    def on_reservation_confirmed(self, reservation): raise NotImplementedError
    def on_reservation_rejected(self, customer_id, reason): raise NotImplementedError
    def on_vehicle_picked_up(self, reservation): raise NotImplementedError
    def on_vehicle_returned(self, reservation, bill): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleRentalObserver(RentalObserver):
    def on_reservation_confirmed(self, reservation):
        print(f"Reservation {reservation.reservation_id} confirmed for customer {reservation.customer_id}")

    def on_reservation_rejected(self, customer_id, reason):
        print(f"Reservation rejected for customer {customer_id}: {reason}")

    def on_vehicle_picked_up(self, reservation):
        print(f"Vehicle {reservation.vehicle_id} picked up by {reservation.customer_id}")

    def on_vehicle_returned(self, reservation, bill):
        print(f"Vehicle {reservation.vehicle_id} returned by {reservation.customer_id}, total: {bill.get_total()}")

# Custom exceptions for the realistic failure modes.
class VehicleNotAvailableException(Exception): pass
class InvalidReservationException(Exception): pass
class VehicleNotRentedException(Exception): pass

# The core orchestrator tying every piece together.
class CarRentalService:
    def __init__(self, pricing_strategy):
        self.vehicles = {}       # vehicleId -> Vehicle
        self.reservations = {}   # reservationId -> Reservation
        self.pricing_strategy = pricing_strategy  # pluggable pricing
        self.observers = []       # listeners
        self.reservation_counter = 0  # simple id generator
        self._lock = threading.Lock()

    def add_vehicle(self, vehicle):
        self.vehicles[vehicle.vehicle_id] = vehicle  # register a vehicle

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def reserve_vehicle(self, customer_id, category, pickup_branch_id, dropoff_branch_id, planned_days):
        with self._lock:
            if planned_days <= 0:  # guard against bad input
                raise InvalidReservationException("plannedDays must be positive")
            found = None  # will hold the matching vehicle
            for v in self.vehicles.values():  # scan all vehicles
                if v.category == category and v.current_branch_id == pickup_branch_id and v.is_available():
                    found = v  # remember it
                    break       # stop at first match
            if found is None:  # nothing matched
                for obs in self.observers:
                    obs.on_reservation_rejected(customer_id, "Vehicle not available")  # notify
                raise VehicleNotAvailableException(f"No {category.value} vehicle available at {pickup_branch_id}")
            found.status = VehicleStatus.RESERVED  # claim the vehicle
            self.reservation_counter += 1            # bump id counter
            reservation_id = f"RES-{self.reservation_counter}"  # build id
            reservation = Reservation(reservation_id, customer_id, found.vehicle_id,
                                       pickup_branch_id, dropoff_branch_id, planned_days)  # build reservation
            self.reservations[reservation_id] = reservation  # store it
            for obs in self.observers:
                obs.on_reservation_confirmed(reservation)  # notify
            return reservation  # hand back to caller

    def pick_up(self, reservation_id):
        reservation = self.reservations.get(reservation_id)  # look up reservation
        if reservation is None:
            raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
        vehicle = self.vehicles[reservation.vehicle_id]  # look up vehicle
        vehicle.status = VehicleStatus.RENTED             # mark rented
        for obs in self.observers:
            obs.on_vehicle_picked_up(reservation)  # notify

    def return_vehicle(self, reservation_id, actual_days):
        reservation = self.reservations.get(reservation_id)  # look up reservation
        if reservation is None:
            raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
        vehicle = self.vehicles[reservation.vehicle_id]  # look up vehicle
        if vehicle.status != VehicleStatus.RENTED:  # must currently be rented
            raise VehicleNotRentedException(f"Vehicle {vehicle.vehicle_id} is not currently rented")
        base = self.pricing_strategy.calculate_cost(vehicle, reservation.planned_days,
                                                      reservation.pickup_branch_id, reservation.dropoff_branch_id)  # base cost
        one_way_fee = 0.0 if reservation.pickup_branch_id == reservation.dropoff_branch_id else 25.0  # flat fee if branches differ
        late_days = max(0, actual_days-reservation.planned_days)  # days beyond plan
        daily_rate = base / max(1, reservation.planned_days)       # approximate per-day rate for late fee
        late_fee = late_days * daily_rate * 1.5                     # 1.5x rate per late day
        bill = Bill(base, one_way_fee, late_fee)                     # build bill
        vehicle.status = VehicleStatus.AVAILABLE                     # free the vehicle
        vehicle.current_branch_id = reservation.dropoff_branch_id    # it now lives at the dropoff branch
        reservation.status = "RETURNED"                              # mark reservation done
        for obs in self.observers:
            obs.on_vehicle_returned(reservation, bill)  # notify
        return bill  # hand back to caller


def print_bill(reservation, bill):
    print(f"Bill {reservation.reservation_id}: base {bill.base_cost}, one way {bill.one_way_fee}, late {bill.late_fee}")


def main():
    service = CarRentalService(StandardVehiclePricingStrategy())
    service.add_observer(ConsoleRentalObserver())
    service.add_vehicle(Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1"))
    service.add_vehicle(Vehicle("SUV1", VehicleCategory.SUV, "BR1"))

    r1 = service.reserve_vehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3)
    service.pick_up(r1.reservation_id)
    bill1 = service.return_vehicle(r1.reservation_id, 3)
    print_bill(r1, bill1)

    try:
        service.reserve_vehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2)
    except VehicleNotAvailableException as e:
        print(f"Caught: {e}")

    r2 = service.reserve_vehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2)
    service.pick_up(r2.reservation_id)
    bill2 = service.return_vehicle(r2.reservation_id, 3)
    print_bill(r2, bill2)

    try:
        service.return_vehicle(r2.reservation_id, 3)
    except VehicleNotRentedException as e:
        print(f"Caught: {e}")

    try:
        service.reserve_vehicle("Dave", VehicleCategory.SUV, "BR1", "BR1", 0)
    except InvalidReservationException as e:
        print(f"Caught: {e}")

    try:
        service.pick_up("RES-99")
    except InvalidReservationException as e:
        print(f"Caught: {e}")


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
#include <mutex>
using namespace std;

enum class VehicleCategory { ECONOMY, SUV, LUXURY };

enum class VehicleStatus { AVAILABLE, RESERVED, RENTED };

class Vehicle {
public:
    string vehicleId;
    VehicleCategory category;
    string currentBranchId;
    VehicleStatus status;

    Vehicle(string id, VehicleCategory cat, string branchId)
        : vehicleId(id), category(cat), currentBranchId(branchId), status(VehicleStatus::AVAILABLE) {}

    bool isAvailable() const { return status == VehicleStatus::AVAILABLE; }
};

string categoryName(VehicleCategory category) {
    if (category == VehicleCategory::ECONOMY) return "ECONOMY";
    if (category == VehicleCategory::SUV) return "SUV";
    return "LUXURY";
}

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string s = out.str();
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

class VehiclePricingStrategy {
public:
    virtual double calculateCost(const Vehicle& vehicle, int days,
                                  const string& pickupBranchId, const string& dropoffBranchId) = 0;
    virtual ~VehiclePricingStrategy() {}
};

class StandardVehiclePricingStrategy : public VehiclePricingStrategy {
    double dailyRate(VehicleCategory category) {
        if (category == VehicleCategory::ECONOMY) return 40.0;
        if (category == VehicleCategory::SUV) return 70.0;
        return 120.0;
    }

public:
    double calculateCost(const Vehicle& vehicle, int days,
                          const string& pickupBranchId, const string& dropoffBranchId) override {
        double rate = dailyRate(vehicle.category);
        double base = rate * days;
        if (days >= 7) {
            base = base * 0.9;
        }
        return base;
    }
};

class Reservation {
public:
    string reservationId;
    string customerId;
    string vehicleId;
    string pickupBranchId;
    string dropoffBranchId;
    int plannedDays;
    string status;

    Reservation(string resId, string custId, string vehId,
                string pickup, string dropoff, int days)
        : reservationId(resId), customerId(custId), vehicleId(vehId),
          pickupBranchId(pickup), dropoffBranchId(dropoff), plannedDays(days), status("CONFIRMED") {}
};

class Bill {
public:
    double baseCost;
    double oneWayFee;
    double lateFee;

    Bill(double base, double oneWay, double late) : baseCost(base), oneWayFee(oneWay), lateFee(late) {}

    double getTotal() const { return baseCost + oneWayFee + lateFee; }
};

// Observer interface: reacts to rental lifecycle events.
class RentalObserver {
public:
    virtual void onReservationConfirmed(const Reservation& reservation) = 0;
    virtual void onReservationRejected(const string& customerId, const string& reason) = 0;
    virtual void onVehiclePickedUp(const Reservation& reservation) = 0;
    virtual void onVehicleReturned(const Reservation& reservation, const Bill& bill) = 0;
    virtual ~RentalObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleRentalObserver : public RentalObserver {
public:
    void onReservationConfirmed(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " confirmed for customer " << reservation.customerId << endl;
    }
    void onReservationRejected(const string& customerId, const string& reason) override {
        cout << "Reservation rejected for customer " << customerId << ": " << reason << endl;
    }
    void onVehiclePickedUp(const Reservation& reservation) override {
        cout << "Vehicle " << reservation.vehicleId << " picked up by " << reservation.customerId << endl;
    }
    void onVehicleReturned(const Reservation& reservation, const Bill& bill) override {
        cout << "Vehicle " << reservation.vehicleId << " returned by " << reservation.customerId << ", total: " << formatAmount(bill.getTotal()) << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class VehicleNotAvailableException : public runtime_error {
public: VehicleNotAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidReservationException : public runtime_error {
public: InvalidReservationException(const string& msg) : runtime_error(msg) {}
};
class VehicleNotRentedException : public runtime_error {
public: VehicleNotRentedException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class CarRentalService {
    map<string, Vehicle> vehicles;             // vehicleId -> Vehicle
    map<string, Reservation> reservations;     // reservationId -> Reservation
    shared_ptr<VehiclePricingStrategy> pricingStrategy; // pluggable pricing
    vector<shared_ptr<RentalObserver>> observers;        // listeners
    int reservationCounter = 0;                 // simple id generator
    mutex reserveMutex;

public:
    CarRentalService(shared_ptr<VehiclePricingStrategy> strategy) : pricingStrategy(strategy) {}
    // constructor stores the chosen pricing strategy

    void addVehicle(Vehicle vehicle) { vehicles.insert({vehicle.vehicleId, vehicle}); } // register a vehicle
    void addObserver(shared_ptr<RentalObserver> observer) { observers.push_back(observer); } // register a listener

    Reservation reserveVehicle(string customerId, VehicleCategory category,
                                string pickupBranchId, string dropoffBranchId, int plannedDays) {
        lock_guard<mutex> guard(reserveMutex);
        if (plannedDays <= 0) {                        // guard against bad input
            throw InvalidReservationException("plannedDays must be positive");
        }
        Vehicle* found = nullptr;                       // will point at the matching vehicle
        for (auto& entry : vehicles) {                   // scan all vehicles
            Vehicle& v = entry.second;
            if (v.category == category && v.currentBranchId == pickupBranchId && v.isAvailable()) {
                found = &v;                                // remember it
                break;                                       // stop at first match
            }
        }
        if (found == nullptr) {                          // nothing matched
            for (auto& obs : observers) obs->onReservationRejected(customerId, "Vehicle not available"); // notify
            throw VehicleNotAvailableException("No " + categoryName(category) + " vehicle available at " + pickupBranchId);
        }
        found->status = VehicleStatus::RESERVED;          // claim the vehicle
        reservationCounter++;                              // bump id counter
        string reservationId = "RES-" + to_string(reservationCounter); // build id
        Reservation reservation(reservationId, customerId, found->vehicleId,
                                 pickupBranchId, dropoffBranchId, plannedDays); // build reservation
        reservations.insert({reservationId, reservation}); // store it
        for (auto& obs : observers) obs->onReservationConfirmed(reservation); // notify
        return reservation; // hand back to caller
    }

    void pickUp(string reservationId) {
        auto it = reservations.find(reservationId);        // look up reservation
        if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle& vehicle = vehicles.at(it->second.vehicleId); // look up vehicle
        vehicle.status = VehicleStatus::RENTED;              // mark rented
        for (auto& obs : observers) obs->onVehiclePickedUp(it->second); // notify
    }

    Bill returnVehicle(string reservationId, int actualDays) {
        auto it = reservations.find(reservationId);         // look up reservation
        if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
        Reservation& reservation = it->second;
        Vehicle& vehicle = vehicles.at(reservation.vehicleId); // look up vehicle
        if (vehicle.status != VehicleStatus::RENTED) {          // must currently be rented
            throw VehicleNotRentedException("Vehicle " + vehicle.vehicleId + " is not currently rented");
        }
        double base = pricingStrategy->calculateCost(vehicle, reservation.plannedDays,
                reservation.pickupBranchId, reservation.dropoffBranchId); // base cost
        double oneWayFee = (reservation.pickupBranchId == reservation.dropoffBranchId) ? 0.0 : 25.0; // flat fee if branches differ
        int lateDays = max(0, actualDays-reservation.plannedDays);          // days beyond plan
        double dailyRate = base / max(1, reservation.plannedDays);           // approximate per-day rate for late fee
        double lateFee = lateDays * dailyRate * 1.5;                         // 1.5x rate per late day
        Bill bill(base, oneWayFee, lateFee);                                  // build bill
        vehicle.status = VehicleStatus::AVAILABLE;                            // free the vehicle
        vehicle.currentBranchId = reservation.dropoffBranchId;                // it now lives at the dropoff branch
        reservation.status = "RETURNED";                                      // mark reservation done
        for (auto& obs : observers) obs->onVehicleReturned(reservation, bill); // notify
        return bill; // hand back to caller
    }
};

void printBill(const Reservation& reservation, const Bill& bill) {
    cout << "Bill " << reservation.reservationId << ": base " << formatAmount(bill.baseCost)
         << ", one way " << formatAmount(bill.oneWayFee) << ", late " << formatAmount(bill.lateFee) << endl;
}

int main() {
    CarRentalService service(make_shared<StandardVehiclePricingStrategy>());
    service.addObserver(make_shared<ConsoleRentalObserver>());
    service.addVehicle(Vehicle("ECO1", VehicleCategory::ECONOMY, "BR1"));
    service.addVehicle(Vehicle("SUV1", VehicleCategory::SUV, "BR1"));

    Reservation r1 = service.reserveVehicle("Alice", VehicleCategory::ECONOMY, "BR1", "BR2", 3);
    service.pickUp(r1.reservationId);
    Bill bill1 = service.returnVehicle(r1.reservationId, 3);
    printBill(r1, bill1);

    try {
        service.reserveVehicle("Bob", VehicleCategory::ECONOMY, "BR1", "BR1", 2);
    } catch (VehicleNotAvailableException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    Reservation r2 = service.reserveVehicle("Carol", VehicleCategory::SUV, "BR1", "BR1", 2);
    service.pickUp(r2.reservationId);
    Bill bill2 = service.returnVehicle(r2.reservationId, 3);
    printBill(r2, bill2);

    try {
        service.returnVehicle(r2.reservationId, 3);
    } catch (VehicleNotRentedException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    try {
        service.reserveVehicle("Dave", VehicleCategory::SUV, "BR1", "BR1", 0);
    } catch (InvalidReservationException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    try {
        service.pickUp("RES-99");
    } catch (InvalidReservationException& e) {
        cout << "Caught: " << e.what() << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void PrintBill(Reservation reservation, Bill bill)
    {
        Console.WriteLine("Bill " + reservation.ReservationId + ": base " + Amount.Format(bill.BaseCost)
                + ", one way " + Amount.Format(bill.OneWayFee) + ", late " + Amount.Format(bill.LateFee));
    }

    static void Main(string[] args)
    {
        CarRentalService service = new CarRentalService(new StandardVehiclePricingStrategy());
        service.AddObserver(new ConsoleRentalObserver());
        service.AddVehicle(new Vehicle("ECO1", VehicleCategory.ECONOMY, "BR1"));
        service.AddVehicle(new Vehicle("SUV1", VehicleCategory.SUV, "BR1"));

        Reservation r1 = service.ReserveVehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3);
        service.PickUp(r1.ReservationId);
        Bill bill1 = service.ReturnVehicle(r1.ReservationId, 3);
        PrintBill(r1, bill1);

        try
        {
            service.ReserveVehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2);
        }
        catch (VehicleNotAvailableException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        Reservation r2 = service.ReserveVehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2);
        service.PickUp(r2.ReservationId);
        Bill bill2 = service.ReturnVehicle(r2.ReservationId, 3);
        PrintBill(r2, bill2);

        try
        {
            service.ReturnVehicle(r2.ReservationId, 3);
        }
        catch (VehicleNotRentedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        try
        {
            service.ReserveVehicle("Dave", VehicleCategory.SUV, "BR1", "BR1", 0);
        }
        catch (InvalidReservationException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        try
        {
            service.PickUp("RES-99");
        }
        catch (InvalidReservationException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}

enum VehicleCategory { ECONOMY, SUV, LUXURY }

enum VehicleStatus { AVAILABLE, RESERVED, RENTED }

class Vehicle
{
    public string VehicleId { get; private set; }
    public VehicleCategory Category { get; private set; }
    public string CurrentBranchId { get; set; }
    public VehicleStatus Status { get; set; }

    public Vehicle(string vehicleId, VehicleCategory category, string branchId)
    {
        VehicleId = vehicleId;
        Category = category;
        CurrentBranchId = branchId;
        Status = VehicleStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == VehicleStatus.AVAILABLE;
    }
}

interface VehiclePricingStrategy
{
    double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId);
}

class StandardVehiclePricingStrategy : VehiclePricingStrategy
{
    private double DailyRate(VehicleCategory category)
    {
        switch (category)
        {
            case VehicleCategory.ECONOMY:
                return 40.0;
            case VehicleCategory.SUV:
                return 70.0;
            default:
                return 120.0;
        }
    }

    public double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId)
    {
        double rate = DailyRate(vehicle.Category);
        double baseCost = rate * days;
        if (days >= 7)
        {
            baseCost = baseCost * 0.9;
        }
        return baseCost;
    }
}

class Reservation
{
    public string ReservationId { get; private set; }
    public string CustomerId { get; private set; }
    public string VehicleId { get; private set; }
    public string PickupBranchId { get; private set; }
    public string DropoffBranchId { get; private set; }
    public int PlannedDays { get; private set; }
    public string Status { get; set; }

    public Reservation(string reservationId, string customerId, string vehicleId,
                       string pickupBranchId, string dropoffBranchId, int plannedDays)
    {
        ReservationId = reservationId;
        CustomerId = customerId;
        VehicleId = vehicleId;
        PickupBranchId = pickupBranchId;
        DropoffBranchId = dropoffBranchId;
        PlannedDays = plannedDays;
        Status = "CONFIRMED";
    }
}

class Bill
{
    public double BaseCost { get; private set; }
    public double OneWayFee { get; private set; }
    public double LateFee { get; private set; }

    public Bill(double baseCost, double oneWayFee, double lateFee)
    {
        BaseCost = baseCost;
        OneWayFee = oneWayFee;
        LateFee = lateFee;
    }

    public double GetTotal()
    {
        return BaseCost + OneWayFee + LateFee;
    }
}

static class Amount
{
    public static string Format(double value)
    {
        string s = value.ToString(CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }
}

interface RentalObserver
{
    void OnReservationConfirmed(Reservation reservation);
    void OnReservationRejected(string customerId, string reason);
    void OnVehiclePickedUp(Reservation reservation);
    void OnVehicleReturned(Reservation reservation, Bill bill);
}

class ConsoleRentalObserver : RentalObserver
{
    public void OnReservationConfirmed(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " confirmed for customer " + reservation.CustomerId);
    }

    public void OnReservationRejected(string customerId, string reason)
    {
        Console.WriteLine("Reservation rejected for customer " + customerId + ": " + reason);
    }

    public void OnVehiclePickedUp(Reservation reservation)
    {
        Console.WriteLine("Vehicle " + reservation.VehicleId + " picked up by " + reservation.CustomerId);
    }

    public void OnVehicleReturned(Reservation reservation, Bill bill)
    {
        Console.WriteLine("Vehicle " + reservation.VehicleId + " returned by " + reservation.CustomerId + ", total: " + Amount.Format(bill.GetTotal()));
    }
}

class VehicleNotAvailableException : Exception
{
    public VehicleNotAvailableException(string msg) : base(msg) { }
}

class InvalidReservationException : Exception
{
    public InvalidReservationException(string msg) : base(msg) { }
}

class VehicleNotRentedException : Exception
{
    public VehicleNotRentedException(string msg) : base(msg) { }
}

class CarRentalService
{
    private readonly Dictionary<string, Vehicle> vehicles = new Dictionary<string, Vehicle>();
    private readonly Dictionary<string, Reservation> reservations = new Dictionary<string, Reservation>();
    private readonly VehiclePricingStrategy pricingStrategy;
    private readonly List<RentalObserver> observers = new List<RentalObserver>();
    private readonly object reserveLock = new object();
    private int reservationCounter = 0;

    public CarRentalService(VehiclePricingStrategy pricingStrategy)
    {
        this.pricingStrategy = pricingStrategy;
    }

    public void AddVehicle(Vehicle vehicle)
    {
        vehicles[vehicle.VehicleId] = vehicle;
    }

    public void AddObserver(RentalObserver observer)
    {
        observers.Add(observer);
    }

    public Reservation ReserveVehicle(string customerId, VehicleCategory category,
                                      string pickupBranchId, string dropoffBranchId, int plannedDays)
    {
        lock (reserveLock)
        {
            if (plannedDays <= 0)
            {
                throw new InvalidReservationException("plannedDays must be positive");
            }
            Vehicle found = null;
            foreach (Vehicle v in vehicles.Values)
            {
                if (v.Category == category && v.CurrentBranchId == pickupBranchId && v.IsAvailable())
                {
                    found = v;
                    break;
                }
            }
            if (found == null)
            {
                foreach (RentalObserver obs in observers)
                {
                    obs.OnReservationRejected(customerId, "Vehicle not available");
                }
                throw new VehicleNotAvailableException("No " + category + " vehicle available at " + pickupBranchId);
            }
            found.Status = VehicleStatus.RESERVED;
            reservationCounter++;
            string reservationId = "RES-" + reservationCounter;
            Reservation reservation = new Reservation(reservationId, customerId, found.VehicleId,
                    pickupBranchId, dropoffBranchId, plannedDays);
            reservations[reservationId] = reservation;
            foreach (RentalObserver obs in observers)
            {
                obs.OnReservationConfirmed(reservation);
            }
            return reservation;
        }
    }

    public void PickUp(string reservationId)
    {
        Reservation reservation;
        if (!reservations.TryGetValue(reservationId, out reservation))
        {
            throw new InvalidReservationException("Unknown reservation: " + reservationId);
        }
        Vehicle vehicle = vehicles[reservation.VehicleId];
        vehicle.Status = VehicleStatus.RENTED;
        foreach (RentalObserver obs in observers)
        {
            obs.OnVehiclePickedUp(reservation);
        }
    }

    public Bill ReturnVehicle(string reservationId, int actualDays)
    {
        Reservation reservation;
        if (!reservations.TryGetValue(reservationId, out reservation))
        {
            throw new InvalidReservationException("Unknown reservation: " + reservationId);
        }
        Vehicle vehicle = vehicles[reservation.VehicleId];
        if (vehicle.Status != VehicleStatus.RENTED)
        {
            throw new VehicleNotRentedException("Vehicle " + vehicle.VehicleId + " is " + "not currently rented");
        }
        double baseCost = pricingStrategy.CalculateCost(vehicle, reservation.PlannedDays,
                reservation.PickupBranchId, reservation.DropoffBranchId);
        double oneWayFee = reservation.PickupBranchId == reservation.DropoffBranchId ? 0.0 : 25.0;
        int lateDays = Math.Max(0, actualDays - reservation.PlannedDays);
        double dailyRate = baseCost / Math.Max(1, reservation.PlannedDays);
        double lateFee = lateDays * dailyRate * 1.5;
        Bill bill = new Bill(baseCost, oneWayFee, lateFee);
        vehicle.Status = VehicleStatus.AVAILABLE;
        vehicle.CurrentBranchId = reservation.DropoffBranchId;
        reservation.Status = "RETURNED";
        foreach (RentalObserver obs in observers)
        {
            obs.OnVehicleReturned(reservation, bill);
        }
        return bill;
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
	"sync"
)

type VehicleCategory int

const (
	ECONOMY VehicleCategory = iota
	SUV
	LUXURY
)

func (c VehicleCategory) String() string {
	switch c {
	case ECONOMY:
		return "ECONOMY"
	case SUV:
		return "SUV"
	}
	return "LUXURY"
}

type VehicleStatus int

const (
	AVAILABLE VehicleStatus = iota
	RESERVED
	RENTED
)

func (s VehicleStatus) String() string {
	switch s {
	case AVAILABLE:
		return "AVAILABLE"
	case RESERVED:
		return "RESERVED"
	}
	return "RENTED"
}

type Vehicle struct {
	vehicleId       string
	category        VehicleCategory
	currentBranchId string
	status          VehicleStatus
}

func NewVehicle(vehicleId string, category VehicleCategory, branchId string) *Vehicle {
	return &Vehicle{
		vehicleId:       vehicleId,
		category:        category,
		currentBranchId: branchId,
		status:          AVAILABLE,
	}
}

func (v *Vehicle) GetVehicleId() string { return v.vehicleId }

func (v *Vehicle) GetCategory() VehicleCategory { return v.category }

func (v *Vehicle) GetCurrentBranchId() string { return v.currentBranchId }

func (v *Vehicle) GetStatus() VehicleStatus { return v.status }

func (v *Vehicle) SetStatus(status VehicleStatus) { v.status = status }

func (v *Vehicle) SetCurrentBranchId(branchId string) { v.currentBranchId = branchId }

func (v *Vehicle) IsAvailable() bool { return v.status == AVAILABLE }

type VehiclePricingStrategy interface {
	CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64
}

type StandardVehiclePricingStrategy struct{}

func (s *StandardVehiclePricingStrategy) dailyRate(category VehicleCategory) float64 {
	switch category {
	case ECONOMY:
		return 40.0
	case SUV:
		return 70.0
	}
	return 120.0
}

func (s *StandardVehiclePricingStrategy) CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64 {
	rate := s.dailyRate(vehicle.GetCategory())
	base := rate * float64(days)
	if days >= 7 {
		base = base * 0.9
	}
	return base
}

type Reservation struct {
	reservationId   string
	customerId      string
	vehicleId       string
	pickupBranchId  string
	dropoffBranchId string
	plannedDays     int
	status          string
}

func NewReservation(reservationId, customerId, vehicleId, pickupBranchId, dropoffBranchId string, plannedDays int) *Reservation {
	return &Reservation{
		reservationId:   reservationId,
		customerId:      customerId,
		vehicleId:       vehicleId,
		pickupBranchId:  pickupBranchId,
		dropoffBranchId: dropoffBranchId,
		plannedDays:     plannedDays,
		status:          "CONFIRMED",
	}
}

func (r *Reservation) GetReservationId() string { return r.reservationId }

func (r *Reservation) GetCustomerId() string { return r.customerId }

func (r *Reservation) GetVehicleId() string { return r.vehicleId }

func (r *Reservation) GetPickupBranchId() string { return r.pickupBranchId }

func (r *Reservation) GetDropoffBranchId() string { return r.dropoffBranchId }

func (r *Reservation) GetPlannedDays() int { return r.plannedDays }

func (r *Reservation) GetStatus() string { return r.status }

func (r *Reservation) SetStatus(status string) { r.status = status }

type Bill struct {
	baseCost  float64
	oneWayFee float64
	lateFee   float64
}

func NewBill(baseCost, oneWayFee, lateFee float64) *Bill {
	return &Bill{baseCost: baseCost, oneWayFee: oneWayFee, lateFee: lateFee}
}

func (b *Bill) GetTotal() float64 { return b.baseCost + b.oneWayFee + b.lateFee }

func (b *Bill) GetBaseCost() float64 { return b.baseCost }

func (b *Bill) GetOneWayFee() float64 { return b.oneWayFee }

func (b *Bill) GetLateFee() float64 { return b.lateFee }

func formatAmount(value float64) string {
	s := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type RentalObserver interface {
	OnReservationConfirmed(reservation *Reservation)
	OnReservationRejected(customerId string, reason string)
	OnVehiclePickedUp(reservation *Reservation)
	OnVehicleReturned(reservation *Reservation, bill *Bill)
}

type ConsoleRentalObserver struct{}

func (c *ConsoleRentalObserver) OnReservationConfirmed(reservation *Reservation) {
	fmt.Println("Reservation " + reservation.GetReservationId() + " confirmed for customer " + reservation.GetCustomerId())
}

func (c *ConsoleRentalObserver) OnReservationRejected(customerId string, reason string) {
	fmt.Println("Reservation rejected for customer " + customerId + ": " + reason)
}

func (c *ConsoleRentalObserver) OnVehiclePickedUp(reservation *Reservation) {
	fmt.Println("Vehicle " + reservation.GetVehicleId() + " picked up by " + reservation.GetCustomerId())
}

func (c *ConsoleRentalObserver) OnVehicleReturned(reservation *Reservation, bill *Bill) {
	fmt.Println("Vehicle " + reservation.GetVehicleId() + " returned by " + reservation.GetCustomerId() + ", total: " + formatAmount(bill.GetTotal()))
}

type VehicleNotAvailableException struct {
	message string
}

func (e *VehicleNotAvailableException) Error() string { return e.message }

type InvalidReservationException struct {
	message string
}

func (e *InvalidReservationException) Error() string { return e.message }

type VehicleNotRentedException struct {
	message string
}

func (e *VehicleNotRentedException) Error() string { return e.message }

type CarRentalService struct {
	mu                 sync.Mutex
	vehicles           map[string]*Vehicle
	reservations       map[string]*Reservation
	pricingStrategy    VehiclePricingStrategy
	observers          []RentalObserver
	reservationCounter int
}

func NewCarRentalService(pricingStrategy VehiclePricingStrategy) *CarRentalService {
	return &CarRentalService{
		vehicles:        make(map[string]*Vehicle),
		reservations:    make(map[string]*Reservation),
		pricingStrategy: pricingStrategy,
		observers:       []RentalObserver{},
	}
}

func (s *CarRentalService) AddVehicle(vehicle *Vehicle) { s.vehicles[vehicle.GetVehicleId()] = vehicle }

func (s *CarRentalService) AddObserver(observer RentalObserver) {
	s.observers = append(s.observers, observer)
}

func (s *CarRentalService) ReserveVehicle(customerId string, category VehicleCategory, pickupBranchId string, dropoffBranchId string, plannedDays int) (*Reservation, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if plannedDays <= 0 {
		return nil, &InvalidReservationException{"plannedDays must be positive"}
	}
	var found *Vehicle
	for _, v := range s.vehicles {
		if v.GetCategory() == category && v.GetCurrentBranchId() == pickupBranchId && v.IsAvailable() {
			found = v
			break
		}
	}
	if found == nil {
		for _, obs := range s.observers {
			obs.OnReservationRejected(customerId, "Vehicle not available")
		}
		return nil, &VehicleNotAvailableException{"No " + category.String() + " vehicle available at " + pickupBranchId}
	}
	found.SetStatus(RESERVED)
	s.reservationCounter++
	reservationId := "RES-" + strconv.Itoa(s.reservationCounter)
	reservation := NewReservation(reservationId, customerId, found.GetVehicleId(), pickupBranchId, dropoffBranchId, plannedDays)
	s.reservations[reservationId] = reservation
	for _, obs := range s.observers {
		obs.OnReservationConfirmed(reservation)
	}
	return reservation, nil
}

func (s *CarRentalService) PickUp(reservationId string) error {
	reservation, ok := s.reservations[reservationId]
	if !ok {
		return &InvalidReservationException{"Unknown reservation: " + reservationId}
	}
	vehicle := s.vehicles[reservation.GetVehicleId()]
	vehicle.SetStatus(RENTED)
	for _, obs := range s.observers {
		obs.OnVehiclePickedUp(reservation)
	}
	return nil
}

func (s *CarRentalService) ReturnVehicle(reservationId string, actualDays int) (*Bill, error) {
	reservation, ok := s.reservations[reservationId]
	if !ok {
		return nil, &InvalidReservationException{"Unknown reservation: " + reservationId}
	}
	vehicle := s.vehicles[reservation.GetVehicleId()]
	if vehicle.GetStatus() != RENTED {
		return nil, &VehicleNotRentedException{"Vehicle " + vehicle.GetVehicleId() + " is not currently rented"}
	}
	base := s.pricingStrategy.CalculateCost(vehicle, reservation.GetPlannedDays(), reservation.GetPickupBranchId(), reservation.GetDropoffBranchId())
	oneWayFee := 25.0
	if reservation.GetPickupBranchId() == reservation.GetDropoffBranchId() {
		oneWayFee = 0.0
	}
	lateDays := maxInt(0, actualDays-reservation.GetPlannedDays())
	dailyRate := base / float64(maxInt(1, reservation.GetPlannedDays()))
	lateFee := float64(lateDays) * dailyRate * 1.5
	bill := NewBill(base, oneWayFee, lateFee)
	vehicle.SetStatus(AVAILABLE)
	vehicle.SetCurrentBranchId(reservation.GetDropoffBranchId())
	reservation.SetStatus("RETURNED")
	for _, obs := range s.observers {
		obs.OnVehicleReturned(reservation, bill)
	}
	return bill, nil
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func printBill(reservation *Reservation, bill *Bill) {
	fmt.Println("Bill " + reservation.GetReservationId() + ": base " + formatAmount(bill.GetBaseCost()) +
		", one way " + formatAmount(bill.GetOneWayFee()) + ", late " + formatAmount(bill.GetLateFee()))
}

func main() {
	service := NewCarRentalService(&StandardVehiclePricingStrategy{})
	service.AddObserver(&ConsoleRentalObserver{})
	service.AddVehicle(NewVehicle("ECO1", ECONOMY, "BR1"))
	service.AddVehicle(NewVehicle("SUV1", SUV, "BR1"))

	r1, _ := service.ReserveVehicle("Alice", ECONOMY, "BR1", "BR2", 3)
	service.PickUp(r1.GetReservationId())
	bill1, _ := service.ReturnVehicle(r1.GetReservationId(), 3)
	printBill(r1, bill1)

	if _, err := service.ReserveVehicle("Bob", ECONOMY, "BR1", "BR1", 2); err != nil {
		if _, ok := err.(*VehicleNotAvailableException); ok {
			fmt.Println("Caught: " + err.Error())
		}
	}

	r2, _ := service.ReserveVehicle("Carol", SUV, "BR1", "BR1", 2)
	service.PickUp(r2.GetReservationId())
	bill2, _ := service.ReturnVehicle(r2.GetReservationId(), 3)
	printBill(r2, bill2)

	if _, err := service.ReturnVehicle(r2.GetReservationId(), 3); err != nil {
		if _, ok := err.(*VehicleNotRentedException); ok {
			fmt.Println("Caught: " + err.Error())
		}
	}

	if _, err := service.ReserveVehicle("Dave", SUV, "BR1", "BR1", 0); err != nil {
		if _, ok := err.(*InvalidReservationException); ok {
			fmt.Println("Caught: " + err.Error())
		}
	}

	if err := service.PickUp("RES-99"); err != nil {
		if _, ok := err.(*InvalidReservationException); ok {
			fmt.Println("Caught: " + err.Error())
		}
	}
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful one-way rental, a rejection due to unavailability, and a late-return fee:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        CarRentalService service = new CarRentalService(new StandardVehiclePricingStrategy());
        service.addObserver(new ConsoleRentalObserver());

        VehicleFactory factory = new VehicleFactory();
        for (Vehicle v : factory.createVehicles("BR1", VehicleCategory.ECONOMY, 1)) service.addVehicle(v);
        for (Vehicle v : factory.createVehicles("BR1", VehicleCategory.SUV, 1)) service.addVehicle(v);
        for (Vehicle v : factory.createVehicles("BR2", VehicleCategory.LUXURY, 1)) service.addVehicle(v);

        Reservation r1 = service.reserveVehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3);
        service.pickUp(r1.getReservationId());
        service.returnVehicle(r1.getReservationId(), 3);

        try {
            service.reserveVehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2);
        } catch (VehicleNotAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        Reservation r3 = service.reserveVehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2);
        service.pickUp(r3.getReservationId());
        service.returnVehicle(r3.getReservationId(), 3);
    }
}

enum VehicleCategory { ECONOMY, SUV, LUXURY }
enum VehicleStatus { AVAILABLE, RESERVED, RENTED }

class Vehicle {
    private final String vehicleId;
    private final VehicleCategory category;
    private String currentBranchId;
    private VehicleStatus status;

    public Vehicle(String vehicleId, VehicleCategory category, String branchId) {
        this.vehicleId = vehicleId;
        this.category = category;
        this.currentBranchId = branchId;
        this.status = VehicleStatus.AVAILABLE;
    }

    public String getVehicleId() { return vehicleId; }
    public VehicleCategory getCategory() { return category; }
    public String getCurrentBranchId() { return currentBranchId; }
    public VehicleStatus getStatus() { return status; }
    public void setStatus(VehicleStatus status) { this.status = status; }
    public void setCurrentBranchId(String branchId) { this.currentBranchId = branchId; }
    public boolean isAvailable() { return status == VehicleStatus.AVAILABLE; }
}

class VehicleFactory {
    private final Map<String, Integer> counters = new HashMap<>();

    public List<Vehicle> createVehicles(String branchId, VehicleCategory category, int count) {
        String prefix = prefixFor(category);
        List<Vehicle> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int n = counters.getOrDefault(prefix, 0) + 1;
            counters.put(prefix, n);
            created.add(new Vehicle(prefix + n, category, branchId));
        }
        return created;
    }

    private String prefixFor(VehicleCategory category) {
        switch (category) {
            case ECONOMY: return "ECO";
            case SUV: return "SUV";
            default: return "LUX";
        }
    }
}

interface VehiclePricingStrategy {
    double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId);
}

class StandardVehiclePricingStrategy implements VehiclePricingStrategy {
    private double dailyRate(VehicleCategory category) {
        switch (category) {
            case ECONOMY: return 40.0;
            case SUV: return 70.0;
            default: return 120.0;
        }
    }

    @Override
    public double calculateCost(Vehicle vehicle, int days, String pickupBranchId, String dropoffBranchId) {
        double rate = dailyRate(vehicle.getCategory());
        double base = rate * days;
        if (days >= 7) { base = base * 0.9; }
        return base;
    }
}

class Reservation {
    private final String reservationId;
    private final String customerId;
    private final String vehicleId;
    private final String pickupBranchId;
    private final String dropoffBranchId;
    private final int plannedDays;
    private String status;

    public Reservation(String reservationId, String customerId, String vehicleId,
                        String pickupBranchId, String dropoffBranchId, int plannedDays) {
        this.reservationId = reservationId;
        this.customerId = customerId;
        this.vehicleId = vehicleId;
        this.pickupBranchId = pickupBranchId;
        this.dropoffBranchId = dropoffBranchId;
        this.plannedDays = plannedDays;
        this.status = "CONFIRMED";
    }

    public String getReservationId() { return reservationId; }
    public String getCustomerId() { return customerId; }
    public String getVehicleId() { return vehicleId; }
    public String getPickupBranchId() { return pickupBranchId; }
    public String getDropoffBranchId() { return dropoffBranchId; }
    public int getPlannedDays() { return plannedDays; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

class Bill {
    private final double baseCost;
    private final double oneWayFee;
    private final double lateFee;

    public Bill(double baseCost, double oneWayFee, double lateFee) {
        this.baseCost = baseCost;
        this.oneWayFee = oneWayFee;
        this.lateFee = lateFee;
    }

    public double getTotal() { return baseCost + oneWayFee + lateFee; }
}

interface RentalObserver {
    void onReservationConfirmed(Reservation reservation);
    void onReservationRejected(String customerId, String reason);
    void onVehiclePickedUp(Reservation reservation);
    void onVehicleReturned(Reservation reservation, Bill bill);
}

class ConsoleRentalObserver implements RentalObserver {
    @Override
    public void onReservationConfirmed(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " confirmed for customer " + reservation.getCustomerId());
    }

    @Override
    public void onReservationRejected(String customerId, String reason) {
        System.out.println("Reservation rejected for customer " + customerId + ": " + reason);
    }

    @Override
    public void onVehiclePickedUp(Reservation reservation) {
        System.out.println("Vehicle " + reservation.getVehicleId() + " picked up by " + reservation.getCustomerId());
    }

    @Override
    public void onVehicleReturned(Reservation reservation, Bill bill) {
        System.out.println("Vehicle " + reservation.getVehicleId() + " returned by " + reservation.getCustomerId() + ", total: " + bill.getTotal());
    }
}

class VehicleNotAvailableException extends RuntimeException {
    public VehicleNotAvailableException(String msg) { super(msg); }
}
class InvalidReservationException extends RuntimeException {
    public InvalidReservationException(String msg) { super(msg); }
}
class VehicleNotRentedException extends RuntimeException {
    public VehicleNotRentedException(String msg) { super(msg); }
}

class CarRentalService {
    private final Map<String, Vehicle> vehicles = new HashMap<>();
    private final Map<String, Reservation> reservations = new HashMap<>();
    private final VehiclePricingStrategy pricingStrategy;
    private final List<RentalObserver> observers = new ArrayList<>();
    private int reservationCounter = 0;

    public CarRentalService(VehiclePricingStrategy pricingStrategy) {
        this.pricingStrategy = pricingStrategy;
    }

    public void addVehicle(Vehicle vehicle) { vehicles.put(vehicle.getVehicleId(), vehicle); }
    public void addObserver(RentalObserver observer) { observers.add(observer); }

    public synchronized Reservation reserveVehicle(String customerId, VehicleCategory category,
                                                     String pickupBranchId, String dropoffBranchId, int plannedDays) {
        if (plannedDays <= 0) {
            throw new InvalidReservationException("plannedDays must be positive");
        }
        Vehicle found = null;
        for (Vehicle v : vehicles.values()) {
            if (v.getCategory() == category && v.getCurrentBranchId().equals(pickupBranchId) && v.isAvailable()) {
                found = v;
                break;
            }
        }
        if (found == null) {
            for (RentalObserver obs : observers) obs.onReservationRejected(customerId, "Vehicle not available");
            throw new VehicleNotAvailableException("No " + category + " vehicle available at " + pickupBranchId);
        }
        found.setStatus(VehicleStatus.RESERVED);
        reservationCounter++;
        String reservationId = "RES-" + reservationCounter;
        Reservation reservation = new Reservation(reservationId, customerId, found.getVehicleId(),
                pickupBranchId, dropoffBranchId, plannedDays);
        reservations.put(reservationId, reservation);
        for (RentalObserver obs : observers) obs.onReservationConfirmed(reservation);
        return reservation;
    }

    public void pickUp(String reservationId) {
        Reservation reservation = reservations.get(reservationId);
        if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle vehicle = vehicles.get(reservation.getVehicleId());
        vehicle.setStatus(VehicleStatus.RENTED);
        for (RentalObserver obs : observers) obs.onVehiclePickedUp(reservation);
    }

    public Bill returnVehicle(String reservationId, int actualDays) {
        Reservation reservation = reservations.get(reservationId);
        if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle vehicle = vehicles.get(reservation.getVehicleId());
        if (vehicle.getStatus() != VehicleStatus.RENTED) {
            throw new VehicleNotRentedException("Vehicle " + vehicle.getVehicleId() + " is not currently rented");
        }
        double base = pricingStrategy.calculateCost(vehicle, reservation.getPlannedDays(),
                reservation.getPickupBranchId(), reservation.getDropoffBranchId());
        double oneWayFee = reservation.getPickupBranchId().equals(reservation.getDropoffBranchId()) ? 0.0 : 25.0;
        int lateDays = Math.max(0, actualDays-reservation.getPlannedDays());
        double dailyRate = base / Math.max(1, reservation.getPlannedDays());
        double lateFee = lateDays * dailyRate * 1.5;
        Bill bill = new Bill(base, oneWayFee, lateFee);
        vehicle.setStatus(VehicleStatus.AVAILABLE);
        vehicle.setCurrentBranchId(reservation.getDropoffBranchId());
        reservation.setStatus("RETURNED");
        for (RentalObserver obs : observers) obs.onVehicleReturned(reservation, bill);
        return bill;
    }
}
```

**python**

```python
import threading


class VehicleCategory:
    ECONOMY = "ECONOMY"
    SUV = "SUV"
    LUXURY = "LUXURY"

class VehicleStatus:
    AVAILABLE = "AVAILABLE"
    RESERVED = "RESERVED"
    RENTED = "RENTED"

class Vehicle:
    def __init__(self, vehicle_id, category, branch_id):
        self.vehicle_id = vehicle_id
        self.category = category
        self.current_branch_id = branch_id
        self.status = VehicleStatus.AVAILABLE

    def is_available(self):
        return self.status == VehicleStatus.AVAILABLE

class VehicleFactory:
    def __init__(self):
        self.counters = {}

    def create_vehicles(self, branch_id, category, count):
        prefix = self._prefix_for(category)
        created = []
        for _ in range(count):
            n = self.counters.get(prefix, 0) + 1
            self.counters[prefix] = n
            created.append(Vehicle(f"{prefix}{n}", category, branch_id))
        return created

    def _prefix_for(self, category):
        if category == VehicleCategory.ECONOMY:
            return "ECO"
        if category == VehicleCategory.SUV:
            return "SUV"
        return "LUX"

class VehiclePricingStrategy:
    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        raise NotImplementedError

class StandardVehiclePricingStrategy(VehiclePricingStrategy):
    def _daily_rate(self, category):
        if category == VehicleCategory.ECONOMY:
            return 40.0
        if category == VehicleCategory.SUV:
            return 70.0
        return 120.0

    def calculate_cost(self, vehicle, days, pickup_branch_id, dropoff_branch_id):
        rate = self._daily_rate(vehicle.category)
        base = rate * days
        if days >= 7:
            base = base * 0.9
        return base

class Reservation:
    def __init__(self, reservation_id, customer_id, vehicle_id,
                 pickup_branch_id, dropoff_branch_id, planned_days):
        self.reservation_id = reservation_id
        self.customer_id = customer_id
        self.vehicle_id = vehicle_id
        self.pickup_branch_id = pickup_branch_id
        self.dropoff_branch_id = dropoff_branch_id
        self.planned_days = planned_days
        self.status = "CONFIRMED"

class Bill:
    def __init__(self, base_cost, one_way_fee, late_fee):
        self.base_cost = base_cost
        self.one_way_fee = one_way_fee
        self.late_fee = late_fee

    def get_total(self):
        return self.base_cost + self.one_way_fee + self.late_fee

class RentalObserver:
    def on_reservation_confirmed(self, reservation): raise NotImplementedError
    def on_reservation_rejected(self, customer_id, reason): raise NotImplementedError
    def on_vehicle_picked_up(self, reservation): raise NotImplementedError
    def on_vehicle_returned(self, reservation, bill): raise NotImplementedError

class ConsoleRentalObserver(RentalObserver):
    def on_reservation_confirmed(self, reservation):
        print(f"Reservation {reservation.reservation_id} confirmed for customer {reservation.customer_id}")

    def on_reservation_rejected(self, customer_id, reason):
        print(f"Reservation rejected for customer {customer_id}: {reason}")

    def on_vehicle_picked_up(self, reservation):
        print(f"Vehicle {reservation.vehicle_id} picked up by {reservation.customer_id}")

    def on_vehicle_returned(self, reservation, bill):
        print(f"Vehicle {reservation.vehicle_id} returned by {reservation.customer_id}, total: {bill.get_total()}")

class VehicleNotAvailableException(Exception): pass
class InvalidReservationException(Exception): pass
class VehicleNotRentedException(Exception): pass

class CarRentalService:
    def __init__(self, pricing_strategy):
        self.vehicles = {}
        self.reservations = {}
        self.pricing_strategy = pricing_strategy
        self.observers = []
        self.reservation_counter = 0
        self._lock = threading.Lock()

    def add_vehicle(self, vehicle):
        self.vehicles[vehicle.vehicle_id] = vehicle

    def add_observer(self, observer):
        self.observers.append(observer)

    def reserve_vehicle(self, customer_id, category, pickup_branch_id, dropoff_branch_id, planned_days):
        with self._lock:
            if planned_days <= 0:
                raise InvalidReservationException("plannedDays must be positive")
            found = None
            for v in self.vehicles.values():
                if v.category == category and v.current_branch_id == pickup_branch_id and v.is_available():
                    found = v
                    break
            if found is None:
                for obs in self.observers:
                    obs.on_reservation_rejected(customer_id, "Vehicle not available")
                raise VehicleNotAvailableException(f"No {category} vehicle available at {pickup_branch_id}")
            found.status = VehicleStatus.RESERVED
            self.reservation_counter += 1
            reservation_id = f"RES-{self.reservation_counter}"
            reservation = Reservation(reservation_id, customer_id, found.vehicle_id,
                                       pickup_branch_id, dropoff_branch_id, planned_days)
            self.reservations[reservation_id] = reservation
            for obs in self.observers:
                obs.on_reservation_confirmed(reservation)
            return reservation

    def pick_up(self, reservation_id):
        reservation = self.reservations.get(reservation_id)
        if reservation is None:
            raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
        vehicle = self.vehicles[reservation.vehicle_id]
        vehicle.status = VehicleStatus.RENTED
        for obs in self.observers:
            obs.on_vehicle_picked_up(reservation)

    def return_vehicle(self, reservation_id, actual_days):
        reservation = self.reservations.get(reservation_id)
        if reservation is None:
            raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
        vehicle = self.vehicles[reservation.vehicle_id]
        if vehicle.status != VehicleStatus.RENTED:
            raise VehicleNotRentedException(f"Vehicle {vehicle.vehicle_id} is not currently rented")
        base = self.pricing_strategy.calculate_cost(vehicle, reservation.planned_days,
                                                      reservation.pickup_branch_id, reservation.dropoff_branch_id)
        one_way_fee = 0.0 if reservation.pickup_branch_id == reservation.dropoff_branch_id else 25.0
        late_days = max(0, actual_days-reservation.planned_days)
        daily_rate = base / max(1, reservation.planned_days)
        late_fee = late_days * daily_rate * 1.5
        bill = Bill(base, one_way_fee, late_fee)
        vehicle.status = VehicleStatus.AVAILABLE
        vehicle.current_branch_id = reservation.dropoff_branch_id
        reservation.status = "RETURNED"
        for obs in self.observers:
            obs.on_vehicle_returned(reservation, bill)
        return bill

def main():
    service = CarRentalService(StandardVehiclePricingStrategy())
    service.add_observer(ConsoleRentalObserver())

    factory = VehicleFactory()
    for v in factory.create_vehicles("BR1", VehicleCategory.ECONOMY, 1): service.add_vehicle(v)
    for v in factory.create_vehicles("BR1", VehicleCategory.SUV, 1): service.add_vehicle(v)
    for v in factory.create_vehicles("BR2", VehicleCategory.LUXURY, 1): service.add_vehicle(v)

    r1 = service.reserve_vehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3)
    service.pick_up(r1.reservation_id)
    service.return_vehicle(r1.reservation_id, 3)

    try:
        service.reserve_vehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2)
    except VehicleNotAvailableException as e:
        print(f"Caught expected: {e}")

    r3 = service.reserve_vehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2)
    service.pick_up(r3.reservation_id)
    service.return_vehicle(r3.reservation_id, 3)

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
#include <mutex>
using namespace std;

enum class VehicleCategory { ECONOMY, SUV, LUXURY };
enum class VehicleStatus { AVAILABLE, RESERVED, RENTED };

string categoryName(VehicleCategory c) {
    if (c == VehicleCategory::ECONOMY) return "ECONOMY";
    if (c == VehicleCategory::SUV) return "SUV";
    return "LUXURY";
}

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string s = out.str();
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

class Vehicle {
public:
    string vehicleId;
    VehicleCategory category;
    string currentBranchId;
    VehicleStatus status;

    Vehicle() {}
    Vehicle(string id, VehicleCategory cat, string branchId)
        : vehicleId(id), category(cat), currentBranchId(branchId), status(VehicleStatus::AVAILABLE) {}

    bool isAvailable() const { return status == VehicleStatus::AVAILABLE; }
};

class VehicleFactory {
    map<string, int> counters;

    string prefixFor(VehicleCategory category) {
        if (category == VehicleCategory::ECONOMY) return "ECO";
        if (category == VehicleCategory::SUV) return "SUV";
        return "LUX";
    }

public:
    vector<Vehicle> createVehicles(string branchId, VehicleCategory category, int count) {
        string prefix = prefixFor(category);
        vector<Vehicle> created;
        for (int i = 0; i < count; i++) {
            int n = counters[prefix] + 1;
            counters[prefix] = n;
            created.push_back(Vehicle(prefix + to_string(n), category, branchId));
        }
        return created;
    }
};

class Reservation {
public:
    string reservationId;
    string customerId;
    string vehicleId;
    string pickupBranchId;
    string dropoffBranchId;
    int plannedDays;
    string status;

    Reservation() {}
    Reservation(string resId, string custId, string vehId,
                string pickup, string dropoff, int days)
        : reservationId(resId), customerId(custId), vehicleId(vehId),
          pickupBranchId(pickup), dropoffBranchId(dropoff), plannedDays(days), status("CONFIRMED") {}
};

class Bill {
public:
    double baseCost;
    double oneWayFee;
    double lateFee;

    Bill() : baseCost(0), oneWayFee(0), lateFee(0) {}
    Bill(double base, double oneWay, double late) : baseCost(base), oneWayFee(oneWay), lateFee(late) {}

    double getTotal() const { return baseCost + oneWayFee + lateFee; }
};

class VehiclePricingStrategy {
public:
    virtual double calculateCost(const Vehicle& vehicle, int days,
                                  const string& pickupBranchId, const string& dropoffBranchId) = 0;
    virtual ~VehiclePricingStrategy() {}
};

class StandardVehiclePricingStrategy : public VehiclePricingStrategy {
    double dailyRate(VehicleCategory category) {
        if (category == VehicleCategory::ECONOMY) return 40.0;
        if (category == VehicleCategory::SUV) return 70.0;
        return 120.0;
    }

public:
    double calculateCost(const Vehicle& vehicle, int days,
                          const string& pickupBranchId, const string& dropoffBranchId) override {
        double rate = dailyRate(vehicle.category);
        double base = rate * days;
        if (days >= 7) { base = base * 0.9; }
        return base;
    }
};

class RentalObserver {
public:
    virtual void onReservationConfirmed(const Reservation& reservation) = 0;
    virtual void onReservationRejected(const string& customerId, const string& reason) = 0;
    virtual void onVehiclePickedUp(const Reservation& reservation) = 0;
    virtual void onVehicleReturned(const Reservation& reservation, const Bill& bill) = 0;
    virtual ~RentalObserver() {}
};

class ConsoleRentalObserver : public RentalObserver {
public:
    void onReservationConfirmed(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " confirmed for customer " << reservation.customerId << endl;
    }
    void onReservationRejected(const string& customerId, const string& reason) override {
        cout << "Reservation rejected for customer " << customerId << ": " << reason << endl;
    }
    void onVehiclePickedUp(const Reservation& reservation) override {
        cout << "Vehicle " << reservation.vehicleId << " picked up by " << reservation.customerId << endl;
    }
    void onVehicleReturned(const Reservation& reservation, const Bill& bill) override {
        cout << "Vehicle " << reservation.vehicleId << " returned by " << reservation.customerId << ", total: " << formatAmount(bill.getTotal()) << endl;
    }
};

class VehicleNotAvailableException : public runtime_error {
public: VehicleNotAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidReservationException : public runtime_error {
public: InvalidReservationException(const string& msg) : runtime_error(msg) {}
};
class VehicleNotRentedException : public runtime_error {
public: VehicleNotRentedException(const string& msg) : runtime_error(msg) {}
};

class CarRentalService {
    map<string, Vehicle> vehicles;
    map<string, Reservation> reservations;
    shared_ptr<VehiclePricingStrategy> pricingStrategy;
    vector<shared_ptr<RentalObserver>> observers;
    int reservationCounter = 0;
    mutex reserveMutex;

public:
    CarRentalService(shared_ptr<VehiclePricingStrategy> strategy) : pricingStrategy(strategy) {}

    void addVehicle(Vehicle vehicle) { vehicles.insert({vehicle.vehicleId, vehicle}); }
    void addObserver(shared_ptr<RentalObserver> observer) { observers.push_back(observer); }

    Reservation reserveVehicle(string customerId, VehicleCategory category,
                                string pickupBranchId, string dropoffBranchId, int plannedDays) {
        lock_guard<mutex> guard(reserveMutex);
        if (plannedDays <= 0) {
            throw InvalidReservationException("plannedDays must be positive");
        }
        Vehicle* found = nullptr;
        for (auto& entry : vehicles) {
            Vehicle& v = entry.second;
            if (v.category == category && v.currentBranchId == pickupBranchId && v.isAvailable()) {
                found = &v;
                break;
            }
        }
        if (found == nullptr) {
            for (auto& obs : observers) obs->onReservationRejected(customerId, "Vehicle not available");
            throw VehicleNotAvailableException("No " + categoryName(category) + " vehicle available at " + pickupBranchId);
        }
        found->status = VehicleStatus::RESERVED;
        reservationCounter++;
        string reservationId = "RES-" + to_string(reservationCounter);
        Reservation reservation(reservationId, customerId, found->vehicleId,
                                 pickupBranchId, dropoffBranchId, plannedDays);
        reservations.insert({reservationId, reservation});
        for (auto& obs : observers) obs->onReservationConfirmed(reservation);
        return reservation;
    }

    void pickUp(string reservationId) {
        auto it = reservations.find(reservationId);
        if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
        Vehicle& vehicle = vehicles.at(it->second.vehicleId);
        vehicle.status = VehicleStatus::RENTED;
        for (auto& obs : observers) obs->onVehiclePickedUp(it->second);
    }

    Bill returnVehicle(string reservationId, int actualDays) {
        auto it = reservations.find(reservationId);
        if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
        Reservation& reservation = it->second;
        Vehicle& vehicle = vehicles.at(reservation.vehicleId);
        if (vehicle.status != VehicleStatus::RENTED) {
            throw VehicleNotRentedException("Vehicle " + vehicle.vehicleId + " is not currently rented");
        }
        double base = pricingStrategy->calculateCost(vehicle, reservation.plannedDays,
                reservation.pickupBranchId, reservation.dropoffBranchId);
        double oneWayFee = (reservation.pickupBranchId == reservation.dropoffBranchId) ? 0.0 : 25.0;
        int lateDays = max(0, actualDays-reservation.plannedDays);
        double dailyRate = base / max(1, reservation.plannedDays);
        double lateFee = lateDays * dailyRate * 1.5;
        Bill bill(base, oneWayFee, lateFee);
        vehicle.status = VehicleStatus::AVAILABLE;
        vehicle.currentBranchId = reservation.dropoffBranchId;
        reservation.status = "RETURNED";
        for (auto& obs : observers) obs->onVehicleReturned(reservation, bill);
        return bill;
    }
};

int main() {
    CarRentalService service(make_shared<StandardVehiclePricingStrategy>());
    service.addObserver(make_shared<ConsoleRentalObserver>());

    VehicleFactory factory;
    for (auto& v : factory.createVehicles("BR1", VehicleCategory::ECONOMY, 1)) service.addVehicle(v);
    for (auto& v : factory.createVehicles("BR1", VehicleCategory::SUV, 1)) service.addVehicle(v);
    for (auto& v : factory.createVehicles("BR2", VehicleCategory::LUXURY, 1)) service.addVehicle(v);

    Reservation r1 = service.reserveVehicle("Alice", VehicleCategory::ECONOMY, "BR1", "BR2", 3);
    service.pickUp(r1.reservationId);
    service.returnVehicle(r1.reservationId, 3);

    try {
        service.reserveVehicle("Bob", VehicleCategory::ECONOMY, "BR1", "BR1", 2);
    } catch (VehicleNotAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Reservation r3 = service.reserveVehicle("Carol", VehicleCategory::SUV, "BR1", "BR1", 2);
    service.pickUp(r3.reservationId);
    service.returnVehicle(r3.reservationId, 3);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        CarRentalService service = new CarRentalService(new StandardVehiclePricingStrategy());
        service.AddObserver(new ConsoleRentalObserver());

        VehicleFactory factory = new VehicleFactory();
        foreach (Vehicle v in factory.CreateVehicles("BR1", VehicleCategory.ECONOMY, 1)) service.AddVehicle(v);
        foreach (Vehicle v in factory.CreateVehicles("BR1", VehicleCategory.SUV, 1)) service.AddVehicle(v);
        foreach (Vehicle v in factory.CreateVehicles("BR2", VehicleCategory.LUXURY, 1)) service.AddVehicle(v);

        Reservation r1 = service.ReserveVehicle("Alice", VehicleCategory.ECONOMY, "BR1", "BR2", 3);
        service.PickUp(r1.ReservationId);
        service.ReturnVehicle(r1.ReservationId, 3);

        try
        {
            service.ReserveVehicle("Bob", VehicleCategory.ECONOMY, "BR1", "BR1", 2);
        }
        catch (VehicleNotAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Reservation r3 = service.ReserveVehicle("Carol", VehicleCategory.SUV, "BR1", "BR1", 2);
        service.PickUp(r3.ReservationId);
        service.ReturnVehicle(r3.ReservationId, 3);
    }
}

enum VehicleCategory { ECONOMY, SUV, LUXURY }

enum VehicleStatus { AVAILABLE, RESERVED, RENTED }

class Vehicle
{
    public string VehicleId { get; private set; }
    public VehicleCategory Category { get; private set; }
    public string CurrentBranchId { get; set; }
    public VehicleStatus Status { get; set; }

    public Vehicle(string vehicleId, VehicleCategory category, string branchId)
    {
        VehicleId = vehicleId;
        Category = category;
        CurrentBranchId = branchId;
        Status = VehicleStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == VehicleStatus.AVAILABLE;
    }
}

class VehicleFactory
{
    private readonly Dictionary<string, int> counters = new Dictionary<string, int>();

    public List<Vehicle> CreateVehicles(string branchId, VehicleCategory category, int count)
    {
        string prefix = PrefixFor(category);
        List<Vehicle> created = new List<Vehicle>();
        for (int i = 0; i < count; i++)
        {
            int current;
            counters.TryGetValue(prefix, out current);
            int n = current + 1;
            counters[prefix] = n;
            created.Add(new Vehicle(prefix + n, category, branchId));
        }
        return created;
    }

    private string PrefixFor(VehicleCategory category)
    {
        switch (category)
        {
            case VehicleCategory.ECONOMY:
                return "ECO";
            case VehicleCategory.SUV:
                return "SUV";
            default:
                return "LUX";
        }
    }
}

interface VehiclePricingStrategy
{
    double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId);
}

class StandardVehiclePricingStrategy : VehiclePricingStrategy
{
    private double DailyRate(VehicleCategory category)
    {
        switch (category)
        {
            case VehicleCategory.ECONOMY:
                return 40.0;
            case VehicleCategory.SUV:
                return 70.0;
            default:
                return 120.0;
        }
    }

    public double CalculateCost(Vehicle vehicle, int days, string pickupBranchId, string dropoffBranchId)
    {
        double rate = DailyRate(vehicle.Category);
        double baseCost = rate * days;
        if (days >= 7)
        {
            baseCost = baseCost * 0.9;
        }
        return baseCost;
    }
}

class Reservation
{
    public string ReservationId { get; private set; }
    public string CustomerId { get; private set; }
    public string VehicleId { get; private set; }
    public string PickupBranchId { get; private set; }
    public string DropoffBranchId { get; private set; }
    public int PlannedDays { get; private set; }
    public string Status { get; set; }

    public Reservation(string reservationId, string customerId, string vehicleId,
                       string pickupBranchId, string dropoffBranchId, int plannedDays)
    {
        ReservationId = reservationId;
        CustomerId = customerId;
        VehicleId = vehicleId;
        PickupBranchId = pickupBranchId;
        DropoffBranchId = dropoffBranchId;
        PlannedDays = plannedDays;
        Status = "CONFIRMED";
    }
}

class Bill
{
    public double BaseCost { get; private set; }
    public double OneWayFee { get; private set; }
    public double LateFee { get; private set; }

    public Bill(double baseCost, double oneWayFee, double lateFee)
    {
        BaseCost = baseCost;
        OneWayFee = oneWayFee;
        LateFee = lateFee;
    }

    public double GetTotal()
    {
        return BaseCost + OneWayFee + LateFee;
    }
}

static class Amount
{
    public static string Format(double value)
    {
        string s = value.ToString(CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }
}

interface RentalObserver
{
    void OnReservationConfirmed(Reservation reservation);
    void OnReservationRejected(string customerId, string reason);
    void OnVehiclePickedUp(Reservation reservation);
    void OnVehicleReturned(Reservation reservation, Bill bill);
}

class ConsoleRentalObserver : RentalObserver
{
    public void OnReservationConfirmed(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " confirmed for customer " + reservation.CustomerId);
    }

    public void OnReservationRejected(string customerId, string reason)
    {
        Console.WriteLine("Reservation rejected for customer " + customerId + ": " + reason);
    }

    public void OnVehiclePickedUp(Reservation reservation)
    {
        Console.WriteLine("Vehicle " + reservation.VehicleId + " picked up by " + reservation.CustomerId);
    }

    public void OnVehicleReturned(Reservation reservation, Bill bill)
    {
        Console.WriteLine("Vehicle " + reservation.VehicleId + " returned by " + reservation.CustomerId + ", total: " + Amount.Format(bill.GetTotal()));
    }
}

class VehicleNotAvailableException : Exception
{
    public VehicleNotAvailableException(string msg) : base(msg) { }
}

class InvalidReservationException : Exception
{
    public InvalidReservationException(string msg) : base(msg) { }
}

class VehicleNotRentedException : Exception
{
    public VehicleNotRentedException(string msg) : base(msg) { }
}

class CarRentalService
{
    private readonly Dictionary<string, Vehicle> vehicles = new Dictionary<string, Vehicle>();
    private readonly Dictionary<string, Reservation> reservations = new Dictionary<string, Reservation>();
    private readonly VehiclePricingStrategy pricingStrategy;
    private readonly List<RentalObserver> observers = new List<RentalObserver>();
    private readonly object reserveLock = new object();
    private int reservationCounter = 0;

    public CarRentalService(VehiclePricingStrategy pricingStrategy)
    {
        this.pricingStrategy = pricingStrategy;
    }

    public void AddVehicle(Vehicle vehicle)
    {
        vehicles[vehicle.VehicleId] = vehicle;
    }

    public void AddObserver(RentalObserver observer)
    {
        observers.Add(observer);
    }

    public Reservation ReserveVehicle(string customerId, VehicleCategory category,
                                      string pickupBranchId, string dropoffBranchId, int plannedDays)
    {
        lock (reserveLock)
        {
            if (plannedDays <= 0)
            {
                throw new InvalidReservationException("plannedDays must be positive");
            }
            Vehicle found = null;
            foreach (Vehicle v in vehicles.Values)
            {
                if (v.Category == category && v.CurrentBranchId == pickupBranchId && v.IsAvailable())
                {
                    found = v;
                    break;
                }
            }
            if (found == null)
            {
                foreach (RentalObserver obs in observers)
                {
                    obs.OnReservationRejected(customerId, "Vehicle not available");
                }
                throw new VehicleNotAvailableException("No " + category + " vehicle available at " + pickupBranchId);
            }
            found.Status = VehicleStatus.RESERVED;
            reservationCounter++;
            string reservationId = "RES-" + reservationCounter;
            Reservation reservation = new Reservation(reservationId, customerId, found.VehicleId,
                    pickupBranchId, dropoffBranchId, plannedDays);
            reservations[reservationId] = reservation;
            foreach (RentalObserver obs in observers)
            {
                obs.OnReservationConfirmed(reservation);
            }
            return reservation;
        }
    }

    public void PickUp(string reservationId)
    {
        Reservation reservation;
        if (!reservations.TryGetValue(reservationId, out reservation))
        {
            throw new InvalidReservationException("Unknown reservation: " + reservationId);
        }
        Vehicle vehicle = vehicles[reservation.VehicleId];
        vehicle.Status = VehicleStatus.RENTED;
        foreach (RentalObserver obs in observers)
        {
            obs.OnVehiclePickedUp(reservation);
        }
    }

    public Bill ReturnVehicle(string reservationId, int actualDays)
    {
        Reservation reservation;
        if (!reservations.TryGetValue(reservationId, out reservation))
        {
            throw new InvalidReservationException("Unknown reservation: " + reservationId);
        }
        Vehicle vehicle = vehicles[reservation.VehicleId];
        if (vehicle.Status != VehicleStatus.RENTED)
        {
            throw new VehicleNotRentedException("Vehicle " + vehicle.VehicleId + " is " + "not currently rented");
        }
        double baseCost = pricingStrategy.CalculateCost(vehicle, reservation.PlannedDays,
                reservation.PickupBranchId, reservation.DropoffBranchId);
        double oneWayFee = reservation.PickupBranchId == reservation.DropoffBranchId ? 0.0 : 25.0;
        int lateDays = Math.Max(0, actualDays - reservation.PlannedDays);
        double dailyRate = baseCost / Math.Max(1, reservation.PlannedDays);
        double lateFee = lateDays * dailyRate * 1.5;
        Bill bill = new Bill(baseCost, oneWayFee, lateFee);
        vehicle.Status = VehicleStatus.AVAILABLE;
        vehicle.CurrentBranchId = reservation.DropoffBranchId;
        reservation.Status = "RETURNED";
        foreach (RentalObserver obs in observers)
        {
            obs.OnVehicleReturned(reservation, bill);
        }
        return bill;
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
	"sync"
)

type VehicleCategory int

const (
	ECONOMY VehicleCategory = iota
	SUV
	LUXURY
)

func (c VehicleCategory) String() string {
	switch c {
	case ECONOMY:
		return "ECONOMY"
	case SUV:
		return "SUV"
	}
	return "LUXURY"
}

type VehicleStatus int

const (
	AVAILABLE VehicleStatus = iota
	RESERVED
	RENTED
)

func (s VehicleStatus) String() string {
	switch s {
	case AVAILABLE:
		return "AVAILABLE"
	case RESERVED:
		return "RESERVED"
	}
	return "RENTED"
}

type Vehicle struct {
	vehicleId       string
	category        VehicleCategory
	currentBranchId string
	status          VehicleStatus
}

func NewVehicle(vehicleId string, category VehicleCategory, branchId string) *Vehicle {
	return &Vehicle{
		vehicleId:       vehicleId,
		category:        category,
		currentBranchId: branchId,
		status:          AVAILABLE,
	}
}

func (v *Vehicle) GetVehicleId() string { return v.vehicleId }

func (v *Vehicle) GetCategory() VehicleCategory { return v.category }

func (v *Vehicle) GetCurrentBranchId() string { return v.currentBranchId }

func (v *Vehicle) GetStatus() VehicleStatus { return v.status }

func (v *Vehicle) SetStatus(status VehicleStatus) { v.status = status }

func (v *Vehicle) SetCurrentBranchId(branchId string) { v.currentBranchId = branchId }

func (v *Vehicle) IsAvailable() bool { return v.status == AVAILABLE }

type VehicleFactory struct {
	counters map[string]int
}

func NewVehicleFactory() *VehicleFactory {
	return &VehicleFactory{counters: make(map[string]int)}
}

func (f *VehicleFactory) CreateVehicles(branchId string, category VehicleCategory, count int) []*Vehicle {
	prefix := f.prefixFor(category)
	created := []*Vehicle{}
	for i := 0; i < count; i++ {
		n := f.counters[prefix] + 1
		f.counters[prefix] = n
		created = append(created, NewVehicle(prefix+strconv.Itoa(n), category, branchId))
	}
	return created
}

func (f *VehicleFactory) prefixFor(category VehicleCategory) string {
	switch category {
	case ECONOMY:
		return "ECO"
	case SUV:
		return "SUV"
	}
	return "LUX"
}

type VehiclePricingStrategy interface {
	CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64
}

type StandardVehiclePricingStrategy struct{}

func (s *StandardVehiclePricingStrategy) dailyRate(category VehicleCategory) float64 {
	switch category {
	case ECONOMY:
		return 40.0
	case SUV:
		return 70.0
	}
	return 120.0
}

func (s *StandardVehiclePricingStrategy) CalculateCost(vehicle *Vehicle, days int, pickupBranchId string, dropoffBranchId string) float64 {
	rate := s.dailyRate(vehicle.GetCategory())
	base := rate * float64(days)
	if days >= 7 {
		base = base * 0.9
	}
	return base
}

type Reservation struct {
	reservationId   string
	customerId      string
	vehicleId       string
	pickupBranchId  string
	dropoffBranchId string
	plannedDays     int
	status          string
}

func NewReservation(reservationId, customerId, vehicleId, pickupBranchId, dropoffBranchId string, plannedDays int) *Reservation {
	return &Reservation{
		reservationId:   reservationId,
		customerId:      customerId,
		vehicleId:       vehicleId,
		pickupBranchId:  pickupBranchId,
		dropoffBranchId: dropoffBranchId,
		plannedDays:     plannedDays,
		status:          "CONFIRMED",
	}
}

func (r *Reservation) GetReservationId() string { return r.reservationId }

func (r *Reservation) GetCustomerId() string { return r.customerId }

func (r *Reservation) GetVehicleId() string { return r.vehicleId }

func (r *Reservation) GetPickupBranchId() string { return r.pickupBranchId }

func (r *Reservation) GetDropoffBranchId() string { return r.dropoffBranchId }

func (r *Reservation) GetPlannedDays() int { return r.plannedDays }

func (r *Reservation) GetStatus() string { return r.status }

func (r *Reservation) SetStatus(status string) { r.status = status }

type Bill struct {
	baseCost  float64
	oneWayFee float64
	lateFee   float64
}

func NewBill(baseCost, oneWayFee, lateFee float64) *Bill {
	return &Bill{baseCost: baseCost, oneWayFee: oneWayFee, lateFee: lateFee}
}

func (b *Bill) GetTotal() float64 { return b.baseCost + b.oneWayFee + b.lateFee }

func formatAmount(value float64) string {
	s := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type RentalObserver interface {
	OnReservationConfirmed(reservation *Reservation)
	OnReservationRejected(customerId string, reason string)
	OnVehiclePickedUp(reservation *Reservation)
	OnVehicleReturned(reservation *Reservation, bill *Bill)
}

type ConsoleRentalObserver struct{}

func (c *ConsoleRentalObserver) OnReservationConfirmed(reservation *Reservation) {
	fmt.Println("Reservation " + reservation.GetReservationId() + " confirmed for customer " + reservation.GetCustomerId())
}

func (c *ConsoleRentalObserver) OnReservationRejected(customerId string, reason string) {
	fmt.Println("Reservation rejected for customer " + customerId + ": " + reason)
}

func (c *ConsoleRentalObserver) OnVehiclePickedUp(reservation *Reservation) {
	fmt.Println("Vehicle " + reservation.GetVehicleId() + " picked up by " + reservation.GetCustomerId())
}

func (c *ConsoleRentalObserver) OnVehicleReturned(reservation *Reservation, bill *Bill) {
	fmt.Println("Vehicle " + reservation.GetVehicleId() + " returned by " + reservation.GetCustomerId() + ", total: " + formatAmount(bill.GetTotal()))
}

type VehicleNotAvailableException struct {
	message string
}

func (e *VehicleNotAvailableException) Error() string { return e.message }

type InvalidReservationException struct {
	message string
}

func (e *InvalidReservationException) Error() string { return e.message }

type VehicleNotRentedException struct {
	message string
}

func (e *VehicleNotRentedException) Error() string { return e.message }

type CarRentalService struct {
	mu                 sync.Mutex
	vehicles           map[string]*Vehicle
	reservations       map[string]*Reservation
	pricingStrategy    VehiclePricingStrategy
	observers          []RentalObserver
	reservationCounter int
}

func NewCarRentalService(pricingStrategy VehiclePricingStrategy) *CarRentalService {
	return &CarRentalService{
		vehicles:        make(map[string]*Vehicle),
		reservations:    make(map[string]*Reservation),
		pricingStrategy: pricingStrategy,
		observers:       []RentalObserver{},
	}
}

func (s *CarRentalService) AddVehicle(vehicle *Vehicle) { s.vehicles[vehicle.GetVehicleId()] = vehicle }

func (s *CarRentalService) AddObserver(observer RentalObserver) {
	s.observers = append(s.observers, observer)
}

func (s *CarRentalService) ReserveVehicle(customerId string, category VehicleCategory, pickupBranchId string, dropoffBranchId string, plannedDays int) (*Reservation, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if plannedDays <= 0 {
		return nil, &InvalidReservationException{"plannedDays must be positive"}
	}
	var found *Vehicle
	for _, v := range s.vehicles {
		if v.GetCategory() == category && v.GetCurrentBranchId() == pickupBranchId && v.IsAvailable() {
			found = v
			break
		}
	}
	if found == nil {
		for _, obs := range s.observers {
			obs.OnReservationRejected(customerId, "Vehicle not available")
		}
		return nil, &VehicleNotAvailableException{"No " + category.String() + " vehicle available at " + pickupBranchId}
	}
	found.SetStatus(RESERVED)
	s.reservationCounter++
	reservationId := "RES-" + strconv.Itoa(s.reservationCounter)
	reservation := NewReservation(reservationId, customerId, found.GetVehicleId(), pickupBranchId, dropoffBranchId, plannedDays)
	s.reservations[reservationId] = reservation
	for _, obs := range s.observers {
		obs.OnReservationConfirmed(reservation)
	}
	return reservation, nil
}

func (s *CarRentalService) PickUp(reservationId string) error {
	reservation, ok := s.reservations[reservationId]
	if !ok {
		return &InvalidReservationException{"Unknown reservation: " + reservationId}
	}
	vehicle := s.vehicles[reservation.GetVehicleId()]
	vehicle.SetStatus(RENTED)
	for _, obs := range s.observers {
		obs.OnVehiclePickedUp(reservation)
	}
	return nil
}

func (s *CarRentalService) ReturnVehicle(reservationId string, actualDays int) (*Bill, error) {
	reservation, ok := s.reservations[reservationId]
	if !ok {
		return nil, &InvalidReservationException{"Unknown reservation: " + reservationId}
	}
	vehicle := s.vehicles[reservation.GetVehicleId()]
	if vehicle.GetStatus() != RENTED {
		return nil, &VehicleNotRentedException{"Vehicle " + vehicle.GetVehicleId() + " is not currently rented"}
	}
	base := s.pricingStrategy.CalculateCost(vehicle, reservation.GetPlannedDays(), reservation.GetPickupBranchId(), reservation.GetDropoffBranchId())
	oneWayFee := 25.0
	if reservation.GetPickupBranchId() == reservation.GetDropoffBranchId() {
		oneWayFee = 0.0
	}
	lateDays := maxInt(0, actualDays-reservation.GetPlannedDays())
	dailyRate := base / float64(maxInt(1, reservation.GetPlannedDays()))
	lateFee := float64(lateDays) * dailyRate * 1.5
	bill := NewBill(base, oneWayFee, lateFee)
	vehicle.SetStatus(AVAILABLE)
	vehicle.SetCurrentBranchId(reservation.GetDropoffBranchId())
	reservation.SetStatus("RETURNED")
	for _, obs := range s.observers {
		obs.OnVehicleReturned(reservation, bill)
	}
	return bill, nil
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func main() {
	service := NewCarRentalService(&StandardVehiclePricingStrategy{})
	service.AddObserver(&ConsoleRentalObserver{})

	factory := NewVehicleFactory()
	for _, v := range factory.CreateVehicles("BR1", ECONOMY, 1) {
		service.AddVehicle(v)
	}
	for _, v := range factory.CreateVehicles("BR1", SUV, 1) {
		service.AddVehicle(v)
	}
	for _, v := range factory.CreateVehicles("BR2", LUXURY, 1) {
		service.AddVehicle(v)
	}

	r1, _ := service.ReserveVehicle("Alice", ECONOMY, "BR1", "BR2", 3)
	service.PickUp(r1.GetReservationId())
	service.ReturnVehicle(r1.GetReservationId(), 3)

	if _, err := service.ReserveVehicle("Bob", ECONOMY, "BR1", "BR1", 2); err != nil {
		if _, ok := err.(*VehicleNotAvailableException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	r3, _ := service.ReserveVehicle("Carol", SUV, "BR1", "BR1", 2)
	service.PickUp(r3.GetReservationId())
	service.ReturnVehicle(r3.GetReservationId(), 3)
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/carrental/
  Vehicle.java
  VehicleCategory.java
  VehicleStatus.java
  VehicleFactory.java
  VehiclePricingStrategy.java
  StandardVehiclePricingStrategy.java
  Reservation.java
  Bill.java
  RentalObserver.java
  ConsoleRentalObserver.java
  CarRentalService.java
  exceptions/
    VehicleNotAvailableException.java
    InvalidReservationException.java
    VehicleNotRentedException.java
  Main.java
```

**python**

```python
carrental/
  __init__.py
  vehicle.py
  vehicle_factory.py
  pricing_strategy.py
  reservation.py
  bill.py
  rental_observer.py
  exceptions.py
  car_rental_service.py
  main.py
```

**cpp**

```cpp
carrental/
  include/
    Vehicle.h
    VehicleFactory.h
    VehiclePricingStrategy.h
    Reservation.h
    Bill.h
    RentalObserver.h
    Exceptions.h
    CarRentalService.h
  src/
    VehicleFactory.cpp
    StandardVehiclePricingStrategy.cpp
    CarRentalService.cpp
    main.cpp
```

**csharp**

```csharp
carrental/
  Vehicle.cs
  VehicleFactory.cs
  PricingStrategy.cs
  Reservation.cs
  Bill.cs
  RentalObserver.cs
  Exceptions.cs
  CarRentalService.cs
  Program.cs
```

**go**

```go
carrental/
  vehicle.go
  vehicle_factory.go
  pricing_strategy.go
  reservation.go
  bill.go
  rental_observer.go
  exceptions.go
  car_rental_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/carrental/",
            "  Vehicle.java",
            "  VehicleCategory.java",
            "  VehicleStatus.java",
            "  VehicleFactory.java",
            "  VehiclePricingStrategy.java",
            "  StandardVehiclePricingStrategy.java",
            "  Reservation.java",
            "  Bill.java",
            "  RentalObserver.java",
            "  ConsoleRentalObserver.java",
            "  CarRentalService.java",
            "  exceptions/",
            "    VehicleNotAvailableException.java",
            "    InvalidReservationException.java",
            "    VehicleNotRentedException.java",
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

- Why is pricing a Strategy rather than a switch statement inside the service? Because pricing rules change independently and often carry business-specific tweaks (promotions, loyalty tiers) that should not risk breaking the reservation workflow.
- Why does the vehicle track its own currentBranchId rather than the service maintaining a per-branch vehicle list? Simpler invariant: the vehicle is always the single source of truth for where it physically is.
- How would you support reserving a specific vehicle instead of just a category? Add an overloaded reserveVehicle(customerId, vehicleId, ...) that skips the scan and directly checks that one vehicle.

---

## Trade-offs & Alternative Designs

- **Flat one-way fee vs distance-based fee:** flat fee is simpler to reason about and test, at the cost of not reflecting real transfer cost; a production system would price this per branch pair.
- **Category-based reservation vs specific-vehicle reservation:** category-based is simpler and mirrors how most real rental counters actually operate (you reserve a class of car, not a VIN), but sacrifices the ability to guarantee a particular vehicle in advance.
- **In-memory synchronized lock vs database transaction:** in-memory is fine for a single-process demo; a distributed deployment would need a database-level unique constraint or distributed lock on vehicle assignment.

---

## Production Considerations & Best Practices

- Persist vehicles, reservations, and bills in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit reservation/pickup/return events to a message queue so downstream systems (billing, analytics, notifications) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to reserveVehicle so retried network requests cannot create duplicate reservations.
- Expose metrics on vehicle utilization per branch and category to guide fleet rebalancing.
