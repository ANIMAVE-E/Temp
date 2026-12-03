# How to approach LLD problems

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/approach-lld-problems

*An LLD interview hands you a fuzzy, real world problem, "design a parking lot", "design a ride sharing app", and asks you to turn it into clean, working classes in about forty five minutes. It is less about coding speed and far more about how you think.*

![Topic overview: approach-lld-problems](../images/approach-lld-problems/1782974110772-5095593.png)

Most candidates fail not because they cannot write code, but because they have no plan. They hear the prompt, panic, and start throwing random classes on the board. Five minutes in, the interviewer is lost, and so are they.

This lesson gives you a calm, repeatable strategy that works on every LLD problem. We will walk through each step in depth, then design a full parking lot from scratch using the exact same steps. Learn this once and every LLD question starts to feel familiar.

> **How to use this lesson**
> 
> Read it once end to end to see the whole approach. Then keep the eight step framework handy and apply it to practice problems until it becomes second nature.

---

## 1. What an LLD Interview Actually Tests

![What an LLD interview scores you on](../images/approach-lld-problems/1782942176019-47414030.png)

Before the how, understand the what. When an interviewer watches you design, they are quietly scoring a specific set of skills, and code correctness is only one of them.

- Can you turn a vague prompt into clear, agreed requirements?
- Can you find the right classes and give each one a single clear job?
- Do your classes connect through sensible relationships?
- Do you apply design principles naturally, without forcing them?
- Can your design absorb a new requirement without falling apart?
- Do you communicate your thinking clearly the whole way through?

Notice that most of these are about structure and communication, not syntax. A candidate who designs a simple, clean system and explains it well beats one who writes clever code in silence.

> **The core truth**
> 
> LLD interviews reward clear thinking over clever code. A simple design you can fully explain always beats a fancy design you cannot.

---

#### The Mindset: Think Before You Code

![Plan first leads to clean design, rushing leads to a tangled mess](../images/approach-lld-problems/1782942177604-187814613.png)

The single biggest mistake in LLD is rushing to code. The prompt feels like a race, so candidates start writing a class in the first thirty seconds. This almost always ends in a tangled mess.

Strong candidates do the opposite. They slow down at the start, ask questions, and sketch a plan. That upfront thinking feels slow but it makes the rest of the interview fast and smooth.

> Five minutes of clarifying and planning saves twenty minutes of confused rework. Slow is smooth, and smooth is fast.

> 🧪 **Two candidates, same prompt**
> 
> Candidate A starts coding a Car class immediately and gets stuck when pricing comes up. Candidate B spends five minutes clarifying scope and listing entities, then codes calmly and finishes with time to spare. Candidate B is the hire.

---

## 2. The Complete Framework

![The eight step LLD framework, from clarify to follow ups](../images/approach-lld-problems/1782971895764-426194392.png)

Here is the backbone you can lean on for any LLD problem. Eight steps, in order. You will not always spend equal time on each, but you should touch them in this sequence.

1. Clarify the requirements and agree on the scope.
2. Define the use cases and the actors who use the system.
3. Identify the core entities, the main nouns of the problem.
4. Map the relationships between those entities.
5. Apply design principles to keep responsibilities clean.
6. Choose design patterns only where they genuinely help.
7. Write the core classes and their key methods.
8. Handle the follow up questions and extensions.

The rest of this lesson takes each step in turn, explains exactly what to do, and then shows all eight working together on a real problem.

> A framework turns a scary open prompt into a calm checklist. You are never lost, because you always know which step you are on.

---

#### Step One: Clarify the Requirements

![Clarifying a vague prompt into an agreed scope](../images/approach-lld-problems/1782942179181-36547447.png)

Never design until you know what you are building. Prompts are deliberately vague, so your first job is to pin down the scope with a few sharp questions.

- What are the core features that must work?
- Who uses the system, and what do they need to do?
- What is explicitly out of scope for this session?
- Are there rules or limits, like pricing or capacity?

> 🧪 **Clarifying a parking lot**
> 
> Ask: does it have multiple levels? Multiple entry and exit gates? Different vehicle sizes? How is pricing decided? Agreeing these turns a vague prompt into a concrete, finishable problem.

Finish this step by repeating the scope back in your own words and getting a yes. Requirement Clarification has its own full lesson, because it is that important.

---

## 3. Step Two: Define the Use Cases

![Use cases become the methods of the system](../images/approach-lld-problems/1782942180863-901564941.png)

Once you know the features, list the concrete actions the system must support. These use cases become the methods your classes will need.

For a parking lot, the use cases are simple and clear.

- A vehicle enters and is given a parking spot.
- A ticket is issued at entry.
- A vehicle exits and the fee is calculated.
- The system tracks which spots are free.

**java**

```java
// use cases become the core operations of the system
// park(vehicle) -> Ticket
// unpark(ticket) -> fee
// findFreeSpot(vehicleType) -> Spot
```

Writing the use cases early keeps your design honest. Every class you create should exist to support one of these actions.

---

## 4. Step Three: Identify the Entities

![Turning the nouns in the requirements into entities](../images/approach-lld-problems/1782942182397-377099819.png)

The important classes are usually the nouns in the problem. Read the requirements and underline them. Nouns become entities, verbs become methods.

> 🧪 **Nouns in the parking lot**
> 
> A vehicle enters the lot through a gate, takes a ticket, parks in a spot on a level, and pays a fee. Nouns: Vehicle, ParkingLot, Gate, Ticket, Spot, Level, Fee.

**javascript**

```javascript
class Vehicle { String plate; VehicleType type; }
class Spot { int id; boolean free; VehicleType fits; }
class Ticket { String id; Vehicle vehicle; Spot spot; long entryTime; }
```

**python**

