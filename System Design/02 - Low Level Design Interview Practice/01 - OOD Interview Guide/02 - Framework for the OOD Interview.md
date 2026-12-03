# Framework for the OOD Interview

*Low Level Design Interview Practice › OOD Interview Guide*

Difficulty: **N/A** · Asked: **High** · Companies: Google, Amazon, Microsoft, Meta · Full Access

Source: https://algorithmxlr8.io/lld-problems/framework-for-ood-interview

## Content

## 1. Why You Need a Framework

**Under interview pressure, you do not rise to the occasion, you fall to your preparation.** A framework is a fixed sequence of steps you run every single time, so no nerves, no blank page, and no forgotten sections.

![](../images/framework-for-ood-interview/1783110416300-18099966.png)

The seven steps below fit any OOD problem, from a parking lot to a chess game. **The order matters:** each step produces exactly the input the next one needs, and interviewers recognise the discipline immediately.

> Same seven steps, every problem, every time. The framework is the answer to "where do I start?"

---

## 2. Step 1: Clarify Requirements

**Spend the first five minutes asking questions, and say why: designing the wrong thing perfectly still fails.** Your questions come from four buckets.

![](../images/framework-for-ood-interview/1783110417858-318302754.png)

- **Actors:** who uses this? A parking lot has drivers, gates, and admins; an ATM has customers, the bank, and operators
- **Features:** which operations are in scope? Withdraw only, or deposits too? One floor or many?
- **Scale:** one machine or a fleet? In memory or persistent? This decides how much you must design
- **Constraints:** money handling, concurrency, limits, denominations, anything with sharp edges

**Close the step by stating your assumptions out loud** and writing the agreed feature list in a corner. That list is your contract; everything you build maps back to it.

---

## 3. Step 2: Identify the Core Objects

**Underline the nouns in the requirements: each meaningful noun is a candidate class, and the verbs attached to it become its methods.** This one technique reliably produces a solid first draft of the model.

![](../images/framework-for-ood-interview/1783110419604-677756664.png)

From "vehicles park in spots and receive a ticket" you get **Vehicle, ParkingSpot, and Ticket as classes, and park() as the operation** that connects them. Filter out nouns that are just data, like colour, and merge synonyms, like car and vehicle.

- **Keep:** nouns with behaviour or identity: Machine, Spot, Ticket, Account
- **Demote to fields:** nouns that are pure data: price, plate number, expiry
- **Add the invisible ones:** coordinators and policies the text never names, like Inventory or PricingStrategy

> One class, one responsibility. If you cannot state a class job in one sentence, split it.

---

## 4. Step 3: Define the Relationships

**Now connect the objects, choosing the relationship deliberately.** A simple decision path picks the right one every time.

![](../images/framework-for-ood-interview/1783110421206-978358987.png)

1. **Does the part die with the owner?** Composition: a floor cannot outlive its lot
2. **Held but independently alive?** Aggregation: a spot holds a vehicle that will leave
3. **Is it a kind of the other?** Inheritance: a Car is a Vehicle
4. **Just calls it?** Association: the ATM uses the BankService

**Say the relationship words out loud as you draw:** "the lot composes floors, a spot aggregates its vehicle". This vocabulary is precisely what the interviewer is listening for in this step.

---

## 5. Step 4: Choose Patterns, With Reasons

**Patterns are chosen by symptom, not by fashion.** Look at what the problem keeps doing to you, and let that pick the pattern.

![](../images/framework-for-ood-interview/1783110422944-466690079.png)

- **Behaviour changes by mode:** the same button does different things at different times. State pattern
- **A policy that will change:** pricing, allocation, payment. Strategy behind an interface
- **A family of things to construct:** vehicles, pieces, transactions. Factory method
- **Things reacting to events:** displays, printers, alerts. Observer
- **A request that cascades:** note denominations, approval levels. Chain of Responsibility

**Then justify in one sentence:** "I am using State because pressing A1 must behave differently before and after money is inserted." A pattern with a reason scores; a pattern without one costs.

---

## 6. Step 5: Sketch the UML

**A small class diagram is your design made visible, and your checklist for the coding step.** Draw boxes for the core classes, mark the interfaces, and arrow the relationships you chose.

![](../images/framework-for-ood-interview/1783110424614-974631364.png)

