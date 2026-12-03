# Identifying Entities

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/identifying-entities

*Once you know what to build, the next question is the most important one in the whole design: what are the main things in this system? Those things become your classes, and finding them well is the foundation everything else rests on.*

![Topic overview: identifying-entities](../images/identifying-entities/1782974114534-771560469.png)

An **entity** is a core concept in the problem that has its own identity and its own data. In a parking lot, a Vehicle is an entity, a Ticket is an entity, a Spot is an entity. Each one is a noun you can point at.

Get the entities right and the design almost writes itself. Get them wrong, either too many or too few, and you will fight your own structure for the rest of the interview.

> **The goal of this step**
> 
> Turn the requirements into a clean list of the classes your system needs, each one focused and clearly named.

---

## 1. What Counts as an Entity

![A concept with data and identity is an entity, else a value](../images/identifying-entities/1782972210078-768444585.png)

An entity is usually something you can describe with data, and often with behaviour. It is a real concept in the problem, not a vague idea.

- It has its own identity, like a specific ticket or a specific user.
- It holds data, such as a number plate or a slot number.
- It often has behaviour, like a ticket working out its own duration.
- It maps to a noun you would use when explaining the system out loud.

If you can say "the system has many of these, each with its own details", you are almost certainly looking at an entity.

---

#### The Noun Technique

The simplest and most reliable trick in all of LLD: read the requirements and underline the **nouns**. Nouns are candidate entities, and verbs are candidate methods.

This works because a system is mostly made of things (nouns) that do actions (verbs). The things become classes, the actions become the methods on them.

> 🧪 **Nouns in a parking lot prompt**
> 
> A vehicle enters the parking lot through a gate, takes a ticket, parks in a slot on a level, and pays a fee on exit. Nouns: vehicle, parking lot, gate, ticket, slot, level, fee.

In one reading you already have a strong first draft of entities. You then trim, group, and refine that list.

---

## 2. A Worked Pass Over the Nouns

![Turning the nouns into entities, Fee is only a value](../images/identifying-entities/1782972212351-715714776.png)

Let us take those parking lot nouns and decide what each becomes.

| Noun | Becomes | Why |
|---|---|---|
| Vehicle | Entity | Has a plate and a type, many exist |
| Ticket | Entity | Has identity and an entry time |
| Slot | Entity | Has a number and a free or busy state |
| Level | Entity | Groups many slots |
| Fee | Value | Just an amount, no identity of its own |
| Gate | Entity | Has behaviour, issues and scans tickets |

Notice that not every noun becomes a full entity. Fee is just a number, so it is a value, not a class with identity. This judgement is exactly what the interviewer wants to see.

---

#### Core vs Supporting Entities

Not all entities are equally important. Separate the few central ones from the many small helpers, and design the core first.

| Kind | Role | Example in a parking lot |
|---|---|---|
| Core | The heart of the system | ParkingLot, Slot, Ticket, Vehicle |
| Supporting | Helpers around the core | Gate, Payment, PricingRule |

> **Design order**
> 
> Get the core entities solid first. Supporting entities can be added once the backbone is clear, and it keeps you from drowning in detail early.

---

## 3. Entity vs Value Object

![Identity important means entity, otherwise value object](../images/identifying-entities/1782972213990-493468053.png)

This distinction quietly separates strong candidates from the rest. Some concepts have identity, others are just values.

#### An entity has identity

A User is an entity. Two users with the same name are still different people. Identity means it matters which specific one you are talking about.

#### A value object is defined by its value

A Money amount of one hundred rupees is a value. One hundred rupees is one hundred rupees, it does not matter which one. Colours, dates, and coordinates are usually values.

**javascript**

```javascript
class User {           // entity: identity matters
    private String id;
    private String name;
}

class Money {           // value object: defined by its amount
    private long amount;
    private String currency;
}
```

**python**

