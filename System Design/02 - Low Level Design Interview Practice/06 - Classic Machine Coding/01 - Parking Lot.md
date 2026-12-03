# Parking Lot

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **High** · Companies: Google, Amazon, Microsoft, Uber · Full Access

Source: https://algorithmxlr8.io/lld-problems/parking-lot

## Content

## 1. Problem Statement

Design a **parking lot** system for a multi floor facility. Vehicles of different sizes arrive at entry gates, receive a ticket, park in a suitable spot, and pay based on the time parked when they leave through an exit gate.The system must allocate the right spot for each vehicle type, track occupancy in real time, price each stay, and process payments, all while several gates operate concurrently. The design centres on clean entity modelling and swappable policies: how a spot is chosen and how a stay is priced are both strategies that change without touching the core.- **Actors:** drivers, entry and exit gates, and lot administrators
- **Scope:** one physical lot with multiple floors and spot types, in memory, with a payment abstraction
- **Goal:** an interview ready object oriented design that scales in floors, spots, and gates

Parking lot is the hello world of LLD: everyone knows the domain, so all the marks are for the design.

---

## 2. Functional Requirements

![](../images/parking-lot/1783108337942-699030075.png)

- Support multiple floors, each with spots of multiple types: bike, compact, large
- Support vehicle types bike, car, and truck, each parkable only in compatible spots
- Issue a ticket at entry recording vehicle, spot, and entry time
- Find and allocate a free compatible spot automatically at entry
- Reject entry with a clear FULL response when no compatible spot exists
- Compute the fee at exit from the parked duration and vehicle type
- Accept payment by cash or card, and open the exit gate only after successful payment
- Free the spot on exit so it becomes available immediately
- Show live availability counts per floor and per spot type

---

## 3. Non-Functional Requirements

![](../images/parking-lot/1783108339735-728790220.png)

### 3.1 Scalability

The lot may have thousands of spots and many simultaneous gates. Spot allocation must not scan the whole lot per arrival, and availability counters must be cheap to read.

### 3.2 Extensibility

New vehicle types, new spot types, new pricing rules, and new payment methods must be added as new classes or enum constants, not edits to tested code. Pricing especially changes often in real lots.

### 3.3 Maintainability

Each concept lives in its own small class. Policies, allocation and pricing, are isolated behind interfaces so business changes touch one file.

### 3.4 Performance

Entry and exit are user facing and must complete in constant or near constant time: allocation via per type free lists, ticket lookup via a hash map.

### 3.5 Thread Safety

Multiple entry gates race for the same spots. The check and occupy step on a spot must be atomic so two vehicles never receive the same spot, and counters must stay consistent.

---

## 4. Clarifying Questions

- **Vehicle mix:** which vehicle types, and can a small vehicle take a larger spot when its own type is full?
- **Pricing:** flat hourly, per vehicle type rates, day caps, or lost ticket fees?
- **Payment:** pay at exit gate, or pay stations before returning to the car?
- **Gates:** how many simultaneous entry and exit gates must the design serve?
- **Reservations and subscriptions:** in scope or future work?
- **Electric vehicles:** are charging spots a requirement now?
- **Persistence:** in memory acceptable, or must tickets survive a restart?

Assumed answers for this design: bikes, cars, and trucks; a vehicle may upgrade to a bigger spot when its own type is exhausted; hourly pricing per vehicle type; pay at exit; several concurrent gates; reservations, EV charging, and persistence discussed as extensions.

---

## 5. Assumptions & Constraints

- Money is integer cents; time uses monotonic timestamps from a single clock source
- Every parked vehicle holds exactly one ticket; the ticket id is the key for exit
- A spot holds exactly one vehicle; trucks need large spots, cars fit compact or large, bikes fit anywhere
- Fees start at entry time and are rounded up to the next hour
- Payment must succeed before the spot is released and the gate opens
- Lost tickets incur a fixed penalty fee, handled as a pricing special case
- State is in memory; the database section shows the persistent schema

---

## 6. Core Entities

![](../images/parking-lot/1783108341372-432350803.png)

- **ParkingLot**: the facade and coordinator; owns floors and the policy strategies
- **ParkingFloor**: a floor holding spots grouped by type for fast allocation
- **ParkingSpot**: one space with a type and an occupied flag; the unit of contention
- **Vehicle** hierarchy: abstract Vehicle with Bike, Car, and Truck subclasses
- **Ticket**: immutable record of plate, spot, and entry time, issued at entry
- **Receipt**: the exit record with the amount paid
- **SpotAllocationStrategy**: policy for choosing which free spot to assign
- **PricingStrategy**: policy for turning a ticket and exit time into a fee
- **PaymentStrategy**: how the fee is collected, cash or card
- **EntryGate and ExitGate**: thin controllers that drive the lot API

The two policy interfaces, allocation and pricing, are the levers of this design: they are where real lots differ, so they are exactly what we abstract.

---

## 7. Relationships Between Entities

![](../images/parking-lot/1783108343036-851340420.png)

### 7.1 Composition

- ParkingLot composes its ParkingFloor list; floors do not exist without the lot
- ParkingFloor composes its ParkingSpot objects; a spot belongs to exactly one floor

### 7.2 Aggregation

- ParkingSpot aggregates the Vehicle currently in it; the vehicle exists independently and leaves
- ParkingLot aggregates its strategy objects; policies are created outside and swappable at runtime

### 7.3 Association

- Ticket references a vehicle plate and a spot id without owning either
- Gates are associated with the lot; they call its API but own nothing inside it

### 7.4 Inheritance and realisation

- Bike, Car, and Truck extend the abstract Vehicle
- NearestFirstStrategy realises SpotAllocationStrategy; HourlyPricing realises PricingStrategy; CashPayment and CardPayment realise PaymentStrategy

---

## 8. UML Class Diagram

![](../images/parking-lot/1783108538050-496075590.png)

Reading guide: the lot composes floors which compose spots, the vehicle hierarchy sits under the abstract Vehicle, and the three strategy interfaces on the right are the swappable policies. The lot issues Ticket and Receipt as pure value objects.

### 8.1 What to say while drawing this

Start at ParkingLot and stress that it is a coordinator, not a god class: allocation and pricing decisions are delegated to strategies, and the mutable state lives in the spots.

---

## 9. Design Patterns Used

The parts below take this one piece at a time, beginning with **Strategy Pattern (allocation and pricing)**.

### 9.1 Strategy Pattern (allocation and pricing)

**Why needed:** which free spot to pick and how to price a stay are business policies that vary per lot and change over time: nearest first today, distribute by floor load tomorrow; hourly today, day caps and weekend rates tomorrow.

**Why it is the best choice:** a policy is a swappable algorithm behind a stable interface, which is precisely Strategy. Hard coding either policy would force edits to the lot for every business change.

**What it solves:** the lot calls findSpot and calculate without knowing the rules, so policy changes are new classes with zero risk to the core.

### 9.2 Singleton (the lot instance)

**Why needed:** the physical facility is one shared resource that all gates must see consistently; two lot instances would double allocate spots.

**Why acceptable:** a thread safe singleton, or one instance managed by dependency injection, guarantees a single source of truth. Prefer injection in production for testability, and say so.

### 9.3 Factory Method (vehicle creation)

**Why needed:** gates receive a plate and a type string from hardware and must construct the right Vehicle subclass.

**What it solves:** centralises construction so adding an ElectricCar touches the factory and nothing else.

### 9.4 Facade (the lot API)

**Why needed:** gates should call one simple interface, parkVehicle and unparkVehicle, rather than orchestrating floors, spots, strategies, and payments themselves. ParkingLot is that facade.

> Strategy for the policies, Singleton for the shared facility, Factory for construction, Facade for a clean front door.

---

## 10. Class Design

The parts below take this one piece at a time, beginning with **ParkingLot**.

### 10.1 ParkingLot

- **Responsibility:** coordinate entry and exit; own floors, strategies, and active tickets
- **Attributes:** floors, allocator, pricing, activeTickets map from ticket id to Ticket
- **Methods:** parkVehicle(vehicle), unparkVehicle(ticketId, payment), getAvailability()

### 10.2 ParkingFloor

- **Responsibility:** hold spots grouped by type and answer availability queries fast
- **Attributes:** floorNumber, map of SpotType to free list of spots, per type counters
- **Methods:** findSpot(vehicleType), releaseSpot(spot), availableCount(type)

### 10.3 ParkingSpot

- **Responsibility:** the single unit of contention; guard its own occupancy
- **Attributes:** spotId, type, occupied flag, current vehicle
- **Methods:** tryOccupy(vehicle) which atomically checks and claims, vacate()

### 10.4 Vehicle hierarchy

- **Responsibility:** carry identity and type; behaviour free data
- **Attributes:** plateNumber, VehicleType
- **Methods:** getters; subclasses fix the type in their constructor

### 10.5 Ticket and Receipt

- **Responsibility:** immutable records of entry and settlement
- **Ticket attributes:** ticketId, plateNumber, spotId, entryTime
- **Receipt attributes:** ticketId, amountInCents, exitTime

### 10.6 Strategies

- **NearestFirstStrategy:** scan floors in order and take the first free compatible spot, upgrading spot size when needed
- **HourlyPricing:** hours rounded up times a per vehicle type rate
- **CashPayment and CardPayment:** collect the computed fee; card delegates to a gateway

---

## 11. Interface Design

![](../images/parking-lot/1783108344609-512186075.png)

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingFloor floor = new ParkingFloor(1);
        floor.addSpot(new ParkingSpot("F1-C1"));
        List<ParkingFloor> floors = Arrays.asList(floor);

        SpotAllocationStrategy allocator = new FirstFreeStrategy();
        PricingStrategy pricing = new FlatPricing(200);
        PaymentStrategy payment = new CashPayment();

        Vehicle first = new Vehicle("KA-01-1234", VehicleType.CAR);
        ParkingSpot spot = allocator.findAndClaim(floors, first);
        System.out.println("First car gets " + spot.getId());

        Vehicle second = new Vehicle("KA-02-5678", VehicleType.CAR);
        ParkingSpot none = allocator.findAndClaim(floors, second);
        System.out.println("Second car gets " + (none == null ? "nothing, lot full" : none.getId()));

        Instant exit = Instant.now();
        Ticket ticket = new Ticket(exit.minusSeconds(1800));
        int fee = pricing.calculate(ticket, exit);
        System.out.println("Fee: " + fee + " cents");
        System.out.println("Payment approved: " + payment.pay(fee));
    }
}

interface SpotAllocationStrategy {
    // returns a claimed spot, or null when the lot is full for this type
    ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy {
    int calculate(Ticket ticket, Instant exitTime);   // fee in cents
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle {
    private final String plate;
    private final VehicleType type;
    Vehicle(String plate, VehicleType type) { this.plate = plate; this.type = type; }
    VehicleType getType() { return type; }
}

class ParkingSpot {
    private final String spotId;
    ParkingSpot(String spotId) { this.spotId = spotId; }
    String getId() { return spotId; }
}

class ParkingFloor {
    private final int floorNumber;
    private final Queue<ParkingSpot> freeSpots = new ConcurrentLinkedQueue<>();
    ParkingFloor(int floorNumber) { this.floorNumber = floorNumber; }
    void addSpot(ParkingSpot spot) { freeSpots.add(spot); }
    ParkingSpot poll() { return freeSpots.poll(); }
}

class Ticket {
    private final Instant entryTime;
    Ticket(Instant entryTime) { this.entryTime = entryTime; }
    Instant getEntryTime() { return entryTime; }
}

class FirstFreeStrategy implements SpotAllocationStrategy {
    public ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle vehicle) {
        for (ParkingFloor floor : floors) {
            ParkingSpot spot = floor.poll();
            if (spot != null) return spot;
        }
        return null;
    }
}

class FlatPricing implements PricingStrategy {
    private final int fee;
    FlatPricing(int fee) { this.fee = fee; }
    public int calculate(Ticket ticket, Instant exitTime) { return fee; }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }
}

```

**cpp**

```cpp
#include <chrono>
#include <deque>
#include <iostream>
#include <mutex>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };

class Vehicle {
public:
    Vehicle(std::string plate, VehicleType type) : plate_(std::move(plate)), type_(type) {}
    VehicleType getType() const { return type_; }

private:
    std::string plate_;
    VehicleType type_;
};

class ParkingSpot {
public:
    explicit ParkingSpot(std::string spotId) : spotId_(std::move(spotId)) {}
    const std::string& getId() const { return spotId_; }

private:
    std::string spotId_;
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {}
    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_.push_back(spot);
    }
    ParkingSpot* poll() {
        std::lock_guard<std::mutex> lock(mutex_);
        if (freeSpots_.empty()) return nullptr;
        ParkingSpot* spot = freeSpots_.front();
        freeSpots_.pop_front();
        return spot;
    }

private:
    int floorNumber_;
    std::deque<ParkingSpot*> freeSpots_;
    std::mutex mutex_;
};

class Ticket {
public:
    explicit Ticket(std::chrono::system_clock::time_point entryTime) : entryTime_(entryTime) {}
    std::chrono::system_clock::time_point getEntryTime() const { return entryTime_; }

private:
    std::chrono::system_clock::time_point entryTime_;
};

class Ticket;

struct SpotAllocationStrategy {
    // returns a claimed spot, or nullptr when the lot is full for this type
    virtual ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* vehicle) = 0;
    virtual ~SpotAllocationStrategy() = default;
};

struct PricingStrategy {
    virtual int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) = 0; // fee in cents
    virtual ~PricingStrategy() = default;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class FirstFreeStrategy : public SpotAllocationStrategy {
public:
    ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* vehicle) override {
        for (ParkingFloor* floor : floors) {
            ParkingSpot* spot = floor->poll();
            if (spot != nullptr) return spot;
        }
        return nullptr;
    }
};

class FlatPricing : public PricingStrategy {
public:
    explicit FlatPricing(int fee) : fee_(fee) {}
    int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) override { return fee_; }

private:
    int fee_;
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amountInCents) override { return true; }
};

int main() {
    std::cout << std::boolalpha;
    ParkingFloor floor(1);
    ParkingSpot c1("F1-C1");
    floor.addSpot(&c1);
    std::vector<ParkingFloor*> floors = { &floor };

    FirstFreeStrategy firstFree;
    FlatPricing flat(200);
    CashPayment cash;
    SpotAllocationStrategy& allocator = firstFree;
    PricingStrategy& pricing = flat;
    PaymentStrategy& payment = cash;

    Vehicle first("KA-01-1234", VehicleType::CAR);
    ParkingSpot* spot = allocator.findAndClaim(floors, &first);
    std::cout << "First car gets " << spot->getId() << "\n";

    Vehicle second("KA-02-5678", VehicleType::CAR);
    ParkingSpot* none = allocator.findAndClaim(floors, &second);
    std::cout << "Second car gets " << (none == nullptr ? std::string("nothing, lot full") : none->getId()) << "\n";

    auto exitTime = std::chrono::system_clock::now();
    Ticket ticket(exitTime - std::chrono::seconds(1800));
    int fee = pricing.calculate(ticket, exitTime);
    std::cout << "Fee: " << fee << " cents\n";
    std::cout << "Payment approved: " << payment.pay(fee) << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

from abc import ABC, abstractmethod
from collections import deque
from datetime import datetime, timedelta
from enum import Enum
from typing import List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class Vehicle:
    def __init__(self, plate: str, vehicle_type: VehicleType):
        self._plate = plate
        self._type = vehicle_type

    def get_type(self) -> VehicleType: return self._type


class ParkingSpot:
    def __init__(self, spot_id: str):
        self._spot_id = spot_id

    def get_id(self) -> str: return self._spot_id


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._free_spots: deque = deque()

    def add_spot(self, spot: ParkingSpot) -> None: self._free_spots.append(spot)

    def poll(self) -> Optional[ParkingSpot]:
        return self._free_spots.popleft() if self._free_spots else None


class Ticket:
    def __init__(self, entry_time: datetime):
        self._entry_time = entry_time

    def get_entry_time(self) -> datetime: return self._entry_time


class SpotAllocationStrategy(ABC):
    @abstractmethod
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        ...  # returns a claimed spot, or None when the lot is full for this type


class PricingStrategy(ABC):
    @abstractmethod
    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        ...  # fee in cents


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool:
        ...


class FirstFreeStrategy(SpotAllocationStrategy):
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        for floor in floors:
            spot = floor.poll()
            if spot is not None:
                return spot
        return None


class FlatPricing(PricingStrategy):
    def __init__(self, fee: int):
        self._fee = fee

    def calculate(self, ticket: Ticket, exit_time: datetime) -> int: return self._fee


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool: return True


def main() -> None:
    floor = ParkingFloor(1)
    floor.add_spot(ParkingSpot("F1-C1"))
    floors = [floor]

    allocator: SpotAllocationStrategy = FirstFreeStrategy()
    pricing: PricingStrategy = FlatPricing(200)
    payment: PaymentStrategy = CashPayment()

    first = Vehicle("KA-01-1234", VehicleType.CAR)
    spot = allocator.find_and_claim(floors, first)
    print(f"First car gets {spot.get_id()}")

    second = Vehicle("KA-02-5678", VehicleType.CAR)
    none = allocator.find_and_claim(floors, second)
    print(f"Second car gets {'nothing, lot full' if none is None else none.get_id()}")

    exit_time = datetime.now()
    ticket = Ticket(exit_time - timedelta(seconds=1800))
    fee = pricing.calculate(ticket, exit_time)
    print(f"Fee: {fee} cents")
    print(f"Payment approved: {str(payment.pay(fee)).lower()}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"time"
)

type SpotAllocationStrategy interface {
	FindAndClaim(floors []*ParkingFloor, vehicle *Vehicle) *ParkingSpot
}

type PricingStrategy interface {
	Calculate(ticket *Ticket, exitTime time.Time) int
}

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

type Vehicle struct {
	plate       string
	vehicleType VehicleType
}

func NewVehicle(plate string, vehicleType VehicleType) *Vehicle {
	return &Vehicle{plate: plate, vehicleType: vehicleType}
}

func (v *Vehicle) GetType() VehicleType { return v.vehicleType }

type ParkingSpot struct {
	spotID string
}

func NewParkingSpot(spotID string) *ParkingSpot { return &ParkingSpot{spotID: spotID} }

func (s *ParkingSpot) GetID() string { return s.spotID }

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	freeSpots   []*ParkingSpot
}

func NewParkingFloor(floorNumber int) *ParkingFloor { return &ParkingFloor{floorNumber: floorNumber} }

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.freeSpots = append(f.freeSpots, spot)
}

func (f *ParkingFloor) Poll() *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	if len(f.freeSpots) == 0 {
		return nil
	}
	spot := f.freeSpots[0]
	f.freeSpots = f.freeSpots[1:]
	return spot
}

type Ticket struct {
	entryTime time.Time
}

func NewTicket(entryTime time.Time) *Ticket { return &Ticket{entryTime: entryTime} }

func (t *Ticket) GetEntryTime() time.Time { return t.entryTime }

type FirstFreeStrategy struct{}

func (FirstFreeStrategy) FindAndClaim(floors []*ParkingFloor, vehicle *Vehicle) *ParkingSpot {
	for _, floor := range floors {
		if spot := floor.Poll(); spot != nil {
			return spot
		}
	}
	return nil
}

type FlatPricing struct {
	fee int
}

func (p FlatPricing) Calculate(ticket *Ticket, exitTime time.Time) int { return p.fee }

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

