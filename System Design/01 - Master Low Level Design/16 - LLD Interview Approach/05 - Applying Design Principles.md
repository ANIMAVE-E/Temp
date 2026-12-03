# Applying Design Principles

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/applying-design-principles

*Design principles are the quiet judges of an LLD interview. You may never say their names out loud, but the interviewer sees clearly whether your classes follow them or fight them.*

![Topic overview: applying-design-principles](../images/applying-design-principles/1782974117832-930910673.png)

Principles are not rules to recite. They are habits that keep a design clean: each class doing one job, code that is easy to change, and no needless complexity. Applied naturally, they make your design feel professional and senior.

This lesson covers the principles that matter most in LLD, one by one with code, and then the crucial art of knowing when to stop applying them.

> **How to read this**
> 
> Understand each principle by its plain meaning and its before and after code. In the interview you rarely name them, you simply design in a way that follows them.

---

## 1. Why Principles Matter in LLD

![The five SOLID principles in short](../images/applying-design-principles/1782972226940-909297490.png)

Interviewers rarely ask "which principle is this?". Instead they watch whether your design stays clean as it grows and as they add requirements.

- They keep each class focused, so responsibilities do not blur.
- They make your design easy to extend when a follow up arrives.
- They signal maturity, because clean structure is a senior habit.
- They prevent the dreaded giant class that tries to do everything.

---

#### The SOLID Principles at a Glance

SOLID is five principles that together keep object oriented designs clean. Here they are in plain words before we take each in depth.

| Letter | Principle | In plain words |
|---|---|---|
| S | Single Responsibility | A class should have one reason to change |
| O | Open Closed | Add new behaviour without editing old code |
| L | Liskov Substitution | A subclass must work wherever its parent does |
| I | Interface Segregation | Keep interfaces small and focused |
| D | Dependency Inversion | Depend on abstractions, not concrete details |

---

## 2. Single Responsibility

![Split a god class into focused single job classes](../images/applying-design-principles/1782972228625-489993662.png)

A class should have one reason to change. When a class does several unrelated jobs, a change to one job risks breaking the others.

Here is a class doing far too much.

**java**

```java
public class Main {
    public static void main(String[] args) {
        ParkingService service = new ParkingService();
        Vehicle car = new Vehicle("KA01AB1234");
        service.park(car);
        Ticket ticket = new Ticket(car, 3);
        System.out.println("Price: " + String.format("%.2f", service.calculatePrice(ticket)));
        service.printReceipt(ticket);
    }
}

class Vehicle {
    String plate;
    Vehicle(String plate) { this.plate = plate; }
}

class Ticket {
    Vehicle vehicle;
    int hours;
    Ticket(Vehicle vehicle, int hours) { this.vehicle = vehicle; this.hours = hours; }
}

// three jobs in one class: parking, pricing, and printing
class ParkingService {
    void park(Vehicle v) { System.out.println("Parked " + v.plate); }
    double calculatePrice(Ticket t) { return t.hours * 10.0; }
    void printReceipt(Ticket t) { System.out.println("Receipt: " + t.vehicle.plate + ", " + t.hours + " hours, " + String.format("%.2f", calculatePrice(t))); }
}
```

**python**

```python
class Vehicle:
    def __init__(self, plate):
        self.plate = plate


class Ticket:
    def __init__(self, vehicle, hours):
        self.vehicle = vehicle
        self.hours = hours


# three jobs in one class: parking, pricing, and printing
class ParkingService:
    def park(self, vehicle):
        print(f"Parked {vehicle.plate}")

    def calculate_price(self, ticket):
        return ticket.hours * 10.0

    def print_receipt(self, ticket):
        print(f"Receipt: {ticket.vehicle.plate}, {ticket.hours} hours, {self.calculate_price(ticket):.2f}")


def main():
    service = ParkingService()
    car = Vehicle("KA01AB1234")
    service.park(car)
    ticket = Ticket(car, 3)
    print(f"Price: {service.calculate_price(ticket):.2f}")
    service.print_receipt(ticket)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>

class Vehicle {
public:
    std::string plate;
    explicit Vehicle(const std::string& plate) : plate(plate) {}
};

class Ticket {
public:
    Vehicle vehicle;
    int hours;
    Ticket(const Vehicle& vehicle, int hours) : vehicle(vehicle), hours(hours) {}
};

// three jobs in one class: parking, pricing, and printing
class ParkingService {
public:
    void park(const Vehicle& v) { std::cout << "Parked " << v.plate << "\n"; }
    double calculatePrice(const Ticket& t) { return t.hours * 10.0; }
    void printReceipt(const Ticket& t) { std::cout << "Receipt: " << t.vehicle.plate << ", " << t.hours << " hours, " << std::fixed << std::setprecision(2) << calculatePrice(t) << "\n"; }
};

int main() {
    ParkingService service;
    Vehicle car("KA01AB1234");
    service.park(car);
    Ticket ticket(car, 3);
    std::cout << "Price: " << std::fixed << std::setprecision(2) << service.calculatePrice(ticket) << "\n";
    service.printReceipt(ticket);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Vehicle
{
    public string Plate;
    public Vehicle(string plate) { Plate = plate; }
}

class Ticket
{
    public Vehicle Vehicle;
    public int Hours;
    public Ticket(Vehicle vehicle, int hours) { Vehicle = vehicle; Hours = hours; }
}

// three jobs in one class: parking, pricing, and printing
class ParkingService
{
    public void Park(Vehicle v) { Console.WriteLine("Parked " + v.Plate); }
    public double CalculatePrice(Ticket t) { return t.Hours * 10.0; }
    public void PrintReceipt(Ticket t) { Console.WriteLine("Receipt: " + t.Vehicle.Plate + ", " + t.Hours + " hours, " + CalculatePrice(t).ToString("F2", CultureInfo.InvariantCulture)); }
}

class Program
{
    static void Main(string[] args)
    {
        ParkingService service = new ParkingService();
        Vehicle car = new Vehicle("KA01AB1234");
        service.Park(car);
        Ticket ticket = new Ticket(car, 3);
        Console.WriteLine("Price: " + service.CalculatePrice(ticket).ToString("F2", CultureInfo.InvariantCulture));
        service.PrintReceipt(ticket);
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle struct {
	Plate string
}

type Ticket struct {
	Vehicle Vehicle
	Hours   int
}

// three jobs in one class: parking, pricing, and printing
type ParkingService struct{}

func (s *ParkingService) Park(v Vehicle) { fmt.Println("Parked " + v.Plate) }

func (s *ParkingService) CalculatePrice(t Ticket) float64 { return float64(t.Hours) * 10.0 }

func (s *ParkingService) PrintReceipt(t Ticket) {
	fmt.Printf("Receipt: %s, %d hours, %.2f\n", t.Vehicle.Plate, t.Hours, s.CalculatePrice(t))
}

func main() {
	service := &ParkingService{}
	car := Vehicle{Plate: "KA01AB1234"}
	service.Park(car)
	ticket := Ticket{Vehicle: car, Hours: 3}
	fmt.Printf("Price: %.2f\n", service.CalculatePrice(ticket))
	service.PrintReceipt(ticket)
}
```

