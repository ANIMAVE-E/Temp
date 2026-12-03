# Vending Machine

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **Medium** · Companies: Apple, Google, Samsung

Source: https://algorithmxlr8.io/lld-problems/vending-machine

## Content

## 1. Problem Statement

Design a **vending machine** that sells snacks and drinks. A user inserts money, selects a product by its shelf code, and the machine dispenses the product along with the correct change. An operator can restock products and refill the coin float.The system is a self contained physical machine driven by software. Its behaviour depends heavily on what has already happened: before money is inserted, selecting an item must do nothing; after money is inserted, the same button press starts a purchase. Modelling that changing behaviour cleanly is the core of this problem, and it is the classic showcase for the **State design pattern**.- **Users:** buyers who insert money and buy items, and operators who service the machine
- **Scope:** one machine, in memory, with cash payments and an extensible payment abstraction
- **Goal:** clean object oriented design that an interviewer can read top to bottom

The vending machine is not about snacks. It is about behaviour that changes with state.

---

## 2. Functional Requirements

These are the behaviours the machine must support for buyers and operators.

![](../images/vending-machine/1783108316821-643794624.png)

- Accept money as coins and notes, one denomination at a time, and show a running balance
- Let the user select a product by a shelf code such as A1
- **Validate the selection:** the item exists, is in stock, the balance covers the price, and exact change is possible
- Dispense the selected product
- Return the correct change after a successful purchase
- Allow the user to cancel at any point before dispensing and receive a full refund
- Reject invalid actions with a clear reason instead of failing silently
- **Operator:** restock shelves, refill the coin float, and collect accumulated cash

---

## 3. Non-Functional Requirements

![](../images/vending-machine/1783108319238-804602413.png)

### 3.1 Scalability

A single machine serves one buyer at a time, so raw throughput is not the concern. The design should still scale in catalogue size: hundreds of shelves must not slow selection down, which pushes us toward constant time lookups.

### 3.2 Extensibility

New payment methods, new denominations, new product types, and new machine modes must be added by writing new classes, not by editing existing, tested ones.

### 3.3 Maintainability

Each class should have one responsibility and be small enough to read in a minute. State specific behaviour must live in state classes, never in scattered if statements.

### 3.4 Performance

Every user action should complete in constant time. Selection is an O(1) map lookup and change making is bounded by the fixed number of denominations.

### 3.5 Thread Safety

The check and decrement on a shelf must be atomic so two concurrent requests can never both win the last unit. Money movements must never be lost or double counted.

---

## 4. Clarifying Questions

**Before designing, confirm scope with the interviewer.** Good questions here prevent building the wrong machine.

- **Payment methods:** cash only, or should the design anticipate cards and wallets?
- **Change:** must the machine guarantee exact change, and what happens when it cannot?
- **Cancellation:** can the user cancel after selecting but before the item drops?
- **Inventory:** is it one item per shelf code, or can a shelf hold mixed products?
- **Concurrency:** is this a single keypad machine, or can multiple sessions run at once?
- **Persistence:** is in memory state acceptable, or must transactions survive a restart?
- **Operator features:** are restocking and cash collection in scope?

State the answers you assume out loud. In this design we assume cash first with a payment abstraction, exact change guaranteed before sale, cancel allowed until dispensing, one item type per shelf, a single session, in memory state, and operator features in scope.

---

## 5. Assumptions & Constraints

- All money is handled in cents as integers, never floating point, so totals are exact
- Each shelf code maps to exactly one product with a fixed price
- The machine holds a limited float of each denomination for change
- One purchase happens at a time from a single keypad session
- If exact change cannot be returned, the sale is refused before dispensing
- State is in memory; persistence is discussed in the database section as an extension
- Denominations are the standard currency set, so greedy change making is optimal

> Constraints are not limitations, they are decisions that keep the design honest and the interview scoped.

---

## 6. Core Entities

**Underline the nouns in the requirements and the core entities appear.** Each one becomes a class with a single responsibility.

![](../images/vending-machine/1783108321585-257102985.png)

- **VendingMachine**: the context that owns the balance, the current state, and coordinates everything
- **State**: an interface with one implementation per machine mode, IdleState, HasMoneyState, DispenseState
- **Item**: a product with a code, a name, and a price in cents
- **ItemShelf**: one slot holding a quantity of a single item
- **Inventory**: the map of shelf codes to shelves
- **Coin**: an enum of accepted denominations, each carrying its value in cents
- **ChangeDispenser**: tracks the coin float and makes change
- **PaymentStrategy**: an interface for how money is collected, cash today, card tomorrow

Notice what is deliberately absent: there is no Display or Logger entity in the core. Presentation concerns attach from outside through events, keeping the core model pure.

---

## 7. Relationships Between Entities

Naming the relationship types shows the interviewer you know the difference between owning, holding, and pointing at another object.

![](../images/vending-machine/1783108323274-378734461.png)

### 7.1 Composition (strong ownership, lifecycles tied)

- VendingMachine composes Inventory and ChangeDispenser: they are created with the machine and die with it
- **Inventory composes its ItemShelf objects:** a shelf has no meaning outside its inventory

### 7.2 Aggregation (weak ownership, independent lifecycles)

- **ItemShelf aggregates an Item:** the product definition exists independently and could be shared by shelves
- **VendingMachine aggregates a PaymentStrategy:** strategies are created outside and swapped freely

### 7.3 Association (uses, without owning)

- VendingMachine holds a reference to its current State and delegates every action to it
- States call back into the machine to read balance, reach the inventory, and switch states

### 7.4 Inheritance and realisation

- IdleState, HasMoneyState, and DispenseState implement the State interface
- CashPayment and CardPayment implement the PaymentStrategy interface

---

## 8. UML Class Diagram

The class diagram below captures the whole design in one view: the machine composes inventory and change handling, delegates behaviour to the State hierarchy, and holds a swappable payment strategy.

![](../images/vending-machine/1783108535566-908076131.png)

Reading guide: solid diamond arrows are composition, open diamonds are aggregation, dashed triangle arrows are interface realisation, and the plain arrow from VendingMachine to State is the delegation that powers the State pattern.

### 8.1 What to say while drawing this

Start from VendingMachine, then say: the machine never contains behaviour branching, it forwards every call to its current State. Then sketch the three states, the inventory chain, and finish with the strategy interface for payments.

---

## 9. Design Patterns Used

The parts below take this one piece at a time, beginning with **State Pattern (the backbone)**.

### 9.1 State Pattern (the backbone)

**Why needed:** the same user action means different things depending on what has already happened. Pressing A1 while idle must be rejected; pressing A1 after inserting money starts a purchase.

**Why it is the best choice:** the alternative is boolean flags checked in every method, which grows combinatorially and hides the legal transitions. With State, each mode is one small class and the transition graph is explicit.

**What it solves:** it eliminates scattered conditionals, makes illegal actions impossible to forget, and turns adding a new mode into adding one class.

![](../images/vending-machine/1783106289389-212558213.png)

### 9.2 Strategy Pattern (payments)

**Why needed:** cash is only the first payment method. Cards, wallets, and QR payments will come.

**Why it is the best choice:** payment is a swappable algorithm chosen per transaction, which is exactly what Strategy models. Inheritance on the machine would freeze one payment type into the hierarchy.

**What it solves:** new payment types are new classes; the machine and states never change, honouring the Open Closed Principle.

### 9.3 Singleton (used with care)

**Why needed:** one physical machine maps naturally to one machine object, and hardware access must not be duplicated.

**Why acceptable here:** a lazily initialised, thread safe singleton is fine for the demo, but flag the tradeoff: singletons complicate testing, so in production prefer dependency injection with a single instance.

### 9.4 Observer (display and telemetry, optional)

**Why needed:** screens, receipt printers, and monitoring all react to machine events. **What it solves:** the states publish events without knowing who listens, keeping presentation out of the core.

> Name a pattern only with its justification. State because behaviour changes by mode, Strategy because payment is a swappable algorithm.

---

## 10. Class Design

For each class: its single responsibility, its attributes, and its methods.

### 10.1 VendingMachine

- **Responsibility:** own the transaction context and delegate every action to the current state
- **Attributes:** state, inventory, changeDispenser, balance in cents, selectedCode
- **Methods:** insertMoney(coin), selectItem(code), dispense(), refund(), setState(state), plus operator methods restock and refillCoins

### 10.2 State implementations

- **IdleState responsibility:** accept the first money and move to HasMoney; reject everything else
- **HasMoneyState responsibility:** accumulate money, validate selections, allow refund
- **DispenseState responsibility:** release the item, return change, reset to Idle
- **Attributes:** none, states are stateless and reusable; all data lives on the machine

### 10.3 Item

- **Responsibility:** immutable product definition
- **Attributes:** code, name, priceInCents
- **Methods:** getters only, no behaviour

### 10.4 ItemShelf

- **Responsibility:** guard the stock count of one product
- **Attributes:** code, item, quantity
- **Methods:** isAvailable(), tryDispense() which atomically checks and decrements, addStock(count)

### 10.5 Inventory

- **Responsibility:** constant time lookup from shelf code to shelf
- **Attributes:** a HashMap of code to ItemShelf
- **Methods:** addShelf(code, item, qty), getShelf(code)

### 10.6 ChangeDispenser

- **Responsibility:** track the coin float and make exact change
- **Attributes:** a Map of Coin to count
- **Methods:** add(coin, count), canMakeChange(amount), makeChange(amount)

### 10.7 Coin enum and PaymentStrategy

- **Coin:** PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500), each holding its value
- **PaymentStrategy:** pay(amount) returning success; CashPayment and CardPayment implement it

---

## 11. Interface Design

Two interfaces carry the whole design, and both exist for the same reason: the machine must depend on a stable abstraction while the concrete behaviour varies.

![](../images/vending-machine/1783108324800-155342821.png)

**java**

```java
public class Main {
    public static void main(String[] args) {
        VendingMachine machine = new VendingMachine();
        State state = new PrintingState();
        state.insertMoney(machine, Coin.QUARTER);
        state.selectItem(machine, "A1");
        state.dispense(machine);
        state.refund(machine);

        PaymentStrategy payment = new CashPayment();
        System.out.println("Paid 125: " + (payment.pay(125) ? "yes" : "no"));
    }
}

interface State {
    void insertMoney(VendingMachine machine, Coin coin);
    void selectItem(VendingMachine machine, String code);
    void dispense(VendingMachine machine);
    void refund(VendingMachine machine);
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;
    Coin(int value) { this.value = value; }
}

class VendingMachine {
}

class PrintingState implements State {
    public void insertMoney(VendingMachine machine, Coin coin) {
        System.out.println("insertMoney " + coin + " worth " + coin.value);
    }
    public void selectItem(VendingMachine machine, String code) {
        System.out.println("selectItem " + code);
    }
    public void dispense(VendingMachine machine) {
        System.out.println("dispense");
    }
    public void refund(VendingMachine machine) {
        System.out.println("refund");
    }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

enum class Coin : int;   // full definition shown in a later block
class VendingMachine;    // full definition shown in a later block

struct State {
    virtual void insertMoney(VendingMachine& machine, Coin coin) = 0;
    virtual void selectItem(VendingMachine& machine, const std::string& code) = 0;
    virtual void dispense(VendingMachine& machine) = 0;
    virtual void refund(VendingMachine& machine) = 0;
    virtual ~State() = default;
};

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

enum class Coin : int { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

class VendingMachine {
};

class PrintingState : public State {
public:
    void insertMoney(VendingMachine&, Coin coin) override {
        std::cout << "insertMoney " << coinName(coin) << " worth " << static_cast<int>(coin) << "\n";
    }
    void selectItem(VendingMachine&, const std::string& code) override {
        std::cout << "selectItem " << code << "\n";
    }
    void dispense(VendingMachine&) override {
        std::cout << "dispense\n";
    }
    void refund(VendingMachine&) override {
        std::cout << "refund\n";
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int) override { return true; }
};

int main() {
    VendingMachine machine;
    PrintingState printing;
    State& state = printing;
    state.insertMoney(machine, Coin::QUARTER);
    state.selectItem(machine, "A1");
    state.dispense(machine);
    state.refund(machine);

    CashPayment cash;
    PaymentStrategy& payment = cash;
    std::cout << "Paid 125: " << (payment.pay(125) ? "yes" : "no") << "\n";
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod
from enum import Enum


class State(ABC):
    @abstractmethod
    def insert_money(self, machine: "VendingMachine", coin: "Coin") -> None: ...
    @abstractmethod
    def select_item(self, machine: "VendingMachine", code: str) -> None: ...
    @abstractmethod
    def dispense(self, machine: "VendingMachine") -> None: ...
    @abstractmethod
    def refund(self, machine: "VendingMachine") -> None: ...


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool: ...


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class VendingMachine:
    pass


class PrintingState(State):
    def insert_money(self, machine: VendingMachine, coin: Coin) -> None:
        print(f"insertMoney {coin.name} worth {coin.value}")

    def select_item(self, machine: VendingMachine, code: str) -> None:
        print(f"selectItem {code}")

    def dispense(self, machine: VendingMachine) -> None:
        print("dispense")

    def refund(self, machine: VendingMachine) -> None:
        print("refund")


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool:
        return True


def main() -> None:
    machine = VendingMachine()
    state: State = PrintingState()
    state.insert_money(machine, Coin.QUARTER)
    state.select_item(machine, "A1")
    state.dispense(machine)
    state.refund(machine)

    payment: PaymentStrategy = CashPayment()
    print(f"Paid 125: {'yes' if payment.pay(125) else 'no'}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        VendingMachine machine = new VendingMachine();
        State state = new PrintingState();
        state.InsertMoney(machine, Coin.QUARTER);
        state.SelectItem(machine, "A1");
        state.Dispense(machine);
        state.Refund(machine);

        PaymentStrategy payment = new CashPayment();
        Console.WriteLine("Paid 125: " + (payment.Pay(125) ? "yes" : "no"));
    }
}

interface State
{
    void InsertMoney(VendingMachine machine, Coin coin);
    void SelectItem(VendingMachine machine, string code);
    void Dispense(VendingMachine machine);
    void Refund(VendingMachine machine);
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

class VendingMachine
{
}

class PrintingState : State
{
    public void InsertMoney(VendingMachine machine, Coin coin)
    {
        Console.WriteLine("insertMoney " + coin + " worth " + (int)coin);
    }

    public void SelectItem(VendingMachine machine, string code)
    {
        Console.WriteLine("selectItem " + code);
    }

    public void Dispense(VendingMachine machine)
    {
        Console.WriteLine("dispense");
    }

    public void Refund(VendingMachine machine)
    {
        Console.WriteLine("refund");
    }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(int amountInCents) { return true; }
}

```

**go**

```go
package main

import "fmt"

type State interface {
	InsertMoney(machine *VendingMachine, coin Coin)
	SelectItem(machine *VendingMachine, code string)
	Dispense(machine *VendingMachine)
	Refund(machine *VendingMachine)
}

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

type VendingMachine struct{}

type PrintingState struct{}

func (PrintingState) InsertMoney(machine *VendingMachine, coin Coin) {
	fmt.Printf("insertMoney %s worth %d\n", coin, coin.Value())
}

func (PrintingState) SelectItem(machine *VendingMachine, code string) {
	fmt.Println("selectItem " + code)
}

func (PrintingState) Dispense(machine *VendingMachine) {
	fmt.Println("dispense")
}

func (PrintingState) Refund(machine *VendingMachine) {
	fmt.Println("refund")
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true }

func yesNo(ok bool) string {
	if ok {
		return "yes"
	}
	return "no"
}

func main() {
	machine := &VendingMachine{}
	var state State = PrintingState{}
	state.InsertMoney(machine, Quarter)
	state.SelectItem(machine, "A1")
	state.Dispense(machine)
	state.Refund(machine)

	var payment PaymentStrategy = CashPayment{}
	fmt.Println("Paid 125: " + yesNo(payment.Pay(125)))
}

```

**Why State is an interface:** the machine must be able to hold any mode through one type. Every state answers the same four actions, even when the answer is a rejection, so no caller ever needs to know which mode is active.

**Why PaymentStrategy is an interface:** the machine needs money collected, not a particular way of collecting it. Depending on the abstraction inverts the dependency and lets payment tech evolve independently.

> Program to an interface, not an implementation. The machine talks to State and PaymentStrategy, never to a concrete class.

---

## 12. Sequence Diagrams

The parts below take this one piece at a time, beginning with **Happy path: a successful purchase**.

### 12.1 Happy path: a successful purchase

![](../images/vending-machine/1783106290977-310252410.png)

The user inserts two coins, selects A1, and the HasMoney state validates against the inventory and the change dispenser before switching to Dispense. Dispense releases the item, returns change, and resets to Idle.

### 12.2 Failure path: insufficient balance and refund

![](../images/vending-machine/1783106292516-358215706.png)

With only 25 cents in, the selection is rejected with a clear exception and the state does not change. The user cancels, the machine refunds the full balance and returns to Idle. Money is never lost on a failure.

### 12.3 Cancel and refund

**Cancelling is always safe.** Whatever has been inserted is returned in full through the change dispenser, the machine resets, and the state returns to Idle.

![](../images/vending-machine/1783108326328-413961671.png)

---

## 13. Important Workflows

![](../images/vending-machine/1783106294392-230262897.png)

### 13.1 Happy path, step by step

1. Machine is Idle; user inserts a coin; balance becomes visible and state moves to HasMoney
2. User inserts more coins; balance accumulates in HasMoney
3. User selects a code; the state checks the shelf exists, has stock, the balance covers the price, and change is possible
4. All checks pass; the machine records the selection and moves to Dispense
5. Dispense releases one unit from the shelf, computes change as balance minus price, and pays it out
6. The machine resets balance and selection and returns to Idle

### 13.2 Failure scenarios

- **Insufficient balance:** selection throws, state stays HasMoney, user may add money or refund
- **Out of stock:** selection throws, state stays HasMoney, other codes remain selectable
- **Cannot make change:** selection is refused before dispensing, protecting the customer
- **Cancel mid transaction:** refund returns the full balance and resets to Idle
- **Illegal action:** the current state rejects it with a message, no crash, no corruption

---

## 14. Public APIs / Methods

The buyer facing surface is four methods, all delegated to the current state, plus operator methods.

![](../images/vending-machine/1783108328102-699457286.png)

**java**

```java
import java.util.EnumMap;
import java.util.Map;
import java.util.TreeMap;

public class Main {
    public static void main(String[] args) {
        VendingMachineApi machine = new SimpleVendingMachine();
        machine.restock("A1", 2);
        machine.refillCoins(Coin.QUARTER, 10);

        machine.insertMoney(Coin.ONE);
        machine.insertMoney(Coin.QUARTER);
        machine.insertMoney(Coin.QUARTER);
        machine.selectItem("A1");
        machine.dispense();

        machine.insertMoney(Coin.ONE);
        machine.refund();

        System.out.println("Cash collected: " + machine.collectCash());
    }
}

interface VendingMachineApi {
    // buyer facing
    public void insertMoney(Coin coin);      // add a denomination to the balance
    public void selectItem(String code);     // validate and lock in a product
    public void dispense();                  // release item and return change
    public void refund();                    // cancel and return the full balance

    // operator facing
    public void restock(String code, int count);     // add stock to a shelf
    public void refillCoins(Coin coin, int count);   // top up the change float
    public int collectCash();                        // empty the cash box
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;
    Coin(int value) { this.value = value; }
}

class SimpleVendingMachine implements VendingMachineApi {
    private static final int PRICE = 125;
    private final Map<String, Integer> stock = new TreeMap<>();
    private final Map<Coin, Integer> coinFloat = new EnumMap<>(Coin.class);
    private int balance = 0;
    private int cashBox = 0;
    private String selectedCode;

    public void insertMoney(Coin coin) {
        balance += coin.value;
        System.out.println("Inserted " + coin + ", balance " + balance);
    }

    public void selectItem(String code) {
        selectedCode = code;
        System.out.println("Selected " + code);
    }

    public void dispense() {
        stock.merge(selectedCode, -1, Integer::sum);
        cashBox += PRICE;
        System.out.println("Dispensed " + selectedCode + ", change " + (balance - PRICE) + ", left " + stock.get(selectedCode));
        balance = 0;
        selectedCode = null;
    }

    public void refund() {
        System.out.println("Refunded " + balance);
        balance = 0;
    }

    public void restock(String code, int count) {
        stock.merge(code, count, Integer::sum);
        System.out.println("Shelf " + code + " now has " + stock.get(code));
    }

    public void refillCoins(Coin coin, int count) {
        coinFloat.merge(coin, count, Integer::sum);
        System.out.println("Float " + coin + " now has " + coinFloat.get(coin));
    }

    public int collectCash() {
        int collected = cashBox;
        cashBox = 0;
        return collected;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

class SimpleVendingMachine {
public:
    // buyer facing
    void insertMoney(Coin coin);                          // add a denomination to the balance
    void selectItem(const std::string& code);             // validate and lock in a product
    void dispense();                                       // release item and return change
    void refund();                                         // cancel and return the full balance

    // operator facing
    void restock(const std::string& code, int count);     // add stock to a shelf
    void refillCoins(Coin coin, int count);                // top up the change float
    int collectCash();                                     // empty the cash box

private:
    static const int PRICE = 125;
    std::map<std::string, int> stock_;
    std::map<Coin, int> coinFloat_;
    int balance_ = 0;
    int cashBox_ = 0;
    std::string selectedCode_;
};

void SimpleVendingMachine::insertMoney(Coin coin) {
    balance_ += static_cast<int>(coin);
    std::cout << "Inserted " << coinName(coin) << ", balance " << balance_ << "\n";
}

void SimpleVendingMachine::selectItem(const std::string& code) {
    selectedCode_ = code;
    std::cout << "Selected " << code << "\n";
}

void SimpleVendingMachine::dispense() {
    stock_[selectedCode_] -= 1;
    cashBox_ += PRICE;
    std::cout << "Dispensed " << selectedCode_ << ", change " << (balance_ - PRICE) << ", left " << stock_[selectedCode_] << "\n";
    balance_ = 0;
    selectedCode_.clear();
}

void SimpleVendingMachine::refund() {
    std::cout << "Refunded " << balance_ << "\n";
    balance_ = 0;
}

void SimpleVendingMachine::restock(const std::string& code, int count) {
    stock_[code] += count;
    std::cout << "Shelf " << code << " now has " << stock_[code] << "\n";
}

void SimpleVendingMachine::refillCoins(Coin coin, int count) {
    coinFloat_[coin] += count;
    std::cout << "Float " << coinName(coin) << " now has " << coinFloat_[coin] << "\n";
}

int SimpleVendingMachine::collectCash() {
    int collected = cashBox_;
    cashBox_ = 0;
    return collected;
}

int main() {
    SimpleVendingMachine machine;
    machine.restock("A1", 2);
    machine.refillCoins(Coin::QUARTER, 10);

    machine.insertMoney(Coin::ONE);
    machine.insertMoney(Coin::QUARTER);
    machine.insertMoney(Coin::QUARTER);
    machine.selectItem("A1");
    machine.dispense();

    machine.insertMoney(Coin::ONE);
    machine.refund();

    std::cout << "Cash collected: " << machine.collectCash() << "\n";
    return 0;
}

```

**python**