func main() {
	floor := NewParkingFloor(1)
	floor.AddSpot(NewParkingSpot("F1-C1"))
	floors := []*ParkingFloor{floor}

	var allocator SpotAllocationStrategy = FirstFreeStrategy{}
	var pricing PricingStrategy = FlatPricing{fee: 200}
	var payment PaymentStrategy = CashPayment{}

	first := NewVehicle("KA-01-1234", VehicleCar)
	spot := allocator.FindAndClaim(floors, first)
	fmt.Println("First car gets " + spot.GetID())

	second := NewVehicle("KA-02-5678", VehicleCar)
	none := allocator.FindAndClaim(floors, second)
	if none == nil {
		fmt.Println("Second car gets nothing, lot full")
	} else {
		fmt.Println("Second car gets " + none.GetID())
	}

	exitTime := time.Now()
	ticket := NewTicket(exitTime.Add(-1800 * time.Second))
	fee := pricing.Calculate(ticket, exitTime)
	fmt.Printf("Fee: %d cents\n", fee)
	fmt.Printf("Payment approved: %t\n", payment.Pay(fee))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;

public class Program
{
    static void Main(string[] args)
    {
        ParkingFloor floor = new ParkingFloor(1);
        floor.AddSpot(new ParkingSpot("F1-C1"));
        List<ParkingFloor> floors = new List<ParkingFloor> { floor };

        SpotAllocationStrategy allocator = new FirstFreeStrategy();
        PricingStrategy pricing = new FlatPricing(200);
        PaymentStrategy payment = new CashPayment();

        Vehicle first = new Vehicle("KA-01-1234", VehicleType.CAR);
        ParkingSpot spot = allocator.FindAndClaim(floors, first);
        Console.WriteLine("First car gets " + spot.Id);

        Vehicle second = new Vehicle("KA-02-5678", VehicleType.CAR);
        ParkingSpot none = allocator.FindAndClaim(floors, second);
        Console.WriteLine("Second car gets " + (none == null ? "nothing, lot full" : none.Id));

        DateTime exitTime = DateTime.UtcNow;
        Ticket ticket = new Ticket(exitTime.AddSeconds(-1800));
        int fee = pricing.Calculate(ticket, exitTime);
        Console.WriteLine("Fee: " + fee + " cents");
        Console.WriteLine("Payment approved: " + (payment.Pay(fee) ? "true" : "false"));
    }
}

interface SpotAllocationStrategy
{
    ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy
{
    int Calculate(Ticket ticket, DateTime exitTime);
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle
{
    private readonly string plate;
    private readonly VehicleType type;

    public Vehicle(string plate, VehicleType type)
    {
        this.plate = plate;
        this.type = type;
    }

    public VehicleType Type { get { return type; } }
}

class ParkingSpot
{
    private readonly string spotId;

    public ParkingSpot(string spotId) { this.spotId = spotId; }

    public string Id { get { return spotId; } }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly ConcurrentQueue<ParkingSpot> freeSpots = new ConcurrentQueue<ParkingSpot>();

    public ParkingFloor(int floorNumber) { this.floorNumber = floorNumber; }

    public void AddSpot(ParkingSpot spot) { freeSpots.Enqueue(spot); }

    public ParkingSpot Poll()
    {
        ParkingSpot spot;
        return freeSpots.TryDequeue(out spot) ? spot : null;
    }
}

class Ticket
{
    private readonly DateTime entryTime;

    public Ticket(DateTime entryTime) { this.entryTime = entryTime; }

    public DateTime EntryTime { get { return entryTime; } }
}

class FirstFreeStrategy : SpotAllocationStrategy
{
    public ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle vehicle)
    {
        foreach (ParkingFloor floor in floors)
        {
            ParkingSpot spot = floor.Poll();
            if (spot != null) return spot;
        }
        return null;
    }
}

class FlatPricing : PricingStrategy
{
    private readonly int fee;

    public FlatPricing(int fee) { this.fee = fee; }

    public int Calculate(Ticket ticket, DateTime exitTime) { return fee; }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

```

**Why these abstractions exist:** each captures a decision that varies independently of the core flow. The lot depends on the three interfaces and never on a concrete policy, so the dependency arrows point at abstractions and the core is closed against policy churn.

**Why findAndClaim rather than find then claim:** combining the search and the atomic claim in one interface method prevents the time gap where two gates find the same spot before either claims it. The interface itself encodes the concurrency contract.

> Design the interface around the invariant: allocation must return a spot that is already yours.

---

## 12. Sequence Diagrams

The parts below take this one piece at a time, beginning with **Vehicle entry**.

### 12.1 Vehicle entry

![](../images/parking-lot/1783106553295-475238237.png)

The gate calls the lot facade, the allocation strategy finds a candidate, and the spot tryOccupy is the atomic claim. Only after the claim succeeds is the ticket created and the gate opened.

### 12.2 Vehicle exit with payment

![](../images/parking-lot/1783106555281-216909452.png)

The exit gate looks up the ticket, pricing computes the fee, payment is collected, and only then is the spot vacated and the receipt issued. A failed payment leaves the spot occupied and the gate closed, so money and state never diverge.

### 12.3 Lot full at entry

**A full lot must fail fast and change nothing.** Allocation returns null, the gate shows FULL, and no ticket or spot state is touched.

![](../images/parking-lot/1783108346241-782231161.png)

---

## 13. Important Workflows

The parts below take this one piece at a time, beginning with **Entry, step by step**.

### 13.1 Entry, step by step

![](../images/parking-lot/1783106549690-174263148.png)

1. A vehicle arrives and the gate reads its type and plate
2. The lot asks the allocation strategy for a compatible free spot
3. The strategy claims the spot atomically and returns it
4. The lot creates a ticket with plate, spot id, and entry time, and registers it as active
5. The gate prints the ticket and opens

### 13.2 Exit, step by step

![](../images/parking-lot/1783106551552-73022695.png)

1. The driver scans the ticket at the exit gate
2. The lot finds the active ticket and asks pricing for the fee from entry to now
3. The payment strategy collects the fee
4. On success the spot is vacated, counters update, the ticket is closed, and a receipt is issued
5. The gate opens; on failure the spot stays occupied and the driver retries payment

### 13.3 Failure scenarios

- **Lot full:** allocation returns null, the gate shows FULL and stays closed
- **Unknown or already closed ticket:** exit rejects with a specific error and alerts staff
- **Payment failure:** fee stands, spot stays occupied, driver retries or switches method
- **Lost ticket:** a staff flow charges the lost ticket penalty and closes the stay by plate lookup

---

## 14. Public APIs / Methods

![](../images/parking-lot/1783108348056-466141013.png)

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot();
        ParkingFloor f1 = new ParkingFloor(1);
        f1.addSpot(new ParkingSpot("F1-S1", SpotType.SMALL));
        f1.addSpot(new ParkingSpot("F1-C1", SpotType.COMPACT));
        lot.addFloor(f1);
        ParkingFloor f2 = new ParkingFloor(2);
        f2.addSpot(new ParkingSpot("F2-L1", SpotType.LARGE));
        lot.addFloor(f2);

        System.out.println("Free: " + lot.getAvailability());
        Ticket car = lot.parkVehicle(new Car("KA-01-1234"));
        System.out.println("Car parked at " + car.getSpotId() + " with " + car.getId());
        Ticket truck = lot.parkVehicle(new Truck("KA-05-7777"));
        System.out.println("Truck parked at " + truck.getSpotId() + " with " + truck.getId());
        System.out.println("Free on floor 1: " + lot.getAvailability(1));
        try {
            lot.parkVehicle(new Truck("KA-06-8888"));
        } catch (LotFullException e) {
            System.out.println("Gate shows FULL: " + e.getMessage());
        }
        Receipt receipt = lot.unparkVehicle(car.getId(), new CashPayment());
        System.out.println("Car paid " + receipt.getAmount() + " cents");
        System.out.println("Free: " + lot.getAvailability());
    }
}

interface ParkingLotApi {
    // driver facing, called by gates
    public Ticket parkVehicle(Vehicle vehicle);                   // null-safe: throws LotFullException
    public Receipt unparkVehicle(String ticketId, PaymentStrategy payment);

    // monitoring and administration
    public Map<SpotType, Integer> getAvailability();              // live free counts
    public Map<SpotType, Integer> getAvailability(int floor);     // per floor
    public void addFloor(ParkingFloor floor);                     // expand the lot
}

class ParkingLot implements ParkingLotApi {
    private static final int RATE_PER_HOUR = 200;
    private final List<ParkingFloor> floors = new CopyOnWriteArrayList<>();
    private final Map<String, Ticket> activeTickets = new ConcurrentHashMap<>();
    private final AtomicLong ticketSeq = new AtomicLong(1000);

    public Ticket parkVehicle(Vehicle vehicle) {
        for (ParkingFloor floor : floors) {
            ParkingSpot spot = floor.findAndClaim(vehicle);
            if (spot != null) {
                Ticket ticket = new Ticket("T-" + ticketSeq.incrementAndGet(), floor, spot, Instant.now());
                activeTickets.put(ticket.getId(), ticket);
                return ticket;
            }
        }
        throw new LotFullException(vehicle.getType());
    }

    public Receipt unparkVehicle(String ticketId, PaymentStrategy payment) {
        Ticket ticket = activeTickets.get(ticketId);
        if (ticket == null) throw new InvalidTicketException(ticketId);
        long minutes = Duration.between(ticket.getEntryTime(), Instant.now()).toMinutes();
        int fee = (int) Math.max(1, (minutes + 59) / 60) * RATE_PER_HOUR;
        if (!payment.pay(fee)) throw new PaymentFailedException(ticketId, fee);
        activeTickets.remove(ticketId);
        ticket.getFloor().release(ticket.getSpot());
        return new Receipt(ticketId, fee);
    }

    public Map<SpotType, Integer> getAvailability() {
        Map<SpotType, Integer> total = new EnumMap<>(SpotType.class);
        for (SpotType type : SpotType.values()) total.put(type, 0);
        for (ParkingFloor floor : floors)
            for (SpotType type : SpotType.values())
                total.put(type, total.get(type) + floor.freeCount(type));
        return total;
    }

    public Map<SpotType, Integer> getAvailability(int floor) {
        Map<SpotType, Integer> counts = new EnumMap<>(SpotType.class);
        for (ParkingFloor f : floors)
            if (f.getFloorNumber() == floor)
                for (SpotType type : SpotType.values()) counts.put(type, f.freeCount(type));
        return counts;
    }

    public void addFloor(ParkingFloor floor) { floors.add(floor); }
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);

    ParkingSpot(String spotId, SpotType type) { this.spotId = spotId; this.type = type; }
    String getId() { return spotId; }
    SpotType getType() { return type; }
    boolean tryOccupy() { return occupied.compareAndSet(false, true); }
    void vacate() { occupied.set(false); }
}

class ParkingFloor {
    private final int floorNumber;
    private final List<ParkingSpot> spots = new CopyOnWriteArrayList<>();
    private final Map<SpotType, AtomicInteger> free = new EnumMap<>(SpotType.class);

    ParkingFloor(int floorNumber) {
        this.floorNumber = floorNumber;
        for (SpotType type : SpotType.values()) free.put(type, new AtomicInteger());
    }
    void addSpot(ParkingSpot spot) {
        spots.add(spot);
        free.get(spot.getType()).incrementAndGet();
    }
    ParkingSpot findAndClaim(Vehicle vehicle) {
        for (SpotType type : SpotType.compatible(vehicle.getType()))
            for (ParkingSpot spot : spots)
                if (spot.getType() == type && spot.tryOccupy()) {
                    free.get(type).decrementAndGet();
                    return spot;
                }
        return null;
    }
    void release(ParkingSpot spot) {
        spot.vacate();
        free.get(spot.getType()).incrementAndGet();
    }
    int freeCount(SpotType type) { return free.get(type).get(); }
    int getFloorNumber() { return floorNumber; }
}

class Ticket {
    private final String ticketId;
    private final ParkingFloor floor;
    private final ParkingSpot spot;
    private final Instant entryTime;

    Ticket(String ticketId, ParkingFloor floor, ParkingSpot spot, Instant entryTime) {
        this.ticketId = ticketId; this.floor = floor; this.spot = spot; this.entryTime = entryTime;
    }
    String getId() { return ticketId; }
    ParkingFloor getFloor() { return floor; }
    ParkingSpot getSpot() { return spot; }
    String getSpotId() { return spot.getId(); }
    Instant getEntryTime() { return entryTime; }
}

class Receipt {
    private final String ticketId;
    private final int amountInCents;
    Receipt(String ticketId, int amountInCents) { this.ticketId = ticketId; this.amountInCents = amountInCents; }
    int getAmount() { return amountInCents; }
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

class LotFullException extends RuntimeException {
    LotFullException(VehicleType type) { super("No free spot for " + type); }
}

class InvalidTicketException extends RuntimeException {
    InvalidTicketException(String ticketId) { super("Unknown ticket " + ticketId); }
}

class PaymentFailedException extends RuntimeException {
    PaymentFailedException(String ticketId, int fee) { super("Payment of " + fee + " cents failed for " + ticketId); }
}

```

**cpp**

```cpp
#include <algorithm>
#include <atomic>
#include <chrono>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

class LotFullException : public std::runtime_error {
public:
    explicit LotFullException(VehicleType type) : std::runtime_error("No free spot for " + name(type)) {}
};

class InvalidTicketException : public std::runtime_error {
public:
    explicit InvalidTicketException(const std::string& ticketId) : std::runtime_error("Unknown ticket " + ticketId) {}
};

class PaymentFailedException : public std::runtime_error {
public:
    PaymentFailedException(const std::string& ticketId, int fee)
        : std::runtime_error("Payment of " + std::to_string(fee) + " cents failed for " + ticketId) {}
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}
    const std::string& getId() const { return spotId_; }
    SpotType getType() const { return type_; }
    bool tryOccupy() {
        bool expected = false;
        return occupied_.compare_exchange_strong(expected, true);
    }
    void vacate() { occupied_.store(false); }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {
        for (SpotType type : { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE }) free_[type] = 0;
    }
    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        spots_.push_back(spot);
        free_[spot->getType()]++;
    }
    ParkingSpot* findAndClaim(Vehicle* vehicle) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (SpotType type : compatible(vehicle->getType()))
            for (ParkingSpot* spot : spots_)
                if (spot->getType() == type && spot->tryOccupy()) {
                    free_[type]--;
                    return spot;
                }
        return nullptr;
    }
    void release(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        spot->vacate();
        free_[spot->getType()]++;
    }
    int freeCount(SpotType type) {
        std::lock_guard<std::mutex> lock(mutex_);
        return free_[type];
    }
    int getFloorNumber() const { return floorNumber_; }

private:
    int floorNumber_;
    std::vector<ParkingSpot*> spots_;
    std::map<SpotType, int> free_;
    std::mutex mutex_;
};

class Ticket {
public:
    Ticket(std::string ticketId, ParkingFloor* floor, ParkingSpot* spot, std::chrono::system_clock::time_point entryTime)
        : ticketId_(std::move(ticketId)), floor_(floor), spot_(spot), entryTime_(entryTime) {}
    const std::string& getId() const { return ticketId_; }
    ParkingFloor* getFloor() const { return floor_; }
    ParkingSpot* getSpot() const { return spot_; }
    const std::string& getSpotId() const { return spot_->getId(); }
    std::chrono::system_clock::time_point getEntryTime() const { return entryTime_; }

private:
    std::string ticketId_;
    ParkingFloor* floor_;
    ParkingSpot* spot_;
    std::chrono::system_clock::time_point entryTime_;
};

class Receipt {
public:
    Receipt(std::string ticketId, int amountInCents) : ticketId_(std::move(ticketId)), amountInCents_(amountInCents) {}
    int getAmount() const { return amountInCents_; }

private:
    std::string ticketId_;
    int amountInCents_;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amountInCents) override { return true; }
};

class ParkingLotApi {
public:
    virtual ~ParkingLotApi() = default;

    // driver facing, called by gates
    virtual Ticket parkVehicle(Vehicle* vehicle) = 0;                      // null-safe: throws LotFullException
    virtual Receipt unparkVehicle(const std::string& ticketId, PaymentStrategy* payment) = 0;

    // monitoring and administration
    virtual std::map<SpotType, int> getAvailability() = 0;                 // live free counts
    virtual std::map<SpotType, int> getAvailability(int floor) = 0;         // per floor
    virtual void addFloor(ParkingFloor* floor) = 0;                         // expand the lot
};

class ParkingLot : public ParkingLotApi {
public:
    Ticket parkVehicle(Vehicle* vehicle) override {
        for (ParkingFloor* floor : snapshot()) {
            ParkingSpot* spot = floor->findAndClaim(vehicle);
            if (spot != nullptr) {
                Ticket ticket("T-" + std::to_string(++ticketSeq_), floor, spot, std::chrono::system_clock::now());
                std::lock_guard<std::mutex> lock(mutex_);
                activeTickets_.emplace(ticket.getId(), ticket);
                return ticket;
            }
        }
        throw LotFullException(vehicle->getType());
    }

    Receipt unparkVehicle(const std::string& ticketId, PaymentStrategy* payment) override {
        std::unique_lock<std::mutex> lock(mutex_);
        auto it = activeTickets_.find(ticketId);
        if (it == activeTickets_.end()) throw InvalidTicketException(ticketId);
        Ticket ticket = it->second;
        lock.unlock();
        long minutes = static_cast<long>(std::chrono::duration_cast<std::chrono::minutes>(
            std::chrono::system_clock::now() - ticket.getEntryTime()).count());
        int fee = static_cast<int>(std::max<long>(1, (minutes + 59) / 60)) * RATE_PER_HOUR;
        if (!payment->pay(fee)) throw PaymentFailedException(ticketId, fee);
        lock.lock();
        activeTickets_.erase(ticketId);
        lock.unlock();
        ticket.getFloor()->release(ticket.getSpot());
        return Receipt(ticketId, fee);
    }

    std::map<SpotType, int> getAvailability() override {
        std::map<SpotType, int> total;
        for (SpotType type : { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE }) total[type] = 0;
        for (ParkingFloor* floor : snapshot())
            for (auto& entry : total) entry.second += floor->freeCount(entry.first);
        return total;
    }

    std::map<SpotType, int> getAvailability(int floor) override {
        std::map<SpotType, int> counts;
        for (ParkingFloor* f : snapshot())
            if (f->getFloorNumber() == floor)
                for (SpotType type : { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE }) counts[type] = f->freeCount(type);
        return counts;
    }

    void addFloor(ParkingFloor* floor) override {
        std::lock_guard<std::mutex> lock(mutex_);
        floors_.push_back(floor);
    }

private:
    static const int RATE_PER_HOUR = 200;

    std::vector<ParkingFloor*> snapshot() {
        std::lock_guard<std::mutex> lock(mutex_);
        return floors_;
    }

    std::vector<ParkingFloor*> floors_;
    std::map<std::string, Ticket> activeTickets_;
    std::atomic<long> ticketSeq_{1000};
    std::mutex mutex_;
};

std::string show(const std::map<SpotType, int>& counts) {
    std::string out = "{";
    for (const auto& entry : counts) {
        if (out.size() > 1) out += ", ";
        out += name(entry.first) + "=" + std::to_string(entry.second);
    }
    return out + "}";
}

int main() {
    ParkingLot lot;
    ParkingFloor f1(1);
    ParkingSpot s1("F1-S1", SpotType::SMALL);
    ParkingSpot c1("F1-C1", SpotType::COMPACT);
    f1.addSpot(&s1);
    f1.addSpot(&c1);
    lot.addFloor(&f1);
    ParkingFloor f2(2);
    ParkingSpot l1("F2-L1", SpotType::LARGE);
    f2.addSpot(&l1);
    lot.addFloor(&f2);

    std::cout << "Free: " << show(lot.getAvailability()) << "\n";
    Car carVehicle("KA-01-1234");
    Ticket car = lot.parkVehicle(&carVehicle);
    std::cout << "Car parked at " << car.getSpotId() << " with " << car.getId() << "\n";
    Truck truckVehicle("KA-05-7777");
    Ticket truck = lot.parkVehicle(&truckVehicle);
    std::cout << "Truck parked at " << truck.getSpotId() << " with " << truck.getId() << "\n";
    std::cout << "Free on floor 1: " << show(lot.getAvailability(1)) << "\n";
    try {
        Truck another("KA-06-8888");
        lot.parkVehicle(&another);
    } catch (const LotFullException& e) {
        std::cout << "Gate shows FULL: " << e.what() << "\n";
    }
    CashPayment cash;
    Receipt receipt = lot.unparkVehicle(car.getId(), &cash);
    std::cout << "Car paid " << receipt.getAmount() << " cents\n";
    std::cout << "Free: " << show(lot.getAvailability()) << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC, abstractmethod
from datetime import datetime
from enum import Enum
from itertools import count
from typing import Dict, List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class LotFullException(Exception):
    def __init__(self, vehicle_type: VehicleType):
        super().__init__(f"No free spot for {vehicle_type.name}")


class InvalidTicketException(Exception):
    def __init__(self, ticket_id: str):
        super().__init__(f"Unknown ticket {ticket_id}")


class PaymentFailedException(Exception):
    def __init__(self, ticket_id: str, fee: int):
        super().__init__(f"Payment of {fee} cents failed for {ticket_id}")


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool: ...


class ParkingLotApi(ABC):
    # driver facing, called by gates
    @abstractmethod
    def park_vehicle(self, vehicle: Vehicle) -> Ticket: ...                       # null-safe: raises LotFullException

    @abstractmethod
    def unpark_vehicle(self, ticket_id: str, payment: PaymentStrategy) -> Receipt: ...

    # monitoring and administration
    @abstractmethod
    def get_availability(self) -> Dict[SpotType, int]: ...                        # live free counts

    @abstractmethod
    def get_availability_for_floor(self, floor: int) -> Dict[SpotType, int]: ...  # per floor

    @abstractmethod
    def add_floor(self, floor: ParkingFloor) -> None: ...                         # expand the lot


class ParkingLot(ParkingLotApi):
    RATE_PER_HOUR = 200

    def __init__(self):
        self._floors: List[ParkingFloor] = []
        self._active_tickets: Dict[str, Ticket] = {}
        self._ticket_seq = count(1001)
        self._lock = threading.Lock()

    def park_vehicle(self, vehicle: Vehicle) -> Ticket:
        for floor in self._floors:
            spot = floor.find_and_claim(vehicle)
            if spot is not None:
                with self._lock:
                    ticket_id = f"T-{next(self._ticket_seq)}"
                ticket = Ticket(ticket_id, floor, spot, datetime.now())
                self._active_tickets[ticket.get_id()] = ticket
                return ticket
        raise LotFullException(vehicle.get_type())

    def unpark_vehicle(self, ticket_id: str, payment: PaymentStrategy) -> Receipt:
        ticket = self._active_tickets.get(ticket_id)
        if ticket is None:
            raise InvalidTicketException(ticket_id)
        minutes = int((datetime.now() - ticket.get_entry_time()).total_seconds() // 60)
        fee = max(1, (minutes + 59) // 60) * ParkingLot.RATE_PER_HOUR
        if not payment.pay(fee):
            raise PaymentFailedException(ticket_id, fee)
        self._active_tickets.pop(ticket_id, None)
        ticket.get_floor().release(ticket.get_spot())
        return Receipt(ticket_id, fee)

    def get_availability(self) -> Dict[SpotType, int]:
        total = {t: 0 for t in SpotType}
        for floor in self._floors:
            for t in SpotType:
                total[t] += floor.free_count(t)
        return total

    def get_availability_for_floor(self, floor: int) -> Dict[SpotType, int]:
        counts: Dict[SpotType, int] = {}
        for f in self._floors:
            if f.get_floor_number() == floor:
                for t in SpotType:
                    counts[t] = f.free_count(t)
        return counts

    def add_floor(self, floor: ParkingFloor) -> None:
        self._floors.append(floor)


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._lock = threading.Lock()

    def get_id(self) -> str: return self._spot_id
    def get_type(self) -> SpotType: return self._type

    def try_occupy(self) -> bool:
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            return True

    def vacate(self) -> None:
        with self._lock:
            self._occupied = False


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._spots: List[ParkingSpot] = []
        self._free = {t: 0 for t in SpotType}
        self._lock = threading.Lock()

    def add_spot(self, spot: ParkingSpot) -> None:
        self._spots.append(spot)
        with self._lock:
            self._free[spot.get_type()] += 1

    def find_and_claim(self, vehicle: Vehicle) -> Optional[ParkingSpot]:
        for t in SpotType.compatible(vehicle.get_type()):
            for spot in self._spots:
                if spot.get_type() == t and spot.try_occupy():
                    with self._lock:
                        self._free[t] -= 1
                    return spot
        return None

    def release(self, spot: ParkingSpot) -> None:
        spot.vacate()
        with self._lock:
            self._free[spot.get_type()] += 1

    def free_count(self, spot_type: SpotType) -> int: return self._free[spot_type]
    def get_floor_number(self) -> int: return self._floor_number


class Ticket:
    def __init__(self, ticket_id: str, floor: ParkingFloor, spot: ParkingSpot, entry_time: datetime):
        self._ticket_id = ticket_id
        self._floor = floor
        self._spot = spot
        self._entry_time = entry_time

    def get_id(self) -> str: return self._ticket_id
    def get_floor(self) -> ParkingFloor: return self._floor
    def get_spot(self) -> ParkingSpot: return self._spot
    def get_spot_id(self) -> str: return self._spot.get_id()
    def get_entry_time(self) -> datetime: return self._entry_time


class Receipt:
    def __init__(self, ticket_id: str, amount_in_cents: int):
        self._ticket_id = ticket_id
        self._amount_in_cents = amount_in_cents

    def get_amount(self) -> int: return self._amount_in_cents


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool: return True


def show(counts: Dict[SpotType, int]) -> str:
    return "{" + ", ".join(f"{t.name}={n}" for t, n in counts.items()) + "}"


def main() -> None:
    lot = ParkingLot()
    f1 = ParkingFloor(1)
    f1.add_spot(ParkingSpot("F1-S1", SpotType.SMALL))
    f1.add_spot(ParkingSpot("F1-C1", SpotType.COMPACT))
    lot.add_floor(f1)
    f2 = ParkingFloor(2)
    f2.add_spot(ParkingSpot("F2-L1", SpotType.LARGE))
    lot.add_floor(f2)

    print(f"Free: {show(lot.get_availability())}")
    car = lot.park_vehicle(Car("KA-01-1234"))
    print(f"Car parked at {car.get_spot_id()} with {car.get_id()}")
    truck = lot.park_vehicle(Truck("KA-05-7777"))
    print(f"Truck parked at {truck.get_spot_id()} with {truck.get_id()}")
    print(f"Free on floor 1: {show(lot.get_availability_for_floor(1))}")
    try:
        lot.park_vehicle(Truck("KA-06-8888"))
    except LotFullException as e:
        print(f"Gate shows FULL: {e}")
    receipt = lot.unpark_vehicle(car.get_id(), CashPayment())
    print(f"Car paid {receipt.get_amount()} cents")
    print(f"Free: {show(lot.get_availability())}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"time"
)

type ParkingLotApi interface {
	ParkVehicle(vehicle Vehicle) (*Ticket, error)
	UnparkVehicle(ticketID string, payment PaymentStrategy) (*Receipt, error)

	GetAvailability() map[SpotType]int
	GetAvailabilityForFloor(floor int) map[SpotType]int
	AddFloor(floor *ParkingFloor)
}

const ratePerHour = 200

type ParkingLot struct {
	mu            sync.Mutex
	floors        []*ParkingFloor
	activeTickets map[string]*Ticket
	ticketSeq     int64
}

func NewParkingLot() *ParkingLot {
	return &ParkingLot{activeTickets: map[string]*Ticket{}, ticketSeq: 1000}
}

func (l *ParkingLot) snapshot() []*ParkingFloor {
	l.mu.Lock()
	defer l.mu.Unlock()
	return append([]*ParkingFloor(nil), l.floors...)
}

func (l *ParkingLot) ParkVehicle(vehicle Vehicle) (*Ticket, error) {
	for _, floor := range l.snapshot() {
		if spot := floor.FindAndClaim(vehicle); spot != nil {
			id := fmt.Sprintf("T-%d", atomic.AddInt64(&l.ticketSeq, 1))
			ticket := &Ticket{ticketID: id, floor: floor, spot: spot, entryTime: time.Now()}
			l.mu.Lock()
			l.activeTickets[id] = ticket
			l.mu.Unlock()
			return ticket, nil
		}
	}
	return nil, &LotFullError{VehicleType: vehicle.GetType()}
}

func (l *ParkingLot) UnparkVehicle(ticketID string, payment PaymentStrategy) (*Receipt, error) {
	l.mu.Lock()
	ticket, ok := l.activeTickets[ticketID]
	l.mu.Unlock()
	if !ok {
		return nil, &InvalidTicketError{TicketID: ticketID}
	}
	minutes := int64(time.Since(ticket.GetEntryTime()) / time.Minute)
	hours := (minutes + 59) / 60
	if hours < 1 {
		hours = 1
	}
	fee := int(hours) * ratePerHour
	if !payment.Pay(fee) {
		return nil, &PaymentFailedError{TicketID: ticketID, Fee: fee}
	}
	l.mu.Lock()
	delete(l.activeTickets, ticketID)
	l.mu.Unlock()
	ticket.GetFloor().Release(ticket.GetSpot())
	return &Receipt{ticketID: ticketID, amountInCents: fee}, nil
}

func (l *ParkingLot) GetAvailability() map[SpotType]int {
	total := map[SpotType]int{}
	for _, t := range AllSpotTypes {
		total[t] = 0
	}
	for _, floor := range l.snapshot() {
		for _, t := range AllSpotTypes {
			total[t] += floor.FreeCount(t)
		}
	}
	return total
}

func (l *ParkingLot) GetAvailabilityForFloor(floor int) map[SpotType]int {
	counts := map[SpotType]int{}
	for _, f := range l.snapshot() {
		if f.GetFloorNumber() == floor {
			for _, t := range AllSpotTypes {
				counts[t] = f.FreeCount(t)
			}
		}
	}
	return counts
}

func (l *ParkingLot) AddFloor(floor *ParkingFloor) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.floors = append(l.floors, floor)
}

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }
func (s *ParkingSpot) TryOccupy() bool   { return atomic.CompareAndSwapInt32(&s.occupied, 0, 1) }
func (s *ParkingSpot) Vacate()           { atomic.StoreInt32(&s.occupied, 0) }

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	spots       []*ParkingSpot
	free        map[SpotType]int
}

func NewParkingFloor(floorNumber int) *ParkingFloor {
	f := &ParkingFloor{floorNumber: floorNumber, free: map[SpotType]int{}}
	for _, t := range AllSpotTypes {
		f.free[t] = 0
	}
	return f
}

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.spots = append(f.spots, spot)
	f.free[spot.GetType()]++
}

func (f *ParkingFloor) FindAndClaim(vehicle Vehicle) *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	for _, t := range Compatible(vehicle.GetType()) {
		for _, spot := range f.spots {
			if spot.GetType() == t && spot.TryOccupy() {
				f.free[t]--
				return spot
			}
		}
	}
	return nil
}

func (f *ParkingFloor) Release(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	spot.Vacate()
	f.free[spot.GetType()]++
}

func (f *ParkingFloor) FreeCount(t SpotType) int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.free[t]
}

func (f *ParkingFloor) GetFloorNumber() int { return f.floorNumber }

type Ticket struct {
	ticketID  string
	floor     *ParkingFloor
	spot      *ParkingSpot
	entryTime time.Time
}

func (t *Ticket) GetID() string           { return t.ticketID }
func (t *Ticket) GetFloor() *ParkingFloor { return t.floor }
func (t *Ticket) GetSpot() *ParkingSpot   { return t.spot }
func (t *Ticket) GetSpotID() string       { return t.spot.GetID() }
func (t *Ticket) GetEntryTime() time.Time { return t.entryTime }

type Receipt struct {
	ticketID      string
	amountInCents int
}

func (r *Receipt) GetAmount() int { return r.amountInCents }

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

type LotFullError struct {
	VehicleType VehicleType
}

func (e *LotFullError) Error() string { return "No free spot for " + e.VehicleType.String() }

type InvalidTicketError struct {
	TicketID string
}

func (e *InvalidTicketError) Error() string { return "Unknown ticket " + e.TicketID }

type PaymentFailedError struct {
	TicketID string
	Fee      int
}

func (e *PaymentFailedError) Error() string {
	return fmt.Sprintf("Payment of %d cents failed for %s", e.Fee, e.TicketID)
}

func show(counts map[SpotType]int) string {
	parts := []string{}
	for _, t := range AllSpotTypes {
		if n, ok := counts[t]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", t, n))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func main() {
	var lot ParkingLotApi = NewParkingLot()
	f1 := NewParkingFloor(1)
	f1.AddSpot(NewParkingSpot("F1-S1", SpotSmall))
	f1.AddSpot(NewParkingSpot("F1-C1", SpotCompact))
	lot.AddFloor(f1)
	f2 := NewParkingFloor(2)
	f2.AddSpot(NewParkingSpot("F2-L1", SpotLarge))
	lot.AddFloor(f2)

	fmt.Println("Free: " + show(lot.GetAvailability()))
	car, _ := lot.ParkVehicle(NewCar("KA-01-1234"))
	fmt.Println("Car parked at " + car.GetSpotID() + " with " + car.GetID())
	truck, _ := lot.ParkVehicle(NewTruck("KA-05-7777"))
	fmt.Println("Truck parked at " + truck.GetSpotID() + " with " + truck.GetID())
	fmt.Println("Free on floor 1: " + show(lot.GetAvailabilityForFloor(1)))
	if _, err := lot.ParkVehicle(NewTruck("KA-06-8888")); err != nil {
		if full, ok := err.(*LotFullError); ok {
			fmt.Println("Gate shows FULL: " + full.Error())
		}
	}
	receipt, _ := lot.UnparkVehicle(car.GetID(), CashPayment{})
	fmt.Printf("Car paid %d cents\n", receipt.GetAmount())
	fmt.Println("Free: " + show(lot.GetAvailability()))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    static string Show(Dictionary<SpotType, int> counts)
    {
        List<string> parts = new List<string>();
        foreach (SpotType t in SpotTypes.All)
            if (counts.ContainsKey(t)) parts.Add(t + "=" + counts[t]);
        return "{" + string.Join(", ", parts) + "}";
    }

    static void Main(string[] args)
    {
        ParkingLotApi lot = new ParkingLot();
        ParkingFloor f1 = new ParkingFloor(1);
        f1.AddSpot(new ParkingSpot("F1-S1", SpotType.SMALL));
        f1.AddSpot(new ParkingSpot("F1-C1", SpotType.COMPACT));
        lot.AddFloor(f1);
        ParkingFloor f2 = new ParkingFloor(2);
        f2.AddSpot(new ParkingSpot("F2-L1", SpotType.LARGE));
        lot.AddFloor(f2);

        Console.WriteLine("Free: " + Show(lot.GetAvailability()));
        Ticket car = lot.ParkVehicle(new Car("KA-01-1234"));
        Console.WriteLine("Car parked at " + car.SpotId + " with " + car.Id);
        Ticket truck = lot.ParkVehicle(new Truck("KA-05-7777"));
        Console.WriteLine("Truck parked at " + truck.SpotId + " with " + truck.Id);
        Console.WriteLine("Free on floor 1: " + Show(lot.GetAvailability(1)));
        try
        {
            lot.ParkVehicle(new Truck("KA-06-8888"));
        }
        catch (LotFullException e)
        {
            Console.WriteLine("Gate shows FULL: " + e.Message);
        }
        Receipt receipt = lot.UnparkVehicle(car.Id, new CashPayment());
        Console.WriteLine("Car paid " + receipt.Amount + " cents");
        Console.WriteLine("Free: " + Show(lot.GetAvailability()));
    }
}

interface ParkingLotApi
{
    Ticket ParkVehicle(Vehicle vehicle);
    Receipt UnparkVehicle(string ticketId, PaymentStrategy payment);

    Dictionary<SpotType, int> GetAvailability();
    Dictionary<SpotType, int> GetAvailability(int floor);
    void AddFloor(ParkingFloor floor);
}

class ParkingLot : ParkingLotApi
{
    private const int RatePerHour = 200;
    private readonly List<ParkingFloor> floors = new List<ParkingFloor>();
    private readonly object floorsLock = new object();
    private readonly ConcurrentDictionary<string, Ticket> activeTickets = new ConcurrentDictionary<string, Ticket>();
    private long ticketSeq = 1000;

    private List<ParkingFloor> Snapshot()
    {
        lock (floorsLock) { return new List<ParkingFloor>(floors); }
    }

    public Ticket ParkVehicle(Vehicle vehicle)
    {
        foreach (ParkingFloor floor in Snapshot())
        {
            ParkingSpot spot = floor.FindAndClaim(vehicle);
            if (spot != null)
            {
                Ticket ticket = new Ticket("T-" + Interlocked.Increment(ref ticketSeq), floor, spot, DateTime.UtcNow);
                activeTickets[ticket.Id] = ticket;
                return ticket;
            }
        }
        throw new LotFullException(vehicle.Type);
    }

    public Receipt UnparkVehicle(string ticketId, PaymentStrategy payment)
    {
        Ticket ticket;
        if (!activeTickets.TryGetValue(ticketId, out ticket)) throw new InvalidTicketException(ticketId);
        long minutes = (long)(DateTime.UtcNow - ticket.EntryTime).TotalMinutes;
        int fee = (int)Math.Max(1L, (minutes + 59) / 60) * RatePerHour;
        if (!payment.Pay(fee)) throw new PaymentFailedException(ticketId, fee);
        Ticket removed;
        activeTickets.TryRemove(ticketId, out removed);
        ticket.Floor.Release(ticket.Spot);
        return new Receipt(ticketId, fee);
    }

    public Dictionary<SpotType, int> GetAvailability()
    {
        Dictionary<SpotType, int> total = new Dictionary<SpotType, int>();
        foreach (SpotType type in SpotTypes.All) total[type] = 0;
        foreach (ParkingFloor floor in Snapshot())
            foreach (SpotType type in SpotTypes.All)
                total[type] += floor.FreeCount(type);
        return total;
    }

    public Dictionary<SpotType, int> GetAvailability(int floor)
    {
        Dictionary<SpotType, int> counts = new Dictionary<SpotType, int>();
        foreach (ParkingFloor f in Snapshot())
            if (f.FloorNumber == floor)
                foreach (SpotType type in SpotTypes.All) counts[type] = f.FreeCount(type);
        return counts;
    }

    public void AddFloor(ParkingFloor floor)
    {
        lock (floorsLock) { floors.Add(floor); }
    }
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public string Id { get { return spotId; } }
    public SpotType Type { get { return type; } }
    public bool TryOccupy() { return Interlocked.CompareExchange(ref occupied, 1, 0) == 0; }
    public void Vacate() { Interlocked.Exchange(ref occupied, 0); }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly List<ParkingSpot> spots = new List<ParkingSpot>();
    private readonly Dictionary<SpotType, int> free = new Dictionary<SpotType, int>();
    private readonly object sync = new object();

    public ParkingFloor(int floorNumber)
    {
        this.floorNumber = floorNumber;
        foreach (SpotType type in SpotTypes.All) free[type] = 0;
    }

    public void AddSpot(ParkingSpot spot)
    {
        lock (sync)
        {
            spots.Add(spot);
            free[spot.Type]++;
        }
    }

    public ParkingSpot FindAndClaim(Vehicle vehicle)
    {
        lock (sync)
        {
            foreach (SpotType type in SpotTypes.Compatible(vehicle.Type))
                foreach (ParkingSpot spot in spots)
                    if (spot.Type == type && spot.TryOccupy())
                    {
                        free[type]--;
                        return spot;
                    }
            return null;
        }
    }

    public void Release(ParkingSpot spot)
    {
        lock (sync)
        {
            spot.Vacate();
            free[spot.Type]++;
        }
    }

    public int FreeCount(SpotType type)
    {
        lock (sync) { return free[type]; }
    }

    public int FloorNumber { get { return floorNumber; } }
}

class Ticket
{
    private readonly string ticketId;
    private readonly ParkingFloor floor;
    private readonly ParkingSpot spot;
    private readonly DateTime entryTime;

    public Ticket(string ticketId, ParkingFloor floor, ParkingSpot spot, DateTime entryTime)
    {
        this.ticketId = ticketId;
        this.floor = floor;
        this.spot = spot;
        this.entryTime = entryTime;
    }

    public string Id { get { return ticketId; } }
    public ParkingFloor Floor { get { return floor; } }
    public ParkingSpot Spot { get { return spot; } }
    public string SpotId { get { return spot.Id; } }
    public DateTime EntryTime { get { return entryTime; } }
}

class Receipt
{
    private readonly string ticketId;
    private readonly int amountInCents;

    public Receipt(string ticketId, int amountInCents)
    {
        this.ticketId = ticketId;
        this.amountInCents = amountInCents;
    }

    public int Amount { get { return amountInCents; } }
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

class LotFullException : Exception
{
    public LotFullException(VehicleType type) : base("No free spot for " + type) { }
}

class InvalidTicketException : Exception
{
    public InvalidTicketException(string ticketId) : base("Unknown ticket " + ticketId) { }
}

class PaymentFailedException : Exception
{
    public PaymentFailedException(string ticketId, int fee) : base("Payment of " + fee + " cents failed for " + ticketId) { }
}

```

- parkVehicle: allocates atomically, issues and registers the ticket, or throws LotFullException
- unparkVehicle: prices the stay, collects payment, frees the spot, closes the ticket, returns the receipt
- getAvailability: reads maintained counters, never scans the spot lists
- addFloor: extends capacity at runtime without pausing the lot

---

## 15. Exception Handling

![](../images/parking-lot/1783108349970-545528079.png)

### 15.1 Invalid inputs

- **Unknown ticket id at exit:** InvalidTicketException with the offending id
- Duplicate plate trying to enter while already parked: DuplicateEntryException

### 15.2 Resource unavailable

- **No compatible spot free:** LotFullException carrying the vehicle type, gate shows FULL
- **Payment gateway down:** PaymentUnavailableException, fee preserved, driver directed to cash

### 15.3 Business rule violations

- **Ticket already settled:** TicketAlreadyClosedException, prevents double exits
- Vehicle type incompatible with a manually requested spot: IncompatibleSpotException

### 15.4 System failures

- Any failure between payment and spot release is retried from a persisted step, so a paid driver is never trapped
- All exceptions leave counters and spot flags consistent; state changes happen only after their preconditions succeed

---

## 16. Concurrency Considerations

![](../images/parking-lot/1783108351553-146953922.png)

### 16.1 Race conditions

- Two entry gates racing for the last free spot of a type
- An exit freeing a spot while an entry is allocating, which must simply interleave safely
- Counter drift when increments and decrements are not tied to the spot operations

### 16.2 Synchronization requirements

The invariant is that a spot flips from free to occupied exactly once per stay. Everything else, counters and free lists, follows from making that flip atomic and adjusting shared structures inside the same critical section or with atomic operations.

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ParkingSpot spot = new ParkingSpot("F1-C1", SpotType.COMPACT);
        System.out.println("Gate A claims F1-C1: " + spot.tryOccupy(new Car("KA-01-1111")));
        System.out.println("Gate B claims F1-C1: " + spot.tryOccupy(new Car("KA-02-2222")));
        spot.vacate();
        System.out.println("After vacate, gate B claims F1-C1: " + spot.tryOccupy(new Car("KA-02-2222")));

        ParkingSpot last = new ParkingSpot("F1-C2", SpotType.COMPACT);
        AtomicInteger winners = new AtomicInteger();
        List<Thread> gates = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            Vehicle car = new Car("KA-03-" + (1000 + i));
            Thread gate = new Thread(() -> {
                if (last.tryOccupy(car)) winners.incrementAndGet();
            });
            gates.add(gate);
            gate.start();
        }
        for (Thread gate : gates) gate.join();
        System.out.println("8 gates raced for F1-C2, winners: " + winners.get());
    }
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);
    private volatile Vehicle vehicle;

    ParkingSpot(String spotId, SpotType type) {
        this.spotId = spotId;
        this.type = type;
    }

    // the single atomic point of contention: compare-and-set wins or loses cleanly
    public boolean tryOccupy(Vehicle v) {
        if (occupied.compareAndSet(false, true)) {
            this.vehicle = v;
            return true;    // this gate won the spot
        }
        return false;       // another gate got here first
    }
    public void vacate() {
        this.vehicle = null;
        occupied.set(false);
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}

    // the single atomic point of contention: compare-and-set wins or loses cleanly
    bool tryOccupy(Vehicle* v) {
        bool expected = false;
        if (occupied_.compare_exchange_strong(expected, true)) {
            vehicle_ = v;
            return true;    // this gate won the spot
        }
        return false;       // another gate got here first
    }
    void vacate() {
        vehicle_ = nullptr;
        occupied_.store(false);
    }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
    std::atomic<Vehicle*> vehicle_{nullptr};
};

