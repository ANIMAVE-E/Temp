# Identifying Relationships

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/identifying-relationships

*Entities on their own are just a pile of classes. What turns them into a system is how they connect. Relationships describe who owns whom, who uses whom, and who is a kind of whom.*

![Topic overview: identifying-relationships](../images/identifying-relationships/1782974116196-612582780.png)

Once you have your entities, ask a simple question about each pair: how do these two relate? The answers turn a loose list of classes into a real, working design.

> **The two magic questions**
> 
> For any pair of entities, ask "is a" or "has a". Those two questions unlock almost every relationship you will ever need to model.

---

## 1. Why Relationships Matter

![The four kinds of relationship between classes](../images/identifying-relationships/1782972218059-593190215.png)

Relationships decide how your classes reference each other, and getting them right keeps the whole design clean and flexible.

- They show which class holds a reference to which other class.
- They reveal ownership, like a parking lot owning its slots.
- They guide where behaviour and data should live.
- They shape how the design grows when new features arrive.

---

#### The Two Big Questions: Is A and Has A

Almost every relationship is one of these two. Learn to ask both for every pair of entities.

#### Is a: inheritance

When one entity is a specialised kind of another, that is an is a relationship, modelled with inheritance. A Car is a Vehicle. A Truck is a Vehicle.

#### Has a: association, aggregation, composition

When one entity contains or uses another, that is a has a relationship. A ParkingLot has Slots. A Ticket has a Vehicle. Most relationships are some form of has a.

> Start every pair with these two questions. Is a Car a Vehicle? That is inheritance. Does a ParkingLot have Slots? That is has a.

---

## 2. Association: One Class Uses Another

The loosest link. One class simply uses another, without owning it. Neither controls the other lifetime.

**javascript**

```javascript
class Driver {
    void drive(Car car) {   // a driver uses a car, but owns nothing
        car.start();
    }
}
```

**python**

```python
class Car:
    def start(self):
        print("Car started")


class Driver:
    def drive(self, car):  # a driver uses a car, but owns nothing
        car.start()


if __name__ == "__main__":
    driver = Driver()
    car = Car()
    driver.drive(car)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Driver driver = new Driver();
        Car car = new Car();
        driver.drive(car);
    }
}

class Car {
    void start() {
        System.out.println("Car started");
    }
}

class Driver {
    void drive(Car car) {   // a driver uses a car, but owns nothing
        car.start();
    }
}
```

**cpp**

```cpp
#include <iostream>

class Car {
public:
    void start() {
        std::cout << "Car started" << std::endl;
    }
};

class Driver {
public:
    void drive(Car& car) {   // a driver uses a car, but owns nothing
        car.start();
    }
};

int main() {
    Driver driver;
    Car car;
    driver.drive(car);
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public void Start()
    {
        Console.WriteLine("Car started");
    }
}

class Driver
{
    public void Drive(Car car)
    {
        car.Start();
    }
}

class Program
{
    static void Main(string[] args)
    {
        Driver driver = new Driver();
        Car car = new Car();
        driver.Drive(car);
    }
}
```

**go**

```go
package main

import "fmt"

type Car struct{}

func (c *Car) start() {
	fmt.Println("Car started")
}

type Driver struct{}

func (d *Driver) drive(car *Car) {
	car.start()
}

func main() {
	driver := &Driver{}
	car := &Car{}
	driver.drive(car)
}
```

Association is common for temporary interactions, like a service using a repository, where the two are related but independent.

---

#### Aggregation: Has A, But Can Live Alone

A stronger has a, where one entity holds another, but the held part can exist on its own even without the whole.

**javascript**

```javascript
class Team {
    private List<Player> players;   // team has players
}
// but a Player still exists even if the Team disbands
```

**python**

```python
class Player:
    def __init__(self, name):
        self.name = name


class Team:
    def __init__(self, players):
        self.players = players  # team has players


# but a Player still exists even if the Team disbands

if __name__ == "__main__":
    messi = Player("Messi")
    alba = Player("Alba")
    team = Team([messi, alba])
    team = None  # team disbands
    print(f"{messi.name} still exists after the team disbanded")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Player messi = new Player("Messi");
        Player alba = new Player("Alba");
        Team team = new Team(new ArrayList<>(List.of(messi, alba)));
        team = null; // team disbands
        System.out.println(messi.getName() + " still exists after the team disbanded");
    }
}

class Player {
    private String name;

    Player(String name) {
        this.name = name;
    }

    String getName() {
        return name;
    }
}

class Team {
    private List<Player> players;   // team has players

    Team(List<Player> players) {
        this.players = players;
    }
}
// but a Player still exists even if the Team disbands
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Player {
public:
    explicit Player(std::string name) : name(std::move(name)) {}
    std::string getName() const { return name; }

private:
    std::string name;
};

class Team {
public:
    explicit Team(std::vector<Player*> players) : players(std::move(players)) {}   // team has players

private:
    std::vector<Player*> players;
};
// but a Player still exists even if the Team disbands

int main() {
    Player messi("Messi");
    Player alba("Alba");
    {
        Team team({&messi, &alba});
        // team goes out of scope here and disbands
    }
    std::cout << messi.getName() << " still exists after the team disbanded" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Player
{
    private string name;

    public Player(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }
}

class Team
{
    private List<Player> players;

    public Team(List<Player> players)
    {
        this.players = players;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Player messi = new Player("Messi");
        Player alba = new Player("Alba");
        Team team = new Team(new List<Player> { messi, alba });
        team = null;
        Console.WriteLine(messi.GetName() + " still exists after the team disbanded");
    }
}
```

