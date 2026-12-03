# Object-Oriented Design Interview

*Low Level Design Interview Practice › OOD Interview Guide*

Difficulty: **N/A** · Asked: **High** · Companies: Google, Amazon, Microsoft, Meta

Source: https://algorithmxlr8.io/lld-problems/object-oriented-design-interview

## Content

## 1. What Is an OOD Interview?

**An object oriented design interview hands you a vague, real world thing, a parking lot, a vending machine, an ATM, and asks you to turn it into clean, working classes.** There is no single correct answer and no hidden algorithm. You are judged on how you think, structure, and communicate.

![](../images/object-oriented-design-interview/1783110400367-776938909.png)

The journey is always the same shape: **understand the problem, find the objects hiding in it, connect them with the right relationships, apply a pattern where it genuinely fits, and write code that a teammate could extend tomorrow.** Every topic in this course trains one part of that journey.

> OOD interviews do not test whether you know the answer. They test whether you can design one.

---

## 2. How It Differs From Other Interviews

**Candidates often prepare for the wrong round, so know exactly what this one is.** The three technical interview types reward different skills.

![](../images/object-oriented-design-interview/1783110402227-519802826.png)

- **DSA round:** one correct, efficient algorithm; the code is small and the answer is checkable
- **OOD round:** a set of classes with clear responsibilities; the answer is a design that survives change
- **System design round:** servers, databases, and queues at scale; boxes and arrows, little code

**OOD sits in the middle:** more code than system design, more structure than DSA. It is the round that most closely mirrors day to day software engineering, which is exactly why companies love it for mid and senior levels.

---

## 3. What Interviewers Actually Evaluate

**The rubric behind the interview is remarkably consistent across companies.** Five signals decide the outcome.

![](../images/object-oriented-design-interview/1783110403961-969168512.png)

- **Requirement clarification:** did you scope the problem before designing, or dive in blind?
- **Object modelling:** do your classes map to real concepts, each with one responsibility?
- **Pattern judgement:** did you apply a pattern because it fits, and can you say why?
- **Code quality:** is the code you write clean, compiling in your head, and honest about what is stubbed?
- **Edge cases and communication:** did you name the failure paths out loud before being asked?

> An unjustified pattern name is a red flag. A justified simple design is a green one.

---

## 4. The Four Pillars You Must Own

**Everything in OOD stands on four fundamentals.** You will not be asked to define them, you will be watched using them.

![](../images/object-oriented-design-interview/1783110405943-452769406.png)

### 4.1 Encapsulation

**Data hides behind methods that guard it.** A ParkingSpot does not expose an occupied flag for anyone to flip; it offers tryOccupy() which enforces the rules.

**java**

```java
public class Main {
    public static void main(String[] args) {
        ParkingSpot spot = new ParkingSpot();
        System.out.println(spot.tryOccupy());
        System.out.println(spot.tryOccupy());
    }
}

class ParkingSpot {
    private boolean occupied;                 // hidden state

    public synchronized boolean tryOccupy() { // the only door in
        if (occupied) return false;
        occupied = true;
        return true;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <mutex>

class ParkingSpot {
public:
    bool tryOccupy() {                          // the only door in
        std::lock_guard<std::mutex> lock(mutex_);
        if (occupied_) return false;
        occupied_ = true;
        return true;
    }

private:
    bool occupied_ = false;                     // hidden state
    std::mutex mutex_;
};

int main() {
    ParkingSpot spot;
    std::cout << std::boolalpha;
    std::cout << spot.tryOccupy() << "\n";      // true
    std::cout << spot.tryOccupy() << "\n";      // false
    return 0;
}

```

**python**