```python
class User:   # entity: identity matters
    def __init__(self, user_id, name):
        self._id = user_id
        self._name = name

    def get_id(self):
        return self._id


class Money:   # value object: defined by its amount
    def __init__(self, amount, currency):
        self._amount = amount
        self._currency = currency

    def equals_value(self, other):
        return self._amount == other._amount and self._currency == other._currency


def main():
    alice = User("U-1", "Alice")
    bob = User("U-2", "Alice")   # same name, different identity

    price1 = Money(10000, "INR")
    price2 = Money(10000, "INR")   # same value, considered equal

    print(f"Alice id: {alice.get_id()}, Bob id: {bob.get_id()} (different identities, same name)")
    print(f"price1 equals price2 by value: {str(price1.equals_value(price2)).lower()}")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User alice = new User("U-1", "Alice");
        User bob = new User("U-2", "Alice");   // same name, different identity

        Money price1 = new Money(10000, "INR");
        Money price2 = new Money(10000, "INR");   // same value, considered equal

        System.out.println("Alice id: " + alice.getId() + ", Bob id: " + bob.getId() + " (different identities, same name)");
        System.out.println("price1 equals price2 by value: " + price1.equalsValue(price2));
    }
}

class User {           // entity: identity matters
    private String id;
    private String name;

    User(String id, String name) {
        this.id = id;
        this.name = name;
    }

    String getId() {
        return id;
    }
}

class Money {           // value object: defined by its amount
    private long amount;
    private String currency;

    Money(long amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    boolean equalsValue(Money other) {
        return amount == other.amount && currency.equals(other.currency);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class User {   // entity: identity matters
private:
    std::string id;
    std::string name;

public:
    User(std::string id, std::string name) : id(id), name(name) {}

    std::string getId() const { return id; }
};

class Money {   // value object: defined by its amount
private:
    long amount;
    std::string currency;

public:
    Money(long amount, std::string currency) : amount(amount), currency(currency) {}

    bool equalsValue(const Money& other) const {
        return amount == other.amount && currency == other.currency;
    }
};

int main() {
    User alice("U-1", "Alice");
    User bob("U-2", "Alice");   // same name, different identity

    Money price1(10000, "INR");
    Money price2(10000, "INR");   // same value, considered equal

    std::cout << std::boolalpha;
    std::cout << "Alice id: " << alice.getId() << ", Bob id: " << bob.getId() << " (different identities, same name)" << std::endl;
    std::cout << "price1 equals price2 by value: " << price1.equalsValue(price2) << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

class User
{
    private string id;
    private string name;

    public User(string id, string name)
    {
        this.id = id;
        this.name = name;
    }

    public string GetId()
    {
        return id;
    }
}

class Money
{
    private long amount;
    private string currency;

    public Money(long amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public bool EqualsValue(Money other)
    {
        return amount == other.amount && currency == other.currency;
    }
}

class Program
{
    static void Main(string[] args)
    {
        User alice = new User("U-1", "Alice");
        User bob = new User("U-2", "Alice");

        Money price1 = new Money(10000, "INR");
        Money price2 = new Money(10000, "INR");

        Console.WriteLine("Alice id: " + alice.GetId() + ", Bob id: " + bob.GetId() + " (different identities, same name)");
        Console.WriteLine("price1 equals price2 by value: " + price1.EqualsValue(price2).ToString().ToLower());
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	id   string
	name string
}

func NewUser(id string, name string) *User {
	return &User{id: id, name: name}
}

func (u *User) GetId() string {
	return u.id
}

type Money struct {
	amount   int64
	currency string
}

func NewMoney(amount int64, currency string) *Money {
	return &Money{amount: amount, currency: currency}
}

func (m *Money) EqualsValue(other *Money) bool {
	return m.amount == other.amount && m.currency == other.currency
}

func main() {
	alice := NewUser("U-1", "Alice")
	bob := NewUser("U-2", "Alice")

	price1 := NewMoney(10000, "INR")
	price2 := NewMoney(10000, "INR")

	fmt.Println("Alice id: " + alice.GetId() + ", Bob id: " + bob.GetId() + " (different identities, same name)")
	fmt.Printf("price1 equals price2 by value: %v\n", price1.EqualsValue(price2))
}
```

> Ask: if two of these have the same data, are they the same thing? If yes, it is a value. If no, it is an entity with identity.

---

#### Giving Entities Attributes

Once you have an entity, ask what data it holds. These become its fields. Keep them focused on what the entity truly owns.

**javascript**

```javascript
class Vehicle {
    private String numberPlate;
    private VehicleType type;   // car, bike, truck
}

class Slot {
    private int slotNumber;
    private boolean isFree;
    private VehicleType allowedType;
}
```

**python**