**go**

```go
package main

import "fmt"

type Player struct {
	name string
}

func NewPlayer(name string) *Player {
	return &Player{name: name}
}

func (p *Player) getName() string {
	return p.name
}

type Team struct {
	players []*Player
}

func NewTeam(players []*Player) *Team {
	return &Team{players: players}
}

func main() {
	messi := NewPlayer("Messi")
	alba := NewPlayer("Alba")
	team := NewTeam([]*Player{messi, alba})
	_ = team
	team = nil
	fmt.Println(messi.getName() + " still exists after the team disbanded")
}
```

Aggregation says "this belongs with that, loosely". The part is shared or independent, and it does not vanish when the whole is gone.

---

## 3. Composition: Has A, And Owns Its Life

![A house owns its rooms, they die with it](../images/identifying-relationships/1782972219795-522098402.png)

The strongest has a. The part cannot live without the whole. When the whole is destroyed, so are its parts.

**javascript**

```javascript
class House {
    private List<Room> rooms;   // rooms belong entirely to this house
}
// destroy the House and its Rooms cease to exist too
```

**python**

```python
class Room:
    def __init__(self, name):
        self.name = name


class House:
    def __init__(self):
        self.rooms = [Room("Bedroom"), Room("Kitchen")]  # rooms belong entirely to this house

    def destroy(self):
        print("House destroyed, and its rooms cease to exist too")
        self.rooms = None


# destroy the House and its Rooms cease to exist too

if __name__ == "__main__":
    house = House()
    house.destroy()
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        House house = new House();
        house.destroy();
    }
}

class Room {
    private String name;

    Room(String name) {
        this.name = name;
    }

    String getName() {
        return name;
    }
}

class House {
    private List<Room> rooms;   // rooms belong entirely to this house

    House() {
        rooms = new ArrayList<>();
        rooms.add(new Room("Bedroom"));
        rooms.add(new Room("Kitchen"));
    }

    void destroy() {
        System.out.println("House destroyed, and its rooms cease to exist too");
        rooms = null;
    }
}
// destroy the House and its Rooms cease to exist too
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Room {
public:
    explicit Room(std::string name) : name(std::move(name)) {}
    std::string getName() const { return name; }

private:
    std::string name;
};

class House {
public:
    House() {
        rooms.emplace_back("Bedroom");
        rooms.emplace_back("Kitchen");   // rooms belong entirely to this house
    }
    // the Rooms are stored by value, so destroying the House destroys them too

    void destroy() {
        std::cout << "House destroyed, and its rooms cease to exist too" << std::endl;
        rooms.clear();
    }

private:
    std::vector<Room> rooms;
};

int main() {
    House house;
    house.destroy();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Room
{
    private string name;

    public Room(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }
}

class House
{
    private List<Room> rooms;

    public House()
    {
        rooms = new List<Room>();
        rooms.Add(new Room("Bedroom"));
        rooms.Add(new Room("Kitchen"));
    }

    public void Destroy()
    {
        Console.WriteLine("House destroyed, and its rooms cease to exist too");
        rooms = null;
    }
}

class Program
{
    static void Main(string[] args)
    {
        House house = new House();
        house.Destroy();
    }
}
```

**go**

```go
package main

import "fmt"

type Room struct {
	name string
}

func NewRoom(name string) *Room {
	return &Room{name: name}
}

func (r *Room) getName() string {
	return r.name
}

type House struct {
	rooms []*Room
}

func NewHouse() *House {
	h := &House{}
	h.rooms = append(h.rooms, NewRoom("Bedroom"))
	h.rooms = append(h.rooms, NewRoom("Kitchen"))
	return h
}

func (h *House) destroy() {
	fmt.Println("House destroyed, and its rooms cease to exist too")
	h.rooms = nil
}

func main() {
	house := NewHouse()
	house.destroy()
}
```

Composition says "this is truly part of that". A parking lot owns its slots, a house owns its rooms. The parts have no meaning on their own.

---

#### Aggregation vs Composition

These two confuse many candidates, so here is the clean difference side by side.