```python
from enum import Enum
from typing import Dict, Optional


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class VendingMachineApi:
    # buyer facing
    def insert_money(self, coin: Coin) -> None: ...           # add a denomination to the balance
    def select_item(self, code: str) -> None: ...              # validate and lock in a product
    def dispense(self) -> None: ...                             # release item and return change
    def refund(self) -> None: ...                               # cancel and return the full balance

    # operator facing
    def restock(self, code: str, count: int) -> None: ...              # add stock to a shelf
    def refill_coins(self, coin: Coin, count: int) -> None: ...        # top up the change float
    def collect_cash(self) -> int: ...                                  # empty the cash box


class SimpleVendingMachine(VendingMachineApi):
    PRICE = 125

    def __init__(self):
        self._stock: Dict[str, int] = {}
        self._coin_float: Dict[Coin, int] = {}
        self._balance = 0
        self._cash_box = 0
        self._selected_code: Optional[str] = None

    def insert_money(self, coin: Coin) -> None:
        self._balance += coin.value
        print(f"Inserted {coin.name}, balance {self._balance}")

    def select_item(self, code: str) -> None:
        self._selected_code = code
        print(f"Selected {code}")

    def dispense(self) -> None:
        self._stock[self._selected_code] = self._stock.get(self._selected_code, 0) - 1
        self._cash_box += self.PRICE
        print(f"Dispensed {self._selected_code}, change {self._balance - self.PRICE}, left {self._stock[self._selected_code]}")
        self._balance = 0
        self._selected_code = None

    def refund(self) -> None:
        print(f"Refunded {self._balance}")
        self._balance = 0

    def restock(self, code: str, count: int) -> None:
        self._stock[code] = self._stock.get(code, 0) + count
        print(f"Shelf {code} now has {self._stock[code]}")

    def refill_coins(self, coin: Coin, count: int) -> None:
        self._coin_float[coin] = self._coin_float.get(coin, 0) + count
        print(f"Float {coin.name} now has {self._coin_float[coin]}")

    def collect_cash(self) -> int:
        collected = self._cash_box
        self._cash_box = 0
        return collected


def main() -> None:
    machine: VendingMachineApi = SimpleVendingMachine()
    machine.restock("A1", 2)
    machine.refill_coins(Coin.QUARTER, 10)

    machine.insert_money(Coin.ONE)
    machine.insert_money(Coin.QUARTER)
    machine.insert_money(Coin.QUARTER)
    machine.select_item("A1")
    machine.dispense()

    machine.insert_money(Coin.ONE)
    machine.refund()

    print(f"Cash collected: {machine.collect_cash()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        VendingMachineApi machine = new SimpleVendingMachine();
        machine.Restock("A1", 2);
        machine.RefillCoins(Coin.QUARTER, 10);

        machine.InsertMoney(Coin.ONE);
        machine.InsertMoney(Coin.QUARTER);
        machine.InsertMoney(Coin.QUARTER);
        machine.SelectItem("A1");
        machine.Dispense();

        machine.InsertMoney(Coin.ONE);
        machine.Refund();

        Console.WriteLine("Cash collected: " + machine.CollectCash());
    }
}

interface VendingMachineApi
{
    void InsertMoney(Coin coin);
    void SelectItem(string code);
    void Dispense();
    void Refund();

    void Restock(string code, int count);
    void RefillCoins(Coin coin, int count);
    int CollectCash();
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

class SimpleVendingMachine : VendingMachineApi
{
    private const int Price = 125;
    private readonly Dictionary<string, int> stock = new Dictionary<string, int>();
    private readonly Dictionary<Coin, int> coinFloat = new Dictionary<Coin, int>();
    private int balance = 0;
    private int cashBox = 0;
    private string selectedCode;

    public void InsertMoney(Coin coin)
    {
        balance += (int)coin;
        Console.WriteLine("Inserted " + coin + ", balance " + balance);
    }

    public void SelectItem(string code)
    {
        selectedCode = code;
        Console.WriteLine("Selected " + code);
    }

    public void Dispense()
    {
        int left;
        stock.TryGetValue(selectedCode, out left);
        stock[selectedCode] = left - 1;
        cashBox += Price;
        Console.WriteLine("Dispensed " + selectedCode + ", change " + (balance - Price) + ", left " + stock[selectedCode]);
        balance = 0;
        selectedCode = null;
    }

    public void Refund()
    {
        Console.WriteLine("Refunded " + balance);
        balance = 0;
    }

    public void Restock(string code, int count)
    {
        int current;
        stock.TryGetValue(code, out current);
        stock[code] = current + count;
        Console.WriteLine("Shelf " + code + " now has " + stock[code]);
    }

    public void RefillCoins(Coin coin, int count)
    {
        int current;
        coinFloat.TryGetValue(coin, out current);
        coinFloat[coin] = current + count;
        Console.WriteLine("Float " + coin + " now has " + coinFloat[coin]);
    }

    public int CollectCash()
    {
        int collected = cashBox;
        cashBox = 0;
        return collected;
    }
}

```

**go**

```go
package main

import "fmt"

type VendingMachineAPI interface {
	InsertMoney(coin Coin)
	SelectItem(code string)
	Dispense()
	Refund()

	Restock(code string, count int)
	RefillCoins(coin Coin, count int)
	CollectCash() int
}

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

const price = 125

type SimpleVendingMachine struct {
	stock        map[string]int
	coinFloat    map[Coin]int
	balance      int
	cashBox      int
	selectedCode string
}

func NewSimpleVendingMachine() *SimpleVendingMachine {
	return &SimpleVendingMachine{stock: make(map[string]int), coinFloat: make(map[Coin]int)}
}

func (m *SimpleVendingMachine) InsertMoney(coin Coin) {
	m.balance += coin.Value()
	fmt.Printf("Inserted %s, balance %d\n", coin, m.balance)
}

func (m *SimpleVendingMachine) SelectItem(code string) {
	m.selectedCode = code
	fmt.Println("Selected " + code)
}

func (m *SimpleVendingMachine) Dispense() {
	m.stock[m.selectedCode]--
	m.cashBox += price
	fmt.Printf("Dispensed %s, change %d, left %d\n", m.selectedCode, m.balance-price, m.stock[m.selectedCode])
	m.balance = 0
	m.selectedCode = ""
}

func (m *SimpleVendingMachine) Refund() {
	fmt.Printf("Refunded %d\n", m.balance)
	m.balance = 0
}

func (m *SimpleVendingMachine) Restock(code string, count int) {
	m.stock[code] += count
	fmt.Printf("Shelf %s now has %d\n", code, m.stock[code])
}

func (m *SimpleVendingMachine) RefillCoins(coin Coin, count int) {
	m.coinFloat[coin] += count
	fmt.Printf("Float %s now has %d\n", coin, m.coinFloat[coin])
}

func (m *SimpleVendingMachine) CollectCash() int {
	collected := m.cashBox
	m.cashBox = 0
	return collected
}

func main() {
	var machine VendingMachineAPI = NewSimpleVendingMachine()
	machine.Restock("A1", 2)
	machine.RefillCoins(Quarter, 10)

	machine.InsertMoney(One)
	machine.InsertMoney(Quarter)
	machine.InsertMoney(Quarter)
	machine.SelectItem("A1")
	machine.Dispense()

	machine.InsertMoney(One)
	machine.Refund()

	fmt.Printf("Cash collected: %d\n", machine.CollectCash())
}

```

- insertMoney: legal in Idle and HasMoney, rejected during Dispense
- selectItem: legal only in HasMoney; performs all validation before any state change
- dispense: legal only in Dispense; the only method that mutates stock
- refund: legal in HasMoney and Dispense; always returns exactly the current balance

---

## 15. Exception Handling

**Errors are part of the contract.** Each failure category gets a specific, descriptive exception so callers can react precisely.

![](../images/vending-machine/1783108329813-914210819.png)

### 15.1 Invalid inputs

- **Unknown shelf code:** InvalidSelectionException with the offending code
- **Null or unaccepted denomination:** rejected at the enum boundary, impossible by construction

### 15.2 Resource unavailable

- **Out of stock:** OutOfStockException, state unchanged, balance untouched
- **Change unavailable:** ChangeUnavailableException raised before dispensing, sale refused

### 15.3 Business rule violations

- **Insufficient balance:** InsufficientBalanceException carrying price and current balance
- **Action illegal in the current state:** IllegalStateException from the state that rejected it

### 15.4 System failures

- **Dispense hardware failure:** the transaction is rolled back and the balance refunded
- Every exception leaves the machine in a consistent state; money is refunded or preserved, never lost

> A good error is specific, leaves the machine consistent, and never eats the customer money.

---

## 16. Concurrency Considerations

![](../images/vending-machine/1783108331467-69354330.png)

### 16.1 Race conditions

The classic race is two requests reading quantity 1 on the same shelf and both dispensing, driving stock to minus one. This is a check then act race and it must be closed.

### 16.2 Synchronization requirements

- The availability check and the decrement must be one atomic operation per shelf
- Balance mutations within a transaction must be confined to one session thread
- The coin float updates during change making must be atomic with the change computation

### 16.3 Thread safety mechanisms

**java**

```java
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ItemShelf shelf = new ItemShelf();
        shelf.addStock(1);

        AtomicInteger winners = new AtomicInteger();
        Thread[] buyers = new Thread[4];
        for (int i = 0; i < buyers.length; i++) {
            buyers[i] = new Thread(() -> {
                if (shelf.tryDispense()) winners.incrementAndGet();
            });
            buyers[i].start();
        }
        for (Thread buyer : buyers) buyer.join();

        System.out.println("Buyers racing for the last unit: " + buyers.length);
        System.out.println("Buyers who got it: " + winners.get());
        System.out.println("Shelf available: " + (shelf.isAvailable() ? "yes" : "no"));
        shelf.addStock(2);
        System.out.println("After restock available: " + (shelf.isAvailable() ? "yes" : "no"));
    }
}

class ItemShelf {
    private int quantity;

    // one atomic check-and-decrement per shelf
    public synchronized boolean tryDispense() {
        if (quantity <= 0) return false;   // nothing left
        quantity--;
        return true;                       // this caller won the unit
    }
    public synchronized void addStock(int count) { quantity += count; }
    public synchronized boolean isAvailable() { return quantity > 0; }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <mutex>
#include <thread>
#include <vector>

class ItemShelf {
public:
    // one atomic check-and-decrement per shelf
    bool tryDispense() {
        std::lock_guard<std::mutex> lock(mutex_);
        if (quantity_ <= 0) return false;   // nothing left
        quantity_--;
        return true;                       // this caller won the unit
    }
    void addStock(int count) {
        std::lock_guard<std::mutex> lock(mutex_);
        quantity_ += count;
    }
    bool isAvailable() {
        std::lock_guard<std::mutex> lock(mutex_);
        return quantity_ > 0;
    }

private:
    int quantity_ = 0;
    std::mutex mutex_;
};

int main() {
    ItemShelf shelf;
    shelf.addStock(1);

    std::atomic<int> winners{0};
    std::vector<std::thread> buyers;
    for (int i = 0; i < 4; i++) {
        buyers.emplace_back([&] {
            if (shelf.tryDispense()) winners++;
        });
    }
    for (auto& buyer : buyers) buyer.join();

    std::cout << "Buyers racing for the last unit: " << buyers.size() << "\n";
    std::cout << "Buyers who got it: " << winners.load() << "\n";
    std::cout << "Shelf available: " << (shelf.isAvailable() ? "yes" : "no") << "\n";
    shelf.addStock(2);
    std::cout << "After restock available: " << (shelf.isAvailable() ? "yes" : "no") << "\n";
    return 0;
}

```

**python**

```python
import threading


class ItemShelf:
    def __init__(self):
        self._quantity = 0
        self._lock = threading.Lock()

    # one atomic check-and-decrement per shelf
    def try_dispense(self) -> bool:
        with self._lock:
            if self._quantity <= 0:
                return False   # nothing left
            self._quantity -= 1
            return True         # this caller won the unit

    def add_stock(self, count: int) -> None:
        with self._lock:
            self._quantity += count

    def is_available(self) -> bool:
        with self._lock:
            return self._quantity > 0


def main() -> None:
    shelf = ItemShelf()
    shelf.add_stock(1)

    winners = 0
    winners_lock = threading.Lock()

    def buy() -> None:
        nonlocal winners
        if shelf.try_dispense():
            with winners_lock:
                winners += 1

    buyers = [threading.Thread(target=buy) for _ in range(4)]
    for buyer in buyers:
        buyer.start()
    for buyer in buyers:
        buyer.join()

    print(f"Buyers racing for the last unit: {len(buyers)}")
    print(f"Buyers who got it: {winners}")
    print(f"Shelf available: {'yes' if shelf.is_available() else 'no'}")
    shelf.add_stock(2)
    print(f"After restock available: {'yes' if shelf.is_available() else 'no'}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ItemShelf shelf = new ItemShelf();
        shelf.AddStock(1);

        int winners = 0;
        Thread[] buyers = new Thread[4];
        for (int i = 0; i < buyers.Length; i++)
        {
            buyers[i] = new Thread(() =>
            {
                if (shelf.TryDispense()) Interlocked.Increment(ref winners);
            });
            buyers[i].Start();
        }
        foreach (Thread buyer in buyers) buyer.Join();

        Console.WriteLine("Buyers racing for the last unit: " + buyers.Length);
        Console.WriteLine("Buyers who got it: " + winners);
        Console.WriteLine("Shelf available: " + (shelf.IsAvailable() ? "yes" : "no"));
        shelf.AddStock(2);
        Console.WriteLine("After restock available: " + (shelf.IsAvailable() ? "yes" : "no"));
    }
}

class ItemShelf
{
    private readonly object sync = new object();
    private int quantity;

    public bool TryDispense()
    {
        lock (sync)
        {
            if (quantity <= 0) return false;
            quantity--;
            return true;
        }
    }

    public void AddStock(int count)
    {
        lock (sync) { quantity += count; }
    }

    public bool IsAvailable()
    {
        lock (sync) { return quantity > 0; }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type ItemShelf struct {
	mu       sync.Mutex
	quantity int
}

// one atomic check-and-decrement per shelf
func (s *ItemShelf) TryDispense() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.quantity <= 0 {
		return false // nothing left
	}
	s.quantity--
	return true // this caller won the unit
}

func (s *ItemShelf) AddStock(count int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.quantity += count
}

func (s *ItemShelf) IsAvailable() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quantity > 0
}

func yesNo(ok bool) string {
	if ok {
		return "yes"
	}
	return "no"
}

func main() {
	shelf := &ItemShelf{}
	shelf.AddStock(1)

	var winners int32
	const buyers = 4
	var wg sync.WaitGroup
	for i := 0; i < buyers; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if shelf.TryDispense() {
				atomic.AddInt32(&winners, 1)
			}
		}()
	}
	wg.Wait()

	fmt.Printf("Buyers racing for the last unit: %d\n", buyers)
	fmt.Printf("Buyers who got it: %d\n", atomic.LoadInt32(&winners))
	fmt.Println("Shelf available: " + yesNo(shelf.IsAvailable()))
	shelf.AddStock(2)
	fmt.Println("After restock available: " + yesNo(shelf.IsAvailable()))
}

```

Lock at the smallest scope, the individual shelf, so different shelves never contend. An AtomicInteger with a compare and swap loop is an equivalent lock free alternative. Locking the whole machine would be correct but would serialise everything needlessly.

---

## 17. Extensibility Discussion

**The test of the design is what happens when requirements change.** Each common extension lands as new code, not edits.

![](../images/vending-machine/1783108333000-644428417.png)

- **New payment method:** one new PaymentStrategy class; nothing else changes
- **New machine mode** such as Maintenance or OutOfService: one new State class plus its transitions
- **New denomination:** one new enum constant; change making adapts automatically
- **New product:** pure data, a new shelf in the inventory, zero code
- **Discounts:** decorate the price lookup before the balance check, states untouched
- **Display and telemetry:** observers subscribing to machine events

### 17.1 Future enhancements

- **Multi item carts:** extend the selection to a list and validate the total
- **Remote inventory monitoring:** publish stock events to a backend
- **Dynamic pricing:** swap a PricingStrategy alongside the PaymentStrategy

---

## 18. SOLID Principles Applied

![](../images/vending-machine/1783108334696-522831940.png)

- **Single Responsibility:** Item holds data, ItemShelf guards stock, Inventory maps codes, ChangeDispenser owns money mechanics, each State owns one mode, the machine only coordinates
- **Open Closed:** new payments, states, and denominations are added as new classes or constants without touching tested code
- **Liskov Substitution:** any State implementation can stand wherever State is expected; the machine cannot tell them apart and never needs to
- **Interface Segregation:** State has exactly the four actions a mode must answer; PaymentStrategy has one method; no fat interfaces forcing empty implementations
- **Dependency Inversion:** the machine depends on the State and PaymentStrategy abstractions; concrete classes depend on those abstractions too, so the arrows of dependency point at interfaces

These are outcomes of the structure, not decorations. Because responsibilities are small and the machine talks to interfaces, SOLID falls out naturally.

---

## 19. Edge Cases

![](../images/vending-machine/1783108336221-437742033.png)

- **Exact payment:** change is zero, the dispenser pays nothing, and the flow completes normally
- **Overpayment with an empty float:** detected by canMakeChange before sale, refused and refunded
- **Selecting the same code twice:** the second select is rejected because the state is already Dispense
- **Refund with zero balance:** Idle rejects it with nothing to refund
- **Restocking while a buyer is mid transaction:** shelf locks keep counts consistent
- **Machine restarted mid transaction:** with in memory state the balance is lost, which is why persistence of open transactions is listed as a production concern
- **A coin inserted during dispensing:** rejected by DispenseState, returned to the user
- **Price of zero or negative:** forbidden at construction time by validation in Item

---

## 20. Complexity Analysis

The parts below take this one piece at a time, beginning with **Time complexity**.

### 20.1 Time complexity

- insertMoney: O(1), an integer addition
- selectItem: O(1) shelf lookup plus O(k) change feasibility over k denominations, k is 6, effectively constant
- dispense: O(1) decrement plus O(c) coins of change, bounded by the amount over the smallest coin
- restock and refillCoins: O(1) map updates

### 20.2 Space complexity

- O(S) for S shelves in the inventory
- O(k) for the coin float over k denominations
- O(1) per transaction, only a balance and a selected code

Nothing grows with the number of transactions, and no operation scans the catalogue, so the machine stays constant time regardless of how large the product range gets.

---

## 21. Database Design

**The interview design is in memory, but a production machine persists its catalogue, stock, float, and sales.** A minimal relational schema:

![](../images/vending-machine/1783106295923-348320630.png)

- **ITEM:** the product catalogue, keyed by code
- **SHELF:** current stock per shelf, foreign key to the item
- **TRANSACTION:** one row per attempted sale with amount, change, and status for auditing
- **COIN_FLOAT:** current count per denomination, updated atomically with each sale

### 21.1 Indexes

- Primary keys on code and txn_id cover point lookups
- An index on TRANSACTION(created_at) supports daily reconciliation queries
- An index on TRANSACTION(item_code) supports per product sales reporting

Writes should be transactional: decrement stock, update the float, and insert the transaction row in one unit so a crash never leaves them inconsistent.

---

## 22. Improvements & Follow-Up Questions

The parts below take this one piece at a time, beginning with **Possible optimizations**.

### 22.1 Possible optimizations

- Replace greedy change with bounded dynamic programming when the float runs low, so change is found whenever it exists
- Precompute change feasibility per price point and invalidate on float changes
- Use lock free atomics on shelves if contention ever matters

### 22.2 Interview follow up discussions

- How would you add a maintenance mode? One new State that rejects buyer actions
- **State versus Strategy:** State transitions itself over a lifecycle, Strategy is chosen from outside and stays fixed
- How do you test this? Each state in isolation, transitions as a table of action and expected state, change making as pure functions

### 22.3 Distributed considerations

- A fleet of machines reports stock and faults to a central service; the machine keeps working offline and syncs when connected
- Central service stores per machine inventory keyed by machine id; the on device design remains exactly this one
- Idempotent transaction upload prevents double counting sales on retries

---

## 23. Complete Code Implementation

**The full Java implementation, class by class.** It compiles as a single package and runs from the demo main.

### 23.1 Coin and the money primitives

**java**

```java
public class Main {
    public static void main(String[] args) {
        int total = 0;
        for (Coin c : Coin.values()) {
            System.out.println(c + " = " + c.value + " cents");
            total += c.value;
        }
        System.out.println("One of each = " + total + " cents");
    }
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;   // in cents
    Coin(int value) { this.value = value; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

int main() {
    const Coin all[] = { Coin::PENNY, Coin::NICKEL, Coin::DIME, Coin::QUARTER, Coin::ONE, Coin::FIVE };
    int total = 0;
    for (Coin c : all) {
        std::cout << coinName(c) << " = " << static_cast<int>(c) << " cents\n";
        total += static_cast<int>(c);
    }
    std::cout << "One of each = " << total << " cents\n";
    return 0;
}

```

**python**

```python
from enum import Enum


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


def main() -> None:
    total = 0
    for c in Coin:
        print(f"{c.name} = {c.value} cents")
        total += c.value
    print(f"One of each = {total} cents")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        int total = 0;
        foreach (Coin c in (Coin[])Enum.GetValues(typeof(Coin)))
        {
            Console.WriteLine(c + " = " + (int)c + " cents");
            total += (int)c;
        }
        Console.WriteLine("One of each = " + total + " cents");
    }
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

```

**go**

```go
package main

import "fmt"

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

func main() {
	all := []Coin{Penny, Nickel, Dime, Quarter, One, Five}
	total := 0
	for _, c := range all {
		fmt.Printf("%s = %d cents\n", c, c.Value())
		total += c.Value()
	}
	fmt.Printf("One of each = %d cents\n", total)
}

```