```python
import threading


class ParkingSpot:
    def __init__(self):
        self._occupied = False              # hidden state
        self._lock = threading.Lock()

    def try_occupy(self) -> bool:           # the only door in
        with self._lock:
            if self._occupied:
                return False
            self._occupied = True
            return True


if __name__ == "__main__":
    spot = ParkingSpot()
    print(str(spot.try_occupy()).lower())  # true
    print(str(spot.try_occupy()).lower())  # false

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ParkingSpot spot = new ParkingSpot();
        Console.WriteLine(spot.TryOccupy().ToString().ToLower());
        Console.WriteLine(spot.TryOccupy().ToString().ToLower());
    }
}

class ParkingSpot
{
    private bool occupied;
    private readonly object sync = new object();

    public bool TryOccupy()
    {
        lock (sync)
        {
            if (occupied) return false;
            occupied = true;
            return true;
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type ParkingSpot struct {
	occupied bool
	mu       sync.Mutex
}

func (p *ParkingSpot) TryOccupy() bool {
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.occupied {
		return false
	}
	p.occupied = true
	return true
}

func main() {
	spot := &ParkingSpot{}
	fmt.Println(spot.TryOccupy())
	fmt.Println(spot.TryOccupy())
}

```

### 4.2 Abstraction

**Callers see what a thing does, never how.** The vending machine calls pay(amount) and has no idea whether cash was counted or a card gateway was called.

### 4.3 Inheritance

**Shared behaviour lives once in a base type.** Bike, Car, and Truck extend Vehicle so the parking flow handles all three through one reference. Use it for true is a relationships only.

### 4.4 Polymorphism

**One call, many behaviours.** machine.state.selectItem() does something completely different in IdleState and HasMoneyState, and the machine never needs to check which is which. This single idea powers the State and Strategy patterns.

---

## 5. Relationships Between Objects

**Interviewers listen for whether you know who owns whom.** Four relationships cover everything, and choosing the right one is a scored moment.

![](../images/object-oriented-design-interview/1783110408148-278556204.png)

- **Composition:** strong ownership, lifecycles tied. A ParkingFloor cannot exist without its ParkingLot
- **Aggregation:** holds but does not own. A shelf holds an Item, but the item definition outlives the shelf
- **Association:** uses without holding. The ATM calls BankService but owns nothing inside it
- **Inheritance:** is a kind of. A Car is a Vehicle, so it flows through every Vehicle code path

**The quick test:** if the owner dies, does the part die too? Yes means composition. Does it merely hold a reference? Aggregation. Does it just call it? Association.

---

## 6. Interfaces vs Abstract Classes

**This is one of the most common follow up questions, so have the answer ready.** Both define contracts, but they solve different problems.

- **Interface:** a pure capability with no state. Use it when unrelated classes must answer the same calls, like State or PaymentStrategy
- **Abstract class:** a partial implementation with shared fields. Use it when children share real code and data, like NoteHandler holding the note count and the chain link

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentStrategy cash = new CashPayment();
        System.out.println(cash.pay(500));

        CashNoteHandler handler = new CashNoteHandler(2);
        System.out.println(handler.dispense(100));
        System.out.println(handler.dispense(100));
        System.out.println(handler.dispense(100));
    }
}

// capability: any class can promise this, no shared state
interface PaymentStrategy {
    boolean pay(int amount);
}

// shared skeleton: children inherit fields and the chain logic
abstract class NoteHandler {
    protected int count;                 // shared state lives here
    protected NoteHandler next;
    public abstract boolean dispense(int amount);
}

class CashNoteHandler extends NoteHandler {
    public CashNoteHandler(int count) {
        this.count = count;
    }

    @Override
    public boolean dispense(int amount) {
        if (count <= 0) return next != null && next.dispense(amount);
        count--;
        return true;
    }
}

class CashPayment implements PaymentStrategy {
    @Override
    public boolean pay(int amount) {
        return true;
    }
}

```

**cpp**

```cpp
#include <iostream>

// capability: any class can promise this, no shared state
struct PaymentStrategy {
    virtual bool pay(int amount) = 0;
    virtual ~PaymentStrategy() = default;
};