```python
from enum import Enum
import time


class VehicleType(Enum):
    CAR = "CAR"
    BIKE = "BIKE"
    TRUCK = "TRUCK"


class Vehicle:
    def __init__(self, plate, vehicle_type):
        self.plate = plate
        self.type = vehicle_type


class Spot:
    def __init__(self, spot_id, fits):
        self.id = spot_id
        self.fits = fits
        self.free = True


class Ticket:
    def __init__(self, ticket_id, vehicle, spot, entry_time):
        self.id = ticket_id
        self.vehicle = vehicle
        self.spot = spot
        self.entry_time = entry_time


if __name__ == "__main__":
    car = Vehicle("KA-01-HH-1234", VehicleType.CAR)
    spot = Spot(101, VehicleType.CAR)
    ticket = Ticket("T-1", car, spot, int(time.time()))

    print(f"Vehicle plate: {ticket.vehicle.plate}")
    print(f"Vehicle type: {ticket.vehicle.type.value}")
    print(f"Assigned spot id: {ticket.spot.id}")
    print(f"Ticket id: {ticket.id}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Spot spot = new Spot(101, VehicleType.CAR);
        Ticket ticket = new Ticket("T-1", car, spot, System.currentTimeMillis());

        System.out.println("Vehicle plate: " + ticket.vehicle.plate);
        System.out.println("Vehicle type: " + ticket.vehicle.type);
        System.out.println("Assigned spot id: " + ticket.spot.id);
        System.out.println("Ticket id: " + ticket.id);
    }
}

class Vehicle {
    String plate;
    VehicleType type;

    Vehicle(String plate, VehicleType type) {
        this.plate = plate;
        this.type = type;
    }
}

class Spot {
    int id;
    boolean free;
    VehicleType fits;

    Spot(int id, VehicleType fits) {
        this.id = id;
        this.fits = fits;
        this.free = true;
    }
}

class Ticket {
    String id;
    Vehicle vehicle;
    Spot spot;
    long entryTime;

    Ticket(String id, Vehicle vehicle, Spot spot, long entryTime) {
        this.id = id;
        this.vehicle = vehicle;
        this.spot = spot;
        this.entryTime = entryTime;
    }
}

enum VehicleType { CAR, BIKE, TRUCK }
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <chrono>

enum class VehicleType { CAR, BIKE, TRUCK };

std::string vehicleTypeToString(VehicleType type) {
    switch (type) {
        case VehicleType::CAR: return "CAR";
        case VehicleType::BIKE: return "BIKE";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "UNKNOWN";
}

class Vehicle {
public:
    std::string plate;
    VehicleType type;

    Vehicle(std::string plate, VehicleType type) : plate(plate), type(type) {}
};

class Spot {
public:
    int id;
    bool free;
    VehicleType fits;

    Spot(int id, VehicleType fits) : id(id), free(true), fits(fits) {}
};

class Ticket {
public:
    std::string id;
    Vehicle vehicle;
    Spot spot;
    long long entryTime;

    Ticket(std::string id, Vehicle vehicle, Spot spot, long long entryTime)
        : id(id), vehicle(vehicle), spot(spot), entryTime(entryTime) {}
};

int main() {
    Vehicle car("KA-01-HH-1234", VehicleType::CAR);
    Spot spot(101, VehicleType::CAR);
    long long entryTime = std::chrono::duration_cast<std::chrono::seconds>(
        std::chrono::system_clock::now().time_since_epoch()).count();
    Ticket ticket("T-1", car, spot, entryTime);

    std::cout << "Vehicle plate: " << ticket.vehicle.plate << std::endl;
    std::cout << "Vehicle type: " << vehicleTypeToString(ticket.vehicle.type) << std::endl;
    std::cout << "Assigned spot id: " << ticket.spot.id << std::endl;
    std::cout << "Ticket id: " << ticket.id << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Spot spot = new Spot(101, VehicleType.CAR);
        Ticket ticket = new Ticket("T-1", car, spot, DateTimeOffset.UtcNow.ToUnixTimeMilliseconds());

        Console.WriteLine("Vehicle plate: " + ticket.vehicle.plate);
        Console.WriteLine("Vehicle type: " + ticket.vehicle.type);
        Console.WriteLine("Assigned spot id: " + ticket.spot.id);
        Console.WriteLine("Ticket id: " + ticket.id);
    }
}

class Vehicle
{
    public string plate;
    public VehicleType type;

    public Vehicle(string plate, VehicleType type)
    {
        this.plate = plate;
        this.type = type;
    }
}

class Spot
{
    public int id;
    public bool free;
    public VehicleType fits;

    public Spot(int id, VehicleType fits)
    {
        this.id = id;
        this.fits = fits;
        this.free = true;
    }
}

class Ticket
{
    public string id;
    public Vehicle vehicle;
    public Spot spot;
    public long entryTime;

    public Ticket(string id, Vehicle vehicle, Spot spot, long entryTime)
    {
        this.id = id;
        this.vehicle = vehicle;
        this.spot = spot;
        this.entryTime = entryTime;
    }
}

enum VehicleType { CAR, BIKE, TRUCK }
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type VehicleType int

const (
	CAR VehicleType = iota
	BIKE
	TRUCK
)

func (t VehicleType) String() string {
	switch t {
	case CAR:
		return "CAR"
	case BIKE:
		return "BIKE"
	case TRUCK:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type Vehicle struct {
	plate       string
	vehicleType VehicleType
}

func NewVehicle(plate string, vehicleType VehicleType) *Vehicle {
	return &Vehicle{plate: plate, vehicleType: vehicleType}
}

type Spot struct {
	id   int
	free bool
	fits VehicleType
}

func NewSpot(id int, fits VehicleType) *Spot {
	return &Spot{id: id, fits: fits, free: true}
}

type Ticket struct {
	id        string
	vehicle   *Vehicle
	spot      *Spot
	entryTime int64
}

func NewTicket(id string, vehicle *Vehicle, spot *Spot, entryTime int64) *Ticket {
	return &Ticket{id: id, vehicle: vehicle, spot: spot, entryTime: entryTime}
}

func main() {
	car := NewVehicle("KA-01-HH-1234", CAR)
	spot := NewSpot(101, CAR)
	ticket := NewTicket("T-1", car, spot, time.Now().UnixNano()/int64(time.Millisecond))

	fmt.Println("Vehicle plate: " + ticket.vehicle.plate)
	fmt.Println("Vehicle type: " + ticket.vehicle.vehicleType.String())
	fmt.Printf("Assigned spot id: %d\n", ticket.spot.id)
	fmt.Println("Ticket id: " + ticket.id)
}
```

Not every noun becomes a class, but this gives you a strong first draft in seconds. Identifying Entities has its own lesson with the full technique.

---

## 5. Step Four: Map the Relationships

![Relationships between the parking lot entities](../images/approach-lld-problems/1782942183977-899987623.png)

Entities alone are just a pile of classes. Ask how each pair relates, using two simple questions: is a, or has a.

| Relationship | In the parking lot |
|---|---|
| Has a (composition) | A ParkingLot has Levels, a Level has Spots |
| Has a (association) | A Ticket refers to a Vehicle and a Spot |
| Is a (inheritance) | A Car is a Vehicle, a Truck is a Vehicle |

**javascript**

```javascript
class ParkingLot { List<Level> levels; }   // has a
class Level { List<Spot> spots; }          // has a
class Car extends Vehicle { }              // is a
```

**python**

```python
class Vehicle:
    def __init__(self, plate):
        self.plate = plate


class Spot:
    def __init__(self, spot_id):
        self.id = spot_id


class Level:
    def __init__(self):
        self.spots = []   # has a


class ParkingLot:
    def __init__(self):
        self.levels = []   # has a


class Car(Vehicle):   # is a
    def __init__(self, plate):
        super().__init__(plate)


if __name__ == "__main__":
    level = Level()
    level.spots.append(Spot(1))
    level.spots.append(Spot(2))

    lot = ParkingLot()
    lot.levels.append(level)

    car = Car("KA-05-MX-9098")

    print(f"Parking lot has {len(lot.levels)} level(s)")
    print(f"Level has {len(lot.levels[0].spots)} spot(s)")
    print(f"Car plate: {car.plate} (is a Vehicle)")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Level level = new Level();
        level.spots.add(new Spot(1));
        level.spots.add(new Spot(2));

        ParkingLot lot = new ParkingLot();
        lot.levels.add(level);

        Car car = new Car("KA-05-MX-9098");

        System.out.println("Parking lot has " + lot.levels.size() + " level(s)");
        System.out.println("Level has " + lot.levels.get(0).spots.size() + " spot(s)");
        System.out.println("Car plate: " + car.plate + " (is a Vehicle)");
    }
}

class Vehicle {
    String plate;
    Vehicle(String plate) { this.plate = plate; }
}

class Spot {
    int id;
    Spot(int id) { this.id = id; }
}

class Level {
    List<Spot> spots = new ArrayList<>();   // has a
}

class ParkingLot {
    List<Level> levels = new ArrayList<>();   // has a
}

class Car extends Vehicle {                 // is a
    Car(String plate) { super(plate); }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Vehicle {
public:
    std::string plate;
    Vehicle(std::string plate) : plate(plate) {}
};

class Spot {
public:
    int id;
    Spot(int id) : id(id) {}
};

class Level {
public:
    std::vector<Spot> spots;   // has a
};

class ParkingLot {
public:
    std::vector<Level> levels;   // has a
};

class Car : public Vehicle {   // is a
public:
    Car(std::string plate) : Vehicle(plate) {}
};

int main() {
    Level level;
    level.spots.push_back(Spot(1));
    level.spots.push_back(Spot(2));

    ParkingLot lot;
    lot.levels.push_back(level);

    Car car("KA-05-MX-9098");

    std::cout << "Parking lot has " << lot.levels.size() << " level(s)" << std::endl;
    std::cout << "Level has " << lot.levels[0].spots.size() << " spot(s)" << std::endl;
    std::cout << "Car plate: " << car.plate << " (is a Vehicle)" << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        Level level = new Level();
        level.spots.Add(new Spot(1));
        level.spots.Add(new Spot(2));

        ParkingLot lot = new ParkingLot();
        lot.levels.Add(level);

        Car car = new Car("KA-05-MX-9098");

        Console.WriteLine("Parking lot has " + lot.levels.Count + " level(s)");
        Console.WriteLine("Level has " + lot.levels[0].spots.Count + " spot(s)");
        Console.WriteLine("Car plate: " + car.plate + " (is a Vehicle)");
    }
}

class Vehicle
{
    public string plate;
    public Vehicle(string plate) { this.plate = plate; }
}

class Spot
{
    public int id;
    public Spot(int id) { this.id = id; }
}

class Level
{
    public List<Spot> spots = new List<Spot>();   // has a
}

class ParkingLot
{
    public List<Level> levels = new List<Level>();   // has a
}

class Car : Vehicle                                 // is a
{
    public Car(string plate) : base(plate) { }
}
```

