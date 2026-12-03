# Choosing Design Patterns

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/choosing-design-patterns

*Design patterns are proven solutions to common design problems. Used well, they make your design elegant. Used to show off, they turn it into a confusing mess.*

![Topic overview: choosing-design-patterns](../images/choosing-design-patterns/1782974119698-982046788.png)

The biggest mistake candidates make is treating patterns as the goal. They cram a Factory and an Observer into a parking lot just to prove they know them. Interviewers see straight through it.

This lesson teaches the mindset that actually impresses, then walks through the patterns you will use most, with code and clear signals for when each one fits.

> **The right attitude**
> 
> Patterns are tools you reach for when the problem calls for them, and never before. Knowing when not to use one is as valuable as knowing the pattern itself.

---

## 1. Patterns Are Tools, Not Goals

![Use a pattern only when it fits, otherwise plain classes](../images/choosing-design-patterns/1782972235094-961036180.png)

A pattern is worth using only when it solves a real problem in your design. The pattern is the answer to a need, not a decoration you add for points.

> Do not go looking for a place to use a pattern. Solve the problem cleanly, and if a pattern naturally fits, use it.

---

#### The Three Families of Patterns

The classic patterns fall into three groups. Knowing the families helps you reach for the right kind.

| Family | They deal with | Examples |
|---|---|---|
| Creational | How objects are created | Factory, Singleton, Builder |
| Structural | How objects are composed | Adapter, Decorator, Facade |
| Behavioural | How objects interact | Strategy, Observer, State |

You do not need all twenty three classic patterns for an interview. A handful, covered next, handle the vast majority of LLD problems.

---

## 2. Strategy

![Strategy: interchangeable rules behind one interface](../images/choosing-design-patterns/1782972236590-98635748.png)

Use Strategy when you have several interchangeable ways to do one thing, and you want to swap between them cleanly.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket ticket = new Ticket(5);
        ParkingService hourly = new ParkingService(new HourlyPricing());
        ParkingService daily = new ParkingService(new DailyPricing());
        System.out.println("Hourly charge for 5 hours: " + String.format("%.2f", hourly.charge(ticket)));
        System.out.println("Daily charge for 5 hours: " + String.format("%.2f", daily.charge(ticket)));
    }
}

class Ticket {
    private final int hours;
    Ticket(int hours) { this.hours = hours; }
    int getHours() { return hours; }
}

interface PricingStrategy { double price(Ticket t); }
class HourlyPricing implements PricingStrategy {
    public double price(Ticket t) { return t.getHours() * 20; }
}
class DailyPricing implements PricingStrategy {
    public double price(Ticket t) { return ((t.getHours() + 23) / 24) * 150; }
}