// shared skeleton: children inherit fields and the chain logic
class NoteHandler {
public:
    virtual bool dispense(int amount) = 0;
    virtual ~NoteHandler() = default;

protected:
    int count = 0;                          // shared state lives here
    NoteHandler* next = nullptr;
};

class CashNoteHandler : public NoteHandler {
public:
    explicit CashNoteHandler(int c) { count = c; }
    bool dispense(int amount) override {
        if (count <= 0) return next != nullptr && next->dispense(amount);
        count--;
        return true;
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int amount) override { return true; }
};

int main() {
    std::cout << std::boolalpha;
    CashPayment cash;
    std::cout << cash.pay(500) << "\n";

    CashNoteHandler handler(2);
    std::cout << handler.dispense(100) << "\n"; // true
    std::cout << handler.dispense(100) << "\n"; // true
    std::cout << handler.dispense(100) << "\n"; // false
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod
from typing import Protocol, Optional


# capability: any class can promise this, no shared state
class PaymentStrategy(Protocol):
    def pay(self, amount: int) -> bool: ...


# shared skeleton: children inherit fields and the chain logic
class NoteHandler(ABC):
    def __init__(self):
        self.count = 0                       # shared state lives here
        self.next: Optional["NoteHandler"] = None

    @abstractmethod
    def dispense(self, amount: int) -> bool: ...


class CashNoteHandler(NoteHandler):
    def __init__(self, count: int):
        super().__init__()
        self.count = count

    def dispense(self, amount: int) -> bool:
        if self.count <= 0:
            return self.next is not None and self.next.dispense(amount)
        self.count -= 1
        return True


class CashPayment:
    def pay(self, amount: int) -> bool:
        return True


if __name__ == "__main__":
    cash: PaymentStrategy = CashPayment()
    print(str(cash.pay(500)).lower())

    handler = CashNoteHandler(2)
    print(str(handler.dispense(100)).lower())  # true
    print(str(handler.dispense(100)).lower())  # true
    print(str(handler.dispense(100)).lower())  # false, out of notes and no next

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentStrategy cash = new CashPayment();
        Console.WriteLine(cash.Pay(500).ToString().ToLower());

        CashNoteHandler handler = new CashNoteHandler(2);
        Console.WriteLine(handler.Dispense(100).ToString().ToLower());
        Console.WriteLine(handler.Dispense(100).ToString().ToLower());
        Console.WriteLine(handler.Dispense(100).ToString().ToLower());
    }
}

interface PaymentStrategy
{
    bool Pay(int amount);
}

abstract class NoteHandler
{
    protected int count;
    protected NoteHandler next;
    public abstract bool Dispense(int amount);
}

class CashNoteHandler : NoteHandler
{
    public CashNoteHandler(int count)
    {
        this.count = count;
    }

    public override bool Dispense(int amount)
    {
        if (count <= 0) return next != null && next.Dispense(amount);
        count--;
        return true;
    }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amount)
    {
        return true;
    }
}

```

**go**

```go
package main

import "fmt"

type PaymentStrategy interface {
	Pay(amount int) bool
}

type NoteHandler interface {
	Dispense(amount int) bool
}

type BaseNoteHandler struct {
	count int
	next  NoteHandler
}

type CashNoteHandler struct {
	BaseNoteHandler
}

func NewCashNoteHandler(count int) *CashNoteHandler {
	return &CashNoteHandler{BaseNoteHandler{count: count}}
}

func (h *CashNoteHandler) Dispense(amount int) bool {
	if h.count <= 0 {
		return h.next != nil && h.next.Dispense(amount)
	}
	h.count--
	return true
}

type CashPayment struct{}

func (c CashPayment) Pay(amount int) bool {
	return true
}

func main() {
	var cash PaymentStrategy = CashPayment{}
	fmt.Println(cash.Pay(500))

	handler := NewCashNoteHandler(2)
	fmt.Println(handler.Dispense(100))
	fmt.Println(handler.Dispense(100))
	fmt.Println(handler.Dispense(100))
}