Keep it to **six to ten classes**. Attributes and methods only for the interesting ones, the context and the interfaces. The diagram is a conversation piece, not a specification: expect the interviewer to point at it and ask "why this arrow?"

- **Mark interfaces** explicitly, they carry the design
- **Show the pattern in the picture:** a state hierarchy hanging off the context is instantly readable
- **Leave room:** you will add a class or two while coding, and that is normal

---

## 7. Step 6: Write the Code, in the Right Order

**Code in dependency order, so everything you write compiles against what already exists.** This ordering also front loads the easy wins while your nerves settle.

![](../images/framework-for-ood-interview/1783110426275-98847102.png)

**java**

```java
import java.time.Duration;
import java.time.Instant;

public class Main {
    // 1. enums: the vocabulary
    enum VehicleType { BIKE, CAR, TRUCK }

    // 2. data classes: small and immutable
    static final class Ticket {
        private final String id;
        private final int spotId;
        private final Instant entryTime;

        Ticket(String id, int spotId, Instant entryTime) {
            this.id = id;
            this.spotId = spotId;
            this.entryTime = entryTime;
        }

        String getId() { return id; }
        int getSpotId() { return spotId; }
        Instant getEntryTime() { return entryTime; }
    }

    // 3. interfaces: the contracts the design hangs on
    interface PricingStrategy { int calculate(Ticket t, Instant exit); }

    static class HourlyPricing implements PricingStrategy {
        private final int ratePerHour;

        HourlyPricing(int ratePerHour) { this.ratePerHour = ratePerHour; }

        public int calculate(Ticket t, Instant exit) {
            long minutes = Duration.between(t.getEntryTime(), exit).toMinutes();
            long hours = Math.max(1, (minutes + 59) / 60);
            return (int) (hours * ratePerHour);
        }
    }

    // 4. core classes: where the real logic lives
    static class ParkingLot {
        private final VehicleType[] spots;
        private final PricingStrategy pricing;
        private int nextTicket = 1;

        ParkingLot(int capacity, PricingStrategy pricing) {
            this.spots = new VehicleType[capacity];
            this.pricing = pricing;
        }

        Ticket park(VehicleType type, Instant entry) {
            for (int i = 0; i < spots.length; i++) {
                if (spots[i] == null) {
                    spots[i] = type;
                    return new Ticket("T" + nextTicket++, i + 1, entry);
                }
            }
            throw new IllegalStateException("Lot is full");
        }

        int unpark(Ticket t, Instant exit) {
            spots[t.getSpotId() - 1] = null;
            return pricing.calculate(t, exit);
        }
    }

    // 5. a tiny demo main that walks the happy path end to end
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot(2, new HourlyPricing(20));
        Instant entry = Instant.ofEpochSecond(0);
        Ticket car = lot.park(VehicleType.CAR, entry);
        System.out.println("CAR parked at spot " + car.getSpotId() + " with ticket " + car.getId());
        Ticket bike = lot.park(VehicleType.BIKE, entry);
        System.out.println("BIKE parked at spot " + bike.getSpotId() + " with ticket " + bike.getId());
        int fee = lot.unpark(car, entry.plusSeconds(2 * 3600 + 15 * 60));
        System.out.println("Ticket " + car.getId() + " paid " + fee + " after 2h 15m");
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

// 1. enums: the vocabulary
enum class VehicleType { BIKE, CAR, TRUCK };

// 2. data classes: small and immutable
struct Ticket {
    const std::string id;
    const int spotId;
    const long entryTime;
};

// 3. interfaces: the contracts the design hangs on
struct PricingStrategy {
    virtual int calculate(const Ticket& t, long exitTime) = 0;
    virtual ~PricingStrategy() = default;
};

class HourlyPricing : public PricingStrategy {
public:
    explicit HourlyPricing(int ratePerHour) : ratePerHour(ratePerHour) {}

    int calculate(const Ticket& t, long exitTime) override {
        long minutes = (exitTime - t.entryTime) / 60;
        long hours = std::max(1L, (minutes + 59) / 60);
        return static_cast<int>(hours * ratePerHour);
    }

private:
    int ratePerHour;
};

// 4. core classes: where the real logic lives
class ParkingLot {
public:
    ParkingLot(int capacity, std::unique_ptr<PricingStrategy> pricing)
        : spots(capacity), taken(capacity, false), pricing(std::move(pricing)) {}

    Ticket park(VehicleType type, long entry) {
        for (size_t i = 0; i < spots.size(); i++) {
            if (!taken[i]) {
                taken[i] = true;
                spots[i] = type;
                return Ticket{"T" + std::to_string(nextTicket++), static_cast<int>(i) + 1, entry};
            }
        }
        throw std::runtime_error("Lot is full");
    }

    int unpark(const Ticket& t, long exitTime) {
        taken[t.spotId - 1] = false;
        return pricing->calculate(t, exitTime);
    }

private:
    std::vector<VehicleType> spots;
    std::vector<bool> taken;
    std::unique_ptr<PricingStrategy> pricing;
    int nextTicket = 1;
};

// 5. a tiny demo main that walks the happy path end to end
int main() {
    ParkingLot lot(2, std::make_unique<HourlyPricing>(20));
    long entry = 0;
    Ticket car = lot.park(VehicleType::CAR, entry);
    std::cout << "CAR parked at spot " << car.spotId << " with ticket " << car.id << "\n";
    Ticket bike = lot.park(VehicleType::BIKE, entry);
    std::cout << "BIKE parked at spot " << bike.spotId << " with ticket " << bike.id << "\n";
    int fee = lot.unpark(car, entry + 2 * 3600 + 15 * 60);
    std::cout << "Ticket " << car.id << " paid " << fee << " after 2h 15m\n";
    return 0;
}

```