```python
from enum import Enum


class VehicleType(Enum):
    BIKE = "BIKE"
    CAR = "CAR"
    TRUCK = "TRUCK"


class Vehicle:
    def __init__(self, number_plate, vehicle_type):
        self._number_plate = number_plate
        self._type = vehicle_type   # car, bike, truck

    def get_number_plate(self):
        return self._number_plate

    def get_type(self):
        return self._type


class Slot:
    def __init__(self, slot_number, allowed_type):
        self._slot_number = slot_number
        self._is_free = True
        self._allowed_type = allowed_type

    def get_slot_number(self):
        return self._slot_number

    def get_is_free(self):
        return self._is_free

    def get_allowed_type(self):
        return self._allowed_type


def main():
    vehicle = Vehicle("KA-01-HH-1234", VehicleType.CAR)
    slot = Slot(12, VehicleType.CAR)

    print(f"Vehicle plate: {vehicle.get_number_plate()}, type: {vehicle.get_type().value}")
    print(f"Slot {slot.get_slot_number()} allowed type: {slot.get_allowed_type().value}, free: {str(slot.get_is_free()).lower()}")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle vehicle = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Slot slot = new Slot(12, VehicleType.CAR);

        System.out.println("Vehicle plate: " + vehicle.getNumberPlate() + ", type: " + vehicle.getType());
        System.out.println("Slot " + slot.getSlotNumber() + " allowed type: " + slot.getAllowedType() + ", free: " + slot.getIsFree());
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle {
    private String numberPlate;
    private VehicleType type;   // car, bike, truck

    Vehicle(String numberPlate, VehicleType type) {
        this.numberPlate = numberPlate;
        this.type = type;
    }

    String getNumberPlate() { return numberPlate; }
    VehicleType getType() { return type; }
}

class Slot {
    private int slotNumber;
    private boolean isFree;
    private VehicleType allowedType;

    Slot(int slotNumber, VehicleType allowedType) {
        this.slotNumber = slotNumber;
        this.allowedType = allowedType;
        this.isFree = true;
    }

    int getSlotNumber() { return slotNumber; }
    boolean getIsFree() { return isFree; }
    VehicleType getAllowedType() { return allowedType; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

enum class VehicleType { BIKE, CAR, TRUCK };

std::string vehicleTypeToString(VehicleType type) {
    switch (type) {
        case VehicleType::BIKE: return "BIKE";
        case VehicleType::CAR: return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "UNKNOWN";
}

class Vehicle {
private:
    std::string numberPlate;
    VehicleType type;   // car, bike, truck

public:
    Vehicle(std::string numberPlate, VehicleType type) : numberPlate(numberPlate), type(type) {}

    std::string getNumberPlate() const { return numberPlate; }
    VehicleType getType() const { return type; }
};

class Slot {
private:
    int slotNumber;
    bool isFree;
    VehicleType allowedType;

public:
    Slot(int slotNumber, VehicleType allowedType) : slotNumber(slotNumber), isFree(true), allowedType(allowedType) {}

    int getSlotNumber() const { return slotNumber; }
    bool getIsFree() const { return isFree; }
    VehicleType getAllowedType() const { return allowedType; }
};

int main() {
    std::cout << std::boolalpha;
    Vehicle vehicle("KA-01-HH-1234", VehicleType::CAR);
    Slot slot(12, VehicleType::CAR);

    std::cout << "Vehicle plate: " << vehicle.getNumberPlate() << ", type: " << vehicleTypeToString(vehicle.getType()) << std::endl;
    std::cout << "Slot " << slot.getSlotNumber() << " allowed type: " << vehicleTypeToString(slot.getAllowedType()) << ", free: " << slot.getIsFree() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle
{
    private string numberPlate;
    private VehicleType type;

    public Vehicle(string numberPlate, VehicleType type)
    {
        this.numberPlate = numberPlate;
        this.type = type;
    }

    public string GetNumberPlate() { return numberPlate; }
    public VehicleType GetVehicleType() { return type; }
}

class Slot
{
    private int slotNumber;
    private bool isFree;
    private VehicleType allowedType;

    public Slot(int slotNumber, VehicleType allowedType)
    {
        this.slotNumber = slotNumber;
        this.allowedType = allowedType;
        this.isFree = true;
    }

    public int GetSlotNumber() { return slotNumber; }
    public bool GetIsFree() { return isFree; }
    public VehicleType GetAllowedType() { return allowedType; }
}

class Program
{
    static void Main(string[] args)
    {
        Vehicle vehicle = new Vehicle("KA-01-HH-1234", VehicleType.CAR);
        Slot slot = new Slot(12, VehicleType.CAR);

        Console.WriteLine("Vehicle plate: " + vehicle.GetNumberPlate() + ", type: " + vehicle.GetVehicleType());
        Console.WriteLine("Slot " + slot.GetSlotNumber() + " allowed type: " + slot.GetAllowedType() + ", free: " + slot.GetIsFree().ToString().ToLower());
    }
}
```