| Aspect | Aggregation | Composition |
|---|---|---|
| Ownership | Loose, shared | Strong, exclusive |
| Lifetime | Part outlives the whole | Part dies with the whole |
| Example | Team and Players | House and Rooms |

> **The lifetime test**
> 
> Ask: if I destroy the whole, should the part survive? If yes, it is aggregation. If no, it is composition.

---

## 4. Inheritance: Is A

![Car and Truck are kinds of Vehicle](../images/identifying-relationships/1782972221337-916793701.png)

When one entity is genuinely a kind of another, they share common behaviour through inheritance. The child gets the parent fields and methods, and adds its own.

**javascript**

```javascript
abstract class Vehicle {
    protected String numberPlate;
    abstract int getSpotsNeeded();
}

class Car extends Vehicle {
    int getSpotsNeeded() { return 1; }
}

class Truck extends Vehicle {
    int getSpotsNeeded() { return 2; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Vehicle(ABC):
    def __init__(self, number_plate):
        self.number_plate = number_plate

    @abstractmethod
    def get_spots_needed(self):
        pass


class Car(Vehicle):
    def get_spots_needed(self):
        return 1


class Truck(Vehicle):
    def get_spots_needed(self):
        return 2


if __name__ == "__main__":
    car = Car("KA-01-1234")
    truck = Truck("KA-01-5678")
    print(f"Car needs {car.get_spots_needed()} spot(s)")
    print(f"Truck needs {truck.get_spots_needed()} spot(s)")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle car = new Car("KA-01-1234");
        Vehicle truck = new Truck("KA-01-5678");
        System.out.println("Car needs " + car.getSpotsNeeded() + " spot(s)");
        System.out.println("Truck needs " + truck.getSpotsNeeded() + " spot(s)");
    }
}

abstract class Vehicle {
    protected String numberPlate;

    Vehicle(String numberPlate) {
        this.numberPlate = numberPlate;
    }

    abstract int getSpotsNeeded();
}

class Car extends Vehicle {
    Car(String numberPlate) {
        super(numberPlate);
    }

    int getSpotsNeeded() { return 1; }
}

class Truck extends Vehicle {
    Truck(String numberPlate) {
        super(numberPlate);
    }

    int getSpotsNeeded() { return 2; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Vehicle {
public:
    explicit Vehicle(std::string numberPlate) : numberPlate(std::move(numberPlate)) {}
    virtual int getSpotsNeeded() const = 0;
    virtual ~Vehicle() = default;

protected:
    std::string numberPlate;
};

class Car : public Vehicle {
public:
    explicit Car(std::string numberPlate) : Vehicle(std::move(numberPlate)) {}
    int getSpotsNeeded() const override { return 1; }
};

class Truck : public Vehicle {
public:
    explicit Truck(std::string numberPlate) : Vehicle(std::move(numberPlate)) {}
    int getSpotsNeeded() const override { return 2; }
};

int main() {
    std::unique_ptr<Vehicle> car = std::make_unique<Car>("KA-01-1234");
    std::unique_ptr<Vehicle> truck = std::make_unique<Truck>("KA-01-5678");
    std::cout << "Car needs " << car->getSpotsNeeded() << " spot(s)" << std::endl;
    std::cout << "Truck needs " << truck->getSpotsNeeded() << " spot(s)" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class Vehicle
{
    protected string numberPlate;

    protected Vehicle(string numberPlate)
    {
        this.numberPlate = numberPlate;
    }

    public abstract int GetSpotsNeeded();
}

class Car : Vehicle
{
    public Car(string numberPlate) : base(numberPlate)
    {
    }

    public override int GetSpotsNeeded() { return 1; }
}

class Truck : Vehicle
{
    public Truck(string numberPlate) : base(numberPlate)
    {
    }

    public override int GetSpotsNeeded() { return 2; }
}

class Program
{
    static void Main(string[] args)
    {
        Vehicle car = new Car("KA-01-1234");
        Vehicle truck = new Truck("KA-01-5678");
        Console.WriteLine("Car needs " + car.GetSpotsNeeded() + " spot(s)");
        Console.WriteLine("Truck needs " + truck.GetSpotsNeeded() + " spot(s)");
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle interface {
	getSpotsNeeded() int
}

type Car struct {
	numberPlate string
}

func NewCar(numberPlate string) *Car {
	return &Car{numberPlate: numberPlate}
}

func (c *Car) getSpotsNeeded() int { return 1 }

type Truck struct {
	numberPlate string
}

func NewTruck(numberPlate string) *Truck {
	return &Truck{numberPlate: numberPlate}
}

func (t *Truck) getSpotsNeeded() int { return 2 }

func main() {
	var car Vehicle = NewCar("KA-01-1234")
	var truck Vehicle = NewTruck("KA-01-5678")
	fmt.Printf("Car needs %d spot(s)\n", car.getSpotsNeeded())
	fmt.Printf("Truck needs %d spot(s)\n", truck.getSpotsNeeded())
}
```