**go**

```go
package main

import "fmt"

type Vehicle struct {
	plate string
}

type Spot struct {
	id int
}

type Level struct {
	spots []*Spot // has a
}

type ParkingLot struct {
	levels []*Level // has a
}

type Car struct {
	Vehicle // is a
}

func NewCar(plate string) *Car {
	return &Car{Vehicle{plate: plate}}
}

func main() {
	level := &Level{}
	level.spots = append(level.spots, &Spot{id: 1})
	level.spots = append(level.spots, &Spot{id: 2})

	lot := &ParkingLot{}
	lot.levels = append(lot.levels, level)

	car := NewCar("KA-05-MX-9098")

	fmt.Printf("Parking lot has %d level(s)\n", len(lot.levels))
	fmt.Printf("Level has %d spot(s)\n", len(lot.levels[0].spots))
	fmt.Println("Car plate: " + car.plate + " (is a Vehicle)")
}
```

These relationships decide which class holds a reference to which, and turn your noun list into a real design.

---

## 6. Step Five: Apply Design Principles

![Single Responsibility splits a god class into focused classes](../images/approach-lld-problems/1782942185504-668637297.png)

Keep each class focused on one job. The most useful principle here is Single Responsibility: a class should have one reason to change.

For example, do not let the Spot class also calculate pricing. Pricing changes for business reasons, spots change for physical reasons. They are different jobs.

**javascript**

```javascript
// keep jobs separate
class ParkingService { Ticket park(Vehicle v) { ... } }
class PricingService { double price(Ticket t) { ... } }
```

**python**

```python
import math


class Vehicle:
    def __init__(self, plate):
        self.plate = plate


class Ticket:
    def __init__(self, vehicle_plate, duration_minutes):
        self.vehicle_plate = vehicle_plate
        self.duration_minutes = duration_minutes


# keep jobs separate
class ParkingService:
    def park(self, vehicle):
        print(f"Parking vehicle {vehicle.plate}")
        return Ticket(vehicle.plate, 90)


class PricingService:
    def price(self, ticket):
        rate_per_hour = 20.0
        return math.ceil(ticket.duration_minutes / 60.0) * rate_per_hour


if __name__ == "__main__":
    parking_service = ParkingService()
    pricing_service = PricingService()

    vehicle = Vehicle("KA-01-HH-1234")
    ticket = parking_service.park(vehicle)
    fee = pricing_service.price(ticket)

    print(f"Fee due: {fee}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ParkingService parkingService = new ParkingService();
        PricingService pricingService = new PricingService();

        Vehicle vehicle = new Vehicle("KA-01-HH-1234");
        Ticket ticket = parkingService.park(vehicle);
        double fee = pricingService.price(ticket);

        System.out.println("Fee due: " + fee);
    }
}

class Vehicle {
    String plate;
    Vehicle(String plate) { this.plate = plate; }
}

class Ticket {
    String vehiclePlate;
    long durationMinutes;
    Ticket(String vehiclePlate, long durationMinutes) {
        this.vehiclePlate = vehiclePlate;
        this.durationMinutes = durationMinutes;
    }
}

// keep jobs separate
class ParkingService {
    Ticket park(Vehicle v) {
        System.out.println("Parking vehicle " + v.plate);
        return new Ticket(v.plate, 90);
    }
}

class PricingService {
    double price(Ticket t) {
        double ratePerHour = 20.0;
        return Math.ceil(t.durationMinutes / 60.0) * ratePerHour;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <iomanip>

class Vehicle {
public:
    std::string plate;
    Vehicle(std::string plate) : plate(plate) {}
};

class Ticket {
public:
    std::string vehiclePlate;
    long durationMinutes;
    Ticket(std::string vehiclePlate, long durationMinutes)
        : vehiclePlate(vehiclePlate), durationMinutes(durationMinutes) {}
};

// keep jobs separate
class ParkingService {
public:
    Ticket park(const Vehicle& v) {
        std::cout << "Parking vehicle " << v.plate << std::endl;
        return Ticket(v.plate, 90);
    }
};

class PricingService {
public:
    double price(const Ticket& t) {
        double ratePerHour = 20.0;
        return std::ceil(t.durationMinutes / 60.0) * ratePerHour;
    }
};

int main() {
    ParkingService parkingService;
    PricingService pricingService;

    Vehicle vehicle("KA-01-HH-1234");
    Ticket ticket = parkingService.park(vehicle);
    double fee = pricingService.price(ticket);

    std::cout << std::fixed << std::setprecision(1);
    std::cout << "Fee due: " << fee << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        ParkingService parkingService = new ParkingService();
        PricingService pricingService = new PricingService();

        Vehicle vehicle = new Vehicle("KA-01-HH-1234");
        Ticket ticket = parkingService.Park(vehicle);
        double fee = pricingService.Price(ticket);

        Console.WriteLine("Fee due: " + fee.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Vehicle
{
    public string plate;
    public Vehicle(string plate) { this.plate = plate; }
}

class Ticket
{
    public string vehiclePlate;
    public long durationMinutes;
    public Ticket(string vehiclePlate, long durationMinutes)
    {
        this.vehiclePlate = vehiclePlate;
        this.durationMinutes = durationMinutes;
    }
}

// keep jobs separate
class ParkingService
{
    public Ticket Park(Vehicle v)
    {
        Console.WriteLine("Parking vehicle " + v.plate);
        return new Ticket(v.plate, 90);
    }
}

class PricingService
{
    public double Price(Ticket t)
    {
        double ratePerHour = 20.0;
        return Math.Ceiling(t.durationMinutes / 60.0) * ratePerHour;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type Vehicle struct {
	plate string
}

type Ticket struct {
	vehiclePlate    string
	durationMinutes int64
}

// keep jobs separate
type ParkingService struct{}

func (s *ParkingService) park(v *Vehicle) *Ticket {
	fmt.Println("Parking vehicle " + v.plate)
	return &Ticket{vehiclePlate: v.plate, durationMinutes: 90}
}

type PricingService struct{}

func (s *PricingService) price(t *Ticket) float64 {
	ratePerHour := 20.0
	return math.Ceil(float64(t.durationMinutes)/60.0) * ratePerHour
}

func main() {
	parkingService := &ParkingService{}
	pricingService := &PricingService{}

	vehicle := &Vehicle{plate: "KA-01-HH-1234"}
	ticket := parkingService.park(vehicle)
	fee := pricingService.price(ticket)

	fmt.Printf("Fee due: %.1f\n", fee)
}
```

> **Do not overdo it**
> 
> Principles have a cost. Apply them to solve a real problem, not to look advanced. A handful of clean classes beats a maze of tiny ones.

---

## 7. Step Six: Choose Patterns Wisely