### 23.2 Item, ItemShelf, and Inventory

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Inventory inventory = new Inventory();
        inventory.addShelf("A1", new Item("A1", "Coke", 125), 1);
        inventory.addShelf("B2", new Item("B2", "Chips", 150), 0);

        ItemShelf a1 = inventory.getShelf("A1");
        System.out.println("A1 holds " + a1.getItem().getName() + " at " + a1.getItem().getPrice() + " cents");
        System.out.println("First dispense: " + (a1.tryDispense() ? "yes" : "no"));
        System.out.println("Second dispense: " + (a1.tryDispense() ? "yes" : "no"));

        ItemShelf b2 = inventory.getShelf("B2");
        System.out.println("B2 available: " + (b2.isAvailable() ? "yes" : "no"));
        b2.addStock(5);
        System.out.println("B2 after restock: " + (b2.isAvailable() ? "yes" : "no"));
        System.out.println("Z9 exists: " + (inventory.getShelf("Z9") != null ? "yes" : "no"));

        try {
            new Item("C3", "Gum", 0);
        } catch (IllegalArgumentException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

final class Item {
    private final String code;
    private final String name;
    private final int priceInCents;

    public Item(String code, String name, int priceInCents) {
        if (priceInCents <= 0) throw new IllegalArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }
    public String getCode() { return code; }
    public String getName() { return name; }
    public int getPrice() { return priceInCents; }
}

class ItemShelf {
    private final String code;
    private final Item item;
    private int quantity;

    public ItemShelf(String code, Item item, int quantity) {
        this.code = code; this.item = item; this.quantity = quantity;
    }
    public Item getItem() { return item; }
    public synchronized boolean isAvailable() { return quantity > 0; }
    public synchronized boolean tryDispense() {   // atomic check and decrement
        if (quantity <= 0) return false;
        quantity--;
        return true;
    }
    public synchronized void addStock(int count) { quantity += count; }
}

class Inventory {
    private final Map<String, ItemShelf> shelves = new HashMap<>();

    public void addShelf(String code, Item item, int qty) {
        shelves.put(code, new ItemShelf(code, item, qty));
    }
    public ItemShelf getShelf(String code) { return shelves.get(code); }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>

class Item {
public:
    Item(std::string code, std::string name, int priceInCents)
        : code_(std::move(code)), name_(std::move(name)), price_(priceInCents) {
        if (priceInCents <= 0) throw std::invalid_argument("price must be positive");
    }
    const std::string& getCode() const { return code_; }
    const std::string& getName() const { return name_; }
    int getPrice() const { return price_; }

private:
    std::string code_, name_;
    int price_;
};

class ItemShelf {
public:
    ItemShelf(std::string code, std::shared_ptr<Item> item, int quantity)
        : code_(std::move(code)), item_(std::move(item)), quantity_(quantity) {}

    std::shared_ptr<Item> getItem() const { return item_; }
    bool isAvailable() { std::lock_guard<std::mutex> l(mu_); return quantity_ > 0; }
    bool tryDispense() {                          // atomic check and decrement
        std::lock_guard<std::mutex> l(mu_);
        if (quantity_ <= 0) return false;
        quantity_--;
        return true;
    }
    void addStock(int count) { std::lock_guard<std::mutex> l(mu_); quantity_ += count; }

private:
    std::string code_;
    std::shared_ptr<Item> item_;
    int quantity_;
    std::mutex mu_;
};

class Inventory {
public:
    void addShelf(const std::string& code, std::shared_ptr<Item> item, int qty) {
        shelves_[code] = std::make_shared<ItemShelf>(code, item, qty);
    }
    std::shared_ptr<ItemShelf> getShelf(const std::string& code) {
        auto it = shelves_.find(code);
        return it == shelves_.end() ? nullptr : it->second;
    }

private:
    std::map<std::string, std::shared_ptr<ItemShelf>> shelves_;
};

int main() {
    Inventory inventory;
    inventory.addShelf("A1", std::make_shared<Item>("A1", "Coke", 125), 1);
    inventory.addShelf("B2", std::make_shared<Item>("B2", "Chips", 150), 0);

    auto a1 = inventory.getShelf("A1");
    std::cout << "A1 holds " << a1->getItem()->getName() << " at " << a1->getItem()->getPrice() << " cents\n";
    std::cout << "First dispense: " << (a1->tryDispense() ? "yes" : "no") << "\n";
    std::cout << "Second dispense: " << (a1->tryDispense() ? "yes" : "no") << "\n";

    auto b2 = inventory.getShelf("B2");
    std::cout << "B2 available: " << (b2->isAvailable() ? "yes" : "no") << "\n";
    b2->addStock(5);
    std::cout << "B2 after restock: " << (b2->isAvailable() ? "yes" : "no") << "\n";
    std::cout << "Z9 exists: " << (inventory.getShelf("Z9") != nullptr ? "yes" : "no") << "\n";

    try {
        Item gum("C3", "Gum", 0);
    } catch (const std::invalid_argument& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
    return 0;
}

```

**python**

```python
import threading
from typing import Dict, Optional


class Item:
    def __init__(self, code: str, name: str, price_in_cents: int):
        if price_in_cents <= 0:
            raise ValueError("price must be positive")
        self._code = code
        self._name = name
        self._price = price_in_cents

    def get_code(self) -> str: return self._code
    def get_name(self) -> str: return self._name
    def get_price(self) -> int: return self._price


class ItemShelf:
    def __init__(self, code: str, item: Item, quantity: int):
        self._code = code
        self._item = item
        self._quantity = quantity
        self._lock = threading.Lock()

    def get_item(self) -> Item: return self._item

    def is_available(self) -> bool:
        with self._lock:
            return self._quantity > 0

    def try_dispense(self) -> bool:              # atomic check and decrement
        with self._lock:
            if self._quantity <= 0:
                return False
            self._quantity -= 1
            return True

    def add_stock(self, count: int) -> None:
        with self._lock:
            self._quantity += count


class Inventory:
    def __init__(self):
        self._shelves: Dict[str, ItemShelf] = {}

    def add_shelf(self, code: str, item: Item, qty: int) -> None:
        self._shelves[code] = ItemShelf(code, item, qty)

    def get_shelf(self, code: str) -> Optional[ItemShelf]:
        return self._shelves.get(code)


def main() -> None:
    inventory = Inventory()
    inventory.add_shelf("A1", Item("A1", "Coke", 125), 1)
    inventory.add_shelf("B2", Item("B2", "Chips", 150), 0)

    a1 = inventory.get_shelf("A1")
    print(f"A1 holds {a1.get_item().get_name()} at {a1.get_item().get_price()} cents")
    print(f"First dispense: {'yes' if a1.try_dispense() else 'no'}")
    print(f"Second dispense: {'yes' if a1.try_dispense() else 'no'}")

    b2 = inventory.get_shelf("B2")
    print(f"B2 available: {'yes' if b2.is_available() else 'no'}")
    b2.add_stock(5)
    print(f"B2 after restock: {'yes' if b2.is_available() else 'no'}")
    print(f"Z9 exists: {'yes' if inventory.get_shelf('Z9') is not None else 'no'}")

    try:
        Item("C3", "Gum", 0)
    except ValueError as e:
        print(f"Rejected: {e}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        Inventory inventory = new Inventory();
        inventory.AddShelf("A1", new Item("A1", "Coke", 125), 1);
        inventory.AddShelf("B2", new Item("B2", "Chips", 150), 0);

        ItemShelf a1 = inventory.GetShelf("A1");
        Console.WriteLine("A1 holds " + a1.Item.Name + " at " + a1.Item.Price + " cents");
        Console.WriteLine("First dispense: " + (a1.TryDispense() ? "yes" : "no"));
        Console.WriteLine("Second dispense: " + (a1.TryDispense() ? "yes" : "no"));

        ItemShelf b2 = inventory.GetShelf("B2");
        Console.WriteLine("B2 available: " + (b2.IsAvailable() ? "yes" : "no"));
        b2.AddStock(5);
        Console.WriteLine("B2 after restock: " + (b2.IsAvailable() ? "yes" : "no"));
        Console.WriteLine("Z9 exists: " + (inventory.GetShelf("Z9") != null ? "yes" : "no"));

        try
        {
            new Item("C3", "Gum", 0);
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

sealed class Item
{
    private readonly string code;
    private readonly string name;
    private readonly int priceInCents;

    public Item(string code, string name, int priceInCents)
    {
        if (priceInCents <= 0) throw new ArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }

    public string Code { get { return code; } }
    public string Name { get { return name; } }
    public int Price { get { return priceInCents; } }
}

class ItemShelf
{
    private readonly object sync = new object();
    private readonly string code;
    private readonly Item item;
    private int quantity;

    public ItemShelf(string code, Item item, int quantity)
    {
        this.code = code;
        this.item = item;
        this.quantity = quantity;
    }

    public Item Item { get { return item; } }

    public bool IsAvailable()
    {
        lock (sync) { return quantity > 0; }
    }

    public bool TryDispense()
    {
        lock (sync)
        {
            if (quantity <= 0) return false;
            quantity--;
            return true;
        }
    }

    public void AddStock(int count)
    {
        lock (sync) { quantity += count; }
    }
}

class Inventory
{
    private readonly Dictionary<string, ItemShelf> shelves = new Dictionary<string, ItemShelf>();

    public void AddShelf(string code, Item item, int qty)
    {
        shelves[code] = new ItemShelf(code, item, qty);
    }

    public ItemShelf GetShelf(string code)
    {
        ItemShelf shelf;
        return shelves.TryGetValue(code, out shelf) ? shelf : null;
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sync"
)

type Item struct {
	code         string
	name         string
	priceInCents int
}

func NewItem(code, name string, priceInCents int) (*Item, error) {
	if priceInCents <= 0 {
		return nil, errors.New("price must be positive")
	}
	return &Item{code: code, name: name, priceInCents: priceInCents}, nil
}

func (i *Item) Code() string { return i.code }
func (i *Item) Name() string { return i.name }
func (i *Item) Price() int   { return i.priceInCents }

type ItemShelf struct {
	mu       sync.Mutex
	code     string
	item     *Item
	quantity int
}

func NewItemShelf(code string, item *Item, quantity int) *ItemShelf {
	return &ItemShelf{code: code, item: item, quantity: quantity}
}

func (s *ItemShelf) Item() *Item { return s.item }

func (s *ItemShelf) IsAvailable() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quantity > 0
}

func (s *ItemShelf) TryDispense() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.quantity <= 0 {
		return false
	}
	s.quantity--
	return true
}

func (s *ItemShelf) AddStock(count int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.quantity += count
}

type Inventory struct {
	shelves map[string]*ItemShelf
}

func NewInventory() *Inventory {
	return &Inventory{shelves: make(map[string]*ItemShelf)}
}

func (inv *Inventory) AddShelf(code string, item *Item, qty int) {
	inv.shelves[code] = NewItemShelf(code, item, qty)
}

func (inv *Inventory) GetShelf(code string) *ItemShelf { return inv.shelves[code] }

func yesNo(ok bool) string {
	if ok {
		return "yes"
	}
	return "no"
}

func main() {
	inventory := NewInventory()
	coke, _ := NewItem("A1", "Coke", 125)
	chips, _ := NewItem("B2", "Chips", 150)
	inventory.AddShelf("A1", coke, 1)
	inventory.AddShelf("B2", chips, 0)

	a1 := inventory.GetShelf("A1")
	fmt.Printf("A1 holds %s at %d cents\n", a1.Item().Name(), a1.Item().Price())
	fmt.Println("First dispense: " + yesNo(a1.TryDispense()))
	fmt.Println("Second dispense: " + yesNo(a1.TryDispense()))

	b2 := inventory.GetShelf("B2")
	fmt.Println("B2 available: " + yesNo(b2.IsAvailable()))
	b2.AddStock(5)
	fmt.Println("B2 after restock: " + yesNo(b2.IsAvailable()))
	fmt.Println("Z9 exists: " + yesNo(inventory.GetShelf("Z9") != nil))

	if _, err := NewItem("C3", "Gum", 0); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

```

### 23.3 ChangeDispenser

**java**

```java
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        ChangeDispenser dispenser = new ChangeDispenser();
        dispenser.add(Coin.QUARTER, 3);
        dispenser.add(Coin.DIME, 2);

        System.out.println("Can make 70: " + (dispenser.canMakeChange(70) ? "yes" : "no"));
        System.out.println("Can make 30: " + (dispenser.canMakeChange(30) ? "yes" : "no"));
        System.out.println("Paid out: " + dispenser.makeChange(70));
        System.out.println("Can make 70 again: " + (dispenser.canMakeChange(70) ? "yes" : "no"));
        try {
            dispenser.makeChange(30);
        } catch (IllegalStateException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

class ChangeDispenser {
    private final Map<Coin, Integer> coinFloat = new EnumMap<>(Coin.class);

    public synchronized void add(Coin coin, int count) {
        coinFloat.merge(coin, count, Integer::sum);
    }

    // greedy over descending denominations; standard coins make this optimal
    public synchronized boolean canMakeChange(int amount) {
        return tryPlan(amount) != null;
    }

    public synchronized List<Coin> makeChange(int amount) {
        List<Coin> plan = tryPlan(amount);
        if (plan == null) throw new IllegalStateException("cannot make change for " + amount);
        for (Coin c : plan) coinFloat.merge(c, -1, Integer::sum);   // pay out
        return plan;
    }

    private List<Coin> tryPlan(int amount) {
        List<Coin> plan = new ArrayList<>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat.getOrDefault(c, 0);
            while (remaining >= c.value && available > 0) {
                plan.add(c);
                remaining -= c.value;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;   // in cents
    Coin(int value) { this.value = value; }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <mutex>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

std::string coinList(const std::vector<Coin>& coins) {
    std::string out = "[";
    for (size_t i = 0; i < coins.size(); i++) {
        if (i > 0) out += ", ";
        out += coinName(coins[i]);
    }
    return out + "]";
}

class ChangeDispenser {
public:
    void add(Coin coin, int count) { std::lock_guard<std::mutex> l(mu_); coinFloat_[coin] += count; }

    // greedy over descending denominations; standard coins make this optimal
    bool canMakeChange(int amount) { std::lock_guard<std::mutex> l(mu_); return tryPlan(amount).has_value(); }

    std::vector<Coin> makeChange(int amount) {
        std::lock_guard<std::mutex> l(mu_);
        auto plan = tryPlan(amount);
        if (!plan) throw std::runtime_error("cannot make change for " + std::to_string(amount));
        for (Coin c : *plan) coinFloat_[c]--;    // pay out
        return *plan;
    }

private:
    std::optional<std::vector<Coin>> tryPlan(int amount) {
        std::vector<Coin> plan;
        int remaining = amount;
        std::vector<Coin> byValueDesc = { Coin::FIVE, Coin::ONE, Coin::QUARTER, Coin::DIME, Coin::NICKEL, Coin::PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat_.count(c) ? coinFloat_[c] : 0;
            while (remaining >= static_cast<int>(c) && available > 0) {
                plan.push_back(c);
                remaining -= static_cast<int>(c);
                available--;
            }
        }
        if (remaining == 0) return plan;
        return std::nullopt;
    }

    std::map<Coin, int> coinFloat_;
    std::mutex mu_;
};

int main() {
    ChangeDispenser dispenser;
    dispenser.add(Coin::QUARTER, 3);
    dispenser.add(Coin::DIME, 2);

    std::cout << "Can make 70: " << (dispenser.canMakeChange(70) ? "yes" : "no") << "\n";
    std::cout << "Can make 30: " << (dispenser.canMakeChange(30) ? "yes" : "no") << "\n";
    std::cout << "Paid out: " << coinList(dispenser.makeChange(70)) << "\n";
    std::cout << "Can make 70 again: " << (dispenser.canMakeChange(70) ? "yes" : "no") << "\n";
    try {
        dispenser.makeChange(30);
    } catch (const std::runtime_error& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import Dict, List, Optional


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class ChangeDispenser:
    def __init__(self):
        self._coin_float: Dict[Coin, int] = {}
        self._lock = threading.Lock()

    def add(self, coin: Coin, count: int) -> None:
        with self._lock:
            self._coin_float[coin] = self._coin_float.get(coin, 0) + count

    # greedy over descending denominations; standard coins make this optimal
    def can_make_change(self, amount: int) -> bool:
        with self._lock:
            return self._try_plan(amount) is not None

    def make_change(self, amount: int) -> List[Coin]:
        with self._lock:
            plan = self._try_plan(amount)
            if plan is None:
                raise RuntimeError(f"cannot make change for {amount}")
            for c in plan:
                self._coin_float[c] -= 1     # pay out
            return plan

    def _try_plan(self, amount: int) -> Optional[List[Coin]]:
        plan: List[Coin] = []
        remaining = amount
        by_value_desc = [Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY]
        for c in by_value_desc:
            available = self._coin_float.get(c, 0)
            while remaining >= c.value and available > 0:
                plan.append(c)
                remaining -= c.value
                available -= 1
        return plan if remaining == 0 else None


def main() -> None:
    dispenser = ChangeDispenser()
    dispenser.add(Coin.QUARTER, 3)
    dispenser.add(Coin.DIME, 2)

    print(f"Can make 70: {'yes' if dispenser.can_make_change(70) else 'no'}")
    print(f"Can make 30: {'yes' if dispenser.can_make_change(30) else 'no'}")
    paid = dispenser.make_change(70)
    print("Paid out: [" + ", ".join(c.name for c in paid) + "]")
    print(f"Can make 70 again: {'yes' if dispenser.can_make_change(70) else 'no'}")
    try:
        dispenser.make_change(30)
    except RuntimeError as e:
        print(f"Rejected: {e}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        ChangeDispenser dispenser = new ChangeDispenser();
        dispenser.Add(Coin.QUARTER, 3);
        dispenser.Add(Coin.DIME, 2);

        Console.WriteLine("Can make 70: " + (dispenser.CanMakeChange(70) ? "yes" : "no"));
        Console.WriteLine("Can make 30: " + (dispenser.CanMakeChange(30) ? "yes" : "no"));
        Console.WriteLine("Paid out: [" + string.Join(", ", dispenser.MakeChange(70)) + "]");
        Console.WriteLine("Can make 70 again: " + (dispenser.CanMakeChange(70) ? "yes" : "no"));
        try
        {
            dispenser.MakeChange(30);
        }
        catch (InvalidOperationException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

class ChangeDispenser
{
    private readonly object sync = new object();
    private readonly Dictionary<Coin, int> coinFloat = new Dictionary<Coin, int>();

    public void Add(Coin coin, int count)
    {
        lock (sync)
        {
            int current;
            coinFloat.TryGetValue(coin, out current);
            coinFloat[coin] = current + count;
        }
    }

    public bool CanMakeChange(int amount)
    {
        lock (sync) { return TryPlan(amount) != null; }
    }

    public List<Coin> MakeChange(int amount)
    {
        lock (sync)
        {
            List<Coin> plan = TryPlan(amount);
            if (plan == null) throw new InvalidOperationException("cannot make change for " + amount);
            foreach (Coin c in plan) coinFloat[c] = coinFloat[c] - 1;
            return plan;
        }
    }

    private List<Coin> TryPlan(int amount)
    {
        List<Coin> plan = new List<Coin>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        foreach (Coin c in byValueDesc)
        {
            int available;
            coinFloat.TryGetValue(c, out available);
            while (remaining >= (int)c && available > 0)
            {
                plan.Add(c);
                remaining -= (int)c;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
)

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

func formatCoins(coins []Coin) string {
	names := make([]string, len(coins))
	for i, c := range coins {
		names[i] = c.String()
	}
	return "[" + strings.Join(names, ", ") + "]"
}

type ChangeDispenser struct {
	mu        sync.Mutex
	coinFloat map[Coin]int
}

func NewChangeDispenser() *ChangeDispenser {
	return &ChangeDispenser{coinFloat: make(map[Coin]int)}
}

func (d *ChangeDispenser) Add(coin Coin, count int) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.coinFloat[coin] += count
}

func (d *ChangeDispenser) CanMakeChange(amount int) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	_, ok := d.tryPlan(amount)
	return ok
}

func (d *ChangeDispenser) MakeChange(amount int) ([]Coin, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan, ok := d.tryPlan(amount)
	if !ok {
		return nil, fmt.Errorf("cannot make change for %d", amount)
	}
	for _, c := range plan {
		d.coinFloat[c]--
	}
	return plan, nil
}

func (d *ChangeDispenser) tryPlan(amount int) ([]Coin, bool) {
	plan := []Coin{}
	remaining := amount
	byValueDesc := []Coin{Five, One, Quarter, Dime, Nickel, Penny}
	for _, c := range byValueDesc {
		available := d.coinFloat[c]
		for remaining >= c.Value() && available > 0 {
			plan = append(plan, c)
			remaining -= c.Value()
			available--
		}
	}
	return plan, remaining == 0
}

func yesNo(ok bool) string {
	if ok {
		return "yes"
	}
	return "no"
}

func main() {
	dispenser := NewChangeDispenser()
	dispenser.Add(Quarter, 3)
	dispenser.Add(Dime, 2)

	fmt.Println("Can make 70: " + yesNo(dispenser.CanMakeChange(70)))
	fmt.Println("Can make 30: " + yesNo(dispenser.CanMakeChange(30)))
	paid, _ := dispenser.MakeChange(70)
	fmt.Println("Paid out: " + formatCoins(paid))
	fmt.Println("Can make 70 again: " + yesNo(dispenser.CanMakeChange(70)))
	if _, err := dispenser.MakeChange(30); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

```

### 23.4 The State interface and its implementations

**java**

```java
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        VendingMachine m = new VendingMachine();
        m.getInventory().addShelf("A1", new Item("A1", "Coke", 125), 1);
        m.refillCoins(Coin.QUARTER, 10);

        attempt(() -> m.selectItem("A1"));
        m.insertMoney(Coin.ONE);
        attempt(() -> m.selectItem("A1"));
        m.insertMoney(Coin.QUARTER);
        m.insertMoney(Coin.QUARTER);
        m.selectItem("A1");
        attempt(() -> m.insertMoney(Coin.ONE));
        m.dispense();

        m.insertMoney(Coin.ONE);
        attempt(() -> m.selectItem("A1"));
        attempt(() -> m.selectItem("Z9"));
        m.refund();
        attempt(() -> m.refund());
    }

    static void attempt(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

interface State {
    void insertMoney(VendingMachine m, Coin coin);
    void selectItem(VendingMachine m, String code);
    void dispense(VendingMachine m);
    void refund(VendingMachine m);
}

class IdleState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);
        m.setState(new HasMoneyState());        // first money starts a session
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Insert money first");
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Nothing selected");
    }
    public void refund(VendingMachine m) {
        throw new IllegalStateException("No money to refund");
    }
}

class HasMoneyState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);                      // keep accepting money
    }
    public void selectItem(VendingMachine m, String code) {
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.isAvailable()) throw new OutOfStockException(code);
        int price = shelf.getItem().getPrice();
        if (m.getBalance() < price)
            throw new InsufficientBalanceException(price, m.getBalance());
        if (!m.getDispenser().canMakeChange(m.getBalance() - price))
            throw new ChangeUnavailableException();
        m.setSelected(code);
        m.setState(new DispenseState());
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Select an item first");
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class DispenseState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        throw new IllegalStateException("Dispensing in progress");
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Already dispensing");
    }
    public void dispense(VendingMachine m) {
        String code = m.getSelected();
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (!shelf.tryDispense()) {              // atomic last-item guard
            m.refundBalance();
            m.setState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.getBalance() - shelf.getItem().getPrice();
        List<Coin> coins = m.getDispenser().makeChange(change);
        m.deliver(shelf.getItem(), coins);
        m.reset();
        m.setState(new IdleState());
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class InvalidSelectionException extends RuntimeException {
    InvalidSelectionException(String code) { super("invalid selection " + code); }
}

class OutOfStockException extends RuntimeException {
    OutOfStockException(String code) { super("out of stock " + code); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(int price, int balance) { super("need " + price + ", have " + balance); }
}

class ChangeUnavailableException extends RuntimeException {
    ChangeUnavailableException() { super("change unavailable"); }
}

class VendingMachine {
    private State state = new IdleState();
    private final Inventory inventory = new Inventory();
    private final ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;                     // cents
    private String selectedCode;

    // buyer facing, all delegated to the current state
    public void insertMoney(Coin c) { state.insertMoney(this, c); }
    public void selectItem(String code) { state.selectItem(this, code); }
    public void dispense() { state.dispense(this); }
    public void refund() { state.refund(this); }

    // operator facing
    public void restock(String code, int count) { inventory.getShelf(code).addStock(count); }
    public void refillCoins(Coin c, int count) { dispenser.add(c, count); }

    // callbacks used by states
    void setState(State s) { this.state = s; }
    void addBalance(Coin c) { balance += c.value; dispenser.add(c, 1); }
    int getBalance() { return balance; }
    Inventory getInventory() { return inventory; }
    ChangeDispenser getDispenser() { return dispenser; }
    void setSelected(String code) { this.selectedCode = code; }
    String getSelected() { return selectedCode; }
    void reset() { balance = 0; selectedCode = null; }
    void refundBalance() { deliver(null, dispenser.makeChange(balance)); reset(); }
    void deliver(Item item, List<Coin> change) {
        if (item != null) System.out.println("Dispensed: " + item.getName());
        if (!change.isEmpty()) System.out.println("Change: " + change);
    }
}

final class Item {
    private final String code;
    private final String name;
    private final int priceInCents;

    public Item(String code, String name, int priceInCents) {
        if (priceInCents <= 0) throw new IllegalArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }
    public String getCode() { return code; }
    public String getName() { return name; }
    public int getPrice() { return priceInCents; }
}

class ItemShelf {
    private final String code;
    private final Item item;
    private int quantity;

    public ItemShelf(String code, Item item, int quantity) {
        this.code = code; this.item = item; this.quantity = quantity;
    }
    public Item getItem() { return item; }
    public synchronized boolean isAvailable() { return quantity > 0; }
    public synchronized boolean tryDispense() {   // atomic check and decrement
        if (quantity <= 0) return false;
        quantity--;
        return true;
    }
    public synchronized void addStock(int count) { quantity += count; }
}

class Inventory {
    private final Map<String, ItemShelf> shelves = new HashMap<>();

    public void addShelf(String code, Item item, int qty) {
        shelves.put(code, new ItemShelf(code, item, qty));
    }
    public ItemShelf getShelf(String code) { return shelves.get(code); }
}

class ChangeDispenser {
    private final Map<Coin, Integer> coinFloat = new EnumMap<>(Coin.class);

    public synchronized void add(Coin coin, int count) {
        coinFloat.merge(coin, count, Integer::sum);
    }

    // greedy over descending denominations; standard coins make this optimal
    public synchronized boolean canMakeChange(int amount) {
        return tryPlan(amount) != null;
    }

    public synchronized List<Coin> makeChange(int amount) {
        List<Coin> plan = tryPlan(amount);
        if (plan == null) throw new IllegalStateException("cannot make change for " + amount);
        for (Coin c : plan) coinFloat.merge(c, -1, Integer::sum);   // pay out
        return plan;
    }

    private List<Coin> tryPlan(int amount) {
        List<Coin> plan = new ArrayList<>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat.getOrDefault(c, 0);
            while (remaining >= c.value && available > 0) {
                plan.add(c);
                remaining -= c.value;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;   // in cents
    Coin(int value) { this.value = value; }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

std::string coinList(const std::vector<Coin>& coins) {
    std::string out = "[";
    for (size_t i = 0; i < coins.size(); i++) {
        if (i > 0) out += ", ";
        out += coinName(coins[i]);
    }
    return out + "]";
}

class Item {
public:
    Item(std::string code, std::string name, int priceInCents)
        : code_(std::move(code)), name_(std::move(name)), price_(priceInCents) {
        if (priceInCents <= 0) throw std::invalid_argument("price must be positive");
    }
    const std::string& getCode() const { return code_; }
    const std::string& getName() const { return name_; }
    int getPrice() const { return price_; }

private:
    std::string code_, name_;
    int price_;
};

class ItemShelf {
public:
    ItemShelf(std::string code, std::shared_ptr<Item> item, int quantity)
        : code_(std::move(code)), item_(std::move(item)), quantity_(quantity) {}

    std::shared_ptr<Item> getItem() const { return item_; }
    bool isAvailable() { std::lock_guard<std::mutex> l(mu_); return quantity_ > 0; }
    bool tryDispense() {                          // atomic check and decrement
        std::lock_guard<std::mutex> l(mu_);
        if (quantity_ <= 0) return false;
        quantity_--;
        return true;
    }
    void addStock(int count) { std::lock_guard<std::mutex> l(mu_); quantity_ += count; }

private:
    std::string code_;
    std::shared_ptr<Item> item_;
    int quantity_;
    std::mutex mu_;
};

class Inventory {
public:
    void addShelf(const std::string& code, std::shared_ptr<Item> item, int qty) {
        shelves_[code] = std::make_shared<ItemShelf>(code, item, qty);
    }
    std::shared_ptr<ItemShelf> getShelf(const std::string& code) {
        auto it = shelves_.find(code);
        return it == shelves_.end() ? nullptr : it->second;
    }

private:
    std::map<std::string, std::shared_ptr<ItemShelf>> shelves_;
};

class ChangeDispenser {
public:
    void add(Coin coin, int count) { std::lock_guard<std::mutex> l(mu_); coinFloat_[coin] += count; }

    // greedy over descending denominations; standard coins make this optimal
    bool canMakeChange(int amount) { std::lock_guard<std::mutex> l(mu_); return tryPlan(amount).has_value(); }

    std::vector<Coin> makeChange(int amount) {
        std::lock_guard<std::mutex> l(mu_);
        auto plan = tryPlan(amount);
        if (!plan) throw std::runtime_error("cannot make change for " + std::to_string(amount));
        for (Coin c : *plan) coinFloat_[c]--;    // pay out
        return *plan;
    }

private:
    std::optional<std::vector<Coin>> tryPlan(int amount) {
        std::vector<Coin> plan;
        int remaining = amount;
        std::vector<Coin> byValueDesc = { Coin::FIVE, Coin::ONE, Coin::QUARTER, Coin::DIME, Coin::NICKEL, Coin::PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat_.count(c) ? coinFloat_[c] : 0;
            while (remaining >= static_cast<int>(c) && available > 0) {
                plan.push_back(c);
                remaining -= static_cast<int>(c);
                available--;
            }
        }
        if (remaining == 0) return plan;
        return std::nullopt;
    }

    std::map<Coin, int> coinFloat_;
    std::mutex mu_;
};

class VendingMachine;

class InvalidSelectionException : public std::runtime_error {
public:
    explicit InvalidSelectionException(const std::string& code) : std::runtime_error("invalid selection " + code) {}
};
class OutOfStockException : public std::runtime_error {
public:
    explicit OutOfStockException(const std::string& code) : std::runtime_error("out of stock " + code) {}
};
class InsufficientBalanceException : public std::runtime_error {
public:
    InsufficientBalanceException(int price, int balance)
        : std::runtime_error("need " + std::to_string(price) + ", have " + std::to_string(balance)) {}
};
class ChangeUnavailableException : public std::runtime_error {
public:
    ChangeUnavailableException() : std::runtime_error("change unavailable") {}
};

struct State {
    virtual void insertMoney(VendingMachine& m, Coin coin) = 0;
    virtual void selectItem(VendingMachine& m, const std::string& code) = 0;
    virtual void dispense(VendingMachine& m) = 0;
    virtual void refund(VendingMachine& m) = 0;
    virtual ~State() = default;
};

class IdleState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;   // first money starts a session
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Insert money first"); }
    void dispense(VendingMachine&) override { throw std::runtime_error("Nothing selected"); }
    void refund(VendingMachine&) override { throw std::runtime_error("No money to refund"); }
};

class HasMoneyState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;    // keep accepting money
    void selectItem(VendingMachine& m, const std::string& code) override;
    void dispense(VendingMachine&) override { throw std::runtime_error("Select an item first"); }
    void refund(VendingMachine& m) override;
};

class DispenseState : public State {
public:
    void insertMoney(VendingMachine&, Coin) override { throw std::runtime_error("Dispensing in progress"); }
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Already dispensing"); }
    void dispense(VendingMachine& m) override;                  // atomic last-item guard
    void refund(VendingMachine& m) override;
};

class VendingMachine {
public:
    VendingMachine() : state_(std::make_shared<IdleState>()) {}

    // buyer facing, all delegated to the current state
    void insertMoney(Coin c) { state_->insertMoney(*this, c); }
    void selectItem(const std::string& code) { state_->selectItem(*this, code); }
    void dispense() { state_->dispense(*this); }
    void refund() { state_->refund(*this); }

    // operator facing
    void restock(const std::string& code, int count) { inventory_.getShelf(code)->addStock(count); }
    void refillCoins(Coin c, int count) { dispenser_.add(c, count); }

    // callbacks used by states
    void setState(std::shared_ptr<State> s) { state_ = std::move(s); }
    void addBalance(Coin c) { balance_ += static_cast<int>(c); dispenser_.add(c, 1); }
    int getBalance() const { return balance_; }
    Inventory& getInventory() { return inventory_; }
    ChangeDispenser& getDispenser() { return dispenser_; }
    void setSelected(const std::string& code) { selectedCode_ = code; }
    const std::string& getSelected() const { return selectedCode_; }
    void reset() { balance_ = 0; selectedCode_.clear(); }
    void refundBalance() { deliver(nullptr, dispenser_.makeChange(balance_)); reset(); }
    void deliver(std::shared_ptr<Item> item, const std::vector<Coin>& change) {
        if (item) std::cout << "Dispensed: " << item->getName() << "\n";
        if (!change.empty()) std::cout << "Change: " << coinList(change) << "\n";
    }

private:
    std::shared_ptr<State> state_;
    Inventory inventory_;
    ChangeDispenser dispenser_;
    int balance_ = 0;                        // cents
    std::string selectedCode_;
};

void IdleState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
    m.setState(std::make_shared<HasMoneyState>());
}

void HasMoneyState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
}

void HasMoneyState::selectItem(VendingMachine& m, const std::string& code) {
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf) throw InvalidSelectionException(code);
    if (!shelf->isAvailable()) throw OutOfStockException(code);
    int price = shelf->getItem()->getPrice();
    if (m.getBalance() < price)
        throw InsufficientBalanceException(price, m.getBalance());
    if (!m.getDispenser().canMakeChange(m.getBalance() - price))
        throw ChangeUnavailableException();
    m.setSelected(code);
    m.setState(std::make_shared<DispenseState>());
}

void HasMoneyState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::dispense(VendingMachine& m) {
    std::string code = m.getSelected();
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf->tryDispense()) {
        m.refundBalance();
        m.setState(std::make_shared<IdleState>());
        throw OutOfStockException(code);
    }
    int change = m.getBalance() - shelf->getItem()->getPrice();
    std::vector<Coin> coins = m.getDispenser().makeChange(change);
    m.deliver(shelf->getItem(), coins);
    m.reset();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

template <typename Action>
void attempt(Action action) {
    try {
        action();
    } catch (const std::exception& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
}

int main() {
    VendingMachine m;
    m.getInventory().addShelf("A1", std::make_shared<Item>("A1", "Coke", 125), 1);
    m.refillCoins(Coin::QUARTER, 10);

    attempt([&] { m.selectItem("A1"); });
    m.insertMoney(Coin::ONE);
    attempt([&] { m.selectItem("A1"); });
    m.insertMoney(Coin::QUARTER);
    m.insertMoney(Coin::QUARTER);
    m.selectItem("A1");
    attempt([&] { m.insertMoney(Coin::ONE); });
    m.dispense();

    m.insertMoney(Coin::ONE);
    attempt([&] { m.selectItem("A1"); });
    attempt([&] { m.selectItem("Z9"); });
    m.refund();
    attempt([&] { m.refund(); });
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import Dict, List, Optional


class InvalidSelectionException(Exception):
    def __init__(self, code: str): super().__init__(f"invalid selection {code}")


class OutOfStockException(Exception):
    def __init__(self, code: str): super().__init__(f"out of stock {code}")


class InsufficientBalanceException(Exception):
    def __init__(self, price: int, balance: int): super().__init__(f"need {price}, have {balance}")


class ChangeUnavailableException(Exception):
    def __init__(self): super().__init__("change unavailable")


class State:
    def insert_money(self, m: "VendingMachine", coin: "Coin") -> None: ...
    def select_item(self, m: "VendingMachine", code: str) -> None: ...
    def dispense(self, m: "VendingMachine") -> None: ...
    def refund(self, m: "VendingMachine") -> None: ...


class IdleState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)
        m.set_state(HasMoneyState())          # first money starts a session

    def select_item(self, m, code): raise RuntimeError("Insert money first")
    def dispense(self, m): raise RuntimeError("Nothing selected")
    def refund(self, m): raise RuntimeError("No money to refund")


class HasMoneyState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)                    # keep accepting money

    def select_item(self, m, code):
        shelf = m.get_inventory().get_shelf(code)
        if shelf is None:
            raise InvalidSelectionException(code)
        if not shelf.is_available():
            raise OutOfStockException(code)
        price = shelf.get_item().get_price()
        if m.get_balance() < price:
            raise InsufficientBalanceException(price, m.get_balance())
        if not m.get_dispenser().can_make_change(m.get_balance() - price):
            raise ChangeUnavailableException()
        m.set_selected(code)
        m.set_state(DispenseState())

    def dispense(self, m): raise RuntimeError("Select an item first")

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class DispenseState(State):
    def insert_money(self, m, coin): raise RuntimeError("Dispensing in progress")
    def select_item(self, m, code): raise RuntimeError("Already dispensing")

    def dispense(self, m):
        code = m.get_selected()
        shelf = m.get_inventory().get_shelf(code)
        if not shelf.try_dispense():           # atomic last-item guard
            m.refund_balance()
            m.set_state(IdleState())
            raise OutOfStockException(code)
        change = m.get_balance() - shelf.get_item().get_price()
        coins = m.get_dispenser().make_change(change)
        m.deliver(shelf.get_item(), coins)
        m.reset()
        m.set_state(IdleState())

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class Item:
    def __init__(self, code: str, name: str, price_in_cents: int):
        if price_in_cents <= 0:
            raise ValueError("price must be positive")
        self._code = code
        self._name = name
        self._price = price_in_cents

    def get_code(self) -> str: return self._code
    def get_name(self) -> str: return self._name
    def get_price(self) -> int: return self._price


class ItemShelf:
    def __init__(self, code: str, item: Item, quantity: int):
        self._code = code
        self._item = item
        self._quantity = quantity
        self._lock = threading.Lock()

    def get_item(self) -> Item: return self._item

    def is_available(self) -> bool:
        with self._lock:
            return self._quantity > 0

    def try_dispense(self) -> bool:              # atomic check and decrement
        with self._lock:
            if self._quantity <= 0:
                return False
            self._quantity -= 1
            return True

    def add_stock(self, count: int) -> None:
        with self._lock:
            self._quantity += count


class Inventory:
    def __init__(self):
        self._shelves: Dict[str, ItemShelf] = {}

    def add_shelf(self, code: str, item: Item, qty: int) -> None:
        self._shelves[code] = ItemShelf(code, item, qty)

    def get_shelf(self, code: str) -> Optional[ItemShelf]:
        return self._shelves.get(code)


class ChangeDispenser:
    def __init__(self):
        self._coin_float: Dict[Coin, int] = {}
        self._lock = threading.Lock()

    def add(self, coin: Coin, count: int) -> None:
        with self._lock:
            self._coin_float[coin] = self._coin_float.get(coin, 0) + count

    # greedy over descending denominations; standard coins make this optimal
    def can_make_change(self, amount: int) -> bool:
        with self._lock:
            return self._try_plan(amount) is not None

    def make_change(self, amount: int) -> List[Coin]:
        with self._lock:
            plan = self._try_plan(amount)
            if plan is None:
                raise RuntimeError(f"cannot make change for {amount}")
            for c in plan:
                self._coin_float[c] -= 1     # pay out
            return plan

    def _try_plan(self, amount: int) -> Optional[List[Coin]]:
        plan: List[Coin] = []
        remaining = amount
        by_value_desc = [Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY]
        for c in by_value_desc:
            available = self._coin_float.get(c, 0)
            while remaining >= c.value and available > 0:
                plan.append(c)
                remaining -= c.value
                available -= 1
        return plan if remaining == 0 else None


class VendingMachine:
    def __init__(self):
        self._state: State = IdleState()
        self._inventory = Inventory()
        self._dispenser = ChangeDispenser()
        self._balance = 0                          # cents
        self._selected_code: Optional[str] = None

    # buyer facing, all delegated to the current state
    def insert_money(self, c: Coin) -> None: self._state.insert_money(self, c)
    def select_item(self, code: str) -> None: self._state.select_item(self, code)
    def dispense(self) -> None: self._state.dispense(self)
    def refund(self) -> None: self._state.refund(self)

    # operator facing
    def restock(self, code: str, count: int) -> None: self._inventory.get_shelf(code).add_stock(count)
    def refill_coins(self, c: Coin, count: int) -> None: self._dispenser.add(c, count)

    # callbacks used by states
    def set_state(self, s: "State") -> None: self._state = s
    def add_balance(self, c: Coin) -> None:
        self._balance += c.value
        self._dispenser.add(c, 1)
    def get_balance(self) -> int: return self._balance
    def get_inventory(self) -> Inventory: return self._inventory
    def get_dispenser(self) -> ChangeDispenser: return self._dispenser
    def set_selected(self, code: str) -> None: self._selected_code = code
    def get_selected(self) -> str: return self._selected_code
    def reset(self) -> None:
        self._balance = 0
        self._selected_code = None
    def refund_balance(self) -> None:
        self.deliver(None, self._dispenser.make_change(self._balance))
        self.reset()
    def deliver(self, item: Optional["Item"], change: List[Coin]) -> None:
        if item is not None:
            print(f"Dispensed: {item.get_name()}")
        if change:
            print("Change: [" + ", ".join(c.name for c in change) + "]")


def attempt(action) -> None:
    try:
        action()
    except Exception as e:
        print(f"Rejected: {e}")


def main() -> None:
    m = VendingMachine()
    m.get_inventory().add_shelf("A1", Item("A1", "Coke", 125), 1)
    m.refill_coins(Coin.QUARTER, 10)

    attempt(lambda: m.select_item("A1"))
    m.insert_money(Coin.ONE)
    attempt(lambda: m.select_item("A1"))
    m.insert_money(Coin.QUARTER)
    m.insert_money(Coin.QUARTER)
    m.select_item("A1")
    attempt(lambda: m.insert_money(Coin.ONE))
    m.dispense()

    m.insert_money(Coin.ONE)
    attempt(lambda: m.select_item("A1"))
    attempt(lambda: m.select_item("Z9"))
    m.refund()
    attempt(lambda: m.refund())


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        VendingMachine m = new VendingMachine();
        m.Inventory.AddShelf("A1", new Item("A1", "Coke", 125), 1);
        m.RefillCoins(Coin.QUARTER, 10);

        Attempt(() => m.SelectItem("A1"));
        m.InsertMoney(Coin.ONE);
        Attempt(() => m.SelectItem("A1"));
        m.InsertMoney(Coin.QUARTER);
        m.InsertMoney(Coin.QUARTER);
        m.SelectItem("A1");
        Attempt(() => m.InsertMoney(Coin.ONE));
        m.Dispense();

        m.InsertMoney(Coin.ONE);
        Attempt(() => m.SelectItem("A1"));
        Attempt(() => m.SelectItem("Z9"));
        m.Refund();
        Attempt(() => m.Refund());
    }

    static void Attempt(Action action)
    {
        try
        {
            action();
        }
        catch (Exception e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

class InvalidSelectionException : Exception
{
    public InvalidSelectionException(string code) : base("invalid selection " + code) { }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string code) : base("out of stock " + code) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(int price, int balance) : base("need " + price + ", have " + balance) { }
}

class ChangeUnavailableException : Exception
{
    public ChangeUnavailableException() : base("change unavailable") { }
}

interface State
{
    void InsertMoney(VendingMachine m, Coin coin);
    void SelectItem(VendingMachine m, string code);
    void Dispense(VendingMachine m);
    void Refund(VendingMachine m);
}

class IdleState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
        m.SetState(new HasMoneyState());
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Insert money first");
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Nothing selected");
    }

    public void Refund(VendingMachine m)
    {
        throw new InvalidOperationException("No money to refund");
    }
}

class HasMoneyState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
    }

    public void SelectItem(VendingMachine m, string code)
    {
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.IsAvailable()) throw new OutOfStockException(code);
        int price = shelf.Item.Price;
        if (m.Balance < price)
            throw new InsufficientBalanceException(price, m.Balance);
        if (!m.Dispenser.CanMakeChange(m.Balance - price))
            throw new ChangeUnavailableException();
        m.SelectedCode = code;
        m.SetState(new DispenseState());
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Select an item first");
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class DispenseState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        throw new InvalidOperationException("Dispensing in progress");
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Already dispensing");
    }

    public void Dispense(VendingMachine m)
    {
        string code = m.SelectedCode;
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (!shelf.TryDispense())
        {
            m.RefundBalance();
            m.SetState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.Balance - shelf.Item.Price;
        List<Coin> coins = m.Dispenser.MakeChange(change);
        m.Deliver(shelf.Item, coins);
        m.Reset();
        m.SetState(new IdleState());
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

sealed class Item
{
    private readonly string code;
    private readonly string name;
    private readonly int priceInCents;

    public Item(string code, string name, int priceInCents)
    {
        if (priceInCents <= 0) throw new ArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }

    public string Code { get { return code; } }
    public string Name { get { return name; } }
    public int Price { get { return priceInCents; } }
}

class ItemShelf
{
    private readonly object sync = new object();
    private readonly string code;
    private readonly Item item;
    private int quantity;

    public ItemShelf(string code, Item item, int quantity)
    {
        this.code = code;
        this.item = item;
        this.quantity = quantity;
    }

    public Item Item { get { return item; } }

    public bool IsAvailable()
    {
        lock (sync) { return quantity > 0; }
    }

    public bool TryDispense()
    {
        lock (sync)
        {
            if (quantity <= 0) return false;
            quantity--;
            return true;
        }
    }

    public void AddStock(int count)
    {
        lock (sync) { quantity += count; }
    }
}

class Inventory
{
    private readonly Dictionary<string, ItemShelf> shelves = new Dictionary<string, ItemShelf>();

    public void AddShelf(string code, Item item, int qty)
    {
        shelves[code] = new ItemShelf(code, item, qty);
    }

    public ItemShelf GetShelf(string code)
    {
        ItemShelf shelf;
        return shelves.TryGetValue(code, out shelf) ? shelf : null;
    }
}

class ChangeDispenser
{
    private readonly object sync = new object();
    private readonly Dictionary<Coin, int> coinFloat = new Dictionary<Coin, int>();

    public void Add(Coin coin, int count)
    {
        lock (sync)
        {
            int current;
            coinFloat.TryGetValue(coin, out current);
            coinFloat[coin] = current + count;
        }
    }

    public bool CanMakeChange(int amount)
    {
        lock (sync) { return TryPlan(amount) != null; }
    }

    public List<Coin> MakeChange(int amount)
    {
        lock (sync)
        {
            List<Coin> plan = TryPlan(amount);
            if (plan == null) throw new InvalidOperationException("cannot make change for " + amount);
            foreach (Coin c in plan) coinFloat[c] = coinFloat[c] - 1;
            return plan;
        }
    }

    private List<Coin> TryPlan(int amount)
    {
        List<Coin> plan = new List<Coin>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        foreach (Coin c in byValueDesc)
        {
            int available;
            coinFloat.TryGetValue(c, out available);
            while (remaining >= (int)c && available > 0)
            {
                plan.Add(c);
                remaining -= (int)c;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

class VendingMachine
{
    private State state = new IdleState();
    private readonly Inventory inventory = new Inventory();
    private readonly ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;
    private string selectedCode;

    public void InsertMoney(Coin c) { state.InsertMoney(this, c); }
    public void SelectItem(string code) { state.SelectItem(this, code); }
    public void Dispense() { state.Dispense(this); }
    public void Refund() { state.Refund(this); }

    public void Restock(string code, int count) { inventory.GetShelf(code).AddStock(count); }
    public void RefillCoins(Coin c, int count) { dispenser.Add(c, count); }

    internal void SetState(State s) { state = s; }

    internal void AddBalance(Coin c)
    {
        balance += (int)c;
        dispenser.Add(c, 1);
    }

    internal int Balance { get { return balance; } }
    internal Inventory Inventory { get { return inventory; } }
    internal ChangeDispenser Dispenser { get { return dispenser; } }

    internal string SelectedCode
    {
        get { return selectedCode; }
        set { selectedCode = value; }
    }

    internal void Reset()
    {
        balance = 0;
        selectedCode = null;
    }

    internal void RefundBalance()
    {
        Deliver(null, dispenser.MakeChange(balance));
        Reset();
    }

    internal void Deliver(Item item, List<Coin> change)
    {
        if (item != null) Console.WriteLine("Dispensed: " + item.Name);
        if (change.Count > 0) Console.WriteLine("Change: [" + string.Join(", ", change) + "]");
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
	"sync"
)

type InvalidSelectionError struct{ code string }

func (e *InvalidSelectionError) Error() string { return "invalid selection " + e.code }

type OutOfStockError struct{ code string }

func (e *OutOfStockError) Error() string { return "out of stock " + e.code }

type InsufficientBalanceError struct{ price, balance int }

func (e *InsufficientBalanceError) Error() string {
	return fmt.Sprintf("need %d, have %d", e.price, e.balance)
}

type ChangeUnavailableError struct{}

func (e *ChangeUnavailableError) Error() string { return "change unavailable" }

type State interface {
	InsertMoney(m *VendingMachine, coin Coin) error
	SelectItem(m *VendingMachine, code string) error
	Dispense(m *VendingMachine) error
	Refund(m *VendingMachine) error
}

type IdleState struct{}

func (IdleState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	m.setState(HasMoneyState{})
	return nil
}

func (IdleState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Insert money first")
}

func (IdleState) Dispense(m *VendingMachine) error {
	return errors.New("Nothing selected")
}

func (IdleState) Refund(m *VendingMachine) error {
	return errors.New("No money to refund")
}

type HasMoneyState struct{}

func (HasMoneyState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	return nil
}

func (HasMoneyState) SelectItem(m *VendingMachine, code string) error {
	shelf := m.Inventory().GetShelf(code)
	if shelf == nil {
		return &InvalidSelectionError{code}
	}
	if !shelf.IsAvailable() {
		return &OutOfStockError{code}
	}
	price := shelf.Item().Price()
	if m.getBalance() < price {
		return &InsufficientBalanceError{price, m.getBalance()}
	}
	if !m.Dispenser().CanMakeChange(m.getBalance() - price) {
		return &ChangeUnavailableError{}
	}
	m.setSelected(code)
	m.setState(DispenseState{})
	return nil
}

func (HasMoneyState) Dispense(m *VendingMachine) error {
	return errors.New("Select an item first")
}

func (HasMoneyState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type DispenseState struct{}

func (DispenseState) InsertMoney(m *VendingMachine, coin Coin) error {
	return errors.New("Dispensing in progress")
}

func (DispenseState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Already dispensing")
}

func (DispenseState) Dispense(m *VendingMachine) error {
	code := m.getSelected()
	shelf := m.Inventory().GetShelf(code)
	if !shelf.TryDispense() {
		if err := m.refundBalance(); err != nil {
			return err
		}
		m.setState(IdleState{})
		return &OutOfStockError{code}
	}
	change := m.getBalance() - shelf.Item().Price()
	coins, err := m.Dispenser().MakeChange(change)
	if err != nil {
		return err
	}
	m.deliver(shelf.Item(), coins)
	m.reset()
	m.setState(IdleState{})
	return nil
}

func (DispenseState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

func formatCoins(coins []Coin) string {
	names := make([]string, len(coins))
	for i, c := range coins {
		names[i] = c.String()
	}
	return "[" + strings.Join(names, ", ") + "]"
}

type Item struct {
	code         string
	name         string
	priceInCents int
}

func NewItem(code, name string, priceInCents int) (*Item, error) {
	if priceInCents <= 0 {
		return nil, errors.New("price must be positive")
	}
	return &Item{code: code, name: name, priceInCents: priceInCents}, nil
}

func (i *Item) Code() string { return i.code }
func (i *Item) Name() string { return i.name }
func (i *Item) Price() int   { return i.priceInCents }

type ItemShelf struct {
	mu       sync.Mutex
	code     string
	item     *Item
	quantity int
}

func NewItemShelf(code string, item *Item, quantity int) *ItemShelf {
	return &ItemShelf{code: code, item: item, quantity: quantity}
}

func (s *ItemShelf) Item() *Item { return s.item }

func (s *ItemShelf) IsAvailable() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quantity > 0
}

func (s *ItemShelf) TryDispense() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.quantity <= 0 {
		return false
	}
	s.quantity--
	return true
}

func (s *ItemShelf) AddStock(count int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.quantity += count
}

type Inventory struct {
	shelves map[string]*ItemShelf
}

func NewInventory() *Inventory {
	return &Inventory{shelves: make(map[string]*ItemShelf)}
}

func (inv *Inventory) AddShelf(code string, item *Item, qty int) {
	inv.shelves[code] = NewItemShelf(code, item, qty)
}

func (inv *Inventory) GetShelf(code string) *ItemShelf { return inv.shelves[code] }

type ChangeDispenser struct {
	mu        sync.Mutex
	coinFloat map[Coin]int
}

func NewChangeDispenser() *ChangeDispenser {
	return &ChangeDispenser{coinFloat: make(map[Coin]int)}
}

func (d *ChangeDispenser) Add(coin Coin, count int) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.coinFloat[coin] += count
}

func (d *ChangeDispenser) CanMakeChange(amount int) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	_, ok := d.tryPlan(amount)
	return ok
}

func (d *ChangeDispenser) MakeChange(amount int) ([]Coin, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan, ok := d.tryPlan(amount)
	if !ok {
		return nil, fmt.Errorf("cannot make change for %d", amount)
	}
	for _, c := range plan {
		d.coinFloat[c]--
	}
	return plan, nil
}

func (d *ChangeDispenser) tryPlan(amount int) ([]Coin, bool) {
	plan := []Coin{}
	remaining := amount
	byValueDesc := []Coin{Five, One, Quarter, Dime, Nickel, Penny}
	for _, c := range byValueDesc {
		available := d.coinFloat[c]
		for remaining >= c.Value() && available > 0 {
			plan = append(plan, c)
			remaining -= c.Value()
			available--
		}
	}
	return plan, remaining == 0
}

type VendingMachine struct {
	state        State
	inventory    *Inventory
	dispenser    *ChangeDispenser
	balance      int
	selectedCode string
}

func NewVendingMachine() *VendingMachine {
	return &VendingMachine{
		state:     IdleState{},
		inventory: NewInventory(),
		dispenser: NewChangeDispenser(),
	}
}

func (m *VendingMachine) InsertMoney(c Coin) error     { return m.state.InsertMoney(m, c) }
func (m *VendingMachine) SelectItem(code string) error { return m.state.SelectItem(m, code) }
func (m *VendingMachine) Dispense() error              { return m.state.Dispense(m) }
func (m *VendingMachine) Refund() error                { return m.state.Refund(m) }

func (m *VendingMachine) Restock(code string, count int) { m.inventory.GetShelf(code).AddStock(count) }
func (m *VendingMachine) RefillCoins(c Coin, count int)  { m.dispenser.Add(c, count) }

func (m *VendingMachine) setState(s State) { m.state = s }

func (m *VendingMachine) addBalance(c Coin) {
	m.balance += c.Value()
	m.dispenser.Add(c, 1)
}

func (m *VendingMachine) getBalance() int             { return m.balance }
func (m *VendingMachine) Inventory() *Inventory       { return m.inventory }
func (m *VendingMachine) Dispenser() *ChangeDispenser { return m.dispenser }
func (m *VendingMachine) setSelected(code string)     { m.selectedCode = code }
func (m *VendingMachine) getSelected() string         { return m.selectedCode }

func (m *VendingMachine) reset() {
	m.balance = 0
	m.selectedCode = ""
}

func (m *VendingMachine) refundBalance() error {
	coins, err := m.dispenser.MakeChange(m.balance)
	if err != nil {
		return err
	}
	m.deliver(nil, coins)
	m.reset()
	return nil
}

func (m *VendingMachine) deliver(item *Item, change []Coin) {
	if item != nil {
		fmt.Println("Dispensed: " + item.Name())
	}
	if len(change) > 0 {
		fmt.Println("Change: " + formatCoins(change))
	}
}

func attempt(err error) {
	if err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

func main() {
	m := NewVendingMachine()
	coke, _ := NewItem("A1", "Coke", 125)
	m.Inventory().AddShelf("A1", coke, 1)
	m.RefillCoins(Quarter, 10)

	attempt(m.SelectItem("A1"))
	attempt(m.InsertMoney(One))
	attempt(m.SelectItem("A1"))
	attempt(m.InsertMoney(Quarter))
	attempt(m.InsertMoney(Quarter))
	attempt(m.SelectItem("A1"))
	attempt(m.InsertMoney(One))
	attempt(m.Dispense())

	attempt(m.InsertMoney(One))
	attempt(m.SelectItem("A1"))
	attempt(m.SelectItem("Z9"))
	attempt(m.Refund())
	attempt(m.Refund())
}

```

### 23.5 Payment strategies

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentStrategy cash = new CashPayment();
        PaymentStrategy card = new CardPayment("tok_visa_4242");
        System.out.println("Cash paid 125: " + (cash.pay(125) ? "yes" : "no"));
        System.out.println("Card paid 250: " + (card.pay(250) ? "yes" : "no"));
    }
}

interface PaymentStrategy {
    boolean pay(int amountInCents);
}

class CashPayment implements PaymentStrategy {
    public boolean pay(int amountInCents) { return true; }   // coins already inside
}

class CardPayment implements PaymentStrategy {
    private final String cardToken;
    public CardPayment(String cardToken) { this.cardToken = cardToken; }
    public boolean pay(int amountInCents) {
        return CardGateway.charge(cardToken, amountInCents);  // external call
    }
}

class CardGateway {
    static boolean charge(String cardToken, int amountInCents) {
        System.out.println("Charging " + amountInCents + " cents to " + cardToken);
        return true;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

struct PaymentStrategy {
    virtual bool pay(int amountInCents) = 0;
    virtual ~PaymentStrategy() = default;
};

class CardGateway {
public:
    static bool charge(const std::string& token, int amountInCents) {
        std::cout << "Charging " << amountInCents << " cents to " << token << "\n";
        return true;
    }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(int) override { return true; }    // coins already inside
};

class CardPayment : public PaymentStrategy {
public:
    explicit CardPayment(std::string cardToken) : cardToken_(std::move(cardToken)) {}
    bool pay(int amountInCents) override { return CardGateway::charge(cardToken_, amountInCents); }  // external call

private:
    std::string cardToken_;
};

int main() {
    CashPayment cashPayment;
    CardPayment cardPayment("tok_visa_4242");
    PaymentStrategy& cash = cashPayment;
    PaymentStrategy& card = cardPayment;
    std::cout << "Cash paid 125: " << (cash.pay(125) ? "yes" : "no") << "\n";
    bool cardPaid = card.pay(250);
    std::cout << "Card paid 250: " << (cardPaid ? "yes" : "no") << "\n";
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount_in_cents: int) -> bool: ...


class CardGateway:
    @staticmethod
    def charge(token: str, amount_in_cents: int) -> bool:
        print(f"Charging {amount_in_cents} cents to {token}")
        return True


class CashPayment(PaymentStrategy):
    def pay(self, amount_in_cents: int) -> bool:
        return True   # coins already inside


class CardPayment(PaymentStrategy):
    def __init__(self, card_token: str):
        self._card_token = card_token

    def pay(self, amount_in_cents: int) -> bool:
        return CardGateway.charge(self._card_token, amount_in_cents)   # external call


def main() -> None:
    cash: PaymentStrategy = CashPayment()
    card: PaymentStrategy = CardPayment("tok_visa_4242")
    print(f"Cash paid 125: {'yes' if cash.pay(125) else 'no'}")
    print(f"Card paid 250: {'yes' if card.pay(250) else 'no'}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        PaymentStrategy cash = new CashPayment();
        PaymentStrategy card = new CardPayment("tok_visa_4242");
        Console.WriteLine("Cash paid 125: " + (cash.Pay(125) ? "yes" : "no"));
        bool cardPaid = card.Pay(250);
        Console.WriteLine("Card paid 250: " + (cardPaid ? "yes" : "no"));
    }
}

interface PaymentStrategy
{
    bool Pay(int amountInCents);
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
        Console.WriteLine("Charging " + amountInCents + " cents to " + cardToken);
        return true;
    }
}

```

**go**

```go
package main

import "fmt"

type PaymentStrategy interface {
	Pay(amountInCents int) bool
}

type CashPayment struct{}

func (CashPayment) Pay(amountInCents int) bool { return true } // coins already inside

type CardPayment struct {
	cardToken string
}

func NewCardPayment(cardToken string) *CardPayment {
	return &CardPayment{cardToken: cardToken}
}

func (p *CardPayment) Pay(amountInCents int) bool {
	return chargeCard(p.cardToken, amountInCents) // external call
}

func chargeCard(cardToken string, amountInCents int) bool {
	fmt.Printf("Charging %d cents to %s\n", amountInCents, cardToken)
	return true
}

func yesNo(ok bool) string {
	if ok {
		return "yes"
	}
	return "no"
}

func main() {
	var cash PaymentStrategy = CashPayment{}
	var card PaymentStrategy = NewCardPayment("tok_visa_4242")
	fmt.Println("Cash paid 125: " + yesNo(cash.Pay(125)))
	fmt.Println("Card paid 250: " + yesNo(card.Pay(250)))
}

```

### 23.6 The VendingMachine context

**java**

```java
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        VendingMachine m = new VendingMachine();
        m.getInventory().addShelf("B2", new Item("B2", "Chips", 150), 0);
        m.restock("B2", 2);
        m.refillCoins(Coin.QUARTER, 4);

        m.insertMoney(Coin.ONE);
        m.insertMoney(Coin.ONE);
        System.out.println("Balance: " + m.getBalance());
        m.selectItem("B2");
        m.dispense();

        m.insertMoney(Coin.ONE);
        m.refund();
        System.out.println("Balance after refund: " + m.getBalance());
    }
}

class VendingMachine {
    private State state = new IdleState();
    private final Inventory inventory = new Inventory();
    private final ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;                     // cents
    private String selectedCode;

    // buyer facing, all delegated to the current state
    public void insertMoney(Coin c) { state.insertMoney(this, c); }
    public void selectItem(String code) { state.selectItem(this, code); }
    public void dispense() { state.dispense(this); }
    public void refund() { state.refund(this); }

    // operator facing
    public void restock(String code, int count) { inventory.getShelf(code).addStock(count); }
    public void refillCoins(Coin c, int count) { dispenser.add(c, count); }

    // callbacks used by states
    void setState(State s) { this.state = s; }
    void addBalance(Coin c) { balance += c.value; dispenser.add(c, 1); }
    int getBalance() { return balance; }
    Inventory getInventory() { return inventory; }
    ChangeDispenser getDispenser() { return dispenser; }
    void setSelected(String code) { this.selectedCode = code; }
    String getSelected() { return selectedCode; }
    void reset() { balance = 0; selectedCode = null; }
    void refundBalance() { deliver(null, dispenser.makeChange(balance)); reset(); }
    void deliver(Item item, List<Coin> change) {
        if (item != null) System.out.println("Dispensed: " + item.getName());
        if (!change.isEmpty()) System.out.println("Change: " + change);
    }
}

interface State {
    void insertMoney(VendingMachine m, Coin coin);
    void selectItem(VendingMachine m, String code);
    void dispense(VendingMachine m);
    void refund(VendingMachine m);
}

class IdleState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);
        m.setState(new HasMoneyState());        // first money starts a session
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Insert money first");
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Nothing selected");
    }
    public void refund(VendingMachine m) {
        throw new IllegalStateException("No money to refund");
    }
}

class HasMoneyState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);                      // keep accepting money
    }
    public void selectItem(VendingMachine m, String code) {
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.isAvailable()) throw new OutOfStockException(code);
        int price = shelf.getItem().getPrice();
        if (m.getBalance() < price)
            throw new InsufficientBalanceException(price, m.getBalance());
        if (!m.getDispenser().canMakeChange(m.getBalance() - price))
            throw new ChangeUnavailableException();
        m.setSelected(code);
        m.setState(new DispenseState());
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Select an item first");
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class DispenseState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        throw new IllegalStateException("Dispensing in progress");
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Already dispensing");
    }
    public void dispense(VendingMachine m) {
        String code = m.getSelected();
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (!shelf.tryDispense()) {              // atomic last-item guard
            m.refundBalance();
            m.setState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.getBalance() - shelf.getItem().getPrice();
        List<Coin> coins = m.getDispenser().makeChange(change);
        m.deliver(shelf.getItem(), coins);
        m.reset();
        m.setState(new IdleState());
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class InvalidSelectionException extends RuntimeException {
    InvalidSelectionException(String code) { super("invalid selection " + code); }
}

class OutOfStockException extends RuntimeException {
    OutOfStockException(String code) { super("out of stock " + code); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(int price, int balance) { super("need " + price + ", have " + balance); }
}

class ChangeUnavailableException extends RuntimeException {
    ChangeUnavailableException() { super("change unavailable"); }
}

final class Item {
    private final String code;
    private final String name;
    private final int priceInCents;

    public Item(String code, String name, int priceInCents) {
        if (priceInCents <= 0) throw new IllegalArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }
    public String getCode() { return code; }
    public String getName() { return name; }
    public int getPrice() { return priceInCents; }
}

class ItemShelf {
    private final String code;
    private final Item item;
    private int quantity;

    public ItemShelf(String code, Item item, int quantity) {
        this.code = code; this.item = item; this.quantity = quantity;
    }
    public Item getItem() { return item; }
    public synchronized boolean isAvailable() { return quantity > 0; }
    public synchronized boolean tryDispense() {   // atomic check and decrement
        if (quantity <= 0) return false;
        quantity--;
        return true;
    }
    public synchronized void addStock(int count) { quantity += count; }
}

class Inventory {
    private final Map<String, ItemShelf> shelves = new HashMap<>();

    public void addShelf(String code, Item item, int qty) {
        shelves.put(code, new ItemShelf(code, item, qty));
    }
    public ItemShelf getShelf(String code) { return shelves.get(code); }
}

class ChangeDispenser {
    private final Map<Coin, Integer> coinFloat = new EnumMap<>(Coin.class);

    public synchronized void add(Coin coin, int count) {
        coinFloat.merge(coin, count, Integer::sum);
    }

    // greedy over descending denominations; standard coins make this optimal
    public synchronized boolean canMakeChange(int amount) {
        return tryPlan(amount) != null;
    }

    public synchronized List<Coin> makeChange(int amount) {
        List<Coin> plan = tryPlan(amount);
        if (plan == null) throw new IllegalStateException("cannot make change for " + amount);
        for (Coin c : plan) coinFloat.merge(c, -1, Integer::sum);   // pay out
        return plan;
    }

    private List<Coin> tryPlan(int amount) {
        List<Coin> plan = new ArrayList<>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat.getOrDefault(c, 0);
            while (remaining >= c.value && available > 0) {
                plan.add(c);
                remaining -= c.value;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;   // in cents
    Coin(int value) { this.value = value; }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

std::string coinList(const std::vector<Coin>& coins) {
    std::string out = "[";
    for (size_t i = 0; i < coins.size(); i++) {
        if (i > 0) out += ", ";
        out += coinName(coins[i]);
    }
    return out + "]";
}

class Item {
public:
    Item(std::string code, std::string name, int priceInCents)
        : code_(std::move(code)), name_(std::move(name)), price_(priceInCents) {
        if (priceInCents <= 0) throw std::invalid_argument("price must be positive");
    }
    const std::string& getCode() const { return code_; }
    const std::string& getName() const { return name_; }
    int getPrice() const { return price_; }

private:
    std::string code_, name_;
    int price_;
};

class ItemShelf {
public:
    ItemShelf(std::string code, std::shared_ptr<Item> item, int quantity)
        : code_(std::move(code)), item_(std::move(item)), quantity_(quantity) {}

    std::shared_ptr<Item> getItem() const { return item_; }
    bool isAvailable() { std::lock_guard<std::mutex> l(mu_); return quantity_ > 0; }
    bool tryDispense() {                          // atomic check and decrement
        std::lock_guard<std::mutex> l(mu_);
        if (quantity_ <= 0) return false;
        quantity_--;
        return true;
    }
    void addStock(int count) { std::lock_guard<std::mutex> l(mu_); quantity_ += count; }

private:
    std::string code_;
    std::shared_ptr<Item> item_;
    int quantity_;
    std::mutex mu_;
};

class Inventory {
public:
    void addShelf(const std::string& code, std::shared_ptr<Item> item, int qty) {
        shelves_[code] = std::make_shared<ItemShelf>(code, item, qty);
    }
    std::shared_ptr<ItemShelf> getShelf(const std::string& code) {
        auto it = shelves_.find(code);
        return it == shelves_.end() ? nullptr : it->second;
    }

private:
    std::map<std::string, std::shared_ptr<ItemShelf>> shelves_;
};

class ChangeDispenser {
public:
    void add(Coin coin, int count) { std::lock_guard<std::mutex> l(mu_); coinFloat_[coin] += count; }

    // greedy over descending denominations; standard coins make this optimal
    bool canMakeChange(int amount) { std::lock_guard<std::mutex> l(mu_); return tryPlan(amount).has_value(); }

    std::vector<Coin> makeChange(int amount) {
        std::lock_guard<std::mutex> l(mu_);
        auto plan = tryPlan(amount);
        if (!plan) throw std::runtime_error("cannot make change for " + std::to_string(amount));
        for (Coin c : *plan) coinFloat_[c]--;    // pay out
        return *plan;
    }

private:
    std::optional<std::vector<Coin>> tryPlan(int amount) {
        std::vector<Coin> plan;
        int remaining = amount;
        std::vector<Coin> byValueDesc = { Coin::FIVE, Coin::ONE, Coin::QUARTER, Coin::DIME, Coin::NICKEL, Coin::PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat_.count(c) ? coinFloat_[c] : 0;
            while (remaining >= static_cast<int>(c) && available > 0) {
                plan.push_back(c);
                remaining -= static_cast<int>(c);
                available--;
            }
        }
        if (remaining == 0) return plan;
        return std::nullopt;
    }

    std::map<Coin, int> coinFloat_;
    std::mutex mu_;
};

class VendingMachine;

class InvalidSelectionException : public std::runtime_error {
public:
    explicit InvalidSelectionException(const std::string& code) : std::runtime_error("invalid selection " + code) {}
};
class OutOfStockException : public std::runtime_error {
public:
    explicit OutOfStockException(const std::string& code) : std::runtime_error("out of stock " + code) {}
};
class InsufficientBalanceException : public std::runtime_error {
public:
    InsufficientBalanceException(int price, int balance)
        : std::runtime_error("need " + std::to_string(price) + ", have " + std::to_string(balance)) {}
};
class ChangeUnavailableException : public std::runtime_error {
public:
    ChangeUnavailableException() : std::runtime_error("change unavailable") {}
};

struct State {
    virtual void insertMoney(VendingMachine& m, Coin coin) = 0;
    virtual void selectItem(VendingMachine& m, const std::string& code) = 0;
    virtual void dispense(VendingMachine& m) = 0;
    virtual void refund(VendingMachine& m) = 0;
    virtual ~State() = default;
};

class IdleState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;   // first money starts a session
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Insert money first"); }
    void dispense(VendingMachine&) override { throw std::runtime_error("Nothing selected"); }
    void refund(VendingMachine&) override { throw std::runtime_error("No money to refund"); }
};

class HasMoneyState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;    // keep accepting money
    void selectItem(VendingMachine& m, const std::string& code) override;
    void dispense(VendingMachine&) override { throw std::runtime_error("Select an item first"); }
    void refund(VendingMachine& m) override;
};

class DispenseState : public State {
public:
    void insertMoney(VendingMachine&, Coin) override { throw std::runtime_error("Dispensing in progress"); }
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Already dispensing"); }
    void dispense(VendingMachine& m) override;                  // atomic last-item guard
    void refund(VendingMachine& m) override;
};

class VendingMachine {
public:
    VendingMachine() : state_(std::make_shared<IdleState>()) {}

    // buyer facing, all delegated to the current state
    void insertMoney(Coin c) { state_->insertMoney(*this, c); }
    void selectItem(const std::string& code) { state_->selectItem(*this, code); }
    void dispense() { state_->dispense(*this); }
    void refund() { state_->refund(*this); }

    // operator facing
    void restock(const std::string& code, int count) { inventory_.getShelf(code)->addStock(count); }
    void refillCoins(Coin c, int count) { dispenser_.add(c, count); }

    // callbacks used by states
    void setState(std::shared_ptr<State> s) { state_ = std::move(s); }
    void addBalance(Coin c) { balance_ += static_cast<int>(c); dispenser_.add(c, 1); }
    int getBalance() const { return balance_; }
    Inventory& getInventory() { return inventory_; }
    ChangeDispenser& getDispenser() { return dispenser_; }
    void setSelected(const std::string& code) { selectedCode_ = code; }
    const std::string& getSelected() const { return selectedCode_; }
    void reset() { balance_ = 0; selectedCode_.clear(); }
    void refundBalance() { deliver(nullptr, dispenser_.makeChange(balance_)); reset(); }
    void deliver(std::shared_ptr<Item> item, const std::vector<Coin>& change) {
        if (item) std::cout << "Dispensed: " << item->getName() << "\n";
        if (!change.empty()) std::cout << "Change: " << coinList(change) << "\n";
    }

private:
    std::shared_ptr<State> state_;
    Inventory inventory_;
    ChangeDispenser dispenser_;
    int balance_ = 0;                        // cents
    std::string selectedCode_;
};

void IdleState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
    m.setState(std::make_shared<HasMoneyState>());
}

void HasMoneyState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
}

void HasMoneyState::selectItem(VendingMachine& m, const std::string& code) {
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf) throw InvalidSelectionException(code);
    if (!shelf->isAvailable()) throw OutOfStockException(code);
    int price = shelf->getItem()->getPrice();
    if (m.getBalance() < price)
        throw InsufficientBalanceException(price, m.getBalance());
    if (!m.getDispenser().canMakeChange(m.getBalance() - price))
        throw ChangeUnavailableException();
    m.setSelected(code);
    m.setState(std::make_shared<DispenseState>());
}

void HasMoneyState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::dispense(VendingMachine& m) {
    std::string code = m.getSelected();
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf->tryDispense()) {
        m.refundBalance();
        m.setState(std::make_shared<IdleState>());
        throw OutOfStockException(code);
    }
    int change = m.getBalance() - shelf->getItem()->getPrice();
    std::vector<Coin> coins = m.getDispenser().makeChange(change);
    m.deliver(shelf->getItem(), coins);
    m.reset();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

int main() {
    VendingMachine m;
    m.getInventory().addShelf("B2", std::make_shared<Item>("B2", "Chips", 150), 0);
    m.restock("B2", 2);
    m.refillCoins(Coin::QUARTER, 4);

    m.insertMoney(Coin::ONE);
    m.insertMoney(Coin::ONE);
    std::cout << "Balance: " << m.getBalance() << "\n";
    m.selectItem("B2");
    m.dispense();

    m.insertMoney(Coin::ONE);
    m.refund();
    std::cout << "Balance after refund: " << m.getBalance() << "\n";
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import Dict, List, Optional


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class Item:
    def __init__(self, code: str, name: str, price_in_cents: int):
        if price_in_cents <= 0:
            raise ValueError("price must be positive")
        self._code = code
        self._name = name
        self._price = price_in_cents

    def get_code(self) -> str: return self._code
    def get_name(self) -> str: return self._name
    def get_price(self) -> int: return self._price


class ItemShelf:
    def __init__(self, code: str, item: Item, quantity: int):
        self._code = code
        self._item = item
        self._quantity = quantity
        self._lock = threading.Lock()

    def get_item(self) -> Item: return self._item

    def is_available(self) -> bool:
        with self._lock:
            return self._quantity > 0

    def try_dispense(self) -> bool:              # atomic check and decrement
        with self._lock:
            if self._quantity <= 0:
                return False
            self._quantity -= 1
            return True

    def add_stock(self, count: int) -> None:
        with self._lock:
            self._quantity += count


class Inventory:
    def __init__(self):
        self._shelves: Dict[str, ItemShelf] = {}

    def add_shelf(self, code: str, item: Item, qty: int) -> None:
        self._shelves[code] = ItemShelf(code, item, qty)

    def get_shelf(self, code: str) -> Optional[ItemShelf]:
        return self._shelves.get(code)


class ChangeDispenser:
    def __init__(self):
        self._coin_float: Dict[Coin, int] = {}
        self._lock = threading.Lock()

    def add(self, coin: Coin, count: int) -> None:
        with self._lock:
            self._coin_float[coin] = self._coin_float.get(coin, 0) + count

    # greedy over descending denominations; standard coins make this optimal
    def can_make_change(self, amount: int) -> bool:
        with self._lock:
            return self._try_plan(amount) is not None

    def make_change(self, amount: int) -> List[Coin]:
        with self._lock:
            plan = self._try_plan(amount)
            if plan is None:
                raise RuntimeError(f"cannot make change for {amount}")
            for c in plan:
                self._coin_float[c] -= 1     # pay out
            return plan

    def _try_plan(self, amount: int) -> Optional[List[Coin]]:
        plan: List[Coin] = []
        remaining = amount
        by_value_desc = [Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY]
        for c in by_value_desc:
            available = self._coin_float.get(c, 0)
            while remaining >= c.value and available > 0:
                plan.append(c)
                remaining -= c.value
                available -= 1
        return plan if remaining == 0 else None


class InvalidSelectionException(Exception):
    def __init__(self, code: str): super().__init__(f"invalid selection {code}")


class OutOfStockException(Exception):
    def __init__(self, code: str): super().__init__(f"out of stock {code}")


class InsufficientBalanceException(Exception):
    def __init__(self, price: int, balance: int): super().__init__(f"need {price}, have {balance}")


class ChangeUnavailableException(Exception):
    def __init__(self): super().__init__("change unavailable")


class State:
    def insert_money(self, m: "VendingMachine", coin: "Coin") -> None: ...
    def select_item(self, m: "VendingMachine", code: str) -> None: ...
    def dispense(self, m: "VendingMachine") -> None: ...
    def refund(self, m: "VendingMachine") -> None: ...


class IdleState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)
        m.set_state(HasMoneyState())          # first money starts a session

    def select_item(self, m, code): raise RuntimeError("Insert money first")
    def dispense(self, m): raise RuntimeError("Nothing selected")
    def refund(self, m): raise RuntimeError("No money to refund")


class HasMoneyState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)                    # keep accepting money

    def select_item(self, m, code):
        shelf = m.get_inventory().get_shelf(code)
        if shelf is None:
            raise InvalidSelectionException(code)
        if not shelf.is_available():
            raise OutOfStockException(code)
        price = shelf.get_item().get_price()
        if m.get_balance() < price:
            raise InsufficientBalanceException(price, m.get_balance())
        if not m.get_dispenser().can_make_change(m.get_balance() - price):
            raise ChangeUnavailableException()
        m.set_selected(code)
        m.set_state(DispenseState())

    def dispense(self, m): raise RuntimeError("Select an item first")

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class DispenseState(State):
    def insert_money(self, m, coin): raise RuntimeError("Dispensing in progress")
    def select_item(self, m, code): raise RuntimeError("Already dispensing")

    def dispense(self, m):
        code = m.get_selected()
        shelf = m.get_inventory().get_shelf(code)
        if not shelf.try_dispense():           # atomic last-item guard
            m.refund_balance()
            m.set_state(IdleState())
            raise OutOfStockException(code)
        change = m.get_balance() - shelf.get_item().get_price()
        coins = m.get_dispenser().make_change(change)
        m.deliver(shelf.get_item(), coins)
        m.reset()
        m.set_state(IdleState())

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class VendingMachine:
    def __init__(self):
        self._state: State = IdleState()
        self._inventory = Inventory()
        self._dispenser = ChangeDispenser()
        self._balance = 0                          # cents
        self._selected_code: Optional[str] = None

    # buyer facing, all delegated to the current state
    def insert_money(self, c: Coin) -> None: self._state.insert_money(self, c)
    def select_item(self, code: str) -> None: self._state.select_item(self, code)
    def dispense(self) -> None: self._state.dispense(self)
    def refund(self) -> None: self._state.refund(self)

    # operator facing
    def restock(self, code: str, count: int) -> None: self._inventory.get_shelf(code).add_stock(count)
    def refill_coins(self, c: Coin, count: int) -> None: self._dispenser.add(c, count)

    # callbacks used by states
    def set_state(self, s: "State") -> None: self._state = s
    def add_balance(self, c: Coin) -> None:
        self._balance += c.value
        self._dispenser.add(c, 1)
    def get_balance(self) -> int: return self._balance
    def get_inventory(self) -> Inventory: return self._inventory
    def get_dispenser(self) -> ChangeDispenser: return self._dispenser
    def set_selected(self, code: str) -> None: self._selected_code = code
    def get_selected(self) -> str: return self._selected_code
    def reset(self) -> None:
        self._balance = 0
        self._selected_code = None
    def refund_balance(self) -> None:
        self.deliver(None, self._dispenser.make_change(self._balance))
        self.reset()
    def deliver(self, item: Optional["Item"], change: List[Coin]) -> None:
        if item is not None:
            print(f"Dispensed: {item.get_name()}")
        if change:
            print("Change: [" + ", ".join(c.name for c in change) + "]")


def main() -> None:
    m = VendingMachine()
    m.get_inventory().add_shelf("B2", Item("B2", "Chips", 150), 0)
    m.restock("B2", 2)
    m.refill_coins(Coin.QUARTER, 4)

    m.insert_money(Coin.ONE)
    m.insert_money(Coin.ONE)
    print(f"Balance: {m.get_balance()}")
    m.select_item("B2")
    m.dispense()

    m.insert_money(Coin.ONE)
    m.refund()
    print(f"Balance after refund: {m.get_balance()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        VendingMachine m = new VendingMachine();
        m.Inventory.AddShelf("B2", new Item("B2", "Chips", 150), 0);
        m.Restock("B2", 2);
        m.RefillCoins(Coin.QUARTER, 4);

        m.InsertMoney(Coin.ONE);
        m.InsertMoney(Coin.ONE);
        Console.WriteLine("Balance: " + m.Balance);
        m.SelectItem("B2");
        m.Dispense();

        m.InsertMoney(Coin.ONE);
        m.Refund();
        Console.WriteLine("Balance after refund: " + m.Balance);
    }
}

class VendingMachine
{
    private State state = new IdleState();
    private readonly Inventory inventory = new Inventory();
    private readonly ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;
    private string selectedCode;

    public void InsertMoney(Coin c) { state.InsertMoney(this, c); }
    public void SelectItem(string code) { state.SelectItem(this, code); }
    public void Dispense() { state.Dispense(this); }
    public void Refund() { state.Refund(this); }

    public void Restock(string code, int count) { inventory.GetShelf(code).AddStock(count); }
    public void RefillCoins(Coin c, int count) { dispenser.Add(c, count); }

    internal void SetState(State s) { state = s; }

    internal void AddBalance(Coin c)
    {
        balance += (int)c;
        dispenser.Add(c, 1);
    }

    internal int Balance { get { return balance; } }
    internal Inventory Inventory { get { return inventory; } }
    internal ChangeDispenser Dispenser { get { return dispenser; } }

    internal string SelectedCode
    {
        get { return selectedCode; }
        set { selectedCode = value; }
    }

    internal void Reset()
    {
        balance = 0;
        selectedCode = null;
    }

    internal void RefundBalance()
    {
        Deliver(null, dispenser.MakeChange(balance));
        Reset();
    }

    internal void Deliver(Item item, List<Coin> change)
    {
        if (item != null) Console.WriteLine("Dispensed: " + item.Name);
        if (change.Count > 0) Console.WriteLine("Change: [" + string.Join(", ", change) + "]");
    }
}

class InvalidSelectionException : Exception
{
    public InvalidSelectionException(string code) : base("invalid selection " + code) { }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string code) : base("out of stock " + code) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(int price, int balance) : base("need " + price + ", have " + balance) { }
}

class ChangeUnavailableException : Exception
{
    public ChangeUnavailableException() : base("change unavailable") { }
}

interface State
{
    void InsertMoney(VendingMachine m, Coin coin);
    void SelectItem(VendingMachine m, string code);
    void Dispense(VendingMachine m);
    void Refund(VendingMachine m);
}

class IdleState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
        m.SetState(new HasMoneyState());
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Insert money first");
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Nothing selected");
    }

    public void Refund(VendingMachine m)
    {
        throw new InvalidOperationException("No money to refund");
    }
}

class HasMoneyState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
    }

    public void SelectItem(VendingMachine m, string code)
    {
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.IsAvailable()) throw new OutOfStockException(code);
        int price = shelf.Item.Price;
        if (m.Balance < price)
            throw new InsufficientBalanceException(price, m.Balance);
        if (!m.Dispenser.CanMakeChange(m.Balance - price))
            throw new ChangeUnavailableException();
        m.SelectedCode = code;
        m.SetState(new DispenseState());
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Select an item first");
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class DispenseState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        throw new InvalidOperationException("Dispensing in progress");
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Already dispensing");
    }

    public void Dispense(VendingMachine m)
    {
        string code = m.SelectedCode;
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (!shelf.TryDispense())
        {
            m.RefundBalance();
            m.SetState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.Balance - shelf.Item.Price;
        List<Coin> coins = m.Dispenser.MakeChange(change);
        m.Deliver(shelf.Item, coins);
        m.Reset();
        m.SetState(new IdleState());
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

sealed class Item
{
    private readonly string code;
    private readonly string name;
    private readonly int priceInCents;

    public Item(string code, string name, int priceInCents)
    {
        if (priceInCents <= 0) throw new ArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }

    public string Code { get { return code; } }
    public string Name { get { return name; } }
    public int Price { get { return priceInCents; } }
}

class ItemShelf
{
    private readonly object sync = new object();
    private readonly string code;
    private readonly Item item;
    private int quantity;

    public ItemShelf(string code, Item item, int quantity)
    {
        this.code = code;
        this.item = item;
        this.quantity = quantity;
    }

    public Item Item { get { return item; } }

    public bool IsAvailable()
    {
        lock (sync) { return quantity > 0; }
    }

    public bool TryDispense()
    {
        lock (sync)
        {
            if (quantity <= 0) return false;
            quantity--;
            return true;
        }
    }

    public void AddStock(int count)
    {
        lock (sync) { quantity += count; }
    }
}

class Inventory
{
    private readonly Dictionary<string, ItemShelf> shelves = new Dictionary<string, ItemShelf>();

    public void AddShelf(string code, Item item, int qty)
    {
        shelves[code] = new ItemShelf(code, item, qty);
    }

    public ItemShelf GetShelf(string code)
    {
        ItemShelf shelf;
        return shelves.TryGetValue(code, out shelf) ? shelf : null;
    }
}

class ChangeDispenser
{
    private readonly object sync = new object();
    private readonly Dictionary<Coin, int> coinFloat = new Dictionary<Coin, int>();

    public void Add(Coin coin, int count)
    {
        lock (sync)
        {
            int current;
            coinFloat.TryGetValue(coin, out current);
            coinFloat[coin] = current + count;
        }
    }

    public bool CanMakeChange(int amount)
    {
        lock (sync) { return TryPlan(amount) != null; }
    }

    public List<Coin> MakeChange(int amount)
    {
        lock (sync)
        {
            List<Coin> plan = TryPlan(amount);
            if (plan == null) throw new InvalidOperationException("cannot make change for " + amount);
            foreach (Coin c in plan) coinFloat[c] = coinFloat[c] - 1;
            return plan;
        }
    }

    private List<Coin> TryPlan(int amount)
    {
        List<Coin> plan = new List<Coin>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        foreach (Coin c in byValueDesc)
        {
            int available;
            coinFloat.TryGetValue(c, out available);
            while (remaining >= (int)c && available > 0)
            {
                plan.Add(c);
                remaining -= (int)c;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
	"sync"
)

type VendingMachine struct {
	state        State
	inventory    *Inventory
	dispenser    *ChangeDispenser
	balance      int
	selectedCode string
}

func NewVendingMachine() *VendingMachine {
	return &VendingMachine{
		state:     IdleState{},
		inventory: NewInventory(),
		dispenser: NewChangeDispenser(),
	}
}

func (m *VendingMachine) InsertMoney(c Coin) error     { return m.state.InsertMoney(m, c) }
func (m *VendingMachine) SelectItem(code string) error { return m.state.SelectItem(m, code) }
func (m *VendingMachine) Dispense() error              { return m.state.Dispense(m) }
func (m *VendingMachine) Refund() error                { return m.state.Refund(m) }

func (m *VendingMachine) Restock(code string, count int) { m.inventory.GetShelf(code).AddStock(count) }
func (m *VendingMachine) RefillCoins(c Coin, count int)  { m.dispenser.Add(c, count) }

func (m *VendingMachine) setState(s State) { m.state = s }

func (m *VendingMachine) addBalance(c Coin) {
	m.balance += c.Value()
	m.dispenser.Add(c, 1)
}

func (m *VendingMachine) getBalance() int             { return m.balance }
func (m *VendingMachine) Inventory() *Inventory       { return m.inventory }
func (m *VendingMachine) Dispenser() *ChangeDispenser { return m.dispenser }
func (m *VendingMachine) setSelected(code string)     { m.selectedCode = code }
func (m *VendingMachine) getSelected() string         { return m.selectedCode }

func (m *VendingMachine) reset() {
	m.balance = 0
	m.selectedCode = ""
}

func (m *VendingMachine) refundBalance() error {
	coins, err := m.dispenser.MakeChange(m.balance)
	if err != nil {
		return err
	}
	m.deliver(nil, coins)
	m.reset()
	return nil
}

func (m *VendingMachine) deliver(item *Item, change []Coin) {
	if item != nil {
		fmt.Println("Dispensed: " + item.Name())
	}
	if len(change) > 0 {
		fmt.Println("Change: " + formatCoins(change))
	}
}

type InvalidSelectionError struct{ code string }

func (e *InvalidSelectionError) Error() string { return "invalid selection " + e.code }

type OutOfStockError struct{ code string }

func (e *OutOfStockError) Error() string { return "out of stock " + e.code }

type InsufficientBalanceError struct{ price, balance int }

func (e *InsufficientBalanceError) Error() string {
	return fmt.Sprintf("need %d, have %d", e.price, e.balance)
}

type ChangeUnavailableError struct{}

func (e *ChangeUnavailableError) Error() string { return "change unavailable" }

type State interface {
	InsertMoney(m *VendingMachine, coin Coin) error
	SelectItem(m *VendingMachine, code string) error
	Dispense(m *VendingMachine) error
	Refund(m *VendingMachine) error
}

type IdleState struct{}

func (IdleState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	m.setState(HasMoneyState{})
	return nil
}

func (IdleState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Insert money first")
}

func (IdleState) Dispense(m *VendingMachine) error {
	return errors.New("Nothing selected")
}

func (IdleState) Refund(m *VendingMachine) error {
	return errors.New("No money to refund")
}

type HasMoneyState struct{}

func (HasMoneyState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	return nil
}

func (HasMoneyState) SelectItem(m *VendingMachine, code string) error {
	shelf := m.Inventory().GetShelf(code)
	if shelf == nil {
		return &InvalidSelectionError{code}
	}
	if !shelf.IsAvailable() {
		return &OutOfStockError{code}
	}
	price := shelf.Item().Price()
	if m.getBalance() < price {
		return &InsufficientBalanceError{price, m.getBalance()}
	}
	if !m.Dispenser().CanMakeChange(m.getBalance() - price) {
		return &ChangeUnavailableError{}
	}
	m.setSelected(code)
	m.setState(DispenseState{})
	return nil
}

func (HasMoneyState) Dispense(m *VendingMachine) error {
	return errors.New("Select an item first")
}

func (HasMoneyState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type DispenseState struct{}

func (DispenseState) InsertMoney(m *VendingMachine, coin Coin) error {
	return errors.New("Dispensing in progress")
}

func (DispenseState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Already dispensing")
}

func (DispenseState) Dispense(m *VendingMachine) error {
	code := m.getSelected()
	shelf := m.Inventory().GetShelf(code)
	if !shelf.TryDispense() {
		if err := m.refundBalance(); err != nil {
			return err
		}
		m.setState(IdleState{})
		return &OutOfStockError{code}
	}
	change := m.getBalance() - shelf.Item().Price()
	coins, err := m.Dispenser().MakeChange(change)
	if err != nil {
		return err
	}
	m.deliver(shelf.Item(), coins)
	m.reset()
	m.setState(IdleState{})
	return nil
}

func (DispenseState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

func formatCoins(coins []Coin) string {
	names := make([]string, len(coins))
	for i, c := range coins {
		names[i] = c.String()
	}
	return "[" + strings.Join(names, ", ") + "]"
}

type Item struct {
	code         string
	name         string
	priceInCents int
}

func NewItem(code, name string, priceInCents int) (*Item, error) {
	if priceInCents <= 0 {
		return nil, errors.New("price must be positive")
	}
	return &Item{code: code, name: name, priceInCents: priceInCents}, nil
}

func (i *Item) Code() string { return i.code }
func (i *Item) Name() string { return i.name }
func (i *Item) Price() int   { return i.priceInCents }

type ItemShelf struct {
	mu       sync.Mutex
	code     string
	item     *Item
	quantity int
}

func NewItemShelf(code string, item *Item, quantity int) *ItemShelf {
	return &ItemShelf{code: code, item: item, quantity: quantity}
}

func (s *ItemShelf) Item() *Item { return s.item }

func (s *ItemShelf) IsAvailable() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quantity > 0
}

func (s *ItemShelf) TryDispense() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.quantity <= 0 {
		return false
	}
	s.quantity--
	return true
}

func (s *ItemShelf) AddStock(count int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.quantity += count
}

type Inventory struct {
	shelves map[string]*ItemShelf
}

func NewInventory() *Inventory {
	return &Inventory{shelves: make(map[string]*ItemShelf)}
}

func (inv *Inventory) AddShelf(code string, item *Item, qty int) {
	inv.shelves[code] = NewItemShelf(code, item, qty)
}

func (inv *Inventory) GetShelf(code string) *ItemShelf { return inv.shelves[code] }

type ChangeDispenser struct {
	mu        sync.Mutex
	coinFloat map[Coin]int
}

func NewChangeDispenser() *ChangeDispenser {
	return &ChangeDispenser{coinFloat: make(map[Coin]int)}
}

func (d *ChangeDispenser) Add(coin Coin, count int) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.coinFloat[coin] += count
}

func (d *ChangeDispenser) CanMakeChange(amount int) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	_, ok := d.tryPlan(amount)
	return ok
}

func (d *ChangeDispenser) MakeChange(amount int) ([]Coin, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan, ok := d.tryPlan(amount)
	if !ok {
		return nil, fmt.Errorf("cannot make change for %d", amount)
	}
	for _, c := range plan {
		d.coinFloat[c]--
	}
	return plan, nil
}

func (d *ChangeDispenser) tryPlan(amount int) ([]Coin, bool) {
	plan := []Coin{}
	remaining := amount
	byValueDesc := []Coin{Five, One, Quarter, Dime, Nickel, Penny}
	for _, c := range byValueDesc {
		available := d.coinFloat[c]
		for remaining >= c.Value() && available > 0 {
			plan = append(plan, c)
			remaining -= c.Value()
			available--
		}
	}
	return plan, remaining == 0
}

func main() {
	m := NewVendingMachine()
	chips, _ := NewItem("B2", "Chips", 150)
	m.Inventory().AddShelf("B2", chips, 0)
	m.Restock("B2", 2)
	m.RefillCoins(Quarter, 4)

	m.InsertMoney(One)
	m.InsertMoney(One)
	fmt.Printf("Balance: %d\n", m.getBalance())
	m.SelectItem("B2")
	m.Dispense()

	m.InsertMoney(One)
	m.Refund()
	fmt.Printf("Balance after refund: %d\n", m.getBalance())
}

```

### 23.7 Demo

**java**

```java
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        VendingMachine m = new VendingMachine();
        m.getInventory().addShelf("A1", new Item("A1", "Coke", 125), 3);
        m.refillCoins(Coin.QUARTER, 20);

        m.insertMoney(Coin.ONE);      // Idle -> HasMoney, balance 100
        m.insertMoney(Coin.ONE);      // balance 200
        m.selectItem("A1");           // validated -> Dispense
        m.dispense();                 // Coke out, change 75 as three quarters
    }
}

enum Coin {
    PENNY(1), NICKEL(5), DIME(10), QUARTER(25), ONE(100), FIVE(500);

    public final int value;   // in cents
    Coin(int value) { this.value = value; }
}

final class Item {
    private final String code;
    private final String name;
    private final int priceInCents;

    public Item(String code, String name, int priceInCents) {
        if (priceInCents <= 0) throw new IllegalArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }
    public String getCode() { return code; }
    public String getName() { return name; }
    public int getPrice() { return priceInCents; }
}

class ItemShelf {
    private final String code;
    private final Item item;
    private int quantity;

    public ItemShelf(String code, Item item, int quantity) {
        this.code = code; this.item = item; this.quantity = quantity;
    }
    public Item getItem() { return item; }
    public synchronized boolean isAvailable() { return quantity > 0; }
    public synchronized boolean tryDispense() {   // atomic check and decrement
        if (quantity <= 0) return false;
        quantity--;
        return true;
    }
    public synchronized void addStock(int count) { quantity += count; }
}

class Inventory {
    private final Map<String, ItemShelf> shelves = new HashMap<>();

    public void addShelf(String code, Item item, int qty) {
        shelves.put(code, new ItemShelf(code, item, qty));
    }
    public ItemShelf getShelf(String code) { return shelves.get(code); }
}

class ChangeDispenser {
    private final Map<Coin, Integer> coinFloat = new EnumMap<>(Coin.class);

    public synchronized void add(Coin coin, int count) {
        coinFloat.merge(coin, count, Integer::sum);
    }

    // greedy over descending denominations; standard coins make this optimal
    public synchronized boolean canMakeChange(int amount) {
        return tryPlan(amount) != null;
    }

    public synchronized List<Coin> makeChange(int amount) {
        List<Coin> plan = tryPlan(amount);
        if (plan == null) throw new IllegalStateException("cannot make change for " + amount);
        for (Coin c : plan) coinFloat.merge(c, -1, Integer::sum);   // pay out
        return plan;
    }

    private List<Coin> tryPlan(int amount) {
        List<Coin> plan = new ArrayList<>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat.getOrDefault(c, 0);
            while (remaining >= c.value && available > 0) {
                plan.add(c);
                remaining -= c.value;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

class InvalidSelectionException extends RuntimeException {
    InvalidSelectionException(String code) { super("invalid selection " + code); }
}

class OutOfStockException extends RuntimeException {
    OutOfStockException(String code) { super("out of stock " + code); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(int price, int balance) { super("need " + price + ", have " + balance); }
}

class ChangeUnavailableException extends RuntimeException {
    ChangeUnavailableException() { super("change unavailable"); }
}

interface State {
    void insertMoney(VendingMachine m, Coin coin);
    void selectItem(VendingMachine m, String code);
    void dispense(VendingMachine m);
    void refund(VendingMachine m);
}

class IdleState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);
        m.setState(new HasMoneyState());        // first money starts a session
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Insert money first");
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Nothing selected");
    }
    public void refund(VendingMachine m) {
        throw new IllegalStateException("No money to refund");
    }
}

class HasMoneyState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        m.addBalance(coin);                      // keep accepting money
    }
    public void selectItem(VendingMachine m, String code) {
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.isAvailable()) throw new OutOfStockException(code);
        int price = shelf.getItem().getPrice();
        if (m.getBalance() < price)
            throw new InsufficientBalanceException(price, m.getBalance());
        if (!m.getDispenser().canMakeChange(m.getBalance() - price))
            throw new ChangeUnavailableException();
        m.setSelected(code);
        m.setState(new DispenseState());
    }
    public void dispense(VendingMachine m) {
        throw new IllegalStateException("Select an item first");
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class DispenseState implements State {
    public void insertMoney(VendingMachine m, Coin coin) {
        throw new IllegalStateException("Dispensing in progress");
    }
    public void selectItem(VendingMachine m, String code) {
        throw new IllegalStateException("Already dispensing");
    }
    public void dispense(VendingMachine m) {
        String code = m.getSelected();
        ItemShelf shelf = m.getInventory().getShelf(code);
        if (!shelf.tryDispense()) {              // atomic last-item guard
            m.refundBalance();
            m.setState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.getBalance() - shelf.getItem().getPrice();
        List<Coin> coins = m.getDispenser().makeChange(change);
        m.deliver(shelf.getItem(), coins);
        m.reset();
        m.setState(new IdleState());
    }
    public void refund(VendingMachine m) {
        m.refundBalance();
        m.setState(new IdleState());
    }
}

class VendingMachine {
    private State state = new IdleState();
    private final Inventory inventory = new Inventory();
    private final ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;                     // cents
    private String selectedCode;

    // buyer facing, all delegated to the current state
    public void insertMoney(Coin c) { state.insertMoney(this, c); }
    public void selectItem(String code) { state.selectItem(this, code); }
    public void dispense() { state.dispense(this); }
    public void refund() { state.refund(this); }

    // operator facing
    public void restock(String code, int count) { inventory.getShelf(code).addStock(count); }
    public void refillCoins(Coin c, int count) { dispenser.add(c, count); }

    // callbacks used by states
    void setState(State s) { this.state = s; }
    void addBalance(Coin c) { balance += c.value; dispenser.add(c, 1); }
    int getBalance() { return balance; }
    Inventory getInventory() { return inventory; }
    ChangeDispenser getDispenser() { return dispenser; }
    void setSelected(String code) { this.selectedCode = code; }
    String getSelected() { return selectedCode; }
    void reset() { balance = 0; selectedCode = null; }
    void refundBalance() { deliver(null, dispenser.makeChange(balance)); reset(); }
    void deliver(Item item, List<Coin> change) {
        if (item != null) System.out.println("Dispensed: " + item.getName());
        if (!change.isEmpty()) System.out.println("Change: " + change);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

enum class Coin { PENNY = 1, NICKEL = 5, DIME = 10, QUARTER = 25, ONE = 100, FIVE = 500 };

std::string coinName(Coin c) {
    switch (c) {
        case Coin::PENNY: return "PENNY";
        case Coin::NICKEL: return "NICKEL";
        case Coin::DIME: return "DIME";
        case Coin::QUARTER: return "QUARTER";
        case Coin::ONE: return "ONE";
        case Coin::FIVE: return "FIVE";
    }
    return "UNKNOWN";
}

std::string coinList(const std::vector<Coin>& coins) {
    std::string out = "[";
    for (size_t i = 0; i < coins.size(); i++) {
        if (i > 0) out += ", ";
        out += coinName(coins[i]);
    }
    return out + "]";
}

class Item {
public:
    Item(std::string code, std::string name, int priceInCents)
        : code_(std::move(code)), name_(std::move(name)), price_(priceInCents) {
        if (priceInCents <= 0) throw std::invalid_argument("price must be positive");
    }
    const std::string& getCode() const { return code_; }
    const std::string& getName() const { return name_; }
    int getPrice() const { return price_; }

private:
    std::string code_, name_;
    int price_;
};

class ItemShelf {
public:
    ItemShelf(std::string code, std::shared_ptr<Item> item, int quantity)
        : code_(std::move(code)), item_(std::move(item)), quantity_(quantity) {}

    std::shared_ptr<Item> getItem() const { return item_; }
    bool isAvailable() { std::lock_guard<std::mutex> l(mu_); return quantity_ > 0; }
    bool tryDispense() {                          // atomic check and decrement
        std::lock_guard<std::mutex> l(mu_);
        if (quantity_ <= 0) return false;
        quantity_--;
        return true;
    }
    void addStock(int count) { std::lock_guard<std::mutex> l(mu_); quantity_ += count; }

private:
    std::string code_;
    std::shared_ptr<Item> item_;
    int quantity_;
    std::mutex mu_;
};

class Inventory {
public:
    void addShelf(const std::string& code, std::shared_ptr<Item> item, int qty) {
        shelves_[code] = std::make_shared<ItemShelf>(code, item, qty);
    }
    std::shared_ptr<ItemShelf> getShelf(const std::string& code) {
        auto it = shelves_.find(code);
        return it == shelves_.end() ? nullptr : it->second;
    }

private:
    std::map<std::string, std::shared_ptr<ItemShelf>> shelves_;
};

class ChangeDispenser {
public:
    void add(Coin coin, int count) { std::lock_guard<std::mutex> l(mu_); coinFloat_[coin] += count; }

    // greedy over descending denominations; standard coins make this optimal
    bool canMakeChange(int amount) { std::lock_guard<std::mutex> l(mu_); return tryPlan(amount).has_value(); }

    std::vector<Coin> makeChange(int amount) {
        std::lock_guard<std::mutex> l(mu_);
        auto plan = tryPlan(amount);
        if (!plan) throw std::runtime_error("cannot make change for " + std::to_string(amount));
        for (Coin c : *plan) coinFloat_[c]--;    // pay out
        return *plan;
    }

private:
    std::optional<std::vector<Coin>> tryPlan(int amount) {
        std::vector<Coin> plan;
        int remaining = amount;
        std::vector<Coin> byValueDesc = { Coin::FIVE, Coin::ONE, Coin::QUARTER, Coin::DIME, Coin::NICKEL, Coin::PENNY };
        for (Coin c : byValueDesc) {
            int available = coinFloat_.count(c) ? coinFloat_[c] : 0;
            while (remaining >= static_cast<int>(c) && available > 0) {
                plan.push_back(c);
                remaining -= static_cast<int>(c);
                available--;
            }
        }
        if (remaining == 0) return plan;
        return std::nullopt;
    }

    std::map<Coin, int> coinFloat_;
    std::mutex mu_;
};

class VendingMachine;

class InvalidSelectionException : public std::runtime_error {
public:
    explicit InvalidSelectionException(const std::string& code) : std::runtime_error("invalid selection " + code) {}
};
class OutOfStockException : public std::runtime_error {
public:
    explicit OutOfStockException(const std::string& code) : std::runtime_error("out of stock " + code) {}
};
class InsufficientBalanceException : public std::runtime_error {
public:
    InsufficientBalanceException(int price, int balance)
        : std::runtime_error("need " + std::to_string(price) + ", have " + std::to_string(balance)) {}
};
class ChangeUnavailableException : public std::runtime_error {
public:
    ChangeUnavailableException() : std::runtime_error("change unavailable") {}
};

struct State {
    virtual void insertMoney(VendingMachine& m, Coin coin) = 0;
    virtual void selectItem(VendingMachine& m, const std::string& code) = 0;
    virtual void dispense(VendingMachine& m) = 0;
    virtual void refund(VendingMachine& m) = 0;
    virtual ~State() = default;
};

class IdleState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;   // first money starts a session
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Insert money first"); }
    void dispense(VendingMachine&) override { throw std::runtime_error("Nothing selected"); }
    void refund(VendingMachine&) override { throw std::runtime_error("No money to refund"); }
};

class HasMoneyState : public State {
public:
    void insertMoney(VendingMachine& m, Coin coin) override;    // keep accepting money
    void selectItem(VendingMachine& m, const std::string& code) override;
    void dispense(VendingMachine&) override { throw std::runtime_error("Select an item first"); }
    void refund(VendingMachine& m) override;
};

class DispenseState : public State {
public:
    void insertMoney(VendingMachine&, Coin) override { throw std::runtime_error("Dispensing in progress"); }
    void selectItem(VendingMachine&, const std::string&) override { throw std::runtime_error("Already dispensing"); }
    void dispense(VendingMachine& m) override;                  // atomic last-item guard
    void refund(VendingMachine& m) override;
};

class VendingMachine {
public:
    VendingMachine() : state_(std::make_shared<IdleState>()) {}

    // buyer facing, all delegated to the current state
    void insertMoney(Coin c) { state_->insertMoney(*this, c); }
    void selectItem(const std::string& code) { state_->selectItem(*this, code); }
    void dispense() { state_->dispense(*this); }
    void refund() { state_->refund(*this); }

    // operator facing
    void restock(const std::string& code, int count) { inventory_.getShelf(code)->addStock(count); }
    void refillCoins(Coin c, int count) { dispenser_.add(c, count); }

    // callbacks used by states
    void setState(std::shared_ptr<State> s) { state_ = std::move(s); }
    void addBalance(Coin c) { balance_ += static_cast<int>(c); dispenser_.add(c, 1); }
    int getBalance() const { return balance_; }
    Inventory& getInventory() { return inventory_; }
    ChangeDispenser& getDispenser() { return dispenser_; }
    void setSelected(const std::string& code) { selectedCode_ = code; }
    const std::string& getSelected() const { return selectedCode_; }
    void reset() { balance_ = 0; selectedCode_.clear(); }
    void refundBalance() { deliver(nullptr, dispenser_.makeChange(balance_)); reset(); }
    void deliver(std::shared_ptr<Item> item, const std::vector<Coin>& change) {
        if (item) std::cout << "Dispensed: " << item->getName() << "\n";
        if (!change.empty()) std::cout << "Change: " << coinList(change) << "\n";
    }

private:
    std::shared_ptr<State> state_;
    Inventory inventory_;
    ChangeDispenser dispenser_;
    int balance_ = 0;                        // cents
    std::string selectedCode_;
};

void IdleState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
    m.setState(std::make_shared<HasMoneyState>());
}

void HasMoneyState::insertMoney(VendingMachine& m, Coin coin) {
    m.addBalance(coin);
}

void HasMoneyState::selectItem(VendingMachine& m, const std::string& code) {
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf) throw InvalidSelectionException(code);
    if (!shelf->isAvailable()) throw OutOfStockException(code);
    int price = shelf->getItem()->getPrice();
    if (m.getBalance() < price)
        throw InsufficientBalanceException(price, m.getBalance());
    if (!m.getDispenser().canMakeChange(m.getBalance() - price))
        throw ChangeUnavailableException();
    m.setSelected(code);
    m.setState(std::make_shared<DispenseState>());
}

void HasMoneyState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::dispense(VendingMachine& m) {
    std::string code = m.getSelected();
    auto shelf = m.getInventory().getShelf(code);
    if (!shelf->tryDispense()) {
        m.refundBalance();
        m.setState(std::make_shared<IdleState>());
        throw OutOfStockException(code);
    }
    int change = m.getBalance() - shelf->getItem()->getPrice();
    std::vector<Coin> coins = m.getDispenser().makeChange(change);
    m.deliver(shelf->getItem(), coins);
    m.reset();
    m.setState(std::make_shared<IdleState>());
}

void DispenseState::refund(VendingMachine& m) {
    m.refundBalance();
    m.setState(std::make_shared<IdleState>());
}

int main() {
    VendingMachine m;
    m.getInventory().addShelf("A1", std::make_shared<Item>("A1", "Coke", 125), 3);
    m.refillCoins(Coin::QUARTER, 20);

    m.insertMoney(Coin::ONE);     // Idle -> HasMoney, balance 100
    m.insertMoney(Coin::ONE);     // balance 200
    m.selectItem("A1");           // validated -> Dispense
    m.dispense();                 // Coke out, change 75 as three quarters
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import Dict, List, Optional


class Coin(Enum):
    PENNY = 1
    NICKEL = 5
    DIME = 10
    QUARTER = 25
    ONE = 100
    FIVE = 500


class Item:
    def __init__(self, code: str, name: str, price_in_cents: int):
        if price_in_cents <= 0:
            raise ValueError("price must be positive")
        self._code = code
        self._name = name
        self._price = price_in_cents

    def get_code(self) -> str: return self._code
    def get_name(self) -> str: return self._name
    def get_price(self) -> int: return self._price


class ItemShelf:
    def __init__(self, code: str, item: Item, quantity: int):
        self._code = code
        self._item = item
        self._quantity = quantity
        self._lock = threading.Lock()

    def get_item(self) -> Item: return self._item

    def is_available(self) -> bool:
        with self._lock:
            return self._quantity > 0

    def try_dispense(self) -> bool:              # atomic check and decrement
        with self._lock:
            if self._quantity <= 0:
                return False
            self._quantity -= 1
            return True

    def add_stock(self, count: int) -> None:
        with self._lock:
            self._quantity += count


class Inventory:
    def __init__(self):
        self._shelves: Dict[str, ItemShelf] = {}

    def add_shelf(self, code: str, item: Item, qty: int) -> None:
        self._shelves[code] = ItemShelf(code, item, qty)

    def get_shelf(self, code: str) -> Optional[ItemShelf]:
        return self._shelves.get(code)


class ChangeDispenser:
    def __init__(self):
        self._coin_float: Dict[Coin, int] = {}
        self._lock = threading.Lock()

    def add(self, coin: Coin, count: int) -> None:
        with self._lock:
            self._coin_float[coin] = self._coin_float.get(coin, 0) + count

    # greedy over descending denominations; standard coins make this optimal
    def can_make_change(self, amount: int) -> bool:
        with self._lock:
            return self._try_plan(amount) is not None

    def make_change(self, amount: int) -> List[Coin]:
        with self._lock:
            plan = self._try_plan(amount)
            if plan is None:
                raise RuntimeError(f"cannot make change for {amount}")
            for c in plan:
                self._coin_float[c] -= 1     # pay out
            return plan

    def _try_plan(self, amount: int) -> Optional[List[Coin]]:
        plan: List[Coin] = []
        remaining = amount
        by_value_desc = [Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY]
        for c in by_value_desc:
            available = self._coin_float.get(c, 0)
            while remaining >= c.value and available > 0:
                plan.append(c)
                remaining -= c.value
                available -= 1
        return plan if remaining == 0 else None


class InvalidSelectionException(Exception):
    def __init__(self, code: str): super().__init__(f"invalid selection {code}")


class OutOfStockException(Exception):
    def __init__(self, code: str): super().__init__(f"out of stock {code}")


class InsufficientBalanceException(Exception):
    def __init__(self, price: int, balance: int): super().__init__(f"need {price}, have {balance}")


class ChangeUnavailableException(Exception):
    def __init__(self): super().__init__("change unavailable")


class State:
    def insert_money(self, m: "VendingMachine", coin: "Coin") -> None: ...
    def select_item(self, m: "VendingMachine", code: str) -> None: ...
    def dispense(self, m: "VendingMachine") -> None: ...
    def refund(self, m: "VendingMachine") -> None: ...


class IdleState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)
        m.set_state(HasMoneyState())          # first money starts a session

    def select_item(self, m, code): raise RuntimeError("Insert money first")
    def dispense(self, m): raise RuntimeError("Nothing selected")
    def refund(self, m): raise RuntimeError("No money to refund")


class HasMoneyState(State):
    def insert_money(self, m, coin):
        m.add_balance(coin)                    # keep accepting money

    def select_item(self, m, code):
        shelf = m.get_inventory().get_shelf(code)
        if shelf is None:
            raise InvalidSelectionException(code)
        if not shelf.is_available():
            raise OutOfStockException(code)
        price = shelf.get_item().get_price()
        if m.get_balance() < price:
            raise InsufficientBalanceException(price, m.get_balance())
        if not m.get_dispenser().can_make_change(m.get_balance() - price):
            raise ChangeUnavailableException()
        m.set_selected(code)
        m.set_state(DispenseState())

    def dispense(self, m): raise RuntimeError("Select an item first")

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class DispenseState(State):
    def insert_money(self, m, coin): raise RuntimeError("Dispensing in progress")
    def select_item(self, m, code): raise RuntimeError("Already dispensing")

    def dispense(self, m):
        code = m.get_selected()
        shelf = m.get_inventory().get_shelf(code)
        if not shelf.try_dispense():           # atomic last-item guard
            m.refund_balance()
            m.set_state(IdleState())
            raise OutOfStockException(code)
        change = m.get_balance() - shelf.get_item().get_price()
        coins = m.get_dispenser().make_change(change)
        m.deliver(shelf.get_item(), coins)
        m.reset()
        m.set_state(IdleState())

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class VendingMachine:
    def __init__(self):
        self._state: State = IdleState()
        self._inventory = Inventory()
        self._dispenser = ChangeDispenser()
        self._balance = 0                          # cents
        self._selected_code: Optional[str] = None

    # buyer facing, all delegated to the current state
    def insert_money(self, c: Coin) -> None: self._state.insert_money(self, c)
    def select_item(self, code: str) -> None: self._state.select_item(self, code)
    def dispense(self) -> None: self._state.dispense(self)
    def refund(self) -> None: self._state.refund(self)

    # operator facing
    def restock(self, code: str, count: int) -> None: self._inventory.get_shelf(code).add_stock(count)
    def refill_coins(self, c: Coin, count: int) -> None: self._dispenser.add(c, count)

    # callbacks used by states
    def set_state(self, s: "State") -> None: self._state = s
    def add_balance(self, c: Coin) -> None:
        self._balance += c.value
        self._dispenser.add(c, 1)
    def get_balance(self) -> int: return self._balance
    def get_inventory(self) -> Inventory: return self._inventory
    def get_dispenser(self) -> ChangeDispenser: return self._dispenser
    def set_selected(self, code: str) -> None: self._selected_code = code
    def get_selected(self) -> str: return self._selected_code
    def reset(self) -> None:
        self._balance = 0
        self._selected_code = None
    def refund_balance(self) -> None:
        self.deliver(None, self._dispenser.make_change(self._balance))
        self.reset()
    def deliver(self, item: Optional["Item"], change: List[Coin]) -> None:
        if item is not None:
            print(f"Dispensed: {item.get_name()}")
        if change:
            print("Change: [" + ", ".join(c.name for c in change) + "]")


if __name__ == "__main__":
    m = VendingMachine()
    m.get_inventory().add_shelf("A1", Item("A1", "Coke", 125), 3)
    m.refill_coins(Coin.QUARTER, 20)

    m.insert_money(Coin.ONE)      # Idle -> HasMoney, balance 100
    m.insert_money(Coin.ONE)      # balance 200
    m.select_item("A1")           # validated -> Dispense
    m.dispense()                  # Coke out, change 75 as three quarters

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        VendingMachine m = new VendingMachine();
        m.Inventory.AddShelf("A1", new Item("A1", "Coke", 125), 3);
        m.RefillCoins(Coin.QUARTER, 20);

        m.InsertMoney(Coin.ONE);
        m.InsertMoney(Coin.ONE);
        m.SelectItem("A1");
        m.Dispense();
    }
}

enum Coin
{
    PENNY = 1,
    NICKEL = 5,
    DIME = 10,
    QUARTER = 25,
    ONE = 100,
    FIVE = 500
}

sealed class Item
{
    private readonly string code;
    private readonly string name;
    private readonly int priceInCents;

    public Item(string code, string name, int priceInCents)
    {
        if (priceInCents <= 0) throw new ArgumentException("price must be positive");
        this.code = code;
        this.name = name;
        this.priceInCents = priceInCents;
    }

    public string Code { get { return code; } }
    public string Name { get { return name; } }
    public int Price { get { return priceInCents; } }
}

class ItemShelf
{
    private readonly object sync = new object();
    private readonly string code;
    private readonly Item item;
    private int quantity;

    public ItemShelf(string code, Item item, int quantity)
    {
        this.code = code;
        this.item = item;
        this.quantity = quantity;
    }

    public Item Item { get { return item; } }

    public bool IsAvailable()
    {
        lock (sync) { return quantity > 0; }
    }

    public bool TryDispense()
    {
        lock (sync)
        {
            if (quantity <= 0) return false;
            quantity--;
            return true;
        }
    }

    public void AddStock(int count)
    {
        lock (sync) { quantity += count; }
    }
}

class Inventory
{
    private readonly Dictionary<string, ItemShelf> shelves = new Dictionary<string, ItemShelf>();

    public void AddShelf(string code, Item item, int qty)
    {
        shelves[code] = new ItemShelf(code, item, qty);
    }

    public ItemShelf GetShelf(string code)
    {
        ItemShelf shelf;
        return shelves.TryGetValue(code, out shelf) ? shelf : null;
    }
}

class ChangeDispenser
{
    private readonly object sync = new object();
    private readonly Dictionary<Coin, int> coinFloat = new Dictionary<Coin, int>();

    public void Add(Coin coin, int count)
    {
        lock (sync)
        {
            int current;
            coinFloat.TryGetValue(coin, out current);
            coinFloat[coin] = current + count;
        }
    }

    public bool CanMakeChange(int amount)
    {
        lock (sync) { return TryPlan(amount) != null; }
    }

    public List<Coin> MakeChange(int amount)
    {
        lock (sync)
        {
            List<Coin> plan = TryPlan(amount);
            if (plan == null) throw new InvalidOperationException("cannot make change for " + amount);
            foreach (Coin c in plan) coinFloat[c] = coinFloat[c] - 1;
            return plan;
        }
    }

    private List<Coin> TryPlan(int amount)
    {
        List<Coin> plan = new List<Coin>();
        int remaining = amount;
        Coin[] byValueDesc = { Coin.FIVE, Coin.ONE, Coin.QUARTER, Coin.DIME, Coin.NICKEL, Coin.PENNY };
        foreach (Coin c in byValueDesc)
        {
            int available;
            coinFloat.TryGetValue(c, out available);
            while (remaining >= (int)c && available > 0)
            {
                plan.Add(c);
                remaining -= (int)c;
                available--;
            }
        }
        return remaining == 0 ? plan : null;
    }
}

class InvalidSelectionException : Exception
{
    public InvalidSelectionException(string code) : base("invalid selection " + code) { }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string code) : base("out of stock " + code) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(int price, int balance) : base("need " + price + ", have " + balance) { }
}

class ChangeUnavailableException : Exception
{
    public ChangeUnavailableException() : base("change unavailable") { }
}

interface State
{
    void InsertMoney(VendingMachine m, Coin coin);
    void SelectItem(VendingMachine m, string code);
    void Dispense(VendingMachine m);
    void Refund(VendingMachine m);
}

class IdleState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
        m.SetState(new HasMoneyState());
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Insert money first");
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Nothing selected");
    }

    public void Refund(VendingMachine m)
    {
        throw new InvalidOperationException("No money to refund");
    }
}

class HasMoneyState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        m.AddBalance(coin);
    }

    public void SelectItem(VendingMachine m, string code)
    {
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (shelf == null) throw new InvalidSelectionException(code);
        if (!shelf.IsAvailable()) throw new OutOfStockException(code);
        int price = shelf.Item.Price;
        if (m.Balance < price)
            throw new InsufficientBalanceException(price, m.Balance);
        if (!m.Dispenser.CanMakeChange(m.Balance - price))
            throw new ChangeUnavailableException();
        m.SelectedCode = code;
        m.SetState(new DispenseState());
    }

    public void Dispense(VendingMachine m)
    {
        throw new InvalidOperationException("Select an item first");
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class DispenseState : State
{
    public void InsertMoney(VendingMachine m, Coin coin)
    {
        throw new InvalidOperationException("Dispensing in progress");
    }

    public void SelectItem(VendingMachine m, string code)
    {
        throw new InvalidOperationException("Already dispensing");
    }

    public void Dispense(VendingMachine m)
    {
        string code = m.SelectedCode;
        ItemShelf shelf = m.Inventory.GetShelf(code);
        if (!shelf.TryDispense())
        {
            m.RefundBalance();
            m.SetState(new IdleState());
            throw new OutOfStockException(code);
        }
        int change = m.Balance - shelf.Item.Price;
        List<Coin> coins = m.Dispenser.MakeChange(change);
        m.Deliver(shelf.Item, coins);
        m.Reset();
        m.SetState(new IdleState());
    }

    public void Refund(VendingMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class VendingMachine
{
    private State state = new IdleState();
    private readonly Inventory inventory = new Inventory();
    private readonly ChangeDispenser dispenser = new ChangeDispenser();
    private int balance = 0;
    private string selectedCode;

    public void InsertMoney(Coin c) { state.InsertMoney(this, c); }
    public void SelectItem(string code) { state.SelectItem(this, code); }
    public void Dispense() { state.Dispense(this); }
    public void Refund() { state.Refund(this); }

    public void Restock(string code, int count) { inventory.GetShelf(code).AddStock(count); }
    public void RefillCoins(Coin c, int count) { dispenser.Add(c, count); }

    internal void SetState(State s) { state = s; }

    internal void AddBalance(Coin c)
    {
        balance += (int)c;
        dispenser.Add(c, 1);
    }

    internal int Balance { get { return balance; } }
    internal Inventory Inventory { get { return inventory; } }
    internal ChangeDispenser Dispenser { get { return dispenser; } }

    internal string SelectedCode
    {
        get { return selectedCode; }
        set { selectedCode = value; }
    }

    internal void Reset()
    {
        balance = 0;
        selectedCode = null;
    }

    internal void RefundBalance()
    {
        Deliver(null, dispenser.MakeChange(balance));
        Reset();
    }

    internal void Deliver(Item item, List<Coin> change)
    {
        if (item != null) Console.WriteLine("Dispensed: " + item.Name);
        if (change.Count > 0) Console.WriteLine("Change: [" + string.Join(", ", change) + "]");
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
	"sync"
)

type Coin int

const (
	Penny   Coin = 1
	Nickel  Coin = 5
	Dime    Coin = 10
	Quarter Coin = 25
	One     Coin = 100
	Five    Coin = 500
)

func (c Coin) Value() int { return int(c) }

func (c Coin) String() string {
	switch c {
	case Penny:
		return "PENNY"
	case Nickel:
		return "NICKEL"
	case Dime:
		return "DIME"
	case Quarter:
		return "QUARTER"
	case One:
		return "ONE"
	case Five:
		return "FIVE"
	}
	return "UNKNOWN"
}

func formatCoins(coins []Coin) string {
	names := make([]string, len(coins))
	for i, c := range coins {
		names[i] = c.String()
	}
	return "[" + strings.Join(names, ", ") + "]"
}

type Item struct {
	code         string
	name         string
	priceInCents int
}

func NewItem(code, name string, priceInCents int) (*Item, error) {
	if priceInCents <= 0 {
		return nil, errors.New("price must be positive")
	}
	return &Item{code: code, name: name, priceInCents: priceInCents}, nil
}

func (i *Item) Code() string { return i.code }
func (i *Item) Name() string { return i.name }
func (i *Item) Price() int   { return i.priceInCents }

type ItemShelf struct {
	mu       sync.Mutex
	code     string
	item     *Item
	quantity int
}

func NewItemShelf(code string, item *Item, quantity int) *ItemShelf {
	return &ItemShelf{code: code, item: item, quantity: quantity}
}

func (s *ItemShelf) Item() *Item { return s.item }

func (s *ItemShelf) IsAvailable() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quantity > 0
}

func (s *ItemShelf) TryDispense() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.quantity <= 0 {
		return false
	}
	s.quantity--
	return true
}

func (s *ItemShelf) AddStock(count int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.quantity += count
}

type Inventory struct {
	shelves map[string]*ItemShelf
}

func NewInventory() *Inventory {
	return &Inventory{shelves: make(map[string]*ItemShelf)}
}

func (inv *Inventory) AddShelf(code string, item *Item, qty int) {
	inv.shelves[code] = NewItemShelf(code, item, qty)
}

func (inv *Inventory) GetShelf(code string) *ItemShelf { return inv.shelves[code] }

type ChangeDispenser struct {
	mu        sync.Mutex
	coinFloat map[Coin]int
}

func NewChangeDispenser() *ChangeDispenser {
	return &ChangeDispenser{coinFloat: make(map[Coin]int)}
}

func (d *ChangeDispenser) Add(coin Coin, count int) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.coinFloat[coin] += count
}

func (d *ChangeDispenser) CanMakeChange(amount int) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	_, ok := d.tryPlan(amount)
	return ok
}

func (d *ChangeDispenser) MakeChange(amount int) ([]Coin, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan, ok := d.tryPlan(amount)
	if !ok {
		return nil, fmt.Errorf("cannot make change for %d", amount)
	}
	for _, c := range plan {
		d.coinFloat[c]--
	}
	return plan, nil
}

func (d *ChangeDispenser) tryPlan(amount int) ([]Coin, bool) {
	plan := []Coin{}
	remaining := amount
	byValueDesc := []Coin{Five, One, Quarter, Dime, Nickel, Penny}
	for _, c := range byValueDesc {
		available := d.coinFloat[c]
		for remaining >= c.Value() && available > 0 {
			plan = append(plan, c)
			remaining -= c.Value()
			available--
		}
	}
	return plan, remaining == 0
}

type InvalidSelectionError struct{ code string }

func (e *InvalidSelectionError) Error() string { return "invalid selection " + e.code }

type OutOfStockError struct{ code string }

func (e *OutOfStockError) Error() string { return "out of stock " + e.code }

type InsufficientBalanceError struct{ price, balance int }

func (e *InsufficientBalanceError) Error() string {
	return fmt.Sprintf("need %d, have %d", e.price, e.balance)
}

type ChangeUnavailableError struct{}

func (e *ChangeUnavailableError) Error() string { return "change unavailable" }

type State interface {
	InsertMoney(m *VendingMachine, coin Coin) error
	SelectItem(m *VendingMachine, code string) error
	Dispense(m *VendingMachine) error
	Refund(m *VendingMachine) error
}

type IdleState struct{}

func (IdleState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	m.setState(HasMoneyState{})
	return nil
}

func (IdleState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Insert money first")
}

func (IdleState) Dispense(m *VendingMachine) error {
	return errors.New("Nothing selected")
}

func (IdleState) Refund(m *VendingMachine) error {
	return errors.New("No money to refund")
}

type HasMoneyState struct{}

func (HasMoneyState) InsertMoney(m *VendingMachine, coin Coin) error {
	m.addBalance(coin)
	return nil
}

func (HasMoneyState) SelectItem(m *VendingMachine, code string) error {
	shelf := m.Inventory().GetShelf(code)
	if shelf == nil {
		return &InvalidSelectionError{code}
	}
	if !shelf.IsAvailable() {
		return &OutOfStockError{code}
	}
	price := shelf.Item().Price()
	if m.getBalance() < price {
		return &InsufficientBalanceError{price, m.getBalance()}
	}
	if !m.Dispenser().CanMakeChange(m.getBalance() - price) {
		return &ChangeUnavailableError{}
	}
	m.setSelected(code)
	m.setState(DispenseState{})
	return nil
}

func (HasMoneyState) Dispense(m *VendingMachine) error {
	return errors.New("Select an item first")
}

func (HasMoneyState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type DispenseState struct{}

func (DispenseState) InsertMoney(m *VendingMachine, coin Coin) error {
	return errors.New("Dispensing in progress")
}

func (DispenseState) SelectItem(m *VendingMachine, code string) error {
	return errors.New("Already dispensing")
}

func (DispenseState) Dispense(m *VendingMachine) error {
	code := m.getSelected()
	shelf := m.Inventory().GetShelf(code)
	if !shelf.TryDispense() {
		if err := m.refundBalance(); err != nil {
			return err
		}
		m.setState(IdleState{})
		return &OutOfStockError{code}
	}
	change := m.getBalance() - shelf.Item().Price()
	coins, err := m.Dispenser().MakeChange(change)
	if err != nil {
		return err
	}
	m.deliver(shelf.Item(), coins)
	m.reset()
	m.setState(IdleState{})
	return nil
}

func (DispenseState) Refund(m *VendingMachine) error {
	if err := m.refundBalance(); err != nil {
		return err
	}
	m.setState(IdleState{})
	return nil
}

type VendingMachine struct {
	state        State
	inventory    *Inventory
	dispenser    *ChangeDispenser
	balance      int
	selectedCode string
}

func NewVendingMachine() *VendingMachine {
	return &VendingMachine{
		state:     IdleState{},
		inventory: NewInventory(),
		dispenser: NewChangeDispenser(),
	}
}

func (m *VendingMachine) InsertMoney(c Coin) error     { return m.state.InsertMoney(m, c) }
func (m *VendingMachine) SelectItem(code string) error { return m.state.SelectItem(m, code) }
func (m *VendingMachine) Dispense() error              { return m.state.Dispense(m) }
func (m *VendingMachine) Refund() error                { return m.state.Refund(m) }

func (m *VendingMachine) Restock(code string, count int) { m.inventory.GetShelf(code).AddStock(count) }
func (m *VendingMachine) RefillCoins(c Coin, count int)  { m.dispenser.Add(c, count) }

func (m *VendingMachine) setState(s State) { m.state = s }

func (m *VendingMachine) addBalance(c Coin) {
	m.balance += c.Value()
	m.dispenser.Add(c, 1)
}

func (m *VendingMachine) getBalance() int             { return m.balance }
func (m *VendingMachine) Inventory() *Inventory       { return m.inventory }
func (m *VendingMachine) Dispenser() *ChangeDispenser { return m.dispenser }
func (m *VendingMachine) setSelected(code string)     { m.selectedCode = code }
func (m *VendingMachine) getSelected() string         { return m.selectedCode }

func (m *VendingMachine) reset() {
	m.balance = 0
	m.selectedCode = ""
}

func (m *VendingMachine) refundBalance() error {
	coins, err := m.dispenser.MakeChange(m.balance)
	if err != nil {
		return err
	}
	m.deliver(nil, coins)
	m.reset()
	return nil
}

func (m *VendingMachine) deliver(item *Item, change []Coin) {
	if item != nil {
		fmt.Println("Dispensed: " + item.Name())
	}
	if len(change) > 0 {
		fmt.Println("Change: " + formatCoins(change))
	}
}

func main() {
	m := NewVendingMachine()
	coke, _ := NewItem("A1", "Coke", 125)
	m.Inventory().AddShelf("A1", coke, 3)
	m.RefillCoins(Quarter, 20)

	m.InsertMoney(One)
	m.InsertMoney(One)
	m.SelectItem("A1")
	m.Dispense()
}

```

---

## 24. Folder Structure

**A clean package layout mirrors the responsibilities.** Reviewers can find any concern in one obvious place.

**java**

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            vendingmachine/
            ├── VendingMachine.java          // the context
            ├── Demo.java                    // runnable entry point
            ├── model/
            │   ├── Coin.java                // denominations enum
            │   ├── Item.java                // immutable product
            │   ├── ItemShelf.java           // thread safe stock slot
            │   └── Inventory.java           // code -> shelf map
            ├── state/
            │   ├── State.java               // the interface
            │   ├── IdleState.java
            │   ├── HasMoneyState.java
            │   └── DispenseState.java
            ├── money/
            │   └── ChangeDispenser.java     // float tracking and change
            ├── payment/
            │   ├── PaymentStrategy.java
            │   ├── CashPayment.java
            │   └── CardPayment.java
            └── exception/
                ├── InvalidSelectionException.java
                ├── OutOfStockException.java
                ├── InsufficientBalanceException.java
                └── ChangeUnavailableException.java
            """;
        System.out.print(tree);
    }
}

```

**python**

```python
TREE = """\
vendingmachine/
├── vending_machine.py           # the context
├── demo.py                      # runnable entry point
├── model/
│   ├── coin.py                  # denominations enum
│   ├── item.py                  # immutable product
│   ├── item_shelf.py            # thread safe stock slot
│   └── inventory.py             # code -> shelf map
├── state/
│   ├── state.py                 # the abstract base
│   ├── idle_state.py
│   ├── has_money_state.py
│   └── dispense_state.py
├── money/
│   └── change_dispenser.py      # float tracking and change
├── payment/
│   ├── payment_strategy.py
│   ├── cash_payment.py
│   └── card_payment.py
└── exception/
    └── errors.py                # InvalidSelectionException, OutOfStockException,
                                 # InsufficientBalanceException, ChangeUnavailableException
"""


if __name__ == "__main__":
    print(TREE, end="")

```

**cpp**

```cpp
#include <iostream>

int main() {
    std::cout << R"TREE(vendingmachine/
├── VendingMachine.h / VendingMachine.cpp   // the context
├── main.cpp                                // runnable entry point
├── model/
│   ├── Coin.h                              // denominations enum
│   ├── Item.h                              // immutable product
│   ├── ItemShelf.h                         // thread safe stock slot
│   └── Inventory.h                         // code -> shelf map
├── state/
│   ├── State.h                             // the interface
│   ├── IdleState.h
│   ├── HasMoneyState.h
│   └── DispenseState.h
├── money/
│   └── ChangeDispenser.h                   // float tracking and change
├── payment/
│   ├── PaymentStrategy.h
│   ├── CashPayment.h
│   └── CardPayment.h
└── exception/
    ├── InvalidSelectionException.h
    ├── OutOfStockException.h
    ├── InsufficientBalanceException.h
    └── ChangeUnavailableException.h
)TREE";
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        string tree = @"VendingMachine/
├── VendingMachine.csproj
├── Program.cs                   // runnable entry point
├── VendingMachine.cs            // the context
├── Model/
│   ├── Coin.cs                  // denominations enum
│   ├── Item.cs                  // immutable product
│   ├── ItemShelf.cs             // thread safe stock slot
│   └── Inventory.cs             // code -> shelf map
├── State/
│   ├── State.cs                 // the interface
│   ├── IdleState.cs
│   ├── HasMoneyState.cs
│   └── DispenseState.cs
├── Money/
│   └── ChangeDispenser.cs       // float tracking and change
├── Payment/
│   ├── PaymentStrategy.cs
│   ├── CashPayment.cs
│   └── CardPayment.cs
└── Exceptions/
    ├── InvalidSelectionException.cs
    ├── OutOfStockException.cs
    ├── InsufficientBalanceException.cs
    └── ChangeUnavailableException.cs
";
        Console.Write(tree);
    }
}

```

**go**

```go
package main

import "fmt"

const tree = `vendingmachine/
├── go.mod
├── main.go                      // runnable entry point
├── vending_machine.go           // the context
├── coin.go                      // denominations
├── item.go                      // immutable product
├── item_shelf.go                // thread safe stock slot
├── inventory.go                 // code -> shelf map
├── state.go                     // the interface
├── idle_state.go
├── has_money_state.go
├── dispense_state.go
├── change_dispenser.go          // float tracking and change
├── payment.go                   // PaymentStrategy, CashPayment, CardPayment
└── errors.go                    // InvalidSelectionError, OutOfStockError,
                                 // InsufficientBalanceError, ChangeUnavailableError
`

func main() {
	fmt.Print(tree)
}

```

---

## 25. Interview Discussion Points

1. Open by naming the State pattern and why this problem demands it, then confirm requirements
2. Draw the state transition diagram early; it is your roadmap and your correctness argument
3. Emphasise that states are stateless and reusable; all mutable data lives on the machine
4. **Call out validation order in selectItem:** existence, stock, balance, change, then transition
5. Show tryDispense as the one atomic point that closes the last item race
6. Explain why change feasibility is checked before dispensing, never after
7. Distinguish State from Strategy when asked; lifecycle versus swappable algorithm
8. **Close with extensibility:** a new payment or a new mode is one new class

---

## 26. Trade-offs and Alternative Designs

The parts below take this one piece at a time, beginning with **State classes versus an enum switch**.

### 26.1 State classes versus an enum switch

A single enum with a switch per action is fewer files and fine for three states. It centralises transitions but reintroduces branching in every method and grows painful as modes multiply. Classes win once behaviour per mode is non trivial.

### 26.2 Stateless versus stateful state objects

We keep states stateless and create them on transition. Alternatively, share singleton instances of each state to avoid allocation. Both are correct; singletons of states pair well with an enum based registry.

### 26.3 Greedy versus dynamic programming change

Greedy is simple and optimal for standard denominations but can fail with a constrained float. Bounded DP always finds change when it exists at a small compute cost. Ship greedy with a DP fallback when the float is low.

### 26.4 Machine level lock versus shelf level lock

One global lock is trivially correct but serialises everything. Per shelf locks add a little care for a lot of concurrency. For a fleet backend this choice matters far more than on one machine.

### 26.5 Exceptions versus result objects

Exceptions keep the happy path clean and are idiomatic Java. Result objects make failures explicit in signatures. In an interview, exceptions with specific types communicate intent fastest.

---

## 27. Production Considerations and Best Practices

- **Hardware confirmation:** complete a sale only when the drop sensor confirms the item fell; otherwise auto refund
- **Crash safety:** persist open transactions so a reboot can resume or refund; never strand customer money
- **Auditability:** log every money movement with a transaction id for reconciliation
- **Telemetry:** publish stock levels, float levels, and faults so operators restock before sellouts
- **Security:** tamper detection on the cash box, signed firmware, and authenticated operator access
- **Observability:** counters for sales, rejections by reason, and change failures reveal issues early
- **Testing:** table driven state transition tests, property tests on change making, and a soak test for the shelf race
- **Idempotency:** card charges carry an idempotency key so retries never double charge

> Find the states, draw the transitions, program to interfaces, and give every responsibility its own small class. That is the whole game.