Inheritance is powerful, but it is also the most overused relationship in interviews. Use it only for a true is a, never just to share a little code.

---

## 5. Prefer Composition Over Inheritance

This is one of the most valuable principles in object oriented design. When unsure between is a and has a, lean toward has a.

Inheritance locks a child tightly to its parent, and deep inheritance chains become fragile: a change high up can break everything below. Composition, holding another object and delegating to it, stays flexible.

> 🧪 **A tempting but wrong inheritance**
> 
> Making Stack extend ArrayList feels easy, but now Stack exposes list methods that break its rules. Better: Stack has a list inside and exposes only push and pop.

> Favour has a over is a when in doubt. Composition bends where inheritance breaks.

---

## 6. Multiplicity: How Many?

![One to one, one to many, and many to many](../images/identifying-relationships/1782972223053-558224545.png)

Relationships also carry a count, called multiplicity. Ask how many of one relate to how many of the other, because it decides whether you store a single reference or a list.

- **One to one**: a ticket maps to one vehicle.
- **One to many**: a parking lot has many slots.
- **Many to many**: students enrol in many courses, courses have many students.

**javascript**

```javascript
class ParkingLot {
    private List<Slot> slots;   // one to many, so a list
}

class Ticket {
    private Vehicle vehicle;    // one to one, so a single reference
}
```

**python**

```python
class Slot:
    def __init__(self, number):
        self.number = number


class Vehicle:
    def __init__(self, number_plate):
        self.number_plate = number_plate


class ParkingLot:
    def __init__(self, slots):
        self.slots = slots  # one to many, so a list

    def slot_count(self):
        return len(self.slots)


class Ticket:
    def __init__(self, vehicle):
        self.vehicle = vehicle  # one to one, so a single reference


if __name__ == "__main__":
    lot = ParkingLot([Slot(1), Slot(2)])
    ticket = Ticket(Vehicle("KA-01-1234"))
    print(f"Parking lot has {lot.slot_count()} slots")
    print(f"Ticket is for vehicle {ticket.vehicle.number_plate}")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Slot> slots = new ArrayList<>();
        slots.add(new Slot(1));
        slots.add(new Slot(2));
        ParkingLot lot = new ParkingLot(slots);
        Ticket ticket = new Ticket(new Vehicle("KA-01-1234"));
        System.out.println("Parking lot has " + lot.slotCount() + " slots");
        System.out.println("Ticket is for vehicle " + ticket.getVehicle().getNumberPlate());
    }
}

class Slot {
    private int number;

    Slot(int number) {
        this.number = number;
    }

    int getNumber() {
        return number;
    }
}

class Vehicle {
    private String numberPlate;

    Vehicle(String numberPlate) {
        this.numberPlate = numberPlate;
    }

    String getNumberPlate() {
        return numberPlate;
    }
}

class ParkingLot {
    private List<Slot> slots;   // one to many, so a list

    ParkingLot(List<Slot> slots) {
        this.slots = slots;
    }

    int slotCount() {
        return slots.size();
    }
}

class Ticket {
    private Vehicle vehicle;    // one to one, so a single reference

    Ticket(Vehicle vehicle) {
        this.vehicle = vehicle;
    }

    Vehicle getVehicle() {
        return vehicle;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Slot {
public:
    explicit Slot(int number) : number(number) {}
    int getNumber() const { return number; }

private:
    int number;
};

class Vehicle {
public:
    explicit Vehicle(std::string numberPlate) : numberPlate(std::move(numberPlate)) {}
    std::string getNumberPlate() const { return numberPlate; }

private:
    std::string numberPlate;
};

class ParkingLot {
public:
    explicit ParkingLot(std::vector<Slot> slots) : slots(std::move(slots)) {}   // one to many, so a list
    size_t slotCount() const { return slots.size(); }

private:
    std::vector<Slot> slots;
};

class Ticket {
public:
    explicit Ticket(Vehicle vehicle) : vehicle(std::move(vehicle)) {}    // one to one, so a single reference
    const Vehicle& getVehicle() const { return vehicle; }

private:
    Vehicle vehicle;
};

int main() {
    ParkingLot lot(std::vector<Slot>{Slot(1), Slot(2)});
    Ticket ticket(Vehicle("KA-01-1234"));
    std::cout << "Parking lot has " << lot.slotCount() << " slots" << std::endl;
    std::cout << "Ticket is for vehicle " << ticket.getVehicle().getNumberPlate() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Slot
{
    private int number;

    public Slot(int number)
    {
        this.number = number;
    }

    public int GetNumber()
    {
        return number;
    }
}

class Vehicle
{
    private string numberPlate;

    public Vehicle(string numberPlate)
    {
        this.numberPlate = numberPlate;
    }

    public string GetNumberPlate()
    {
        return numberPlate;
    }
}

class ParkingLot
{
    private List<Slot> slots;

    public ParkingLot(List<Slot> slots)
    {
        this.slots = slots;
    }

    public int SlotCount()
    {
        return slots.Count;
    }
}

class Ticket
{
    private Vehicle vehicle;

    public Ticket(Vehicle vehicle)
    {
        this.vehicle = vehicle;
    }

    public Vehicle GetVehicle()
    {
        return vehicle;
    }
}

class Program
{
    static void Main(string[] args)
    {
        List<Slot> slots = new List<Slot>();
        slots.Add(new Slot(1));
        slots.Add(new Slot(2));
        ParkingLot lot = new ParkingLot(slots);
        Ticket ticket = new Ticket(new Vehicle("KA-01-1234"));
        Console.WriteLine("Parking lot has " + lot.SlotCount() + " slots");
        Console.WriteLine("Ticket is for vehicle " + ticket.GetVehicle().GetNumberPlate());
    }
}
```