![Signals in the problem point to the right design pattern](../images/approach-lld-problems/1782942187162-303649545.png)

Reach for a design pattern only when the problem clearly calls for one. Patterns are tools, not trophies.

| Signal | Pattern that fits |
|---|---|
| Several pricing rules | Strategy |
| Create the right vehicle by type | Factory |
| Notify displays when a spot frees up | Observer |

If no pattern fits, use plain classes. Choosing Design Patterns has its own lesson on when each one earns its place.

---

## 8. Step Seven: Write the Core Classes

Now put it together in code. Write the key classes with their fields and the methods that support your use cases. You do not need every line, just enough to show the structure clearly.

**javascript**

```javascript
class ParkingLot {
    private List<Level> levels;
    private PricingService pricing;

    public Ticket park(Vehicle vehicle) {
        Spot spot = findFreeSpot(vehicle.getType());
        spot.occupy(vehicle);
        return new Ticket(vehicle, spot);
    }

    public double unpark(Ticket ticket) {
        ticket.getSpot().free();
        return pricing.price(ticket);
    }
}
```

**python**

```python
from enum import Enum


class VehicleType(Enum):
    CAR = "CAR"
    BIKE = "BIKE"
    TRUCK = "TRUCK"


class Vehicle:
    def __init__(self, plate, vehicle_type):
        self.plate = plate
        self.type = vehicle_type

    def get_type(self):
        return self.type


class Spot:
    def __init__(self, spot_id, fits):
        self.id = spot_id
        self.fits = fits
        self.free = True

    def occupy(self, vehicle):
        self.free = False

    def release(self):
        self.free = True


class Level:
    def __init__(self):
        self.spots = []


class Ticket:
    def __init__(self, vehicle, spot):
        self.vehicle = vehicle
        self.spot = spot

    def get_spot(self):
        return self.spot


class PricingService:
    def price(self, ticket):
        return 40.0   # flat demo rate


class ParkingLot:
    def __init__(self):
        self.levels = []
        self.pricing = PricingService()

    def add_level(self, level):
        self.levels.append(level)

    def _find_free_spot(self, vehicle_type):
        for level in self.levels:
            for spot in level.spots:
                if spot.free and spot.fits == vehicle_type:
                    return spot
        return None

    def park(self, vehicle):
        spot = self._find_free_spot(vehicle.get_type())
        spot.occupy(vehicle)
        return Ticket(vehicle, spot)

    def unpark(self, ticket):
        ticket.get_spot().release()
        return self.pricing.price(ticket)


if __name__ == "__main__":
    level = Level()
    level.spots.append(Spot(1, VehicleType.CAR))
    level.spots.append(Spot(2, VehicleType.CAR))

    lot = ParkingLot()
    lot.add_level(level)

    car = Vehicle("KA-01-HH-1234", VehicleType.CAR)
    ticket = lot.park(car)
    print(f"Parked in spot {ticket.get_spot().id}")

    fee = lot.unpark(ticket)
    print(f"Fee due: {fee}")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Level level = new Level();
        level.spots.add(new Spot(1, VehicleType.CAR));
        level.spots.add(new Spot(2, VehicleType.CAR));

        ParkingLot lot = new ParkingLot();
        lot.addLevel(level);

        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Ticket ticket = lot.park(car);
        System.out.println("Parked in spot " + ticket.getSpot().id);

        double fee = lot.unpark(ticket);
        System.out.println("Fee due: " + fee);
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

class Vehicle {
    String plate;
    VehicleType type;
    Vehicle(String plate, VehicleType type) {
        this.plate = plate;
        this.type = type;
    }
    VehicleType getType() { return type; }
}

class Spot {
    int id;
    VehicleType fits;
    boolean free = true;
    Spot(int id, VehicleType fits) {
        this.id = id;
        this.fits = fits;
    }
    void occupy(Vehicle v) { free = false; }
    void free() { free = true; }
}

class Level {
    List<Spot> spots = new ArrayList<>();
}

class Ticket {
    Vehicle vehicle;
    Spot spot;
    Ticket(Vehicle vehicle, Spot spot) {
        this.vehicle = vehicle;
        this.spot = spot;
    }
    Spot getSpot() { return spot; }
}

class PricingService {
    double price(Ticket ticket) {
        return 40.0;   // flat demo rate
    }
}

class ParkingLot {
    private List<Level> levels = new ArrayList<>();
    private PricingService pricing = new PricingService();

    void addLevel(Level level) { levels.add(level); }

    private Spot findFreeSpot(VehicleType type) {
        for (Level level : levels) {
            for (Spot spot : level.spots) {
                if (spot.free && spot.fits == type) {
                    return spot;
                }
            }
        }
        return null;
    }

    public Ticket park(Vehicle vehicle) {
        Spot spot = findFreeSpot(vehicle.getType());
        spot.occupy(vehicle);
        return new Ticket(vehicle, spot);
    }

    public double unpark(Ticket ticket) {
        ticket.getSpot().free();
        return pricing.price(ticket);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

enum class VehicleType { CAR, BIKE, TRUCK };

class Vehicle {
public:
    std::string plate;
    VehicleType type;
    Vehicle(std::string plate, VehicleType type) : plate(plate), type(type) {}
    VehicleType getType() const { return type; }
};

class Spot {
public:
    int id;
    VehicleType fits;
    bool free;
    Spot(int id, VehicleType fits) : id(id), fits(fits), free(true) {}
    void occupy(const Vehicle& v) { free = false; }
    void release() { free = true; }
};

class Level {
public:
    std::vector<Spot> spots;
};

class Ticket {
public:
    Vehicle vehicle;
    Spot spot;
    Ticket(Vehicle vehicle, Spot spot) : vehicle(vehicle), spot(spot) {}
    Spot& getSpot() { return spot; }
};

class PricingService {
public:
    double price(const Ticket& ticket) {
        return 40.0;   // flat demo rate
    }
};

class ParkingLot {
private:
    std::vector<Level> levels;
    PricingService pricing;

    Spot* findFreeSpot(VehicleType type) {
        for (auto& level : levels) {
            for (auto& spot : level.spots) {
                if (spot.free && spot.fits == type) {
                    return &spot;
                }
            }
        }
        return nullptr;
    }

public:
    void addLevel(const Level& level) { levels.push_back(level); }

    Ticket park(const Vehicle& vehicle) {
        Spot* spot = findFreeSpot(vehicle.getType());
        spot->occupy(vehicle);
        return Ticket(vehicle, *spot);
    }

    double unpark(Ticket& ticket) {
        ticket.getSpot().release();
        return pricing.price(ticket);
    }
};

int main() {
    Level level;
    level.spots.push_back(Spot(1, VehicleType::CAR));
    level.spots.push_back(Spot(2, VehicleType::CAR));

    ParkingLot lot;
    lot.addLevel(level);

    Vehicle car("KA-01-HH-1234", VehicleType::CAR);
    Ticket ticket = lot.park(car);
    std::cout << "Parked in spot " << ticket.getSpot().id << std::endl;

    double fee = lot.unpark(ticket);
    std::cout << std::fixed << std::setprecision(1);
    std::cout << "Fee due: " << fee << std::endl;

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
    public static void Main(string[] args)
    {
        Level level = new Level();
        level.spots.Add(new Spot(1, VehicleType.CAR));
        level.spots.Add(new Spot(2, VehicleType.CAR));

        ParkingLot lot = new ParkingLot();
        lot.AddLevel(level);

        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Ticket ticket = lot.Park(car);
        Console.WriteLine("Parked in spot " + ticket.GetSpot().id);

        double fee = lot.Unpark(ticket);
        Console.WriteLine("Fee due: " + fee.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

class Vehicle
{
    public string plate;
    public VehicleType type;
    public Vehicle(string plate, VehicleType type)
    {
        this.plate = plate;
        this.type = type;
    }
    public VehicleType GetVehicleType() { return type; }
}

class Spot
{
    public int id;
    public VehicleType fits;
    public bool free = true;
    public Spot(int id, VehicleType fits)
    {
        this.id = id;
        this.fits = fits;
    }
    public void Occupy(Vehicle v) { free = false; }
    public void Free() { free = true; }
}

class Level
{
    public List<Spot> spots = new List<Spot>();
}

class Ticket
{
    public Vehicle vehicle;
    public Spot spot;
    public Ticket(Vehicle vehicle, Spot spot)
    {
        this.vehicle = vehicle;
        this.spot = spot;
    }
    public Spot GetSpot() { return spot; }
}

class PricingService
{
    public double Price(Ticket ticket)
    {
        return 40.0;   // flat demo rate
    }
}

class ParkingLot
{
    private List<Level> levels = new List<Level>();
    private PricingService pricing = new PricingService();

    public void AddLevel(Level level) { levels.Add(level); }

    private Spot FindFreeSpot(VehicleType type)
    {
        foreach (Level level in levels)
        {
            foreach (Spot spot in level.spots)
            {
                if (spot.free && spot.fits == type)
                {
                    return spot;
                }
            }
        }
        return null;
    }

    public Ticket Park(Vehicle vehicle)
    {
        Spot spot = FindFreeSpot(vehicle.GetVehicleType());
        spot.Occupy(vehicle);
        return new Ticket(vehicle, spot);
    }

    public double Unpark(Ticket ticket)
    {
        ticket.GetSpot().Free();
        return pricing.Price(ticket);
    }
}
```

