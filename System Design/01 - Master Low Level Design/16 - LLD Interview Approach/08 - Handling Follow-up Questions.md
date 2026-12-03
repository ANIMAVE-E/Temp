# Handling Follow-up Questions

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/handling-follow-up-questions

*You finished your design and feel relieved. Then the interviewer smiles and says, "now what if we add this?" The follow up phase is where the interview is often truly won or lost.*

![Topic overview: handling-follow-up-questions](../images/handling-follow-up-questions/1782974123487-311860597.png)

Follow up questions are not attacks. They are the interviewer checking whether your design can grow, and whether you can think on your feet. A design that extends cleanly is the strongest signal you can give.

This lesson covers why follow ups come, the common types, and exactly how to handle each with a calm, structured approach.

> **The mindset to hold**
> 
> Treat every follow up as a chance to show your design breathing and growing, not as a hole being poked. Curiosity beats defensiveness.

---

## 1. Why Interviewers Ask Follow Ups

![Follow ups test flexibility, calm, and communication](../images/handling-follow-up-questions/1782972247564-51244756.png)

The extension phase reveals things a first pass design simply cannot.

- Whether your design is flexible or brittle when requirements change.
- Whether you can reason calmly under a little pressure.
- Whether your earlier principles were real or just decoration.
- How you communicate tradeoffs when there is no perfect answer.

---

#### The Common Types of Follow Up

Most follow ups fall into a few familiar buckets. Recognising the type helps you respond with confidence.

| Type | Example |
|---|---|
| New feature | Now support electric vehicle charging spots |
| New variation | Add a new pricing model |
| Scale change | What if there are many parking lots in a city? |
| Edge case | What happens if a ticket is lost? |
| Tradeoff probe | Why did you choose this over that? |

When a follow up lands, silently label which type it is. That single step turns a scary question into a familiar one.

---

## 2. Extend, Do Not Rewrite

![Add a new class, do not rewrite the design](../images/handling-follow-up-questions/1782972249182-288786588.png)

The best answer to "add a new type" is usually to add a new class, not to edit your existing ones. This is the Open Closed principle finally paying off.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket ticket = new Ticket(3);
        PricingStrategy[] rules = { new HourlyPricing(), new WeekendPricing() };
        for (PricingStrategy rule : rules) {
            System.out.println(rule.getClass().getSimpleName() + " for 3 hours: " + rule.price(ticket));
        }
    }
}

interface PricingStrategy {
    double price(Ticket t);
}

class Ticket {
    private final int hours;

    Ticket(int hours) {
        this.hours = hours;
    }

    int getHours() {
        return hours;
    }
}

class HourlyPricing implements PricingStrategy {
    public double price(Ticket t) { return t.getHours() * 10.0; }
}