```

> Interface for a contract, abstract class for a shared skeleton. Say that sentence and the follow up is done.

---

## 7. SOLID: The Principles That Score

**SOLID is not theory in this round, it is the checklist your design is graded against.** Learn to name the principle at the moment you apply it.

![](../images/object-oriented-design-interview/1783110409906-95794698.png)

- **Single Responsibility:** each class has one reason to change; the dispenser moves cash and nothing else
- **Open Closed:** new behaviour arrives as new classes; a new payment method touches zero existing files
- **Liskov Substitution:** any subtype drops in cleanly; every ATMState works wherever a State is expected
- **Interface Segregation:** many small interfaces beat one fat one; State has four methods, not forty
- **Dependency Inversion:** depend on abstractions; the ATM holds a BankService interface, never a concrete bank

**The habit worth building:** when you make a choice in the interview, attach the principle. "I am keeping pricing behind an interface so the lot is closed against pricing changes" scores twice, once for the design and once for the reasoning.

---

## 8. The Patterns You Will Actually Use

**Five patterns cover almost every classic OOD problem.** Learn these deeply instead of memorising twenty superficially.

![](../images/object-oriented-design-interview/1783110411501-472711581.png)

- **State:** behaviour changes by mode. The vending machine and the ATM session are the textbook cases
- **Strategy:** a swappable policy behind an interface. Parking pricing, spot allocation, payment methods
- **Factory:** centralised construction of a family. Creating the right Vehicle subclass from a type code
- **Observer:** many listeners react to events. Displays, receipt printers, telemetry
- **Chain of Responsibility:** a request cascades through handlers. ATM note cassettes splitting an amount

**Singleton deserves one honest sentence:** it appears in every book, but in interviews prefer saying "one instance managed by dependency injection", because singletons complicate testing and the interviewer knows it.

---

## 9. The Classic Problems and Their Shapes

**Most OOD questions are one of a dozen classics, and each has a known shape.** Recognising the shape in the first minute is half the interview.

![](../images/object-oriented-design-interview/1783110413101-821715439.png)

- **Parking Lot:** entities plus swappable policies, with one atomic contention point per spot
- **Vending Machine:** the State pattern, money handling, and inventory
- **ATM:** State for the session plus Chain of Responsibility for notes, with a strict money ordering
- **Chess or Snake and Ladder:** a board, piece inheritance, and a rules engine validating moves
- **Splitwise:** balances as a graph and split strategies per expense type
- **Elevator:** State plus a scheduling strategy deciding which car answers a call

This course walks each classic with the full template: requirements, entities, UML, patterns with justification, sequence diagrams, working Java, concurrency, and the follow ups interviewers actually ask.

---

## 10. Mistakes That Fail Candidates

**The same handful of mistakes sink most attempts.** Every one of them is avoidable with awareness.

- **Diving into code in the first minute:** skipping clarification is the loudest red flag there is
- **The god class:** one Machine class doing inventory, money, and state in five hundred lines
- **Pattern name dropping:** announcing Factory and Observer with no problem that needs them
- **Boolean flag state machines:** hasMoney and itemSelected flags instead of state classes
- **Ignoring failure paths:** designing only the happy path until the interviewer forces the issue
- **Silent typing:** writing code without narrating intent, leaving the interviewer nothing to score

> The interviewer can only give you points for what they hear. Think out loud, always.

---

## 11. How to Prepare With This Course

**Preparation is a path, not a pile.** Follow it in order and each stage compounds the last.

![](../images/object-oriented-design-interview/1783110414699-326901313.png)

1. **Learn the framework first:** the next guide gives you a repeatable seven step method for any problem
2. **Study the classics deeply:** Parking Lot, Vending Machine, and ATM teach the shapes everything else reuses
3. **Practise out loud with a timer:** forty five minutes, whiteboard or editor, narrating every decision
4. **Mock interviews:** a friend or a mirror; the speaking muscle is trained, not assumed

**Start with the next topic, Framework for the OOD Interview.** It turns everything above into a step by step script you can run under pressure.