**go**

```go
package main

import "fmt"

type VehicleType int

const (
	CAR VehicleType = iota
	BIKE
	TRUCK
)

type Vehicle struct {
	plate       string
	vehicleType VehicleType
}

func (v *Vehicle) getType() VehicleType { return v.vehicleType }

type Spot struct {
	id   int
	fits VehicleType
	free bool
}

func NewSpot(id int, fits VehicleType) *Spot {
	return &Spot{id: id, fits: fits, free: true}
}

func (s *Spot) occupy(v *Vehicle) { s.free = false }
func (s *Spot) release()          { s.free = true }

type Level struct {
	spots []*Spot
}

type Ticket struct {
	vehicle *Vehicle
	spot    *Spot
}

func (t *Ticket) getSpot() *Spot { return t.spot }

type PricingService struct{}

func (p *PricingService) price(ticket *Ticket) float64 {
	return 40.0 // flat demo rate
}

type ParkingLot struct {
	levels  []*Level
	pricing *PricingService
}

func NewParkingLot() *ParkingLot {
	return &ParkingLot{pricing: &PricingService{}}
}

func (p *ParkingLot) addLevel(level *Level) { p.levels = append(p.levels, level) }

func (p *ParkingLot) findFreeSpot(t VehicleType) *Spot {
	for _, level := range p.levels {
		for _, spot := range level.spots {
			if spot.free && spot.fits == t {
				return spot
			}
		}
	}
	return nil
}

func (p *ParkingLot) park(vehicle *Vehicle) *Ticket {
	spot := p.findFreeSpot(vehicle.getType())
	spot.occupy(vehicle)
	return &Ticket{vehicle: vehicle, spot: spot}
}

func (p *ParkingLot) unpark(ticket *Ticket) float64 {
	ticket.getSpot().release()
	return p.pricing.price(ticket)
}

func main() {
	level := &Level{}
	level.spots = append(level.spots, NewSpot(1, CAR))
	level.spots = append(level.spots, NewSpot(2, CAR))

	lot := NewParkingLot()
	lot.addLevel(level)

	car := &Vehicle{plate: "KA-01-HH-1234", vehicleType: CAR}
	ticket := lot.park(car)
	fmt.Printf("Parked in spot %d\n", ticket.getSpot().id)

	fee := lot.unpark(ticket)
	fmt.Printf("Fee due: %.1f\n", fee)
}
```

Notice how the class reads like the use cases: park and unpark. Good structure makes the code almost describe itself.

---

## 9. Step Eight: Handle Follow Ups

![Extend the design by adding a new class, do not rewrite](../images/approach-lld-problems/1782942193693-663868687.png)

You are not done when the first design works. The interviewer will push: "now add electric charging spots", "now support monthly passes". A clean design absorbs these by adding classes, not rewriting them.

**javascript**

```javascript
// a new spot type is just a new class, nothing else breaks
class ElectricSpot extends Spot {
    void startCharging() { ... }
}
```

**python**

```python
class Spot:
    def __init__(self, spot_id):
        self.id = spot_id
        self.free = True

    def occupy(self):
        self.free = False

    def release(self):
        self.free = True


# a new spot type is just a new class, nothing else breaks
class ElectricSpot(Spot):
    def __init__(self, spot_id):
        super().__init__(spot_id)
        self.charging = False

    def start_charging(self):
        self.charging = True
        print(f"Spot {self.id} started charging")


if __name__ == "__main__":
    spot = ElectricSpot(5)
    spot.occupy()
    spot.start_charging()

    print(f"Spot free: {str(spot.free).lower()}")
    print(f"Spot charging: {str(spot.charging).lower()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ElectricSpot spot = new ElectricSpot(5);
        spot.occupy();
        spot.startCharging();

        System.out.println("Spot free: " + spot.free);
        System.out.println("Spot charging: " + spot.charging);
    }
}

class Spot {
    int id;
    boolean free = true;
    Spot(int id) { this.id = id; }
    void occupy() { free = false; }
    void release() { free = true; }
}

// a new spot type is just a new class, nothing else breaks
class ElectricSpot extends Spot {
    boolean charging = false;

    ElectricSpot(int id) { super(id); }

    void startCharging() {
        charging = true;
        System.out.println("Spot " + id + " started charging");
    }
}
```

**cpp**

```cpp
#include <iostream>

class Spot {
public:
    int id;
    bool free;
    Spot(int id) : id(id), free(true) {}
    void occupy() { free = false; }
    void release() { free = true; }
};

// a new spot type is just a new class, nothing else breaks
class ElectricSpot : public Spot {
public:
    bool charging;

    ElectricSpot(int id) : Spot(id), charging(false) {}

    void startCharging() {
        charging = true;
        std::cout << "Spot " << id << " started charging" << std::endl;
    }
};

int main() {
    std::cout << std::boolalpha;
    ElectricSpot spot(5);
    spot.occupy();
    spot.startCharging();

    std::cout << "Spot free: " << spot.free << std::endl;
    std::cout << "Spot charging: " << spot.charging << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ElectricSpot spot = new ElectricSpot(5);
        spot.Occupy();
        spot.StartCharging();

        Console.WriteLine("Spot free: " + spot.free.ToString().ToLower());
        Console.WriteLine("Spot charging: " + spot.charging.ToString().ToLower());
    }
}

class Spot
{
    public int id;
    public bool free = true;
    public Spot(int id) { this.id = id; }
    public void Occupy() { free = false; }
    public void Release() { free = true; }
}

// a new spot type is just a new class, nothing else breaks
class ElectricSpot : Spot
{
    public bool charging = false;

    public ElectricSpot(int id) : base(id) { }

    public void StartCharging()
    {
        charging = true;
        Console.WriteLine("Spot " + id + " started charging");
    }
}
```

**go**

```go
package main

import "fmt"

type Spot struct {
	id   int
	free bool
}

func (s *Spot) occupy()  { s.free = false }
func (s *Spot) release() { s.free = true }

// a new spot type is just a new class, nothing else breaks
type ElectricSpot struct {
	Spot
	charging bool
}

func NewElectricSpot(id int) *ElectricSpot {
	return &ElectricSpot{Spot: Spot{id: id, free: true}}
}

func (e *ElectricSpot) startCharging() {
	e.charging = true
	fmt.Printf("Spot %d started charging\n", e.id)
}

func main() {
	spot := NewElectricSpot(5)
	spot.occupy()
	spot.startCharging()

	fmt.Printf("Spot free: %t\n", spot.free)
	fmt.Printf("Spot charging: %t\n", spot.charging)
}
```