int main() {
    std::cout << std::boolalpha;
    ParkingSpot spot("F1-C1", SpotType::COMPACT);
    Car a("KA-01-1111");
    Car b("KA-02-2222");
    std::cout << "Gate A claims F1-C1: " << spot.tryOccupy(&a) << "\n";
    std::cout << "Gate B claims F1-C1: " << spot.tryOccupy(&b) << "\n";
    spot.vacate();
    std::cout << "After vacate, gate B claims F1-C1: " << spot.tryOccupy(&b) << "\n";

    ParkingSpot last("F1-C2", SpotType::COMPACT);
    std::atomic<int> winners{0};
    std::vector<std::unique_ptr<Vehicle>> cars;
    for (int i = 0; i < 8; i++) cars.push_back(std::make_unique<Car>("KA-03-" + std::to_string(1000 + i)));
    std::vector<std::thread> gates;
    for (int i = 0; i < 8; i++) {
        Vehicle* car = cars[i].get();
        gates.emplace_back([&last, &winners, car]() {
            if (last.tryOccupy(car)) winners++;
        });
    }
    for (std::thread& gate : gates) gate.join();
    std::cout << "8 gates raced for F1-C2, winners: " << winners.load() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC
from enum import Enum
from typing import List


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._vehicle = None
        self._lock = threading.Lock()

    def try_occupy(self, vehicle: Vehicle) -> bool:
        # the single atomic point of contention: check-and-set under one lock
        with self._lock:
            if self._occupied:
                return False        # another gate got here first
            self._occupied = True
            self._vehicle = vehicle
            return True              # this gate won the spot

    def vacate(self) -> None:
        with self._lock:
            self._vehicle = None
            self._occupied = False


def main() -> None:
    spot = ParkingSpot("F1-C1", SpotType.COMPACT)
    print(f"Gate A claims F1-C1: {str(spot.try_occupy(Car('KA-01-1111'))).lower()}")
    print(f"Gate B claims F1-C1: {str(spot.try_occupy(Car('KA-02-2222'))).lower()}")
    spot.vacate()
    print(f"After vacate, gate B claims F1-C1: {str(spot.try_occupy(Car('KA-02-2222'))).lower()}")

    last = ParkingSpot("F1-C2", SpotType.COMPACT)
    winners = []
    winners_lock = threading.Lock()

    def gate_run(car: Vehicle) -> None:
        if last.try_occupy(car):
            with winners_lock:
                winners.append(car)

    gates = [threading.Thread(target=gate_run, args=(Car(f"KA-03-{1000 + i}"),)) for i in range(8)]
    for gate in gates:
        gate.start()
    for gate in gates:
        gate.join()
    print(f"8 gates raced for F1-C2, winners: {len(winners)}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
	mu       sync.Mutex
	vehicle  Vehicle
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }

func (s *ParkingSpot) TryOccupy(v Vehicle) bool {
	if atomic.CompareAndSwapInt32(&s.occupied, 0, 1) {
		s.mu.Lock()
		s.vehicle = v
		s.mu.Unlock()
		return true
	}
	return false
}

func (s *ParkingSpot) Vacate() {
	s.mu.Lock()
	s.vehicle = nil
	s.mu.Unlock()
	atomic.StoreInt32(&s.occupied, 0)
}

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

func main() {
	spot := NewParkingSpot("F1-C1", SpotCompact)
	fmt.Printf("Gate A claims F1-C1: %t\n", spot.TryOccupy(NewCar("KA-01-1111")))
	fmt.Printf("Gate B claims F1-C1: %t\n", spot.TryOccupy(NewCar("KA-02-2222")))
	spot.Vacate()
	fmt.Printf("After vacate, gate B claims F1-C1: %t\n", spot.TryOccupy(NewCar("KA-02-2222")))

	last := NewParkingSpot("F1-C2", SpotCompact)
	var winners int32
	var gates sync.WaitGroup
	for i := 0; i < 8; i++ {
		car := NewCar(fmt.Sprintf("KA-03-%d", 1000+i))
		gates.Add(1)
		go func() {
			defer gates.Done()
			if last.TryOccupy(car) {
				atomic.AddInt32(&winners, 1)
			}
		}()
	}
	gates.Wait()
	fmt.Printf("8 gates raced for F1-C2, winners: %d\n", atomic.LoadInt32(&winners))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class Program
{
    static string Flag(bool value) { return value ? "true" : "false"; }

    static void Main(string[] args)
    {
        ParkingSpot spot = new ParkingSpot("F1-C1", SpotType.COMPACT);
        Console.WriteLine("Gate A claims F1-C1: " + Flag(spot.TryOccupy(new Car("KA-01-1111"))));
        Console.WriteLine("Gate B claims F1-C1: " + Flag(spot.TryOccupy(new Car("KA-02-2222"))));
        spot.Vacate();
        Console.WriteLine("After vacate, gate B claims F1-C1: " + Flag(spot.TryOccupy(new Car("KA-02-2222"))));

        ParkingSpot last = new ParkingSpot("F1-C2", SpotType.COMPACT);
        int winners = 0;
        List<Thread> gates = new List<Thread>();
        for (int i = 0; i < 8; i++)
        {
            Vehicle car = new Car("KA-03-" + (1000 + i));
            Thread gate = new Thread(() =>
            {
                if (last.TryOccupy(car)) Interlocked.Increment(ref winners);
            });
            gates.Add(gate);
            gate.Start();
        }
        foreach (Thread gate in gates) gate.Join();
        Console.WriteLine("8 gates raced for F1-C2, winners: " + winners);
    }
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;
    private volatile Vehicle vehicle;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public bool TryOccupy(Vehicle v)
    {
        if (Interlocked.CompareExchange(ref occupied, 1, 0) == 0)
        {
            vehicle = v;
            return true;
        }
        return false;
    }

    public void Vacate()
    {
        vehicle = null;
        Interlocked.Exchange(ref occupied, 0);
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

```

### 16.3 Thread safety mechanisms

- **Compare and set on the spot occupied flag:** lock free and contention friendly
- Concurrent free lists per spot type, so allocation pops a candidate and confirms with tryOccupy
- LongAdder or atomic counters per type for availability, updated beside the spot operations
- The active tickets map is a ConcurrentHashMap keyed by ticket id

> Lock the smallest thing that must be exclusive: one spot, not one floor, and never the whole lot.

---

## 17. Extensibility Discussion

![](../images/parking-lot/1783108353253-962084454.png)

- **New vehicle or spot type:** a new enum constant and its compatibility row; allocation adapts automatically
- **New pricing rules:** a new PricingStrategy, day caps, weekend rates, or per floor premiums, swapped in without touching the lot
- **New allocation policy:** a new SpotAllocationStrategy, for example spread load across floors or fill top floors first
- **Reservations:** a ReservationService that pre claims spots through the same tryOccupy contract
- **EV charging:** a CHARGING spot type plus a pricing decorator that adds energy cost
- **Subscriptions and passes:** a pricing strategy that returns zero for valid passes

### 17.1 Future enhancements

- License plate recognition replacing paper tickets, keyed by plate instead of ticket id
- A mobile app showing live availability from the same counters
- Dynamic pricing by occupancy, just another PricingStrategy reading the counters

---

## 18. SOLID Principles Applied

![](../images/parking-lot/1783108354992-486756406.png)

- **Single Responsibility:** spots guard occupancy, floors organise spots, tickets record facts, strategies decide policy, and the lot only coordinates
- **Open Closed:** pricing, allocation, payments, and vehicle types all extend by adding classes or constants; the entry and exit flows never change
- **Liskov Substitution:** any Vehicle subclass parks through the same flow; any strategy implementation drops in without the lot noticing
- **Interface Segregation:** three small policy interfaces with one or two methods each; gates see only the lot facade
- **Dependency Inversion:** the lot depends on SpotAllocationStrategy, PricingStrategy, and PaymentStrategy abstractions, with concretes injected at construction

---

## 19. Edge Cases

![](../images/parking-lot/1783108356705-457268715.png)

- **Lot completely full:** entry rejected before any state changes; FULL display driven by counters
- The last spot claimed simultaneously from two gates: compare and set lets exactly one win; the loser re-runs allocation
- **Exit within the first minutes:** pricing rounds up to one hour, or applies a grace period if the policy says so
- **Clock skew between entry and exit:** one clock source and monotonic timestamps prevent negative durations
- **Vehicle stays for days:** duration based pricing with a day cap policy handles long stays
- A car takes a large spot when compact is full, then a truck arrives: acceptable under the upgrade policy; a stricter reserve policy is a strategy swap
- **Duplicate exit scans:** the ticket closes on the first settle and the second scan is rejected
- **Spot marked out of service:** removed from the free list, invisible to allocation, restored by admin

---

## 20. Complexity Analysis

The parts below take this one piece at a time, beginning with **Time complexity**.

### 20.1 Time complexity

- parkVehicle: O(1) expected, popping from a per type free list and one compare and set, worst case O(F) over F floors when falling back across floors
- unparkVehicle: O(1), a hash lookup of the ticket, constant time pricing, and a spot flag flip
- getAvailability: O(1), reading maintained counters
- addFloor: O(S) to index the new floor spots into the free lists, done once

### 20.2 Space complexity

- O(S) for S spots across all floors, each a small object
- O(A) for A active tickets, bounded by S
- O(1) additional per operation; nothing grows with historical traffic in memory

---

## 21. Database Design

A production lot persists spots, tickets, and payments so state survives restarts and audits are possible.

![](../images/parking-lot/1783106557186-411756415.png)

- **VEHICLE:** known plates and their types, filled on first visit
- **SPOT:** the physical layout with floor, type, and live occupancy
- **TICKET:** one row per stay with entry time and status open or closed
- **PAYMENT:** settlement rows referencing the ticket, with method and status

### 21.1 Indexes

- TICKET(status, entry_time) to list open stays and find overstays fast
- TICKET(plate_number) for lost ticket recovery by plate
- SPOT(spot_type, occupied) to rebuild free lists on startup
- PAYMENT(ticket_id) for settlement lookups and reconciliation

Exit is a transaction: close the ticket, insert the payment, and free the spot in one unit, so a crash can never charge without freeing or free without charging.

---

## 22. Improvements & Follow-Up Questions

The parts below take this one piece at a time, beginning with **Possible optimizations**.

### 22.1 Possible optimizations

- Keep per floor free lists sorted by distance from the gate to genuinely give the nearest spot
- Batch counter reads for display boards to avoid hot atomic reads on large fleets
- Shard free lists per gate to reduce contention at rush hour, rebalancing occasionally

### 22.2 Interview follow up discussions

- How would you add reservations? Pre claim via the same atomic tryOccupy under a hold with expiry
- How would valet or multi lot support change the model? A LotManager above multiple ParkingLot facades
- What changes for license plate recognition? The ticket becomes a stay record keyed by plate; flows stay identical

### 22.3 Distributed considerations

- Many lots report to a central service for citywide availability; each lot remains autonomous on its gates
- Ticket ids become globally unique with a lot prefix; payments reconcile centrally and idempotently
- The on premise design keeps working offline and syncs when the link returns

---

## 23. Complete Code Implementation

The full Java implementation in dependency order: enums, vehicles, spots and floors, strategies, tickets, and the lot facade with a runnable demo.

### 23.1 Enums and the vehicle hierarchy

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        Vehicle v = VehicleFactory.create(VehicleType.CAR, "KA-01-1234");
        System.out.println(v.getPlate() + " is a " + v.getType());
        for (SpotType t : SpotType.compatible(v.getType())) System.out.println("fits: " + t);
        Vehicle bike = VehicleFactory.create(VehicleType.BIKE, "KA-04-0001");
        System.out.println(bike.getPlate() + " is a " + bike.getType() + " and fits " + SpotType.compatible(bike.getType()).length + " spot types");
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

// Factory Method: gates construct vehicles from hardware input
class VehicleFactory {
    public static Vehicle create(VehicleType type, String plate) {
        switch (type) {
            case BIKE:  return new Bike(plate);
            case CAR:   return new Car(plate);
            case TRUCK: return new Truck(plate);
            default:    throw new IllegalArgumentException("unknown type " + type);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

// Factory Method: gates construct vehicles from hardware input
class VehicleFactory {
public:
    static std::unique_ptr<Vehicle> create(VehicleType type, const std::string& plate) {
        switch (type) {
            case VehicleType::BIKE:  return std::make_unique<Bike>(plate);
            case VehicleType::CAR:   return std::make_unique<Car>(plate);
            case VehicleType::TRUCK: return std::make_unique<Truck>(plate);
        }
        throw std::invalid_argument("unknown type " + name(type));
    }
};

int main() {
    auto v = VehicleFactory::create(VehicleType::CAR, "KA-01-1234");
    std::cout << v->getPlate() << " is a " << name(v->getType()) << "\n";
    for (SpotType t : compatible(v->getType())) std::cout << "fits: " << name(t) << "\n";
    auto bike = VehicleFactory::create(VehicleType::BIKE, "KA-04-0001");
    std::cout << bike->getPlate() << " is a " << name(bike->getType()) << " and fits "
              << compatible(bike->getType()).size() << " spot types\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

from abc import ABC
from enum import Enum
from typing import List


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class VehicleFactory:
    # Factory Method: gates construct vehicles from hardware input
    @staticmethod
    def create(vehicle_type: VehicleType, plate: str) -> Vehicle:
        if vehicle_type == VehicleType.BIKE: return Bike(plate)
        if vehicle_type == VehicleType.CAR: return Car(plate)
        if vehicle_type == VehicleType.TRUCK: return Truck(plate)
        raise ValueError(f"unknown type {vehicle_type}")


def main() -> None:
    v = VehicleFactory.create(VehicleType.CAR, "KA-01-1234")
    print(f"{v.get_plate()} is a {v.get_type().name}")
    for t in SpotType.compatible(v.get_type()):
        print(f"fits: {t.name}")
    bike = VehicleFactory.create(VehicleType.BIKE, "KA-04-0001")
    print(f"{bike.get_plate()} is a {bike.get_type().name} and fits {len(SpotType.compatible(bike.get_type()))} spot types")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import "fmt"

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

type VehicleFactory struct{}

func (VehicleFactory) Create(t VehicleType, plate string) (Vehicle, error) {
	switch t {
	case VehicleBike:
		return NewBike(plate), nil
	case VehicleCar:
		return NewCar(plate), nil
	case VehicleTruck:
		return NewTruck(plate), nil
	}
	return nil, fmt.Errorf("unknown type %d", int(t))
}

func main() {
	factory := VehicleFactory{}
	v, _ := factory.Create(VehicleCar, "KA-01-1234")
	fmt.Printf("%s is a %s\n", v.GetPlate(), v.GetType())
	for _, t := range Compatible(v.GetType()) {
		fmt.Printf("fits: %s\n", t)
	}
	bike, _ := factory.Create(VehicleBike, "KA-04-0001")
	fmt.Printf("%s is a %s and fits %d spot types\n", bike.GetPlate(), bike.GetType(), len(Compatible(bike.GetType())))
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Vehicle v = VehicleFactory.Create(VehicleType.CAR, "KA-01-1234");
        Console.WriteLine(v.Plate + " is a " + v.Type);
        foreach (SpotType t in SpotTypes.Compatible(v.Type)) Console.WriteLine("fits: " + t);
        Vehicle bike = VehicleFactory.Create(VehicleType.BIKE, "KA-04-0001");
        Console.WriteLine(bike.Plate + " is a " + bike.Type + " and fits " + SpotTypes.Compatible(bike.Type).Length + " spot types");
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

static class VehicleFactory
{
    public static Vehicle Create(VehicleType type, string plate)
    {
        switch (type)
        {
            case VehicleType.BIKE: return new Bike(plate);
            case VehicleType.CAR: return new Car(plate);
            case VehicleType.TRUCK: return new Truck(plate);
            default: throw new ArgumentException("unknown type " + type);
        }
    }
}

```

### 23.2 ParkingSpot and ParkingFloor

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingFloor floor = new ParkingFloor(1);
        floor.addSpot(new ParkingSpot("F1-C1", SpotType.COMPACT));
        floor.addSpot(new ParkingSpot("F1-L1", SpotType.LARGE));

        ParkingSpot first = floor.findAndClaim(VehicleType.CAR, new Car("KA-01-1234"));
        System.out.println("Car claimed: " + first.getId());
        ParkingSpot second = floor.findAndClaim(VehicleType.CAR, new Car("KA-02-5678"));
        System.out.println("Next car claimed: " + second.getId());
        ParkingSpot third = floor.findAndClaim(VehicleType.TRUCK, new Truck("KA-03-9999"));
        System.out.println("Truck claimed: " + (third == null ? "none, floor full" : third.getId()));

        floor.release(first);
        System.out.println("Released " + first.getId() + " back to floor " + floor.getFloorNumber());
        ParkingSpot again = floor.findAndClaim(VehicleType.BIKE, new Bike("KA-04-0001"));
        System.out.println("Bike claimed: " + again.getId());
    }
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);
    private volatile Vehicle vehicle;

    public ParkingSpot(String spotId, SpotType type) {
        this.spotId = spotId; this.type = type;
    }
    public String getId() { return spotId; }
    public SpotType getType() { return type; }

    public boolean tryOccupy(Vehicle v) {          // atomic claim
        if (occupied.compareAndSet(false, true)) {
            this.vehicle = v;
            return true;
        }
        return false;
    }
    public void vacate() {
        this.vehicle = null;
        occupied.set(false);
    }
}

class ParkingFloor {
    private final int floorNumber;
    private final Map<SpotType, Queue<ParkingSpot>> freeSpots = new EnumMap<>(SpotType.class);

    public ParkingFloor(int floorNumber) {
        this.floorNumber = floorNumber;
        for (SpotType t : SpotType.values())
            freeSpots.put(t, new ConcurrentLinkedQueue<>());
    }
    public void addSpot(ParkingSpot spot) { freeSpots.get(spot.getType()).add(spot); }

    // pop candidates until one is atomically claimed
    public ParkingSpot findAndClaim(VehicleType vType, Vehicle v) {
        for (SpotType sType : SpotType.compatible(vType)) {
            Queue<ParkingSpot> queue = freeSpots.get(sType);
            ParkingSpot spot;
            while ((spot = queue.poll()) != null) {
                if (spot.tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return null;                                  // floor full for this type
    }
    public void release(ParkingSpot spot) {
        spot.vacate();
        freeSpots.get(spot.getType()).add(spot);      // back on the free list
    }
    public int getFloorNumber() { return floorNumber; }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

```

**cpp**

```cpp
#include <atomic>
#include <deque>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}

    const std::string& getId() const { return spotId_; }
    SpotType getType() const { return type_; }

    bool tryOccupy(Vehicle* v) {                 // atomic claim
        bool expected = false;
        if (occupied_.compare_exchange_strong(expected, true)) {
            vehicle_ = v;
            return true;
        }
        return false;
    }
    void vacate() {
        vehicle_ = nullptr;
        occupied_.store(false);
    }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
    std::atomic<Vehicle*> vehicle_{nullptr};
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {
        freeSpots_[SpotType::SMALL];
        freeSpots_[SpotType::COMPACT];
        freeSpots_[SpotType::LARGE];
    }

    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);
    }

    // pop candidates until one is atomically claimed
    ParkingSpot* findAndClaim(VehicleType vType, Vehicle* v) {
        for (SpotType sType : compatible(vType)) {
            ParkingSpot* spot;
            while ((spot = poll(sType)) != nullptr) {
                if (spot->tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return nullptr;                                // floor full for this type
    }
    void release(ParkingSpot* spot) {
        spot->vacate();
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);   // back on the free list
    }
    int getFloorNumber() const { return floorNumber_; }

private:
    ParkingSpot* poll(SpotType type) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto& queue = freeSpots_[type];
        if (queue.empty()) return nullptr;
        ParkingSpot* spot = queue.front();
        queue.pop_front();
        return spot;
    }

    int floorNumber_;
    std::map<SpotType, std::deque<ParkingSpot*>> freeSpots_;
    std::mutex mutex_;
};

int main() {
    ParkingFloor floor(1);
    ParkingSpot c1("F1-C1", SpotType::COMPACT);
    ParkingSpot l1("F1-L1", SpotType::LARGE);
    floor.addSpot(&c1);
    floor.addSpot(&l1);

    Car car1("KA-01-1234");
    ParkingSpot* first = floor.findAndClaim(VehicleType::CAR, &car1);
    std::cout << "Car claimed: " << first->getId() << "\n";
    Car car2("KA-02-5678");
    ParkingSpot* second = floor.findAndClaim(VehicleType::CAR, &car2);
    std::cout << "Next car claimed: " << second->getId() << "\n";
    Truck truck("KA-03-9999");
    ParkingSpot* third = floor.findAndClaim(VehicleType::TRUCK, &truck);
    std::cout << "Truck claimed: " << (third == nullptr ? std::string("none, floor full") : third->getId()) << "\n";

    floor.release(first);
    std::cout << "Released " << first->getId() << " back to floor " << floor.getFloorNumber() << "\n";
    Bike bike("KA-04-0001");
    ParkingSpot* again = floor.findAndClaim(VehicleType::BIKE, &bike);
    std::cout << "Bike claimed: " << again->getId() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC
from collections import deque
from enum import Enum
from typing import Dict, List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._vehicle: Optional[Vehicle] = None
        self._lock = threading.Lock()

    def get_id(self) -> str: return self._spot_id
    def get_type(self) -> SpotType: return self._type

    def try_occupy(self, vehicle: Vehicle) -> bool:     # atomic claim
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            self._vehicle = vehicle
            return True

    def vacate(self) -> None:
        with self._lock:
            self._vehicle = None
            self._occupied = False


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._free_spots: Dict[SpotType, deque] = {t: deque() for t in SpotType}

    def add_spot(self, spot: ParkingSpot) -> None:
        self._free_spots[spot.get_type()].append(spot)

    def find_and_claim(self, vehicle_type: VehicleType, vehicle: Vehicle) -> Optional[ParkingSpot]:
        # pop candidates until one is atomically claimed
        for spot_type in SpotType.compatible(vehicle_type):
            queue = self._free_spots[spot_type]
            while queue:
                spot = queue.popleft()
                if spot.try_occupy(vehicle):
                    return spot      # claimed, done
                # lost the race for this spot; keep trying others
        return None                  # floor full for this type

    def release(self, spot: ParkingSpot) -> None:
        spot.vacate()
        self._free_spots[spot.get_type()].append(spot)  # back on the free list

    def get_floor_number(self) -> int: return self._floor_number


def main() -> None:
    floor = ParkingFloor(1)
    floor.add_spot(ParkingSpot("F1-C1", SpotType.COMPACT))
    floor.add_spot(ParkingSpot("F1-L1", SpotType.LARGE))

    first = floor.find_and_claim(VehicleType.CAR, Car("KA-01-1234"))
    print(f"Car claimed: {first.get_id()}")
    second = floor.find_and_claim(VehicleType.CAR, Car("KA-02-5678"))
    print(f"Next car claimed: {second.get_id()}")
    third = floor.find_and_claim(VehicleType.TRUCK, Truck("KA-03-9999"))
    print(f"Truck claimed: {'none, floor full' if third is None else third.get_id()}")

    floor.release(first)
    print(f"Released {first.get_id()} back to floor {floor.get_floor_number()}")
    again = floor.find_and_claim(VehicleType.BIKE, Bike("KA-04-0001"))
    print(f"Bike claimed: {again.get_id()}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
	mu       sync.Mutex
	vehicle  Vehicle
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }

func (s *ParkingSpot) TryOccupy(v Vehicle) bool {
	if atomic.CompareAndSwapInt32(&s.occupied, 0, 1) {
		s.mu.Lock()
		s.vehicle = v
		s.mu.Unlock()
		return true
	}
	return false
}

func (s *ParkingSpot) Vacate() {
	s.mu.Lock()
	s.vehicle = nil
	s.mu.Unlock()
	atomic.StoreInt32(&s.occupied, 0)
}

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	freeSpots   map[SpotType][]*ParkingSpot
}

func NewParkingFloor(floorNumber int) *ParkingFloor {
	f := &ParkingFloor{floorNumber: floorNumber, freeSpots: map[SpotType][]*ParkingSpot{}}
	for _, t := range AllSpotTypes {
		f.freeSpots[t] = nil
	}
	return f
}

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.freeSpots[spot.GetType()] = append(f.freeSpots[spot.GetType()], spot)
}

func (f *ParkingFloor) poll(t SpotType) *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	queue := f.freeSpots[t]
	if len(queue) == 0 {
		return nil
	}
	f.freeSpots[t] = queue[1:]
	return queue[0]
}

func (f *ParkingFloor) FindAndClaim(vType VehicleType, v Vehicle) *ParkingSpot {
	for _, sType := range Compatible(vType) {
		for spot := f.poll(sType); spot != nil; spot = f.poll(sType) {
			if spot.TryOccupy(v) {
				return spot
			}
		}
	}
	return nil
}

func (f *ParkingFloor) Release(spot *ParkingSpot) {
	spot.Vacate()
	f.AddSpot(spot)
}

func (f *ParkingFloor) GetFloorNumber() int { return f.floorNumber }

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

func main() {
	floor := NewParkingFloor(1)
	floor.AddSpot(NewParkingSpot("F1-C1", SpotCompact))
	floor.AddSpot(NewParkingSpot("F1-L1", SpotLarge))

	first := floor.FindAndClaim(VehicleCar, NewCar("KA-01-1234"))
	fmt.Println("Car claimed: " + first.GetID())
	second := floor.FindAndClaim(VehicleCar, NewCar("KA-02-5678"))
	fmt.Println("Next car claimed: " + second.GetID())
	third := floor.FindAndClaim(VehicleTruck, NewTruck("KA-03-9999"))
	if third == nil {
		fmt.Println("Truck claimed: none, floor full")
	} else {
		fmt.Println("Truck claimed: " + third.GetID())
	}

	floor.Release(first)
	fmt.Printf("Released %s back to floor %d\n", first.GetID(), floor.GetFloorNumber())
	again := floor.FindAndClaim(VehicleBike, NewBike("KA-04-0001"))
	fmt.Println("Bike claimed: " + again.GetID())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ParkingFloor floor = new ParkingFloor(1);
        floor.AddSpot(new ParkingSpot("F1-C1", SpotType.COMPACT));
        floor.AddSpot(new ParkingSpot("F1-L1", SpotType.LARGE));

        ParkingSpot first = floor.FindAndClaim(VehicleType.CAR, new Car("KA-01-1234"));
        Console.WriteLine("Car claimed: " + first.Id);
        ParkingSpot second = floor.FindAndClaim(VehicleType.CAR, new Car("KA-02-5678"));
        Console.WriteLine("Next car claimed: " + second.Id);
        ParkingSpot third = floor.FindAndClaim(VehicleType.TRUCK, new Truck("KA-03-9999"));
        Console.WriteLine("Truck claimed: " + (third == null ? "none, floor full" : third.Id));

        floor.Release(first);
        Console.WriteLine("Released " + first.Id + " back to floor " + floor.FloorNumber);
        ParkingSpot again = floor.FindAndClaim(VehicleType.BIKE, new Bike("KA-04-0001"));
        Console.WriteLine("Bike claimed: " + again.Id);
    }
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;
    private volatile Vehicle vehicle;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public string Id { get { return spotId; } }
    public SpotType Type { get { return type; } }

    public bool TryOccupy(Vehicle v)
    {
        if (Interlocked.CompareExchange(ref occupied, 1, 0) == 0)
        {
            vehicle = v;
            return true;
        }
        return false;
    }

    public void Vacate()
    {
        vehicle = null;
        Interlocked.Exchange(ref occupied, 0);
    }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly Dictionary<SpotType, ConcurrentQueue<ParkingSpot>> freeSpots = new Dictionary<SpotType, ConcurrentQueue<ParkingSpot>>();

    public ParkingFloor(int floorNumber)
    {
        this.floorNumber = floorNumber;
        foreach (SpotType t in SpotTypes.All)
            freeSpots[t] = new ConcurrentQueue<ParkingSpot>();
    }

    public void AddSpot(ParkingSpot spot) { freeSpots[spot.Type].Enqueue(spot); }

    public ParkingSpot FindAndClaim(VehicleType vType, Vehicle v)
    {
        foreach (SpotType sType in SpotTypes.Compatible(vType))
        {
            ConcurrentQueue<ParkingSpot> queue = freeSpots[sType];
            ParkingSpot spot;
            while (queue.TryDequeue(out spot))
            {
                if (spot.TryOccupy(v)) return spot;
            }
        }
        return null;
    }

    public void Release(ParkingSpot spot)
    {
        spot.Vacate();
        freeSpots[spot.Type].Enqueue(spot);
    }

    public int FloorNumber { get { return floorNumber; } }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

```

### 23.3 Strategies

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingFloor f1 = new ParkingFloor(1);
        f1.addSpot(new ParkingSpot("F1-L1", SpotType.LARGE));
        ParkingFloor f2 = new ParkingFloor(2);
        f2.addSpot(new ParkingSpot("F2-C1", SpotType.COMPACT));
        List<ParkingFloor> floors = Arrays.asList(f1, f2);

        SpotAllocationStrategy allocator = new NearestFirstStrategy();
        Vehicle car = new Car("KA-01-1234");
        ParkingSpot spot = allocator.findAndClaim(floors, car);
        System.out.println("Nearest spot for the car: " + spot.getId());
        ParkingSpot next = allocator.findAndClaim(floors, new Car("KA-02-5678"));
        System.out.println("Next car goes to: " + next.getId());
        ParkingSpot none = allocator.findAndClaim(floors, new Truck("KA-03-9999"));
        System.out.println("Truck gets: " + (none == null ? "nothing, lot full" : none.getId()));

        Instant exit = Instant.now();
        Ticket ticket = new Ticket("T-1001", car, spot, exit.minusSeconds(3660));
        PricingStrategy pricing = new HourlyPricing();
        int fee = pricing.calculate(ticket, exit);
        System.out.println("Fee for 61 minutes: " + fee + " cents");

        PaymentStrategy cash = new CashPayment();
        System.out.println("Cash paid: " + cash.pay(fee));
        PaymentStrategy card = new CardPayment("tok_123");
        System.out.println("Card paid: " + card.pay(fee));
    }
}

class NearestFirstStrategy implements SpotAllocationStrategy {
    public ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle v) {
        for (ParkingFloor floor : floors) {           // floors in gate-proximity order
            ParkingSpot spot = floor.findAndClaim(v.getType(), v);
            if (spot != null) return spot;
        }
        return null;                                  // whole lot full for this type
    }
}

class HourlyPricing implements PricingStrategy {
    private static final Map<VehicleType, Integer> RATE = Map.of(
        VehicleType.BIKE, 100,     // cents per hour
        VehicleType.CAR, 200,
        VehicleType.TRUCK, 400
    );
    public int calculate(Ticket ticket, Instant exitTime) {
        long minutes = Duration.between(ticket.getEntryTime(), exitTime).toMinutes();
        long hours = Math.max(1, (minutes + 59) / 60);        // round up, minimum 1
        return (int) hours * RATE.get(ticket.getVehicleType());
    }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }    // collected at the booth
}
class CardPayment implements PaymentStrategy {
    private final String cardToken;
    public CardPayment(String cardToken) { this.cardToken = cardToken; }
    public boolean pay(int amountInCents) {
        return CardGateway.charge(cardToken, amountInCents);
    }
}

class CardGateway {
    static boolean charge(String cardToken, int amountInCents) {
        return cardToken != null && amountInCents > 0;
    }
}

interface SpotAllocationStrategy {
    // returns a claimed spot, or null when the lot is full for this type
    ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy {
    int calculate(Ticket ticket, Instant exitTime);   // fee in cents
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);
    private volatile Vehicle vehicle;

    public ParkingSpot(String spotId, SpotType type) {
        this.spotId = spotId; this.type = type;
    }
    public String getId() { return spotId; }
    public SpotType getType() { return type; }

    public boolean tryOccupy(Vehicle v) {          // atomic claim
        if (occupied.compareAndSet(false, true)) {
            this.vehicle = v;
            return true;
        }
        return false;
    }
    public void vacate() {
        this.vehicle = null;
        occupied.set(false);
    }
}

class ParkingFloor {
    private final int floorNumber;
    private final Map<SpotType, Queue<ParkingSpot>> freeSpots = new EnumMap<>(SpotType.class);

    public ParkingFloor(int floorNumber) {
        this.floorNumber = floorNumber;
        for (SpotType t : SpotType.values())
            freeSpots.put(t, new ConcurrentLinkedQueue<>());
    }
    public void addSpot(ParkingSpot spot) { freeSpots.get(spot.getType()).add(spot); }

    // pop candidates until one is atomically claimed
    public ParkingSpot findAndClaim(VehicleType vType, Vehicle v) {
        for (SpotType sType : SpotType.compatible(vType)) {
            Queue<ParkingSpot> queue = freeSpots.get(sType);
            ParkingSpot spot;
            while ((spot = queue.poll()) != null) {
                if (spot.tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return null;                                  // floor full for this type
    }
    public void release(ParkingSpot spot) {
        spot.vacate();
        freeSpots.get(spot.getType()).add(spot);      // back on the free list
    }
    public int getFloorNumber() { return floorNumber; }
}

final class Ticket {
    private final String ticketId;
    private final String plateNumber;
    private final VehicleType vehicleType;
    private final String spotId;
    private final Instant entryTime;

    public Ticket(String ticketId, Vehicle v, ParkingSpot spot, Instant entryTime) {
        this.ticketId = ticketId;
        this.plateNumber = v.getPlate();
        this.vehicleType = v.getType();
        this.spotId = spot.getId();
        this.entryTime = entryTime;
    }
    public String getId() { return ticketId; }
    public VehicleType getVehicleType() { return vehicleType; }
    public String getSpotId() { return spotId; }
    public Instant getEntryTime() { return entryTime; }
}

final class Receipt {
    private final String ticketId;
    private final int amountInCents;
    private final Instant exitTime;
    public Receipt(String ticketId, int amountInCents, Instant exitTime) {
        this.ticketId = ticketId; this.amountInCents = amountInCents; this.exitTime = exitTime;
    }
    public int getAmount() { return amountInCents; }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

```

**cpp**

```cpp
#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}

    const std::string& getId() const { return spotId_; }
    SpotType getType() const { return type_; }

    bool tryOccupy(Vehicle* v) {                 // atomic claim
        bool expected = false;
        if (occupied_.compare_exchange_strong(expected, true)) {
            vehicle_ = v;
            return true;
        }
        return false;
    }
    void vacate() {
        vehicle_ = nullptr;
        occupied_.store(false);
    }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
    std::atomic<Vehicle*> vehicle_{nullptr};
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {
        freeSpots_[SpotType::SMALL];
        freeSpots_[SpotType::COMPACT];
        freeSpots_[SpotType::LARGE];
    }

    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);
    }

    // pop candidates until one is atomically claimed
    ParkingSpot* findAndClaim(VehicleType vType, Vehicle* v) {
        for (SpotType sType : compatible(vType)) {
            ParkingSpot* spot;
            while ((spot = poll(sType)) != nullptr) {
                if (spot->tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return nullptr;                                // floor full for this type
    }
    void release(ParkingSpot* spot) {
        spot->vacate();
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);   // back on the free list
    }
    int getFloorNumber() const { return floorNumber_; }

private:
    ParkingSpot* poll(SpotType type) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto& queue = freeSpots_[type];
        if (queue.empty()) return nullptr;
        ParkingSpot* spot = queue.front();
        queue.pop_front();
        return spot;
    }

    int floorNumber_;
    std::map<SpotType, std::deque<ParkingSpot*>> freeSpots_;
    std::mutex mutex_;
};

class Ticket;

struct SpotAllocationStrategy {
    // returns a claimed spot, or nullptr when the lot is full for this type
    virtual ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* vehicle) = 0;
    virtual ~SpotAllocationStrategy() = default;
};

struct PricingStrategy {
    virtual int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) = 0; // fee in cents
    virtual ~PricingStrategy() = default;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class Ticket {
public:
    Ticket(std::string ticketId, Vehicle* v, ParkingSpot* spot, std::chrono::system_clock::time_point entryTime)
        : ticketId_(std::move(ticketId)), plateNumber_(v->getPlate()), vehicleType_(v->getType()),
          spotId_(spot->getId()), entryTime_(entryTime) {}

    const std::string& getId() const { return ticketId_; }
    VehicleType getVehicleType() const { return vehicleType_; }
    const std::string& getSpotId() const { return spotId_; }
    std::chrono::system_clock::time_point getEntryTime() const { return entryTime_; }

private:
    std::string ticketId_;
    std::string plateNumber_;
    VehicleType vehicleType_;
    std::string spotId_;
    std::chrono::system_clock::time_point entryTime_;
};

class Receipt {
public:
    Receipt(std::string ticketId, int amountInCents, std::chrono::system_clock::time_point exitTime)
        : ticketId_(std::move(ticketId)), amountInCents_(amountInCents), exitTime_(exitTime) {}
    int getAmount() const { return amountInCents_; }

private:
    std::string ticketId_;
    int amountInCents_;
    std::chrono::system_clock::time_point exitTime_;
};

class CardGateway {
public:
    static bool charge(const std::string& cardToken, int amountInCents) {
        return !cardToken.empty() && amountInCents > 0;
    }
};

class NearestFirstStrategy : public SpotAllocationStrategy {
public:
    ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* v) override {
        for (ParkingFloor* floor : floors) {           // floors in gate-proximity order
            ParkingSpot* spot = floor->findAndClaim(v->getType(), v);
            if (spot != nullptr) return spot;
        }
        return nullptr;                                // whole lot full for this type
    }
};

class HourlyPricing : public PricingStrategy {
public:
    int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) override {
        long minutes = static_cast<long>(std::chrono::duration_cast<std::chrono::minutes>(exitTime - ticket.getEntryTime()).count());
        long hours = std::max<long>(1, (minutes + 59) / 60);   // round up, minimum 1
        return static_cast<int>(hours) * rateFor(ticket.getVehicleType());
    }

private:
    static int rateFor(VehicleType t) {                       // cents per hour
        switch (t) {
            case VehicleType::BIKE:  return 100;
            case VehicleType::CAR:   return 200;
            case VehicleType::TRUCK: return 400;
        }
        return 0;
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amountInCents) override { return true; }     // collected at the booth
};

class CardPayment : public PaymentStrategy {
public:
    explicit CardPayment(std::string cardToken) : cardToken_(std::move(cardToken)) {}
    bool pay(int amountInCents) override { return CardGateway::charge(cardToken_, amountInCents); }

private:
    std::string cardToken_;
};

int main() {
    std::cout << std::boolalpha;
    ParkingFloor f1(1);
    ParkingSpot l1("F1-L1", SpotType::LARGE);
    f1.addSpot(&l1);
    ParkingFloor f2(2);
    ParkingSpot c1("F2-C1", SpotType::COMPACT);
    f2.addSpot(&c1);
    std::vector<ParkingFloor*> floors = { &f1, &f2 };

    NearestFirstStrategy nearest;
    SpotAllocationStrategy& allocator = nearest;
    Car car("KA-01-1234");
    ParkingSpot* spot = allocator.findAndClaim(floors, &car);
    std::cout << "Nearest spot for the car: " << spot->getId() << "\n";
    Car car2("KA-02-5678");
    ParkingSpot* next = allocator.findAndClaim(floors, &car2);
    std::cout << "Next car goes to: " << next->getId() << "\n";
    Truck truck("KA-03-9999");
    ParkingSpot* none = allocator.findAndClaim(floors, &truck);
    std::cout << "Truck gets: " << (none == nullptr ? std::string("nothing, lot full") : none->getId()) << "\n";

    auto exitTime = std::chrono::system_clock::now();
    Ticket ticket("T-1001", &car, spot, exitTime - std::chrono::seconds(3660));
    HourlyPricing hourly;
    PricingStrategy& pricing = hourly;
    int fee = pricing.calculate(ticket, exitTime);
    std::cout << "Fee for 61 minutes: " << fee << " cents\n";

    CashPayment cash;
    std::cout << "Cash paid: " << cash.pay(fee) << "\n";
    CardPayment card("tok_123");
    std::cout << "Card paid: " << card.pay(fee) << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC, abstractmethod
from collections import deque
from datetime import datetime, timedelta
from enum import Enum
from typing import Dict, List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._vehicle: Optional[Vehicle] = None
        self._lock = threading.Lock()

    def get_id(self) -> str: return self._spot_id
    def get_type(self) -> SpotType: return self._type

    def try_occupy(self, vehicle: Vehicle) -> bool:     # atomic claim
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            self._vehicle = vehicle
            return True

    def vacate(self) -> None:
        with self._lock:
            self._vehicle = None
            self._occupied = False


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._free_spots: Dict[SpotType, deque] = {t: deque() for t in SpotType}

    def add_spot(self, spot: ParkingSpot) -> None:
        self._free_spots[spot.get_type()].append(spot)

    def find_and_claim(self, vehicle_type: VehicleType, vehicle: Vehicle) -> Optional[ParkingSpot]:
        # pop candidates until one is atomically claimed
        for spot_type in SpotType.compatible(vehicle_type):
            queue = self._free_spots[spot_type]
            while queue:
                spot = queue.popleft()
                if spot.try_occupy(vehicle):
                    return spot      # claimed, done
                # lost the race for this spot; keep trying others
        return None                  # floor full for this type

    def release(self, spot: ParkingSpot) -> None:
        spot.vacate()
        self._free_spots[spot.get_type()].append(spot)  # back on the free list

    def get_floor_number(self) -> int: return self._floor_number


class Ticket:
    def __init__(self, ticket_id: str, vehicle: Vehicle, spot: ParkingSpot, entry_time: datetime):
        self._ticket_id = ticket_id
        self._plate_number = vehicle.get_plate()
        self._vehicle_type = vehicle.get_type()
        self._spot_id = spot.get_id()
        self._entry_time = entry_time

    def get_id(self) -> str: return self._ticket_id
    def get_vehicle_type(self) -> VehicleType: return self._vehicle_type
    def get_spot_id(self) -> str: return self._spot_id
    def get_entry_time(self) -> datetime: return self._entry_time


class Receipt:
    def __init__(self, ticket_id: str, amount_in_cents: int, exit_time: datetime):
        self._ticket_id = ticket_id
        self._amount_in_cents = amount_in_cents
        self._exit_time = exit_time

    def get_amount(self) -> int: return self._amount_in_cents


class SpotAllocationStrategy(ABC):
    @abstractmethod
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        ...  # returns a claimed spot, or None when the lot is full for this type


class PricingStrategy(ABC):
    @abstractmethod
    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        ...  # fee in cents


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool:
        ...


class CardGateway:
    @staticmethod
    def charge(card_token: str, amount_in_cents: int) -> bool:
        return card_token is not None and amount_in_cents > 0


class NearestFirstStrategy(SpotAllocationStrategy):
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        for floor in floors:                  # floors in gate-proximity order
            spot = floor.find_and_claim(vehicle.get_type(), vehicle)
            if spot is not None:
                return spot
        return None                           # whole lot full for this type


class HourlyPricing(PricingStrategy):
    _RATE = {VehicleType.BIKE: 100, VehicleType.CAR: 200, VehicleType.TRUCK: 400}  # cents per hour

    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        minutes = int((exit_time - ticket.get_entry_time()).total_seconds() // 60)
        hours = max(1, (minutes + 59) // 60)  # round up, minimum 1
        return hours * HourlyPricing._RATE[ticket.get_vehicle_type()]


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool:
        return True  # collected at the booth


class CardPayment(PaymentStrategy):
    def __init__(self, card_token: str):
        self._card_token = card_token

    def pay(self, amount_in_cents: int) -> bool:
        return CardGateway.charge(self._card_token, amount_in_cents)


def main() -> None:
    f1 = ParkingFloor(1)
    f1.add_spot(ParkingSpot("F1-L1", SpotType.LARGE))
    f2 = ParkingFloor(2)
    f2.add_spot(ParkingSpot("F2-C1", SpotType.COMPACT))
    floors = [f1, f2]

    allocator: SpotAllocationStrategy = NearestFirstStrategy()
    car = Car("KA-01-1234")
    spot = allocator.find_and_claim(floors, car)
    print(f"Nearest spot for the car: {spot.get_id()}")
    nxt = allocator.find_and_claim(floors, Car("KA-02-5678"))
    print(f"Next car goes to: {nxt.get_id()}")
    none = allocator.find_and_claim(floors, Truck("KA-03-9999"))
    print(f"Truck gets: {'nothing, lot full' if none is None else none.get_id()}")

    exit_time = datetime.now()
    ticket = Ticket("T-1001", car, spot, exit_time - timedelta(seconds=3660))
    pricing: PricingStrategy = HourlyPricing()
    fee = pricing.calculate(ticket, exit_time)
    print(f"Fee for 61 minutes: {fee} cents")

    cash: PaymentStrategy = CashPayment()
    print(f"Cash paid: {str(cash.pay(fee)).lower()}")
    card: PaymentStrategy = CardPayment("tok_123")
    print(f"Card paid: {str(card.pay(fee)).lower()}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
	"time"
)

type NearestFirstStrategy struct{}

func (NearestFirstStrategy) FindAndClaim(floors []*ParkingFloor, v Vehicle) *ParkingSpot {
	for _, floor := range floors {
		if spot := floor.FindAndClaim(v.GetType(), v); spot != nil {
			return spot
		}
	}
	return nil
}

type HourlyPricing struct{}

var hourlyRate = map[VehicleType]int{
	VehicleBike:  100,
	VehicleCar:   200,
	VehicleTruck: 400,
}

func (HourlyPricing) Calculate(ticket *Ticket, exitTime time.Time) int {
	minutes := int64(exitTime.Sub(ticket.GetEntryTime()) / time.Minute)
	hours := maxInt64(1, (minutes+59)/60)
	return int(hours) * hourlyRate[ticket.GetVehicleType()]
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

type CardPayment struct {
	cardToken string
}

func NewCardPayment(cardToken string) *CardPayment { return &CardPayment{cardToken: cardToken} }

func (c *CardPayment) Pay(amountInCents int) bool {
	return CardGateway{}.Charge(c.cardToken, amountInCents)
}

type CardGateway struct{}

func (CardGateway) Charge(cardToken string, amountInCents int) bool {
	return cardToken != "" && amountInCents > 0
}

type SpotAllocationStrategy interface {
	FindAndClaim(floors []*ParkingFloor, vehicle Vehicle) *ParkingSpot
}

type PricingStrategy interface {
	Calculate(ticket *Ticket, exitTime time.Time) int
}

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
	mu       sync.Mutex
	vehicle  Vehicle
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }

func (s *ParkingSpot) TryOccupy(v Vehicle) bool {
	if atomic.CompareAndSwapInt32(&s.occupied, 0, 1) {
		s.mu.Lock()
		s.vehicle = v
		s.mu.Unlock()
		return true
	}
	return false
}

func (s *ParkingSpot) Vacate() {
	s.mu.Lock()
	s.vehicle = nil
	s.mu.Unlock()
	atomic.StoreInt32(&s.occupied, 0)
}

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	freeSpots   map[SpotType][]*ParkingSpot
}

func NewParkingFloor(floorNumber int) *ParkingFloor {
	f := &ParkingFloor{floorNumber: floorNumber, freeSpots: map[SpotType][]*ParkingSpot{}}
	for _, t := range AllSpotTypes {
		f.freeSpots[t] = nil
	}
	return f
}

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.freeSpots[spot.GetType()] = append(f.freeSpots[spot.GetType()], spot)
}

func (f *ParkingFloor) poll(t SpotType) *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	queue := f.freeSpots[t]
	if len(queue) == 0 {
		return nil
	}
	f.freeSpots[t] = queue[1:]
	return queue[0]
}

func (f *ParkingFloor) FindAndClaim(vType VehicleType, v Vehicle) *ParkingSpot {
	for _, sType := range Compatible(vType) {
		for spot := f.poll(sType); spot != nil; spot = f.poll(sType) {
			if spot.TryOccupy(v) {
				return spot
			}
		}
	}
	return nil
}

func (f *ParkingFloor) Release(spot *ParkingSpot) {
	spot.Vacate()
	f.AddSpot(spot)
}

func (f *ParkingFloor) GetFloorNumber() int { return f.floorNumber }

type Ticket struct {
	ticketID    string
	plateNumber string
	vehicleType VehicleType
	spotID      string
	entryTime   time.Time
}

func NewTicket(ticketID string, v Vehicle, spot *ParkingSpot, entryTime time.Time) *Ticket {
	return &Ticket{
		ticketID:    ticketID,
		plateNumber: v.GetPlate(),
		vehicleType: v.GetType(),
		spotID:      spot.GetID(),
		entryTime:   entryTime,
	}
}

func (t *Ticket) GetID() string               { return t.ticketID }
func (t *Ticket) GetVehicleType() VehicleType { return t.vehicleType }
func (t *Ticket) GetSpotID() string           { return t.spotID }
func (t *Ticket) GetEntryTime() time.Time     { return t.entryTime }

type Receipt struct {
	ticketID      string
	amountInCents int
	exitTime      time.Time
}

func NewReceipt(ticketID string, amountInCents int, exitTime time.Time) *Receipt {
	return &Receipt{ticketID: ticketID, amountInCents: amountInCents, exitTime: exitTime}
}

func (r *Receipt) GetAmount() int { return r.amountInCents }

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

func main() {
	f1 := NewParkingFloor(1)
	f1.AddSpot(NewParkingSpot("F1-L1", SpotLarge))
	f2 := NewParkingFloor(2)
	f2.AddSpot(NewParkingSpot("F2-C1", SpotCompact))
	floors := []*ParkingFloor{f1, f2}

	var allocator SpotAllocationStrategy = NearestFirstStrategy{}
	car := NewCar("KA-01-1234")
	spot := allocator.FindAndClaim(floors, car)
	fmt.Println("Nearest spot for the car: " + spot.GetID())
	next := allocator.FindAndClaim(floors, NewCar("KA-02-5678"))
	fmt.Println("Next car goes to: " + next.GetID())
	none := allocator.FindAndClaim(floors, NewTruck("KA-03-9999"))
	if none == nil {
		fmt.Println("Truck gets: nothing, lot full")
	} else {
		fmt.Println("Truck gets: " + none.GetID())
	}

	exitTime := time.Now()
	ticket := NewTicket("T-1001", car, spot, exitTime.Add(-3660*time.Second))
	var pricing PricingStrategy = HourlyPricing{}
	fee := pricing.Calculate(ticket, exitTime)
	fmt.Printf("Fee for 61 minutes: %d cents\n", fee)

	var cash PaymentStrategy = CashPayment{}
	fmt.Printf("Cash paid: %t\n", cash.Pay(fee))
	var card PaymentStrategy = NewCardPayment("tok_123")
	fmt.Printf("Card paid: %t\n", card.Pay(fee))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    static string Flag(bool value) { return value ? "true" : "false"; }

    static void Main(string[] args)
    {
        ParkingFloor f1 = new ParkingFloor(1);
        f1.AddSpot(new ParkingSpot("F1-L1", SpotType.LARGE));
        ParkingFloor f2 = new ParkingFloor(2);
        f2.AddSpot(new ParkingSpot("F2-C1", SpotType.COMPACT));
        List<ParkingFloor> floors = new List<ParkingFloor> { f1, f2 };

        SpotAllocationStrategy allocator = new NearestFirstStrategy();
        Vehicle car = new Car("KA-01-1234");
        ParkingSpot spot = allocator.FindAndClaim(floors, car);
        Console.WriteLine("Nearest spot for the car: " + spot.Id);
        ParkingSpot next = allocator.FindAndClaim(floors, new Car("KA-02-5678"));
        Console.WriteLine("Next car goes to: " + next.Id);
        ParkingSpot none = allocator.FindAndClaim(floors, new Truck("KA-03-9999"));
        Console.WriteLine("Truck gets: " + (none == null ? "nothing, lot full" : none.Id));

        DateTime exitTime = DateTime.UtcNow;
        Ticket ticket = new Ticket("T-1001", car, spot, exitTime.AddSeconds(-3660));
        PricingStrategy pricing = new HourlyPricing();
        int fee = pricing.Calculate(ticket, exitTime);
        Console.WriteLine("Fee for 61 minutes: " + fee + " cents");

        PaymentStrategy cash = new CashPayment();
        Console.WriteLine("Cash paid: " + Flag(cash.Pay(fee)));
        PaymentStrategy card = new CardPayment("tok_123");
        Console.WriteLine("Card paid: " + Flag(card.Pay(fee)));
    }
}

class NearestFirstStrategy : SpotAllocationStrategy
{
    public ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle v)
    {
        foreach (ParkingFloor floor in floors)
        {
            ParkingSpot spot = floor.FindAndClaim(v.Type, v);
            if (spot != null) return spot;
        }
        return null;
    }
}

class HourlyPricing : PricingStrategy
{
    private static readonly Dictionary<VehicleType, int> Rate = new Dictionary<VehicleType, int>
    {
        { VehicleType.BIKE, 100 },
        { VehicleType.CAR, 200 },
        { VehicleType.TRUCK, 400 }
    };

    public int Calculate(Ticket ticket, DateTime exitTime)
    {
        long minutes = (long)(exitTime - ticket.EntryTime).TotalMinutes;
        long hours = Math.Max(1L, (minutes + 59) / 60);
        return (int)hours * Rate[ticket.VehicleType];
    }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

class CardPayment : PaymentStrategy
{
    private readonly string cardToken;

    public CardPayment(string cardToken) { this.cardToken = cardToken; }

    public bool Pay(int amountInCents)
    {
        return CardGateway.Charge(cardToken, amountInCents);
    }
}

static class CardGateway
{
    public static bool Charge(string cardToken, int amountInCents)
    {
        return cardToken != null && amountInCents > 0;
    }
}

interface SpotAllocationStrategy
{
    ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy
{
    int Calculate(Ticket ticket, DateTime exitTime);
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;
    private volatile Vehicle vehicle;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public string Id { get { return spotId; } }
    public SpotType Type { get { return type; } }

    public bool TryOccupy(Vehicle v)
    {
        if (Interlocked.CompareExchange(ref occupied, 1, 0) == 0)
        {
            vehicle = v;
            return true;
        }
        return false;
    }

    public void Vacate()
    {
        vehicle = null;
        Interlocked.Exchange(ref occupied, 0);
    }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly Dictionary<SpotType, ConcurrentQueue<ParkingSpot>> freeSpots = new Dictionary<SpotType, ConcurrentQueue<ParkingSpot>>();

    public ParkingFloor(int floorNumber)
    {
        this.floorNumber = floorNumber;
        foreach (SpotType t in SpotTypes.All)
            freeSpots[t] = new ConcurrentQueue<ParkingSpot>();
    }

    public void AddSpot(ParkingSpot spot) { freeSpots[spot.Type].Enqueue(spot); }

    public ParkingSpot FindAndClaim(VehicleType vType, Vehicle v)
    {
        foreach (SpotType sType in SpotTypes.Compatible(vType))
        {
            ConcurrentQueue<ParkingSpot> queue = freeSpots[sType];
            ParkingSpot spot;
            while (queue.TryDequeue(out spot))
            {
                if (spot.TryOccupy(v)) return spot;
            }
        }
        return null;
    }

    public void Release(ParkingSpot spot)
    {
        spot.Vacate();
        freeSpots[spot.Type].Enqueue(spot);
    }

    public int FloorNumber { get { return floorNumber; } }
}

sealed class Ticket
{
    private readonly string ticketId;
    private readonly string plateNumber;
    private readonly VehicleType vehicleType;
    private readonly string spotId;
    private readonly DateTime entryTime;

    public Ticket(string ticketId, Vehicle v, ParkingSpot spot, DateTime entryTime)
    {
        this.ticketId = ticketId;
        this.plateNumber = v.Plate;
        this.vehicleType = v.Type;
        this.spotId = spot.Id;
        this.entryTime = entryTime;
    }

    public string Id { get { return ticketId; } }
    public VehicleType VehicleType { get { return vehicleType; } }
    public string SpotId { get { return spotId; } }
    public DateTime EntryTime { get { return entryTime; } }
}

sealed class Receipt
{
    private readonly string ticketId;
    private readonly int amountInCents;
    private readonly DateTime exitTime;

    public Receipt(string ticketId, int amountInCents, DateTime exitTime)
    {
        this.ticketId = ticketId;
        this.amountInCents = amountInCents;
        this.exitTime = exitTime;
    }

    public int Amount { get { return amountInCents; } }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

```

### 23.4 Ticket, Receipt, and the ParkingLot facade

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot(new NearestFirstStrategy(), new HourlyPricing());
        ParkingFloor f1 = new ParkingFloor(1);
        lot.addFloor(f1, Arrays.asList(
            new ParkingSpot("F1-C1", SpotType.COMPACT),
            new ParkingSpot("F1-L1", SpotType.LARGE)
        ));

        Ticket car = lot.parkVehicle(new Car("KA-01-1234"));
        System.out.println("Car ticket " + car.getId() + " at " + car.getSpotId());
        Ticket truck = lot.parkVehicle(new Truck("KA-05-7777"));
        System.out.println("Truck ticket " + truck.getId() + " at " + truck.getSpotId());
        try {
            lot.parkVehicle(new Car("KA-02-5678"));
        } catch (LotFullException e) {
            System.out.println("Gate shows FULL: " + e.getMessage());
        }

        Receipt receipt = lot.unparkVehicle(car.getId(), new CardPayment("tok_123"));
        System.out.println("Car paid " + receipt.getAmount() + " cents");
        try {
            lot.unparkVehicle(car.getId(), new CashPayment());
        } catch (InvalidTicketException e) {
            System.out.println("Second exit rejected: " + e.getMessage());
        }
        Ticket next = lot.parkVehicle(new Car("KA-02-5678"));
        System.out.println("Waiting car now parks at " + next.getSpotId());
    }
}