**go**

```go
package main

import "fmt"

type VehicleType int

const (
	BIKE VehicleType = iota
	CAR
	TRUCK
)

func (t VehicleType) String() string {
	switch t {
	case BIKE:
		return "BIKE"
	case CAR:
		return "CAR"
	case TRUCK:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type Vehicle struct {
	numberPlate string
	vehicleType VehicleType
}

func NewVehicle(numberPlate string, vehicleType VehicleType) *Vehicle {
	return &Vehicle{numberPlate: numberPlate, vehicleType: vehicleType}
}

func (v *Vehicle) GetNumberPlate() string { return v.numberPlate }

func (v *Vehicle) GetType() VehicleType { return v.vehicleType }

type Slot struct {
	slotNumber  int
	isFree      bool
	allowedType VehicleType
}

func NewSlot(slotNumber int, allowedType VehicleType) *Slot {
	return &Slot{slotNumber: slotNumber, isFree: true, allowedType: allowedType}
}

func (s *Slot) GetSlotNumber() int { return s.slotNumber }

func (s *Slot) GetIsFree() bool { return s.isFree }

func (s *Slot) GetAllowedType() VehicleType { return s.allowedType }

func main() {
	vehicle := NewVehicle("KA-01-HH-1234", CAR)
	slot := NewSlot(12, CAR)

	fmt.Printf("Vehicle plate: %s, type: %v\n", vehicle.GetNumberPlate(), vehicle.GetType())
	fmt.Printf("Slot %d allowed type: %v, free: %v\n", slot.GetSlotNumber(), slot.GetAllowedType(), slot.GetIsFree())
}
```

Notice each entity holds only its own data. The Slot does not know about payments, and the Vehicle does not know about gates. That separation is the whole goal.

---

## 4. Giving Entities Behaviour

Entities are not just bags of data. They often own the behaviour that acts on their own data. This keeps logic close to where it belongs.

**javascript**

```javascript
class Ticket {
    private long entryTime;

    public long durationInHours() {
        long now = System.currentTimeMillis();
        return (now - entryTime) / (1000 * 60 * 60);
    }
}
```

**python**

```python
import time


class Ticket:
    def __init__(self, entry_time):
        self._entry_time = entry_time

    def duration_in_hours(self):
        now = int(time.time() * 1000)
        return (now - self._entry_time) // (1000 * 60 * 60)


def main():
    two_hours_ago = int(time.time() * 1000) - (2 * 60 * 60 * 1000)
    ticket = Ticket(two_hours_ago)

    print(f"Ticket has been active for about {ticket.duration_in_hours()} hour(s)")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        long twoHoursAgo = System.currentTimeMillis() - (2L * 60 * 60 * 1000);
        Ticket ticket = new Ticket(twoHoursAgo);

        System.out.println("Ticket has been active for about " + ticket.durationInHours() + " hour(s)");
    }
}

class Ticket {
    private long entryTime;

    Ticket(long entryTime) {
        this.entryTime = entryTime;
    }

    public long durationInHours() {
        long now = System.currentTimeMillis();
        return (now - entryTime) / (1000 * 60 * 60);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <chrono>

class Ticket {
private:
    long long entryTime;   // epoch milliseconds

public:
    Ticket(long long entryTime) : entryTime(entryTime) {}

    long long durationInHours() const {
        long long now = std::chrono::duration_cast<std::chrono::milliseconds>(
            std::chrono::system_clock::now().time_since_epoch()).count();
        return (now - entryTime) / (1000 * 60 * 60);
    }
};

int main() {
    long long now = std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::system_clock::now().time_since_epoch()).count();
    long long twoHoursAgo = now - (2LL * 60 * 60 * 1000);

    Ticket ticket(twoHoursAgo);
    std::cout << "Ticket has been active for about " << ticket.durationInHours() << " hour(s)" << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

class Ticket
{
    private long entryTime;

    public Ticket(long entryTime)
    {
        this.entryTime = entryTime;
    }

    public long DurationInHours()
    {
        long now = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
        return (now - entryTime) / (1000 * 60 * 60);
    }
}

class Program
{
    static void Main(string[] args)
    {
        long twoHoursAgo = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() - (2L * 60 * 60 * 1000);
        Ticket ticket = new Ticket(twoHoursAgo);

        Console.WriteLine("Ticket has been active for about " + ticket.DurationInHours() + " hour(s)");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

func currentTimeMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

type Ticket struct {
	entryTime int64
}

func NewTicket(entryTime int64) *Ticket {
	return &Ticket{entryTime: entryTime}
}

func (t *Ticket) DurationInHours() int64 {
	now := currentTimeMillis()
	return (now - t.entryTime) / (1000 * 60 * 60)
}

func main() {
	twoHoursAgo := currentTimeMillis() - (2 * 60 * 60 * 1000)
	ticket := NewTicket(twoHoursAgo)

	fmt.Printf("Ticket has been active for about %d hour(s)\n", ticket.DurationInHours())
}
```