**go**

```go
package main

import "fmt"

type Slot struct {
	number int
}

func NewSlot(number int) *Slot {
	return &Slot{number: number}
}

func (s *Slot) getNumber() int {
	return s.number
}

type Vehicle struct {
	numberPlate string
}

func NewVehicle(numberPlate string) *Vehicle {
	return &Vehicle{numberPlate: numberPlate}
}

func (v *Vehicle) getNumberPlate() string {
	return v.numberPlate
}

type ParkingLot struct {
	slots []*Slot
}

func NewParkingLot(slots []*Slot) *ParkingLot {
	return &ParkingLot{slots: slots}
}

func (p *ParkingLot) slotCount() int {
	return len(p.slots)
}

type Ticket struct {
	vehicle *Vehicle
}

func NewTicket(vehicle *Vehicle) *Ticket {
	return &Ticket{vehicle: vehicle}
}

func (t *Ticket) getVehicle() *Vehicle {
	return t.vehicle
}

func main() {
	var slots []*Slot
	slots = append(slots, NewSlot(1))
	slots = append(slots, NewSlot(2))
	lot := NewParkingLot(slots)
	ticket := NewTicket(NewVehicle("KA-01-1234"))
	fmt.Printf("Parking lot has %d slots\n", lot.slotCount())
	fmt.Println("Ticket is for vehicle " + ticket.getVehicle().getNumberPlate())
}
```

---

## 7. Direction of a Relationship

A relationship can be one way or two way. Decide who needs to know about whom, and avoid making both sides reference each other unless you truly need it.

For example, a Ticket needs to know its Vehicle, but the Vehicle may not need to know its Ticket. Keeping references one way where possible keeps the design simpler.

> **Avoid needless back references**
> 
> Two classes each holding the other creates tight coupling and update headaches. Only make it two way when both sides genuinely need it.

---

## 8. Dependency: A Lighter Link

Sometimes one class simply needs another briefly, for example as a method parameter, without storing it at all. This is a dependency, the lightest relationship of all.

**javascript**

```javascript
class PricingService {
    double price(Ticket ticket) {   // depends on Ticket, but does not store it
        return ticket.durationInHours() * RATE;
    }
}
```

**python**

```python
class Ticket:
    def __init__(self, hours):
        self.hours = hours

    def duration_in_hours(self):
        return self.hours


class PricingService:
    RATE = 10.0

    def price(self, ticket):  # depends on Ticket, but does not store it
        return ticket.duration_in_hours() * PricingService.RATE


if __name__ == "__main__":
    service = PricingService()
    ticket = Ticket(3)
    print(f"Price: {service.price(ticket)}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PricingService service = new PricingService();
        Ticket ticket = new Ticket(3);
        System.out.println("Price: " + service.price(ticket));
    }
}

class Ticket {
    private double hours;

    Ticket(double hours) {
        this.hours = hours;
    }

    double durationInHours() {
        return hours;
    }
}

class PricingService {
    private static final double RATE = 10.0;

    double price(Ticket ticket) {   // depends on Ticket, but does not store it
        return ticket.durationInHours() * RATE;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>

class Ticket {
public:
    explicit Ticket(double hours) : hours(hours) {}
    double durationInHours() const { return hours; }

private:
    double hours;
};

class PricingService {
public:
    double price(const Ticket& ticket) {   // depends on Ticket, but does not store it
        return ticket.durationInHours() * RATE;
    }

private:
    static constexpr double RATE = 10.0;
};

int main() {
    PricingService service;
    Ticket ticket(3);
    std::cout << std::fixed << std::setprecision(1) << "Price: " << service.price(ticket) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Ticket
{
    private double hours;

    public Ticket(double hours)
    {
        this.hours = hours;
    }

    public double DurationInHours()
    {
        return hours;
    }
}

class PricingService
{
    private const double RATE = 10.0;

    public double Price(Ticket ticket)
    {
        return ticket.DurationInHours() * RATE;
    }
}

class Program
{
    static void Main(string[] args)
    {
        PricingService service = new PricingService();
        Ticket ticket = new Ticket(3);
        Console.WriteLine("Price: " + service.Price(ticket).ToString("0.0"));
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct {
	hours float64
}

func NewTicket(hours float64) *Ticket {
	return &Ticket{hours: hours}
}

func (t *Ticket) durationInHours() float64 {
	return t.hours
}

const rate = 10.0

type PricingService struct{}

func (p *PricingService) price(ticket *Ticket) float64 {
	return ticket.durationInHours() * rate
}

func main() {
	service := &PricingService{}
	ticket := NewTicket(3)
	fmt.Printf("Price: %.1f\n", service.price(ticket))
}
```