final class Ticket {
    private final String ticketId;
    private final String plateNumber;
    private final VehicleType vehicleType;
    private final String spotId;
    private final Instant entryTime;

    public Ticket(String ticketId, Vehicle v, ParkingSpot spot, Instant entryTime) {
        this.ticketId = ticketId;
        this.plateNumber = v.getPlate();
        this.vehicleType = v.getType();
        this.spotId = spot.getId();
        this.entryTime = entryTime;
    }
    public String getId() { return ticketId; }
    public VehicleType getVehicleType() { return vehicleType; }
    public String getSpotId() { return spotId; }
    public Instant getEntryTime() { return entryTime; }
}

final class Receipt {
    private final String ticketId;
    private final int amountInCents;
    private final Instant exitTime;
    public Receipt(String ticketId, int amountInCents, Instant exitTime) {
        this.ticketId = ticketId; this.amountInCents = amountInCents; this.exitTime = exitTime;
    }
    public int getAmount() { return amountInCents; }
}

class ParkingLot {
    private final List<ParkingFloor> floors = new CopyOnWriteArrayList<>();
    private final SpotAllocationStrategy allocator;
    private final PricingStrategy pricing;
    private final Map<String, Ticket> activeTickets = new ConcurrentHashMap<>();
    private final Map<String, ParkingSpot> spotIndex = new ConcurrentHashMap<>();
    private final AtomicLong ticketSeq = new AtomicLong(1000);