**python**

```python
from dataclasses import dataclass
from datetime import datetime, timedelta
from enum import Enum
from typing import List, Optional, Protocol


# 1. enums: the vocabulary
class VehicleType(Enum):
    BIKE = "bike"
    CAR = "car"
    TRUCK = "truck"


# 2. data classes: small and immutable
@dataclass(frozen=True)
class Ticket:
    id: str
    spot_id: int
    entry_time: datetime


# 3. interfaces: the contracts the design hangs on
class PricingStrategy(Protocol):
    def calculate(self, ticket: Ticket, exit_time: datetime) -> int: ...


class HourlyPricing:
    def __init__(self, rate_per_hour: int) -> None:
        self.rate_per_hour = rate_per_hour

    def calculate(self, ticket: Ticket, exit_time: datetime) -> int:
        minutes = int((exit_time - ticket.entry_time).total_seconds()) // 60
        hours = max(1, (minutes + 59) // 60)
        return hours * self.rate_per_hour


# 4. core classes: where the real logic lives
class ParkingLot:
    def __init__(self, capacity: int, pricing: PricingStrategy) -> None:
        self.spots: List[Optional[VehicleType]] = [None] * capacity
        self.pricing = pricing
        self.next_ticket = 1

    def park(self, vehicle_type: VehicleType, entry: datetime) -> Ticket:
        for i, spot in enumerate(self.spots):
            if spot is None:
                self.spots[i] = vehicle_type
                ticket = Ticket(f"T{self.next_ticket}", i + 1, entry)
                self.next_ticket += 1
                return ticket
        raise RuntimeError("Lot is full")

    def unpark(self, ticket: Ticket, exit_time: datetime) -> int:
        self.spots[ticket.spot_id - 1] = None
        return self.pricing.calculate(ticket, exit_time)


# 5. a tiny demo main that walks the happy path end to end
def main() -> None:
    lot = ParkingLot(2, HourlyPricing(20))
    entry = datetime(1970, 1, 1)
    car = lot.park(VehicleType.CAR, entry)
    print(f"CAR parked at spot {car.spot_id} with ticket {car.id}")
    bike = lot.park(VehicleType.BIKE, entry)
    print(f"BIKE parked at spot {bike.spot_id} with ticket {bike.id}")
    fee = lot.unpark(car, entry + timedelta(hours=2, minutes=15))
    print(f"Ticket {car.id} paid {fee} after 2h 15m")


if __name__ == "__main__":
    main()

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

// 1. enums: the vocabulary
type VehicleType int

const (
	Bike VehicleType = iota
	Car
	Truck
)

// 2. data classes: small and immutable
type Ticket struct {
	id        string
	spotID    int
	entryTime time.Time
}

func (t Ticket) ID() string           { return t.id }
func (t Ticket) SpotID() int          { return t.spotID }
func (t Ticket) EntryTime() time.Time { return t.entryTime }

// 3. interfaces: the contracts the design hangs on
type PricingStrategy interface {
	Calculate(t Ticket, exit time.Time) int
}

type HourlyPricing struct {
	ratePerHour int
}

func (p HourlyPricing) Calculate(t Ticket, exit time.Time) int {
	minutes := int64(exit.Sub(t.EntryTime()) / time.Minute)
	hours := (minutes + 59) / 60
	if hours < 1 {
		hours = 1
	}
	return int(hours) * p.ratePerHour
}

// 4. core classes: where the real logic lives
type ParkingLot struct {
	spots      []*VehicleType
	pricing    PricingStrategy
	nextTicket int
}

func NewParkingLot(capacity int, pricing PricingStrategy) *ParkingLot {
	return &ParkingLot{spots: make([]*VehicleType, capacity), pricing: pricing, nextTicket: 1}
}

func (l *ParkingLot) Park(vehicleType VehicleType, entry time.Time) (Ticket, error) {
	for i := range l.spots {
		if l.spots[i] == nil {
			v := vehicleType
			l.spots[i] = &v
			ticket := Ticket{id: fmt.Sprintf("T%d", l.nextTicket), spotID: i + 1, entryTime: entry}
			l.nextTicket++
			return ticket, nil
		}
	}
	return Ticket{}, errors.New("Lot is full")
}

func (l *ParkingLot) Unpark(t Ticket, exit time.Time) int {
	l.spots[t.SpotID()-1] = nil
	return l.pricing.Calculate(t, exit)
}

// 5. a tiny demo main that walks the happy path end to end
func main() {
	lot := NewParkingLot(2, HourlyPricing{ratePerHour: 20})
	entry := time.Unix(0, 0).UTC()
	car, _ := lot.Park(Car, entry)
	fmt.Printf("CAR parked at spot %d with ticket %s\n", car.SpotID(), car.ID())
	bike, _ := lot.Park(Bike, entry)
	fmt.Printf("BIKE parked at spot %d with ticket %s\n", bike.SpotID(), bike.ID())
	fee := lot.Unpark(car, entry.Add(2*time.Hour+15*time.Minute))
	fmt.Printf("Ticket %s paid %d after 2h 15m\n", car.ID(), fee)
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

// 1. enums: the vocabulary
public enum VehicleType { BIKE, CAR, TRUCK }

// 2. data classes: small and immutable
public sealed class Ticket
{
    public string Id { get; }
    public int SpotId { get; }
    public DateTime EntryTime { get; }

    public Ticket(string id, int spotId, DateTime entryTime)
    {
        Id = id;
        SpotId = spotId;
        EntryTime = entryTime;
    }
}

// 3. interfaces: the contracts the design hangs on
public interface IPricingStrategy { int Calculate(Ticket t, DateTime exit); }

public class HourlyPricing : IPricingStrategy
{
    private readonly int ratePerHour;

    public HourlyPricing(int ratePerHour) { this.ratePerHour = ratePerHour; }

    public int Calculate(Ticket t, DateTime exit)
    {
        long minutes = (long)(exit - t.EntryTime).TotalMinutes;
        long hours = Math.Max(1L, (minutes + 59) / 60);
        return (int)(hours * ratePerHour);
    }
}

// 4. core classes: where the real logic lives
public class ParkingLot
{
    private readonly VehicleType?[] spots;
    private readonly IPricingStrategy pricing;
    private int nextTicket = 1;

    public ParkingLot(int capacity, IPricingStrategy pricing)
    {
        spots = new VehicleType?[capacity];
        this.pricing = pricing;
    }

    public Ticket Park(VehicleType type, DateTime entry)
    {
        for (int i = 0; i < spots.Length; i++)
        {
            if (spots[i] == null)
            {
                spots[i] = type;
                return new Ticket("T" + nextTicket++, i + 1, entry);
            }
        }
        throw new InvalidOperationException("Lot is full");
    }

    public int Unpark(Ticket t, DateTime exit)
    {
        spots[t.SpotId - 1] = null;
        return pricing.Calculate(t, exit);
    }
}

// 5. a tiny demo main that walks the happy path end to end
public class Program
{
    public static void Main(string[] args)
    {
        ParkingLot lot = new ParkingLot(2, new HourlyPricing(20));
        DateTime entry = new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        Ticket car = lot.Park(VehicleType.CAR, entry);
        Console.WriteLine("CAR parked at spot " + car.SpotId + " with ticket " + car.Id);
        Ticket bike = lot.Park(VehicleType.BIKE, entry);
        Console.WriteLine("BIKE parked at spot " + bike.SpotId + " with ticket " + bike.Id);
        int fee = lot.Unpark(car, entry.AddHours(2).AddMinutes(15));
        Console.WriteLine("Ticket " + car.Id + " paid " + fee + " after 2h 15m");
    }
}

```