A dependency says "I use this for a moment", not "I own or hold this". Recognising it keeps you from storing references you do not need.

---

## 9. A Worked Example: Parking Lot Relationships

![The parking lot relationship map](../images/identifying-relationships/1782972225284-334397697.png)

Let us connect the parking lot entities using everything above.

- ParkingLot has many Levels: composition, a list.
- Level has many Slots: composition, a list.
- Ticket has one Vehicle and one Slot: association, single references.
- Car and Truck are Vehicles: inheritance, is a.
- PricingService depends on Ticket: a dependency, not stored.

**javascript**

```javascript
class ParkingLot { List<Level> levels; }
class Level { List<Slot> slots; }
class Ticket { Vehicle vehicle; Slot slot; }
class Car extends Vehicle { }
```

**python**

```python
from abc import ABC, abstractmethod


class Vehicle(ABC):
    def __init__(self, number_plate):
        self.number_plate = number_plate

    @abstractmethod
    def get_spots_needed(self):
        pass


class Car(Vehicle):
    def get_spots_needed(self):
        return 1


class Slot:
    def __init__(self, number):
        self.number = number


class Level:
    def __init__(self):
        self.slots = []


class ParkingLot:
    def __init__(self):
        self.levels = []


class Ticket:
    def __init__(self):
        self.vehicle = None
        self.slot = None


if __name__ == "__main__":
    level = Level()
    level.slots = [Slot(1), Slot(2)]

    lot = ParkingLot()
    lot.levels = [level]

    ticket = Ticket()
    ticket.vehicle = Car("KA-01-1234")
    ticket.slot = level.slots[0]

    print(f"Parking lot has {len(lot.levels)} level(s)")
    print(f"Level has {len(level.slots)} slot(s)")
    print(f"Ticket issued for slot {ticket.slot.number}")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Level level = new Level();
        level.slots = new ArrayList<>();
        level.slots.add(new Slot(1));
        level.slots.add(new Slot(2));

        ParkingLot lot = new ParkingLot();
        lot.levels = new ArrayList<>();
        lot.levels.add(level);

        Ticket ticket = new Ticket();
        ticket.vehicle = new Car("KA-01-1234");
        ticket.slot = level.slots.get(0);

        System.out.println("Parking lot has " + lot.levels.size() + " level(s)");
        System.out.println("Level has " + level.slots.size() + " slot(s)");
        System.out.println("Ticket issued for slot " + ticket.slot.getNumber());
    }
}

abstract class Vehicle {
    protected String numberPlate;

    Vehicle(String numberPlate) {
        this.numberPlate = numberPlate;
    }

    abstract int getSpotsNeeded();
}

class Car extends Vehicle {
    Car(String numberPlate) {
        super(numberPlate);
    }

    int getSpotsNeeded() { return 1; }
}

class Slot {
    private int number;

    Slot(int number) {
        this.number = number;
    }

    int getNumber() {
        return number;
    }
}

class Level { List<Slot> slots; }
class ParkingLot { List<Level> levels; }
class Ticket { Vehicle vehicle; Slot slot; }
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>

class Vehicle {
public:
    explicit Vehicle(std::string numberPlate) : numberPlate(std::move(numberPlate)) {}
    virtual int getSpotsNeeded() const = 0;
    virtual ~Vehicle() = default;

protected:
    std::string numberPlate;
};

class Car : public Vehicle {
public:
    explicit Car(std::string numberPlate) : Vehicle(std::move(numberPlate)) {}
    int getSpotsNeeded() const override { return 1; }
};

class Slot {
public:
    explicit Slot(int number) : number(number) {}
    int getNumber() const { return number; }

private:
    int number;
};

class Level {
public:
    std::vector<Slot> slots;
};

class ParkingLot {
public:
    std::vector<Level> levels;
};

class Ticket {
public:
    std::shared_ptr<Vehicle> vehicle;
    Slot* slot = nullptr;
};

int main() {
    Level level;
    level.slots.push_back(Slot(1));
    level.slots.push_back(Slot(2));

    ParkingLot lot;
    lot.levels.push_back(level);

    Ticket ticket;
    ticket.vehicle = std::make_shared<Car>("KA-01-1234");
    ticket.slot = &lot.levels[0].slots[0];

    std::cout << "Parking lot has " << lot.levels.size() << " level(s)" << std::endl;
    std::cout << "Level has " << lot.levels[0].slots.size() << " slot(s)" << std::endl;
    std::cout << "Ticket issued for slot " << ticket.slot->getNumber() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

abstract class Vehicle
{
    protected string numberPlate;

    protected Vehicle(string numberPlate)
    {
        this.numberPlate = numberPlate;
    }

    public abstract int GetSpotsNeeded();
}

class Car : Vehicle
{
    public Car(string numberPlate) : base(numberPlate)
    {
    }

    public override int GetSpotsNeeded() { return 1; }
}

class Slot
{
    private int number;

    public Slot(int number)
    {
        this.number = number;
    }

    public int GetNumber()
    {
        return number;
    }
}

class Level { public List<Slot> slots; }
class ParkingLot { public List<Level> levels; }
class Ticket { public Vehicle vehicle; public Slot slot; }

class Program
{
    static void Main(string[] args)
    {
        Level level = new Level();
        level.slots = new List<Slot>();
        level.slots.Add(new Slot(1));
        level.slots.Add(new Slot(2));

        ParkingLot lot = new ParkingLot();
        lot.levels = new List<Level>();
        lot.levels.Add(level);

        Ticket ticket = new Ticket();
        ticket.vehicle = new Car("KA-01-1234");
        ticket.slot = level.slots[0];

        Console.WriteLine("Parking lot has " + lot.levels.Count + " level(s)");
        Console.WriteLine("Level has " + level.slots.Count + " slot(s)");
        Console.WriteLine("Ticket issued for slot " + ticket.slot.GetNumber());
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle interface {
	getSpotsNeeded() int
}

type Car struct {
	numberPlate string
}

func NewCar(numberPlate string) *Car {
	return &Car{numberPlate: numberPlate}
}

func (c *Car) getSpotsNeeded() int { return 1 }

type Slot struct {
	number int
}

func NewSlot(number int) *Slot {
	return &Slot{number: number}
}

func (s *Slot) getNumber() int {
	return s.number
}

type Level struct{ slots []*Slot }
type ParkingLot struct{ levels []*Level }
type Ticket struct {
	vehicle Vehicle
	slot    *Slot
}

func main() {
	level := &Level{}
	level.slots = append(level.slots, NewSlot(1))
	level.slots = append(level.slots, NewSlot(2))

	lot := &ParkingLot{}
	lot.levels = append(lot.levels, level)

	ticket := &Ticket{}
	ticket.vehicle = NewCar("KA-01-1234")
	ticket.slot = level.slots[0]

	fmt.Printf("Parking lot has %d level(s)\n", len(lot.levels))
	fmt.Printf("Level has %d slot(s)\n", len(level.slots))
	fmt.Printf("Ticket issued for slot %d\n", ticket.slot.getNumber())
}
```