> **A useful rule**
> 
> If a method mostly uses one entity data, it usually belongs on that entity. A ticket knowing its own duration is more natural than a service reaching into the ticket to compute it.

---

## 5. Enums for Fixed Sets

When an attribute can only be one of a small fixed set of values, an enum is cleaner than loose text. It prevents typos and makes the options explicit.

**javascript**

```javascript
enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle {
    private VehicleType type;   // can only be one of the three
}
```

**python**

```python
from enum import Enum


class VehicleType(Enum):
    BIKE = "BIKE"
    CAR = "CAR"
    TRUCK = "TRUCK"


class Vehicle:
    def __init__(self, vehicle_type):
        self._type = vehicle_type   # can only be one of the three

    def get_type(self):
        return self._type


if __name__ == "__main__":
    bike = Vehicle(VehicleType.BIKE)
    truck = Vehicle(VehicleType.TRUCK)

    print(f"First vehicle type: {bike.get_type().value}")
    print(f"Second vehicle type: {truck.get_type().value}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Vehicle bike = new Vehicle(VehicleType.BIKE);
        Vehicle truck = new Vehicle(VehicleType.TRUCK);

        System.out.println("First vehicle type: " + bike.getType());
        System.out.println("Second vehicle type: " + truck.getType());
    }
}

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle {
    private VehicleType type;   // can only be one of the three

    Vehicle(VehicleType type) {
        this.type = type;
    }

    VehicleType getType() {
        return type;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

enum class VehicleType { BIKE, CAR, TRUCK };

std::string vehicleTypeToString(VehicleType type) {
    switch (type) {
        case VehicleType::BIKE: return "BIKE";
        case VehicleType::CAR: return "CAR";
        case VehicleType::TRUCK: return "TRUCK";
    }
    return "UNKNOWN";
}

class Vehicle {
private:
    VehicleType type;   // can only be one of the three

public:
    Vehicle(VehicleType type) : type(type) {}

    VehicleType getType() const { return type; }
};

int main() {
    Vehicle bike(VehicleType::BIKE);
    Vehicle truck(VehicleType::TRUCK);

    std::cout << "First vehicle type: " << vehicleTypeToString(bike.getType()) << std::endl;
    std::cout << "Second vehicle type: " << vehicleTypeToString(truck.getType()) << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

enum VehicleType { BIKE, CAR, TRUCK }

class Vehicle
{
    private VehicleType type;

    public Vehicle(VehicleType type)
    {
        this.type = type;
    }

    public VehicleType GetVehicleType()
    {
        return type;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Vehicle bike = new Vehicle(VehicleType.BIKE);
        Vehicle truck = new Vehicle(VehicleType.TRUCK);

        Console.WriteLine("First vehicle type: " + bike.GetVehicleType());
        Console.WriteLine("Second vehicle type: " + truck.GetVehicleType());
    }
}
```

**go**

