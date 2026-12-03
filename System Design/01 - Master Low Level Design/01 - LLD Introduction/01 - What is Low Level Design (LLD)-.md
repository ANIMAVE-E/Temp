# What is Low Level Design (LLD)?

*Master Low Level Design › LLD Introduction*

Source: https://algorithmxlr8.io/lld/what-is-lld

Imagine you and a friend decide to build a house. The architect draws up the big picture: three bedrooms, a garage, a garden facing east. That's the vision. But nobody picks up a hammer from that drawing alone.

Someone still has to decide exactly where every pipe runs, how thick each wall is, which socket goes on which switchboard. Low Level Design is that second, much more detailed set of decisions, applied to software instead of a house.

> Low Level Design (LLD) is the process of translating a system's high level plan into the actual classes, objects, interfaces, and interactions that a developer can sit down and code directly.

---

## 1. What Low Level Design Actually Means

At its core, LLD answers one question, given that we already know what we are building, exactly how is each individual piece of it going to work internally.

---

### 1.1 The Blueprint Analogy

![Owner vision to architect blueprint HLD to engineer detailed plans LLD to the actual building](../images/what-is-lld/01-blueprint.png)

An owner vision is vague on purpose, it needs to stay flexible. An architect blueprint, the high level design, commits to the overall shape, rooms, floors, load bearing walls. But a construction crew genuinely cannot build from that blueprint alone.

An engineer still has to specify exact pipe diameters, wire gauges, and joint types. That level of specification, precise enough to actually build from, is exactly what LLD is for software.

---

### 1.2 From "What" to "Exactly How"

![HLD decides what services exist and LLD zooms into one service to decide its classes data and interactions](../images/what-is-lld/02-what-to-how.png)

High Level Design decides what the system needs, a payment service, a notification service, a database. Low Level Design decides exactly how each of those pieces is actually built internally, which classes exist, what data they hold, how they talk to each other.

> **One level answers "what", the other answers "how"**
> 
> This distinction is the cleanest way to keep HLD and LLD from blurring together in your head, and it is exactly what the next topic in this module explores in full depth.

---

## 2. Where LLD Sits in the Software Design Process

LLD does not happen in isolation, it is one specific stage in a larger pipeline that starts with a business need and ends with running code.

---

### 2.1 The Journey From Requirements to Code

![Requirements to High Level Design to Low Level Design to Code with the question each stage answers](../images/what-is-lld/03-journey.png)

Requirements describe the actual business problem in plain language. High Level Design breaks that problem into major components and how they connect. Low Level Design takes each of those components and works out its internal structure. Only then does actual code get written, and by this point, writing it is closer to typing than to deciding.

| Stage | Typical Question It Answers |
|---|---|
| Requirements | What does the business actually need |
| High Level Design | What are the major components and how do they connect |
| Low Level Design | How does each component work internally |

---

## 3. What LLD Actually Produces

LLD is not just a diagram exercise, it produces concrete, reusable artifacts that directly shape the code that gets written.

---

### 3.1 Classes, Interfaces, and Relationships

![LLD produces classes interfaces and relationships such as association composition and inheritance](../images/what-is-lld/04-outputs.png)

The most direct output of LLD is a set of classes, what data each one holds, what behavior it exposes, interfaces defining contracts between components, and the relationships connecting them all, association, composition, inheritance, each covered in its own topic later in this course.

---

### 3.2 Design Patterns as Reusable Solutions

![A problem that matches a known shape uses a design pattern instead of a fresh solution](../images/what-is-lld/05-patterns.png)

Many problems that show up during LLD are not actually new, someone has solved a very similar shaped problem before and given that solution a name, a design pattern. Recognizing that your situation matches a known pattern saves you from reinventing a solution from scratch.

---

## 4. A Concrete Example, Designing a Parking Lot Ticket System

Abstract definitions only go so far, seeing LLD actually applied to a real, small problem makes the idea concrete.

---

### 4.1 The Vague Requirement

![Build a parking system raises questions about vehicles slots and connections that LLD answers](../images/what-is-lld/06-vague.png)