class ParkingService {
    private PricingStrategy pricing;   // swap in any rule
    ParkingService(PricingStrategy pricing) { this.pricing = pricing; }
    double charge(Ticket t) { return pricing.price(t); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Ticket:
    def __init__(self, hours):
        self.hours = hours


class PricingStrategy(ABC):
    @abstractmethod
    def price(self, ticket): ...


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 20.0


class DailyPricing(PricingStrategy):
    def price(self, ticket):
        return ((ticket.hours + 23) // 24) * 150.0


class ParkingService:
    def __init__(self, pricing: PricingStrategy):
        self.pricing = pricing        # swap in any rule

    def charge(self, ticket):
        return self.pricing.price(ticket)


def main():
    ticket = Ticket(5)
    hourly = ParkingService(HourlyPricing())
    daily = ParkingService(DailyPricing())
    print(f"Hourly charge for 5 hours: {hourly.charge(ticket):.2f}")
    print(f"Daily charge for 5 hours: {daily.charge(ticket):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

class Ticket {
    int hours;
public:
    explicit Ticket(int hours) : hours(hours) {}
    int getHours() const { return hours; }
};

class PricingStrategy {
public:
    virtual double price(const Ticket& t) = 0;
    virtual ~PricingStrategy() = default;
};
class HourlyPricing : public PricingStrategy {
public:
    double price(const Ticket& t) override { return t.getHours() * 20; }
};
class DailyPricing : public PricingStrategy {
public:
    double price(const Ticket& t) override { return ((t.getHours() + 23) / 24) * 150; }
};

class ParkingService {
    PricingStrategy& pricing;         // swap in any rule
public:
    explicit ParkingService(PricingStrategy& pricing) : pricing(pricing) {}
    double charge(const Ticket& t) { return pricing.price(t); }
};

int main() {
    Ticket ticket(5);
    HourlyPricing hourlyRule;
    DailyPricing dailyRule;
    ParkingService hourly(hourlyRule);
    ParkingService daily(dailyRule);
    std::printf("Hourly charge for 5 hours: %.2f\n", hourly.charge(ticket));
    std::printf("Daily charge for 5 hours: %.2f\n", daily.charge(ticket));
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
        Ticket ticket = new Ticket(5);
        ParkingService hourly = new ParkingService(new HourlyPricing());
        ParkingService daily = new ParkingService(new DailyPricing());
        Console.WriteLine("Hourly charge for 5 hours: " + hourly.Charge(ticket).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Daily charge for 5 hours: " + daily.Charge(ticket).ToString("F2", CultureInfo.InvariantCulture));
    }
}

class Ticket
{
    private readonly int hours;

    public Ticket(int hours)
    {
        this.hours = hours;
    }

    public int Hours
    {
        get { return hours; }
    }
}

interface IPricingStrategy
{
    double Price(Ticket t);
}

class HourlyPricing : IPricingStrategy
{
    public double Price(Ticket t)
    {
        return t.Hours * 20;
    }
}

class DailyPricing : IPricingStrategy
{
    public double Price(Ticket t)
    {
        return ((t.Hours + 23) / 24) * 150;
    }
}

class ParkingService
{
    private readonly IPricingStrategy pricing;

    public ParkingService(IPricingStrategy pricing)
    {
        this.pricing = pricing;
    }

    public double Charge(Ticket t)
    {
        return pricing.Price(t);
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct {
	hours int
}

type PricingStrategy interface {
	Price(t Ticket) float64
}

type HourlyPricing struct{}

func (HourlyPricing) Price(t Ticket) float64 {
	return float64(t.hours * 20)
}

type DailyPricing struct{}

func (DailyPricing) Price(t Ticket) float64 {
	return float64(((t.hours + 23) / 24) * 150)
}

type ParkingService struct {
	pricing PricingStrategy
}

func (s ParkingService) Charge(t Ticket) float64 {
	return s.pricing.Price(t)
}

func main() {
	ticket := Ticket{hours: 5}
	hourly := ParkingService{pricing: HourlyPricing{}}
	daily := ParkingService{pricing: DailyPricing{}}
	fmt.Printf("Hourly charge for 5 hours: %.2f\n", hourly.Charge(ticket))
	fmt.Printf("Daily charge for 5 hours: %.2f\n", daily.Charge(ticket))
}
```

> **Signal**
> 
> When you hear "different types of pricing", "different payment methods", or "different sorting orders", Strategy is usually the fit.

---

#### Factory

Use a Factory when you need to create objects without hard coding the exact type at every call site. The factory decides which class to build.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle car = VehicleFactory.create(VehicleType.CAR);
        Vehicle truck = VehicleFactory.create(VehicleType.TRUCK);
        System.out.println("Created: " + car.describe());
        System.out.println("Created: " + truck.describe());
        try {
            VehicleFactory.create(VehicleType.BIKE);
        } catch (IllegalArgumentException e) {
            System.out.println("Factory cannot build: " + VehicleType.BIKE);
        }
    }
}

enum VehicleType { CAR, TRUCK, BIKE }

interface Vehicle { String describe(); }
class Car implements Vehicle { public String describe() { return "Car with 4 wheels"; } }
class Truck implements Vehicle { public String describe() { return "Truck with 6 wheels"; } }

class VehicleFactory {
    static Vehicle create(VehicleType type) {
        if (type == VehicleType.CAR) return new Car();
        if (type == VehicleType.TRUCK) return new Truck();
        throw new IllegalArgumentException();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod
from enum import Enum


class VehicleType(Enum):
    CAR = "CAR"
    TRUCK = "TRUCK"
    BIKE = "BIKE"


class Vehicle(ABC):
    @abstractmethod
    def describe(self): ...


class Car(Vehicle):
    def describe(self):
        return "Car with 4 wheels"


class Truck(Vehicle):
    def describe(self):
        return "Truck with 6 wheels"


class VehicleFactory:
    @staticmethod
    def create(vehicle_type):
        if vehicle_type is VehicleType.CAR:
            return Car()
        if vehicle_type is VehicleType.TRUCK:
            return Truck()
        raise ValueError(vehicle_type)


def main():
    car = VehicleFactory.create(VehicleType.CAR)
    truck = VehicleFactory.create(VehicleType.TRUCK)
    print("Created: " + car.describe())
    print("Created: " + truck.describe())
    try:
        VehicleFactory.create(VehicleType.BIKE)
    except ValueError:
        print("Factory cannot build: " + VehicleType.BIKE.name)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>

enum class VehicleType { CAR, TRUCK, BIKE };

class Vehicle {
public:
    virtual std::string describe() const = 0;
    virtual ~Vehicle() = default;
};
class Car : public Vehicle {
public:
    std::string describe() const override { return "Car with 4 wheels"; }
};
class Truck : public Vehicle {
public:
    std::string describe() const override { return "Truck with 6 wheels"; }
};

class VehicleFactory {
public:
    static std::unique_ptr<Vehicle> create(VehicleType type) {
        if (type == VehicleType::CAR) return std::make_unique<Car>();
        if (type == VehicleType::TRUCK) return std::make_unique<Truck>();
        throw std::invalid_argument("unknown vehicle type");
    }
};

int main() {
    std::unique_ptr<Vehicle> car = VehicleFactory::create(VehicleType::CAR);
    std::unique_ptr<Vehicle> truck = VehicleFactory::create(VehicleType::TRUCK);
    std::cout << "Created: " << car->describe() << "\n";
    std::cout << "Created: " << truck->describe() << "\n";
    try {
        VehicleFactory::create(VehicleType::BIKE);
    } catch (const std::invalid_argument&) {
        std::cout << "Factory cannot build: BIKE\n";
    }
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
        IVehicle car = VehicleFactory.Create(VehicleType.CAR);
        IVehicle truck = VehicleFactory.Create(VehicleType.TRUCK);
        Console.WriteLine("Created: " + car.Describe());
        Console.WriteLine("Created: " + truck.Describe());
        try
        {
            VehicleFactory.Create(VehicleType.BIKE);
        }
        catch (ArgumentException)
        {
            Console.WriteLine("Factory cannot build: " + VehicleType.BIKE);
        }
    }
}

enum VehicleType { CAR, TRUCK, BIKE }

interface IVehicle
{
    string Describe();
}

class Car : IVehicle
{
    public string Describe()
    {
        return "Car with 4 wheels";
    }
}

class Truck : IVehicle
{
    public string Describe()
    {
        return "Truck with 6 wheels";
    }
}

static class VehicleFactory
{
    public static IVehicle Create(VehicleType type)
    {
        if (type == VehicleType.CAR) return new Car();
        if (type == VehicleType.TRUCK) return new Truck();
        throw new ArgumentException("unknown vehicle type");
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type VehicleType int

const (
	CAR VehicleType = iota
	TRUCK
	BIKE
)

func (t VehicleType) String() string {
	switch t {
	case CAR:
		return "CAR"
	case TRUCK:
		return "TRUCK"
	default:
		return "BIKE"
	}
}

type Vehicle interface {
	Describe() string
}

type Car struct{}

func (Car) Describe() string { return "Car with 4 wheels" }

type Truck struct{}

func (Truck) Describe() string { return "Truck with 6 wheels" }

func CreateVehicle(t VehicleType) (Vehicle, error) {
	if t == CAR {
		return Car{}, nil
	}
	if t == TRUCK {
		return Truck{}, nil
	}
	return nil, errors.New("unknown vehicle type")
}

func main() {
	car, _ := CreateVehicle(CAR)
	truck, _ := CreateVehicle(TRUCK)
	fmt.Println("Created: " + car.Describe())
	fmt.Println("Created: " + truck.Describe())
	if _, err := CreateVehicle(BIKE); err != nil {
		fmt.Println("Factory cannot build: " + BIKE.String())
	}
}
```

Now the rest of your code asks the factory for a vehicle and never scatters new Car and new Truck everywhere. Adding a type means changing one place.

---

## 3. Singleton

Use a Singleton when exactly one shared instance is genuinely needed, like a single configuration or a single ID generator.

**java**

```java
public class Main {
    public static void main(String[] args) {
        ParkingLot first = ParkingLot.getInstance();
        ParkingLot second = ParkingLot.getInstance();
        System.out.println("Same parking lot: " + (first == second));
    }
}

class ParkingLot {
    private static final ParkingLot INSTANCE = new ParkingLot();
    private ParkingLot() { }
    static ParkingLot getInstance() { return INSTANCE; }
}
```

**python**

```python
class ParkingLot:
    _instance = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance


def main():
    first = ParkingLot()
    second = ParkingLot()
    print("Same parking lot: " + ("true" if first is second else "false"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

class ParkingLot {
    ParkingLot() = default;
public:
    ParkingLot(const ParkingLot&) = delete;
    static ParkingLot& getInstance() {
        static ParkingLot instance;   // thread safe since C++11
        return instance;
    }
};

int main() {
    ParkingLot& first = ParkingLot::getInstance();
    ParkingLot& second = ParkingLot::getInstance();
    std::cout << "Same parking lot: " << (&first == &second ? "true" : "false") << "\n";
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
        ParkingLot first = ParkingLot.GetInstance();
        ParkingLot second = ParkingLot.GetInstance();
        Console.WriteLine("Same parking lot: " + (ReferenceEquals(first, second) ? "true" : "false"));
    }
}

sealed class ParkingLot
{
    private static readonly ParkingLot Instance = new ParkingLot();

    private ParkingLot()
    {
    }

    public static ParkingLot GetInstance()
    {
        return Instance;
    }
}
```

**go**

```go
package main

import "fmt"

type ParkingLot struct {
	name string
}

var instance = &ParkingLot{name: "City Center"}

func GetInstance() *ParkingLot {
	return instance
}

func main() {
	first := GetInstance()
	second := GetInstance()
	fmt.Printf("Same parking lot: %t\n", first == second)
}
```

> **Use with care**
> 
> Singletons are easy to overuse and can hide global state that makes testing hard. Reach for one only when a single shared instance is truly required.

---

#### Observer

Use Observer when many objects must react when one thing changes, without the source needing to know who is listening.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Spot spot = new Spot(12);
        spot.addObserver(new DisplayBoard("Entrance board"));
        spot.addObserver(new DisplayBoard("Level 2 board"));
        spot.free();
    }
}

interface Observer { void update(Spot spot); }

class Spot {
    private final int id;
    private List<Observer> observers = new ArrayList<>();
    Spot(int id) { this.id = id; }
    int getId() { return id; }
    void addObserver(Observer o) { observers.add(o); }
    void free() {
        for (Observer o : observers) o.update(this);   // notify all displays
    }
}

class DisplayBoard implements Observer {
    private final String name;
    DisplayBoard(String name) { this.name = name; }
    public void update(Spot spot) {
        System.out.println(name + ": spot " + spot.getId() + " is now free");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Observer(ABC):
    @abstractmethod
    def update(self, spot): ...


class Spot:
    def __init__(self, spot_id):
        self.spot_id = spot_id
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def free(self):
        for observer in self.observers:
            observer.update(self)     # notify all displays


class DisplayBoard(Observer):
    def __init__(self, name):
        self.name = name

    def update(self, spot):
        print(f"{self.name}: spot {spot.spot_id} is now free")


def main():
    spot = Spot(12)
    spot.add_observer(DisplayBoard("Entrance board"))
    spot.add_observer(DisplayBoard("Level 2 board"))
    spot.free()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>

class Spot;

class Observer {
public:
    virtual void update(Spot& spot) = 0;
    virtual ~Observer() = default;
};

class Spot {
    int id;
    std::vector<Observer*> observers;
public:
    explicit Spot(int id) : id(id) {}
    int getId() const { return id; }
    void addObserver(Observer* o) { observers.push_back(o); }
    void free() {
        for (auto* o : observers) o->update(*this);   // notify all displays
    }
};

class DisplayBoard : public Observer {
    std::string name;
public:
    explicit DisplayBoard(std::string name) : name(std::move(name)) {}
    void update(Spot& spot) override {
        std::cout << name << ": spot " << spot.getId() << " is now free\n";
    }
};

int main() {
    Spot spot(12);
    DisplayBoard entrance("Entrance board");
    DisplayBoard level2("Level 2 board");
    spot.addObserver(&entrance);
    spot.addObserver(&level2);
    spot.free();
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
        Spot spot = new Spot(12);
        spot.AddObserver(new DisplayBoard("Entrance board"));
        spot.AddObserver(new DisplayBoard("Level 2 board"));
        spot.Free();
    }
}

interface IObserver
{
    void Update(Spot spot);
}

class Spot
{
    private readonly int id;
    private readonly List<IObserver> observers = new List<IObserver>();

    public Spot(int id)
    {
        this.id = id;
    }

    public int Id
    {
        get { return id; }
    }

    public void AddObserver(IObserver o)
    {
        observers.Add(o);
    }

    public void Free()
    {
        foreach (IObserver o in observers)
        {
            o.Update(this);
        }
    }
}

class DisplayBoard : IObserver
{
    private readonly string name;

    public DisplayBoard(string name)
    {
        this.name = name;
    }

    public void Update(Spot spot)
    {
        Console.WriteLine(name + ": spot " + spot.Id + " is now free");
    }
}
```

**go**

```go
package main

import "fmt"

type Observer interface {
	Update(spot *Spot)
}

type Spot struct {
	id        int
	observers []Observer
}

func (s *Spot) AddObserver(o Observer) {
	s.observers = append(s.observers, o)
}

func (s *Spot) Free() {
	for _, o := range s.observers {
		o.Update(s)
	}
}

type DisplayBoard struct {
	name string
}

func (d DisplayBoard) Update(spot *Spot) {
	fmt.Printf("%s: spot %d is now free\n", d.name, spot.id)
}

func main() {
	spot := &Spot{id: 12}
	spot.AddObserver(DisplayBoard{name: "Entrance board"})
	spot.AddObserver(DisplayBoard{name: "Level 2 board"})
	spot.Free()
}
```

A freed parking spot can notify every display board at once, and you can add a new kind of listener without touching the spot.

---

## 4. Decorator

Use Decorator when you want to add optional features to an object at runtime, without a class explosion of every combination.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Coffee espresso = new Espresso();
        Coffee withMilk = new MilkDecorator(espresso);
        Coffee doubleMilk = new MilkDecorator(withMilk);
        System.out.println("Espresso: " + String.format("%.2f", espresso.cost()));
        System.out.println("Espresso with milk: " + String.format("%.2f", withMilk.cost()));
        System.out.println("Espresso with double milk: " + String.format("%.2f", doubleMilk.cost()));
    }
}

interface Coffee { double cost(); }
class Espresso implements Coffee { public double cost() { return 100; } }

class MilkDecorator implements Coffee {
    private Coffee inner;
    MilkDecorator(Coffee inner) { this.inner = inner; }
    public double cost() { return inner.cost() + 20; }   // wraps and adds
}
```

**python**

```python
from abc import ABC, abstractmethod


class Coffee(ABC):
    @abstractmethod
    def cost(self): ...


class Espresso(Coffee):
    def cost(self):
        return 100


class MilkDecorator(Coffee):
    def __init__(self, inner: Coffee):
        self.inner = inner

    def cost(self):
        return self.inner.cost() + 20   # wraps and adds


def main():
    espresso = Espresso()
    with_milk = MilkDecorator(espresso)
    double_milk = MilkDecorator(with_milk)
    print(f"Espresso: {espresso.cost():.2f}")
    print(f"Espresso with milk: {with_milk.cost():.2f}")
    print(f"Espresso with double milk: {double_milk.cost():.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <memory>
#include <utility>

class Coffee {
public:
    virtual double cost() = 0;
    virtual ~Coffee() = default;
};
class Espresso : public Coffee { public: double cost() override { return 100; } };

class MilkDecorator : public Coffee {
    std::shared_ptr<Coffee> inner;
public:
    explicit MilkDecorator(std::shared_ptr<Coffee> inner) : inner(std::move(inner)) {}
    double cost() override { return inner->cost() + 20; }   // wraps and adds
};

int main() {
    std::shared_ptr<Coffee> espresso = std::make_shared<Espresso>();
    std::shared_ptr<Coffee> withMilk = std::make_shared<MilkDecorator>(espresso);
    std::shared_ptr<Coffee> doubleMilk = std::make_shared<MilkDecorator>(withMilk);
    std::printf("Espresso: %.2f\n", espresso->cost());
    std::printf("Espresso with milk: %.2f\n", withMilk->cost());
    std::printf("Espresso with double milk: %.2f\n", doubleMilk->cost());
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
        ICoffee espresso = new Espresso();
        ICoffee withMilk = new MilkDecorator(espresso);
        ICoffee doubleMilk = new MilkDecorator(withMilk);
        Console.WriteLine("Espresso: " + espresso.Cost().ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Espresso with milk: " + withMilk.Cost().ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Espresso with double milk: " + doubleMilk.Cost().ToString("F2", CultureInfo.InvariantCulture));
    }
}

interface ICoffee
{
    double Cost();
}

class Espresso : ICoffee
{
    public double Cost()
    {
        return 100;
    }
}

class MilkDecorator : ICoffee
{
    private readonly ICoffee inner;

    public MilkDecorator(ICoffee inner)
    {
        this.inner = inner;
    }

    public double Cost()
    {
        return inner.Cost() + 20;
    }
}
```

**go**

```go
package main

import "fmt"

type Coffee interface {
	Cost() float64
}

type Espresso struct{}

func (Espresso) Cost() float64 { return 100 }

type MilkDecorator struct {
	inner Coffee
}

func (m MilkDecorator) Cost() float64 { return m.inner.Cost() + 20 }

func main() {
	var espresso Coffee = Espresso{}
	var withMilk Coffee = MilkDecorator{inner: espresso}
	var doubleMilk Coffee = MilkDecorator{inner: withMilk}
	fmt.Printf("Espresso: %.2f\n", espresso.Cost())
	fmt.Printf("Espresso with milk: %.2f\n", withMilk.Cost())
	fmt.Printf("Espresso with double milk: %.2f\n", doubleMilk.Cost())
}
```

You stack decorators to build up features, so milk plus sugar plus cream is just wrapping, not fifty separate classes.

---

#### State

Use State when an object behaves differently depending on its current state, and you want to avoid a tangle of if statements.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order(new Placed());
        order.next();
        order.next();
        order.next();
    }
}

interface OrderState { void next(Order o); }
class Placed implements OrderState {
    public void next(Order o) {
        System.out.println("Placed -> Shipped");
        o.setState(new Shipped());
    }
}
class Shipped implements OrderState {
    public void next(Order o) {
        System.out.println("Shipped -> Delivered");
        o.setState(new Delivered());
    }
}
class Delivered implements OrderState {
    public void next(Order o) {
        System.out.println("Already delivered, nothing to do");
    }
}

class Order {
    private OrderState state;   // behaviour changes with state
    Order(OrderState state) { this.state = state; }
    void setState(OrderState state) { this.state = state; }
    void next() { state.next(this); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def next(self, order): ...


class Placed(OrderState):
    def next(self, order):
        print("Placed -> Shipped")
        order.state = Shipped()


class Shipped(OrderState):
    def next(self, order):
        print("Shipped -> Delivered")
        order.state = Delivered()


class Delivered(OrderState):
    def next(self, order):
        print("Already delivered, nothing to do")


class Order:
    def __init__(self, state: OrderState):
        self.state = state      # behaviour changes with state

    def next(self):
        self.state.next(self)


def main():
    order = Order(Placed())
    order.next()
    order.next()
    order.next()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <utility>

class Order;

class OrderState {
public:
    virtual void next(Order& o) = 0;
    virtual ~OrderState() = default;
};
class Placed : public OrderState { public: void next(Order& o) override; };
class Shipped : public OrderState { public: void next(Order& o) override; };
class Delivered : public OrderState { public: void next(Order& o) override; };

class Order {
    std::shared_ptr<OrderState> state;   // behaviour changes with state
public:
    explicit Order(std::shared_ptr<OrderState> state) : state(std::move(state)) {}
    void setState(std::shared_ptr<OrderState> next) { state = std::move(next); }
    void next() {
        std::shared_ptr<OrderState> current = state;
        current->next(*this);
    }
};

void Placed::next(Order& o) {
    std::cout << "Placed -> Shipped\n";
    o.setState(std::make_shared<Shipped>());
}

void Shipped::next(Order& o) {
    std::cout << "Shipped -> Delivered\n";
    o.setState(std::make_shared<Delivered>());
}

void Delivered::next(Order&) {
    std::cout << "Already delivered, nothing to do\n";
}

int main() {
    Order order(std::make_shared<Placed>());
    order.next();
    order.next();
    order.next();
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
        Order order = new Order(new Placed());
        order.Next();
        order.Next();
        order.Next();
    }
}

interface IOrderState
{
    void Next(Order o);
}

class Placed : IOrderState
{
    public void Next(Order o)
    {
        Console.WriteLine("Placed -> Shipped");
        o.SetState(new Shipped());
    }
}

class Shipped : IOrderState
{
    public void Next(Order o)
    {
        Console.WriteLine("Shipped -> Delivered");
        o.SetState(new Delivered());
    }
}

class Delivered : IOrderState
{
    public void Next(Order o)
    {
        Console.WriteLine("Already delivered, nothing to do");
    }
}

class Order
{
    private IOrderState state;

    public Order(IOrderState state)
    {
        this.state = state;
    }

    public void SetState(IOrderState state)
    {
        this.state = state;
    }

    public void Next()
    {
        state.Next(this);
    }
}
```

**go**

```go
package main

import "fmt"

type OrderState interface {
	Next(o *Order)
}

type Placed struct{}

func (Placed) Next(o *Order) {
	fmt.Println("Placed -> Shipped")
	o.SetState(Shipped{})
}

type Shipped struct{}

func (Shipped) Next(o *Order) {
	fmt.Println("Shipped -> Delivered")
	o.SetState(Delivered{})
}

type Delivered struct{}

func (Delivered) Next(o *Order) {
	fmt.Println("Already delivered, nothing to do")
}

type Order struct {
	state OrderState
}

func (o *Order) SetState(state OrderState) {
	o.state = state
}

func (o *Order) Next() {
	o.state.Next(o)
}

func main() {
	order := &Order{state: Placed{}}
	order.Next()
	order.Next()
	order.Next()
}
```

Each state is its own class that knows how to move to the next one, which keeps the state logic clean and easy to extend.

---

## 5. Adapter

Use an Adapter when you need two incompatible interfaces to work together, wrapping one so it looks like the other.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Payment payment = new LegacyPayAdapter(new LegacyPay());
        payment.pay(250);
    }
}

interface Payment { void pay(double amount); }

class LegacyPay {
    void makePayment(double amount) {
        System.out.println("Legacy system paid " + String.format("%.2f", amount));
    }
}

// wrap an old payment API so it fits our new interface
class LegacyPayAdapter implements Payment {
    private LegacyPay old;
    LegacyPayAdapter(LegacyPay old) { this.old = old; }
    public void pay(double amount) { old.makePayment(amount); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def pay(self, amount): ...


class LegacyPay:
    def make_payment(self, amount):
        print(f"Legacy system paid {amount:.2f}")


# wrap an old payment API so it fits our new interface
class LegacyPayAdapter(Payment):
    def __init__(self, old: LegacyPay):
        self.old = old

    def pay(self, amount):
        self.old.make_payment(amount)


def main():
    payment = LegacyPayAdapter(LegacyPay())
    payment.pay(250)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

class Payment {
public:
    virtual void pay(double amount) = 0;
    virtual ~Payment() = default;
};

class LegacyPay {
public:
    void makePayment(double amount) { std::printf("Legacy system paid %.2f\n", amount); }
};

// wrap an old payment API so it fits our new interface
class LegacyPayAdapter : public Payment {
    LegacyPay& old;
public:
    explicit LegacyPayAdapter(LegacyPay& old) : old(old) {}
    void pay(double amount) override { old.makePayment(amount); }
};

int main() {
    LegacyPay legacy;
    LegacyPayAdapter adapter(legacy);
    Payment& payment = adapter;
    payment.pay(250);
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
        IPayment payment = new LegacyPayAdapter(new LegacyPay());
        payment.Pay(250);
    }
}

interface IPayment
{
    void Pay(double amount);
}

class LegacyPay
{
    public void MakePayment(double amount)
    {
        Console.WriteLine("Legacy system paid " + amount.ToString("F2", CultureInfo.InvariantCulture));
    }
}

class LegacyPayAdapter : IPayment
{
    private readonly LegacyPay old;

    public LegacyPayAdapter(LegacyPay old)
    {
        this.old = old;
    }

    public void Pay(double amount)
    {
        old.MakePayment(amount);
    }
}
```

**go**

```go
package main

import "fmt"

type Payment interface {
	Pay(amount float64)
}

type LegacyPay struct{}

func (LegacyPay) MakePayment(amount float64) {
	fmt.Printf("Legacy system paid %.2f\n", amount)
}

type LegacyPayAdapter struct {
	old LegacyPay
}

func (a LegacyPayAdapter) Pay(amount float64) {
	a.old.MakePayment(amount)
}

func main() {
	var payment Payment = LegacyPayAdapter{old: LegacyPay{}}
	payment.Pay(250)
}
```

Adapters are the glue between your clean design and messy external code you cannot change.

---

#### Signals That Suggest a Pattern

Certain phrases in a problem hint that a pattern might fit. Learn to hear them.

- Different types of pricing or payment suggests **Strategy**.
- Notify all subscribers when something changes suggests **Observer**.
- Create the right kind of object based on input suggests **Factory**.
- Behaviour changes as the object moves through stages suggests **State**.
- Add optional features on top of an object suggests **Decorator**.

---

## 6. Pattern or Plain Code?

Weigh the choice honestly. A pattern adds structure, but also adds indirection that a reader has to follow.

**✅ Pros**

- A real, repeating need for flexibility
- Behaviour that clearly varies or changes
- A design that must welcome new types often

**❌ Cons**

- A one off case that will never change
- Only one implementation, with no others in sight
- Adding a pattern purely to look clever

---

## 7. Do Not Force a Pattern

If no pattern fits, use plain classes. Most of a good design is ordinary, well named classes, with a pattern only where it genuinely earns its place.

> Saying "a plain class is enough here" when it truly is shows more maturity than forcing a clever pattern that adds no value.

---

## 8. A Worked Example: Choosing a Pattern

![Signals in the problem point to the right pattern](../images/choosing-design-patterns/1782972238130-821294217.png)

Imagine a parking lot that must support several pricing rules now, and probably more later. Which pattern, if any?

> 🧪 **The reasoning**
> 
> Several interchangeable pricing rules, with more coming, is the exact signal for Strategy. So we make PricingStrategy an interface and each rule a class. If there were only ever one fixed price, we would use a plain method and no pattern at all.

Notice how the choice came from the problem, not from a wish to use a pattern. That is the whole mindset.

---

## 9. Patterns and Principles Together

![A pattern is a principle made concrete](../images/choosing-design-patterns/1782972239715-963540106.png)

Patterns are often just principles made concrete. Strategy delivers Open Closed. Dependency Inversion is what lets you plug a strategy in. Good patterns and good principles reinforce each other.

> **The connection**
> 
> When a pattern feels right, it is usually because it is helping you honour a principle, like adding new behaviour without editing old code.

---

## 10. Builder

Use a Builder when an object has many optional parts and a giant constructor would be unreadable. The builder assembles the object step by step.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza.Builder()
            .size("large")
            .addTopping("cheese")
            .addTopping("olives")
            .build();
        System.out.println(pizza.describe());
    }
}

class Pizza {
    private final String size;
    private final List<String> toppings;

    private Pizza(Builder builder) {
        this.size = builder.size;
        this.toppings = new ArrayList<>(builder.toppings);
    }

    String describe() {
        return "Pizza: " + size + " with " + String.join(", ", toppings);
    }

    static class Builder {
        private String size = "medium";
        private final List<String> toppings = new ArrayList<>();

        Builder size(String size) {
            this.size = size;
            return this;
        }

        Builder addTopping(String topping) {
            toppings.add(topping);
            return this;
        }

        Pizza build() {
            return new Pizza(this);
        }
    }
}
```

**python**

```python
class Pizza:
    def __init__(self, size, toppings):
        self.size = size
        self.toppings = list(toppings)

    def describe(self):
        return f"Pizza: {self.size} with {', '.join(self.toppings)}"

    class Builder:
        def __init__(self):
            self._size = "medium"
            self._toppings = []

        def size(self, size):
            self._size = size
            return self

        def add_topping(self, topping):
            self._toppings.append(topping)
            return self

        def build(self):
            return Pizza(self._size, self._toppings)


def main():
    pizza = (
        Pizza.Builder()
        .size("large")
        .add_topping("cheese")
        .add_topping("olives")
        .build()
    )
    print(pizza.describe())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>

class Pizza {
    std::string size_;
    std::vector<std::string> toppings_;

    Pizza(std::string size, std::vector<std::string> toppings)
        : size_(std::move(size)), toppings_(std::move(toppings)) {}

public:
    std::string describe() const {
        std::string result = "Pizza: " + size_ + " with ";
        for (size_t i = 0; i < toppings_.size(); i++) {
            if (i > 0) result += ", ";
            result += toppings_[i];
        }
        return result;
    }

    class Builder {
        std::string size_ = "medium";
        std::vector<std::string> toppings_;
    public:
        Builder& size(const std::string& size) {
            size_ = size;
            return *this;
        }
        Builder& addTopping(const std::string& topping) {
            toppings_.push_back(topping);
            return *this;
        }
        Pizza build() const { return Pizza(size_, toppings_); }
    };
};

int main() {
    Pizza pizza = Pizza::Builder()
        .size("large")
        .addTopping("cheese")
        .addTopping("olives")
        .build();
    std::cout << pizza.describe() << "\n";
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
        Pizza pizza = new Pizza.Builder()
            .Size("large")
            .AddTopping("cheese")
            .AddTopping("olives")
            .Build();
        Console.WriteLine(pizza.Describe());
    }
}

class Pizza
{
    private readonly string size;
    private readonly List<string> toppings;