```go
package main

import "fmt"

type VehicleType int

const (
	BIKE VehicleType = iota
	CAR
	TRUCK
)

func (t VehicleType) String() string {
	switch t {
	case BIKE:
		return "BIKE"
	case CAR:
		return "CAR"
	case TRUCK:
		return "TRUCK"
	}
	return "UNKNOWN"
}

type Vehicle struct {
	vehicleType VehicleType
}

func NewVehicle(vehicleType VehicleType) *Vehicle {
	return &Vehicle{vehicleType: vehicleType}
}

func (v *Vehicle) GetType() VehicleType {
	return v.vehicleType
}

func main() {
	bike := NewVehicle(BIKE)
	truck := NewVehicle(TRUCK)

	fmt.Printf("First vehicle type: %v\n", bike.GetType())
	fmt.Printf("Second vehicle type: %v\n", truck.GetType())
}
```

Enums are a small touch that make a design feel professional, and they stop bugs where someone passes "car" one place and "Car" another.

---

## 6. Do Not Over Model

A common beginner mistake is inventing too many entities, creating a class for every tiny concept. This clutters the design and wastes precious time.

> If a concept has no data and no behaviour of its own, it probably does not need to be a class yet.

Start with the entities you clearly need for the agreed scope. You can always introduce more when a real need appears during the design.

---

## 7. Do Not Under Model Either

The opposite mistake is just as harmful: missing an entity and cramming its data into another class. This creates a bloated class doing several jobs.

> 🧪 **A missed entity**
> 
> If you store pricing rules as loose fields inside ParkingLot, that class now handles parking and pricing. Pulling pricing out into its own PricingRule entity keeps both clean.

When one class starts collecting unrelated fields, that is a sign a hidden entity is waiting to be pulled out.

---

## 8. Naming Entities Well

An entity name should be a clear, singular noun that anyone on the team would understand. Good names make the whole design readable.

- Use singular nouns: Ticket, not Tickets.
- Be specific: ParkingSlot beats a vague Item.
- Match the language of the domain, the words the users actually use.
- Avoid technical noise like Manager or Data unless it truly means that.

---

## 9. A Second Example: A Library System

To prove the technique is universal, apply it to a different prompt: design a library.

> 🧪 **Library nouns**
> 
> A member borrows a book copy from the library, and a librarian records the loan with a due date. Nouns: Member, Book, BookCopy, Library, Librarian, Loan.

Notice a subtle but important entity: Book versus BookCopy. A Book is the title, while a BookCopy is one physical copy on the shelf. Spotting that difference is exactly the skill this step builds.

---

## 10. From Entities to Classes

![Library entities as a class diagram](../images/identifying-entities/1782974127355-295654410.png)

Once your entity list is solid, turning it into class skeletons is quick. Each entity becomes a class with its fields and a few methods.

**javascript**

```javascript
class Member { String id; String name; List<Loan> loans; }
class Book { String isbn; String title; }
class BookCopy { String copyId; Book book; boolean available; }
class Loan { BookCopy copy; Member member; long dueDate; }
```

**python**