"Build a parking system" sounds simple, but it genuinely does not tell you what a vehicle is, what a slot is, or how the two connect. That gap between a one line request and something you can actually code is precisely the gap LLD exists to close.

---

### 4.2 Turning It Into an LLD Sketch

![ParkingLot owns many ParkingSlots and each ParkingSlot holds one Vehicle or none](../images/what-is-lld/07-sketch.png)

A first LLD pass identifies the core entities, a ParkingLot that owns a collection of slots, a ParkingSlot that can be free or occupied, and a Vehicle that gets parked. Nothing here is complicated, but writing it down explicitly is what actually makes the system buildable.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot(2);

        Vehicle car1 = new Vehicle("MH12AB1234");
        Vehicle car2 = new Vehicle("MH12CD5678");
        Vehicle car3 = new Vehicle("MH12EF9999");

        lot.parkVehicle(car1).ifPresent(slot ->
            System.out.println(car1.getLicensePlate() + " parked in slot " + slot.getSlotNumber()));

        lot.parkVehicle(car2).ifPresent(slot ->
            System.out.println(car2.getLicensePlate() + " parked in slot " + slot.getSlotNumber()));

        boolean thirdParked = lot.parkVehicle(car3).isPresent();
        System.out.println(car3.getLicensePlate() + " parked: " + thirdParked);
    }
}

class Vehicle {
    private final String licensePlate;
    Vehicle(String licensePlate) { this.licensePlate = licensePlate; }
    String getLicensePlate() { return licensePlate; }
}

class ParkingSlot {
    private final int slotNumber;
    private Vehicle parkedVehicle;
    ParkingSlot(int slotNumber) { this.slotNumber = slotNumber; }
    boolean isFree() { return parkedVehicle == null; }
    void park(Vehicle vehicle) { this.parkedVehicle = vehicle; }
    int getSlotNumber() { return slotNumber; }
}

class ParkingLot {
    private final List<ParkingSlot> slots = new ArrayList<>();
    ParkingLot(int totalSlots) {
        for (int i = 1; i <= totalSlots; i++) slots.add(new ParkingSlot(i));
    }
    Optional<ParkingSlot> parkVehicle(Vehicle vehicle) {
        for (ParkingSlot slot : slots) {
            if (slot.isFree()) {
                slot.park(vehicle);
                return Optional.of(slot);
            }
        }
        return Optional.empty();
    }
}
```

**python**

```python
class Vehicle:
    def __init__(self, license_plate):
        self.license_plate = license_plate

    def get_license_plate(self):
        return self.license_plate


class ParkingSlot:
    def __init__(self, slot_number):
        self.slot_number = slot_number
        self.parked_vehicle = None

    def is_free(self):
        return self.parked_vehicle is None

    def park(self, vehicle):
        self.parked_vehicle = vehicle

    def get_slot_number(self):
        return self.slot_number


class ParkingLot:
    def __init__(self, total_slots):
        self.slots = [ParkingSlot(i) for i in range(1, total_slots + 1)]

    def park_vehicle(self, vehicle):
        for slot in self.slots:
            if slot.is_free():
                slot.park(vehicle)
                return slot
        return None


def main():
    lot = ParkingLot(2)

    car1 = Vehicle("MH12AB1234")
    car2 = Vehicle("MH12CD5678")
    car3 = Vehicle("MH12EF9999")

    slot1 = lot.park_vehicle(car1)
    if slot1:
        print(f"{car1.get_license_plate()} parked in slot {slot1.get_slot_number()}")

    slot2 = lot.park_vehicle(car2)
    if slot2:
        print(f"{car2.get_license_plate()} parked in slot {slot2.get_slot_number()}")

    third_parked = lot.park_vehicle(car3) is not None
    print(f"{car3.get_license_plate()} parked: {str(third_parked).lower()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Vehicle {
    string licensePlate;
public:
    Vehicle(string licensePlate) : licensePlate(licensePlate) {}
    string getLicensePlate() { return licensePlate; }
};