    private Pizza(Builder builder)
    {
        size = builder.size;
        toppings = new List<string>(builder.toppings);
    }

    public string Describe()
    {
        return "Pizza: " + size + " with " + string.Join(", ", toppings);
    }

    public class Builder
    {
        internal string size = "medium";
        internal readonly List<string> toppings = new List<string>();

        public Builder Size(string size)
        {
            this.size = size;
            return this;
        }

        public Builder AddTopping(string topping)
        {
            toppings.Add(topping);
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Pizza struct {
	size     string
	toppings []string
}

func (p Pizza) Describe() string {
	return "Pizza: " + p.size + " with " + strings.Join(p.toppings, ", ")
}

type PizzaBuilder struct {
	size     string
	toppings []string
}

func NewPizzaBuilder() *PizzaBuilder {
	return &PizzaBuilder{size: "medium"}
}

func (b *PizzaBuilder) Size(size string) *PizzaBuilder {
	b.size = size
	return b
}

func (b *PizzaBuilder) AddTopping(topping string) *PizzaBuilder {
	b.toppings = append(b.toppings, topping)
	return b
}

func (b *PizzaBuilder) Build() Pizza {
	toppings := make([]string, len(b.toppings))
	copy(toppings, b.toppings)
	return Pizza{size: b.size, toppings: toppings}
}

func main() {
	pizza := NewPizzaBuilder().
		Size("large").
		AddTopping("cheese").
		AddTopping("olives").
		Build()
	fmt.Println(pizza.Describe())
}
```

Builders shine when there are many optional fields, turning a confusing constructor with ten arguments into a readable, self describing chain.

---

## 11. Facade

Use a Facade to hide a complex subsystem behind one simple entry point, so callers do not deal with all the moving parts.

**java**

```java
public class Main {
    public static void main(String[] args) {
        BookingFacade facade = new BookingFacade();
        Ticket ticket = facade.book(new User("Asha"), new Show("Inception"), new Seat("A5"));
        System.out.println(ticket.summary());
    }
}

class User {
    final String name;
    User(String name) { this.name = name; }
}

class Show {
    final String title;
    Show(String title) { this.title = title; }
}

class Seat {
    final String code;
    Seat(String code) { this.code = code; }
}

class Ticket {
    private final User user;
    private final Show show;
    private final Seat seat;
    Ticket(User user, Show show, Seat seat) {
        this.user = user;
        this.show = show;
        this.seat = seat;
    }
    String summary() {
        return "Ticket: " + user.name + ", " + show.title + ", seat " + seat.code;
    }
}

class SeatInventory {
    void reserve(Show s, Seat seat) {
        System.out.println("Seat " + seat.code + " reserved for " + s.title);
    }
}

class PaymentGateway {
    void charge(User u, int amount) {
        System.out.println("Charged " + u.name + " " + amount);
    }
}

class Notifier {
    void send(User u) {
        System.out.println("Ticket sent to " + u.name);
    }
}

class BookingFacade {
    private final SeatInventory inventory = new SeatInventory();
    private final PaymentGateway payments = new PaymentGateway();
    private final Notifier notifier = new Notifier();

    Ticket book(User u, Show s, Seat seat) {
        inventory.reserve(s, seat);
        payments.charge(u, 250);
        notifier.send(u);
        return new Ticket(u, s, seat);
    }
}
```

**python**

```python
class User:
    def __init__(self, name):
        self.name = name


class Show:
    def __init__(self, title):
        self.title = title


class Seat:
    def __init__(self, code):
        self.code = code


class Ticket:
    def __init__(self, user, show, seat):
        self.user = user
        self.show = show
        self.seat = seat

    def summary(self):
        return f"Ticket: {self.user.name}, {self.show.title}, seat {self.seat.code}"


class SeatInventory:
    def reserve(self, show, seat):
        print(f"Seat {seat.code} reserved for {show.title}")


class PaymentGateway:
    def charge(self, user, amount):
        print(f"Charged {user.name} {amount}")


class Notifier:
    def send(self, user):
        print(f"Ticket sent to {user.name}")


class BookingFacade:
    def __init__(self):
        self.inventory = SeatInventory()
        self.payments = PaymentGateway()
        self.notifier = Notifier()

    def book(self, user, show, seat):
        self.inventory.reserve(show, seat)
        self.payments.charge(user, 250)
        self.notifier.send(user)
        return Ticket(user, show, seat)


def main():
    facade = BookingFacade()
    ticket = facade.book(User("Asha"), Show("Inception"), Seat("A5"))
    print(ticket.summary())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

struct User {
    std::string name;
};

struct Show {
    std::string title;
};

struct Seat {
    std::string code;
};

class Ticket {
    User user;
    Show show;
    Seat seat;
public:
    Ticket(User user, Show show, Seat seat)
        : user(std::move(user)), show(std::move(show)), seat(std::move(seat)) {}
    std::string summary() const {
        return "Ticket: " + user.name + ", " + show.title + ", seat " + seat.code;
    }
};

class SeatInventory {
public:
    void reserve(const Show& s, const Seat& seat) {
        std::cout << "Seat " << seat.code << " reserved for " << s.title << "\n";
    }
};

class PaymentGateway {
public:
    void charge(const User& u, int amount) {
        std::cout << "Charged " << u.name << " " << amount << "\n";
    }
};

class Notifier {
public:
    void send(const User& u) {
        std::cout << "Ticket sent to " << u.name << "\n";
    }
};

class BookingFacade {
    SeatInventory inventory;
    PaymentGateway payments;
    Notifier notifier;
public:
    Ticket book(const User& u, const Show& s, const Seat& seat) {
        inventory.reserve(s, seat);
        payments.charge(u, 250);
        notifier.send(u);
        return Ticket(u, s, seat);
    }
};

int main() {
    BookingFacade facade;
    Ticket ticket = facade.book(User{"Asha"}, Show{"Inception"}, Seat{"A5"});
    std::cout << ticket.summary() << "\n";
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
        BookingFacade facade = new BookingFacade();
        Ticket ticket = facade.Book(new User("Asha"), new Show("Inception"), new Seat("A5"));
        Console.WriteLine(ticket.Summary());
    }
}

class User
{
    public readonly string Name;