    public ParkingLot(SpotAllocationStrategy allocator, PricingStrategy pricing) {
        this.allocator = allocator;
        this.pricing = pricing;
    }
    public void addFloor(ParkingFloor floor, List<ParkingSpot> spots) {
        for (ParkingSpot s : spots) { floor.addSpot(s); spotIndex.put(s.getId(), s); }
        floors.add(floor);
    }

    public Ticket parkVehicle(Vehicle v) {
        ParkingSpot spot = allocator.findAndClaim(floors, v);
        if (spot == null) throw new LotFullException(v.getType());
        Ticket t = new Ticket("T-" + ticketSeq.incrementAndGet(), v, spot, Instant.now());
        activeTickets.put(t.getId(), t);
        return t;
    }

    public Receipt unparkVehicle(String ticketId, PaymentStrategy payment) {
        Ticket t = activeTickets.get(ticketId);
        if (t == null) throw new InvalidTicketException(ticketId);
        Instant now = Instant.now();
        int fee = pricing.calculate(t, now);
        if (!payment.pay(fee)) throw new PaymentFailedException(ticketId, fee);
        activeTickets.remove(ticketId);               // close the ticket
        ParkingSpot spot = spotIndex.get(t.getSpotId());
        for (ParkingFloor f : floors)                 // release back to its floor
            if (spotOnFloor(f, spot)) { f.release(spot); break; }
        return new Receipt(ticketId, fee, now);
    }
    private boolean spotOnFloor(ParkingFloor f, ParkingSpot s) {
        return s.getId().startsWith("F" + f.getFloorNumber() + "-");
    }
}

interface SpotAllocationStrategy {
    // returns a claimed spot, or null when the lot is full for this type
    ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy {
    int calculate(Ticket ticket, Instant exitTime);   // fee in cents
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

class NearestFirstStrategy implements SpotAllocationStrategy {
    public ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle v) {
        for (ParkingFloor floor : floors) {           // floors in gate-proximity order
            ParkingSpot spot = floor.findAndClaim(v.getType(), v);
            if (spot != null) return spot;
        }
        return null;                                  // whole lot full for this type
    }
}

class HourlyPricing implements PricingStrategy {
    private static final Map<VehicleType, Integer> RATE = Map.of(
        VehicleType.BIKE, 100,     // cents per hour
        VehicleType.CAR, 200,
        VehicleType.TRUCK, 400
    );
    public int calculate(Ticket ticket, Instant exitTime) {
        long minutes = Duration.between(ticket.getEntryTime(), exitTime).toMinutes();
        long hours = Math.max(1, (minutes + 59) / 60);        // round up, minimum 1
        return (int) hours * RATE.get(ticket.getVehicleType());
    }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }    // collected at the booth
}
class CardPayment implements PaymentStrategy {
    private final String cardToken;
    public CardPayment(String cardToken) { this.cardToken = cardToken; }
    public boolean pay(int amountInCents) {
        return CardGateway.charge(cardToken, amountInCents);
    }
}

class CardGateway {
    static boolean charge(String cardToken, int amountInCents) {
        return cardToken != null && amountInCents > 0;
    }
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);
    private volatile Vehicle vehicle;

    public ParkingSpot(String spotId, SpotType type) {
        this.spotId = spotId; this.type = type;
    }
    public String getId() { return spotId; }
    public SpotType getType() { return type; }

    public boolean tryOccupy(Vehicle v) {          // atomic claim
        if (occupied.compareAndSet(false, true)) {
            this.vehicle = v;
            return true;
        }
        return false;
    }
    public void vacate() {
        this.vehicle = null;
        occupied.set(false);
    }
}

class ParkingFloor {
    private final int floorNumber;
    private final Map<SpotType, Queue<ParkingSpot>> freeSpots = new EnumMap<>(SpotType.class);

    public ParkingFloor(int floorNumber) {
        this.floorNumber = floorNumber;
        for (SpotType t : SpotType.values())
            freeSpots.put(t, new ConcurrentLinkedQueue<>());
    }
    public void addSpot(ParkingSpot spot) { freeSpots.get(spot.getType()).add(spot); }

    // pop candidates until one is atomically claimed
    public ParkingSpot findAndClaim(VehicleType vType, Vehicle v) {
        for (SpotType sType : SpotType.compatible(vType)) {
            Queue<ParkingSpot> queue = freeSpots.get(sType);
            ParkingSpot spot;
            while ((spot = queue.poll()) != null) {
                if (spot.tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return null;                                  // floor full for this type
    }
    public void release(ParkingSpot spot) {
        spot.vacate();
        freeSpots.get(spot.getType()).add(spot);      // back on the free list
    }
    public int getFloorNumber() { return floorNumber; }
}

class LotFullException extends RuntimeException {
    LotFullException(VehicleType type) { super("No free spot for " + type); }
}

class InvalidTicketException extends RuntimeException {
    InvalidTicketException(String ticketId) { super("Unknown ticket " + ticketId); }
}

class PaymentFailedException extends RuntimeException {
    PaymentFailedException(String ticketId, int fee) { super("Payment of " + fee + " cents failed for " + ticketId); }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

```

**cpp**

```cpp
#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}

    const std::string& getId() const { return spotId_; }
    SpotType getType() const { return type_; }

    bool tryOccupy(Vehicle* v) {                 // atomic claim
        bool expected = false;
        if (occupied_.compare_exchange_strong(expected, true)) {
            vehicle_ = v;
            return true;
        }
        return false;
    }
    void vacate() {
        vehicle_ = nullptr;
        occupied_.store(false);
    }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
    std::atomic<Vehicle*> vehicle_{nullptr};
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {
        freeSpots_[SpotType::SMALL];
        freeSpots_[SpotType::COMPACT];
        freeSpots_[SpotType::LARGE];
    }

    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);
    }

    // pop candidates until one is atomically claimed
    ParkingSpot* findAndClaim(VehicleType vType, Vehicle* v) {
        for (SpotType sType : compatible(vType)) {
            ParkingSpot* spot;
            while ((spot = poll(sType)) != nullptr) {
                if (spot->tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return nullptr;                                // floor full for this type
    }
    void release(ParkingSpot* spot) {
        spot->vacate();
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);   // back on the free list
    }
    int getFloorNumber() const { return floorNumber_; }

private:
    ParkingSpot* poll(SpotType type) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto& queue = freeSpots_[type];
        if (queue.empty()) return nullptr;
        ParkingSpot* spot = queue.front();
        queue.pop_front();
        return spot;
    }

    int floorNumber_;
    std::map<SpotType, std::deque<ParkingSpot*>> freeSpots_;
    std::mutex mutex_;
};

class Ticket;

struct SpotAllocationStrategy {
    // returns a claimed spot, or nullptr when the lot is full for this type
    virtual ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* vehicle) = 0;
    virtual ~SpotAllocationStrategy() = default;
};

struct PricingStrategy {
    virtual int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) = 0; // fee in cents
    virtual ~PricingStrategy() = default;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class Ticket {
public:
    Ticket(std::string ticketId, Vehicle* v, ParkingSpot* spot, std::chrono::system_clock::time_point entryTime)
        : ticketId_(std::move(ticketId)), plateNumber_(v->getPlate()), vehicleType_(v->getType()),
          spotId_(spot->getId()), entryTime_(entryTime) {}

    const std::string& getId() const { return ticketId_; }
    VehicleType getVehicleType() const { return vehicleType_; }
    const std::string& getSpotId() const { return spotId_; }
    std::chrono::system_clock::time_point getEntryTime() const { return entryTime_; }

private:
    std::string ticketId_;
    std::string plateNumber_;
    VehicleType vehicleType_;
    std::string spotId_;
    std::chrono::system_clock::time_point entryTime_;
};

class Receipt {
public:
    Receipt(std::string ticketId, int amountInCents, std::chrono::system_clock::time_point exitTime)
        : ticketId_(std::move(ticketId)), amountInCents_(amountInCents), exitTime_(exitTime) {}
    int getAmount() const { return amountInCents_; }

private:
    std::string ticketId_;
    int amountInCents_;
    std::chrono::system_clock::time_point exitTime_;
};

class CardGateway {
public:
    static bool charge(const std::string& cardToken, int amountInCents) {
        return !cardToken.empty() && amountInCents > 0;
    }
};

class NearestFirstStrategy : public SpotAllocationStrategy {
public:
    ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* v) override {
        for (ParkingFloor* floor : floors) {           // floors in gate-proximity order
            ParkingSpot* spot = floor->findAndClaim(v->getType(), v);
            if (spot != nullptr) return spot;
        }
        return nullptr;                                // whole lot full for this type
    }
};

class HourlyPricing : public PricingStrategy {
public:
    int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) override {
        long minutes = static_cast<long>(std::chrono::duration_cast<std::chrono::minutes>(exitTime - ticket.getEntryTime()).count());
        long hours = std::max<long>(1, (minutes + 59) / 60);   // round up, minimum 1
        return static_cast<int>(hours) * rateFor(ticket.getVehicleType());
    }

private:
    static int rateFor(VehicleType t) {                       // cents per hour
        switch (t) {
            case VehicleType::BIKE:  return 100;
            case VehicleType::CAR:   return 200;
            case VehicleType::TRUCK: return 400;
        }
        return 0;
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amountInCents) override { return true; }     // collected at the booth
};

class CardPayment : public PaymentStrategy {
public:
    explicit CardPayment(std::string cardToken) : cardToken_(std::move(cardToken)) {}
    bool pay(int amountInCents) override { return CardGateway::charge(cardToken_, amountInCents); }

private:
    std::string cardToken_;
};

class LotFullException : public std::runtime_error {
public:
    explicit LotFullException(VehicleType type) : std::runtime_error("No free spot for " + name(type)) {}
};

class InvalidTicketException : public std::runtime_error {
public:
    explicit InvalidTicketException(const std::string& ticketId) : std::runtime_error("Unknown ticket " + ticketId) {}
};

class PaymentFailedException : public std::runtime_error {
public:
    PaymentFailedException(const std::string& ticketId, int fee)
        : std::runtime_error("Payment of " + std::to_string(fee) + " cents failed for " + ticketId) {}
};

class ParkingLot {
public:
    ParkingLot(std::unique_ptr<SpotAllocationStrategy> allocator, std::unique_ptr<PricingStrategy> pricing)
        : allocator_(std::move(allocator)), pricing_(std::move(pricing)) {}

    void addFloor(ParkingFloor* floor, const std::vector<ParkingSpot*>& spots) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (ParkingSpot* s : spots) {
            floor->addSpot(s);
            spotIndex_[s->getId()] = s;
        }
        floors_.push_back(floor);
    }

    Ticket parkVehicle(Vehicle* v) {
        std::vector<ParkingFloor*> floors = snapshot();
        ParkingSpot* spot = allocator_->findAndClaim(floors, v);
        if (spot == nullptr) throw LotFullException(v->getType());
        Ticket t("T-" + std::to_string(++ticketSeq_), v, spot, std::chrono::system_clock::now());
        std::lock_guard<std::mutex> lock(mutex_);
        activeTickets_.emplace(t.getId(), t);
        return t;
    }

    Receipt unparkVehicle(const std::string& ticketId, PaymentStrategy* payment) {
        std::unique_lock<std::mutex> lock(mutex_);
        auto it = activeTickets_.find(ticketId);
        if (it == activeTickets_.end()) throw InvalidTicketException(ticketId);
        Ticket t = it->second;
        lock.unlock();
        auto now = std::chrono::system_clock::now();
        int fee = pricing_->calculate(t, now);
        if (!payment->pay(fee)) throw PaymentFailedException(ticketId, fee);
        lock.lock();
        activeTickets_.erase(ticketId);                 // close the ticket
        ParkingSpot* spot = spotIndex_[t.getSpotId()];
        std::vector<ParkingFloor*> floors = floors_;
        lock.unlock();
        for (ParkingFloor* f : floors)                  // release back to its floor
            if (spotOnFloor(*f, *spot)) { f->release(spot); break; }
        return Receipt(ticketId, fee, now);
    }

private:
    std::vector<ParkingFloor*> snapshot() {
        std::lock_guard<std::mutex> lock(mutex_);
        return floors_;
    }
    static bool spotOnFloor(const ParkingFloor& f, const ParkingSpot& s) {
        std::string prefix = "F" + std::to_string(f.getFloorNumber()) + "-";
        return s.getId().compare(0, prefix.size(), prefix) == 0;
    }

    std::vector<ParkingFloor*> floors_;
    std::unique_ptr<SpotAllocationStrategy> allocator_;
    std::unique_ptr<PricingStrategy> pricing_;
    std::map<std::string, Ticket> activeTickets_;
    std::map<std::string, ParkingSpot*> spotIndex_;
    std::atomic<long> ticketSeq_{1000};
    std::mutex mutex_;
};