- Restate the new requirement in your own words.
- Name what kind of change it is, a new type or a new rule.
- Show where it slots into your existing design.

Handling Follow up Questions has its own lesson, because this phase often decides the result.

---

## 10. A Full Worked Example: Parking Lot

Let us run the entire framework end to end, so you see how the steps connect into one smooth flow.

#### Clarify and scope

Assume a multi level lot, several gates, three vehicle sizes, and hourly pricing. Monthly passes are out of scope for now.

#### Use cases

- Park a vehicle and issue a ticket
- Find a free spot that fits the vehicle
- Unpark and calculate the fee

#### Entities and relationships

ParkingLot has Levels, a Level has Spots, a Ticket links a Vehicle to a Spot, and Car and Truck are kinds of Vehicle.

#### The core classes

**javascript**

```javascript
abstract class Vehicle { String plate; abstract VehicleType type(); }
class Car extends Vehicle { VehicleType type() { return VehicleType.CAR; } }

class Spot {
    int id; VehicleType fits; boolean free = true;
    void occupy() { free = false; }
    void release() { free = true; }
}

class Ticket { Vehicle vehicle; Spot spot; long entryTime = now(); }
```

**python**

```python
from enum import Enum
import time
from abc import ABC, abstractmethod


class VehicleType(Enum):
    CAR = "CAR"
    BIKE = "BIKE"
    TRUCK = "TRUCK"


class Vehicle(ABC):
    def __init__(self, plate):
        self.plate = plate

    @abstractmethod
    def type(self):
        pass


class Car(Vehicle):
    def __init__(self, plate):
        super().__init__(plate)

    def type(self):
        return VehicleType.CAR


class Spot:
    def __init__(self, spot_id, fits):
        self.id = spot_id
        self.fits = fits
        self.free = True

    def occupy(self):
        self.free = False

    def release(self):
        self.free = True


class Ticket:
    def __init__(self, vehicle, spot):
        self.vehicle = vehicle
        self.spot = spot
        self.entry_time = int(time.time())


if __name__ == "__main__":
    car = Car("KA-01-HH-1234")
    spot = Spot(7, car.type())
    spot.occupy()

    ticket = Ticket(car, spot)

    print(f"Vehicle is a {ticket.vehicle.type().value}")
    print(f"Occupied spot {ticket.spot.id}")
    print(f"Entry time recorded: {str(ticket.entry_time > 0).lower()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car car = new Car("KA-01-HH-1234");
        Spot spot = new Spot(7, car.type());
        spot.occupy();

        Ticket ticket = new Ticket(car, spot);

        System.out.println("Vehicle is a " + ticket.vehicle.type());
        System.out.println("Occupied spot " + ticket.spot.id);
        System.out.println("Entry time recorded: " + (ticket.entryTime > 0));
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

abstract class Vehicle {
    String plate;
    Vehicle(String plate) { this.plate = plate; }
    abstract VehicleType type();
}

class Car extends Vehicle {
    Car(String plate) { super(plate); }
    VehicleType type() { return VehicleType.CAR; }
}

class Spot {
    int id;
    VehicleType fits;
    boolean free = true;
    Spot(int id, VehicleType fits) {
        this.id = id;
        this.fits = fits;
    }
    void occupy() { free = false; }
    void release() { free = true; }
}

class Ticket {
    Vehicle vehicle;
    Spot spot;
    long entryTime = now();

    Ticket(Vehicle vehicle, Spot spot) {
        this.vehicle = vehicle;
        this.spot = spot;
    }

    static long now() { return System.currentTimeMillis(); }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <chrono>

enum class VehicleType { CAR, BIKE, TRUCK };

class Vehicle {
public:
    std::string plate;
    Vehicle(std::string plate) : plate(plate) {}
    virtual VehicleType type() = 0;
    virtual ~Vehicle() {}
};

class Car : public Vehicle {
public:
    Car(std::string plate) : Vehicle(plate) {}
    VehicleType type() override { return VehicleType::CAR; }
};

class Spot {
public:
    int id;
    VehicleType fits;
    bool free;
    Spot(int id, VehicleType fits) : id(id), fits(fits), free(true) {}
    void occupy() { free = false; }
    void release() { free = true; }
};

std::string vehicleTypeToString(VehicleType type) {
    switch (type) {
        case VehicleType::CAR: return "CAR";
        case VehicleType::BIKE: return "BIKE";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "UNKNOWN";
}

long long now() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::system_clock::now().time_since_epoch()).count();
}

class Ticket {
public:
    Vehicle* vehicle;
    Spot spot;
    long long entryTime;

    Ticket(Vehicle* vehicle, Spot spot) : vehicle(vehicle), spot(spot), entryTime(now()) {}
};

int main() {
    std::cout << std::boolalpha;
    Car car("KA-01-HH-1234");
    Spot spot(7, car.type());
    spot.occupy();

    Ticket ticket(&car, spot);

    std::cout << "Vehicle is a " << vehicleTypeToString(ticket.vehicle->type()) << std::endl;
    std::cout << "Occupied spot " << ticket.spot.id << std::endl;
    std::cout << "Entry time recorded: " << (ticket.entryTime > 0) << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Car car = new Car("KA-01-HH-1234");
        Spot spot = new Spot(7, car.Type());
        spot.Occupy();

        Ticket ticket = new Ticket(car, spot);

        Console.WriteLine("Vehicle is a " + ticket.vehicle.Type());
        Console.WriteLine("Occupied spot " + ticket.spot.id);
        Console.WriteLine("Entry time recorded: " + (ticket.entryTime > 0).ToString().ToLower());
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

abstract class Vehicle
{
    public string plate;
    public Vehicle(string plate) { this.plate = plate; }
    public abstract VehicleType Type();
}

class Car : Vehicle
{
    public Car(string plate) : base(plate) { }
    public override VehicleType Type() { return VehicleType.CAR; }
}

class Spot
{
    public int id;
    public VehicleType fits;
    public bool free = true;
    public Spot(int id, VehicleType fits)
    {
        this.id = id;
        this.fits = fits;
    }
    public void Occupy() { free = false; }
    public void Release() { free = true; }
}

class Ticket
{
    public Vehicle vehicle;
    public Spot spot;
    public long entryTime = Now();

    public Ticket(Vehicle vehicle, Spot spot)
    {
        this.vehicle = vehicle;
        this.spot = spot;
    }

    public static long Now() { return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds(); }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type VehicleType int

const (
	CAR VehicleType = iota
	BIKE
	TRUCK
)

func (t VehicleType) String() string {
	switch t {
	case CAR:
		return "CAR"
	case BIKE:
		return "BIKE"
	case TRUCK:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type Vehicle interface {
	plate() string
	vehicleType() VehicleType
}

type Car struct {
	plateNumber string
}

func NewCar(plate string) *Car { return &Car{plateNumber: plate} }

func (c *Car) plate() string            { return c.plateNumber }
func (c *Car) vehicleType() VehicleType { return CAR }

type Spot struct {
	id   int
	fits VehicleType
	free bool
}

func NewSpot(id int, fits VehicleType) *Spot {
	return &Spot{id: id, fits: fits, free: true}
}

func (s *Spot) occupy()  { s.free = false }
func (s *Spot) release() { s.free = true }

type Ticket struct {
	vehicle   Vehicle
	spot      *Spot
	entryTime int64
}

func NewTicket(vehicle Vehicle, spot *Spot) *Ticket {
	return &Ticket{vehicle: vehicle, spot: spot, entryTime: now()}
}

func now() int64 { return time.Now().UnixNano() / int64(time.Millisecond) }

func main() {
	car := NewCar("KA-01-HH-1234")
	spot := NewSpot(7, car.vehicleType())
	spot.occupy()

	ticket := NewTicket(car, spot)

	fmt.Println("Vehicle is a " + ticket.vehicle.vehicleType().String())
	fmt.Printf("Occupied spot %d\n", ticket.spot.id)
	fmt.Printf("Entry time recorded: %t\n", ticket.entryTime > 0)
}
```