    public User(string name)
    {
        Name = name;
    }
}

class Show
{
    public readonly string Title;

    public Show(string title)
    {
        Title = title;
    }
}

class Seat
{
    public readonly string Code;

    public Seat(string code)
    {
        Code = code;
    }
}

class Ticket
{
    private readonly User user;
    private readonly Show show;
    private readonly Seat seat;

    public Ticket(User user, Show show, Seat seat)
    {
        this.user = user;
        this.show = show;
        this.seat = seat;
    }

    public string Summary()
    {
        return "Ticket: " + user.Name + ", " + show.Title + ", seat " + seat.Code;
    }
}

class SeatInventory
{
    public void Reserve(Show s, Seat seat)
    {
        Console.WriteLine("Seat " + seat.Code + " reserved for " + s.Title);
    }
}

class PaymentGateway
{
    public void Charge(User u, int amount)
    {
        Console.WriteLine("Charged " + u.Name + " " + amount);
    }
}

class Notifier
{
    public void Send(User u)
    {
        Console.WriteLine("Ticket sent to " + u.Name);
    }
}

class BookingFacade
{
    private readonly SeatInventory inventory = new SeatInventory();
    private readonly PaymentGateway payments = new PaymentGateway();
    private readonly Notifier notifier = new Notifier();