Now each job gets its own class, so each has a single reason to change.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle car = new Vehicle("KA01AB1234");
        Ticket ticket = new Ticket(car, 3);
        new ParkingService().park(car);
        System.out.println("Price: " + String.format("%.2f", new PricingService().calculatePrice(ticket)));
        new ReceiptPrinter().print(ticket);
    }
}

class Vehicle {
    String plate;
    Vehicle(String plate) { this.plate = plate; }
}

class Ticket {
    Vehicle vehicle;
    int hours;
    Ticket(Vehicle vehicle, int hours) { this.vehicle = vehicle; this.hours = hours; }
}

class ParkingService { void park(Vehicle v) { System.out.println("Parked " + v.plate); } }
class PricingService { double calculatePrice(Ticket t) { return t.hours * 10.0; } }
class ReceiptPrinter { void print(Ticket t) { System.out.println("Receipt: " + t.vehicle.plate + ", " + t.hours + " hours"); } }
```

**python**

```python
class Vehicle:
    def __init__(self, plate):
        self.plate = plate


class Ticket:
    def __init__(self, vehicle, hours):
        self.vehicle = vehicle
        self.hours = hours


class ParkingService:
    def park(self, vehicle):
        print(f"Parked {vehicle.plate}")


class PricingService:
    def calculate_price(self, ticket):
        return ticket.hours * 10.0


class ReceiptPrinter:
    def print(self, ticket):
        print(f"Receipt: {ticket.vehicle.plate}, {ticket.hours} hours")


def main():
    car = Vehicle("KA01AB1234")
    ticket = Ticket(car, 3)
    ParkingService().park(car)
    print(f"Price: {PricingService().calculate_price(ticket):.2f}")
    ReceiptPrinter().print(ticket)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>

class Vehicle {
public:
    std::string plate;
    explicit Vehicle(const std::string& plate) : plate(plate) {}
};

class Ticket {
public:
    Vehicle vehicle;
    int hours;
    Ticket(const Vehicle& vehicle, int hours) : vehicle(vehicle), hours(hours) {}
};

class ParkingService { public: void park(const Vehicle& v) { std::cout << "Parked " << v.plate << "\n"; } };
class PricingService { public: double calculatePrice(const Ticket& t) { return t.hours * 10.0; } };
class ReceiptPrinter { public: void print(const Ticket& t) { std::cout << "Receipt: " << t.vehicle.plate << ", " << t.hours << " hours\n"; } };