```python
import time


class Member:
    def __init__(self, member_id, name):
        self.id = member_id
        self.name = name
        self.loans = []


class Book:
    def __init__(self, isbn, title):
        self.isbn = isbn
        self.title = title


class BookCopy:
    def __init__(self, copy_id, book):
        self.copy_id = copy_id
        self.book = book
        self.available = True


class Loan:
    def __init__(self, copy, member, due_date):
        self.copy = copy
        self.member = member
        self.due_date = due_date


def main():
    book = Book("978-0132350884", "Clean Code")
    copy = BookCopy("C-1", book)
    member = Member("M-1", "Priya")

    copy.available = False
    due_date = int(time.time() * 1000) + 14 * 24 * 60 * 60 * 1000
    loan = Loan(copy, member, due_date)
    member.loans.append(loan)

    print(f"{member.name} borrowed \"{loan.copy.book.title}\" (copy {loan.copy.copy_id})")
    print(f"Copy available: {str(copy.available).lower()}")
    print(f"{member.name} has {len(member.loans)} active loan(s)")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Book book = new Book("978-0132350884", "Clean Code");
        BookCopy copy = new BookCopy("C-1", book);
        Member member = new Member("M-1", "Priya");

        copy.available = false;
        Loan loan = new Loan(copy, member, System.currentTimeMillis() + 14L * 24 * 60 * 60 * 1000);
        member.loans.add(loan);

        System.out.println(member.name + " borrowed \"" + loan.copy.book.title + "\" (copy " + loan.copy.copyId + ")");
        System.out.println("Copy available: " + copy.available);
        System.out.println(member.name + " has " + member.loans.size() + " active loan(s)");
    }
}

class Member {
    String id;
    String name;
    List<Loan> loans = new ArrayList<>();

    Member(String id, String name) {
        this.id = id;
        this.name = name;
    }
}

class Book {
    String isbn;
    String title;

    Book(String isbn, String title) {
        this.isbn = isbn;
        this.title = title;
    }
}

class BookCopy {
    String copyId;
    Book book;
    boolean available = true;

    BookCopy(String copyId, Book book) {
        this.copyId = copyId;
        this.book = book;
    }
}

class Loan {
    BookCopy copy;
    Member member;
    long dueDate;

    Loan(BookCopy copy, Member member, long dueDate) {
        this.copy = copy;
        this.member = member;
        this.dueDate = dueDate;
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Loan;

class Member {
public:
    std::string id;
    std::string name;
    std::vector<std::shared_ptr<Loan>> loans;
    Member(std::string id, std::string name) : id(id), name(name) {}
};

class Book {
public:
    std::string isbn;
    std::string title;
    Book(std::string isbn, std::string title) : isbn(isbn), title(title) {}
};

class BookCopy {
public:
    std::string copyId;
    std::shared_ptr<Book> book;
    bool available;
    BookCopy(std::string copyId, std::shared_ptr<Book> book) : copyId(copyId), book(book), available(true) {}
};

class Loan {
public:
    std::shared_ptr<BookCopy> copy;
    std::shared_ptr<Member> member;
    long long dueDate;
    Loan(std::shared_ptr<BookCopy> copy, std::shared_ptr<Member> member, long long dueDate)
        : copy(copy), member(member), dueDate(dueDate) {}
};

int main() {
    auto book = std::make_shared<Book>("978-0132350884", "Clean Code");
    auto copy = std::make_shared<BookCopy>("C-1", book);
    auto member = std::make_shared<Member>("M-1", "Priya");

    copy->available = false;
    long long now = std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::system_clock::now().time_since_epoch()).count();
    auto loan = std::make_shared<Loan>(copy, member, now + 14LL * 24 * 60 * 60 * 1000);
    member->loans.push_back(loan);

    std::cout << std::boolalpha;
    std::cout << member->name << " borrowed \"" << loan->copy->book->title << "\" (copy " << loan->copy->copyId << ")" << std::endl;
    std::cout << "Copy available: " << copy->available << std::endl;
    std::cout << member->name << " has " << member->loans.size() << " active loan(s)" << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Member
{
    public string Id;
    public string Name;
    public List<Loan> Loans = new List<Loan>();

    public Member(string id, string name)
    {
        Id = id;
        Name = name;
    }
}

class Book
{
    public string Isbn;
    public string Title;

    public Book(string isbn, string title)
    {
        Isbn = isbn;
        Title = title;
    }
}

class BookCopy
{
    public string CopyId;
    public Book Book;
    public bool Available = true;

    public BookCopy(string copyId, Book book)
    {
        CopyId = copyId;
        Book = book;
    }
}

class Loan
{
    public BookCopy Copy;
    public Member Member;
    public long DueDate;

    public Loan(BookCopy copy, Member member, long dueDate)
    {
        Copy = copy;
        Member = member;
        DueDate = dueDate;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Book book = new Book("978-0132350884", "Clean Code");
        BookCopy copy = new BookCopy("C-1", book);
        Member member = new Member("M-1", "Priya");

        copy.Available = false;
        Loan loan = new Loan(copy, member, DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() + 14L * 24 * 60 * 60 * 1000);
        member.Loans.Add(loan);

        Console.WriteLine(member.Name + " borrowed \"" + loan.Copy.Book.Title + "\" (copy " + loan.Copy.CopyId + ")");
        Console.WriteLine("Copy available: " + copy.Available.ToString().ToLower());
        Console.WriteLine(member.Name + " has " + member.Loans.Count + " active loan(s)");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type Member struct {
	id    string
	name  string
	loans []*Loan
}

func NewMember(id string, name string) *Member {
	return &Member{id: id, name: name, loans: []*Loan{}}
}

type Book struct {
	isbn  string
	title string
}

func NewBook(isbn string, title string) *Book {
	return &Book{isbn: isbn, title: title}
}

type BookCopy struct {
	copyId    string
	book      *Book
	available bool
}

func NewBookCopy(copyId string, book *Book) *BookCopy {
	return &BookCopy{copyId: copyId, book: book, available: true}
}

type Loan struct {
	copy    *BookCopy
	member  *Member
	dueDate int64
}

func NewLoan(copy *BookCopy, member *Member, dueDate int64) *Loan {
	return &Loan{copy: copy, member: member, dueDate: dueDate}
}

func main() {
	book := NewBook("978-0132350884", "Clean Code")
	copy := NewBookCopy("C-1", book)
	member := NewMember("M-1", "Priya")

	copy.available = false
	now := time.Now().UnixNano() / int64(time.Millisecond)
	loan := NewLoan(copy, member, now+14*24*60*60*1000)
	member.loans = append(member.loans, loan)

	fmt.Printf("%s borrowed \"%s\" (copy %s)\n", member.name, loan.copy.book.title, loan.copy.copyId)
	fmt.Printf("Copy available: %v\n", copy.available)
	fmt.Printf("%s has %d active loan(s)\n", member.name, len(member.loans))
}
```