    public Ticket Book(User u, Show s, Seat seat)
    {
        inventory.Reserve(s, seat);
        payments.Charge(u, 250);
        notifier.Send(u);
        return new Ticket(u, s, seat);
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	name string
}

type Show struct {
	title string
}

type Seat struct {
	code string
}

type Ticket struct {
	user User
	show Show
	seat Seat
}

func (t Ticket) Summary() string {
	return "Ticket: " + t.user.name + ", " + t.show.title + ", seat " + t.seat.code
}

type SeatInventory struct{}

func (SeatInventory) Reserve(s Show, seat Seat) {
	fmt.Println("Seat " + seat.code + " reserved for " + s.title)
}

type PaymentGateway struct{}

func (PaymentGateway) Charge(u User, amount int) {
	fmt.Printf("Charged %s %d\n", u.name, amount)
}

type Notifier struct{}

func (Notifier) Send(u User) {
	fmt.Println("Ticket sent to " + u.name)
}

type BookingFacade struct {
	inventory SeatInventory
	payments  PaymentGateway
	notifier  Notifier
}

func (f BookingFacade) Book(u User, s Show, seat Seat) Ticket {
	f.inventory.Reserve(s, seat)
	f.payments.Charge(u, 250)
	f.notifier.Send(u)
	return Ticket{user: u, show: s, seat: seat}
}

func main() {
	facade := BookingFacade{}
	ticket := facade.Book(User{name: "Asha"}, Show{title: "Inception"}, Seat{code: "A5"})
	fmt.Println(ticket.Summary())
}
```

The facade gives clients a clean, small surface, while the messy details stay tucked away behind it.

---

## 12. Template Method

Use a Template Method when several flows share the same steps in the same order but differ in some of them. The parent fixes the skeleton, children fill in the gaps.

**java**

```java
public class Main {
    public static void main(String[] args) {
        DataParser csv = new CsvParser();
        DataParser json = new JsonParser();
        csv.run();
        json.run();
    }
}

abstract class DataParser {
    final void run() { read(); parse(); save(); }
    abstract void parse();
    void read() { System.out.println("Reading data"); }
    void save() { System.out.println("Saving data"); }
}

class CsvParser extends DataParser {
    void parse() { System.out.println("Parsing CSV rows"); }
}

class JsonParser extends DataParser {
    void parse() { System.out.println("Parsing JSON objects"); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class DataParser(ABC):
    def run(self):            # the fixed skeleton
        self.read()
        self.parse()
        self.save()

    @abstractmethod
    def parse(self): ...

    def read(self):
        print("Reading data")

    def save(self):
        print("Saving data")


class CsvParser(DataParser):
    def parse(self):
        print("Parsing CSV rows")


class JsonParser(DataParser):
    def parse(self):
        print("Parsing JSON objects")


def main():
    csv = CsvParser()
    json = JsonParser()
    csv.run()
    json.run()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

class DataParser {
public:
    void run() { read(); parse(); save(); }   // non virtual: the fixed skeleton
    virtual void parse() = 0;
    virtual ~DataParser() = default;
private:
    void read() { std::cout << "Reading data\n"; }
    void save() { std::cout << "Saving data\n"; }
};

class CsvParser : public DataParser {
public:
    void parse() override { std::cout << "Parsing CSV rows\n"; }
};

class JsonParser : public DataParser {
public:
    void parse() override { std::cout << "Parsing JSON objects\n"; }
};

int main() {
    CsvParser csv;
    JsonParser json;
    csv.run();
    json.run();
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
        DataParser csv = new CsvParser();
        DataParser json = new JsonParser();
        csv.Run();
        json.Run();
    }
}

abstract class DataParser
{
    public void Run()
    {
        Read();
        Parse();
        Save();
    }