In a few lines, the pile of entities has become a connected design that reads like the real world it models.

---

## 10. Sketching Relationships

When you draw a quick diagram, a few simple conventions help the interviewer follow along. You do not need formal notation, just clear arrows.

- A plain line or arrow for association and dependency.
- A line for has a relationships, noting one or many.
- An arrow pointing to the parent for inheritance.

A rough sketch that shows who connects to whom is worth far more than perfect notation nobody reads.

---

## 11. A Second Example: Library Relationships

Apply the two questions to a library to prove they are universal.

- A Library has many BookCopies: composition
- A Loan has one Member and one BookCopy: association
- A BookCopy is linked to one Book: association
- A Member has many Loans: one to many, a list

Same two questions, is a and has a, turned a second set of entities into a clean design in seconds.

---

## 12. Optional Relationships

Sometimes a relationship is not always present. A ticket may not yet have a payment, or a slot may have no vehicle. These optional links are normal and worth noting.

**javascript**

```javascript
class Slot {
    private Vehicle vehicle;   // may be null when the slot is free
}
```

**python**

```python
class Vehicle:
    def __init__(self, number_plate):
        self.number_plate = number_plate


class Slot:
    def __init__(self):
        self.vehicle = None  # may be None when the slot is free

    def is_free(self):
        return self.vehicle is None

    def park(self, vehicle):
        self.vehicle = vehicle


if __name__ == "__main__":
    slot = Slot()
    print(f"Slot free? {str(slot.is_free()).lower()}")
    slot.park(Vehicle("KA-01-1234"))
    print(f"Slot free? {str(slot.is_free()).lower()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Slot slot = new Slot();
        System.out.println("Slot free? " + slot.isFree());
        slot.park(new Vehicle("KA-01-1234"));
        System.out.println("Slot free? " + slot.isFree());
    }
}

class Vehicle {
    private String numberPlate;

    Vehicle(String numberPlate) {
        this.numberPlate = numberPlate;
    }

    String getNumberPlate() {
        return numberPlate;
    }
}

class Slot {
    private Vehicle vehicle;   // may be null when the slot is free

    boolean isFree() {
        return vehicle == null;
    }

    void park(Vehicle vehicle) {
        this.vehicle = vehicle;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Vehicle {
public:
    explicit Vehicle(std::string numberPlate) : numberPlate(std::move(numberPlate)) {}
    std::string getNumberPlate() const { return numberPlate; }

private:
    std::string numberPlate;
};

class Slot {
public:
    bool isFree() const { return vehicle == nullptr; }   // vehicle may be null when the slot is free

    void park(std::shared_ptr<Vehicle> v) {
        vehicle = std::move(v);
    }

private:
    std::shared_ptr<Vehicle> vehicle;
};

int main() {
    Slot slot;
    std::cout << std::boolalpha;
    std::cout << "Slot free? " << slot.isFree() << std::endl;
    slot.park(std::make_shared<Vehicle>("KA-01-1234"));
    std::cout << "Slot free? " << slot.isFree() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Vehicle
{
    private string numberPlate;

    public Vehicle(string numberPlate)
    {
        this.numberPlate = numberPlate;
    }

    public string GetNumberPlate()
    {
        return numberPlate;
    }
}

class Slot
{
    private Vehicle vehicle;

    public bool IsFree()
    {
        return vehicle == null;
    }

    public void Park(Vehicle vehicle)
    {
        this.vehicle = vehicle;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Slot slot = new Slot();
        Console.WriteLine("Slot free? " + slot.IsFree().ToString().ToLower());
        slot.Park(new Vehicle("KA-01-1234"));
        Console.WriteLine("Slot free? " + slot.IsFree().ToString().ToLower());
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle struct {
	numberPlate string
}

func NewVehicle(numberPlate string) *Vehicle {
	return &Vehicle{numberPlate: numberPlate}
}

func (v *Vehicle) getNumberPlate() string {
	return v.numberPlate
}

type Slot struct {
	vehicle *Vehicle
}

func (s *Slot) isFree() bool {
	return s.vehicle == nil
}

func (s *Slot) park(vehicle *Vehicle) {
	s.vehicle = vehicle
}

func main() {
	slot := &Slot{}
	fmt.Printf("Slot free? %t\n", slot.isFree())
	slot.park(NewVehicle("KA-01-1234"))
	fmt.Printf("Slot free? %t\n", slot.isFree())
}
```