// a new pricing rule is just a new class, nothing else changes
class WeekendPricing implements PricingStrategy {
    public double price(Ticket t) { return t.getHours() * 15.0; }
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
    def price(self, ticket):
        pass


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 10.0


# a new pricing rule is just a new class, nothing else changes
class WeekendPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 15.0


def main():
    ticket = Ticket(3)
    rules = [HourlyPricing(), WeekendPricing()]
    for rule in rules:
        print(f"{type(rule).__name__} for 3 hours: {rule.price(ticket):.1f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Ticket {
    int hours;
public:
    explicit Ticket(int hours) : hours(hours) {}
    int getHours() const { return hours; }
};

class PricingStrategy {
public:
    virtual ~PricingStrategy() = default;
    virtual std::string name() const = 0;
    virtual double price(const Ticket& t) = 0;
};

class HourlyPricing : public PricingStrategy {
public:
    std::string name() const override { return "HourlyPricing"; }
    double price(const Ticket& t) override { return t.getHours() * 10.0; }
};

// a new pricing rule is just a new class, nothing else changes
class WeekendPricing : public PricingStrategy {
public:
    std::string name() const override { return "WeekendPricing"; }
    double price(const Ticket& t) override { return t.getHours() * 15.0; }
};

int main() {
    Ticket ticket(3);
    std::vector<std::unique_ptr<PricingStrategy>> rules;
    rules.push_back(std::make_unique<HourlyPricing>());
    rules.push_back(std::make_unique<WeekendPricing>());
    std::cout << std::fixed << std::setprecision(1);
    for (const auto& rule : rules) {
        std::cout << rule->name() << " for 3 hours: " << rule->price(ticket) << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

interface IPricingStrategy
{
    double Price(Ticket t);
}

class Ticket
{
    public int Hours { get; private set; }

    public Ticket(int hours)
    {
        Hours = hours;
    }
}

class HourlyPricing : IPricingStrategy
{
    public double Price(Ticket t) { return t.Hours * 10.0; }
}

// a new pricing rule is just a new class, nothing else changes
class WeekendPricing : IPricingStrategy
{
    public double Price(Ticket t) { return t.Hours * 15.0; }
}

class Program
{
    static void Main(string[] args)
    {
        Ticket ticket = new Ticket(3);
        List<IPricingStrategy> rules = new List<IPricingStrategy> { new HourlyPricing(), new WeekendPricing() };
        foreach (IPricingStrategy rule in rules)
        {
            Console.WriteLine(rule.GetType().Name + " for 3 hours: " + rule.Price(ticket).ToString("F1", CultureInfo.InvariantCulture));
        }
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
	Name() string
	Price(t *Ticket) float64
}

type HourlyPricing struct{}

func (HourlyPricing) Name() string { return "HourlyPricing" }

func (HourlyPricing) Price(t *Ticket) float64 { return float64(t.hours) * 10.0 }

// a new pricing rule is just a new type, nothing else changes
type WeekendPricing struct{}

func (WeekendPricing) Name() string { return "WeekendPricing" }

func (WeekendPricing) Price(t *Ticket) float64 { return float64(t.hours) * 15.0 }

func main() {
	ticket := &Ticket{hours: 3}
	rules := []PricingStrategy{HourlyPricing{}, WeekendPricing{}}
	for _, rule := range rules {
		fmt.Printf("%s for 3 hours: %.1f\n", rule.Name(), rule.Price(ticket))
	}
}
```

> 🧪 **Why this lands well**
> 
> If your design lets you answer a follow up by adding one small class, the interviewer sees your structure was genuinely clean. That is the whole payoff of the earlier steps.

---

#### Think Out Loud

When a follow up lands, do not go silent and freeze. Narrate your thinking so the interviewer can follow and even help.

> **A calm script**
> 
> Try: "Good question. This is a new variation, so I would add it as a new class implementing the same interface, which means my existing classes stay untouched." That one sentence shows structured thinking.

---

## 3. New Feature Follow Ups

A new feature asks the system to do something it did not before, like electric charging spots. Add the new entity and connect it, without disturbing what works.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Spot regular = new Spot("A1");
        ElectricSpot electric = new ElectricSpot("E1");
        List<Spot> spots = Arrays.asList(regular, electric);
        for (Spot spot : spots) {
            spot.park();
        }
        electric.startCharging();
    }
}

class Spot {
    private final String id;

    Spot(String id) {
        this.id = id;
    }

    String getId() {
        return id;
    }

    void park() {
        System.out.println("Parked at spot " + id);
    }
}

class ElectricSpot extends Spot {
    ElectricSpot(String id) {
        super(id);
    }

    void startCharging() { System.out.println("Charging started at spot " + getId()); }   // new behaviour, existing spots unaffected
}
```

**python**

```python
class Spot:
    def __init__(self, spot_id):
        self.spot_id = spot_id

    def park(self):
        print(f"Parked at spot {self.spot_id}")


class ElectricSpot(Spot):
    def start_charging(self):   # new behaviour, existing spots unaffected
        print(f"Charging started at spot {self.spot_id}")


def main():
    regular = Spot("A1")
    electric = ElectricSpot("E1")
    spots = [regular, electric]
    for spot in spots:
        spot.park()
    electric.start_charging()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Spot {
    std::string id;
public:
    explicit Spot(const std::string& id) : id(id) {}
    virtual ~Spot() = default;
    const std::string& getId() const { return id; }
    void park() const { std::cout << "Parked at spot " << id << "\n"; }
};

class ElectricSpot : public Spot {
public:
    explicit ElectricSpot(const std::string& id) : Spot(id) {}
    void startCharging() { std::cout << "Charging started at spot " << getId() << "\n"; }   // new behaviour, existing spots unaffected
};

int main() {
    Spot regular("A1");
    ElectricSpot electric("E1");
    std::vector<Spot*> spots = {&regular, &electric};
    for (Spot* spot : spots) {
        spot->park();
    }
    electric.startCharging();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Spot
{
    public string Id { get; private set; }

    public Spot(string id)
    {
        Id = id;
    }

    public void Park()
    {
        Console.WriteLine("Parked at spot " + Id);
    }
}

class ElectricSpot : Spot
{
    public ElectricSpot(string id) : base(id)
    {
    }

    public void StartCharging() { Console.WriteLine("Charging started at spot " + Id); }   // new behaviour, existing spots unaffected
}

class Program
{
    static void Main(string[] args)
    {
        Spot regular = new Spot("A1");
        ElectricSpot electric = new ElectricSpot("E1");
        List<Spot> spots = new List<Spot> { regular, electric };
        foreach (Spot spot in spots)
        {
            spot.Park();
        }
        electric.StartCharging();
    }
}
```

**go**

```go
package main

import "fmt"

type Spot struct {
	id string
}

func (s *Spot) Park() {
	fmt.Println("Parked at spot " + s.id)
}

type ElectricSpot struct {
	Spot
}

func (e *ElectricSpot) StartCharging() { fmt.Println("Charging started at spot " + e.id) } // new behaviour, existing spots unaffected

func main() {
	regular := &Spot{id: "A1"}
	electric := &ElectricSpot{Spot{id: "E1"}}
	spots := []*Spot{regular, &electric.Spot}
	for _, spot := range spots {
		spot.Park()
	}
	electric.StartCharging()
}
```

Because Spot was a clean base, a new kind of spot slots in as a subclass, and the parking logic that works with spots keeps working.

---

#### New Variation Follow Ups

A new variation is a different version of something you already have, like another pricing rule or payment method. If you used a Strategy, this is trivial.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Payment[] methods = { new CardPayment(), new CryptoPayment() };
        for (Payment method : methods) {
            method.pay(250.0);
        }
    }
}

interface Payment {
    void pay(double amount);
}

class CardPayment implements Payment {
    public void pay(double amount) { System.out.println("Paid " + amount + " by card"); }
}

class CryptoPayment implements Payment {
    public void pay(double amount) { System.out.println("Paid " + amount + " in crypto"); }   // just another strategy
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def pay(self, amount):
        pass


class CardPayment(Payment):
    def pay(self, amount):
        print(f"Paid {amount:.1f} by card")


class CryptoPayment(Payment):
    def pay(self, amount):      # just another strategy
        print(f"Paid {amount:.1f} in crypto")


def main():
    methods = [CardPayment(), CryptoPayment()]
    for method in methods:
        method.pay(250.0)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>
#include <vector>

class Payment {
public:
    virtual ~Payment() = default;
    virtual void pay(double amount) = 0;
};

class CardPayment : public Payment {
public:
    void pay(double amount) override { std::cout << "Paid " << std::fixed << std::setprecision(1) << amount << " by card\n"; }
};

class CryptoPayment : public Payment {
public:
    void pay(double amount) override { std::cout << "Paid " << std::fixed << std::setprecision(1) << amount << " in crypto\n"; }   // just another strategy
};

int main() {
    std::vector<std::unique_ptr<Payment>> methods;
    methods.push_back(std::make_unique<CardPayment>());
    methods.push_back(std::make_unique<CryptoPayment>());
    for (const auto& method : methods) {
        method->pay(250.0);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

interface IPayment
{
    void Pay(double amount);
}

class CardPayment : IPayment
{
    public void Pay(double amount) { Console.WriteLine("Paid " + amount.ToString("F1", CultureInfo.InvariantCulture) + " by card"); }
}

class CryptoPayment : IPayment
{
    public void Pay(double amount) { Console.WriteLine("Paid " + amount.ToString("F1", CultureInfo.InvariantCulture) + " in crypto"); }   // just another strategy
}

class Program
{
    static void Main(string[] args)
    {
        List<IPayment> methods = new List<IPayment> { new CardPayment(), new CryptoPayment() };
        foreach (IPayment method in methods)
        {
            method.Pay(250.0);
        }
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

type CardPayment struct{}

func (CardPayment) Pay(amount float64) { fmt.Printf("Paid %.1f by card\n", amount) }

type CryptoPayment struct{}

func (CryptoPayment) Pay(amount float64) { fmt.Printf("Paid %.1f in crypto\n", amount) } // just another strategy

func main() {
	methods := []Payment{CardPayment{}, CryptoPayment{}}
	for _, method := range methods {
		method.Pay(250.0)
	}
}
```

One new class implementing the existing interface, and you are done. This is exactly why choosing the Strategy pattern earlier pays off now.

---

## 4. Scale Follow Ups

Some follow ups push on scale, like handling many parking lots across a city. You do not need a full distributed system, just show your classes can be organised to grow.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<ParkingLot> lots = Arrays.asList(
            new ParkingLot("City Centre", new Location(0, 0)),
            new ParkingLot("Mall Road", new Location(5, 5)),
            new ParkingLot("Station", new Location(10, 2)));
        ParkingLotManager manager = new ParkingLotManager(lots);
        Location driver = new Location(6, 4);
        System.out.println("Managing " + lots.size() + " lots");
        System.out.println("Nearest lot to (6, 4): " + manager.nearest(driver).getName());
    }
}

class Location {
    private final int x;
    private final int y;

    Location(int x, int y) {
        this.x = x;
        this.y = y;
    }

    int distanceTo(Location other) {
        return Math.abs(x - other.x) + Math.abs(y - other.y);
    }
}

class ParkingLot {
    private final String name;
    private final Location location;

    ParkingLot(String name, Location location) {
        this.name = name;
        this.location = location;
    }

    String getName() {
        return name;
    }

    Location getLocation() {
        return location;
    }
}

class ParkingLotManager {
    private List<ParkingLot> lots;   // manage many lots

    ParkingLotManager(List<ParkingLot> lots) {
        this.lots = lots;
    }

    ParkingLot nearest(Location l) {
        ParkingLot best = lots.get(0);
        for (ParkingLot lot : lots) {
            if (lot.getLocation().distanceTo(l) < best.getLocation().distanceTo(l)) {
                best = lot;
            }
        }
        return best;
    }
}
```

**python**

```python
class Location:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def distance_to(self, other):
        return abs(self.x - other.x) + abs(self.y - other.y)


class ParkingLot:
    def __init__(self, name, location):
        self.name = name
        self.location = location


class ParkingLotManager:
    def __init__(self, lots):
        self.lots = lots            # manage many lots

    def nearest(self, location):
        best = self.lots[0]
        for lot in self.lots:
            if lot.location.distance_to(location) < best.location.distance_to(location):
                best = lot
        return best


def main():
    lots = [
        ParkingLot("City Centre", Location(0, 0)),
        ParkingLot("Mall Road", Location(5, 5)),
        ParkingLot("Station", Location(10, 2)),
    ]
    manager = ParkingLotManager(lots)
    driver = Location(6, 4)
    print(f"Managing {len(lots)} lots")
    print(f"Nearest lot to (6, 4): {manager.nearest(driver).name}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdlib>
#include <iostream>
#include <string>
#include <utility>
#include <vector>

class Location {
    int x;
    int y;
public:
    Location(int x, int y) : x(x), y(y) {}
    int distanceTo(const Location& other) const { return std::abs(x - other.x) + std::abs(y - other.y); }
};

class ParkingLot {
    std::string name;
    Location location;
public:
    ParkingLot(const std::string& name, const Location& location) : name(name), location(location) {}
    const std::string& getName() const { return name; }
    const Location& getLocation() const { return location; }
};

class ParkingLotManager {
    std::vector<ParkingLot> lots;   // manage many lots
public:
    explicit ParkingLotManager(std::vector<ParkingLot> lots) : lots(std::move(lots)) {}
    std::size_t size() const { return lots.size(); }
    ParkingLot& nearest(const Location& l) {
        ParkingLot* best = &lots[0];
        for (ParkingLot& lot : lots) {
            if (lot.getLocation().distanceTo(l) < best->getLocation().distanceTo(l)) {
                best = &lot;
            }
        }
        return *best;
    }
};

int main() {
    ParkingLotManager manager({
        ParkingLot("City Centre", Location(0, 0)),
        ParkingLot("Mall Road", Location(5, 5)),
        ParkingLot("Station", Location(10, 2))});
    Location driver(6, 4);
    std::cout << "Managing " << manager.size() << " lots\n";
    std::cout << "Nearest lot to (6, 4): " << manager.nearest(driver).getName() << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Location
{
    private readonly int x;
    private readonly int y;

    public Location(int x, int y)
    {
        this.x = x;
        this.y = y;
    }

    public int DistanceTo(Location other)
    {
        return Math.Abs(x - other.x) + Math.Abs(y - other.y);
    }
}

class ParkingLot
{
    public string Name { get; private set; }
    public Location Location { get; private set; }

    public ParkingLot(string name, Location location)
    {
        Name = name;
        Location = location;
    }
}

class ParkingLotManager
{
    private List<ParkingLot> lots;   // manage many lots

    public ParkingLotManager(List<ParkingLot> lots)
    {
        this.lots = lots;
    }

    public ParkingLot Nearest(Location l)
    {
        ParkingLot best = lots[0];
        foreach (ParkingLot lot in lots)
        {
            if (lot.Location.DistanceTo(l) < best.Location.DistanceTo(l))
            {
                best = lot;
            }
        }
        return best;
    }
}

class Program
{
    static void Main(string[] args)
    {
        List<ParkingLot> lots = new List<ParkingLot>
        {
            new ParkingLot("City Centre", new Location(0, 0)),
            new ParkingLot("Mall Road", new Location(5, 5)),
            new ParkingLot("Station", new Location(10, 2))
        };
        ParkingLotManager manager = new ParkingLotManager(lots);
        Location driver = new Location(6, 4);
        Console.WriteLine("Managing " + lots.Count + " lots");
        Console.WriteLine("Nearest lot to (6, 4): " + manager.Nearest(driver).Name);
    }
}
```

**go**

```go
package main

import "fmt"

type Location struct {
	x, y int
}

func abs(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

func (l Location) DistanceTo(other Location) int {
	return abs(l.x-other.x) + abs(l.y-other.y)
}

type ParkingLot struct {
	name     string
	location Location
}

type ParkingLotManager struct {
	lots []*ParkingLot // manage many lots
}

func (m *ParkingLotManager) Nearest(l Location) *ParkingLot {
	best := m.lots[0]
	for _, lot := range m.lots {
		if lot.location.DistanceTo(l) < best.location.DistanceTo(l) {
			best = lot
		}
	}
	return best
}

func main() {
	lots := []*ParkingLot{
		{name: "City Centre", location: Location{0, 0}},
		{name: "Mall Road", location: Location{5, 5}},
		{name: "Station", location: Location{10, 2}},
	}
	manager := &ParkingLotManager{lots: lots}
	driver := Location{6, 4}
	fmt.Printf("Managing %d lots\n", len(lots))
	fmt.Println("Nearest lot to (6, 4): " + manager.Nearest(driver).name)
}
```

Introduce a higher level class that manages the collection, and explain how responsibilities stay separated even as the system gets bigger.

---

#### Edge Case Follow Ups

Edge cases probe the unusual situations, like a lost ticket or a full lot. Handle them by deciding the rule and putting it in the right place.

- A lost ticket: charge a flat penalty, handled in the pricing service.
- A full lot: reject at the gate with a clear message.
- An invalid vehicle: refuse entry before issuing a ticket.

Edge cases show you think about the real world, not just the happy path. Naming a few before being asked is a strong move.

---

## 5. Tradeoff Probes

Sometimes the interviewer asks why you chose one design over another. They are not attacking, they want your reasoning.

Answer honestly with the tradeoff. "I used composition here instead of inheritance because the relationship is not a true is a, and composition stays more flexible if the requirements change."

> There is rarely one perfect answer in design. Showing you understand the tradeoff is worth more than defending a single choice.

---

#### Staying Calm Under Pressure

The follow up phase can feel like the interviewer is poking holes. They are, but with good intent. Here is a simple routine to stay composed.

1. Pause and restate the question in your own words.
2. Name the type of change it is, a new variation, a scale change, an edge case.
3. Explain where in your design it fits and why.
4. Make the change in code, or describe it clearly if time is short.

This routine turns any surprise into the same four calm steps, so you never freeze.

---

## 6. A Worked Follow Up Walkthrough

![An electric spot is added as a subclass of Spot](../images/handling-follow-up-questions/1782973104503-946879132.png)

Let us run a real one end to end on the parking lot.

> 🧪 **The follow up**
> 
> Interviewer: now the lot should support electric vehicles that need charging while parked. How does your design handle it?

**java**

```java
public class Main {
    public static void main(String[] args) {
        ElectricSpot spot = new ElectricSpot();
        System.out.println("Electric spot free: " + spot.isFree() + ", charging: " + spot.isCharging());
        spot.startCharging();
        System.out.println("Electric spot free: " + spot.isFree() + ", charging: " + spot.isCharging());
    }
}

class Spot {
    private boolean free = true;

    boolean isFree() {
        return free;
    }
}

// 1. name it: this is a new feature and a new spot variation
// 2. add a subclass, existing spots untouched
class ElectricSpot extends Spot {
    private boolean charging;
    void startCharging() { charging = true; }
    boolean isCharging() { return charging; }
}
// 3. the finder just needs to know electric vehicles want electric spots
```

**python**

```python
class Spot:
    def __init__(self):
        self.free = True


# 1. name it: this is a new feature and a new spot variation
# 2. add a subclass, existing spots untouched
class ElectricSpot(Spot):
    def __init__(self):
        super().__init__()
        self.charging = False

    def start_charging(self):
        self.charging = True
# 3. the finder just needs to know electric vehicles want electric spots


def text(flag):
    return "true" if flag else "false"


def main():
    spot = ElectricSpot()
    print(f"Electric spot free: {text(spot.free)}, charging: {text(spot.charging)}")
    spot.start_charging()
    print(f"Electric spot free: {text(spot.free)}, charging: {text(spot.charging)}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

class Spot {
    bool free = true;
public:
    virtual ~Spot() = default;
    bool isFree() const { return free; }
};

// 1. name it: this is a new feature and a new spot variation
// 2. add a subclass, existing spots untouched
class ElectricSpot : public Spot {
    bool charging = false;
public:
    void startCharging() { charging = true; }
    bool isCharging() const { return charging; }
};
// 3. the finder just needs to know electric vehicles want electric spots

int main() {
    ElectricSpot spot;
    std::cout << std::boolalpha;
    std::cout << "Electric spot free: " << spot.isFree() << ", charging: " << spot.isCharging() << "\n";
    spot.startCharging();
    std::cout << "Electric spot free: " << spot.isFree() << ", charging: " << spot.isCharging() << "\n";
    return 0;
}
```

**csharp**

```csharp
using System;

class Spot
{
    private bool free = true;

    public bool IsFree()
    {
        return free;
    }
}

// 1. name it: this is a new feature and a new spot variation
// 2. add a subclass, existing spots untouched
class ElectricSpot : Spot
{
    private bool charging;
    public void StartCharging() { charging = true; }
    public bool IsCharging() { return charging; }
}
// 3. the finder just needs to know electric vehicles want electric spots

class Program
{
    static string Text(bool flag)
    {
        return flag ? "true" : "false";
    }

    static void Main(string[] args)
    {
        ElectricSpot spot = new ElectricSpot();
        Console.WriteLine("Electric spot free: " + Text(spot.IsFree()) + ", charging: " + Text(spot.IsCharging()));
        spot.StartCharging();
        Console.WriteLine("Electric spot free: " + Text(spot.IsFree()) + ", charging: " + Text(spot.IsCharging()));
    }
}
```

**go**

```go
package main

import "fmt"

type Spot struct {
	free bool
}

func (s *Spot) IsFree() bool { return s.free }

// 1. name it: this is a new feature and a new spot variation
// 2. add a new type that embeds Spot, existing spots untouched
type ElectricSpot struct {
	Spot
	charging bool
}

func NewElectricSpot() *ElectricSpot {
	return &ElectricSpot{Spot: Spot{free: true}}
}

func (e *ElectricSpot) StartCharging() { e.charging = true }

func (e *ElectricSpot) IsCharging() bool { return e.charging }

// 3. the finder just needs to know electric vehicles want electric spots

func main() {
	spot := NewElectricSpot()
	fmt.Printf("Electric spot free: %t, charging: %t\n", spot.IsFree(), spot.IsCharging())
	spot.StartCharging()
	fmt.Printf("Electric spot free: %t, charging: %t\n", spot.IsFree(), spot.IsCharging())
}
```

You named the change, added one class, and explained the small tweak to spot finding. The rest of the design never moved. That is a clean extension, and it is exactly what earns the strong score.

---

## 7. When a Follow Up Breaks Your Design

Sometimes a follow up genuinely does not fit your current design. Do not panic or pretend. Recognising the weakness out loud is itself a strong signal.

Say what would need to change and why, then make the adjustment. "My current design assumed one gate. To support many, I would pull gate handling into its own class so the lot is not tied to a single entry."

> **Honesty scores**
> 
> Admitting a limitation and describing the fix shows maturity. Interviewers trust candidates who can see their own design clearly.

---

## 8. The First Ten Seconds of a Follow Up

![The calm four step routine for any follow up](../images/handling-follow-up-questions/1782972252415-488695827.png)

How you react in the first moments sets the tone. Do not blurt out code. Take a breath, restate the question, and name its type. This buys thinking time and shows composure.

> A short, calm pause to understand the question is far stronger than a fast, panicked answer that misses the point.

---

## 9. Anticipating Follow Ups While You Design

The best defence is a clean design built with change in mind. As you design the first version, quietly ask what the interviewer is likely to add, and keep those doors open.

- New types? Put them behind an interface so new classes slot in
- New rules? Isolate them in their own class or strategy
- More of something? Make sure a manager class could hold many

> **Design for the question you expect**
> 
> You cannot predict every follow up, but pricing rules, new item types, and scale are asked so often that leaving room for them is almost free.

---

## 10. A Second Walkthrough: Monthly Passes

Another common follow up on the parking lot: support monthly pass holders who park for free.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Ticket[] tickets = { new Ticket(4, false), new Ticket(4, true) };
        for (Ticket ticket : tickets) {
            PricingStrategy pricing = ticket.hasPass() ? new PassHolderPricing() : new HourlyPricing();
            System.out.println("Pass holder: " + ticket.hasPass() + ", price for 4 hours: " + pricing.price(ticket));
        }
    }
}

interface PricingStrategy {
    double price(Ticket t);
}

class Ticket {
    private final int hours;
    private final boolean pass;

    Ticket(int hours, boolean pass) {
        this.hours = hours;
        this.pass = pass;
    }

    int getHours() {
        return hours;
    }

    boolean hasPass() {
        return pass;
    }
}

class HourlyPricing implements PricingStrategy {
    public double price(Ticket t) { return t.getHours() * 10.0; }
}

// a pass is a new concept, and pricing already lives in a strategy
class PassHolderPricing implements PricingStrategy {
    public double price(Ticket t) { return 0; }   // free for pass holders
}
```

**python**

```python
from abc import ABC, abstractmethod


class Ticket:
    def __init__(self, hours, has_pass):
        self.hours = hours
        self.has_pass = has_pass


class PricingStrategy(ABC):
    @abstractmethod
    def price(self, ticket):
        pass


class HourlyPricing(PricingStrategy):
    def price(self, ticket):
        return ticket.hours * 10.0


# a pass is a new concept, and pricing already lives in a strategy
class PassHolderPricing(PricingStrategy):
    def price(self, ticket):
        return 0        # free for pass holders


def main():
    tickets = [Ticket(4, False), Ticket(4, True)]
    for ticket in tickets:
        pricing = PassHolderPricing() if ticket.has_pass else HourlyPricing()
        holder = "true" if ticket.has_pass else "false"
        print(f"Pass holder: {holder}, price for 4 hours: {pricing.price(ticket):.1f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>
#include <vector>

class Ticket {
    int hours;
    bool pass;
public:
    Ticket(int hours, bool pass) : hours(hours), pass(pass) {}
    int getHours() const { return hours; }
    bool hasPass() const { return pass; }
};

class PricingStrategy {
public:
    virtual ~PricingStrategy() = default;
    virtual double price(const Ticket& t) = 0;
};

class HourlyPricing : public PricingStrategy {
public:
    double price(const Ticket& t) override { return t.getHours() * 10.0; }
};

// a pass is a new concept, and pricing already lives in a strategy
class PassHolderPricing : public PricingStrategy {
public:
    double price(const Ticket& t) override { return 0; }   // free for pass holders
};

int main() {
    std::vector<Ticket> tickets = {Ticket(4, false), Ticket(4, true)};
    std::cout << std::boolalpha << std::fixed << std::setprecision(1);
    for (const Ticket& ticket : tickets) {
        std::unique_ptr<PricingStrategy> pricing;
        if (ticket.hasPass()) {
            pricing = std::make_unique<PassHolderPricing>();
        } else {
            pricing = std::make_unique<HourlyPricing>();
        }
        std::cout << "Pass holder: " << ticket.hasPass() << ", price for 4 hours: " << pricing->price(ticket) << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

interface IPricingStrategy
{
    double Price(Ticket t);
}

class Ticket
{
    public int Hours { get; private set; }
    public bool HasPass { get; private set; }

    public Ticket(int hours, bool hasPass)
    {
        Hours = hours;
        HasPass = hasPass;
    }
}

class HourlyPricing : IPricingStrategy
{
    public double Price(Ticket t) { return t.Hours * 10.0; }
}

// a pass is a new concept, and pricing already lives in a strategy
class PassHolderPricing : IPricingStrategy
{
    public double Price(Ticket t) { return 0; }   // free for pass holders
}

class Program
{
    static void Main(string[] args)
    {
        List<Ticket> tickets = new List<Ticket> { new Ticket(4, false), new Ticket(4, true) };
        foreach (Ticket ticket in tickets)
        {
            IPricingStrategy pricing;
            if (ticket.HasPass)
            {
                pricing = new PassHolderPricing();
            }
            else
            {
                pricing = new HourlyPricing();
            }
            string holder = ticket.HasPass ? "true" : "false";
            Console.WriteLine("Pass holder: " + holder + ", price for 4 hours: " + pricing.Price(ticket).ToString("F1", CultureInfo.InvariantCulture));
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct {
	hours   int
	hasPass bool
}

type PricingStrategy interface {
	Price(t *Ticket) float64
}

type HourlyPricing struct{}

func (HourlyPricing) Price(t *Ticket) float64 { return float64(t.hours) * 10.0 }

// a pass is a new concept, and pricing already lives in a strategy
type PassHolderPricing struct{}

func (PassHolderPricing) Price(t *Ticket) float64 { return 0 } // free for pass holders

func main() {
	tickets := []*Ticket{{hours: 4, hasPass: false}, {hours: 4, hasPass: true}}
	for _, ticket := range tickets {
		var pricing PricingStrategy
		if ticket.hasPass {
			pricing = PassHolderPricing{}
		} else {
			pricing = HourlyPricing{}
		}
		fmt.Printf("Pass holder: %t, price for 4 hours: %.1f\n", ticket.hasPass, pricing.Price(ticket))
	}
}
```

Because pricing was a strategy, a monthly pass becomes one new pricing class plus a check for whether the driver holds a pass. The core design barely moves.

---

## 11. Turning a Follow Up Into a Discussion

Strong candidates treat follow ups as a two way conversation, not a quiz. Offer a choice and its tradeoff, and invite the interviewer in.

For example: "I could handle this with a new subclass, or with a strategy. The strategy is more flexible if more variations are coming. Which direction do you expect this to grow?" This shows senior thinking.

---

## 12. Ending the Interview Strong

When the follow ups wind down, briefly summarise your design and how it handled the changes. A confident wrap up leaves a strong final impression.

- Recap the core classes and their responsibilities
- Note how the design absorbed each follow up cleanly
- Mention one improvement you would make with more time

> Finish by showing your design grew gracefully. That final image, of a clean design bending to new needs, is what the interviewer remembers.

---

## 13. Follow Ups Are a Good Sign

Remember that reaching the follow up phase usually means your core design was solid enough to build on. Interviewers extend designs they respect. Treat the questions as a sign you are doing well, not a warning that you are failing.

> A stream of follow ups is often the sound of an interview going right. Stay calm, stay curious, and keep extending.

---

## 14. Common Mistakes

**✅ Pros**

- Extend by adding new classes
- Narrate your reasoning out loud
- Stay calm and curious
- Admit tradeoffs and limits honestly

**❌ Cons**

- Rewriting your whole design in a panic
- Going silent while you think
- Getting defensive about your choices
- Pretending there is one perfect answer

---

## 15. Common Questions

**What if a follow up breaks my whole design?** - Stay calm and say so honestly, then describe how you would adjust. Recognising the weakness is itself a strong signal.

**Do I have to fully code every follow up?** - No. Often explaining clearly where the change fits and why is enough, especially when time is short.

**How do I prepare for follow ups?** - Design cleanly from the start. A design built on single responsibility and open closed almost always extends gracefully.

**What if I do not know the answer?** - Reason out loud toward a sensible one. You are judged on your thinking, not on having every answer ready.

---

## 16. Key Takeaways

- Follow ups test whether your design can grow and whether you stay calm.
- Label each follow up: new feature, new variation, scale, edge case, or tradeoff probe.
- Extend by adding classes, not by rewriting, thanks to a clean earlier design.
- Think out loud and use a steady four step routine for every question.
- Admit limits and tradeoffs honestly, it scores higher than defending a choice.

Handle follow ups with a clean, extendable design and a calm, spoken thought process, and you will finish the interview strong. That completes the full LLD interview approach, from the first clarifying question to the last extension.