    protected abstract void Parse();

    private void Read()
    {
        Console.WriteLine("Reading data");
    }

    private void Save()
    {
        Console.WriteLine("Saving data");
    }
}

class CsvParser : DataParser
{
    protected override void Parse()
    {
        Console.WriteLine("Parsing CSV rows");
    }
}

class JsonParser : DataParser
{
    protected override void Parse()
    {
        Console.WriteLine("Parsing JSON objects");
    }
}
```

**go**

```go
package main

import "fmt"

type Parser interface {
	Parse()
}

type DataParser struct {
	parser Parser
}

func (d DataParser) Run() {
	d.read()
	d.parser.Parse()
	d.save()
}

func (DataParser) read() { fmt.Println("Reading data") }

func (DataParser) save() { fmt.Println("Saving data") }

type CsvParser struct{}

func (CsvParser) Parse() { fmt.Println("Parsing CSV rows") }

type JsonParser struct{}

func (JsonParser) Parse() { fmt.Println("Parsing JSON objects") }

func main() {
	csv := DataParser{parser: CsvParser{}}
	json := DataParser{parser: JsonParser{}}
	csv.Run()
	json.Run()
}
```

The overall sequence is written once in the parent, and each child only supplies the parts that differ.

---

## 13. A Second Example: Choosing Observer

Suppose a parking lot must update several display boards whenever a spot frees up. Which pattern fits?

> 🧪 **The reasoning**
> 
> Many objects, the boards, must react when one thing, the spot, changes, and the spot should not need to know about each board. That is the signal for Observer. If only one board existed and never changed, a direct call would be simpler.

Again the pattern came straight from the shape of the problem, not from a wish to use it.

---

## 14. Common Mistakes

**✅ Pros**

- Reach for a pattern when the problem calls for it
- Know a handful of patterns deeply
- Explain why a pattern fits
- Fall back to plain classes freely

**❌ Cons**

- Forcing patterns to look clever
- Memorising all patterns shallowly
- Using a pattern with no reason
- Avoiding plain code out of fear

---

## 15. Common Questions

**How many patterns do I need for LLD?** - A handful covers most interviews: Strategy, Factory, Observer, Singleton, Decorator, State, and Adapter. Know these well rather than all of them shallowly.

**What if no pattern fits?** - Then use plain classes. Most of a good design is ordinary well named classes, with a pattern only where it earns its place.

**Is it bad to mention a pattern I did not use?** - No. Saying "I considered Observer here but a direct call is simpler" shows strong judgement.

**How do I remember which pattern to use?** - Learn the signal for each, like several interchangeable behaviours pointing to Strategy. Match the signal, not the name.

---

## 16. Key Takeaways

- Patterns are tools for real problems, never trophies.
- They fall into creational, structural, and behavioural families.
- Know a handful deeply: Strategy, Factory, Singleton, Observer, Decorator, State, Adapter.
- Match the signal in the problem to the pattern that fits.
- If no pattern fits, plain classes are always acceptable.
- Good patterns are principles made concrete.

Patterns are the polish on a clean design, not the design itself. With principles and patterns handled, the next question is how to present your work: UML first or code first.