#### The service that ties it together

![The parking lot class diagram, the implementation structure](../images/approach-lld-problems/1782974125247-962164793.png)

**javascript**

```javascript
class ParkingLot {
    List<Level> levels;
    PricingStrategy pricing;

    Ticket park(Vehicle v) {
        Spot spot = findSpot(v.type());
        spot.occupy();
        return new Ticket(v, spot);
    }

    double unpark(Ticket t) {
        t.spot.release();
        return pricing.price(t);
    }
}
```

**python**

```python
from enum import Enum


class VehicleType(Enum):
    CAR = "CAR"
    BIKE = "BIKE"
    TRUCK = "TRUCK"


class Vehicle:
    def __init__(self, plate, vehicle_type):
        self.plate = plate
        self.vehicle_type = vehicle_type

    def type(self):
        return self.vehicle_type


class Spot:
    def __init__(self, spot_id, fits):
        self.id = spot_id
        self.fits = fits
        self.free = True

    def occupy(self):
        self.free = False

    def release(self):
        self.free = True


class Level:
    def __init__(self):
        self.spots = []


class Ticket:
    def __init__(self, vehicle, spot):
        self.vehicle = vehicle
        self.spot = spot


class PricingStrategy:
    def price(self, ticket):
        raise NotImplementedError


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return 30.0   # flat hourly demo rate


class ParkingLot:
    def __init__(self, pricing):
        self.levels = []
        self.pricing = pricing

    def add_level(self, level):
        self.levels.append(level)

    def _find_spot(self, vehicle_type):
        for level in self.levels:
            for spot in level.spots:
                if spot.free and spot.fits == vehicle_type:
                    return spot
        return None

    def park(self, vehicle):
        spot = self._find_spot(vehicle.type())
        spot.occupy()
        return Ticket(vehicle, spot)

    def unpark(self, ticket):
        ticket.spot.release()
        return self.pricing.price(ticket)


if __name__ == "__main__":
    level = Level()
    level.spots.append(Spot(1, VehicleType.CAR))

    lot = ParkingLot(HourlyPricing())
    lot.add_level(level)

    car = Vehicle("KA-01-HH-1234", VehicleType.CAR)
    ticket = lot.park(car)
    print(f"Parked, spot free: {str(ticket.spot.free).lower()}")

    fee = lot.unpark(ticket)
    print(f"Weekend follow up: swap in a WeekendPricing strategy, fee due: {fee}")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Level level = new Level();
        level.spots.add(new Spot(1, VehicleType.CAR));

        ParkingLot lot = new ParkingLot(new HourlyPricing());
        lot.addLevel(level);

        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Ticket ticket = lot.park(car);
        System.out.println("Parked, spot free: " + ticket.spot.free);

        double fee = lot.unpark(ticket);
        System.out.println("Weekend follow up: swap in a WeekendPricing strategy, fee due: " + fee);
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

class Vehicle {
    String plate;
    VehicleType type;
    Vehicle(String plate, VehicleType type) {
        this.plate = plate;
        this.type = type;
    }
    VehicleType type() { return type; }
}

class Spot {
    int id;
    VehicleType fits;
    boolean free = true;
    Spot(int id, VehicleType fits) {
        this.id = id;
        this.fits = fits;
    }
    void occupy() { free = false; }
    void release() { free = true; }
}

class Level {
    List<Spot> spots = new ArrayList<>();
}

class Ticket {
    Vehicle v;
    Spot spot;
    Ticket(Vehicle v, Spot spot) {
        this.v = v;
        this.spot = spot;
    }
}

interface PricingStrategy {
    double price(Ticket t);
}

class HourlyPricing implements PricingStrategy {
    public double price(Ticket t) {
        return 30.0;   // flat hourly demo rate
    }
}

class ParkingLot {
    List<Level> levels = new ArrayList<>();
    PricingStrategy pricing;

    ParkingLot(PricingStrategy pricing) {
        this.pricing = pricing;
    }

    void addLevel(Level level) { levels.add(level); }

    private Spot findSpot(VehicleType type) {
        for (Level level : levels) {
            for (Spot spot : level.spots) {
                if (spot.free && spot.fits == type) {
                    return spot;
                }
            }
        }
        return null;
    }

    Ticket park(Vehicle v) {
        Spot spot = findSpot(v.type());
        spot.occupy();
        return new Ticket(v, spot);
    }

    double unpark(Ticket t) {
        t.spot.release();
        return pricing.price(t);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>
#include <memory>

enum class VehicleType { CAR, BIKE, TRUCK };

class Vehicle {
public:
    std::string plate;
    VehicleType vehicleType;
    Vehicle(std::string plate, VehicleType vehicleType) : plate(plate), vehicleType(vehicleType) {}
    VehicleType type() const { return vehicleType; }
};

class Spot {
public:
    int id;
    VehicleType fits;
    bool free;
    Spot(int id, VehicleType fits) : id(id), fits(fits), free(true) {}
    void occupy() { free = false; }
    void release() { free = true; }
};

class Level {
public:
    std::vector<Spot> spots;
};

class Ticket {
public:
    Vehicle v;
    Spot spot;
    Ticket(Vehicle v, Spot spot) : v(v), spot(spot) {}
};

class PricingStrategy {
public:
    virtual double price(const Ticket& t) = 0;
    virtual ~PricingStrategy() {}
};

class HourlyPricing : public PricingStrategy {
public:
    double price(const Ticket& t) override {
        return 30.0;   // flat hourly demo rate
    }
};

class ParkingLot {
public:
    std::vector<Level> levels;
    std::shared_ptr<PricingStrategy> pricing;

    ParkingLot(std::shared_ptr<PricingStrategy> pricing) : pricing(pricing) {}

    void addLevel(const Level& level) { levels.push_back(level); }

    Spot* findSpot(VehicleType type) {
        for (auto& level : levels) {
            for (auto& spot : level.spots) {
                if (spot.free && spot.fits == type) {
                    return &spot;
                }
            }
        }
        return nullptr;
    }

    Ticket park(const Vehicle& v) {
        Spot* spot = findSpot(v.type());
        spot->occupy();
        return Ticket(v, *spot);
    }

    double unpark(Ticket& t) {
        t.spot.release();
        return pricing->price(t);
    }
};

int main() {
    std::cout << std::boolalpha;
    Level level;
    level.spots.push_back(Spot(1, VehicleType::CAR));

    ParkingLot lot(std::make_shared<HourlyPricing>());
    lot.addLevel(level);

    Vehicle car("KA-01-HH-1234", VehicleType::CAR);
    Ticket ticket = lot.park(car);
    std::cout << "Parked, spot free: " << ticket.spot.free << std::endl;

    double fee = lot.unpark(ticket);
    std::cout << std::fixed << std::setprecision(1);
    std::cout << "Weekend follow up: swap in a WeekendPricing strategy, fee due: " << fee << std::endl;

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
    public static void Main(string[] args)
    {
        Level level = new Level();
        level.spots.Add(new Spot(1, VehicleType.CAR));

        ParkingLot lot = new ParkingLot(new HourlyPricing());
        lot.AddLevel(level);

        Vehicle car = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Ticket ticket = lot.Park(car);
        Console.WriteLine("Parked, spot free: " + ticket.spot.free.ToString().ToLower());

        double fee = lot.Unpark(ticket);
        Console.WriteLine("Weekend follow up: swap in a WeekendPricing strategy, fee due: " + fee.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

enum VehicleType { CAR, BIKE, TRUCK }

class Vehicle
{
    public string plate;
    public VehicleType type;
    public Vehicle(string plate, VehicleType type)
    {
        this.plate = plate;
        this.type = type;
    }
    public VehicleType Type() { return type; }
}

class Spot
{
    public int id;
    public VehicleType fits;
    public bool free = true;
    public Spot(int id, VehicleType fits)
    {
        this.id = id;
        this.fits = fits;
    }
    public void Occupy() { free = false; }
    public void Release() { free = true; }
}

class Level
{
    public List<Spot> spots = new List<Spot>();
}

class Ticket
{
    public Vehicle v;
    public Spot spot;
    public Ticket(Vehicle v, Spot spot)
    {
        this.v = v;
        this.spot = spot;
    }
}

interface PricingStrategy
{
    double Price(Ticket t);
}

class HourlyPricing : PricingStrategy
{
    public double Price(Ticket t)
    {
        return 30.0;   // flat hourly demo rate
    }
}

class ParkingLot
{
    public List<Level> levels = new List<Level>();
    public PricingStrategy pricing;

    public ParkingLot(PricingStrategy pricing)
    {
        this.pricing = pricing;
    }

    public void AddLevel(Level level) { levels.Add(level); }

    private Spot FindSpot(VehicleType type)
    {
        foreach (Level level in levels)
        {
            foreach (Spot spot in level.spots)
            {
                if (spot.free && spot.fits == type)
                {
                    return spot;
                }
            }
        }
        return null;
    }

    public Ticket Park(Vehicle v)
    {
        Spot spot = FindSpot(v.Type());
        spot.Occupy();
        return new Ticket(v, spot);
    }

    public double Unpark(Ticket t)
    {
        t.spot.Release();
        return pricing.Price(t);
    }
}
```