**Narrate as you type, and be honest about stubs:** "I will stub the card gateway, the interface is what matters here." Prioritise the pattern carrying classes; if time runs short, describe the rest verbally over the UML.

---

## 8. Step 7: Edge Cases and Concurrency

**Finish by attacking your own design before the interviewer does.** Four questions expose almost every hole.

![](../images/framework-for-ood-interview/1783110427806-31682361.png)

- **Invalid input:** unknown codes, negative amounts, expired cards. Reject with specific exceptions
- **Resource exhausted:** lot full, out of stock, no change, no notes. Fail before any state changes
- **Two users, one resource:** the last spot, the last item. Make the check and take one atomic step
- **Failure midway:** power cut after payment. Order operations so every failure is free or reversible

**The concurrency sentence that always lands:** "the check and the update must be one atomic operation, and I lock the smallest thing possible, the spot, not the lot."

---

## 9. Managing the Clock

**Forty five minutes disappears fast, so budget it like money.** The framework maps onto the clock cleanly.

![](../images/framework-for-ood-interview/1783110429483-515326211.png)

- **0 to 5:** clarify and write the agreed feature list
- **5 to 12:** objects and relationships, spoken out loud
- **12 to 18:** patterns with justification, and the UML sketch
- **18 to 38:** code the core: enums, data, interfaces, the pattern classes, one happy path
- **38 to 45:** edge cases, concurrency, and extensions you would build next