class ParkingSlot {
    int slotNumber;
    Vehicle* parkedVehicle = nullptr;
public:
    ParkingSlot(int slotNumber) : slotNumber(slotNumber) {}
    bool isFree() { return parkedVehicle == nullptr; }
    void park(Vehicle* vehicle) { parkedVehicle = vehicle; }
    int getSlotNumber() { return slotNumber; }
};

class ParkingLot {
    vector<ParkingSlot> slots;
public:
    ParkingLot(int totalSlots) {
        for (int i = 1; i <= totalSlots; i++) slots.emplace_back(i);
    }

    ParkingSlot* parkVehicle(Vehicle* vehicle) {
        for (auto& slot : slots) {
            if (slot.isFree()) {
                slot.park(vehicle);
                return &slot;
            }
        }
        return nullptr;
    }
};

int main() {
    ParkingLot lot(2);

    Vehicle car1("MH12AB1234");
    Vehicle car2("MH12CD5678");
    Vehicle car3("MH12EF9999");

    ParkingSlot* slot1 = lot.parkVehicle(&car1);
    if (slot1) {
        cout << car1.getLicensePlate() << " parked in slot " << slot1->getSlotNumber() << endl;
    }

    ParkingSlot* slot2 = lot.parkVehicle(&car2);
    if (slot2) {
        cout << car2.getLicensePlate() << " parked in slot " << slot2->getSlotNumber() << endl;
    }

    bool thirdParked = lot.parkVehicle(&car3) != nullptr;
    cout << car3.getLicensePlate() << " parked: " << (thirdParked ? "true" : "false") << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Vehicle
{
    private readonly string licensePlate;

    public Vehicle(string licensePlate)
    {
        this.licensePlate = licensePlate;
    }

    public string GetLicensePlate()
    {
        return licensePlate;
    }
}

class ParkingSlot
{
    private readonly int slotNumber;
    private Vehicle parkedVehicle;

    public ParkingSlot(int slotNumber)
    {
        this.slotNumber = slotNumber;
    }

    public bool IsFree()
    {
        return parkedVehicle == null;
    }

    public void Park(Vehicle vehicle)
    {
        parkedVehicle = vehicle;
    }

    public int GetSlotNumber()
    {
        return slotNumber;
    }
}

class ParkingLot
{
    private readonly List<ParkingSlot> slots = new List<ParkingSlot>();

    public ParkingLot(int totalSlots)
    {
        for (int i = 1; i <= totalSlots; i++)
        {
            slots.Add(new ParkingSlot(i));
        }
    }

    public ParkingSlot ParkVehicle(Vehicle vehicle)
    {
        foreach (ParkingSlot slot in slots)
        {
            if (slot.IsFree())
            {
                slot.Park(vehicle);
                return slot;
            }
        }
        return null;
    }
}

class Program
{
    static void Main(string[] args)
    {
        ParkingLot lot = new ParkingLot(2);

        Vehicle car1 = new Vehicle("MH12AB1234");
        Vehicle car2 = new Vehicle("MH12CD5678");
        Vehicle car3 = new Vehicle("MH12EF9999");

        ParkingSlot slot1 = lot.ParkVehicle(car1);
        if (slot1 != null)
        {
            Console.WriteLine(car1.GetLicensePlate() + " parked in slot " + slot1.GetSlotNumber());
        }

        ParkingSlot slot2 = lot.ParkVehicle(car2);
        if (slot2 != null)
        {
            Console.WriteLine(car2.GetLicensePlate() + " parked in slot " + slot2.GetSlotNumber());
        }

        bool thirdParked = lot.ParkVehicle(car3) != null;
        Console.WriteLine(car3.GetLicensePlate() + " parked: " + (thirdParked ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle struct {
	licensePlate string
}

func NewVehicle(licensePlate string) *Vehicle {
	return &Vehicle{licensePlate: licensePlate}
}

func (v *Vehicle) GetLicensePlate() string {
	return v.licensePlate
}

type ParkingSlot struct {
	slotNumber    int
	parkedVehicle *Vehicle
}

func NewParkingSlot(slotNumber int) *ParkingSlot {
	return &ParkingSlot{slotNumber: slotNumber}
}

func (s *ParkingSlot) IsFree() bool {
	return s.parkedVehicle == nil
}

func (s *ParkingSlot) Park(vehicle *Vehicle) {
	s.parkedVehicle = vehicle
}

func (s *ParkingSlot) GetSlotNumber() int {
	return s.slotNumber
}

type ParkingLot struct {
	slots []*ParkingSlot
}

func NewParkingLot(totalSlots int) *ParkingLot {
	lot := &ParkingLot{}
	for i := 1; i <= totalSlots; i++ {
		lot.slots = append(lot.slots, NewParkingSlot(i))
	}
	return lot
}

func (l *ParkingLot) ParkVehicle(vehicle *Vehicle) *ParkingSlot {
	for _, slot := range l.slots {
		if slot.IsFree() {
			slot.Park(vehicle)
			return slot
		}
	}
	return nil
}

func main() {
	lot := NewParkingLot(2)

	car1 := NewVehicle("MH12AB1234")
	car2 := NewVehicle("MH12CD5678")
	car3 := NewVehicle("MH12EF9999")

	if slot1 := lot.ParkVehicle(car1); slot1 != nil {
		fmt.Println(car1.GetLicensePlate() + " parked in slot " + fmt.Sprint(slot1.GetSlotNumber()))
	}

	if slot2 := lot.ParkVehicle(car2); slot2 != nil {
		fmt.Println(car2.GetLicensePlate() + " parked in slot " + fmt.Sprint(slot2.GetSlotNumber()))
	}

	thirdParked := lot.ParkVehicle(car3) != nil
	fmt.Printf("%s parked: %t\n", car3.GetLicensePlate(), thirdParked)
}
```

Run this and it prints exactly two successful parkings and one rejection, since the lot only has two slots. Small, but this is genuinely a working piece of LLD, three classes, each with one clear responsibility, wired together correctly.

---

## 5. Why LLD Actually Matters

It would be reasonable to ask why any of this matters if the code eventually works either way, the honest answer is that it matters enormously once the system has to change.

---

### 5.1 Code That Survives Change

![A new vehicle type changes one class with clear LLD but many places without it](../images/what-is-lld/08-change.png)

Real systems change constantly, a new vehicle type, a new pricing rule, a new slot category. A parking lot designed with clear classes and clean boundaries absorbs a change like this in one or two places. A system thrown together without that structure often needs changes scattered across the entire codebase for the exact same request.

---

### 5.2 What Happens Without It

![Skipping LLD makes design happen by accident and tangles code until small changes feel risky](../images/what-is-lld/09-without.png)

Skipping LLD does not mean skipping design, it just means the design happens accidentally, buried inside whatever code gets typed first. That accidental design tends to tangle unrelated pieces together, making even a small future change surprisingly risky.

---

## 6. Common Misconceptions About LLD

![LLD is not just drawing UML but deciding class responsibilities relationships and patterns](../images/what-is-lld/10-myth.png)

A common misconception treats LLD as synonymous with drawing UML diagrams. The diagrams are a communication tool, the actual value is in the decisions behind them, which class owns which responsibility, which relationship genuinely fits, which pattern actually solves the problem at hand. You can do excellent LLD thinking with no diagram tool open at all.

> **The diagram is a record of the decision, not the decision itself**
> 
> Two engineers can draw a nearly identical looking class diagram and still have designed genuinely different systems, because the real design work happened in the reasoning, not in the box and arrow drawing.

---

## 7. Key Takeaways

- Low Level Design translates a high level plan into the actual classes, interfaces, and interactions a developer can code directly
- It sits between high level design and actual code in the overall software design pipeline, answering exactly how each component works internally
- Its concrete outputs are classes, interfaces, relationships, and reusable design patterns, not just diagrams
- Skipping deliberate LLD does not remove design from a system, it just makes that design accidental and much harder to change safely later