**go**

```go
package main

import "fmt"

type VehicleType int

const (
	CAR VehicleType = iota
	BIKE
	TRUCK
)

type Vehicle struct {
	plate       string
	vehicleType VehicleType
}

func (v *Vehicle) getType() VehicleType { return v.vehicleType }

type Spot struct {
	id   int
	fits VehicleType
	free bool
}

func NewSpot(id int, fits VehicleType) *Spot {
	return &Spot{id: id, fits: fits, free: true}
}

func (s *Spot) occupy()  { s.free = false }
func (s *Spot) release() { s.free = true }

type Level struct {
	spots []*Spot
}

type Ticket struct {
	v    *Vehicle
	spot *Spot
}

type PricingStrategy interface {
	price(t *Ticket) float64
}

type HourlyPricing struct{}

func (h *HourlyPricing) price(t *Ticket) float64 {
	return 30.0 // flat hourly demo rate
}

type ParkingLot struct {
	levels  []*Level
	pricing PricingStrategy
}

func NewParkingLot(pricing PricingStrategy) *ParkingLot {
	return &ParkingLot{pricing: pricing}
}

func (p *ParkingLot) addLevel(level *Level) { p.levels = append(p.levels, level) }

func (p *ParkingLot) findSpot(t VehicleType) *Spot {
	for _, level := range p.levels {
		for _, spot := range level.spots {
			if spot.free && spot.fits == t {
				return spot
			}
		}
	}
	return nil
}

func (p *ParkingLot) park(v *Vehicle) *Ticket {
	spot := p.findSpot(v.getType())
	spot.occupy()
	return &Ticket{v: v, spot: spot}
}

func (p *ParkingLot) unpark(t *Ticket) float64 {
	t.spot.release()
	return p.pricing.price(t)
}

func main() {
	level := &Level{}
	level.spots = append(level.spots, NewSpot(1, CAR))

	lot := NewParkingLot(&HourlyPricing{})
	lot.addLevel(level)

	car := &Vehicle{plate: "KA-01-HH-1234", vehicleType: CAR}
	ticket := lot.park(car)
	fmt.Printf("Parked, spot free: %t\n", ticket.spot.free)

	fee := lot.unpark(ticket)
	fmt.Printf("Weekend follow up: swap in a WeekendPricing strategy, fee due: %.1f\n", fee)
}
```

> 🧪 **The follow up**
> 
> Interviewer: add different pricing for weekends. Answer: pricing is already a Strategy, so I add one WeekendPricing class and inject it. No existing class changes. That is the whole design paying off.

Every step flowed into the next, and the final follow up was easy because the earlier steps kept the design clean. That is the power of the framework.

---

## 11. Managing Your Forty Five Minutes

![How to budget the forty five minutes of an LLD interview](../images/approach-lld-problems/1782942190518-587296288.png)

Time is a resource you must budget. Here is a sensible split for a typical session.

| Phase | Rough time | Goal |
|---|---|---|
| Clarify and use cases | 8 minutes | Agree scope and actions |
| Entities and relationships | 10 minutes | A clear class map |
| Core class design | 15 minutes | Clean classes with methods |
| Follow ups and extensions | 10 minutes | Show the design can grow |

> **The classic time trap**
> 
> Do not spend twenty minutes on a perfect diagram and then run out of time to write classes. Keep every phase moving.

---

## 12. Communicate While You Design

![Narrating your thinking is a strong signal, silence is weak](../images/approach-lld-problems/1782942192083-68635231.png)

A silent designer is a scary designer. Narrate your thinking so the interviewer can follow, agree, and even nudge you back on track.

- Say what step you are on: "let me clarify the scope first".
- Explain each choice: "I will make pricing its own class so it can change independently".
- Check in: "does this scope sound right before I design?".
- Think out loud when stuck, so the interviewer can help.

> The interviewer cannot read your mind. Every good decision you make in silence is a decision they did not see you make.

---

## 13. What Interviewers Are Scoring

Behind the friendly chat, the interviewer is filling a mental scorecard. Knowing it helps you aim.

| They check | How you show it |
|---|---|
| Requirement handling | You clarify before designing |
| Class design | Each class has one clear job |
| Extensibility | New features add classes, not edits |
| Communication | You explain your thinking clearly |

Aim to give clear evidence for each row, and you will score well even if the design is not perfect.

---

## 14. Common Mistakes

**✅ Pros**

- Clarify before designing
- Talk through your thinking
- Start simple, then extend
- Give each class one job
- Use patterns only when they help

**❌ Cons**

- Coding in the first minute
- Designing in silence
- Chasing a perfect first pass
- One giant class doing everything
- Forcing patterns to look clever

---

## 15. Common Questions

**Should I start with UML or code?** - Either works. Clarify and list entities first, then use whichever helps you think. The UML First vs Code First lesson compares them.

**What if I cannot think of a pattern?** - Then do not use one. Clean plain classes are always acceptable. Patterns are a bonus, never a requirement.

**How much code should I actually write?** - Enough to show the structure: the key classes, fields, and important methods. You rarely need every line.

**What if I get stuck halfway?** - Return to the requirements and entities. Almost every stuck moment is fixed by re grounding in what the system must do.

**Is it fine to change my design midway?** - Yes. Say why you are changing it. Adapting cleanly is a strength, not a weakness.

---

## 16. Key Takeaways

- LLD tests clear thinking and communication, not just code.
- Never code before you clarify and plan.
- Follow the eight steps: clarify, use cases, entities, relationships, principles, patterns, code, follow ups.
- Keep each class focused on a single responsibility.
- Use patterns only when the problem genuinely calls for them.
- A clean design absorbs follow ups by adding classes, not rewriting.
- Talk out loud the entire time.

Master this framework and LLD stops being scary. Every problem becomes the same calm sequence, and the lessons that follow drill deep into each step.