> **Handle the empty case**
> 
> When a reference can be absent, decide clearly what empty means, such as a free slot holding no vehicle, and handle it so your code never assumes it is always there.

---

## 13. Relationships and Clean Extension

Good relationships make a design easy to extend. When entities depend on abstractions rather than concrete classes, adding a new type does not disturb the existing ones.

> 🧪 **Why this matters**
> 
> If ParkingLot holds a PricingStrategy interface rather than a specific pricing class, adding a new pricing rule is a new class, and the relationship stays untouched. Clean relationships are what make the Open Closed principle possible.

> The quality of your relationships decides how gracefully your design grows. Loose, sensible links bend. Tight, tangled ones break.

---

## 14. Common Mistakes

**✅ Pros**

- Ask is a or has a for each pair
- Prefer composition over inheritance
- Note the multiplicity, one or many
- Keep references pointing the sensible way

**❌ Cons**

- Overusing inheritance for everything
- Deep, fragile inheritance chains
- Forgetting whether it is one or many
- Two classes needlessly referencing each other

---

## 15. Common Questions

**When should I use inheritance versus composition?** - Use inheritance only for a true is a relationship. For everything else, prefer composition, which is more flexible and avoids fragile hierarchies.

**What is the difference between aggregation and composition?** - Both are has a. In composition the part dies with the whole, like rooms in a house. In aggregation the part lives on its own, like players in a team.

**Do I need to get multiplicity exactly right?** - Get the common cases right, especially one versus many, because that decides whether you store a single object or a list.

**What is a dependency versus an association?** - An association stores a reference for ongoing use. A dependency just uses another class briefly, often as a method parameter, without storing it.

---

## 16. Key Takeaways

- Relationships turn a list of entities into a real design.
- Ask is a or has a for every pair of entities.
- Association, aggregation, and composition are all forms of has a, differing in ownership.
- Use inheritance only for a genuine is a, and prefer composition when unsure.
- Multiplicity, one or many, decides single reference versus list.
- Keep references one way where possible to reduce coupling.

With entities identified and connected, you have a working class map. Next you will apply design principles to keep each class clean and each responsibility in the right place.