With clear entities, the classes fall out naturally, and you are ready to connect them in the relationships step.

---

## 11. Attributes vs Behaviour

For each entity, decide what it knows (its data) and what it does (its behaviour). Data becomes fields, behaviour becomes methods, and keeping them on the right entity is what makes a design clean.

> 🧪 **Ticket, split correctly**
> 
> Knows: entry time, the vehicle, the slot. Does: work out its own duration. It does not know about pricing rules, because those change for different reasons.

When behaviour naturally acts on one entity data, put it on that entity. This keeps logic close to the data it uses and avoids anaemic classes that are just bags of fields.

---

## 12. Turning Verbs Into Methods

If nouns give you entities, verbs give you methods. Read the requirements again and underline the actions.

**java**

```java
// "a vehicle parks", "a ticket is issued", "a fee is calculated"
// park(vehicle), issueTicket(vehicle), calculateFee(ticket)
```

Each verb becomes a method on whichever entity or service owns that action. This pairing of nouns to classes and verbs to methods is the quiet engine of object oriented design.

---

## 13. A Third Example: Food Delivery

One more pass, on a food delivery app, to make the technique automatic.

> 🧪 **Food delivery nouns**
> 
> A customer places an order containing items from a restaurant, and a delivery agent delivers it. Entities: Customer, Order, OrderItem, Restaurant, MenuItem, DeliveryAgent.

Notice Order versus OrderItem, and MenuItem versus OrderItem. Spotting that a menu item and an ordered item are different concepts is exactly the modelling skill interviewers reward.

---

## 14. Common Mistakes

**✅ Pros**

- Underline the nouns first
- Focus on core entities early
- Give each entity only its own data
- Use enums for fixed value sets
- Tell entities apart from values

**❌ Cons**

- Inventing a class for everything
- Cramming unrelated data into one entity
- Modelling features out of scope
- Loose text where an enum fits
- Ignoring identity versus plain values

---

## 15. Common Questions

**How do I know if something should be a class?** - Ask whether it has its own data or behaviour. If yes, it is likely a class. If it is just a label, it may be an enum or a simple value.

**What is the difference between an entity and a value object?** - An entity has identity and can change over time, like a User. A value object is defined only by its values, like a Money amount, and needs no identity.

**How many entities should a design have?** - Only as many as the scope needs. A tidy small design beats a sprawling one. Start with the core and extend later.

**What if I miss an entity?** - You will notice when one class starts holding unrelated data or doing several jobs. That is your cue to pull a hidden entity out.

---

## 16. Key Takeaways

- Entities are the core things in the system, and they become your classes.
- Find them by underlining the nouns in the requirements.
- Separate core entities from supporting ones, and design the core first.
- Tell entities with identity apart from plain value objects.
- Give each entity only its own data and behaviour.
- Do not over model with too many classes, or under model by cramming.

With your entities identified, you have the building blocks. The next step is to connect them, working out how these classes relate to one another.