int main() {
    ParkingLot lot(std::make_unique<NearestFirstStrategy>(), std::make_unique<HourlyPricing>());
    ParkingFloor f1(1);
    ParkingSpot c1("F1-C1", SpotType::COMPACT);
    ParkingSpot l1("F1-L1", SpotType::LARGE);
    lot.addFloor(&f1, { &c1, &l1 });

    Car carVehicle("KA-01-1234");
    Ticket car = lot.parkVehicle(&carVehicle);
    std::cout << "Car ticket " << car.getId() << " at " << car.getSpotId() << "\n";
    Truck truckVehicle("KA-05-7777");
    Ticket truck = lot.parkVehicle(&truckVehicle);
    std::cout << "Truck ticket " << truck.getId() << " at " << truck.getSpotId() << "\n";
    Car waiting("KA-02-5678");
    try {
        lot.parkVehicle(&waiting);
    } catch (const LotFullException& e) {
        std::cout << "Gate shows FULL: " << e.what() << "\n";
    }

    CardPayment card("tok_123");
    Receipt receipt = lot.unparkVehicle(car.getId(), &card);
    std::cout << "Car paid " << receipt.getAmount() << " cents\n";
    CashPayment cash;
    try {
        lot.unparkVehicle(car.getId(), &cash);
    } catch (const InvalidTicketException& e) {
        std::cout << "Second exit rejected: " << e.what() << "\n";
    }
    Ticket next = lot.parkVehicle(&waiting);
    std::cout << "Waiting car now parks at " << next.getSpotId() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC, abstractmethod
from collections import deque
from datetime import datetime
from enum import Enum
from itertools import count
from typing import Dict, List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._vehicle: Optional[Vehicle] = None
        self._lock = threading.Lock()

    def get_id(self) -> str: return self._spot_id
    def get_type(self) -> SpotType: return self._type

    def try_occupy(self, vehicle: Vehicle) -> bool:     # atomic claim
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            self._vehicle = vehicle
            return True

    def vacate(self) -> None:
        with self._lock:
            self._vehicle = None
            self._occupied = False


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._free_spots: Dict[SpotType, deque] = {t: deque() for t in SpotType}

    def add_spot(self, spot: ParkingSpot) -> None:
        self._free_spots[spot.get_type()].append(spot)

    def find_and_claim(self, vehicle_type: VehicleType, vehicle: Vehicle) -> Optional[ParkingSpot]:
        # pop candidates until one is atomically claimed
        for spot_type in SpotType.compatible(vehicle_type):
            queue = self._free_spots[spot_type]
            while queue:
                spot = queue.popleft()
                if spot.try_occupy(vehicle):
                    return spot      # claimed, done
                # lost the race for this spot; keep trying others
        return None                  # floor full for this type

    def release(self, spot: ParkingSpot) -> None:
        spot.vacate()
        self._free_spots[spot.get_type()].append(spot)  # back on the free list

    def get_floor_number(self) -> int: return self._floor_number


class SpotAllocationStrategy(ABC):
    @abstractmethod
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        ...  # returns a claimed spot, or None when the lot is full for this type


class PricingStrategy(ABC):
    @abstractmethod
    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        ...  # fee in cents


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool:
        ...


class CardGateway:
    @staticmethod
    def charge(card_token: str, amount_in_cents: int) -> bool:
        return card_token is not None and amount_in_cents > 0


class NearestFirstStrategy(SpotAllocationStrategy):
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        for floor in floors:                  # floors in gate-proximity order
            spot = floor.find_and_claim(vehicle.get_type(), vehicle)
            if spot is not None:
                return spot
        return None                           # whole lot full for this type


class HourlyPricing(PricingStrategy):
    _RATE = {VehicleType.BIKE: 100, VehicleType.CAR: 200, VehicleType.TRUCK: 400}  # cents per hour

    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        minutes = int((exit_time - ticket.get_entry_time()).total_seconds() // 60)
        hours = max(1, (minutes + 59) // 60)  # round up, minimum 1
        return hours * HourlyPricing._RATE[ticket.get_vehicle_type()]


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool:
        return True  # collected at the booth


class CardPayment(PaymentStrategy):
    def __init__(self, card_token: str):
        self._card_token = card_token

    def pay(self, amount_in_cents: int) -> bool:
        return CardGateway.charge(self._card_token, amount_in_cents)


class LotFullException(Exception):
    def __init__(self, vehicle_type: VehicleType):
        super().__init__(f"No free spot for {vehicle_type.name}")


class InvalidTicketException(Exception):
    def __init__(self, ticket_id: str):
        super().__init__(f"Unknown ticket {ticket_id}")


class PaymentFailedException(Exception):
    def __init__(self, ticket_id: str, fee: int):
        super().__init__(f"Payment of {fee} cents failed for {ticket_id}")


class Ticket:
    def __init__(self, ticket_id: str, vehicle: Vehicle, spot: ParkingSpot, entry_time: datetime):
        self._ticket_id = ticket_id
        self._plate_number = vehicle.get_plate()
        self._vehicle_type = vehicle.get_type()
        self._spot_id = spot.get_id()
        self._entry_time = entry_time

    def get_id(self) -> str: return self._ticket_id
    def get_vehicle_type(self) -> VehicleType: return self._vehicle_type
    def get_spot_id(self) -> str: return self._spot_id
    def get_entry_time(self) -> datetime: return self._entry_time


class Receipt:
    def __init__(self, ticket_id: str, amount_in_cents: int, exit_time: datetime):
        self._ticket_id = ticket_id
        self._amount_in_cents = amount_in_cents
        self._exit_time = exit_time

    def get_amount(self) -> int: return self._amount_in_cents


class ParkingLot:
    def __init__(self, allocator: SpotAllocationStrategy, pricing: PricingStrategy):
        self._floors: List[ParkingFloor] = []
        self._allocator = allocator
        self._pricing = pricing
        self._active_tickets: Dict[str, Ticket] = {}
        self._spot_index: Dict[str, ParkingSpot] = {}
        self._ticket_seq = count(1001)
        self._lock = threading.Lock()

    def add_floor(self, floor: ParkingFloor, spots: List[ParkingSpot]) -> None:
        for s in spots:
            floor.add_spot(s)
            self._spot_index[s.get_id()] = s
        self._floors.append(floor)

    def park_vehicle(self, vehicle: Vehicle) -> Ticket:
        spot = self._allocator.find_and_claim(self._floors, vehicle)
        if spot is None:
            raise LotFullException(vehicle.get_type())
        with self._lock:
            ticket_id = f"T-{next(self._ticket_seq)}"
        ticket = Ticket(ticket_id, vehicle, spot, datetime.now())
        self._active_tickets[ticket.get_id()] = ticket
        return ticket

    def unpark_vehicle(self, ticket_id: str, payment: PaymentStrategy) -> Receipt:
        ticket = self._active_tickets.get(ticket_id)
        if ticket is None:
            raise InvalidTicketException(ticket_id)
        now = datetime.now()
        fee = self._pricing.calculate(ticket, now)
        if not payment.pay(fee):
            raise PaymentFailedException(ticket_id, fee)
        self._active_tickets.pop(ticket_id, None)   # close the ticket
        spot = self._spot_index[ticket.get_spot_id()]
        for floor in self._floors:                  # release back to its floor
            if self._spot_on_floor(floor, spot):
                floor.release(spot)
                break
        return Receipt(ticket_id, fee, now)

    @staticmethod
    def _spot_on_floor(floor: ParkingFloor, spot: ParkingSpot) -> bool:
        return spot.get_id().startswith(f"F{floor.get_floor_number()}-")


def main() -> None:
    lot = ParkingLot(NearestFirstStrategy(), HourlyPricing())
    f1 = ParkingFloor(1)
    lot.add_floor(f1, [
        ParkingSpot("F1-C1", SpotType.COMPACT),
        ParkingSpot("F1-L1", SpotType.LARGE),
    ])

    car = lot.park_vehicle(Car("KA-01-1234"))
    print(f"Car ticket {car.get_id()} at {car.get_spot_id()}")
    truck = lot.park_vehicle(Truck("KA-05-7777"))
    print(f"Truck ticket {truck.get_id()} at {truck.get_spot_id()}")
    try:
        lot.park_vehicle(Car("KA-02-5678"))
    except LotFullException as e:
        print(f"Gate shows FULL: {e}")

    receipt = lot.unpark_vehicle(car.get_id(), CardPayment("tok_123"))
    print(f"Car paid {receipt.get_amount()} cents")
    try:
        lot.unpark_vehicle(car.get_id(), CashPayment())
    except InvalidTicketException as e:
        print(f"Second exit rejected: {e}")
    nxt = lot.park_vehicle(Car("KA-02-5678"))
    print(f"Waiting car now parks at {nxt.get_spot_id()}")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"time"
)

type Ticket struct {
	ticketID    string
	plateNumber string
	vehicleType VehicleType
	spotID      string
	entryTime   time.Time
}

func NewTicket(ticketID string, v Vehicle, spot *ParkingSpot, entryTime time.Time) *Ticket {
	return &Ticket{
		ticketID:    ticketID,
		plateNumber: v.GetPlate(),
		vehicleType: v.GetType(),
		spotID:      spot.GetID(),
		entryTime:   entryTime,
	}
}

func (t *Ticket) GetID() string               { return t.ticketID }
func (t *Ticket) GetVehicleType() VehicleType { return t.vehicleType }
func (t *Ticket) GetSpotID() string           { return t.spotID }
func (t *Ticket) GetEntryTime() time.Time     { return t.entryTime }

type Receipt struct {
	ticketID      string
	amountInCents int
	exitTime      time.Time
}

func NewReceipt(ticketID string, amountInCents int, exitTime time.Time) *Receipt {
	return &Receipt{ticketID: ticketID, amountInCents: amountInCents, exitTime: exitTime}
}

func (r *Receipt) GetAmount() int { return r.amountInCents }

type ParkingLot struct {
	mu            sync.Mutex
	floors        []*ParkingFloor
	allocator     SpotAllocationStrategy
	pricing       PricingStrategy
	activeTickets map[string]*Ticket
	spotIndex     map[string]*ParkingSpot
	ticketSeq     int64
}

func NewParkingLot(allocator SpotAllocationStrategy, pricing PricingStrategy) *ParkingLot {
	return &ParkingLot{
		allocator:     allocator,
		pricing:       pricing,
		activeTickets: map[string]*Ticket{},
		spotIndex:     map[string]*ParkingSpot{},
		ticketSeq:     1000,
	}
}

func (l *ParkingLot) AddFloor(floor *ParkingFloor, spots []*ParkingSpot) {
	l.mu.Lock()
	defer l.mu.Unlock()
	for _, s := range spots {
		floor.AddSpot(s)
		l.spotIndex[s.GetID()] = s
	}
	l.floors = append(l.floors, floor)
}

func (l *ParkingLot) snapshot() []*ParkingFloor {
	l.mu.Lock()
	defer l.mu.Unlock()
	return append([]*ParkingFloor(nil), l.floors...)
}

func (l *ParkingLot) ParkVehicle(v Vehicle) (*Ticket, error) {
	spot := l.allocator.FindAndClaim(l.snapshot(), v)
	if spot == nil {
		return nil, &LotFullError{VehicleType: v.GetType()}
	}
	id := fmt.Sprintf("T-%d", atomic.AddInt64(&l.ticketSeq, 1))
	t := NewTicket(id, v, spot, time.Now())
	l.mu.Lock()
	l.activeTickets[t.GetID()] = t
	l.mu.Unlock()
	return t, nil
}

func (l *ParkingLot) UnparkVehicle(ticketID string, payment PaymentStrategy) (*Receipt, error) {
	l.mu.Lock()
	t, ok := l.activeTickets[ticketID]
	l.mu.Unlock()
	if !ok {
		return nil, &InvalidTicketError{TicketID: ticketID}
	}
	now := time.Now()
	fee := l.pricing.Calculate(t, now)
	if !payment.Pay(fee) {
		return nil, &PaymentFailedError{TicketID: ticketID, Fee: fee}
	}
	l.mu.Lock()
	delete(l.activeTickets, ticketID)
	spot := l.spotIndex[t.GetSpotID()]
	l.mu.Unlock()
	for _, f := range l.snapshot() {
		if spotOnFloor(f, spot) {
			f.Release(spot)
			break
		}
	}
	return NewReceipt(ticketID, fee, now), nil
}

func spotOnFloor(f *ParkingFloor, s *ParkingSpot) bool {
	return strings.HasPrefix(s.GetID(), fmt.Sprintf("F%d-", f.GetFloorNumber()))
}

type SpotAllocationStrategy interface {
	FindAndClaim(floors []*ParkingFloor, vehicle Vehicle) *ParkingSpot
}

type PricingStrategy interface {
	Calculate(ticket *Ticket, exitTime time.Time) int
}

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type NearestFirstStrategy struct{}

func (NearestFirstStrategy) FindAndClaim(floors []*ParkingFloor, v Vehicle) *ParkingSpot {
	for _, floor := range floors {
		if spot := floor.FindAndClaim(v.GetType(), v); spot != nil {
			return spot
		}
	}
	return nil
}

type HourlyPricing struct{}

var hourlyRate = map[VehicleType]int{
	VehicleBike:  100,
	VehicleCar:   200,
	VehicleTruck: 400,
}

func (HourlyPricing) Calculate(ticket *Ticket, exitTime time.Time) int {
	minutes := int64(exitTime.Sub(ticket.GetEntryTime()) / time.Minute)
	hours := maxInt64(1, (minutes+59)/60)
	return int(hours) * hourlyRate[ticket.GetVehicleType()]
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

type CardPayment struct {
	cardToken string
}

func NewCardPayment(cardToken string) *CardPayment { return &CardPayment{cardToken: cardToken} }

func (c *CardPayment) Pay(amountInCents int) bool {
	return CardGateway{}.Charge(c.cardToken, amountInCents)
}

type CardGateway struct{}

func (CardGateway) Charge(cardToken string, amountInCents int) bool {
	return cardToken != "" && amountInCents > 0
}

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
	mu       sync.Mutex
	vehicle  Vehicle
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }

func (s *ParkingSpot) TryOccupy(v Vehicle) bool {
	if atomic.CompareAndSwapInt32(&s.occupied, 0, 1) {
		s.mu.Lock()
		s.vehicle = v
		s.mu.Unlock()
		return true
	}
	return false
}

func (s *ParkingSpot) Vacate() {
	s.mu.Lock()
	s.vehicle = nil
	s.mu.Unlock()
	atomic.StoreInt32(&s.occupied, 0)
}

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	freeSpots   map[SpotType][]*ParkingSpot
}

func NewParkingFloor(floorNumber int) *ParkingFloor {
	f := &ParkingFloor{floorNumber: floorNumber, freeSpots: map[SpotType][]*ParkingSpot{}}
	for _, t := range AllSpotTypes {
		f.freeSpots[t] = nil
	}
	return f
}

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.freeSpots[spot.GetType()] = append(f.freeSpots[spot.GetType()], spot)
}

func (f *ParkingFloor) poll(t SpotType) *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	queue := f.freeSpots[t]
	if len(queue) == 0 {
		return nil
	}
	f.freeSpots[t] = queue[1:]
	return queue[0]
}

func (f *ParkingFloor) FindAndClaim(vType VehicleType, v Vehicle) *ParkingSpot {
	for _, sType := range Compatible(vType) {
		for spot := f.poll(sType); spot != nil; spot = f.poll(sType) {
			if spot.TryOccupy(v) {
				return spot
			}
		}
	}
	return nil
}

func (f *ParkingFloor) Release(spot *ParkingSpot) {
	spot.Vacate()
	f.AddSpot(spot)
}

func (f *ParkingFloor) GetFloorNumber() int { return f.floorNumber }

type LotFullError struct {
	VehicleType VehicleType
}

func (e *LotFullError) Error() string { return "No free spot for " + e.VehicleType.String() }

type InvalidTicketError struct {
	TicketID string
}

func (e *InvalidTicketError) Error() string { return "Unknown ticket " + e.TicketID }

type PaymentFailedError struct {
	TicketID string
	Fee      int
}

func (e *PaymentFailedError) Error() string {
	return fmt.Sprintf("Payment of %d cents failed for %s", e.Fee, e.TicketID)
}

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

func main() {
	lot := NewParkingLot(NearestFirstStrategy{}, HourlyPricing{})
	f1 := NewParkingFloor(1)
	lot.AddFloor(f1, []*ParkingSpot{
		NewParkingSpot("F1-C1", SpotCompact),
		NewParkingSpot("F1-L1", SpotLarge),
	})

	car, _ := lot.ParkVehicle(NewCar("KA-01-1234"))
	fmt.Println("Car ticket " + car.GetID() + " at " + car.GetSpotID())
	truck, _ := lot.ParkVehicle(NewTruck("KA-05-7777"))
	fmt.Println("Truck ticket " + truck.GetID() + " at " + truck.GetSpotID())
	waiting := NewCar("KA-02-5678")
	if _, err := lot.ParkVehicle(waiting); err != nil {
		if full, ok := err.(*LotFullError); ok {
			fmt.Println("Gate shows FULL: " + full.Error())
		}
	}

	receipt, _ := lot.UnparkVehicle(car.GetID(), NewCardPayment("tok_123"))
	fmt.Printf("Car paid %d cents\n", receipt.GetAmount())
	if _, err := lot.UnparkVehicle(car.GetID(), CashPayment{}); err != nil {
		if invalid, ok := err.(*InvalidTicketError); ok {
			fmt.Println("Second exit rejected: " + invalid.Error())
		}
	}
	next, _ := lot.ParkVehicle(waiting)
	fmt.Println("Waiting car now parks at " + next.GetSpotID())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ParkingLot lot = new ParkingLot(new NearestFirstStrategy(), new HourlyPricing());
        ParkingFloor f1 = new ParkingFloor(1);
        lot.AddFloor(f1, new List<ParkingSpot>
        {
            new ParkingSpot("F1-C1", SpotType.COMPACT),
            new ParkingSpot("F1-L1", SpotType.LARGE)
        });

        Ticket car = lot.ParkVehicle(new Car("KA-01-1234"));
        Console.WriteLine("Car ticket " + car.Id + " at " + car.SpotId);
        Ticket truck = lot.ParkVehicle(new Truck("KA-05-7777"));
        Console.WriteLine("Truck ticket " + truck.Id + " at " + truck.SpotId);
        try
        {
            lot.ParkVehicle(new Car("KA-02-5678"));
        }
        catch (LotFullException e)
        {
            Console.WriteLine("Gate shows FULL: " + e.Message);
        }

        Receipt receipt = lot.UnparkVehicle(car.Id, new CardPayment("tok_123"));
        Console.WriteLine("Car paid " + receipt.Amount + " cents");
        try
        {
            lot.UnparkVehicle(car.Id, new CashPayment());
        }
        catch (InvalidTicketException e)
        {
            Console.WriteLine("Second exit rejected: " + e.Message);
        }
        Ticket next = lot.ParkVehicle(new Car("KA-02-5678"));
        Console.WriteLine("Waiting car now parks at " + next.SpotId);
    }
}

sealed class Ticket
{
    private readonly string ticketId;
    private readonly string plateNumber;
    private readonly VehicleType vehicleType;
    private readonly string spotId;
    private readonly DateTime entryTime;

    public Ticket(string ticketId, Vehicle v, ParkingSpot spot, DateTime entryTime)
    {
        this.ticketId = ticketId;
        this.plateNumber = v.Plate;
        this.vehicleType = v.Type;
        this.spotId = spot.Id;
        this.entryTime = entryTime;
    }

    public string Id { get { return ticketId; } }
    public VehicleType VehicleType { get { return vehicleType; } }
    public string SpotId { get { return spotId; } }
    public DateTime EntryTime { get { return entryTime; } }
}

sealed class Receipt
{
    private readonly string ticketId;
    private readonly int amountInCents;
    private readonly DateTime exitTime;

    public Receipt(string ticketId, int amountInCents, DateTime exitTime)
    {
        this.ticketId = ticketId;
        this.amountInCents = amountInCents;
        this.exitTime = exitTime;
    }

    public int Amount { get { return amountInCents; } }
}

class ParkingLot
{
    private readonly List<ParkingFloor> floors = new List<ParkingFloor>();
    private readonly object floorsLock = new object();
    private readonly SpotAllocationStrategy allocator;
    private readonly PricingStrategy pricing;
    private readonly ConcurrentDictionary<string, Ticket> activeTickets = new ConcurrentDictionary<string, Ticket>();
    private readonly ConcurrentDictionary<string, ParkingSpot> spotIndex = new ConcurrentDictionary<string, ParkingSpot>();
    private long ticketSeq = 1000;

    public ParkingLot(SpotAllocationStrategy allocator, PricingStrategy pricing)
    {
        this.allocator = allocator;
        this.pricing = pricing;
    }

    public void AddFloor(ParkingFloor floor, List<ParkingSpot> spots)
    {
        foreach (ParkingSpot s in spots)
        {
            floor.AddSpot(s);
            spotIndex[s.Id] = s;
        }
        lock (floorsLock) { floors.Add(floor); }
    }

    private List<ParkingFloor> Snapshot()
    {
        lock (floorsLock) { return new List<ParkingFloor>(floors); }
    }

    public Ticket ParkVehicle(Vehicle v)
    {
        ParkingSpot spot = allocator.FindAndClaim(Snapshot(), v);
        if (spot == null) throw new LotFullException(v.Type);
        Ticket t = new Ticket("T-" + Interlocked.Increment(ref ticketSeq), v, spot, DateTime.UtcNow);
        activeTickets[t.Id] = t;
        return t;
    }

    public Receipt UnparkVehicle(string ticketId, PaymentStrategy payment)
    {
        Ticket t;
        if (!activeTickets.TryGetValue(ticketId, out t)) throw new InvalidTicketException(ticketId);
        DateTime now = DateTime.UtcNow;
        int fee = pricing.Calculate(t, now);
        if (!payment.Pay(fee)) throw new PaymentFailedException(ticketId, fee);
        Ticket removed;
        activeTickets.TryRemove(ticketId, out removed);
        ParkingSpot spot = spotIndex[t.SpotId];
        foreach (ParkingFloor f in Snapshot())
        {
            if (SpotOnFloor(f, spot))
            {
                f.Release(spot);
                break;
            }
        }
        return new Receipt(ticketId, fee, now);
    }

    private static bool SpotOnFloor(ParkingFloor f, ParkingSpot s)
    {
        return s.Id.StartsWith("F" + f.FloorNumber + "-", StringComparison.Ordinal);
    }
}

interface SpotAllocationStrategy
{
    ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy
{
    int Calculate(Ticket ticket, DateTime exitTime);
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

class NearestFirstStrategy : SpotAllocationStrategy
{
    public ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle v)
    {
        foreach (ParkingFloor floor in floors)
        {
            ParkingSpot spot = floor.FindAndClaim(v.Type, v);
            if (spot != null) return spot;
        }
        return null;
    }
}

class HourlyPricing : PricingStrategy
{
    private static readonly Dictionary<VehicleType, int> Rate = new Dictionary<VehicleType, int>
    {
        { VehicleType.BIKE, 100 },
        { VehicleType.CAR, 200 },
        { VehicleType.TRUCK, 400 }
    };

    public int Calculate(Ticket ticket, DateTime exitTime)
    {
        long minutes = (long)(exitTime - ticket.EntryTime).TotalMinutes;
        long hours = Math.Max(1L, (minutes + 59) / 60);
        return (int)hours * Rate[ticket.VehicleType];
    }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

class CardPayment : PaymentStrategy
{
    private readonly string cardToken;

    public CardPayment(string cardToken) { this.cardToken = cardToken; }

    public bool Pay(int amountInCents)
    {
        return CardGateway.Charge(cardToken, amountInCents);
    }
}

static class CardGateway
{
    public static bool Charge(string cardToken, int amountInCents)
    {
        return cardToken != null && amountInCents > 0;
    }
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;
    private volatile Vehicle vehicle;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public string Id { get { return spotId; } }
    public SpotType Type { get { return type; } }

    public bool TryOccupy(Vehicle v)
    {
        if (Interlocked.CompareExchange(ref occupied, 1, 0) == 0)
        {
            vehicle = v;
            return true;
        }
        return false;
    }

    public void Vacate()
    {
        vehicle = null;
        Interlocked.Exchange(ref occupied, 0);
    }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly Dictionary<SpotType, ConcurrentQueue<ParkingSpot>> freeSpots = new Dictionary<SpotType, ConcurrentQueue<ParkingSpot>>();

    public ParkingFloor(int floorNumber)
    {
        this.floorNumber = floorNumber;
        foreach (SpotType t in SpotTypes.All)
            freeSpots[t] = new ConcurrentQueue<ParkingSpot>();
    }

    public void AddSpot(ParkingSpot spot) { freeSpots[spot.Type].Enqueue(spot); }

    public ParkingSpot FindAndClaim(VehicleType vType, Vehicle v)
    {
        foreach (SpotType sType in SpotTypes.Compatible(vType))
        {
            ConcurrentQueue<ParkingSpot> queue = freeSpots[sType];
            ParkingSpot spot;
            while (queue.TryDequeue(out spot))
            {
                if (spot.TryOccupy(v)) return spot;
            }
        }
        return null;
    }

    public void Release(ParkingSpot spot)
    {
        spot.Vacate();
        freeSpots[spot.Type].Enqueue(spot);
    }

    public int FloorNumber { get { return floorNumber; } }
}

class LotFullException : Exception
{
    public LotFullException(VehicleType type) : base("No free spot for " + type) { }
}

class InvalidTicketException : Exception
{
    public InvalidTicketException(string ticketId) : base("Unknown ticket " + ticketId) { }
}

class PaymentFailedException : Exception
{
    public PaymentFailedException(string ticketId, int fee) : base("Payment of " + fee + " cents failed for " + ticketId) { }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

```

### 23.5 Demo

**java**

```java
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot(new NearestFirstStrategy(), new HourlyPricing());

        ParkingFloor f1 = new ParkingFloor(1);
        lot.addFloor(f1, List.of(
            new ParkingSpot("F1-S1", SpotType.SMALL),
            new ParkingSpot("F1-C1", SpotType.COMPACT),
            new ParkingSpot("F1-L1", SpotType.LARGE)
        ));

        Vehicle car = VehicleFactory.create(VehicleType.CAR, "KA-01-1234");
        Ticket ticket = lot.parkVehicle(car);              // claims F1-C1
        System.out.println("Parked at " + ticket.getSpotId());