int main() {
    Vehicle car("KA01AB1234");
    Ticket ticket(car, 3);
    ParkingService().park(car);
    std::cout << "Price: " << std::fixed << std::setprecision(2) << PricingService().calculatePrice(ticket) << "\n";
    ReceiptPrinter().print(ticket);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Vehicle
{
    public string Plate;
    public Vehicle(string plate) { Plate = plate; }
}

class Ticket
{
    public Vehicle Vehicle;
    public int Hours;
    public Ticket(Vehicle vehicle, int hours) { Vehicle = vehicle; Hours = hours; }
}

class ParkingService { public void Park(Vehicle v) { Console.WriteLine("Parked " + v.Plate); } }
class PricingService { public double CalculatePrice(Ticket t) { return t.Hours * 10.0; } }
class ReceiptPrinter { public void Print(Ticket t) { Console.WriteLine("Receipt: " + t.Vehicle.Plate + ", " + t.Hours + " hours"); } }

class Program
{
    static void Main(string[] args)
    {
        Vehicle car = new Vehicle("KA01AB1234");
        Ticket ticket = new Ticket(car, 3);
        new ParkingService().Park(car);
        Console.WriteLine("Price: " + new PricingService().CalculatePrice(ticket).ToString("F2", CultureInfo.InvariantCulture));
        new ReceiptPrinter().Print(ticket);
    }
}
```

**go**

```go
package main

import "fmt"

type Vehicle struct {
	Plate string
}

type Ticket struct {
	Vehicle Vehicle
	Hours   int
}

type ParkingService struct{}

func (s ParkingService) Park(v Vehicle) { fmt.Println("Parked " + v.Plate) }

type PricingService struct{}

func (s PricingService) CalculatePrice(t Ticket) float64 { return float64(t.Hours) * 10.0 }

type ReceiptPrinter struct{}

func (p ReceiptPrinter) Print(t Ticket) {
	fmt.Printf("Receipt: %s, %d hours\n", t.Vehicle.Plate, t.Hours)
}

func main() {
	car := Vehicle{Plate: "KA01AB1234"}
	ticket := Ticket{Vehicle: car, Hours: 3}
	ParkingService{}.Park(car)
	fmt.Printf("Price: %.2f\n", PricingService{}.CalculatePrice(ticket))
	ReceiptPrinter{}.Print(ticket)
}
```

> **Why this wins**
> 
> When pricing rules change, only PricingService changes. Parking and printing are untouched, so a change in one place cannot break the others.

---

#### Open Closed

Software should be open for extension but closed for modification. You should be able to add new behaviour by adding code, not by editing code that already works.

A chain of if statements violates this, because every new type forces an edit.

**java**

```java
public class Main {
    // closed to extension: every new type edits this method
    static double price(Ticket t, String type) {
        if (type.equals("hourly")) { return t.hours * 10.0; }
        else if (type.equals("daily")) { return Math.ceil(t.hours / 24.0) * 100.0; }
        throw new IllegalArgumentException("unknown pricing type: " + type);
    }

    public static void main(String[] args) {
        Ticket ticket = new Ticket(5);
        System.out.println("hourly: " + String.format("%.2f", price(ticket, "hourly")));
        System.out.println("daily: " + String.format("%.2f", price(ticket, "daily")));
        try {
            price(ticket, "weekend");
        } catch (IllegalArgumentException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

class Ticket {
    int hours;
    Ticket(int hours) { this.hours = hours; }
}
```

**python**

```python
import math


class Ticket:
    def __init__(self, hours):
        self.hours = hours


# closed to extension: every new type edits this function
def price(ticket, kind):
    if kind == "hourly":
        return ticket.hours * 10.0
    elif kind == "daily":
        return math.ceil(ticket.hours / 24.0) * 100.0
    raise ValueError(f"unknown pricing type: {kind}")


def main():
    ticket = Ticket(5)
    print(f"hourly: {price(ticket, 'hourly'):.2f}")
    print(f"daily: {price(ticket, 'daily'):.2f}")
    try:
        price(ticket, "weekend")
    except ValueError as e:
        print(f"Error: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>

struct Ticket {
    int hours;
};

// closed to extension: every new type edits this method
double price(const Ticket& t, const std::string& type) {
    if (type == "hourly") { return t.hours * 10.0; }
    else if (type == "daily") { return std::ceil(t.hours / 24.0) * 100.0; }
    throw std::invalid_argument("unknown pricing type: " + type);
}

int main() {
    Ticket ticket{5};
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "hourly: " << price(ticket, "hourly") << "\n";
    std::cout << "daily: " << price(ticket, "daily") << "\n";
    try {
        price(ticket, "weekend");
    } catch (const std::invalid_argument& e) {
        std::cout << "Error: " << e.what() << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Ticket
{
    public int Hours;
    public Ticket(int hours) { Hours = hours; }
}

class Program
{
    // closed to extension: every new type edits this method
    static double Price(Ticket t, string type)
    {
        if (type == "hourly") { return t.Hours * 10.0; }
        else if (type == "daily") { return Math.Ceiling(t.Hours / 24.0) * 100.0; }
        throw new ArgumentException("unknown pricing type: " + type);
    }

    static void Main(string[] args)
    {
        Ticket ticket = new Ticket(5);
        Console.WriteLine("hourly: " + Price(ticket, "hourly").ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("daily: " + Price(ticket, "daily").ToString("F2", CultureInfo.InvariantCulture));
        try
        {
            Price(ticket, "weekend");
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"math"
)

type Ticket struct {
	Hours int
}

// closed to extension: every new type edits this method
func price(t Ticket, kind string) (float64, error) {
	if kind == "hourly" {
		return float64(t.Hours) * 10.0, nil
	} else if kind == "daily" {
		return math.Ceil(float64(t.Hours)/24.0) * 100.0, nil
	}
	return 0, errors.New("unknown pricing type: " + kind)
}

func main() {
	ticket := Ticket{Hours: 5}
	hourly, _ := price(ticket, "hourly")
	fmt.Printf("hourly: %.2f\n", hourly)
	daily, _ := price(ticket, "daily")
	fmt.Printf("daily: %.2f\n", daily)
	if _, err := price(ticket, "weekend"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

An interface with one class per rule opens it up.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket ticket = new Ticket(5);
        PricingStrategy hourly = new HourlyPricing();
        PricingStrategy daily = new DailyPricing();
        System.out.println("hourly: " + String.format("%.2f", hourly.price(ticket)));
        System.out.println("daily: " + String.format("%.2f", daily.price(ticket)));
    }
}

class Ticket {
    int hours;
    Ticket(int hours) { this.hours = hours; }
}

interface PricingStrategy { double price(Ticket t); }
class HourlyPricing implements PricingStrategy { public double price(Ticket t) { return t.hours * 10.0; } }
// adding DailyPricing is a new class, no edits to existing code
class DailyPricing implements PricingStrategy { public double price(Ticket t) { return Math.ceil(t.hours / 24.0) * 100.0; } }
```

**python**

```python
import math
from abc import ABC, abstractmethod


class Ticket:
    def __init__(self, hours):
        self.hours = hours


class PricingStrategy(ABC):
    @abstractmethod
    def price(self, ticket): ...


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 10.0


# adding DailyPricing is a new class, no edits to existing code
class DailyPricing(PricingStrategy):
    def price(self, ticket):
        return math.ceil(ticket.hours / 24.0) * 100.0


def main():
    ticket = Ticket(5)
    hourly = HourlyPricing()
    daily = DailyPricing()
    print(f"hourly: {hourly.price(ticket):.2f}")
    print(f"daily: {daily.price(ticket):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>

struct Ticket {
    int hours;
};

class PricingStrategy { public: virtual double price(const Ticket& t) = 0; virtual ~PricingStrategy() = default; };
class HourlyPricing : public PricingStrategy { public: double price(const Ticket& t) override { return t.hours * 10.0; } };
// adding DailyPricing is a new class, no edits to existing code
class DailyPricing : public PricingStrategy { public: double price(const Ticket& t) override { return std::ceil(t.hours / 24.0) * 100.0; } };

int main() {
    Ticket ticket{5};
    HourlyPricing hourly;
    DailyPricing daily;
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "hourly: " << hourly.price(ticket) << "\n";
    std::cout << "daily: " << daily.price(ticket) << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Ticket
{
    public int Hours;
    public Ticket(int hours) { Hours = hours; }
}

interface PricingStrategy { double Price(Ticket t); }
class HourlyPricing : PricingStrategy { public double Price(Ticket t) { return t.Hours * 10.0; } }
// adding DailyPricing is a new class, no edits to existing code
class DailyPricing : PricingStrategy { public double Price(Ticket t) { return Math.Ceiling(t.Hours / 24.0) * 100.0; } }

class Program
{
    static void Main(string[] args)
    {
        Ticket ticket = new Ticket(5);
        PricingStrategy hourly = new HourlyPricing();
        PricingStrategy daily = new DailyPricing();
        Console.WriteLine("hourly: " + hourly.Price(ticket).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("daily: " + daily.Price(ticket).ToString("F2", CultureInfo.InvariantCulture));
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

type Ticket struct {
	Hours int
}

type PricingStrategy interface {
	Price(t Ticket) float64
}

type HourlyPricing struct{}

func (HourlyPricing) Price(t Ticket) float64 { return float64(t.Hours) * 10.0 }

// adding DailyPricing is a new class, no edits to existing code
type DailyPricing struct{}

func (DailyPricing) Price(t Ticket) float64 { return math.Ceil(float64(t.Hours)/24.0) * 100.0 }

func main() {
	ticket := Ticket{Hours: 5}
	var hourly PricingStrategy = HourlyPricing{}
	var daily PricingStrategy = DailyPricing{}
	fmt.Printf("hourly: %.2f\n", hourly.Price(ticket))
	fmt.Printf("daily: %.2f\n", daily.Price(ticket))
}
```

---

## 3. Liskov Substitution

A subclass must be usable anywhere its parent is expected, without surprises. If a child breaks the promises of its parent, the inheritance is wrong.

**java**

```java
public class Main {
    static void makeItFly(Bird bird, String name) {
        try {
            bird.fly();
        } catch (UnsupportedOperationException e) {
            System.out.println(name + " broke the promise: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        makeItFly(new Bird(), "Bird");
        makeItFly(new Penguin(), "Penguin");
    }
}

// breaks the promise: a Penguin is a Bird that cannot fly
class Bird { void fly() { System.out.println("Bird is flying"); } }
class Penguin extends Bird {
    void fly() { throw new UnsupportedOperationException("penguins cannot fly"); }
}
```

**python**

```python
# breaks the promise: a Penguin is a Bird that cannot fly
class Bird:
    def fly(self):
        print("Bird is flying")


class Penguin(Bird):
    def fly(self):
        raise NotImplementedError("penguins cannot fly")


def make_it_fly(bird, name):
    try:
        bird.fly()
    except NotImplementedError as e:
        print(f"{name} broke the promise: {e}")


def main():
    make_it_fly(Bird(), "Bird")
    make_it_fly(Penguin(), "Penguin")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>

// breaks the promise: a Penguin is a Bird that cannot fly
class Bird { public: virtual void fly() { std::cout << "Bird is flying\n"; } virtual ~Bird() = default; };
class Penguin : public Bird {
public:
    void fly() override { throw std::logic_error("penguins cannot fly"); }
};

void makeItFly(Bird& bird, const std::string& name) {
    try {
        bird.fly();
    } catch (const std::logic_error& e) {
        std::cout << name << " broke the promise: " << e.what() << "\n";
    }
}

int main() {
    Bird bird;
    Penguin penguin;
    makeItFly(bird, "Bird");
    makeItFly(penguin, "Penguin");
    return 0;
}
```

**csharp**

```csharp
using System;

// breaks the promise: a Penguin is a Bird that cannot fly
class Bird { public virtual void Fly() { Console.WriteLine("Bird is flying"); } }
class Penguin : Bird
{
    public override void Fly() { throw new NotSupportedException("penguins cannot fly"); }
}

class Program
{
    static void MakeItFly(Bird bird, string name)
    {
        try
        {
            bird.Fly();
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine(name + " broke the promise: " + e.Message);
        }
    }

    static void Main(string[] args)
    {
        MakeItFly(new Bird(), "Bird");
        MakeItFly(new Penguin(), "Penguin");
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

type Flyer interface {
	Fly() error
}

// breaks the promise: a Penguin is a Bird that cannot fly
type Bird struct{}

func (b *Bird) Fly() error {
	fmt.Println("Bird is flying")
	return nil
}

type Penguin struct {
	Bird
}

func (p *Penguin) Fly() error { return errors.New("penguins cannot fly") }

func makeItFly(bird Flyer, name string) {
	if err := bird.Fly(); err != nil {
		fmt.Println(name + " broke the promise: " + err.Error())
	}
}

func main() {
	makeItFly(&Bird{}, "Bird")
	makeItFly(&Penguin{}, "Penguin")
}
```

The fix is to model the hierarchy honestly, so a subclass never has to disable what its parent promised. If a Penguin cannot fly, flying does not belong on the Bird base.

---

#### Interface Segregation

Keep interfaces small and focused. Do not force a class to implement methods it does not need.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Developer developer = new Developer();
        QaEngineer qa = new QaEngineer();
        Coder coder = developer;
        coder.code();
        Tester[] testers = { developer, qa };
        for (Tester tester : testers) {
            tester.test();
        }
    }
}

// too fat: not every worker can do all of these
interface Worker { void code(); void test(); void design(); }

// segregated: small, focused interfaces
interface Coder { void code(); }
interface Tester { void test(); }

class Developer implements Coder, Tester {
    public void code() { System.out.println("Developer writes code"); }
    public void test() { System.out.println("Developer runs unit tests"); }
}

class QaEngineer implements Tester {
    public void test() { System.out.println("QA engineer tests the release"); }
}
```

**python**

```python
from abc import ABC, abstractmethod


# too fat: not every worker can do all of these
class Worker(ABC):
    @abstractmethod
    def code(self): ...
    @abstractmethod
    def test(self): ...
    @abstractmethod
    def design(self): ...


# segregated: small, focused interfaces
class Coder(ABC):
    @abstractmethod
    def code(self): ...


class Tester(ABC):
    @abstractmethod
    def test(self): ...


class Developer(Coder, Tester):
    def code(self):
        print("Developer writes code")

    def test(self):
        print("Developer runs unit tests")


class QaEngineer(Tester):
    def test(self):
        print("QA engineer tests the release")


def main():
    developer = Developer()
    qa = QaEngineer()
    coder: Coder = developer
    coder.code()
    testers = [developer, qa]
    for tester in testers:
        tester.test()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>

// too fat: not every worker can do all of these
class Worker { public: virtual void code() = 0; virtual void test() = 0; virtual void design() = 0; virtual ~Worker() = default; };

// segregated: small, focused interfaces
class Coder { public: virtual void code() = 0; virtual ~Coder() = default; };
class Tester { public: virtual void test() = 0; virtual ~Tester() = default; };

class Developer : public Coder, public Tester {
public:
    void code() override { std::cout << "Developer writes code\n"; }
    void test() override { std::cout << "Developer runs unit tests\n"; }
};

class QaEngineer : public Tester {
public:
    void test() override { std::cout << "QA engineer tests the release\n"; }
};

int main() {
    Developer developer;
    QaEngineer qa;
    Coder& coder = developer;
    coder.code();
    std::vector<Tester*> testers = { &developer, &qa };
    for (Tester* tester : testers) {
        tester->test();
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

// too fat: not every worker can do all of these
interface Worker { void Code(); void Test(); void Design(); }

// segregated: small, focused interfaces
interface Coder { void Code(); }
interface Tester { void Test(); }

class Developer : Coder, Tester
{
    public void Code() { Console.WriteLine("Developer writes code"); }
    public void Test() { Console.WriteLine("Developer runs unit tests"); }
}

class QaEngineer : Tester
{
    public void Test() { Console.WriteLine("QA engineer tests the release"); }
}

class Program
{
    static void Main(string[] args)
    {
        Developer developer = new Developer();
        QaEngineer qa = new QaEngineer();
        Coder coder = developer;
        coder.Code();
        List<Tester> testers = new List<Tester> { developer, qa };
        foreach (Tester tester in testers)
        {
            tester.Test();
        }
    }
}
```

**go**

```go
package main

import "fmt"

// too fat: not every worker can do all of these
type Worker interface {
	Code()
	Test()
	Design()
}

// segregated: small, focused interfaces
type Coder interface {
	Code()
}

type Tester interface {
	Test()
}

type Developer struct{}

func (Developer) Code() { fmt.Println("Developer writes code") }

func (Developer) Test() { fmt.Println("Developer runs unit tests") }

type QaEngineer struct{}

func (QaEngineer) Test() { fmt.Println("QA engineer tests the release") }

func main() {
	developer := Developer{}
	qa := QaEngineer{}
	var coder Coder = developer
	coder.Code()
	testers := []Tester{developer, qa}
	for _, tester := range testers {
		tester.Test()
	}
}
```

Small interfaces mean a class implements only what it truly does, which keeps the design honest and flexible.

---

## 4. Dependency Inversion

![High level code depends on an interface, not a concrete class](../images/applying-design-principles/1782972230326-315681669.png)

Depend on abstractions, not on concrete details. High level code should not be nailed to a specific low level class.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        InMemoryStorage storage = new InMemoryStorage();
        ParkingLot lot = new ParkingLot(storage);
        lot.park(new Ticket("T1"));
        lot.park(new Ticket("T2"));
        System.out.println("Tickets stored: " + storage.count());
    }
}

class Ticket {
    String id;
    Ticket(String id) { this.id = id; }
}

// inverted: ParkingLot depends on an interface, not a concrete DB
interface Storage { void save(Ticket t); }

class ParkingLot {
    private Storage storage;   // any storage can be plugged in
    ParkingLot(Storage storage) { this.storage = storage; }
    void park(Ticket t) { storage.save(t); }
}

class InMemoryStorage implements Storage {
    private List<Ticket> tickets = new ArrayList<>();
    public void save(Ticket t) {
        tickets.add(t);
        System.out.println("Saved ticket " + t.id + " in memory");
    }
    int count() { return tickets.size(); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Ticket:
    def __init__(self, ticket_id):
        self.id = ticket_id


# inverted: ParkingLot depends on an interface, not a concrete DB
class Storage(ABC):
    @abstractmethod
    def save(self, ticket): ...


class ParkingLot:
    def __init__(self, storage: Storage):
        self.storage = storage   # any storage can be plugged in

    def park(self, ticket):
        self.storage.save(ticket)


class InMemoryStorage(Storage):
    def __init__(self):
        self.tickets = []

    def save(self, ticket):
        self.tickets.append(ticket)
        print(f"Saved ticket {ticket.id} in memory")

    def count(self):
        return len(self.tickets)


def main():
    storage = InMemoryStorage()
    lot = ParkingLot(storage)
    lot.park(Ticket("T1"))
    lot.park(Ticket("T2"))
    print(f"Tickets stored: {storage.count()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

struct Ticket {
    std::string id;
};

// inverted: ParkingLot depends on an interface, not a concrete DB
class Storage { public: virtual void save(const Ticket& t) = 0; virtual ~Storage() = default; };

class ParkingLot {
    Storage& storage;            // any storage can be plugged in
public:
    explicit ParkingLot(Storage& storage) : storage(storage) {}
    void park(const Ticket& t) { storage.save(t); }
};

class InMemoryStorage : public Storage {
    std::vector<Ticket> tickets;
public:
    void save(const Ticket& t) override {
        tickets.push_back(t);
        std::cout << "Saved ticket " << t.id << " in memory\n";
    }
    int count() const { return static_cast<int>(tickets.size()); }
};

int main() {
    InMemoryStorage storage;
    ParkingLot lot(storage);
    lot.park(Ticket{"T1"});
    lot.park(Ticket{"T2"});
    std::cout << "Tickets stored: " << storage.count() << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Ticket
{
    public string Id;
    public Ticket(string id) { Id = id; }
}

// inverted: ParkingLot depends on an interface, not a concrete DB
interface Storage { void Save(Ticket t); }

class ParkingLot
{
    private Storage storage;   // any storage can be plugged in
    public ParkingLot(Storage storage) { this.storage = storage; }
    public void Park(Ticket t) { storage.Save(t); }
}

class InMemoryStorage : Storage
{
    private List<Ticket> tickets = new List<Ticket>();
    public void Save(Ticket t)
    {
        tickets.Add(t);
        Console.WriteLine("Saved ticket " + t.Id + " in memory");
    }
    public int Count() { return tickets.Count; }
}

class Program
{
    static void Main(string[] args)
    {
        InMemoryStorage storage = new InMemoryStorage();
        ParkingLot lot = new ParkingLot(storage);
        lot.Park(new Ticket("T1"));
        lot.Park(new Ticket("T2"));
        Console.WriteLine("Tickets stored: " + storage.Count());
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct {
	ID string
}

// inverted: ParkingLot depends on an interface, not a concrete DB
type Storage interface {
	Save(t Ticket)
}

type ParkingLot struct {
	storage Storage // any storage can be plugged in
}

func NewParkingLot(storage Storage) *ParkingLot { return &ParkingLot{storage: storage} }

func (l *ParkingLot) Park(t Ticket) { l.storage.Save(t) }

type InMemoryStorage struct {
	tickets []Ticket
}

func (s *InMemoryStorage) Save(t Ticket) {
	s.tickets = append(s.tickets, t)
	fmt.Println("Saved ticket " + t.ID + " in memory")
}

func (s *InMemoryStorage) Count() int { return len(s.tickets) }

func main() {
	storage := &InMemoryStorage{}
	lot := NewParkingLot(storage)
	lot.Park(Ticket{ID: "T1"})
	lot.Park(Ticket{ID: "T2"})
	fmt.Printf("Tickets stored: %d\n", storage.Count())
}
```

> **Why it helps**
> 
> Because ParkingLot depends on the Storage interface, you can swap a database for an in memory store, or a fake one for testing, without touching ParkingLot.

---

#### DRY: Do Not Repeat Yourself

Avoid copying the same logic in many places. When a rule lives in one spot, you fix it once, not in ten copies.

**java**

```java
public class Main {
    static double rateFor(String vehicleType) {
        if (vehicleType.equals("truck")) { return 20.0; }
        return 10.0;
    }

    public static void main(String[] args) {
        int hours = 3;

        // repeated logic, easy to get out of sync
        double carFee = hours * 10;
        double bikeFee = hours * 10;
        System.out.println("car fee: " + String.format("%.2f", carFee));
        System.out.println("bike fee: " + String.format("%.2f", bikeFee));

        // one shared source of truth
        String[] vehicleTypes = { "car", "bike", "truck" };
        for (String vehicleType : vehicleTypes) {
            double fee = hours * rateFor(vehicleType);
            System.out.println(vehicleType + " fee from rateFor: " + String.format("%.2f", fee));
        }
    }
}
```

**python**

```python
def rate_for(vehicle_type):
    if vehicle_type == "truck":
        return 20.0
    return 10.0


def main():
    hours = 3

    # repeated logic, easy to get out of sync
    car_fee = hours * 10
    bike_fee = hours * 10
    print(f"car fee: {car_fee:.2f}")
    print(f"bike fee: {bike_fee:.2f}")

    # one shared source of truth
    for vehicle_type in ["car", "bike", "truck"]:
        fee = hours * rate_for(vehicle_type)
        print(f"{vehicle_type} fee from rateFor: {fee:.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

double rateFor(const std::string& vehicleType) {
    if (vehicleType == "truck") { return 20.0; }
    return 10.0;
}

int main() {
    int hours = 3;
    std::cout << std::fixed << std::setprecision(2);

    // repeated logic, easy to get out of sync
    double carFee = hours * 10;
    double bikeFee = hours * 10;
    std::cout << "car fee: " << carFee << "\n";
    std::cout << "bike fee: " << bikeFee << "\n";

    // one shared source of truth
    std::vector<std::string> vehicleTypes = { "car", "bike", "truck" };
    for (const std::string& vehicleType : vehicleTypes) {
        double fee = hours * rateFor(vehicleType);
        std::cout << vehicleType << " fee from rateFor: " << fee << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static double RateFor(string vehicleType)
    {
        if (vehicleType == "truck") { return 20.0; }
        return 10.0;
    }

    static void Main(string[] args)
    {
        int hours = 3;

        // repeated logic, easy to get out of sync
        double carFee = hours * 10;
        double bikeFee = hours * 10;
        Console.WriteLine("car fee: " + carFee.ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("bike fee: " + bikeFee.ToString("F2", CultureInfo.InvariantCulture));

        // one shared source of truth
        string[] vehicleTypes = { "car", "bike", "truck" };
        foreach (string vehicleType in vehicleTypes)
        {
            double fee = hours * RateFor(vehicleType);
            Console.WriteLine(vehicleType + " fee from rateFor: " + fee.ToString("F2", CultureInfo.InvariantCulture));
        }
    }
}
```

**go**

```go
package main

import "fmt"

func rateFor(vehicleType string) float64 {
	if vehicleType == "truck" {
		return 20.0
	}
	return 10.0
}

func main() {
	hours := 3

	// repeated logic, easy to get out of sync
	carFee := float64(hours * 10)
	bikeFee := float64(hours * 10)
	fmt.Printf("car fee: %.2f\n", carFee)
	fmt.Printf("bike fee: %.2f\n", bikeFee)

	// one shared source of truth
	vehicleTypes := []string{"car", "bike", "truck"}
	for _, vehicleType := range vehicleTypes {
		fee := float64(hours) * rateFor(vehicleType)
		fmt.Printf("%s fee from rateFor: %.2f\n", vehicleType, fee)
	}
}
```

DRY is not about removing all repetition blindly. It is about having a single home for each real piece of knowledge in your system.

---

## 5. KISS: Keep It Simple

Prefer the plain solution over the clever one. Simple code is easier to read, test, and change, and it is almost always the better choice in an interview.

> The best designers are not the ones who add the most. They are the ones who know what to leave out.

---

## 6. YAGNI: You Are Not Going to Need It

Do not build features or flexibility nobody asked for. Speculative complexity is a cost you pay now for a benefit that usually never arrives.

> 🧪 **YAGNI in action**
> 
> Do not add a plugin system, caching layer, and five config options to a parking lot the interviewer described in one sentence. Build what was asked, and extend when a real need appears.

---

## 7. Composition Over Inheritance

When choosing how to reuse behaviour, prefer holding another object over extending a class. Composition bends where inheritance breaks.

Deep inheritance chains are fragile: a change high up ripples down and breaks children. Composition keeps pieces independent and swappable.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car car = new Car(new PetrolEngine());
        car.drive();
        car.setEngine(new ElectricEngine());
        car.drive();
    }
}

interface Engine { String start(); }

class PetrolEngine implements Engine {
    public String start() { return "petrol engine roars"; }
}

class ElectricEngine implements Engine {
    public String start() { return "electric engine hums"; }
}

// composition: a Car has an Engine, rather than being one
class Car {
    private Engine engine;   // swap the engine without touching Car
    Car(Engine engine) { this.engine = engine; }
    void setEngine(Engine engine) { this.engine = engine; }
    void drive() { System.out.println("Car drives, " + engine.start()); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Engine(ABC):
    @abstractmethod
    def start(self): ...


class PetrolEngine(Engine):
    def start(self):
        return "petrol engine roars"


class ElectricEngine(Engine):
    def start(self):
        return "electric engine hums"


# composition: a Car has an Engine, rather than being one
class Car:
    def __init__(self, engine):
        self.engine = engine   # swap the engine without touching Car

    def set_engine(self, engine):
        self.engine = engine

    def drive(self):
        print(f"Car drives, {self.engine.start()}")


def main():
    car = Car(PetrolEngine())
    car.drive()
    car.set_engine(ElectricEngine())
    car.drive()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>

class Engine { public: virtual std::string start() = 0; virtual ~Engine() = default; };

class PetrolEngine : public Engine {
public:
    std::string start() override { return "petrol engine roars"; }
};

class ElectricEngine : public Engine {
public:
    std::string start() override { return "electric engine hums"; }
};

// composition: a Car has an Engine, rather than being one
class Car {
    std::unique_ptr<Engine> engine;   // swap the engine without touching Car
public:
    explicit Car(std::unique_ptr<Engine> engine) : engine(std::move(engine)) {}
    void setEngine(std::unique_ptr<Engine> newEngine) { engine = std::move(newEngine); }
    void drive() { std::cout << "Car drives, " << engine->start() << "\n"; }
};

int main() {
    Car car(std::make_unique<PetrolEngine>());
    car.drive();
    car.setEngine(std::make_unique<ElectricEngine>());
    car.drive();
    return 0;
}
```

**csharp**

```csharp
using System;

interface Engine { string Start(); }

class PetrolEngine : Engine
{
    public string Start() { return "petrol engine roars"; }
}

class ElectricEngine : Engine
{
    public string Start() { return "electric engine hums"; }
}

// composition: a Car has an Engine, rather than being one
class Car
{
    private Engine engine;   // swap the engine without touching Car
    public Car(Engine engine) { this.engine = engine; }
    public void SetEngine(Engine engine) { this.engine = engine; }
    public void Drive() { Console.WriteLine("Car drives, " + engine.Start()); }
}

class Program
{
    static void Main(string[] args)
    {
        Car car = new Car(new PetrolEngine());
        car.Drive();
        car.SetEngine(new ElectricEngine());
        car.Drive();
    }
}
```

**go**

```go
package main

import "fmt"

type Engine interface {
	Start() string
}

type PetrolEngine struct{}

func (PetrolEngine) Start() string { return "petrol engine roars" }

type ElectricEngine struct{}

func (ElectricEngine) Start() string { return "electric engine hums" }

// composition: a Car has an Engine, rather than being one
type Car struct {
	engine Engine // swap the engine without touching Car
}

func NewCar(engine Engine) *Car { return &Car{engine: engine} }

func (c *Car) SetEngine(engine Engine) { c.engine = engine }

func (c *Car) Drive() { fmt.Println("Car drives, " + c.engine.Start()) }

func main() {
	car := NewCar(PetrolEngine{})
	car.Drive()
	car.SetEngine(ElectricEngine{})
	car.Drive()
}
```

---

## 8. Law of Demeter

Talk only to your immediate friends. A class should not reach deep through a chain of other objects to get what it needs.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket ticket = new Ticket(new Vehicle(new Owner(new Plan(15.0))));

        // reaching too far, fragile
        double rate = ticket.getVehicle().getOwner().getPlan().getRate();
        System.out.println("rate through the chain: " + String.format("%.2f", rate));

        // ask directly, let each object do its own job
        rate = ticket.getRate();
        System.out.println("rate asked directly: " + String.format("%.2f", rate));
    }
}

class Plan {
    private double rate;
    Plan(double rate) { this.rate = rate; }
    double getRate() { return rate; }
}

class Owner {
    private Plan plan;
    Owner(Plan plan) { this.plan = plan; }
    Plan getPlan() { return plan; }
    double getRate() { return plan.getRate(); }
}

class Vehicle {
    private Owner owner;
    Vehicle(Owner owner) { this.owner = owner; }
    Owner getOwner() { return owner; }
    double getRate() { return owner.getRate(); }
}

class Ticket {
    private Vehicle vehicle;
    Ticket(Vehicle vehicle) { this.vehicle = vehicle; }
    Vehicle getVehicle() { return vehicle; }
    double getRate() { return vehicle.getRate(); }
}
```

**python**

```python
class Plan:
    def __init__(self, rate):
        self._rate = rate

    def get_rate(self):
        return self._rate


class Owner:
    def __init__(self, plan):
        self._plan = plan

    def get_plan(self):
        return self._plan

    def get_rate(self):
        return self._plan.get_rate()


class Vehicle:
    def __init__(self, owner):
        self._owner = owner

    def get_owner(self):
        return self._owner

    def get_rate(self):
        return self._owner.get_rate()


class Ticket:
    def __init__(self, vehicle):
        self._vehicle = vehicle

    def get_vehicle(self):
        return self._vehicle

    def get_rate(self):
        return self._vehicle.get_rate()


def main():
    ticket = Ticket(Vehicle(Owner(Plan(15.0))))

    # reaching too far, fragile
    rate = ticket.get_vehicle().get_owner().get_plan().get_rate()
    print(f"rate through the chain: {rate:.2f}")

    # ask directly, let each object do its own job
    rate = ticket.get_rate()
    print(f"rate asked directly: {rate:.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>

class Plan {
    double rate;
public:
    explicit Plan(double rate) : rate(rate) {}
    double getRate() const { return rate; }
};

class Owner {
    Plan plan;
public:
    explicit Owner(const Plan& plan) : plan(plan) {}
    const Plan& getPlan() const { return plan; }
    double getRate() const { return plan.getRate(); }
};

class Vehicle {
    Owner owner;
public:
    explicit Vehicle(const Owner& owner) : owner(owner) {}
    const Owner& getOwner() const { return owner; }
    double getRate() const { return owner.getRate(); }
};

class Ticket {
    Vehicle vehicle;
public:
    explicit Ticket(const Vehicle& vehicle) : vehicle(vehicle) {}
    const Vehicle& getVehicle() const { return vehicle; }
    double getRate() const { return vehicle.getRate(); }
};

int main() {
    Ticket ticket(Vehicle(Owner(Plan(15.0))));
    std::cout << std::fixed << std::setprecision(2);

    // reaching too far, fragile
    double rate = ticket.getVehicle().getOwner().getPlan().getRate();
    std::cout << "rate through the chain: " << rate << "\n";

    // ask directly, let each object do its own job
    rate = ticket.getRate();
    std::cout << "rate asked directly: " << rate << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Plan
{
    private double rate;
    public Plan(double rate) { this.rate = rate; }
    public double GetRate() { return rate; }
}

class Owner
{
    private Plan plan;
    public Owner(Plan plan) { this.plan = plan; }
    public Plan GetPlan() { return plan; }
    public double GetRate() { return plan.GetRate(); }
}

class Vehicle
{
    private Owner owner;
    public Vehicle(Owner owner) { this.owner = owner; }
    public Owner GetOwner() { return owner; }
    public double GetRate() { return owner.GetRate(); }
}

class Ticket
{
    private Vehicle vehicle;
    public Ticket(Vehicle vehicle) { this.vehicle = vehicle; }
    public Vehicle GetVehicle() { return vehicle; }
    public double GetRate() { return vehicle.GetRate(); }
}

class Program
{
    static void Main(string[] args)
    {
        Ticket ticket = new Ticket(new Vehicle(new Owner(new Plan(15.0))));

        // reaching too far, fragile
        double rate = ticket.GetVehicle().GetOwner().GetPlan().GetRate();
        Console.WriteLine("rate through the chain: " + rate.ToString("F2", CultureInfo.InvariantCulture));

        // ask directly, let each object do its own job
        rate = ticket.GetRate();
        Console.WriteLine("rate asked directly: " + rate.ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

type Plan struct {
	rate float64
}

func (p *Plan) GetRate() float64 { return p.rate }

type Owner struct {
	plan *Plan
}

func (o *Owner) GetPlan() *Plan { return o.plan }

func (o *Owner) GetRate() float64 { return o.plan.GetRate() }

type Vehicle struct {
	owner *Owner
}

func (v *Vehicle) GetOwner() *Owner { return v.owner }

func (v *Vehicle) GetRate() float64 { return v.owner.GetRate() }

type Ticket struct {
	vehicle *Vehicle
}

func (t *Ticket) GetVehicle() *Vehicle { return t.vehicle }

func (t *Ticket) GetRate() float64 { return t.vehicle.GetRate() }

func main() {
	ticket := &Ticket{vehicle: &Vehicle{owner: &Owner{plan: &Plan{rate: 15.0}}}}

	// reaching too far, fragile
	rate := ticket.GetVehicle().GetOwner().GetPlan().GetRate()
	fmt.Printf("rate through the chain: %.2f\n", rate)

	// ask directly, let each object do its own job
	rate = ticket.GetRate()
	fmt.Printf("rate asked directly: %.2f\n", rate)
}
```

Keeping calls shallow reduces coupling, so a change deep in the chain does not ripple back and break distant code.

---

## 9. Knowing When to Stop

![Balance between under and over engineering](../images/applying-design-principles/1782972231946-437729760.png)

Here is the twist that separates good designers from rule followers: principles have a cost, and applying them everywhere is itself a mistake.

Splitting a tiny class into five, or adding interfaces nobody needs, makes code harder to read, not easier. Apply a principle when it solves a real problem in the design in front of you.

> Over engineering and under engineering both make code hard to change. Aim for the middle, guided by the actual needs of the problem.

---

## 10. Principles as a Checklist

Near the end of your design, run a quick mental check. It catches most issues in seconds.

1. Does any class have more than one clear reason to change?
2. Would adding a new type force me to edit old code?
3. Am I repeating the same logic in several places?
4. Have I added anything nobody actually asked for?
5. Am I reaching deep through chains of objects?

---

## 11. A Worked Example

![Pricing built with a strategy behind an interface](../images/applying-design-principles/1782972233548-311211042.png)

Watch several principles work together on a small pricing feature.

> 🧪 **The scenario**
> 
> A parking lot needs hourly, daily, and weekend pricing, with more rules likely later. We want to add rules without editing existing code, and keep pricing separate from parking.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket ticket = new Ticket(4);
        PricingService weekday = new PricingService(new HourlyPricing());
        PricingService weekend = new PricingService(new WeekendPricing());
        System.out.println("hourly charge: " + String.format("%.2f", weekday.charge(ticket)));
        System.out.println("weekend charge: " + String.format("%.2f", weekend.charge(ticket)));
    }
}

class Ticket {
    int hours;
    Ticket(int hours) { this.hours = hours; }
}

interface PricingStrategy { double price(Ticket t); }        // Open Closed + Dependency Inversion
class HourlyPricing implements PricingStrategy { public double price(Ticket t) { return t.hours * 10.0; } }
class WeekendPricing implements PricingStrategy { public double price(Ticket t) { return t.hours * 15.0; } }

class PricingService {                                        // Single Responsibility
    private PricingStrategy strategy;
    PricingService(PricingStrategy strategy) { this.strategy = strategy; }
    double charge(Ticket t) { return strategy.price(t); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Ticket:
    def __init__(self, hours):
        self.hours = hours


class PricingStrategy(ABC):                      # Open Closed + Dependency Inversion
    @abstractmethod
    def price(self, ticket): ...


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 10.0


class WeekendPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 15.0


class PricingService:                            # Single Responsibility
    def __init__(self, strategy: PricingStrategy):
        self.strategy = strategy

    def charge(self, ticket):
        return self.strategy.price(ticket)


def main():
    ticket = Ticket(4)
    weekday = PricingService(HourlyPricing())
    weekend = PricingService(WeekendPricing())
    print(f"hourly charge: {weekday.charge(ticket):.2f}")
    print(f"weekend charge: {weekend.charge(ticket):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>

struct Ticket {
    int hours;
};

class PricingStrategy { public: virtual double price(const Ticket& t) = 0; virtual ~PricingStrategy() = default; };   // Open Closed + Dependency Inversion
class HourlyPricing : public PricingStrategy { public: double price(const Ticket& t) override { return t.hours * 10.0; } };
class WeekendPricing : public PricingStrategy { public: double price(const Ticket& t) override { return t.hours * 15.0; } };

class PricingService {                                                          // Single Responsibility
    PricingStrategy& strategy;
public:
    explicit PricingService(PricingStrategy& strategy) : strategy(strategy) {}
    double charge(const Ticket& t) { return strategy.price(t); }
};

int main() {
    Ticket ticket{4};
    HourlyPricing hourly;
    WeekendPricing weekendRule;
    PricingService weekday(hourly);
    PricingService weekend(weekendRule);
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "hourly charge: " << weekday.charge(ticket) << "\n";
    std::cout << "weekend charge: " << weekend.charge(ticket) << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Ticket
{
    public int Hours;
    public Ticket(int hours) { Hours = hours; }
}

interface PricingStrategy { double Price(Ticket t); }        // Open Closed + Dependency Inversion
class HourlyPricing : PricingStrategy { public double Price(Ticket t) { return t.Hours * 10.0; } }
class WeekendPricing : PricingStrategy { public double Price(Ticket t) { return t.Hours * 15.0; } }

class PricingService                                          // Single Responsibility
{
    private PricingStrategy strategy;
    public PricingService(PricingStrategy strategy) { this.strategy = strategy; }
    public double Charge(Ticket t) { return strategy.Price(t); }
}

class Program
{
    static void Main(string[] args)
    {
        Ticket ticket = new Ticket(4);
        PricingService weekday = new PricingService(new HourlyPricing());
        PricingService weekend = new PricingService(new WeekendPricing());
        Console.WriteLine("hourly charge: " + weekday.Charge(ticket).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("weekend charge: " + weekend.Charge(ticket).ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct {
	Hours int
}

// Open Closed + Dependency Inversion
type PricingStrategy interface {
	Price(t Ticket) float64
}

type HourlyPricing struct{}

func (HourlyPricing) Price(t Ticket) float64 { return float64(t.Hours) * 10.0 }

type WeekendPricing struct{}

func (WeekendPricing) Price(t Ticket) float64 { return float64(t.Hours) * 15.0 }

// Single Responsibility
type PricingService struct {
	strategy PricingStrategy
}

func NewPricingService(strategy PricingStrategy) *PricingService {
	return &PricingService{strategy: strategy}
}

func (s *PricingService) Charge(t Ticket) float64 { return s.strategy.Price(t) }

func main() {
	ticket := Ticket{Hours: 4}
	weekday := NewPricingService(HourlyPricing{})
	weekend := NewPricingService(WeekendPricing{})
	fmt.Printf("hourly charge: %.2f\n", weekday.Charge(ticket))
	fmt.Printf("weekend charge: %.2f\n", weekend.Charge(ticket))
}
```

Single Responsibility keeps pricing in its own service, Open Closed lets new rules be new classes, and Dependency Inversion lets any rule be plugged in. Three principles, one clean design.

---

## 12. Balancing Principles Against Each Other

Principles sometimes pull in different directions. Aggressive Single Responsibility can create many tiny classes, which can fight readability. Heavy Dependency Inversion adds indirection. Good design is about balance, not maxing out every principle.

- Split responsibilities, but not into meaningless fragments
- Depend on abstractions for things that change, not for everything
- Remove repetition, but do not hide clear code behind clever reuse

> Principles are servants, not masters. When two of them conflict, choose the design that is easiest to read and change.

---

## 13. A Second Example: Notifications

Imagine sending order updates by email, SMS, and push. Applying principles gives a clean design almost automatically.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Notifier> notifiers = Arrays.asList(new EmailNotifier(), new SmsNotifier());
        for (Notifier notifier : notifiers) {
            notifier.send("Order 101 has shipped");
        }
    }
}

interface Notifier { void send(String msg); }        // dependency inversion
class EmailNotifier implements Notifier { public void send(String msg) { System.out.println("Email: " + msg); } }
class SmsNotifier implements Notifier { public void send(String msg) { System.out.println("SMS: " + msg); } }
// adding WhatsApp is a new class, no edits: open closed
```

**python**

```python
from abc import ABC, abstractmethod


class Notifier(ABC):                 # dependency inversion
    @abstractmethod
    def send(self, msg): ...


class EmailNotifier(Notifier):
    def send(self, msg):
        print(f"Email: {msg}")


class SmsNotifier(Notifier):
    def send(self, msg):
        print(f"SMS: {msg}")
# adding WhatsApp is a new class, no edits: open closed


def main():
    notifiers = [EmailNotifier(), SmsNotifier()]
    for notifier in notifiers:
        notifier.send("Order 101 has shipped")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Notifier { public: virtual void send(const std::string& msg) = 0; virtual ~Notifier() = default; };   // dependency inversion
class EmailNotifier : public Notifier { public: void send(const std::string& msg) override { std::cout << "Email: " << msg << "\n"; } };
class SmsNotifier : public Notifier { public: void send(const std::string& msg) override { std::cout << "SMS: " << msg << "\n"; } };
// adding WhatsApp is a new class, no edits: open closed

int main() {
    std::vector<std::unique_ptr<Notifier>> notifiers;
    notifiers.push_back(std::make_unique<EmailNotifier>());
    notifiers.push_back(std::make_unique<SmsNotifier>());
    for (const auto& notifier : notifiers) {
        notifier->send("Order 101 has shipped");
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface Notifier { void Send(string msg); }        // dependency inversion
class EmailNotifier : Notifier { public void Send(string msg) { Console.WriteLine("Email: " + msg); } }
class SmsNotifier : Notifier { public void Send(string msg) { Console.WriteLine("SMS: " + msg); } }
// adding WhatsApp is a new class, no edits: open closed

class Program
{
    static void Main(string[] args)
    {
        List<Notifier> notifiers = new List<Notifier> { new EmailNotifier(), new SmsNotifier() };
        foreach (Notifier notifier in notifiers)
        {
            notifier.Send("Order 101 has shipped");
        }
    }
}
```

**go**

```go
package main

import "fmt"

// dependency inversion
type Notifier interface {
	Send(msg string)
}

type EmailNotifier struct{}

func (EmailNotifier) Send(msg string) { fmt.Println("Email: " + msg) }

type SmsNotifier struct{}

func (SmsNotifier) Send(msg string) { fmt.Println("SMS: " + msg) }

// adding WhatsApp is a new class, no edits: open closed

func main() {
	notifiers := []Notifier{EmailNotifier{}, SmsNotifier{}}
	for _, notifier := range notifiers {
		notifier.Send("Order 101 has shipped")
	}
}
```

Single Responsibility keeps each notifier focused, Open Closed lets new channels be new classes, and depending on the Notifier interface keeps the sender flexible. The principles did the design work for us.

---

## 14. Common Mistakes

**✅ Pros**

- Give each class one clear job
- Depend on abstractions for things that change
- Keep the design as simple as it can be
- Apply a principle to solve a real need

**❌ Cons**

- Cramming many jobs into one class
- Hard wiring concrete details everywhere
- Adding layers nobody needs
- Forcing principles just to look advanced

---

## 15. Common Questions

**Do I need to name the principles in the interview?** - Not necessarily. Applying them well matters more than reciting them, though naming one shows you know what you are doing.

**Can I over apply principles?** - Absolutely. Splitting everything into tiny classes and interfaces is a real mistake. Apply a principle only where it removes real pain.

**Which principle should I focus on first?** - Single Responsibility. Most design smells trace back to one class trying to do too much.

**Is composition always better than inheritance?** - Not always, but it is the safer default. Use inheritance for a true is a relationship, and composition for everything else.

---

## 16. Key Takeaways

- Principles keep classes focused and designs easy to change.
- SOLID: single responsibility, open closed, Liskov, interface segregation, dependency inversion.
- DRY, KISS, and YAGNI keep you from overcomplicating things.
- Prefer composition over inheritance, and keep calls shallow.
- Apply a principle to solve a real problem, never just to look advanced.
- Single Responsibility is the one to reach for first.

Principles keep your classes clean and your design flexible. With that foundation, you are ready to decide when a design pattern genuinely helps, which is the next lesson.