> If you are still clarifying at minute ten, cut scope out loud and move. Controlling the clock is itself a scored skill.

---

## 10. What to Say: The Scripts

**A few rehearsed sentences carry you through the transitions**, which is exactly where candidates freeze.

- **Opening:** "Before designing, let me confirm the actors, the features in scope, and the constraints."
- **After clarifying:** "I will design for these five features, in memory, single machine, and call out extensions at the end."
- **Introducing a pattern:** "Behaviour changes by mode here, so each mode becomes a State class and the machine delegates."
- **Starting to code:** "I will code in dependency order: enums, data classes, interfaces, then the core."
- **When stuck:** "Let me re anchor on the requirement list", then pick the next feature and model it
- **Closing:** "Given more time I would add persistence, the observer for the display, and tests for each state transition."

---

## 11. A Worked Mini Example

**Watch the framework compress a whole problem into four moves: design a coffee machine.** This is the pace you want in a real interview.

![](../images/framework-for-ood-interview/1783110431269-685277837.png)

1. **Clarify:** coins only, three drinks, refunds allowed, one machine, ingredients tracked
2. **Objects:** CoffeeMachine, Recipe, Inventory, MachineState, Coin; recipes aggregate ingredient amounts
3. **Relationships and pattern:** machine composes inventory, delegates to MachineState: Idle and Paid; brewing checks the recipe against inventory
4. **Code and edges:** enums, Recipe, the two states, the machine facade; edge cases: insufficient ingredients, refund in Paid, exact change

**Notice what carried over:** the state machine from the vending problem, the recipe inventory idea from the coffee variation, and the same atomicity sentence for the last cup problem. The classics are transferable, and the framework is the carrier.

---

## 12. Key Takeaways

**The framework is the product of every classic problem in this course, compressed into a repeatable script.** Internalise it and no problem statement can blank you.

1. **Clarify** actors, features, scale, constraints, then state assumptions
2. **Objects** from the nouns, methods from the verbs, one responsibility each
3. **Relationships** chosen deliberately: composition, aggregation, inheritance, association
4. **Patterns** picked by symptom and justified in one sentence
5. **UML** small, interfaces marked, the pattern visible in the picture
6. **Code** in dependency order, narrating, honest about stubs
7. **Edge cases** and the atomicity sentence before the interviewer asks

> Run the same seven steps every time. The problems change; your method never does.