        Receipt receipt = lot.unparkVehicle(ticket.getId(), new CashPayment());
        System.out.println("Paid " + receipt.getAmount() + " cents");
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType {
    SMALL, COMPACT, LARGE;

    // which spot types can host a vehicle type, in preferred order
    public static SpotType[] compatible(VehicleType v) {
        switch (v) {
            case BIKE:  return new SpotType[]{ SMALL, COMPACT, LARGE };
            case CAR:   return new SpotType[]{ COMPACT, LARGE };
            case TRUCK: return new SpotType[]{ LARGE };
            default:    throw new IllegalArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle {
    private final String plateNumber;
    private final VehicleType type;

    protected Vehicle(String plateNumber, VehicleType type) {
        this.plateNumber = plateNumber;
        this.type = type;
    }
    public String getPlate() { return plateNumber; }
    public VehicleType getType() { return type; }
}

class Bike extends Vehicle {
    public Bike(String plate) { super(plate, VehicleType.BIKE); }
}
class Car extends Vehicle {
    public Car(String plate) { super(plate, VehicleType.CAR); }
}
class Truck extends Vehicle {
    public Truck(String plate) { super(plate, VehicleType.TRUCK); }
}

// Factory Method: gates construct vehicles from hardware input
class VehicleFactory {
    public static Vehicle create(VehicleType type, String plate) {
        switch (type) {
            case BIKE:  return new Bike(plate);
            case CAR:   return new Car(plate);
            case TRUCK: return new Truck(plate);
            default:    throw new IllegalArgumentException("unknown type " + type);
        }
    }
}

class ParkingSpot {
    private final String spotId;
    private final SpotType type;
    private final AtomicBoolean occupied = new AtomicBoolean(false);
    private volatile Vehicle vehicle;

    public ParkingSpot(String spotId, SpotType type) {
        this.spotId = spotId; this.type = type;
    }
    public String getId() { return spotId; }
    public SpotType getType() { return type; }

    public boolean tryOccupy(Vehicle v) {          // atomic claim
        if (occupied.compareAndSet(false, true)) {
            this.vehicle = v;
            return true;
        }
        return false;
    }
    public void vacate() {
        this.vehicle = null;
        occupied.set(false);
    }
}

class ParkingFloor {
    private final int floorNumber;
    private final Map<SpotType, Queue<ParkingSpot>> freeSpots = new EnumMap<>(SpotType.class);

    public ParkingFloor(int floorNumber) {
        this.floorNumber = floorNumber;
        for (SpotType t : SpotType.values())
            freeSpots.put(t, new ConcurrentLinkedQueue<>());
    }
    public void addSpot(ParkingSpot spot) { freeSpots.get(spot.getType()).add(spot); }

    // pop candidates until one is atomically claimed
    public ParkingSpot findAndClaim(VehicleType vType, Vehicle v) {
        for (SpotType sType : SpotType.compatible(vType)) {
            Queue<ParkingSpot> queue = freeSpots.get(sType);
            ParkingSpot spot;
            while ((spot = queue.poll()) != null) {
                if (spot.tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return null;                                  // floor full for this type
    }
    public void release(ParkingSpot spot) {
        spot.vacate();
        freeSpots.get(spot.getType()).add(spot);      // back on the free list
    }
    public int getFloorNumber() { return floorNumber; }
}

interface SpotAllocationStrategy {
    // returns a claimed spot, or null when the lot is full for this type
    ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy {
    int calculate(Ticket ticket, Instant exitTime);   // fee in cents
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

class NearestFirstStrategy implements SpotAllocationStrategy {
    public ParkingSpot findAndClaim(List<ParkingFloor> floors, Vehicle v) {
        for (ParkingFloor floor : floors) {           // floors in gate-proximity order
            ParkingSpot spot = floor.findAndClaim(v.getType(), v);
            if (spot != null) return spot;
        }
        return null;                                  // whole lot full for this type
    }
}

class HourlyPricing implements PricingStrategy {
    private static final Map<VehicleType, Integer> RATE = Map.of(
        VehicleType.BIKE, 100,     // cents per hour
        VehicleType.CAR, 200,
        VehicleType.TRUCK, 400
    );
    public int calculate(Ticket ticket, Instant exitTime) {
        long minutes = Duration.between(ticket.getEntryTime(), exitTime).toMinutes();
        long hours = Math.max(1, (minutes + 59) / 60);        // round up, minimum 1
        return (int) hours * RATE.get(ticket.getVehicleType());
    }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }    // collected at the booth
}
class CardPayment implements PaymentStrategy {
    private final String cardToken;
    public CardPayment(String cardToken) { this.cardToken = cardToken; }
    public boolean pay(int amountInCents) {
        return CardGateway.charge(cardToken, amountInCents);
    }
}

class CardGateway {
    static boolean charge(String cardToken, int amountInCents) {
        return cardToken != null && amountInCents > 0;
    }
}

final class Ticket {
    private final String ticketId;
    private final String plateNumber;
    private final VehicleType vehicleType;
    private final String spotId;
    private final Instant entryTime;

    public Ticket(String ticketId, Vehicle v, ParkingSpot spot, Instant entryTime) {
        this.ticketId = ticketId;
        this.plateNumber = v.getPlate();
        this.vehicleType = v.getType();
        this.spotId = spot.getId();
        this.entryTime = entryTime;
    }
    public String getId() { return ticketId; }
    public VehicleType getVehicleType() { return vehicleType; }
    public String getSpotId() { return spotId; }
    public Instant getEntryTime() { return entryTime; }
}

final class Receipt {
    private final String ticketId;
    private final int amountInCents;
    private final Instant exitTime;
    public Receipt(String ticketId, int amountInCents, Instant exitTime) {
        this.ticketId = ticketId; this.amountInCents = amountInCents; this.exitTime = exitTime;
    }
    public int getAmount() { return amountInCents; }
}

class ParkingLot {
    private final List<ParkingFloor> floors = new CopyOnWriteArrayList<>();
    private final SpotAllocationStrategy allocator;
    private final PricingStrategy pricing;
    private final Map<String, Ticket> activeTickets = new ConcurrentHashMap<>();
    private final Map<String, ParkingSpot> spotIndex = new ConcurrentHashMap<>();
    private final AtomicLong ticketSeq = new AtomicLong(1000);

    public ParkingLot(SpotAllocationStrategy allocator, PricingStrategy pricing) {
        this.allocator = allocator;
        this.pricing = pricing;
    }
    public void addFloor(ParkingFloor floor, List<ParkingSpot> spots) {
        for (ParkingSpot s : spots) { floor.addSpot(s); spotIndex.put(s.getId(), s); }
        floors.add(floor);
    }

    public Ticket parkVehicle(Vehicle v) {
        ParkingSpot spot = allocator.findAndClaim(floors, v);
        if (spot == null) throw new LotFullException(v.getType());
        Ticket t = new Ticket("T-" + ticketSeq.incrementAndGet(), v, spot, Instant.now());
        activeTickets.put(t.getId(), t);
        return t;
    }

    public Receipt unparkVehicle(String ticketId, PaymentStrategy payment) {
        Ticket t = activeTickets.get(ticketId);
        if (t == null) throw new InvalidTicketException(ticketId);
        Instant now = Instant.now();
        int fee = pricing.calculate(t, now);
        if (!payment.pay(fee)) throw new PaymentFailedException(ticketId, fee);
        activeTickets.remove(ticketId);               // close the ticket
        ParkingSpot spot = spotIndex.get(t.getSpotId());
        for (ParkingFloor f : floors)                 // release back to its floor
            if (spotOnFloor(f, spot)) { f.release(spot); break; }
        return new Receipt(ticketId, fee, now);
    }
    private boolean spotOnFloor(ParkingFloor f, ParkingSpot s) {
        return s.getId().startsWith("F" + f.getFloorNumber() + "-");
    }
}

class LotFullException extends RuntimeException {
    LotFullException(VehicleType type) { super("No free spot for " + type); }
}

class InvalidTicketException extends RuntimeException {
    InvalidTicketException(String ticketId) { super("Unknown ticket " + ticketId); }
}

class PaymentFailedException extends RuntimeException {
    PaymentFailedException(String ticketId, int fee) { super("Payment of " + fee + " cents failed for " + ticketId); }
}

```

**cpp**

```cpp
#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

enum class VehicleType { BIKE, CAR, TRUCK };
enum class SpotType { SMALL, COMPACT, LARGE };

// which spot types can host a vehicle type, in preferred order
std::vector<SpotType> compatible(VehicleType v) {
    switch (v) {
        case VehicleType::BIKE:  return { SpotType::SMALL, SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::CAR:   return { SpotType::COMPACT, SpotType::LARGE };
        case VehicleType::TRUCK: return { SpotType::LARGE };
    }
    throw std::invalid_argument("unknown vehicle type");
}

std::string name(VehicleType t) {
    switch (t) {
        case VehicleType::BIKE:  return "BIKE";
        case VehicleType::CAR:   return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "?";
}

std::string name(SpotType t) {
    switch (t) {
        case SpotType::SMALL:   return "SMALL";
        case SpotType::COMPACT: return "COMPACT";
        case SpotType::LARGE:   return "LARGE";
    }
    return "?";
}

class Vehicle {
public:
    Vehicle(std::string plateNumber, VehicleType type)
        : plateNumber_(std::move(plateNumber)), type_(type) {}
    virtual ~Vehicle() = default;
    const std::string& getPlate() const { return plateNumber_; }
    VehicleType getType() const { return type_; }

private:
    std::string plateNumber_;
    VehicleType type_;
};

class Bike : public Vehicle {
public:
    explicit Bike(std::string plate) : Vehicle(std::move(plate), VehicleType::BIKE) {}
};

class Car : public Vehicle {
public:
    explicit Car(std::string plate) : Vehicle(std::move(plate), VehicleType::CAR) {}
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string plate) : Vehicle(std::move(plate), VehicleType::TRUCK) {}
};

// Factory Method: gates construct vehicles from hardware input
class VehicleFactory {
public:
    static std::unique_ptr<Vehicle> create(VehicleType type, const std::string& plate) {
        switch (type) {
            case VehicleType::BIKE:  return std::make_unique<Bike>(plate);
            case VehicleType::CAR:   return std::make_unique<Car>(plate);
            case VehicleType::TRUCK: return std::make_unique<Truck>(plate);
        }
        throw std::invalid_argument("unknown type " + name(type));
    }
};

class ParkingSpot {
public:
    ParkingSpot(std::string spotId, SpotType type) : spotId_(std::move(spotId)), type_(type) {}

    const std::string& getId() const { return spotId_; }
    SpotType getType() const { return type_; }

    bool tryOccupy(Vehicle* v) {                 // atomic claim
        bool expected = false;
        if (occupied_.compare_exchange_strong(expected, true)) {
            vehicle_ = v;
            return true;
        }
        return false;
    }
    void vacate() {
        vehicle_ = nullptr;
        occupied_.store(false);
    }

private:
    std::string spotId_;
    SpotType type_;
    std::atomic<bool> occupied_{false};
    std::atomic<Vehicle*> vehicle_{nullptr};
};

class ParkingFloor {
public:
    explicit ParkingFloor(int floorNumber) : floorNumber_(floorNumber) {
        freeSpots_[SpotType::SMALL];
        freeSpots_[SpotType::COMPACT];
        freeSpots_[SpotType::LARGE];
    }

    void addSpot(ParkingSpot* spot) {
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);
    }

    // pop candidates until one is atomically claimed
    ParkingSpot* findAndClaim(VehicleType vType, Vehicle* v) {
        for (SpotType sType : compatible(vType)) {
            ParkingSpot* spot;
            while ((spot = poll(sType)) != nullptr) {
                if (spot->tryOccupy(v)) return spot;   // claimed, done
                // lost the race for this spot; keep trying others
            }
        }
        return nullptr;                                // floor full for this type
    }
    void release(ParkingSpot* spot) {
        spot->vacate();
        std::lock_guard<std::mutex> lock(mutex_);
        freeSpots_[spot->getType()].push_back(spot);   // back on the free list
    }
    int getFloorNumber() const { return floorNumber_; }

private:
    ParkingSpot* poll(SpotType type) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto& queue = freeSpots_[type];
        if (queue.empty()) return nullptr;
        ParkingSpot* spot = queue.front();
        queue.pop_front();
        return spot;
    }

    int floorNumber_;
    std::map<SpotType, std::deque<ParkingSpot*>> freeSpots_;
    std::mutex mutex_;
};

class Ticket;

struct SpotAllocationStrategy {
    // returns a claimed spot, or nullptr when the lot is full for this type
    virtual ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* vehicle) = 0;
    virtual ~SpotAllocationStrategy() = default;
};

struct PricingStrategy {
    virtual int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) = 0; // fee in cents
    virtual ~PricingStrategy() = default;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class Ticket {
public:
    Ticket(std::string ticketId, Vehicle* v, ParkingSpot* spot, std::chrono::system_clock::time_point entryTime)
        : ticketId_(std::move(ticketId)), plateNumber_(v->getPlate()), vehicleType_(v->getType()),
          spotId_(spot->getId()), entryTime_(entryTime) {}

    const std::string& getId() const { return ticketId_; }
    VehicleType getVehicleType() const { return vehicleType_; }
    const std::string& getSpotId() const { return spotId_; }
    std::chrono::system_clock::time_point getEntryTime() const { return entryTime_; }

private:
    std::string ticketId_;
    std::string plateNumber_;
    VehicleType vehicleType_;
    std::string spotId_;
    std::chrono::system_clock::time_point entryTime_;
};

class Receipt {
public:
    Receipt(std::string ticketId, int amountInCents, std::chrono::system_clock::time_point exitTime)
        : ticketId_(std::move(ticketId)), amountInCents_(amountInCents), exitTime_(exitTime) {}
    int getAmount() const { return amountInCents_; }

private:
    std::string ticketId_;
    int amountInCents_;
    std::chrono::system_clock::time_point exitTime_;
};

class CardGateway {
public:
    static bool charge(const std::string& cardToken, int amountInCents) {
        return !cardToken.empty() && amountInCents > 0;
    }
};

class NearestFirstStrategy : public SpotAllocationStrategy {
public:
    ParkingSpot* findAndClaim(const std::vector<ParkingFloor*>& floors, Vehicle* v) override {
        for (ParkingFloor* floor : floors) {           // floors in gate-proximity order
            ParkingSpot* spot = floor->findAndClaim(v->getType(), v);
            if (spot != nullptr) return spot;
        }
        return nullptr;                                // whole lot full for this type
    }
};

class HourlyPricing : public PricingStrategy {
public:
    int calculate(const Ticket& ticket, std::chrono::system_clock::time_point exitTime) override {
        long minutes = static_cast<long>(std::chrono::duration_cast<std::chrono::minutes>(exitTime - ticket.getEntryTime()).count());
        long hours = std::max<long>(1, (minutes + 59) / 60);   // round up, minimum 1
        return static_cast<int>(hours) * rateFor(ticket.getVehicleType());
    }

private:
    static int rateFor(VehicleType t) {                       // cents per hour
        switch (t) {
            case VehicleType::BIKE:  return 100;
            case VehicleType::CAR:   return 200;
            case VehicleType::TRUCK: return 400;
        }
        return 0;
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amountInCents) override { return true; }     // collected at the booth
};

class CardPayment : public PaymentStrategy {
public:
    explicit CardPayment(std::string cardToken) : cardToken_(std::move(cardToken)) {}
    bool pay(int amountInCents) override { return CardGateway::charge(cardToken_, amountInCents); }

private:
    std::string cardToken_;
};

class LotFullException : public std::runtime_error {
public:
    explicit LotFullException(VehicleType type) : std::runtime_error("No free spot for " + name(type)) {}
};

class InvalidTicketException : public std::runtime_error {
public:
    explicit InvalidTicketException(const std::string& ticketId) : std::runtime_error("Unknown ticket " + ticketId) {}
};

class PaymentFailedException : public std::runtime_error {
public:
    PaymentFailedException(const std::string& ticketId, int fee)
        : std::runtime_error("Payment of " + std::to_string(fee) + " cents failed for " + ticketId) {}
};

class ParkingLot {
public:
    ParkingLot(std::unique_ptr<SpotAllocationStrategy> allocator, std::unique_ptr<PricingStrategy> pricing)
        : allocator_(std::move(allocator)), pricing_(std::move(pricing)) {}

    void addFloor(ParkingFloor* floor, const std::vector<ParkingSpot*>& spots) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (ParkingSpot* s : spots) {
            floor->addSpot(s);
            spotIndex_[s->getId()] = s;
        }
        floors_.push_back(floor);
    }

    Ticket parkVehicle(Vehicle* v) {
        std::vector<ParkingFloor*> floors = snapshot();
        ParkingSpot* spot = allocator_->findAndClaim(floors, v);
        if (spot == nullptr) throw LotFullException(v->getType());
        Ticket t("T-" + std::to_string(++ticketSeq_), v, spot, std::chrono::system_clock::now());
        std::lock_guard<std::mutex> lock(mutex_);
        activeTickets_.emplace(t.getId(), t);
        return t;
    }

    Receipt unparkVehicle(const std::string& ticketId, PaymentStrategy* payment) {
        std::unique_lock<std::mutex> lock(mutex_);
        auto it = activeTickets_.find(ticketId);
        if (it == activeTickets_.end()) throw InvalidTicketException(ticketId);
        Ticket t = it->second;
        lock.unlock();
        auto now = std::chrono::system_clock::now();
        int fee = pricing_->calculate(t, now);
        if (!payment->pay(fee)) throw PaymentFailedException(ticketId, fee);
        lock.lock();
        activeTickets_.erase(ticketId);                 // close the ticket
        ParkingSpot* spot = spotIndex_[t.getSpotId()];
        std::vector<ParkingFloor*> floors = floors_;
        lock.unlock();
        for (ParkingFloor* f : floors)                  // release back to its floor
            if (spotOnFloor(*f, *spot)) { f->release(spot); break; }
        return Receipt(ticketId, fee, now);
    }

private:
    std::vector<ParkingFloor*> snapshot() {
        std::lock_guard<std::mutex> lock(mutex_);
        return floors_;
    }
    static bool spotOnFloor(const ParkingFloor& f, const ParkingSpot& s) {
        std::string prefix = "F" + std::to_string(f.getFloorNumber()) + "-";
        return s.getId().compare(0, prefix.size(), prefix) == 0;
    }

    std::vector<ParkingFloor*> floors_;
    std::unique_ptr<SpotAllocationStrategy> allocator_;
    std::unique_ptr<PricingStrategy> pricing_;
    std::map<std::string, Ticket> activeTickets_;
    std::map<std::string, ParkingSpot*> spotIndex_;
    std::atomic<long> ticketSeq_{1000};
    std::mutex mutex_;
};

int main() {
    ParkingLot lot(std::make_unique<NearestFirstStrategy>(), std::make_unique<HourlyPricing>());

    ParkingFloor f1(1);
    ParkingSpot s1("F1-S1", SpotType::SMALL);
    ParkingSpot c1("F1-C1", SpotType::COMPACT);
    ParkingSpot l1("F1-L1", SpotType::LARGE);
    lot.addFloor(&f1, { &s1, &c1, &l1 });

    auto car = VehicleFactory::create(VehicleType::CAR, "KA-01-1234");
    Ticket ticket = lot.parkVehicle(car.get());
    std::cout << "Parked at " << ticket.getSpotId() << "\n";

    CashPayment cash;
    Receipt receipt = lot.unparkVehicle(ticket.getId(), &cash);
    std::cout << "Paid " << receipt.getAmount() << " cents\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC, abstractmethod
from collections import deque
from datetime import datetime
from enum import Enum
from itertools import count
from typing import Dict, List, Optional


class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


class SpotType(Enum):
    SMALL = "small"
    COMPACT = "compact"
    LARGE = "large"

    @staticmethod
    def compatible(v: VehicleType) -> List["SpotType"]:
        # which spot types can host a vehicle type, in preferred order
        if v == VehicleType.BIKE:
            return [SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.CAR:
            return [SpotType.COMPACT, SpotType.LARGE]
        if v == VehicleType.TRUCK:
            return [SpotType.LARGE]
        raise ValueError(f"unknown type {v}")


class Vehicle(ABC):
    def __init__(self, plate_number: str, vehicle_type: VehicleType):
        self._plate_number = plate_number
        self._type = vehicle_type

    def get_plate(self) -> str: return self._plate_number
    def get_type(self) -> VehicleType: return self._type


class Bike(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.BIKE)


class Car(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.CAR)


class Truck(Vehicle):
    def __init__(self, plate: str): super().__init__(plate, VehicleType.TRUCK)


class VehicleFactory:
    # Factory Method: gates construct vehicles from hardware input
    @staticmethod
    def create(vehicle_type: VehicleType, plate: str) -> Vehicle:
        if vehicle_type == VehicleType.BIKE: return Bike(plate)
        if vehicle_type == VehicleType.CAR: return Car(plate)
        if vehicle_type == VehicleType.TRUCK: return Truck(plate)
        raise ValueError(f"unknown type {vehicle_type}")


class ParkingSpot:
    def __init__(self, spot_id: str, spot_type: SpotType):
        self._spot_id = spot_id
        self._type = spot_type
        self._occupied = False
        self._vehicle: Optional[Vehicle] = None
        self._lock = threading.Lock()

    def get_id(self) -> str: return self._spot_id
    def get_type(self) -> SpotType: return self._type

    def try_occupy(self, vehicle: Vehicle) -> bool:     # atomic claim
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            self._vehicle = vehicle
            return True

    def vacate(self) -> None:
        with self._lock:
            self._vehicle = None
            self._occupied = False


class ParkingFloor:
    def __init__(self, floor_number: int):
        self._floor_number = floor_number
        self._free_spots: Dict[SpotType, deque] = {t: deque() for t in SpotType}

    def add_spot(self, spot: ParkingSpot) -> None:
        self._free_spots[spot.get_type()].append(spot)

    def find_and_claim(self, vehicle_type: VehicleType, vehicle: Vehicle) -> Optional[ParkingSpot]:
        # pop candidates until one is atomically claimed
        for spot_type in SpotType.compatible(vehicle_type):
            queue = self._free_spots[spot_type]
            while queue:
                spot = queue.popleft()
                if spot.try_occupy(vehicle):
                    return spot      # claimed, done
                # lost the race for this spot; keep trying others
        return None                  # floor full for this type

    def release(self, spot: ParkingSpot) -> None:
        spot.vacate()
        self._free_spots[spot.get_type()].append(spot)  # back on the free list

    def get_floor_number(self) -> int: return self._floor_number


class SpotAllocationStrategy(ABC):
    @abstractmethod
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        ...  # returns a claimed spot, or None when the lot is full for this type


class PricingStrategy(ABC):
    @abstractmethod
    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        ...  # fee in cents


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool:
        ...


class CardGateway:
    @staticmethod
    def charge(card_token: str, amount_in_cents: int) -> bool:
        return card_token is not None and amount_in_cents > 0


class NearestFirstStrategy(SpotAllocationStrategy):
    def find_and_claim(self, floors: List[ParkingFloor], vehicle: Vehicle) -> Optional[ParkingSpot]:
        for floor in floors:                  # floors in gate-proximity order
            spot = floor.find_and_claim(vehicle.get_type(), vehicle)
            if spot is not None:
                return spot
        return None                           # whole lot full for this type


class HourlyPricing(PricingStrategy):
    _RATE = {VehicleType.BIKE: 100, VehicleType.CAR: 200, VehicleType.TRUCK: 400}  # cents per hour

    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        minutes = int((exit_time - ticket.get_entry_time()).total_seconds() // 60)
        hours = max(1, (minutes + 59) // 60)  # round up, minimum 1
        return hours * HourlyPricing._RATE[ticket.get_vehicle_type()]


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool:
        return True  # collected at the booth


class CardPayment(PaymentStrategy):
    def __init__(self, card_token: str):
        self._card_token = card_token

    def pay(self, amount_in_cents: int) -> bool:
        return CardGateway.charge(self._card_token, amount_in_cents)


class LotFullException(Exception):
    def __init__(self, vehicle_type: VehicleType):
        super().__init__(f"No free spot for {vehicle_type.name}")


class InvalidTicketException(Exception):
    def __init__(self, ticket_id: str):
        super().__init__(f"Unknown ticket {ticket_id}")


class PaymentFailedException(Exception):
    def __init__(self, ticket_id: str, fee: int):
        super().__init__(f"Payment of {fee} cents failed for {ticket_id}")


class Ticket:
    def __init__(self, ticket_id: str, vehicle: Vehicle, spot: ParkingSpot, entry_time: datetime):
        self._ticket_id = ticket_id
        self._plate_number = vehicle.get_plate()
        self._vehicle_type = vehicle.get_type()
        self._spot_id = spot.get_id()
        self._entry_time = entry_time

    def get_id(self) -> str: return self._ticket_id
    def get_vehicle_type(self) -> VehicleType: return self._vehicle_type
    def get_spot_id(self) -> str: return self._spot_id
    def get_entry_time(self) -> datetime: return self._entry_time


class Receipt:
    def __init__(self, ticket_id: str, amount_in_cents: int, exit_time: datetime):
        self._ticket_id = ticket_id
        self._amount_in_cents = amount_in_cents
        self._exit_time = exit_time

    def get_amount(self) -> int: return self._amount_in_cents


class ParkingLot:
    def __init__(self, allocator: SpotAllocationStrategy, pricing: PricingStrategy):
        self._floors: List[ParkingFloor] = []
        self._allocator = allocator
        self._pricing = pricing
        self._active_tickets: Dict[str, Ticket] = {}
        self._spot_index: Dict[str, ParkingSpot] = {}
        self._ticket_seq = count(1001)
        self._lock = threading.Lock()

    def add_floor(self, floor: ParkingFloor, spots: List[ParkingSpot]) -> None:
        for s in spots:
            floor.add_spot(s)
            self._spot_index[s.get_id()] = s
        self._floors.append(floor)

    def park_vehicle(self, vehicle: Vehicle) -> Ticket:
        spot = self._allocator.find_and_claim(self._floors, vehicle)
        if spot is None:
            raise LotFullException(vehicle.get_type())
        with self._lock:
            ticket_id = f"T-{next(self._ticket_seq)}"
        ticket = Ticket(ticket_id, vehicle, spot, datetime.now())
        self._active_tickets[ticket.get_id()] = ticket
        return ticket

    def unpark_vehicle(self, ticket_id: str, payment: PaymentStrategy) -> Receipt:
        ticket = self._active_tickets.get(ticket_id)
        if ticket is None:
            raise InvalidTicketException(ticket_id)
        now = datetime.now()
        fee = self._pricing.calculate(ticket, now)
        if not payment.pay(fee):
            raise PaymentFailedException(ticket_id, fee)
        self._active_tickets.pop(ticket_id, None)   # close the ticket
        spot = self._spot_index[ticket.get_spot_id()]
        for floor in self._floors:                  # release back to its floor
            if self._spot_on_floor(floor, spot):
                floor.release(spot)
                break
        return Receipt(ticket_id, fee, now)

    @staticmethod
    def _spot_on_floor(floor: ParkingFloor, spot: ParkingSpot) -> bool:
        return spot.get_id().startswith(f"F{floor.get_floor_number()}-")


def main() -> None:
    lot = ParkingLot(NearestFirstStrategy(), HourlyPricing())

    f1 = ParkingFloor(1)
    lot.add_floor(f1, [
        ParkingSpot("F1-S1", SpotType.SMALL),
        ParkingSpot("F1-C1", SpotType.COMPACT),
        ParkingSpot("F1-L1", SpotType.LARGE),
    ])

    car = VehicleFactory.create(VehicleType.CAR, "KA-01-1234")
    ticket = lot.park_vehicle(car)
    print(f"Parked at {ticket.get_spot_id()}")

    receipt = lot.unpark_vehicle(ticket.get_id(), CashPayment())
    print(f"Paid {receipt.get_amount()} cents")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"time"
)

type VehicleType int

const (
	VehicleBike VehicleType = iota
	VehicleCar
	VehicleTruck
)

func (v VehicleType) String() string {
	switch v {
	case VehicleBike:
		return "BIKE"
	case VehicleCar:
		return "CAR"
	case VehicleTruck:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type SpotType int

const (
	SpotSmall SpotType = iota
	SpotCompact
	SpotLarge
)

var AllSpotTypes = []SpotType{SpotSmall, SpotCompact, SpotLarge}

func (s SpotType) String() string {
	switch s {
	case SpotSmall:
		return "SMALL"
	case SpotCompact:
		return "COMPACT"
	case SpotLarge:
		return "LARGE"
	}
	return "UNKNOWN"
}

func Compatible(v VehicleType) []SpotType {
	switch v {
	case VehicleBike:
		return []SpotType{SpotSmall, SpotCompact, SpotLarge}
	case VehicleCar:
		return []SpotType{SpotCompact, SpotLarge}
	case VehicleTruck:
		return []SpotType{SpotLarge}
	}
	panic(fmt.Sprintf("unknown type %d", int(v)))
}

type Vehicle interface {
	GetPlate() string
	GetType() VehicleType
}

type baseVehicle struct {
	plateNumber string
	vehicleType VehicleType
}

func (b *baseVehicle) GetPlate() string     { return b.plateNumber }
func (b *baseVehicle) GetType() VehicleType { return b.vehicleType }

type Bike struct{ baseVehicle }

func NewBike(plate string) *Bike { return &Bike{baseVehicle{plate, VehicleBike}} }

type Car struct{ baseVehicle }

func NewCar(plate string) *Car { return &Car{baseVehicle{plate, VehicleCar}} }

type Truck struct{ baseVehicle }

func NewTruck(plate string) *Truck { return &Truck{baseVehicle{plate, VehicleTruck}} }

type VehicleFactory struct{}

func (VehicleFactory) Create(t VehicleType, plate string) (Vehicle, error) {
	switch t {
	case VehicleBike:
		return NewBike(plate), nil
	case VehicleCar:
		return NewCar(plate), nil
	case VehicleTruck:
		return NewTruck(plate), nil
	}
	return nil, fmt.Errorf("unknown type %d", int(t))
}

type ParkingSpot struct {
	spotID   string
	spotType SpotType
	occupied int32
	mu       sync.Mutex
	vehicle  Vehicle
}

func NewParkingSpot(spotID string, spotType SpotType) *ParkingSpot {
	return &ParkingSpot{spotID: spotID, spotType: spotType}
}

func (s *ParkingSpot) GetID() string     { return s.spotID }
func (s *ParkingSpot) GetType() SpotType { return s.spotType }

func (s *ParkingSpot) TryOccupy(v Vehicle) bool {
	if atomic.CompareAndSwapInt32(&s.occupied, 0, 1) {
		s.mu.Lock()
		s.vehicle = v
		s.mu.Unlock()
		return true
	}
	return false
}

func (s *ParkingSpot) Vacate() {
	s.mu.Lock()
	s.vehicle = nil
	s.mu.Unlock()
	atomic.StoreInt32(&s.occupied, 0)
}

type ParkingFloor struct {
	floorNumber int
	mu          sync.Mutex
	freeSpots   map[SpotType][]*ParkingSpot
}

func NewParkingFloor(floorNumber int) *ParkingFloor {
	f := &ParkingFloor{floorNumber: floorNumber, freeSpots: map[SpotType][]*ParkingSpot{}}
	for _, t := range AllSpotTypes {
		f.freeSpots[t] = nil
	}
	return f
}

func (f *ParkingFloor) AddSpot(spot *ParkingSpot) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.freeSpots[spot.GetType()] = append(f.freeSpots[spot.GetType()], spot)
}

func (f *ParkingFloor) poll(t SpotType) *ParkingSpot {
	f.mu.Lock()
	defer f.mu.Unlock()
	queue := f.freeSpots[t]
	if len(queue) == 0 {
		return nil
	}
	f.freeSpots[t] = queue[1:]
	return queue[0]
}

func (f *ParkingFloor) FindAndClaim(vType VehicleType, v Vehicle) *ParkingSpot {
	for _, sType := range Compatible(vType) {
		for spot := f.poll(sType); spot != nil; spot = f.poll(sType) {
			if spot.TryOccupy(v) {
				return spot
			}
		}
	}
	return nil
}

func (f *ParkingFloor) Release(spot *ParkingSpot) {
	spot.Vacate()
	f.AddSpot(spot)
}

func (f *ParkingFloor) GetFloorNumber() int { return f.floorNumber }

type SpotAllocationStrategy interface {
	FindAndClaim(floors []*ParkingFloor, vehicle Vehicle) *ParkingSpot
}

type PricingStrategy interface {
	Calculate(ticket *Ticket, exitTime time.Time) int
}

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type NearestFirstStrategy struct{}

func (NearestFirstStrategy) FindAndClaim(floors []*ParkingFloor, v Vehicle) *ParkingSpot {
	for _, floor := range floors {
		if spot := floor.FindAndClaim(v.GetType(), v); spot != nil {
			return spot
		}
	}
	return nil
}

type HourlyPricing struct{}

var hourlyRate = map[VehicleType]int{
	VehicleBike:  100,
	VehicleCar:   200,
	VehicleTruck: 400,
}

func (HourlyPricing) Calculate(ticket *Ticket, exitTime time.Time) int {
	minutes := int64(exitTime.Sub(ticket.GetEntryTime()) / time.Minute)
	hours := maxInt64(1, (minutes+59)/60)
	return int(hours) * hourlyRate[ticket.GetVehicleType()]
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

type CardPayment struct {
	cardToken string
}

func NewCardPayment(cardToken string) *CardPayment { return &CardPayment{cardToken: cardToken} }

func (c *CardPayment) Pay(amountInCents int) bool {
	return CardGateway{}.Charge(c.cardToken, amountInCents)
}

type CardGateway struct{}

func (CardGateway) Charge(cardToken string, amountInCents int) bool {
	return cardToken != "" && amountInCents > 0
}

type Ticket struct {
	ticketID    string
	plateNumber string
	vehicleType VehicleType
	spotID      string
	entryTime   time.Time
}

func NewTicket(ticketID string, v Vehicle, spot *ParkingSpot, entryTime time.Time) *Ticket {
	return &Ticket{
		ticketID:    ticketID,
		plateNumber: v.GetPlate(),
		vehicleType: v.GetType(),
		spotID:      spot.GetID(),
		entryTime:   entryTime,
	}
}

func (t *Ticket) GetID() string               { return t.ticketID }
func (t *Ticket) GetVehicleType() VehicleType { return t.vehicleType }
func (t *Ticket) GetSpotID() string           { return t.spotID }
func (t *Ticket) GetEntryTime() time.Time     { return t.entryTime }

type Receipt struct {
	ticketID      string
	amountInCents int
	exitTime      time.Time
}

func NewReceipt(ticketID string, amountInCents int, exitTime time.Time) *Receipt {
	return &Receipt{ticketID: ticketID, amountInCents: amountInCents, exitTime: exitTime}
}

func (r *Receipt) GetAmount() int { return r.amountInCents }

type ParkingLot struct {
	mu            sync.Mutex
	floors        []*ParkingFloor
	allocator     SpotAllocationStrategy
	pricing       PricingStrategy
	activeTickets map[string]*Ticket
	spotIndex     map[string]*ParkingSpot
	ticketSeq     int64
}

func NewParkingLot(allocator SpotAllocationStrategy, pricing PricingStrategy) *ParkingLot {
	return &ParkingLot{
		allocator:     allocator,
		pricing:       pricing,
		activeTickets: map[string]*Ticket{},
		spotIndex:     map[string]*ParkingSpot{},
		ticketSeq:     1000,
	}
}

func (l *ParkingLot) AddFloor(floor *ParkingFloor, spots []*ParkingSpot) {
	l.mu.Lock()
	defer l.mu.Unlock()
	for _, s := range spots {
		floor.AddSpot(s)
		l.spotIndex[s.GetID()] = s
	}
	l.floors = append(l.floors, floor)
}

func (l *ParkingLot) snapshot() []*ParkingFloor {
	l.mu.Lock()
	defer l.mu.Unlock()
	return append([]*ParkingFloor(nil), l.floors...)
}

func (l *ParkingLot) ParkVehicle(v Vehicle) (*Ticket, error) {
	spot := l.allocator.FindAndClaim(l.snapshot(), v)
	if spot == nil {
		return nil, &LotFullError{VehicleType: v.GetType()}
	}
	id := fmt.Sprintf("T-%d", atomic.AddInt64(&l.ticketSeq, 1))
	t := NewTicket(id, v, spot, time.Now())
	l.mu.Lock()
	l.activeTickets[t.GetID()] = t
	l.mu.Unlock()
	return t, nil
}

func (l *ParkingLot) UnparkVehicle(ticketID string, payment PaymentStrategy) (*Receipt, error) {
	l.mu.Lock()
	t, ok := l.activeTickets[ticketID]
	l.mu.Unlock()
	if !ok {
		return nil, &InvalidTicketError{TicketID: ticketID}
	}
	now := time.Now()
	fee := l.pricing.Calculate(t, now)
	if !payment.Pay(fee) {
		return nil, &PaymentFailedError{TicketID: ticketID, Fee: fee}
	}
	l.mu.Lock()
	delete(l.activeTickets, ticketID)
	spot := l.spotIndex[t.GetSpotID()]
	l.mu.Unlock()
	for _, f := range l.snapshot() {
		if spotOnFloor(f, spot) {
			f.Release(spot)
			break
		}
	}
	return NewReceipt(ticketID, fee, now), nil
}

func spotOnFloor(f *ParkingFloor, s *ParkingSpot) bool {
	return strings.HasPrefix(s.GetID(), fmt.Sprintf("F%d-", f.GetFloorNumber()))
}

type LotFullError struct {
	VehicleType VehicleType
}

func (e *LotFullError) Error() string { return "No free spot for " + e.VehicleType.String() }

type InvalidTicketError struct {
	TicketID string
}

func (e *InvalidTicketError) Error() string { return "Unknown ticket " + e.TicketID }

type PaymentFailedError struct {
	TicketID string
	Fee      int
}

func (e *PaymentFailedError) Error() string {
	return fmt.Sprintf("Payment of %d cents failed for %s", e.Fee, e.TicketID)
}

func main() {
	lot := NewParkingLot(NearestFirstStrategy{}, HourlyPricing{})

	f1 := NewParkingFloor(1)
	lot.AddFloor(f1, []*ParkingSpot{
		NewParkingSpot("F1-S1", SpotSmall),
		NewParkingSpot("F1-C1", SpotCompact),
		NewParkingSpot("F1-L1", SpotLarge),
	})

	car, err := VehicleFactory{}.Create(VehicleCar, "KA-01-1234")
	if err != nil {
		fmt.Println(err)
		return
	}
	ticket, err := lot.ParkVehicle(car)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println("Parked at " + ticket.GetSpotID())

	receipt, err := lot.UnparkVehicle(ticket.GetID(), CashPayment{})
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("Paid %d cents\n", receipt.GetAmount())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ParkingLot lot = new ParkingLot(new NearestFirstStrategy(), new HourlyPricing());

        ParkingFloor f1 = new ParkingFloor(1);
        lot.AddFloor(f1, new List<ParkingSpot>
        {
            new ParkingSpot("F1-S1", SpotType.SMALL),
            new ParkingSpot("F1-C1", SpotType.COMPACT),
            new ParkingSpot("F1-L1", SpotType.LARGE)
        });

        Vehicle car = VehicleFactory.Create(VehicleType.CAR, "KA-01-1234");
        Ticket ticket = lot.ParkVehicle(car);
        Console.WriteLine("Parked at " + ticket.SpotId);

        Receipt receipt = lot.UnparkVehicle(ticket.Id, new CashPayment());
        Console.WriteLine("Paid " + receipt.Amount + " cents");
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

enum SpotType { SMALL, COMPACT, LARGE }

static class SpotTypes
{
    public static readonly SpotType[] All = { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };

    public static SpotType[] Compatible(VehicleType v)
    {
        switch (v)
        {
            case VehicleType.BIKE: return new[] { SpotType.SMALL, SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.CAR: return new[] { SpotType.COMPACT, SpotType.LARGE };
            case VehicleType.TRUCK: return new[] { SpotType.LARGE };
            default: throw new ArgumentException("unknown type " + v);
        }
    }
}

abstract class Vehicle
{
    private readonly string plateNumber;
    private readonly VehicleType type;

    protected Vehicle(string plateNumber, VehicleType type)
    {
        this.plateNumber = plateNumber;
        this.type = type;
    }

    public string Plate { get { return plateNumber; } }
    public VehicleType Type { get { return type; } }
}

class Bike : Vehicle
{
    public Bike(string plate) : base(plate, VehicleType.BIKE) { }
}

class Car : Vehicle
{
    public Car(string plate) : base(plate, VehicleType.CAR) { }
}

class Truck : Vehicle
{
    public Truck(string plate) : base(plate, VehicleType.TRUCK) { }
}

static class VehicleFactory
{
    public static Vehicle Create(VehicleType type, string plate)
    {
        switch (type)
        {
            case VehicleType.BIKE: return new Bike(plate);
            case VehicleType.CAR: return new Car(plate);
            case VehicleType.TRUCK: return new Truck(plate);
            default: throw new ArgumentException("unknown type " + type);
        }
    }
}

class ParkingSpot
{
    private readonly string spotId;
    private readonly SpotType type;
    private int occupied;
    private volatile Vehicle vehicle;

    public ParkingSpot(string spotId, SpotType type)
    {
        this.spotId = spotId;
        this.type = type;
    }

    public string Id { get { return spotId; } }
    public SpotType Type { get { return type; } }

    public bool TryOccupy(Vehicle v)
    {
        if (Interlocked.CompareExchange(ref occupied, 1, 0) == 0)
        {
            vehicle = v;
            return true;
        }
        return false;
    }

    public void Vacate()
    {
        vehicle = null;
        Interlocked.Exchange(ref occupied, 0);
    }
}

class ParkingFloor
{
    private readonly int floorNumber;
    private readonly Dictionary<SpotType, ConcurrentQueue<ParkingSpot>> freeSpots = new Dictionary<SpotType, ConcurrentQueue<ParkingSpot>>();

    public ParkingFloor(int floorNumber)
    {
        this.floorNumber = floorNumber;
        foreach (SpotType t in SpotTypes.All)
            freeSpots[t] = new ConcurrentQueue<ParkingSpot>();
    }

    public void AddSpot(ParkingSpot spot) { freeSpots[spot.Type].Enqueue(spot); }

    public ParkingSpot FindAndClaim(VehicleType vType, Vehicle v)
    {
        foreach (SpotType sType in SpotTypes.Compatible(vType))
        {
            ConcurrentQueue<ParkingSpot> queue = freeSpots[sType];
            ParkingSpot spot;
            while (queue.TryDequeue(out spot))
            {
                if (spot.TryOccupy(v)) return spot;
            }
        }
        return null;
    }

    public void Release(ParkingSpot spot)
    {
        spot.Vacate();
        freeSpots[spot.Type].Enqueue(spot);
    }

    public int FloorNumber { get { return floorNumber; } }
}

interface SpotAllocationStrategy
{
    ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle vehicle);
}

interface PricingStrategy
{
    int Calculate(Ticket ticket, DateTime exitTime);
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

class NearestFirstStrategy : SpotAllocationStrategy
{
    public ParkingSpot FindAndClaim(List<ParkingFloor> floors, Vehicle v)
    {
        foreach (ParkingFloor floor in floors)
        {
            ParkingSpot spot = floor.FindAndClaim(v.Type, v);
            if (spot != null) return spot;
        }
        return null;
    }
}

class HourlyPricing : PricingStrategy
{
    private static readonly Dictionary<VehicleType, int> Rate = new Dictionary<VehicleType, int>
    {
        { VehicleType.BIKE, 100 },
        { VehicleType.CAR, 200 },
        { VehicleType.TRUCK, 400 }
    };

    public int Calculate(Ticket ticket, DateTime exitTime)
    {
        long minutes = (long)(exitTime - ticket.EntryTime).TotalMinutes;
        long hours = Math.Max(1L, (minutes + 59) / 60);
        return (int)hours * Rate[ticket.VehicleType];
    }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

class CardPayment : PaymentStrategy
{
    private readonly string cardToken;

    public CardPayment(string cardToken) { this.cardToken = cardToken; }

    public bool Pay(int amountInCents)
    {
        return CardGateway.Charge(cardToken, amountInCents);
    }
}

static class CardGateway
{
    public static bool Charge(string cardToken, int amountInCents)
    {
        return cardToken != null && amountInCents > 0;
    }
}

sealed class Ticket
{
    private readonly string ticketId;
    private readonly string plateNumber;
    private readonly VehicleType vehicleType;
    private readonly string spotId;
    private readonly DateTime entryTime;

    public Ticket(string ticketId, Vehicle v, ParkingSpot spot, DateTime entryTime)
    {
        this.ticketId = ticketId;
        this.plateNumber = v.Plate;
        this.vehicleType = v.Type;
        this.spotId = spot.Id;
        this.entryTime = entryTime;
    }

    public string Id { get { return ticketId; } }
    public VehicleType VehicleType { get { return vehicleType; } }
    public string SpotId { get { return spotId; } }
    public DateTime EntryTime { get { return entryTime; } }
}

sealed class Receipt
{
    private readonly string ticketId;
    private readonly int amountInCents;
    private readonly DateTime exitTime;

    public Receipt(string ticketId, int amountInCents, DateTime exitTime)
    {
        this.ticketId = ticketId;
        this.amountInCents = amountInCents;
        this.exitTime = exitTime;
    }

    public int Amount { get { return amountInCents; } }
}

class ParkingLot
{
    private readonly List<ParkingFloor> floors = new List<ParkingFloor>();
    private readonly object floorsLock = new object();
    private readonly SpotAllocationStrategy allocator;
    private readonly PricingStrategy pricing;
    private readonly ConcurrentDictionary<string, Ticket> activeTickets = new ConcurrentDictionary<string, Ticket>();
    private readonly ConcurrentDictionary<string, ParkingSpot> spotIndex = new ConcurrentDictionary<string, ParkingSpot>();
    private long ticketSeq = 1000;

    public ParkingLot(SpotAllocationStrategy allocator, PricingStrategy pricing)
    {
        this.allocator = allocator;
        this.pricing = pricing;
    }

    public void AddFloor(ParkingFloor floor, List<ParkingSpot> spots)
    {
        foreach (ParkingSpot s in spots)
        {
            floor.AddSpot(s);
            spotIndex[s.Id] = s;
        }
        lock (floorsLock) { floors.Add(floor); }
    }

    private List<ParkingFloor> Snapshot()
    {
        lock (floorsLock) { return new List<ParkingFloor>(floors); }
    }

    public Ticket ParkVehicle(Vehicle v)
    {
        ParkingSpot spot = allocator.FindAndClaim(Snapshot(), v);
        if (spot == null) throw new LotFullException(v.Type);
        Ticket t = new Ticket("T-" + Interlocked.Increment(ref ticketSeq), v, spot, DateTime.UtcNow);
        activeTickets[t.Id] = t;
        return t;
    }

    public Receipt UnparkVehicle(string ticketId, PaymentStrategy payment)
    {
        Ticket t;
        if (!activeTickets.TryGetValue(ticketId, out t)) throw new InvalidTicketException(ticketId);
        DateTime now = DateTime.UtcNow;
        int fee = pricing.Calculate(t, now);
        if (!payment.Pay(fee)) throw new PaymentFailedException(ticketId, fee);
        Ticket removed;
        activeTickets.TryRemove(ticketId, out removed);
        ParkingSpot spot = spotIndex[t.SpotId];
        foreach (ParkingFloor f in Snapshot())
        {
            if (SpotOnFloor(f, spot))
            {
                f.Release(spot);
                break;
            }
        }
        return new Receipt(ticketId, fee, now);
    }

    private static bool SpotOnFloor(ParkingFloor f, ParkingSpot s)
    {
        return s.Id.StartsWith("F" + f.FloorNumber + "-", StringComparison.Ordinal);
    }
}

class LotFullException : Exception
{
    public LotFullException(VehicleType type) : base("No free spot for " + type) { }
}

class InvalidTicketException : Exception
{
    public InvalidTicketException(string ticketId) : base("Unknown ticket " + ticketId) { }
}

class PaymentFailedException : Exception
{
    public PaymentFailedException(string ticketId, int fee) : base("Payment of " + fee + " cents failed for " + ticketId) { }
}

```

---

## 24. Folder Structure

**java**

```java
parkinglot/
├── ParkingLot.java              // the facade and coordinator
├── Demo.java                    // runnable entry point
├── model/
│   ├── VehicleType.java
│   ├── SpotType.java            // includes the compatibility table
│   ├── Vehicle.java             // abstract base
│   ├── Bike.java  Car.java  Truck.java
│   ├── VehicleFactory.java
│   ├── ParkingSpot.java         // atomic occupancy
│   ├── ParkingFloor.java        // per type free lists
│   ├── Ticket.java              // immutable stay record
│   └── Receipt.java
├── strategy/
│   ├── SpotAllocationStrategy.java
│   ├── NearestFirstStrategy.java
│   ├── PricingStrategy.java
│   ├── HourlyPricing.java
│   ├── PaymentStrategy.java
│   ├── CashPayment.java
│   └── CardPayment.java
└── exception/
    ├── LotFullException.java
    ├── InvalidTicketException.java
    └── PaymentFailedException.java
```

**python**

```python
parkinglot/
├── parking_lot.py               # the facade and coordinator
├── demo.py                      # runnable entry point
├── model/
│   ├── vehicle_type.py
│   ├── spot_type.py             # includes the compatibility table
│   ├── vehicle.py               # abstract base, plus Bike, Car, Truck
│   ├── vehicle_factory.py
│   ├── parking_spot.py          # atomic occupancy
│   ├── parking_floor.py         # per type free lists
│   ├── ticket.py                # immutable stay record
│   └── receipt.py
├── strategy/
│   ├── spot_allocation_strategy.py
│   ├── nearest_first_strategy.py
│   ├── pricing_strategy.py
│   ├── hourly_pricing.py
│   ├── payment_strategy.py
│   ├── cash_payment.py
│   └── card_payment.py
└── exception/
    └── errors.py                # LotFullError, InvalidTicketError, PaymentFailedError
```

**cpp**

```cpp
parkinglot/
├── ParkingLot.h / ParkingLot.cpp        // the facade and coordinator
├── main.cpp                             // runnable entry point
├── model/
│   ├── VehicleType.h
│   ├── SpotType.h                       // includes the compatibility table
│   ├── Vehicle.h                        // abstract base
│   ├── Bike.h  Car.h  Truck.h
│   ├── VehicleFactory.h
│   ├── ParkingSpot.h                    // atomic occupancy
│   ├── ParkingFloor.h                   // per type free lists
│   ├── Ticket.h                         // immutable stay record
│   └── Receipt.h
├── strategy/
│   ├── SpotAllocationStrategy.h
│   ├── NearestFirstStrategy.h
│   ├── PricingStrategy.h
│   ├── HourlyPricing.h
│   ├── PaymentStrategy.h
│   ├── CashPayment.h
│   └── CardPayment.h
└── exception/
    ├── LotFullException.h
    ├── InvalidTicketException.h
    └── PaymentFailedException.h
```

**csharp**

```csharp
parkinglot/
├── ParkingLot.cs                // the facade and coordinator
├── Program.cs                   // runnable entry point
├── model/
│   ├── VehicleType.cs
│   ├── SpotType.cs              // includes the compatibility table
│   ├── Vehicle.cs               // abstract base, plus Bike, Car, Truck
│   ├── VehicleFactory.cs
│   ├── ParkingSpot.cs           // atomic occupancy
│   ├── ParkingFloor.cs          // per type free lists
│   ├── Ticket.cs                // immutable stay record
│   └── Receipt.cs
├── strategy/
│   ├── SpotAllocationStrategy.cs
│   ├── NearestFirstStrategy.cs
│   ├── PricingStrategy.cs
│   ├── HourlyPricing.cs
│   ├── PaymentStrategy.cs
│   ├── CashPayment.cs
│   └── CardPayment.cs
└── exception/
    └── Errors.cs                // LotFullError, InvalidTicketError, PaymentFailedError
```

**go**

```go
parkinglot/
├── parking_lot.go               // the facade and coordinator
├── main.go                      // runnable entry point
├── model/
│   ├── vehicle_type.go
│   ├── spot_type.go             // includes the compatibility table
│   ├── vehicle.go               // abstract base, plus Bike, Car, Truck
│   ├── vehicle_factory.go
│   ├── parking_spot.go          // atomic occupancy
│   ├── parking_floor.go         // per type free lists
│   ├── ticket.go                // immutable stay record
│   └── receipt.go
├── strategy/
│   ├── spot_allocation_strategy.go
│   ├── nearest_first_strategy.go
│   ├── pricing_strategy.go
│   ├── hourly_pricing.go
│   ├── payment_strategy.go
│   ├── cash_payment.go
│   └── card_payment.go
└── exception/
    └── errors.go                // LotFullError, InvalidTicketError, PaymentFailedError
```

---

## 25. Interview Discussion Points

1. Open with the actors and the two flows, entry and exit; everything hangs off them
2. Identify allocation and pricing as the volatile policies and abstract exactly those
3. Make the spot the unit of contention and show tryOccupy as one compare and set
4. Explain why findAndClaim merges search and claim: it removes the find-then-take race window
5. **Walk the exit ordering:** price, pay, then release; never free a spot before money clears
6. Show the per type free lists and why allocation is O(1) instead of scanning floors
7. Mention the lost ticket and duplicate exit cases before being asked
8. **Close with the extension story:** reservations, EV spots, and plate recognition all reuse the same contracts

---

## 26. Trade-offs and Alternative Designs

The parts below take this one piece at a time, beginning with **Free lists versus scanning for allocation**.

### 26.1 Free lists versus scanning for allocation

Scanning floors per arrival is simple but O(S) under load. Per type concurrent free lists give O(1) allocation at the cost of maintaining them on release. For thousands of spots the lists win decisively.

### 26.2 Compare and set spots versus floor level locks

A lock per floor is easier to reason about but serialises every arrival on that floor. CAS per spot allows gates to proceed in parallel and only contend on the exact same spot, which is rare.

### 26.3 Ticket ids versus plate keyed stays

Paper tickets are the classic interview model and support anonymous parking. Plate recognition removes ticket loss entirely but adds camera infrastructure and a privacy discussion. The core flows are identical either way.

### 26.4 Upgrade policy versus strict spot matching

Letting cars take large spots improves utilisation but can starve trucks at peak times. A reserved quota per type is a middle ground, and because allocation is a strategy, all three policies are drop in swaps.

### 26.5 Singleton lot versus injected instance

A singleton guarantees one source of truth but hides dependencies and hurts tests. Constructing one instance and injecting it keeps the same guarantee with better testability; say this trade off out loud.

---

## 27. Production Considerations and Best Practices

- **Persistence first:** tickets and spot states in a database with transactional exit settlement, so restarts never lose stays
- **Idempotent payments:** retries carry the ticket id as an idempotency key so a driver is never double charged
- **Gate hardware faults:** if the barrier fails after payment, the receipt is proof; staff override uses the closed ticket record
- **Monitoring:** occupancy per type, allocation failures, payment failure rates, and gate latencies on dashboards
- **Reconciliation:** nightly job matches payments to closed tickets and flags mismatches
- **Capacity planning:** counters feed a FULL sign well before literal exhaustion, keeping cars from queueing inside
- **Testing:** a concurrency test that storms one remaining spot from many threads and asserts exactly one ticket is issued
- **Graceful degradation:** if pricing config fails to load, fall back to a safe default rate and alert, never free parking by accident

> Model the contention point, abstract the policies, and keep money and state changes in one transaction. That is the parking lot in one sentence.
