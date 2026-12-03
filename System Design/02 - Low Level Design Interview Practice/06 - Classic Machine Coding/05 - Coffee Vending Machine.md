# Coffee Vending Machine

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **Low** · Companies: Flipkart, Swiggy · Full Access

Source: https://algorithmxlr8.io/lld-problems/coffee-vending-machine

## Content

## 1. Problem Statement

**Design a coffee vending machine that serves multiple drinks, espresso, cappuccino, latte, each brewed from a recipe of shared ingredients: water, milk, coffee beans, and sugar.** A customer pays, picks a drink with optional add-ons like extra milk, and the machine brews it, returns change, and tracks ingredient levels for the operator.This looks like the snack vending machine, but two twists change the design. **A drink consumes several shared ingredients at once**, so availability is a multi resource, all or nothing reservation. And **add-ons stack on a base drink**, extra milk on a cappuccino with extra sugar, which is the textbook home of the Decorator pattern.- **Actors:** customers buying drinks, and operators refilling ingredients and tuning recipes
- **Scope:** one machine, several outlets sharing one ingredient inventory, cash with a payment abstraction, in memory
- **Goal:** a design where new drinks and new add-ons are data and decorators, never edits

The snack machine sells one item from one shelf. The coffee machine builds a product from shared parts, and that difference drives every design choice here.

---

## 2. Functional Requirements

**The machine must support the full journey from payment to a hot cup, plus the operator loop that keeps it stocked.**

![](../images/coffee-vending-machine/1783112348520-819091131.png)

- **Accept payment:** coins and notes, with a running balance and a payment abstraction for cards later
- **Serve a menu:** espresso, cappuccino, latte, and black coffee, each defined by a recipe
- **Add-ons:** extra milk, extra sugar, extra shot, stackable on any base drink
- **Check before brewing:** verify balance and reserve every required ingredient, or reject naming what is missing
- **Brew and dispense:** pour the drink and return exact change
- **Cancel:** full refund any time before brewing starts
- **Operator:** refill ingredients, read levels, add or reprice recipes

---

## 3. Non-Functional Requirements

**Ingredient accounting is the honour of this machine:** a cup poured must always equal ingredients deducted, even with several outlets pouring at once.

![](../images/coffee-vending-machine/1783112350256-692990826.png)

### 3.1 Correctness of ingredient accounting

Every millilitre and gram is deducted exactly once, and only for drinks actually served. A rejected order deducts nothing.

### 3.2 Thread safety across outlets

**Multiple outlets share one inventory.** Two lattes must never both be approved when only one latte worth of milk remains.

### 3.3 Extensibility of menu and add-ons

A new drink is one recipe entry; a new add-on is one decorator class. The machine core never changes for menu work.

### 3.4 Performance

Selection and reservation are constant time over a handful of ingredients; brewing time dominates and is hardware bound.

### 3.5 Maintainability

Recipes are data, states are small classes, and money code is isolated, so each concern changes independently.

---

## 4. Clarifying Questions

**Coffee machine scope swings from a single button kettle to a cafe robot, so pin it down.**

- **Menu:** how many drinks, and are add-ons like extra shots in scope?
- **Outlets:** one dispensing point, or several pouring concurrently from shared containers?
- **Payment:** cash only, or should the design anticipate cards and wallets?
- **Recipes:** fixed at build time, or operator editable?
- **Quantities:** do we track real units, millilitres and grams, or abstract portions?
- **Alerts:** should low ingredient levels notify the operator?

**Assumed answers for this design:** four base drinks with three stackable add-ons; three outlets sharing one inventory; cash behind a PaymentStrategy; operator editable recipes; real units in integers; low level alerts noted as an observer extension.

---

## 5. Assumptions & Constraints

**These constraints keep the machine honest and the interview scoped.**

- **Money:** integer paise, no floating point; prices are per beverage after decoration
- **Units:** ingredients tracked as integers: millilitres for liquids, grams for solids
- **Reservation rule:** all ingredients for a drink are reserved atomically before brewing, or none are
- **Session:** one customer per outlet; outlets contend only on the shared inventory
- **Change:** if exact change is impossible the sale is refused before brewing
- **State:** in memory; the database section defines the persistent schema

---

## 6. Core Entities

**The nouns of the problem, each owning exactly one job.**

![](../images/coffee-vending-machine/1783112351954-183176554.png)

- **CoffeeMachine:** the context: owns the balance, the current state, and coordinates a purchase
- **MachineState:** an interface with Idle, HasMoney, and Brewing implementations
- **IngredientInventory:** the shared containers, with the atomic all or nothing reserve
- **Ingredient:** an enum: WATER, MILK, BEANS, SUGAR
- **Recipe:** what a drink needs and costs; RecipeBook maps drink types to recipes
- **Beverage and decorators:** a base drink wrapped by add-ons, each adding cost and ingredient needs
- **PaymentStrategy:** how money is collected: cash now, cards later

---

## 7. Relationships Between Entities

**The ownership story, told with the four relationship kinds.**

![](../images/coffee-vending-machine/1783112354562-663992311.png)

### 7.1 Composition

- **CoffeeMachine composes IngredientInventory and RecipeBook:** they are built with the machine and die with it
- **RecipeBook composes its Recipes:** a recipe belongs to exactly one book

### 7.2 Aggregation

- **Recipe aggregates ingredient amounts:** a map of enum to units, shared vocabulary across recipes
- **A decorator aggregates the beverage it wraps:** the wrapped drink exists in its own right

### 7.3 Association

- **The machine uses a PaymentStrategy** per transaction without owning it
- **States call back into the machine** to reach the inventory, the book, and the balance

### 7.4 Inheritance and realisation

- **Idle, HasMoney, and Brewing implement MachineState**
- **BaseBeverage and BeverageDecorator implement Beverage;** ExtraMilk and ExtraSugar extend the decorator

---

## 8. UML Class Diagram

**One view of the whole design:** the state hierarchy runs the session, the decorator hierarchy builds the product, and the inventory guards the shared containers.

![](../images/coffee-vending-machine/1783112356544-456193561.png)

Reading guide: the open diamond from BeverageDecorator back to Beverage is the decorator loop, a wrapper holding the thing it wraps through the same interface. That one arrow is what makes add-ons stack to any depth.

---

## 9. Design Patterns Used

**Three patterns carry the machine, each chosen by a symptom in the problem.**

### 9.1 State Pattern (the session)

**Why needed:** selecting a drink before paying must behave differently from selecting after paying, and nothing may interrupt a brew in progress.

**Why it is the best choice:** the same reasoning as every machine problem: flags multiply and hide transitions; one class per mode keeps every rule local and testable.

**What it solves:** illegal actions are rejected by construction, and a Cleaning or Maintenance mode later is one new class.

![](../images/coffee-vending-machine/1783112358525-559001722.png)

### 9.2 Decorator Pattern (the add-ons)

**Why needed:** add-ons stack: a cappuccino with extra milk and extra sugar. Subclassing every combination explodes: CappuccinoWithMilk, CappuccinoWithMilkAndSugar, and so on forever.

**Why it is the best choice:** each decorator wraps any Beverage and adds its own cost and ingredient needs. Combinations are free: wrap in any order, to any depth, no new classes per combination.

**What it solves:** the combination explosion, and it keeps pricing and ingredient math composable: the final cost and needs are computed by walking the wrappers.

![](../images/coffee-vending-machine/1783112360269-763364103.png)

### 9.3 Strategy Pattern (payment)

**Why needed and what it solves:** cash today, cards and UPI tomorrow. One PaymentStrategy interface keeps the machine frozen while payment tech evolves, exactly as in the snack machine.

### 9.4 Factory and Observer (supporting roles)

**The RecipeBook is a small factory:** it turns a drink type into a configured Recipe. **Low ingredient alerts are observers** on the inventory, keeping notifications out of the core.

> State runs the session, Decorator builds the drink, Strategy takes the money. Three symptoms, three patterns, zero buzzwords.

---

## 10. Class Design

**Each class in one breath: responsibility, attributes, methods.**

### 10.1 CoffeeMachine

- **Responsibility:** own the purchase context and delegate every action to the current state
- **Attributes:** state, balance, inventory, recipeBook, pending beverage
- **Methods:** insertMoney(amount), selectDrink(type, addons), dispense(), refund(), plus operator refill and levels

### 10.2 The state implementations

- **IdleState:** accepts money and moves to HasMoney; rejects selection and refund
- **HasMoneyState:** accumulates money; on selection builds the decorated beverage, checks the balance, reserves ingredients atomically, then moves to Brewing
- **BrewingState:** pours the drink, returns change, resets, and goes back to Idle; rejects everything else mid brew

### 10.3 IngredientInventory

- **Responsibility:** the single guardian of shared stock, with the atomic multi ingredient reserve
- **Attributes:** an EnumMap of Ingredient to units
- **Methods:** tryReserve(needs) checking all then deducting all inside one lock, refill(ingredient, qty), level(ingredient)

### 10.4 Recipe, RecipeBook, and the beverages

- **Recipe:** immutable needs map plus a price
- **RecipeBook:** drink type to recipe, operator editable
- **BaseBeverage:** wraps a recipe as the innermost Beverage
- **BeverageDecorator and children:** add cost and needs on top of whatever they wrap

---

## 11. Interface Design

**Three interfaces isolate the three axes of change:** session mode, product composition, and payment method.

![](../images/coffee-vending-machine/1783112361891-404714724.png)

**java**

```java
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        CoffeeMachine machine = new CoffeeMachine();
        MachineState state = new PrintingState();
        state.insertMoney(machine, 200);
        state.selectDrink(machine, DrinkType.CAPPUCCINO, List.of(AddOn.EXTRA_MILK));
        state.dispense(machine);
        state.refund(machine);

        Beverage drink = new PlainEspresso();
        System.out.println(drink.description() + " costs " + drink.cost() + " and needs " + drink.needs());

        PaymentStrategy payment = new CashPayment();
        System.out.println("Paid " + drink.cost() + ": " + (payment.pay(drink.cost()) ? "yes" : "no"));
    }
}

interface MachineState {
    void insertMoney(CoffeeMachine m, long amount);
    void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void dispense(CoffeeMachine m);
    void refund(CoffeeMachine m);
}

interface Beverage {
    long cost();                                  // price after all wrappers
    Map<Ingredient, Integer> needs();             // combined ingredient demand
    String description();
}

interface PaymentStrategy {
    boolean pay(long amount);
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class CoffeeMachine {
}

class PrintingState implements MachineState {
    public void insertMoney(CoffeeMachine m, long amount) {
        System.out.println("insertMoney " + amount);
    }
    public void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons) {
        System.out.println("selectDrink " + type + " " + addons);
    }
    public void dispense(CoffeeMachine m) {
        System.out.println("dispense");
    }
    public void refund(CoffeeMachine m) {
        System.out.println("refund");
    }
}

class PlainEspresso implements Beverage {
    public long cost() { return 80; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = new EnumMap<>(Ingredient.class);
        n.put(Ingredient.WATER, 30);
        n.put(Ingredient.BEANS, 18);
        return n;
    }
    public String description() { return "ESPRESSO"; }
}

class CashPayment implements PaymentStrategy {
    public boolean pay(long amount) {
        return amount > 0;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

class CoffeeMachine;   // full definition shown in a later block
enum class DrinkType;  // full definition shown in a later block
enum class AddOn;      // full definition shown in a later block
enum class Ingredient; // full definition shown in a later block

struct MachineState {
    virtual void insertMoney(CoffeeMachine& m, long amount) = 0;
    virtual void selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) = 0;
    virtual void dispense(CoffeeMachine& m) = 0;
    virtual void refund(CoffeeMachine& m) = 0;
    virtual ~MachineState() = default;
};

struct Beverage {
    virtual long cost() = 0;                          // price after all wrappers
    virtual std::map<Ingredient, int> needs() = 0;    // combined ingredient demand
    virtual std::string description() = 0;
    virtual ~Beverage() = default;
};

struct PaymentStrategy {
    virtual bool pay(long amount) = 0;
    virtual ~PaymentStrategy() = default;
};

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };
enum class AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

std::string name(AddOn a) {
    switch (a) {
        case AddOn::EXTRA_MILK: return "EXTRA_MILK";
        case AddOn::EXTRA_SUGAR: return "EXTRA_SUGAR";
        case AddOn::EXTRA_SHOT: return "EXTRA_SHOT";
    }
    return "";
}

std::string show(const std::map<Ingredient, int>& needs) {
    std::string s = "{";
    for (auto& [ing, units] : needs) {
        if (s.size() > 1) s += ", ";
        s += name(ing) + "=" + std::to_string(units);
    }
    return s + "}";
}

class CoffeeMachine {
};

class PrintingState : public MachineState {
public:
    void insertMoney(CoffeeMachine&, long amount) override {
        std::cout << "insertMoney " << amount << "\n";
    }
    void selectDrink(CoffeeMachine&, DrinkType type, const std::vector<AddOn>& addons) override {
        std::string list = "[";
        for (size_t i = 0; i < addons.size(); i++) {
            if (i > 0) list += ", ";
            list += name(addons[i]);
        }
        std::cout << "selectDrink " << name(type) << " " << list << "]\n";
    }
    void dispense(CoffeeMachine&) override { std::cout << "dispense\n"; }
    void refund(CoffeeMachine&) override { std::cout << "refund\n"; }
};

class PlainEspresso : public Beverage {
public:
    long cost() override { return 80; }
    std::map<Ingredient, int> needs() override {
        return { {Ingredient::WATER, 30}, {Ingredient::BEANS, 18} };
    }
    std::string description() override { return "ESPRESSO"; }
};

class CashPayment : public PaymentStrategy {
public:
    bool pay(long amount) override { return amount > 0; }
};

int main() {
    CoffeeMachine machine;
    PrintingState printing;
    MachineState& state = printing;
    state.insertMoney(machine, 200);
    state.selectDrink(machine, DrinkType::CAPPUCCINO, { AddOn::EXTRA_MILK });
    state.dispense(machine);
    state.refund(machine);

    PlainEspresso espresso;
    Beverage& drink = espresso;
    std::cout << drink.description() << " costs " << drink.cost() << " and needs " << show(drink.needs()) << "\n";

    CashPayment cash;
    PaymentStrategy& payment = cash;
    std::cout << "Paid " << drink.cost() << ": " << (payment.pay(drink.cost()) ? "yes" : "no") << "\n";
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod
from enum import Enum
from typing import Dict, List


class MachineState(ABC):
    @abstractmethod
    def insert_money(self, m: "CoffeeMachine", amount: int) -> None: ...
    @abstractmethod
    def select_drink(self, m: "CoffeeMachine", drink_type: "DrinkType", addons: List["AddOn"]) -> None: ...
    @abstractmethod
    def dispense(self, m: "CoffeeMachine") -> None: ...
    @abstractmethod
    def refund(self, m: "CoffeeMachine") -> None: ...


class Beverage(ABC):
    @abstractmethod
    def cost(self) -> int: ...                            # price after all wrappers
    @abstractmethod
    def needs(self) -> Dict["Ingredient", int]: ...        # combined ingredient demand
    @abstractmethod
    def description(self) -> str: ...


class PaymentStrategy(ABC):
    @abstractmethod
    def pay(self, amount: int) -> bool: ...


class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class AddOn(Enum):
    EXTRA_MILK = "extra_milk"
    EXTRA_SUGAR = "extra_sugar"
    EXTRA_SHOT = "extra_shot"


def show(needs: Dict[Ingredient, int]) -> str:
    parts = [f"{i.name}={needs[i]}" for i in Ingredient if i in needs]
    return "{" + ", ".join(parts) + "}"


class CoffeeMachine:
    pass


class PrintingState(MachineState):
    def insert_money(self, m, amount):
        print(f"insertMoney {amount}")

    def select_drink(self, m, drink_type, addons):
        names = ", ".join(a.name for a in addons)
        print(f"selectDrink {drink_type.name} [{names}]")

    def dispense(self, m):
        print("dispense")

    def refund(self, m):
        print("refund")


class PlainEspresso(Beverage):
    def cost(self) -> int:
        return 80

    def needs(self) -> Dict[Ingredient, int]:
        return {Ingredient.WATER: 30, Ingredient.BEANS: 18}

    def description(self) -> str:
        return "ESPRESSO"


class CashPayment(PaymentStrategy):
    def pay(self, amount: int) -> bool:
        return amount > 0


def main():
    machine = CoffeeMachine()
    state: MachineState = PrintingState()
    state.insert_money(machine, 200)
    state.select_drink(machine, DrinkType.CAPPUCCINO, [AddOn.EXTRA_MILK])
    state.dispense(machine)
    state.refund(machine)

    drink: Beverage = PlainEspresso()
    print(f"{drink.description()} costs {drink.cost()} and needs {show(drink.needs())}")

    payment: PaymentStrategy = CashPayment()
    print(f"Paid {drink.cost()}: {'yes' if payment.pay(drink.cost()) else 'no'}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        CoffeeMachine machine = new CoffeeMachine();
        MachineState state = new PrintingState();
        state.InsertMoney(machine, 200);
        state.SelectDrink(machine, DrinkType.CAPPUCCINO, new List<AddOn> { AddOn.EXTRA_MILK });
        state.Dispense(machine);
        state.Refund(machine);

        Beverage drink = new PlainEspresso();
        Console.WriteLine(drink.Description() + " costs " + drink.Cost() + " and needs " + Show(drink.Needs()));

        PaymentStrategy payment = new CashPayment();
        Console.WriteLine("Paid " + drink.Cost() + ": " + (payment.Pay(drink.Cost()) ? "yes" : "no"));
    }

    static string Show(Dictionary<Ingredient, int> needs)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (needs.ContainsKey(i))
            {
                parts.Add(i + "=" + needs[i]);
            }
        }
        return "{" + string.Join(", ", parts) + "}";
    }
}

interface MachineState
{
    void InsertMoney(CoffeeMachine m, long amount);
    void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void Dispense(CoffeeMachine m);
    void Refund(CoffeeMachine m);
}

interface Beverage
{
    long Cost();
    Dictionary<Ingredient, int> Needs();
    string Description();
}

interface PaymentStrategy
{
    bool Pay(long amount);
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class CoffeeMachine
{
}

class PrintingState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long amount)
    {
        Console.WriteLine("insertMoney " + amount);
    }

    public void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons)
    {
        Console.WriteLine("selectDrink " + type + " [" + string.Join(", ", addons.Select(a => a.ToString())) + "]");
    }

    public void Dispense(CoffeeMachine m)
    {
        Console.WriteLine("dispense");
    }

    public void Refund(CoffeeMachine m)
    {
        Console.WriteLine("refund");
    }
}

class PlainEspresso : Beverage
{
    public long Cost() { return 80; }

    public Dictionary<Ingredient, int> Needs()
    {
        Dictionary<Ingredient, int> n = new Dictionary<Ingredient, int>();
        n[Ingredient.WATER] = 30;
        n[Ingredient.BEANS] = 18;
        return n;
    }

    public string Description() { return "ESPRESSO"; }
}

class CashPayment : PaymentStrategy
{
    public bool Pay(long amount)
    {
        return amount > 0;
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

type MachineState interface {
	InsertMoney(m *CoffeeMachine, amount int64)
	SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn)
	Dispense(m *CoffeeMachine)
	Refund(m *CoffeeMachine)
}

type Beverage interface {
	Cost() int64
	Needs() map[Ingredient]int
	Description() string
}

type PaymentStrategy interface {
	Pay(amount int64) bool
}

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type AddOn int

const (
	ExtraMilkAddOn AddOn = iota
	ExtraSugarAddOn
	ExtraShotAddOn
)

func (a AddOn) String() string {
	return [...]string{"EXTRA_MILK", "EXTRA_SUGAR", "EXTRA_SHOT"}[a]
}

func show(needs map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := needs[i]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", i, u))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

type CoffeeMachine struct{}

type PrintingState struct{}

func (PrintingState) InsertMoney(m *CoffeeMachine, amount int64) {
	fmt.Printf("insertMoney %d\n", amount)
}

func (PrintingState) SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn) {
	fmt.Printf("selectDrink %s %v\n", drinkType, addons)
}

func (PrintingState) Dispense(m *CoffeeMachine) {
	fmt.Println("dispense")
}

func (PrintingState) Refund(m *CoffeeMachine) {
	fmt.Println("refund")
}

type PlainEspresso struct{}

func (PlainEspresso) Cost() int64 { return 80 }

func (PlainEspresso) Needs() map[Ingredient]int {
	return map[Ingredient]int{Water: 30, Beans: 18}
}

func (PlainEspresso) Description() string { return "ESPRESSO" }

type CashPayment struct{}

func (CashPayment) Pay(amount int64) bool {
	return amount > 0
}

func main() {
	machine := &CoffeeMachine{}
	var state MachineState = PrintingState{}
	state.InsertMoney(machine, 200)
	state.SelectDrink(machine, Cappuccino, []AddOn{ExtraMilkAddOn})
	state.Dispense(machine)
	state.Refund(machine)

	var drink Beverage = PlainEspresso{}
	fmt.Printf("%s costs %d and needs %s\n", drink.Description(), drink.Cost(), show(drink.Needs()))

	var payment PaymentStrategy = CashPayment{}
	answer := "no"
	if payment.Pay(drink.Cost()) {
		answer = "yes"
	}
	fmt.Printf("Paid %d: %s\n", drink.Cost(), answer)
}

```

**Why Beverage is the interesting one:** both the base drink and every decorator implement it, so the machine holds one Beverage reference and never knows how many wrappers are inside. cost() and needs() recurse through the stack naturally.

---

## 12. Sequence Diagrams

**Three workflows define the machine:** a decorated happy path, a clean ingredient rejection, and two outlets racing on the last milk.

### 12.1 Happy path: cappuccino with extra milk

![](../images/coffee-vending-machine/1783112363662-488612753.png)

The recipe is fetched, decorated, priced, and only then is the inventory asked to reserve. **Reservation happens before any brewing**, so a poured cup is always fully paid and fully stocked.

### 12.2 Failure path: ingredient short

![](../images/coffee-vending-machine/1783112365406-900531767.png)

The reserve is all or nothing, so the failed latte deducts **nothing**, and the same customer immediately buys a black coffee that needs no milk. Naming the missing ingredient is a small UX touch interviewers reward.

### 12.3 Race path: two outlets, last of the milk

![](../images/coffee-vending-machine/1783112367665-383315560.png)

With 80ml of milk and two 60ml lattes requested simultaneously, **the synchronized reserve admits exactly one.** The loser gets a clean rejection, and the books still balance.

---

## 13. Important Workflows

**The purchase pipeline has two gates: money, then ingredients.** Both must pass before anything is consumed.

![](../images/coffee-vending-machine/1783112369535-730332404.png)

### 13.1 Happy path, step by step

1. The customer inserts money; the machine shows the balance and enters HasMoney
2. The customer picks a drink and add-ons; the machine builds the decorated beverage
3. Gate one: the balance must cover the decorated cost
4. Gate two: tryReserve deducts every required ingredient atomically
5. The machine brews, pours, and returns change
6. The machine resets to Idle for the next customer

### 13.2 Failure scenarios

- **Balance short:** the selection is rejected with the exact shortfall; the customer adds money or cancels
- **Ingredient short:** rejected naming the ingredient; nothing deducted; other drinks remain available
- **Change impossible:** refused before reserving, protecting the customer
- **Cancel in HasMoney:** full refund, back to Idle
- **Brew hardware fault:** reserved ingredients are released back and the customer refunded, the one compensating path

---

## 14. Public APIs / Methods

**Customers see four methods; operators see three.**

![](../images/coffee-vending-machine/1783112371233-342071362.png)

**java**

```java
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        CoffeeMachine m = new CoffeeMachine();
        Map<Ingredient, Integer> needs = new EnumMap<>(Ingredient.class);
        needs.put(Ingredient.WATER, 100);
        needs.put(Ingredient.MILK, 60);
        needs.put(Ingredient.BEANS, 18);
        m.addRecipe(DrinkType.CAPPUCCINO, new Recipe(needs, 120));
        m.refill(Ingredient.WATER, 2000);
        m.refill(Ingredient.MILK, 500);
        m.refill(Ingredient.BEANS, 300);
        System.out.println("Levels: " + m.levels());

        m.insertMoney(200);
        m.selectDrink(DrinkType.CAPPUCCINO, List.of(AddOn.EXTRA_MILK));
        m.dispense();
        System.out.println("Levels: " + m.levels());

        m.insertMoney(50);
        m.refund();
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class Recipe {
    private final Map<Ingredient, Integer> needs;
    private final long price;
    Recipe(Map<Ingredient, Integer> needs, long price) { this.needs = new EnumMap<>(needs); this.price = price; }
    Map<Ingredient, Integer> getNeeds() { return needs; }
    long getPrice() { return price; }
}

class CoffeeMachine {
    private final Map<Ingredient, Integer> stock = new EnumMap<>(Ingredient.class);
    private final Map<DrinkType, Recipe> recipes = new EnumMap<>(DrinkType.class);
    private long balance;
    private DrinkType selected;
    private List<AddOn> selectedAddons;

    // customer facing
    public void insertMoney(long amount) {
        balance += amount;
        System.out.println("Balance: " + balance);
    }
    public void selectDrink(DrinkType type, List<AddOn> addons) {
        selected = type;
        selectedAddons = addons;
        System.out.println("Selected: " + type + " " + addons);
    }
    public void dispense() {                     // driven by BrewingState
        Recipe r = recipes.get(selected);
        long cost = r.getPrice();
        r.getNeeds().forEach((i, u) -> stock.merge(i, -u, Integer::sum));
        for (AddOn a : selectedAddons) {
            switch (a) {
                case EXTRA_MILK:  cost += 20; stock.merge(Ingredient.MILK, -30, Integer::sum); break;
                case EXTRA_SUGAR: cost += 10; stock.merge(Ingredient.SUGAR, -5, Integer::sum); break;
                case EXTRA_SHOT:  cost += 30; stock.merge(Ingredient.BEANS, -9, Integer::sum); break;
            }
        }
        System.out.println("Dispensed: " + selected + ", change " + (balance - cost));
        balance = 0;
    }
    public void refund() {
        System.out.println("Refund: " + balance);
        balance = 0;
    }

    // operator facing
    public void refill(Ingredient ing, int units) { stock.merge(ing, units, Integer::sum); }
    public Map<Ingredient, Integer> levels() { return new EnumMap<>(stock); }
    public void addRecipe(DrinkType type, Recipe recipe) { recipes.put(type, recipe); }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };
enum class AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

std::string name(AddOn a) {
    switch (a) {
        case AddOn::EXTRA_MILK: return "EXTRA_MILK";
        case AddOn::EXTRA_SUGAR: return "EXTRA_SUGAR";
        case AddOn::EXTRA_SHOT: return "EXTRA_SHOT";
    }
    return "";
}

std::string show(const std::map<Ingredient, int>& m) {
    std::string s = "{";
    for (auto& [ing, units] : m) {
        if (s.size() > 1) s += ", ";
        s += name(ing) + "=" + std::to_string(units);
    }
    return s + "}";
}

class Recipe {
public:
    Recipe(std::map<Ingredient, int> needs, long price) : needs_(std::move(needs)), price_(price) {}
    std::map<Ingredient, int> getNeeds() const { return needs_; }
    long getPrice() const { return price_; }

private:
    std::map<Ingredient, int> needs_;
    long price_;
};

class CoffeeMachine {
public:
    // customer facing
    void insertMoney(long amount) {
        balance_ += amount;
        std::cout << "Balance: " << balance_ << "\n";
    }
    void selectDrink(DrinkType type, const std::vector<AddOn>& addons) {
        selected_ = type;
        selectedAddons_ = addons;
        std::string list = "[";
        for (size_t i = 0; i < addons.size(); i++) {
            if (i > 0) list += ", ";
            list += name(addons[i]);
        }
        std::cout << "Selected: " << name(type) << " " << list << "]\n";
    }
    void dispense() {                                // driven by BrewingState
        const Recipe& r = recipes_.at(selected_);
        long cost = r.getPrice();
        for (auto& [ing, units] : r.getNeeds()) stock_[ing] -= units;
        for (AddOn a : selectedAddons_) {
            switch (a) {
                case AddOn::EXTRA_MILK:  cost += 20; stock_[Ingredient::MILK] -= 30; break;
                case AddOn::EXTRA_SUGAR: cost += 10; stock_[Ingredient::SUGAR] -= 5; break;
                case AddOn::EXTRA_SHOT:  cost += 30; stock_[Ingredient::BEANS] -= 9; break;
            }
        }
        std::cout << "Dispensed: " << name(selected_) << ", change " << (balance_ - cost) << "\n";
        balance_ = 0;
    }
    void refund() {
        std::cout << "Refund: " << balance_ << "\n";
        balance_ = 0;
    }

    // operator facing
    void refill(Ingredient ing, int units) { stock_[ing] += units; }
    std::map<Ingredient, int> levels() { return stock_; }
    void addRecipe(DrinkType type, Recipe recipe) { recipes_.emplace(type, std::move(recipe)); }

private:
    std::map<Ingredient, int> stock_;
    std::map<DrinkType, Recipe> recipes_;
    long balance_ = 0;
    DrinkType selected_ = DrinkType::ESPRESSO;
    std::vector<AddOn> selectedAddons_;
};

int main() {
    CoffeeMachine m;
    m.addRecipe(DrinkType::CAPPUCCINO,
        Recipe({ {Ingredient::WATER, 100}, {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} }, 120));
    m.refill(Ingredient::WATER, 2000);
    m.refill(Ingredient::MILK, 500);
    m.refill(Ingredient::BEANS, 300);
    std::cout << "Levels: " << show(m.levels()) << "\n";

    m.insertMoney(200);
    m.selectDrink(DrinkType::CAPPUCCINO, { AddOn::EXTRA_MILK });
    m.dispense();
    std::cout << "Levels: " << show(m.levels()) << "\n";

    m.insertMoney(50);
    m.refund();
    return 0;
}

```

**python**

```python
from enum import Enum
from typing import Dict, List, Optional


class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class AddOn(Enum):
    EXTRA_MILK = "extra_milk"
    EXTRA_SUGAR = "extra_sugar"
    EXTRA_SHOT = "extra_shot"


def show(levels: Dict[Ingredient, int]) -> str:
    parts = [f"{i.name}={levels[i]}" for i in Ingredient if i in levels]
    return "{" + ", ".join(parts) + "}"


class Recipe:
    def __init__(self, needs: Dict[Ingredient, int], price: int):
        self._needs = dict(needs)
        self._price = price

    def get_needs(self) -> Dict[Ingredient, int]: return dict(self._needs)
    def get_price(self) -> int: return self._price


class CoffeeMachine:
    def __init__(self):
        self._stock: Dict[Ingredient, int] = {}
        self._recipes: Dict[DrinkType, Recipe] = {}
        self._balance = 0
        self._selected: Optional[DrinkType] = None
        self._selected_addons: List[AddOn] = []

    # customer facing
    def insert_money(self, amount: int) -> None:
        self._balance += amount
        print(f"Balance: {self._balance}")

    def select_drink(self, drink_type: DrinkType, addons: List[AddOn]) -> None:
        self._selected = drink_type
        self._selected_addons = list(addons)
        names = ", ".join(a.name for a in addons)
        print(f"Selected: {drink_type.name} [{names}]")

    def dispense(self) -> None:                        # driven by BrewingState
        r = self._recipes[self._selected]
        cost = r.get_price()
        for ing, units in r.get_needs().items():
            self._stock[ing] = self._stock.get(ing, 0) - units
        for a in self._selected_addons:
            if a == AddOn.EXTRA_MILK:
                cost += 20
                self._stock[Ingredient.MILK] = self._stock.get(Ingredient.MILK, 0) - 30
            elif a == AddOn.EXTRA_SUGAR:
                cost += 10
                self._stock[Ingredient.SUGAR] = self._stock.get(Ingredient.SUGAR, 0) - 5
            elif a == AddOn.EXTRA_SHOT:
                cost += 30
                self._stock[Ingredient.BEANS] = self._stock.get(Ingredient.BEANS, 0) - 9
        print(f"Dispensed: {self._selected.name}, change {self._balance - cost}")
        self._balance = 0

    def refund(self) -> None:
        print(f"Refund: {self._balance}")
        self._balance = 0

    # operator facing
    def refill(self, ing: Ingredient, units: int) -> None:
        self._stock[ing] = self._stock.get(ing, 0) + units

    def levels(self) -> Dict[Ingredient, int]:
        return dict(self._stock)

    def add_recipe(self, drink_type: DrinkType, recipe: Recipe) -> None:
        self._recipes[drink_type] = recipe


def main():
    m = CoffeeMachine()
    m.add_recipe(DrinkType.CAPPUCCINO,
                 Recipe({Ingredient.WATER: 100, Ingredient.MILK: 60, Ingredient.BEANS: 18}, 120))
    m.refill(Ingredient.WATER, 2000)
    m.refill(Ingredient.MILK, 500)
    m.refill(Ingredient.BEANS, 300)
    print(f"Levels: {show(m.levels())}")

    m.insert_money(200)
    m.select_drink(DrinkType.CAPPUCCINO, [AddOn.EXTRA_MILK])
    m.dispense()
    print(f"Levels: {show(m.levels())}")

    m.insert_money(50)
    m.refund()


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        CoffeeMachine m = new CoffeeMachine();
        Dictionary<Ingredient, int> needs = new Dictionary<Ingredient, int>();
        needs[Ingredient.WATER] = 100;
        needs[Ingredient.MILK] = 60;
        needs[Ingredient.BEANS] = 18;
        m.AddRecipe(DrinkType.CAPPUCCINO, new Recipe(needs, 120));
        m.Refill(Ingredient.WATER, 2000);
        m.Refill(Ingredient.MILK, 500);
        m.Refill(Ingredient.BEANS, 300);
        Console.WriteLine("Levels: " + Show(m.Levels()));

        m.InsertMoney(200);
        m.SelectDrink(DrinkType.CAPPUCCINO, new List<AddOn> { AddOn.EXTRA_MILK });
        m.Dispense();
        Console.WriteLine("Levels: " + Show(m.Levels()));

        m.InsertMoney(50);
        m.Refund();
    }

    static string Show(Dictionary<Ingredient, int> levels)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (levels.ContainsKey(i))
            {
                parts.Add(i + "=" + levels[i]);
            }
        }
        return "{" + string.Join(", ", parts) + "}";
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class Recipe
{
    private readonly Dictionary<Ingredient, int> needs;
    private readonly long price;

    public Recipe(Dictionary<Ingredient, int> needs, long price)
    {
        this.needs = new Dictionary<Ingredient, int>(needs);
        this.price = price;
    }

    public Dictionary<Ingredient, int> GetNeeds() { return needs; }
    public long GetPrice() { return price; }
}

class CoffeeMachine
{
    private readonly Dictionary<Ingredient, int> stock = new Dictionary<Ingredient, int>();
    private readonly Dictionary<DrinkType, Recipe> recipes = new Dictionary<DrinkType, Recipe>();
    private long balance;
    private DrinkType selected;
    private List<AddOn> selectedAddons = new List<AddOn>();

    public void InsertMoney(long amount)
    {
        balance += amount;
        Console.WriteLine("Balance: " + balance);
    }

    public void SelectDrink(DrinkType type, List<AddOn> addons)
    {
        selected = type;
        selectedAddons = addons;
        Console.WriteLine("Selected: " + type + " [" + string.Join(", ", addons.Select(a => a.ToString())) + "]");
    }

    public void Dispense()
    {
        Recipe r = recipes[selected];
        long cost = r.GetPrice();
        foreach (KeyValuePair<Ingredient, int> e in r.GetNeeds())
        {
            Add(e.Key, -e.Value);
        }
        foreach (AddOn a in selectedAddons)
        {
            switch (a)
            {
                case AddOn.EXTRA_MILK: cost += 20; Add(Ingredient.MILK, -30); break;
                case AddOn.EXTRA_SUGAR: cost += 10; Add(Ingredient.SUGAR, -5); break;
                case AddOn.EXTRA_SHOT: cost += 30; Add(Ingredient.BEANS, -9); break;
            }
        }
        Console.WriteLine("Dispensed: " + selected + ", change " + (balance - cost));
        balance = 0;
    }

    public void Refund()
    {
        Console.WriteLine("Refund: " + balance);
        balance = 0;
    }

    public void Refill(Ingredient ing, int units) { Add(ing, units); }
    public Dictionary<Ingredient, int> Levels() { return new Dictionary<Ingredient, int>(stock); }
    public void AddRecipe(DrinkType type, Recipe recipe) { recipes[type] = recipe; }

    private void Add(Ingredient ing, int units)
    {
        int current;
        stock.TryGetValue(ing, out current);
        stock[ing] = current + units;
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

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type AddOn int

const (
	ExtraMilkAddOn AddOn = iota
	ExtraSugarAddOn
	ExtraShotAddOn
)

func (a AddOn) String() string {
	return [...]string{"EXTRA_MILK", "EXTRA_SUGAR", "EXTRA_SHOT"}[a]
}

func show(levels map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := levels[i]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", i, u))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

type Recipe struct {
	needs map[Ingredient]int
	price int64
}

func NewRecipe(needs map[Ingredient]int, price int64) *Recipe {
	copied := map[Ingredient]int{}
	for i, u := range needs {
		copied[i] = u
	}
	return &Recipe{needs: copied, price: price}
}

func (r *Recipe) GetNeeds() map[Ingredient]int { return r.needs }
func (r *Recipe) GetPrice() int64              { return r.price }

type CoffeeMachine struct {
	stock          map[Ingredient]int
	recipes        map[DrinkType]*Recipe
	balance        int64
	selected       DrinkType
	selectedAddons []AddOn
}

func NewCoffeeMachine() *CoffeeMachine {
	return &CoffeeMachine{stock: map[Ingredient]int{}, recipes: map[DrinkType]*Recipe{}}
}

func (m *CoffeeMachine) InsertMoney(amount int64) {
	m.balance += amount
	fmt.Printf("Balance: %d\n", m.balance)
}

func (m *CoffeeMachine) SelectDrink(drinkType DrinkType, addons []AddOn) {
	m.selected = drinkType
	m.selectedAddons = addons
	fmt.Printf("Selected: %s %v\n", drinkType, addons)
}

func (m *CoffeeMachine) Dispense() {
	r := m.recipes[m.selected]
	cost := r.GetPrice()
	for i, u := range r.GetNeeds() {
		m.stock[i] -= u
	}
	for _, a := range m.selectedAddons {
		switch a {
		case ExtraMilkAddOn:
			cost += 20
			m.stock[Milk] -= 30
		case ExtraSugarAddOn:
			cost += 10
			m.stock[Sugar] -= 5
		case ExtraShotAddOn:
			cost += 30
			m.stock[Beans] -= 9
		}
	}
	fmt.Printf("Dispensed: %s, change %d\n", m.selected, m.balance-cost)
	m.balance = 0
}

func (m *CoffeeMachine) Refund() {
	fmt.Printf("Refund: %d\n", m.balance)
	m.balance = 0
}

func (m *CoffeeMachine) Refill(ing Ingredient, units int) { m.stock[ing] += units }

func (m *CoffeeMachine) Levels() map[Ingredient]int {
	copied := map[Ingredient]int{}
	for i, u := range m.stock {
		copied[i] = u
	}
	return copied
}

func (m *CoffeeMachine) AddRecipe(drinkType DrinkType, recipe *Recipe) { m.recipes[drinkType] = recipe }

func main() {
	m := NewCoffeeMachine()
	m.AddRecipe(Cappuccino, NewRecipe(map[Ingredient]int{Water: 100, Milk: 60, Beans: 18}, 120))
	m.Refill(Water, 2000)
	m.Refill(Milk, 500)
	m.Refill(Beans, 300)
	fmt.Println("Levels: " + show(m.Levels()))

	m.InsertMoney(200)
	m.SelectDrink(Cappuccino, []AddOn{ExtraMilkAddOn})
	m.Dispense()
	fmt.Println("Levels: " + show(m.Levels()))

	m.InsertMoney(50)
	m.Refund()
}

```

- **selectDrink:** the heart: decorate, price check, atomic reserve, then transition to Brewing
- **refund:** legal in HasMoney; a no op rejection in Idle; refused mid brew
- **refill and levels:** operator loop; refill also clears any low stock alert

---

## 15. Exception Handling

**Failures are specific, name the cause, and never leave ingredients half deducted.**

![](../images/coffee-vending-machine/1783112372861-226836782.png)

### 15.1 Invalid inputs

- **UnknownDrinkException:** a type with no recipe in the book
- **InvalidAmountException:** zero or negative money rejected at the door

### 15.2 Resource unavailable

- **IngredientUnavailableException:** carries the ingredient name and how much was missing
- **ChangeUnavailableException:** raised before reservation, sale refused safely

### 15.3 Business rule violations

- **InsufficientBalanceException:** carries cost and current balance
- **IllegalStateException:** any action attempted in the wrong session state

### 15.4 System failures

- **BrewFailureException:** triggers the compensating path: release reserved units, refund the customer
- **Guarantee:** every exception leaves inventory equal to what was actually poured

---

## 16. Concurrency Considerations

**The shared inventory is the whole concurrency story, and it is a multi resource version of the last item problem.**

![](../images/coffee-vending-machine/1783112374539-284664529.png)

### 16.1 Race conditions

- **Two outlets, one ingredient:** both see enough milk, both deduct, stock goes negative
- **Partial deduction:** outlet one takes the milk while outlet two takes the beans, and neither can finish
- **Refill during reserve:** an operator refill interleaving with a reservation

### 16.2 Synchronization requirements

**The reserve must check every ingredient and deduct every ingredient as one indivisible step.** Locking per ingredient invites deadlock and partial states; one lock on the whole inventory is correct and, with a handful of ingredients, contention free in practice.

### 16.3 Thread safety mechanisms

**java**

```java
import java.util.EnumMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        IngredientInventory inventory = new IngredientInventory();
        inventory.refill(Ingredient.MILK, 80);
        inventory.refill(Ingredient.BEANS, 100);

        Map<Ingredient, Integer> latte = new EnumMap<>(Ingredient.class);
        latte.put(Ingredient.MILK, 60);
        latte.put(Ingredient.BEANS, 18);

        AtomicInteger reserved = new AtomicInteger();
        Thread[] outlets = new Thread[2];
        for (int i = 0; i < outlets.length; i++) {
            outlets[i] = new Thread(() -> {
                if (inventory.tryReserve(latte)) reserved.incrementAndGet();
            });
            outlets[i].start();
        }
        for (Thread t : outlets) t.join();
        System.out.println("Lattes reserved: " + reserved.get());

        Map<Ingredient, Integer> big = new EnumMap<>(Ingredient.class);
        big.put(Ingredient.MILK, 20);
        big.put(Ingredient.BEANS, 500);
        System.out.println("Reserve 20 milk and 500 beans: " + inventory.tryReserve(big));

        Map<Ingredient, Integer> lastMilk = new EnumMap<>(Ingredient.class);
        lastMilk.put(Ingredient.MILK, 20);
        System.out.println("Reserve 20 milk: " + inventory.tryReserve(lastMilk));

        inventory.release(latte);
        System.out.println("Latte after release: " + inventory.tryReserve(latte));
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }

class IngredientInventory {
    private final Map<Ingredient, Integer> stock = new EnumMap<>(Ingredient.class);

    // all or nothing: check everything, then deduct everything, in one lock
    public synchronized boolean tryReserve(Map<Ingredient, Integer> needs) {
        for (Map.Entry<Ingredient, Integer> e : needs.entrySet())
            if (stock.getOrDefault(e.getKey(), 0) < e.getValue())
                return false;                       // reject, nothing touched
        for (Map.Entry<Ingredient, Integer> e : needs.entrySet())
            stock.merge(e.getKey(), -e.getValue(), Integer::sum);
        return true;                                // fully reserved
    }
    public synchronized void release(Map<Ingredient, Integer> needs) {
        needs.forEach((i, u) -> stock.merge(i, u, Integer::sum));   // compensation
    }
    public synchronized void refill(Ingredient i, int units) {
        stock.merge(i, units, Integer::sum);
    }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <map>
#include <mutex>
#include <thread>
#include <vector>

enum class Ingredient { WATER, MILK, BEANS, SUGAR };

class IngredientInventory {
public:
    // all or nothing: check everything, then deduct everything, in one lock
    bool tryReserve(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs)
            if (stock_[ing] < units) return false;      // reject, nothing touched
        for (auto& [ing, units] : needs)
            stock_[ing] -= units;
        return true;                                    // fully reserved
    }
    void release(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs) stock_[ing] += units;   // compensation
    }
    void refill(Ingredient i, int units) {
        std::lock_guard<std::mutex> lock(mutex_);
        stock_[i] += units;
    }

private:
    std::map<Ingredient, int> stock_;
    std::mutex mutex_;
};

int main() {
    IngredientInventory inventory;
    inventory.refill(Ingredient::MILK, 80);
    inventory.refill(Ingredient::BEANS, 100);

    std::map<Ingredient, int> latte = { {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} };

    std::atomic<int> reserved{0};
    std::vector<std::thread> outlets;
    for (int i = 0; i < 2; i++) {
        outlets.emplace_back([&]() {
            if (inventory.tryReserve(latte)) reserved++;
        });
    }
    for (auto& t : outlets) t.join();
    std::cout << "Lattes reserved: " << reserved.load() << "\n";

    std::map<Ingredient, int> big = { {Ingredient::MILK, 20}, {Ingredient::BEANS, 500} };
    std::cout << "Reserve 20 milk and 500 beans: " << (inventory.tryReserve(big) ? "true" : "false") << "\n";

    std::map<Ingredient, int> lastMilk = { {Ingredient::MILK, 20} };
    std::cout << "Reserve 20 milk: " << (inventory.tryReserve(lastMilk) ? "true" : "false") << "\n";

    inventory.release(latte);
    std::cout << "Latte after release: " << (inventory.tryReserve(latte) ? "true" : "false") << "\n";
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import Dict


class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class IngredientInventory:
    def __init__(self):
        self._stock: Dict["Ingredient", int] = {}
        self._lock = threading.Lock()

    # all or nothing: check everything, then deduct everything, in one lock
    def try_reserve(self, needs: Dict["Ingredient", int]) -> bool:
        with self._lock:
            for ing, units in needs.items():
                if self._stock.get(ing, 0) < units:
                    return False        # reject, nothing touched
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) - units
            return True                  # fully reserved

    def release(self, needs: Dict["Ingredient", int]) -> None:
        with self._lock:
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) + units   # compensation

    def refill(self, i: "Ingredient", units: int) -> None:
        with self._lock:
            self._stock[i] = self._stock.get(i, 0) + units


def main():
    inventory = IngredientInventory()
    inventory.refill(Ingredient.MILK, 80)
    inventory.refill(Ingredient.BEANS, 100)

    latte = {Ingredient.MILK: 60, Ingredient.BEANS: 18}

    results = []
    results_lock = threading.Lock()

    def outlet():
        ok = inventory.try_reserve(latte)
        with results_lock:
            results.append(ok)

    outlets = [threading.Thread(target=outlet) for _ in range(2)]
    for t in outlets:
        t.start()
    for t in outlets:
        t.join()
    print(f"Lattes reserved: {results.count(True)}")

    big = {Ingredient.MILK: 20, Ingredient.BEANS: 500}
    print(f"Reserve 20 milk and 500 beans: {str(inventory.try_reserve(big)).lower()}")

    last_milk = {Ingredient.MILK: 20}
    print(f"Reserve 20 milk: {str(inventory.try_reserve(last_milk)).lower()}")

    inventory.release(latte)
    print(f"Latte after release: {str(inventory.try_reserve(latte)).lower()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        IngredientInventory inventory = new IngredientInventory();
        inventory.Refill(Ingredient.MILK, 80);
        inventory.Refill(Ingredient.BEANS, 100);

        Dictionary<Ingredient, int> latte = new Dictionary<Ingredient, int>();
        latte[Ingredient.MILK] = 60;
        latte[Ingredient.BEANS] = 18;

        int reserved = 0;
        Thread[] outlets = new Thread[2];
        for (int i = 0; i < outlets.Length; i++)
        {
            outlets[i] = new Thread(() =>
            {
                if (inventory.TryReserve(latte)) Interlocked.Increment(ref reserved);
            });
            outlets[i].Start();
        }
        foreach (Thread t in outlets) t.Join();
        Console.WriteLine("Lattes reserved: " + reserved);

        Dictionary<Ingredient, int> big = new Dictionary<Ingredient, int>();
        big[Ingredient.MILK] = 20;
        big[Ingredient.BEANS] = 500;
        Console.WriteLine("Reserve 20 milk and 500 beans: " + (inventory.TryReserve(big) ? "true" : "false"));

        Dictionary<Ingredient, int> lastMilk = new Dictionary<Ingredient, int>();
        lastMilk[Ingredient.MILK] = 20;
        Console.WriteLine("Reserve 20 milk: " + (inventory.TryReserve(lastMilk) ? "true" : "false"));

        inventory.Release(latte);
        Console.WriteLine("Latte after release: " + (inventory.TryReserve(latte) ? "true" : "false"));
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }

class IngredientInventory
{
    private readonly Dictionary<Ingredient, int> stock = new Dictionary<Ingredient, int>();
    private readonly object sync = new object();

    public bool TryReserve(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                if (Level(e.Key) < e.Value) return false;
            }
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Level(e.Key) - e.Value;
            }
            return true;
        }
    }

    public void Release(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Level(e.Key) + e.Value;
            }
        }
    }

    public void Refill(Ingredient i, int units)
    {
        lock (sync)
        {
            stock[i] = Level(i) + units;
        }
    }

    private int Level(Ingredient i)
    {
        int units;
        return stock.TryGetValue(i, out units) ? units : 0;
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

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

type IngredientInventory struct {
	mu    sync.Mutex
	stock map[Ingredient]int
}

func NewIngredientInventory() *IngredientInventory {
	return &IngredientInventory{stock: map[Ingredient]int{}}
}

func (inv *IngredientInventory) TryReserve(needs map[Ingredient]int) bool {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		if inv.stock[ing] < units {
			return false
		}
	}
	for ing, units := range needs {
		inv.stock[ing] -= units
	}
	return true
}

func (inv *IngredientInventory) Release(needs map[Ingredient]int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		inv.stock[ing] += units
	}
}

func (inv *IngredientInventory) Refill(i Ingredient, units int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	inv.stock[i] += units
}

func main() {
	inventory := NewIngredientInventory()
	inventory.Refill(Milk, 80)
	inventory.Refill(Beans, 100)

	latte := map[Ingredient]int{Milk: 60, Beans: 18}

	var mu sync.Mutex
	reserved := 0
	var wg sync.WaitGroup
	for i := 0; i < 2; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if inventory.TryReserve(latte) {
				mu.Lock()
				reserved++
				mu.Unlock()
			}
		}()
	}
	wg.Wait()
	fmt.Printf("Lattes reserved: %d\n", reserved)

	big := map[Ingredient]int{Milk: 20, Beans: 500}
	fmt.Printf("Reserve 20 milk and 500 beans: %t\n", inventory.TryReserve(big))

	lastMilk := map[Ingredient]int{Milk: 20}
	fmt.Printf("Reserve 20 milk: %t\n", inventory.TryReserve(lastMilk))

	inventory.Release(latte)
	fmt.Printf("Latte after release: %t\n", inventory.TryReserve(latte))
}

```

release() is the compensating half: **if the brewer faults after reservation, the units go back and the books stay true.** This reserve and release pair is a miniature transaction.

---

## 17. Extensibility Discussion

**Menu work is the daily life of a coffee machine, and none of it touches the core.**

![](../images/coffee-vending-machine/1783112376187-365212224.png)

- **New drink:** one Recipe entry in the book: pure data, zero code
- **New add-on:** one decorator class declaring its extra cost and needs
- **New payment method:** one PaymentStrategy implementation
- **Low stock alerts:** observers on the inventory, notified inside refill and reserve
- **Cleaning mode:** one new MachineState that rejects customer actions
- **Cup sizes:** a size multiplier on Recipe, or a size decorator, both non invasive

**Future enhancements:** a touch screen menu, loyalty pricing, and remote telemetry all attach at the edges: presentation observers and pricing decorators, with the brewing core untouched.

---

## 18. SOLID Principles Applied

**The structure earns each letter.**

![](../images/coffee-vending-machine/1783112377823-501023958.png)

- **Single Responsibility:** inventory counts, recipes describe, decorators price, states sequence, the machine coordinates
- **Open Closed:** drinks, add-ons, payments, and modes all extend without edits
- **Liskov Substitution:** a triple decorated latte is still a Beverage everywhere a Beverage is expected
- **Interface Segregation:** MachineState, Beverage, and PaymentStrategy are each a handful of methods
- **Dependency Inversion:** the machine holds abstractions; concrete states, drinks, and payments are injected or constructed behind factories

---

## 19. Edge Cases

**The cases that separate a demo from a design.**

![](../images/coffee-vending-machine/1783112379576-345305982.png)

- **Decorator pushes cost past the balance:** the price check runs on the decorated cost, so the rejection names the true total
- **Ingredient runs out between selection and confirm:** tryReserve is the single source of truth at commit time
- **Two outlets, last of an ingredient:** exactly one wins the synchronized reserve
- **Cancel after reservation but before pouring:** release() returns the units and the refund is full
- **Exact payment:** change of zero pays out nothing and completes normally
- **Recipe edited while a drink is mid brew:** the brew holds its own copied needs map, so edits affect only future orders
- **Same add-on twice:** allowed by design: double extra milk simply wraps twice

---

## 20. Complexity Analysis

**Everything is constant time over a fixed handful of ingredients and wrappers.**

### 20.1 Time complexity

- **selectDrink:** O(D) to walk D decorators for cost and needs, plus O(I) to reserve I ingredients; both single digits
- **tryReserve:** O(I) check plus O(I) deduct inside one lock
- **refill and levels:** O(1) and O(I)
- **dispense:** O(1) bookkeeping; brewing time is hardware, not algorithm

### 20.2 Space complexity

- **O(I):** the inventory map
- **O(R x I):** the recipe book over R drinks
- **O(D):** the decorator stack of the current order, freed after pouring

---

## 21. Database Design

**Persist the menu, the stock, and every sale,** so a restart loses nothing and the operator sees real consumption.

![](../images/coffee-vending-machine/1783112381342-262903405.png)

- **INGREDIENT:** live stock with capacity and a low threshold for alerts
- **RECIPE and RECIPE_NEED:** the menu as data: one row per drink, one row per ingredient requirement
- **SALE:** one row per served cup with add-ons, amount, and change: the audit and analytics trail

### 21.1 Indexes

- **SALE(created_at):** daily sales and peak hour reports
- **SALE(drink_type):** menu popularity, which drives refill planning
- **RECIPE_NEED(ingredient):** which drinks a shortage disables, answered in one query

The sale insert and the ingredient deductions commit together, mirroring the in memory rule: **a recorded cup always equals deducted stock.**

---

## 22. Improvements & Follow-Up Questions

**The follow ups probe the two twists: shared ingredients and decorators.**

### 22.1 Possible optimizations

- **Reservation queue:** under heavy contention, queue reserves per outlet for fairness instead of lock racing
- **Predictive refill:** use SALE data to forecast when milk runs out by hour of day
- **Pre grinding:** pipeline the brew stages across outlets when hardware allows

### 22.2 Interview follow up discussions

- **Why Decorator over subclassing:** four drinks with three stackable add-ons is dozens of subclasses versus three decorators
- **Why one inventory lock:** per ingredient locks invite deadlock; the critical section is microseconds over four entries
- **Snack machine versus coffee machine:** single resource shelf versus multi resource recipe: the reserve is the difference

### 22.3 Distributed considerations

- **A fleet of machines:** each is autonomous; stock levels and sales sync to a central service for routing refill staff
- **Menu pushes:** recipes update over the air as data, which is why recipes as data matters
- **Idempotent sales upload:** sale ids prevent double counting on retries

---

## 23. Complete Code Implementation

**The full Java implementation in dependency order:** enums, recipes, beverages with decorators, the inventory, the states, and the machine with a runnable demo.

### 23.1 Enums, Recipe, and the RecipeBook

**java**

```java
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        RecipeBook book = new RecipeBook();
        book.add(DrinkType.CAPPUCCINO,
            new Recipe(Map.of(Ingredient.WATER, 100, Ingredient.MILK, 60, Ingredient.BEANS, 18), 120));
        book.add(DrinkType.BLACK_COFFEE,
            new Recipe(Map.of(Ingredient.WATER, 150, Ingredient.BEANS, 18), 90));

        for (DrinkType t : new DrinkType[] { DrinkType.CAPPUCCINO, DrinkType.BLACK_COFFEE, DrinkType.LATTE }) {
            try {
                Recipe r = book.recipeFor(t);
                System.out.println(t + ": price " + r.getPrice() + ", needs " + describe(r.getNeeds()));
            } catch (UnknownDrinkException e) {
                System.out.println("Rejected: " + e.getMessage());
            }
        }
    }

    static String describe(Map<Ingredient, Integer> needs) {
        List<String> parts = new ArrayList<>();
        for (Ingredient i : Ingredient.values())
            if (needs.containsKey(i)) parts.add(i + " " + needs.get(i));
        return String.join(", ", parts);
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class UnknownDrinkException extends RuntimeException {
    UnknownDrinkException(DrinkType type) { super("unknown drink " + type); }
}

final class Recipe {
    private final Map<Ingredient, Integer> needs;
    private final long price;                    // paise
    public Recipe(Map<Ingredient, Integer> needs, long price) {
        this.needs = Map.copyOf(needs); this.price = price;
    }
    public Map<Ingredient, Integer> getNeeds() { return needs; }
    public long getPrice() { return price; }
}

class RecipeBook {
    private final Map<DrinkType, Recipe> book = new EnumMap<>(DrinkType.class);
    public void add(DrinkType type, Recipe r) { book.put(type, r); }
    public Recipe recipeFor(DrinkType type) {
        Recipe r = book.get(type);
        if (r == null) throw new UnknownDrinkException(type);
        return r;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };
enum class AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

class UnknownDrinkException : public std::runtime_error {
public: explicit UnknownDrinkException(DrinkType t) : std::runtime_error("unknown drink " + name(t)) {}
};

class Recipe {
public:
    Recipe(std::map<Ingredient, int> needs, long price)   // price in paise
        : needs_(std::move(needs)), price_(price) {}
    std::map<Ingredient, int> getNeeds() const { return needs_; }
    long getPrice() const { return price_; }

private:
    std::map<Ingredient, int> needs_;
    long price_;
};

class RecipeBook {
public:
    void add(DrinkType type, Recipe r) { book_.emplace(type, std::move(r)); }
    const Recipe& recipeFor(DrinkType type) const {
        auto it = book_.find(type);
        if (it == book_.end()) throw UnknownDrinkException(type);
        return it->second;
    }

private:
    std::map<DrinkType, Recipe> book_;
};

std::string describe(const std::map<Ingredient, int>& needs) {
    std::string s;
    for (auto& [ing, units] : needs) {
        if (!s.empty()) s += ", ";
        s += name(ing) + " " + std::to_string(units);
    }
    return s;
}

int main() {
    RecipeBook book;
    book.add(DrinkType::CAPPUCCINO,
        Recipe({ {Ingredient::WATER, 100}, {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} }, 120));
    book.add(DrinkType::BLACK_COFFEE,
        Recipe({ {Ingredient::WATER, 150}, {Ingredient::BEANS, 18} }, 90));

    for (DrinkType t : { DrinkType::CAPPUCCINO, DrinkType::BLACK_COFFEE, DrinkType::LATTE }) {
        try {
            const Recipe& r = book.recipeFor(t);
            std::cout << name(t) << ": price " << r.getPrice() << ", needs " << describe(r.getNeeds()) << "\n";
        } catch (const UnknownDrinkException& e) {
            std::cout << "Rejected: " << e.what() << "\n";
        }
    }
    return 0;
}

```

**python**

```python
from enum import Enum
from typing import Dict


class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class AddOn(Enum):
    EXTRA_MILK = "extra_milk"
    EXTRA_SUGAR = "extra_sugar"
    EXTRA_SHOT = "extra_shot"


class UnknownDrinkException(Exception):
    def __init__(self, t): super().__init__(f"unknown drink {t.name}")


class Recipe:
    def __init__(self, needs: Dict[Ingredient, int], price: int):
        self._needs = dict(needs)
        self._price = price                  # paise

    def get_needs(self) -> Dict[Ingredient, int]: return dict(self._needs)
    def get_price(self) -> int: return self._price


class RecipeBook:
    def __init__(self):
        self._book: Dict[DrinkType, Recipe] = {}

    def add(self, drink_type: DrinkType, r: Recipe) -> None: self._book[drink_type] = r

    def recipe_for(self, drink_type: DrinkType) -> Recipe:
        r = self._book.get(drink_type)
        if r is None:
            raise UnknownDrinkException(drink_type)
        return r


def describe(needs: Dict[Ingredient, int]) -> str:
    return ", ".join(f"{i.name} {needs[i]}" for i in Ingredient if i in needs)


def main():
    book = RecipeBook()
    book.add(DrinkType.CAPPUCCINO,
             Recipe({Ingredient.WATER: 100, Ingredient.MILK: 60, Ingredient.BEANS: 18}, 120))
    book.add(DrinkType.BLACK_COFFEE,
             Recipe({Ingredient.WATER: 150, Ingredient.BEANS: 18}, 90))

    for t in [DrinkType.CAPPUCCINO, DrinkType.BLACK_COFFEE, DrinkType.LATTE]:
        try:
            r = book.recipe_for(t)
            print(f"{t.name}: price {r.get_price()}, needs {describe(r.get_needs())}")
        except UnknownDrinkException as e:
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
        RecipeBook book = new RecipeBook();
        book.Add(DrinkType.CAPPUCCINO, new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 100 }, { Ingredient.MILK, 60 }, { Ingredient.BEANS, 18 }
        }, 120));
        book.Add(DrinkType.BLACK_COFFEE, new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 150 }, { Ingredient.BEANS, 18 }
        }, 90));

        DrinkType[] wanted = { DrinkType.CAPPUCCINO, DrinkType.BLACK_COFFEE, DrinkType.LATTE };
        foreach (DrinkType t in wanted)
        {
            try
            {
                Recipe r = book.RecipeFor(t);
                Console.WriteLine(t + ": price " + r.GetPrice() + ", needs " + Describe(r.GetNeeds()));
            }
            catch (UnknownDrinkException e)
            {
                Console.WriteLine("Rejected: " + e.Message);
            }
        }
    }

    static string Describe(Dictionary<Ingredient, int> needs)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (needs.ContainsKey(i)) parts.Add(i + " " + needs[i]);
        }
        return string.Join(", ", parts);
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

class UnknownDrinkException : Exception
{
    public UnknownDrinkException(DrinkType type) : base("unknown drink " + type) { }
}

sealed class Recipe
{
    private readonly Dictionary<Ingredient, int> needs;
    private readonly long price;

    public Recipe(Dictionary<Ingredient, int> needs, long price)
    {
        this.needs = new Dictionary<Ingredient, int>(needs);
        this.price = price;
    }

    public Dictionary<Ingredient, int> GetNeeds() { return new Dictionary<Ingredient, int>(needs); }
    public long GetPrice() { return price; }
}

class RecipeBook
{
    private readonly Dictionary<DrinkType, Recipe> book = new Dictionary<DrinkType, Recipe>();

    public void Add(DrinkType type, Recipe r) { book[type] = r; }

    public Recipe RecipeFor(DrinkType type)
    {
        Recipe r;
        if (!book.TryGetValue(type, out r)) throw new UnknownDrinkException(type);
        return r;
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

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type AddOn int

const (
	ExtraMilkAddOn AddOn = iota
	ExtraSugarAddOn
	ExtraShotAddOn
)

func (a AddOn) String() string {
	return [...]string{"EXTRA_MILK", "EXTRA_SUGAR", "EXTRA_SHOT"}[a]
}

type UnknownDrinkError struct {
	Type DrinkType
}

func (e *UnknownDrinkError) Error() string { return "unknown drink " + e.Type.String() }

type Recipe struct {
	needs map[Ingredient]int
	price int64
}

func NewRecipe(needs map[Ingredient]int, price int64) *Recipe {
	copied := map[Ingredient]int{}
	for i, u := range needs {
		copied[i] = u
	}
	return &Recipe{needs: copied, price: price}
}

func (r *Recipe) GetNeeds() map[Ingredient]int { return r.needs }
func (r *Recipe) GetPrice() int64              { return r.price }

type RecipeBook struct {
	book map[DrinkType]*Recipe
}

func NewRecipeBook() *RecipeBook {
	return &RecipeBook{book: map[DrinkType]*Recipe{}}
}

func (b *RecipeBook) Add(drinkType DrinkType, r *Recipe) { b.book[drinkType] = r }

func (b *RecipeBook) RecipeFor(drinkType DrinkType) (*Recipe, error) {
	r, ok := b.book[drinkType]
	if !ok {
		return nil, &UnknownDrinkError{Type: drinkType}
	}
	return r, nil
}

func describe(needs map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := needs[i]; ok {
			parts = append(parts, fmt.Sprintf("%s %d", i, u))
		}
	}
	return strings.Join(parts, ", ")
}

func main() {
	book := NewRecipeBook()
	book.Add(Cappuccino, NewRecipe(map[Ingredient]int{Water: 100, Milk: 60, Beans: 18}, 120))
	book.Add(BlackCoffee, NewRecipe(map[Ingredient]int{Water: 150, Beans: 18}, 90))

	for _, t := range []DrinkType{Cappuccino, BlackCoffee, Latte} {
		r, err := book.RecipeFor(t)
		if err != nil {
			fmt.Println("Rejected: " + err.Error())
			continue
		}
		fmt.Printf("%s: price %d, needs %s\n", t, r.GetPrice(), describe(r.GetNeeds()))
	}
}

```

### 23.2 Beverage and the decorators

**java**

```java
import java.util.EnumMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Recipe cappuccino = new Recipe(Map.of(Ingredient.WATER, 100, Ingredient.MILK, 60, Ingredient.BEANS, 18), 120);
        Recipe espresso = new Recipe(Map.of(Ingredient.WATER, 30, Ingredient.BEANS, 18), 80);

        Beverage sweetMilky = new ExtraSugar(new ExtraMilk(new BaseBeverage(DrinkType.CAPPUCCINO, cappuccino)));
        Beverage doubleShot = new ExtraShot(new ExtraShot(new BaseBeverage(DrinkType.ESPRESSO, espresso)));

        for (Beverage b : new Beverage[] { sweetMilky, doubleShot }) {
            System.out.println(b.description());
            System.out.println("  cost " + b.cost());
            System.out.println("  needs " + b.needs());
        }
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }

final class Recipe {
    private final Map<Ingredient, Integer> needs;
    private final long price;
    Recipe(Map<Ingredient, Integer> needs, long price) { this.needs = Map.copyOf(needs); this.price = price; }
    Map<Ingredient, Integer> getNeeds() { return needs; }
    long getPrice() { return price; }
}

interface Beverage {
    long cost();
    Map<Ingredient, Integer> needs();
    String description();
}

class BaseBeverage implements Beverage {
    private final DrinkType type;
    private final Recipe recipe;
    public BaseBeverage(DrinkType type, Recipe recipe) { this.type = type; this.recipe = recipe; }
    public long cost() { return recipe.getPrice(); }
    public Map<Ingredient, Integer> needs() { return new EnumMap<>(recipe.getNeeds()); }
    public String description() { return type.name(); }
}

abstract class BeverageDecorator implements Beverage {
    protected final Beverage inner;                     // the drink being wrapped
    protected BeverageDecorator(Beverage inner) { this.inner = inner; }
}

class ExtraMilk extends BeverageDecorator {
    public ExtraMilk(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 20; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.MILK, 30, Integer::sum);     // +30ml on whatever is inside
        return n;
    }
    public String description() { return inner.description() + " + extra milk"; }
}

class ExtraSugar extends BeverageDecorator {
    public ExtraSugar(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 10; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.SUGAR, 5, Integer::sum);     // +5g on whatever is inside
        return n;
    }
    public String description() { return inner.description() + " + extra sugar"; }
}

class ExtraShot extends BeverageDecorator {
    public ExtraShot(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 30; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.BEANS, 9, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra shot"; }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

std::string show(const std::map<Ingredient, int>& needs) {
    std::string s = "{";
    for (auto& [ing, units] : needs) {
        if (s.size() > 1) s += ", ";
        s += name(ing) + "=" + std::to_string(units);
    }
    return s + "}";
}

class Recipe {
public:
    Recipe(std::map<Ingredient, int> needs, long price) : needs_(std::move(needs)), price_(price) {}
    std::map<Ingredient, int> getNeeds() const { return needs_; }
    long getPrice() const { return price_; }

private:
    std::map<Ingredient, int> needs_;
    long price_;
};

struct Beverage {
    virtual long cost() = 0;
    virtual std::map<Ingredient, int> needs() = 0;
    virtual std::string description() = 0;
    virtual ~Beverage() = default;
};

class BaseBeverage : public Beverage {
public:
    BaseBeverage(DrinkType type, Recipe recipe) : type_(type), recipe_(std::move(recipe)) {}
    long cost() override { return recipe_.getPrice(); }
    std::map<Ingredient, int> needs() override { return recipe_.getNeeds(); }
    std::string description() override { return name(type_); }

private:
    DrinkType type_;
    Recipe recipe_;
};

class BeverageDecorator : public Beverage {
public:
    explicit BeverageDecorator(std::shared_ptr<Beverage> inner) : inner_(std::move(inner)) {}   // the drink being wrapped

protected:
    std::shared_ptr<Beverage> inner_;
};

class ExtraMilk : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 20; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::MILK] += 30;                 // +30ml on whatever is inside
        return n;
    }
    std::string description() override { return inner_->description() + " + extra milk"; }
};

class ExtraSugar : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 10; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::SUGAR] += 5;                  // +5g on whatever is inside
        return n;
    }
    std::string description() override { return inner_->description() + " + extra sugar"; }
};

class ExtraShot : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 30; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::BEANS] += 9;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra shot"; }
};

int main() {
    Recipe cappuccino({ {Ingredient::WATER, 100}, {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} }, 120);
    Recipe espresso({ {Ingredient::WATER, 30}, {Ingredient::BEANS, 18} }, 80);

    std::shared_ptr<Beverage> sweetMilky = std::make_shared<ExtraSugar>(
        std::make_shared<ExtraMilk>(std::make_shared<BaseBeverage>(DrinkType::CAPPUCCINO, cappuccino)));
    std::shared_ptr<Beverage> doubleShot = std::make_shared<ExtraShot>(
        std::make_shared<ExtraShot>(std::make_shared<BaseBeverage>(DrinkType::ESPRESSO, espresso)));

    std::vector<std::shared_ptr<Beverage>> drinks = { sweetMilky, doubleShot };
    for (auto& b : drinks) {
        std::cout << b->description() << "\n";
        std::cout << "  cost " << b->cost() << "\n";
        std::cout << "  needs " << show(b->needs()) << "\n";
    }
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod
from enum import Enum
from typing import Dict


class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class Recipe:
    def __init__(self, needs: Dict[Ingredient, int], price: int):
        self._needs = dict(needs)
        self._price = price

    def get_needs(self) -> Dict[Ingredient, int]: return dict(self._needs)
    def get_price(self) -> int: return self._price


def show(needs: Dict[Ingredient, int]) -> str:
    parts = [f"{i.name}={needs[i]}" for i in Ingredient if i in needs]
    return "{" + ", ".join(parts) + "}"


class Beverage(ABC):
    @abstractmethod
    def cost(self) -> int: ...
    @abstractmethod
    def needs(self) -> Dict["Ingredient", int]: ...
    @abstractmethod
    def description(self) -> str: ...


class BaseBeverage(Beverage):
    def __init__(self, drink_type: "DrinkType", recipe: "Recipe"):
        self._type = drink_type
        self._recipe = recipe

    def cost(self) -> int: return self._recipe.get_price()
    def needs(self) -> Dict["Ingredient", int]: return self._recipe.get_needs()
    def description(self) -> str: return self._type.name


class BeverageDecorator(Beverage, ABC):
    def __init__(self, inner: Beverage):
        self.inner = inner                    # the drink being wrapped


class ExtraMilk(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 20
    def needs(self) -> Dict["Ingredient", int]:
        n = self.inner.needs()
        n[Ingredient.MILK] = n.get(Ingredient.MILK, 0) + 30    # +30ml on whatever is inside
        return n
    def description(self) -> str: return self.inner.description() + " + extra milk"


class ExtraSugar(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 10
    def needs(self) -> Dict["Ingredient", int]:
        n = self.inner.needs()
        n[Ingredient.SUGAR] = n.get(Ingredient.SUGAR, 0) + 5    # +5g on whatever is inside
        return n
    def description(self) -> str: return self.inner.description() + " + extra sugar"


class ExtraShot(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 30
    def needs(self) -> Dict["Ingredient", int]:
        n = self.inner.needs()
        n[Ingredient.BEANS] = n.get(Ingredient.BEANS, 0) + 9
        return n
    def description(self) -> str: return self.inner.description() + " + extra shot"


def main():
    cappuccino = Recipe({Ingredient.WATER: 100, Ingredient.MILK: 60, Ingredient.BEANS: 18}, 120)
    espresso = Recipe({Ingredient.WATER: 30, Ingredient.BEANS: 18}, 80)

    sweet_milky = ExtraSugar(ExtraMilk(BaseBeverage(DrinkType.CAPPUCCINO, cappuccino)))
    double_shot = ExtraShot(ExtraShot(BaseBeverage(DrinkType.ESPRESSO, espresso)))

    for b in [sweet_milky, double_shot]:
        print(b.description())
        print(f"  cost {b.cost()}")
        print(f"  needs {show(b.needs())}")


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
        Recipe cappuccino = new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 100 }, { Ingredient.MILK, 60 }, { Ingredient.BEANS, 18 }
        }, 120);
        Recipe espresso = new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 30 }, { Ingredient.BEANS, 18 }
        }, 80);

        Beverage sweetMilky = new ExtraSugar(new ExtraMilk(new BaseBeverage(DrinkType.CAPPUCCINO, cappuccino)));
        Beverage doubleShot = new ExtraShot(new ExtraShot(new BaseBeverage(DrinkType.ESPRESSO, espresso)));

        Beverage[] drinks = { sweetMilky, doubleShot };
        foreach (Beverage b in drinks)
        {
            Console.WriteLine(b.Description());
            Console.WriteLine("  cost " + b.Cost());
            Console.WriteLine("  needs " + Show(b.Needs()));
        }
    }

    static string Show(Dictionary<Ingredient, int> needs)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (needs.ContainsKey(i)) parts.Add(i + "=" + needs[i]);
        }
        return "{" + string.Join(", ", parts) + "}";
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }

sealed class Recipe
{
    private readonly Dictionary<Ingredient, int> needs;
    private readonly long price;

    public Recipe(Dictionary<Ingredient, int> needs, long price)
    {
        this.needs = new Dictionary<Ingredient, int>(needs);
        this.price = price;
    }

    public Dictionary<Ingredient, int> GetNeeds() { return new Dictionary<Ingredient, int>(needs); }
    public long GetPrice() { return price; }
}

interface Beverage
{
    long Cost();
    Dictionary<Ingredient, int> Needs();
    string Description();
}

class BaseBeverage : Beverage
{
    private readonly DrinkType type;
    private readonly Recipe recipe;

    public BaseBeverage(DrinkType type, Recipe recipe)
    {
        this.type = type;
        this.recipe = recipe;
    }

    public long Cost() { return recipe.GetPrice(); }
    public Dictionary<Ingredient, int> Needs() { return recipe.GetNeeds(); }
    public string Description() { return type.ToString(); }
}

abstract class BeverageDecorator : Beverage
{
    protected readonly Beverage inner;

    protected BeverageDecorator(Beverage inner) { this.inner = inner; }

    public abstract long Cost();
    public abstract Dictionary<Ingredient, int> Needs();
    public abstract string Description();

    protected static Dictionary<Ingredient, int> Plus(Dictionary<Ingredient, int> n, Ingredient i, int units)
    {
        int current;
        n.TryGetValue(i, out current);
        n[i] = current + units;
        return n;
    }
}

class ExtraMilk : BeverageDecorator
{
    public ExtraMilk(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 20; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.MILK, 30); }
    public override string Description() { return inner.Description() + " + extra milk"; }
}

class ExtraSugar : BeverageDecorator
{
    public ExtraSugar(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 10; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.SUGAR, 5); }
    public override string Description() { return inner.Description() + " + extra sugar"; }
}

class ExtraShot : BeverageDecorator
{
    public ExtraShot(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 30; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.BEANS, 9); }
    public override string Description() { return inner.Description() + " + extra shot"; }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type Recipe struct {
	needs map[Ingredient]int
	price int64
}

func NewRecipe(needs map[Ingredient]int, price int64) *Recipe {
	return &Recipe{needs: copyNeeds(needs), price: price}
}

func (r *Recipe) GetNeeds() map[Ingredient]int { return copyNeeds(r.needs) }
func (r *Recipe) GetPrice() int64              { return r.price }

func copyNeeds(needs map[Ingredient]int) map[Ingredient]int {
	copied := map[Ingredient]int{}
	for i, u := range needs {
		copied[i] = u
	}
	return copied
}

func show(needs map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := needs[i]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", i, u))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

type Beverage interface {
	Cost() int64
	Needs() map[Ingredient]int
	Description() string
}

type BaseBeverage struct {
	drinkType DrinkType
	recipe    *Recipe
}

func NewBaseBeverage(drinkType DrinkType, recipe *Recipe) *BaseBeverage {
	return &BaseBeverage{drinkType: drinkType, recipe: recipe}
}

func (b *BaseBeverage) Cost() int64               { return b.recipe.GetPrice() }
func (b *BaseBeverage) Needs() map[Ingredient]int { return b.recipe.GetNeeds() }
func (b *BaseBeverage) Description() string       { return b.drinkType.String() }

type BeverageDecorator struct {
	inner Beverage
}

type ExtraMilk struct{ BeverageDecorator }

func NewExtraMilk(inner Beverage) *ExtraMilk { return &ExtraMilk{BeverageDecorator{inner}} }

func (d *ExtraMilk) Cost() int64 { return d.inner.Cost() + 20 }
func (d *ExtraMilk) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Milk] += 30
	return n
}
func (d *ExtraMilk) Description() string { return d.inner.Description() + " + extra milk" }

type ExtraSugar struct{ BeverageDecorator }

func NewExtraSugar(inner Beverage) *ExtraSugar { return &ExtraSugar{BeverageDecorator{inner}} }

func (d *ExtraSugar) Cost() int64 { return d.inner.Cost() + 10 }
func (d *ExtraSugar) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Sugar] += 5
	return n
}
func (d *ExtraSugar) Description() string { return d.inner.Description() + " + extra sugar" }

type ExtraShot struct{ BeverageDecorator }

func NewExtraShot(inner Beverage) *ExtraShot { return &ExtraShot{BeverageDecorator{inner}} }

func (d *ExtraShot) Cost() int64 { return d.inner.Cost() + 30 }
func (d *ExtraShot) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Beans] += 9
	return n
}
func (d *ExtraShot) Description() string { return d.inner.Description() + " + extra shot" }

func main() {
	cappuccino := NewRecipe(map[Ingredient]int{Water: 100, Milk: 60, Beans: 18}, 120)
	espresso := NewRecipe(map[Ingredient]int{Water: 30, Beans: 18}, 80)

	sweetMilky := NewExtraSugar(NewExtraMilk(NewBaseBeverage(Cappuccino, cappuccino)))
	doubleShot := NewExtraShot(NewExtraShot(NewBaseBeverage(Espresso, espresso)))

	for _, b := range []Beverage{sweetMilky, doubleShot} {
		fmt.Println(b.Description())
		fmt.Printf("  cost %d\n", b.Cost())
		fmt.Printf("  needs %s\n", show(b.Needs()))
	}
}

```

### 23.3 The inventory and the states

**java**

```java
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        CoffeeMachine m = new CoffeeMachine();
        m.getBook().add(DrinkType.LATTE,
            new Recipe(Map.of(Ingredient.WATER, 80, Ingredient.MILK, 60, Ingredient.BEANS, 18), 150));
        m.getBook().add(DrinkType.BLACK_COFFEE,
            new Recipe(Map.of(Ingredient.WATER, 150, Ingredient.BEANS, 18), 90));
        m.refill(Ingredient.WATER, 1000);
        m.refill(Ingredient.MILK, 40);
        m.refill(Ingredient.BEANS, 100);

        attempt("select before paying", () -> m.selectDrink(DrinkType.LATTE, List.of()));
        attempt("insert 0", () -> m.insertMoney(0));
        m.insertMoney(100);
        attempt("latte with 100", () -> m.selectDrink(DrinkType.LATTE, List.of()));
        m.insertMoney(100);
        attempt("latte with 200", () -> m.selectDrink(DrinkType.LATTE, List.of()));
        System.out.println("Milk left: " + m.getInventory().level(Ingredient.MILK));

        m.selectDrink(DrinkType.BLACK_COFFEE, List.of());
        System.out.println("Water left: " + m.getInventory().level(Ingredient.WATER));

        attempt("refund when idle", () -> m.refund());
        m.insertMoney(50);
        m.refund();
    }

    static void attempt(String label, Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            System.out.println(label + ": " + e.getMessage());
        }
    }
}

class IngredientInventory {
    private final Map<Ingredient, Integer> stock = new EnumMap<>(Ingredient.class);

    public synchronized boolean tryReserve(Map<Ingredient, Integer> needs) {
        for (var e : needs.entrySet())
            if (stock.getOrDefault(e.getKey(), 0) < e.getValue()) return false;
        for (var e : needs.entrySet())
            stock.merge(e.getKey(), -e.getValue(), Integer::sum);
        return true;
    }
    public synchronized void release(Map<Ingredient, Integer> needs) {
        needs.forEach((i, u) -> stock.merge(i, u, Integer::sum));
    }
    public synchronized void refill(Ingredient i, int units) { stock.merge(i, units, Integer::sum); }
    public synchronized int level(Ingredient i) { return stock.getOrDefault(i, 0); }
}

class IdleState implements MachineState {
    public void insertMoney(CoffeeMachine m, long amount) {
        if (amount <= 0) throw new InvalidAmountException(amount);
        m.addBalance(amount);
        m.setState(new HasMoneyState());
    }
    public void selectDrink(CoffeeMachine m, DrinkType t, List<AddOn> a) {
        throw new IllegalStateException("Insert money first");
    }
    public void dispense(CoffeeMachine m) { throw new IllegalStateException("Nothing to dispense"); }
    public void refund(CoffeeMachine m) { throw new IllegalStateException("No money to refund"); }
}

class HasMoneyState implements MachineState {
    public void insertMoney(CoffeeMachine m, long amount) { m.addBalance(amount); }
    public void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons) {
        Beverage b = new BaseBeverage(type, m.getBook().recipeFor(type));
        for (AddOn a : addons) b = decorate(b, a);          // stack the wrappers
        if (m.getBalance() < b.cost())
            throw new InsufficientBalanceException(b.cost(), m.getBalance());
        Map<Ingredient, Integer> needs = b.needs();
        if (!m.getInventory().tryReserve(needs))            // atomic, all or nothing
            throw new IngredientUnavailableException(needs);
        m.setPending(b, needs);
        m.setState(new BrewingState());
        m.dispense();
    }
    private Beverage decorate(Beverage b, AddOn a) {
        switch (a) {
            case EXTRA_MILK:  return new ExtraMilk(b);
            case EXTRA_SUGAR: return new ExtraSugar(b);
            case EXTRA_SHOT:  return new ExtraShot(b);
            default: throw new IllegalArgumentException(a.name());
        }
    }
    public void dispense(CoffeeMachine m) { throw new IllegalStateException("Select a drink first"); }
    public void refund(CoffeeMachine m) { m.refundBalance(); m.setState(new IdleState()); }
}

class BrewingState implements MachineState {
    public void insertMoney(CoffeeMachine m, long a) { throw new IllegalStateException("Brewing"); }
    public void selectDrink(CoffeeMachine m, DrinkType t, List<AddOn> ad) { throw new IllegalStateException("Brewing"); }
    public void refund(CoffeeMachine m) { throw new IllegalStateException("Brewing"); }
    public void dispense(CoffeeMachine m) {
        try {
            m.brewHardware();                               // pour the cup
            m.giveChange(m.getBalance() - m.getPendingCost());
        } catch (BrewFailureException e) {
            m.getInventory().release(m.getPendingNeeds());  // compensation
            m.refundBalance();
        } finally {
            m.reset();
            m.setState(new IdleState());
        }
    }
}

class CoffeeMachine {
    private MachineState state = new IdleState();
    private final IngredientInventory inventory = new IngredientInventory();
    private final RecipeBook book = new RecipeBook();
    private long balance;
    private Beverage pending;
    private Map<Ingredient, Integer> pendingNeeds;

    // customer facing, delegated to the state
    public void insertMoney(long amt) { state.insertMoney(this, amt); }
    public void selectDrink(DrinkType t, List<AddOn> a) { state.selectDrink(this, t, a); }
    public void dispense() { state.dispense(this); }
    public void refund() { state.refund(this); }

    // operator facing
    public void refill(Ingredient i, int units) { inventory.refill(i, units); }

    // callbacks for states
    void setState(MachineState s) { state = s; }
    void addBalance(long a) { balance += a; }
    long getBalance() { return balance; }
    IngredientInventory getInventory() { return inventory; }
    RecipeBook getBook() { return book; }
    void setPending(Beverage b, Map<Ingredient, Integer> needs) { pending = b; pendingNeeds = needs; }
    long getPendingCost() { return pending.cost(); }
    Map<Ingredient, Integer> getPendingNeeds() { return pendingNeeds; }
    void brewHardware() { System.out.println("Brewing: " + pending.description()); }
    void giveChange(long c) { if (c > 0) System.out.println("Change: " + c); }
    void refundBalance() { System.out.println("Refund: " + balance); balance = 0; }
    void reset() { balance = 0; pending = null; pendingNeeds = null; }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

final class Recipe {
    private final Map<Ingredient, Integer> needs;
    private final long price;
    Recipe(Map<Ingredient, Integer> needs, long price) { this.needs = Map.copyOf(needs); this.price = price; }
    Map<Ingredient, Integer> getNeeds() { return needs; }
    long getPrice() { return price; }
}

class RecipeBook {
    private final Map<DrinkType, Recipe> book = new EnumMap<>(DrinkType.class);
    void add(DrinkType type, Recipe r) { book.put(type, r); }
    Recipe recipeFor(DrinkType type) {
        Recipe r = book.get(type);
        if (r == null) throw new UnknownDrinkException(type);
        return r;
    }
}

class UnknownDrinkException extends RuntimeException {
    UnknownDrinkException(DrinkType type) { super("unknown drink " + type); }
}

class InvalidAmountException extends RuntimeException {
    InvalidAmountException(long amount) { super("invalid amount " + amount); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(long cost, long balance) { super("need " + cost + ", have " + balance); }
}

class IngredientUnavailableException extends RuntimeException {
    IngredientUnavailableException(Map<Ingredient, Integer> needs) { super("cannot supply " + needs); }
}

class BrewFailureException extends RuntimeException {
    BrewFailureException(String reason) { super(reason); }
}

interface MachineState {
    void insertMoney(CoffeeMachine m, long amount);
    void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void dispense(CoffeeMachine m);
    void refund(CoffeeMachine m);
}

interface Beverage {
    long cost();
    Map<Ingredient, Integer> needs();
    String description();
}

class BaseBeverage implements Beverage {
    private final DrinkType type;
    private final Recipe recipe;
    BaseBeverage(DrinkType type, Recipe recipe) { this.type = type; this.recipe = recipe; }
    public long cost() { return recipe.getPrice(); }
    public Map<Ingredient, Integer> needs() { return new EnumMap<>(recipe.getNeeds()); }
    public String description() { return type.name(); }
}

abstract class BeverageDecorator implements Beverage {
    protected final Beverage inner;
    protected BeverageDecorator(Beverage inner) { this.inner = inner; }
}

class ExtraMilk extends BeverageDecorator {
    ExtraMilk(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 20; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.MILK, 30, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra milk"; }
}

class ExtraSugar extends BeverageDecorator {
    ExtraSugar(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 10; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.SUGAR, 5, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra sugar"; }
}

class ExtraShot extends BeverageDecorator {
    ExtraShot(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 30; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.BEANS, 9, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra shot"; }
}

```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

class CoffeeMachine;

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };
enum class AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

std::string show(const std::map<Ingredient, int>& needs) {
    std::string s = "{";
    for (auto& [ing, units] : needs) {
        if (s.size() > 1) s += ", ";
        s += name(ing) + "=" + std::to_string(units);
    }
    return s + "}";
}

class UnknownDrinkException : public std::runtime_error {
public: explicit UnknownDrinkException(DrinkType t) : std::runtime_error("unknown drink " + name(t)) {}
};

class Recipe {
public:
    Recipe(std::map<Ingredient, int> needs, long price) : needs_(std::move(needs)), price_(price) {}
    std::map<Ingredient, int> getNeeds() const { return needs_; }
    long getPrice() const { return price_; }

private:
    std::map<Ingredient, int> needs_;
    long price_;
};

class RecipeBook {
public:
    void add(DrinkType type, Recipe r) { book_.emplace(type, std::move(r)); }
    const Recipe& recipeFor(DrinkType type) const {
        auto it = book_.find(type);
        if (it == book_.end()) throw UnknownDrinkException(type);
        return it->second;
    }

private:
    std::map<DrinkType, Recipe> book_;
};

struct MachineState {
    virtual void insertMoney(CoffeeMachine& m, long amount) = 0;
    virtual void selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) = 0;
    virtual void dispense(CoffeeMachine& m) = 0;
    virtual void refund(CoffeeMachine& m) = 0;
    virtual ~MachineState() = default;
};

struct Beverage {
    virtual long cost() = 0;
    virtual std::map<Ingredient, int> needs() = 0;
    virtual std::string description() = 0;
    virtual ~Beverage() = default;
};

class BaseBeverage : public Beverage {
public:
    BaseBeverage(DrinkType type, Recipe recipe) : type_(type), recipe_(std::move(recipe)) {}
    long cost() override { return recipe_.getPrice(); }
    std::map<Ingredient, int> needs() override { return recipe_.getNeeds(); }
    std::string description() override { return name(type_); }

private:
    DrinkType type_;
    Recipe recipe_;
};

class BeverageDecorator : public Beverage {
public:
    explicit BeverageDecorator(std::shared_ptr<Beverage> inner) : inner_(std::move(inner)) {}

protected:
    std::shared_ptr<Beverage> inner_;
};

class ExtraMilk : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 20; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::MILK] += 30;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra milk"; }
};

class ExtraSugar : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 10; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::SUGAR] += 5;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra sugar"; }
};

class ExtraShot : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 30; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::BEANS] += 9;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra shot"; }
};

class IngredientInventory {
public:
    bool tryReserve(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs)
            if (stock_[ing] < units) return false;
        for (auto& [ing, units] : needs)
            stock_[ing] -= units;
        return true;
    }
    void release(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs) stock_[ing] += units;
    }
    void refill(Ingredient i, int units) {
        std::lock_guard<std::mutex> lock(mutex_);
        stock_[i] += units;
    }
    int level(Ingredient i) {
        std::lock_guard<std::mutex> lock(mutex_);
        return stock_[i];
    }

private:
    std::map<Ingredient, int> stock_;
    std::mutex mutex_;
};

class InvalidAmountException : public std::runtime_error {
public: explicit InvalidAmountException(long a) : std::runtime_error("invalid amount " + std::to_string(a)) {}
};
class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException(long price, long balance)
    : std::runtime_error("need " + std::to_string(price) + ", have " + std::to_string(balance)) {}
};
class IngredientUnavailableException : public std::runtime_error {
public: explicit IngredientUnavailableException(const std::map<Ingredient, int>& needs)
    : std::runtime_error("cannot supply " + show(needs)) {}
};
class BrewFailureException : public std::runtime_error {
public: BrewFailureException() : std::runtime_error("brew failure") {}
};

class IdleState : public MachineState {
public:
    void insertMoney(CoffeeMachine& m, long amount) override;
    void selectDrink(CoffeeMachine&, DrinkType, const std::vector<AddOn>&) override { throw std::runtime_error("Insert money first"); }
    void dispense(CoffeeMachine&) override { throw std::runtime_error("Nothing to dispense"); }
    void refund(CoffeeMachine&) override { throw std::runtime_error("No money to refund"); }
};

class HasMoneyState : public MachineState {
public:
    void insertMoney(CoffeeMachine& m, long amount) override;
    void selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) override;
    void dispense(CoffeeMachine&) override { throw std::runtime_error("Select a drink first"); }
    void refund(CoffeeMachine& m) override;

private:
    std::shared_ptr<Beverage> decorate(std::shared_ptr<Beverage> b, AddOn a) {
        switch (a) {
            case AddOn::EXTRA_MILK: return std::make_shared<ExtraMilk>(b);
            case AddOn::EXTRA_SUGAR: return std::make_shared<ExtraSugar>(b);
            case AddOn::EXTRA_SHOT: return std::make_shared<ExtraShot>(b);
        }
        throw std::invalid_argument("unknown addon");
    }
};

class BrewingState : public MachineState {
public:
    void insertMoney(CoffeeMachine&, long) override { throw std::runtime_error("Brewing"); }
    void selectDrink(CoffeeMachine&, DrinkType, const std::vector<AddOn>&) override { throw std::runtime_error("Brewing"); }
    void refund(CoffeeMachine&) override { throw std::runtime_error("Brewing"); }
    void dispense(CoffeeMachine& m) override;    // pour the cup, with compensation on failure
};

class CoffeeMachine {
public:
    CoffeeMachine() : state_(std::make_shared<IdleState>()) {}

    // customer facing, delegated to the state
    void insertMoney(long amt) { state_->insertMoney(*this, amt); }
    void selectDrink(DrinkType t, const std::vector<AddOn>& a) { state_->selectDrink(*this, t, a); }
    void dispense() { state_->dispense(*this); }
    void refund() { state_->refund(*this); }

    // operator facing
    void refill(Ingredient i, int units) { inventory_.refill(i, units); }

    // callbacks for states
    void setState(std::shared_ptr<MachineState> s) { state_ = std::move(s); }
    void addBalance(long a) { balance_ += a; }
    long getBalance() const { return balance_; }
    IngredientInventory& getInventory() { return inventory_; }
    RecipeBook& getBook() { return book_; }
    void setPending(std::shared_ptr<Beverage> b, std::map<Ingredient, int> needs) {
        pending_ = std::move(b);
        pendingNeeds_ = std::move(needs);
    }
    long getPendingCost() { return pending_->cost(); }
    std::map<Ingredient, int> getPendingNeeds() { return pendingNeeds_; }
    void brewHardware() { std::cout << "Brewing: " << pending_->description() << "\n"; }
    void giveChange(long c) { if (c > 0) std::cout << "Change: " << c << "\n"; }
    void refundBalance() { std::cout << "Refund: " << balance_ << "\n"; balance_ = 0; }
    void reset() { balance_ = 0; pending_ = nullptr; pendingNeeds_.clear(); }

private:
    std::shared_ptr<MachineState> state_;
    IngredientInventory inventory_;
    RecipeBook book_;
    long balance_ = 0;
    std::shared_ptr<Beverage> pending_;
    std::map<Ingredient, int> pendingNeeds_;
};

void IdleState::insertMoney(CoffeeMachine& m, long amount) {
    if (amount <= 0) throw InvalidAmountException(amount);
    m.addBalance(amount);
    m.setState(std::make_shared<HasMoneyState>());
}
void HasMoneyState::insertMoney(CoffeeMachine& m, long amount) { m.addBalance(amount); }
void HasMoneyState::selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) {
    std::shared_ptr<Beverage> b = std::make_shared<BaseBeverage>(type, m.getBook().recipeFor(type));
    for (AddOn a : addons) b = decorate(b, a);
    if (m.getBalance() < b->cost()) throw InsufficientBalanceException(b->cost(), m.getBalance());
    auto needs = b->needs();
    if (!m.getInventory().tryReserve(needs)) throw IngredientUnavailableException(needs);
    m.setPending(b, needs);
    m.setState(std::make_shared<BrewingState>());
    m.dispense();
}
void HasMoneyState::refund(CoffeeMachine& m) { m.refundBalance(); m.setState(std::make_shared<IdleState>()); }

void BrewingState::dispense(CoffeeMachine& m) {
    try {
        m.brewHardware();                                  // pour the cup
        m.giveChange(m.getBalance() - m.getPendingCost());
    } catch (const BrewFailureException&) {
        m.getInventory().release(m.getPendingNeeds());      // compensation
        m.refundBalance();
    }
    m.reset();
    m.setState(std::make_shared<IdleState>());
}

void attempt(const std::string& label, const std::function<void()>& action) {
    try {
        action();
    } catch (const std::exception& e) {
        std::cout << label << ": " << e.what() << "\n";
    }
}

int main() {
    CoffeeMachine m;
    m.getBook().add(DrinkType::LATTE,
        Recipe({ {Ingredient::WATER, 80}, {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} }, 150));
    m.getBook().add(DrinkType::BLACK_COFFEE,
        Recipe({ {Ingredient::WATER, 150}, {Ingredient::BEANS, 18} }, 90));
    m.refill(Ingredient::WATER, 1000);
    m.refill(Ingredient::MILK, 40);
    m.refill(Ingredient::BEANS, 100);

    attempt("select before paying", [&]() { m.selectDrink(DrinkType::LATTE, {}); });
    attempt("insert 0", [&]() { m.insertMoney(0); });
    m.insertMoney(100);
    attempt("latte with 100", [&]() { m.selectDrink(DrinkType::LATTE, {}); });
    m.insertMoney(100);
    attempt("latte with 200", [&]() { m.selectDrink(DrinkType::LATTE, {}); });
    std::cout << "Milk left: " << m.getInventory().level(Ingredient::MILK) << "\n";

    m.selectDrink(DrinkType::BLACK_COFFEE, {});
    std::cout << "Water left: " << m.getInventory().level(Ingredient::WATER) << "\n";

    attempt("refund when idle", [&]() { m.refund(); });
    m.insertMoney(50);
    m.refund();
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from enum import Enum
from typing import Dict, List, Optional

class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class AddOn(Enum):
    EXTRA_MILK = "extra_milk"
    EXTRA_SUGAR = "extra_sugar"
    EXTRA_SHOT = "extra_shot"


def show(needs: Dict[Ingredient, int]) -> str:
    parts = [f"{i.name}={needs[i]}" for i in Ingredient if i in needs]
    return "{" + ", ".join(parts) + "}"


class UnknownDrinkException(Exception):
    def __init__(self, t): super().__init__(f"unknown drink {t.name}")


class Recipe:
    def __init__(self, needs: Dict[Ingredient, int], price: int):
        self._needs = dict(needs)
        self._price = price

    def get_needs(self) -> Dict[Ingredient, int]: return dict(self._needs)
    def get_price(self) -> int: return self._price


class RecipeBook:
    def __init__(self):
        self._book: Dict[DrinkType, Recipe] = {}

    def add(self, drink_type: DrinkType, r: Recipe) -> None: self._book[drink_type] = r

    def recipe_for(self, drink_type: DrinkType) -> Recipe:
        r = self._book.get(drink_type)
        if r is None:
            raise UnknownDrinkException(drink_type)
        return r


class MachineState(ABC):
    @abstractmethod
    def insert_money(self, m: "CoffeeMachine", amount: int) -> None: ...
    @abstractmethod
    def select_drink(self, m: "CoffeeMachine", drink_type: DrinkType, addons: List[AddOn]) -> None: ...
    @abstractmethod
    def dispense(self, m: "CoffeeMachine") -> None: ...
    @abstractmethod
    def refund(self, m: "CoffeeMachine") -> None: ...


class Beverage(ABC):
    @abstractmethod
    def cost(self) -> int: ...
    @abstractmethod
    def needs(self) -> Dict[Ingredient, int]: ...
    @abstractmethod
    def description(self) -> str: ...


class BaseBeverage(Beverage):
    def __init__(self, drink_type: DrinkType, recipe: Recipe):
        self._type = drink_type
        self._recipe = recipe

    def cost(self) -> int: return self._recipe.get_price()
    def needs(self) -> Dict[Ingredient, int]: return self._recipe.get_needs()
    def description(self) -> str: return self._type.name


class BeverageDecorator(Beverage, ABC):
    def __init__(self, inner: Beverage):
        self.inner = inner


class ExtraMilk(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 20
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.MILK] = n.get(Ingredient.MILK, 0) + 30
        return n
    def description(self) -> str: return self.inner.description() + " + extra milk"


class ExtraSugar(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 10
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.SUGAR] = n.get(Ingredient.SUGAR, 0) + 5
        return n
    def description(self) -> str: return self.inner.description() + " + extra sugar"


class ExtraShot(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 30
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.BEANS] = n.get(Ingredient.BEANS, 0) + 9
        return n
    def description(self) -> str: return self.inner.description() + " + extra shot"

class IngredientInventory:
    def __init__(self):
        self._stock: Dict[Ingredient, int] = {}
        self._lock = threading.Lock()

    def try_reserve(self, needs: Dict[Ingredient, int]) -> bool:
        with self._lock:
            for ing, units in needs.items():
                if self._stock.get(ing, 0) < units:
                    return False
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) - units
            return True

    def release(self, needs: Dict[Ingredient, int]) -> None:
        with self._lock:
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) + units

    def refill(self, i: Ingredient, units: int) -> None:
        with self._lock:
            self._stock[i] = self._stock.get(i, 0) + units

    def level(self, i: Ingredient) -> int:
        with self._lock:
            return self._stock.get(i, 0)


class InvalidAmountException(Exception):
    def __init__(self, a: int): super().__init__(f"invalid amount {a}")


class InsufficientBalanceException(Exception):
    def __init__(self, price: int, balance: int): super().__init__(f"need {price}, have {balance}")


class IngredientUnavailableException(Exception):
    def __init__(self, needs): super().__init__(f"cannot supply {show(needs)}")


class BrewFailureException(Exception): pass


class IdleState(MachineState):
    def insert_money(self, m, amount):
        if amount <= 0:
            raise InvalidAmountException(amount)
        m.add_balance(amount)
        m.set_state(HasMoneyState())

    def select_drink(self, m, drink_type, addons): raise RuntimeError("Insert money first")
    def dispense(self, m): raise RuntimeError("Nothing to dispense")
    def refund(self, m): raise RuntimeError("No money to refund")


class HasMoneyState(MachineState):
    def insert_money(self, m, amount): m.add_balance(amount)

    def select_drink(self, m, drink_type, addons):
        b = BaseBeverage(drink_type, m.get_book().recipe_for(drink_type))
        for a in addons:
            b = self._decorate(b, a)
        if m.get_balance() < b.cost():
            raise InsufficientBalanceException(b.cost(), m.get_balance())
        needs = b.needs()
        if not m.get_inventory().try_reserve(needs):        # atomic, all or nothing
            raise IngredientUnavailableException(needs)
        m.set_pending(b, needs)
        m.set_state(BrewingState())
        m.dispense()

    def _decorate(self, b, a):
        if a == AddOn.EXTRA_MILK: return ExtraMilk(b)
        if a == AddOn.EXTRA_SUGAR: return ExtraSugar(b)
        if a == AddOn.EXTRA_SHOT: return ExtraShot(b)
        raise ValueError(a)

    def dispense(self, m): raise RuntimeError("Select a drink first")

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class BrewingState(MachineState):
    def insert_money(self, m, amount): raise RuntimeError("Brewing")
    def select_drink(self, m, drink_type, addons): raise RuntimeError("Brewing")
    def refund(self, m): raise RuntimeError("Brewing")

    def dispense(self, m):
        try:
            m.brew_hardware()                             # pour the cup
            m.give_change(m.get_balance() - m.get_pending_cost())
        except BrewFailureException:
            m.get_inventory().release(m.get_pending_needs())   # compensation
            m.refund_balance()
        finally:
            m.reset()
            m.set_state(IdleState())

class CoffeeMachine:
    def __init__(self):
        self._state: MachineState = IdleState()
        self._inventory = IngredientInventory()
        self._book = RecipeBook()
        self._balance = 0
        self._pending: Optional[Beverage] = None
        self._pending_needs: Optional[Dict[Ingredient, int]] = None

    # customer facing, delegated to the state
    def insert_money(self, amt: int) -> None: self._state.insert_money(self, amt)
    def select_drink(self, t: DrinkType, a: List[AddOn]) -> None: self._state.select_drink(self, t, a)
    def dispense(self) -> None: self._state.dispense(self)
    def refund(self) -> None: self._state.refund(self)

    # operator facing
    def refill(self, i: Ingredient, units: int) -> None: self._inventory.refill(i, units)

    # callbacks for states
    def set_state(self, s: MachineState) -> None: self._state = s
    def add_balance(self, a: int) -> None: self._balance += a
    def get_balance(self) -> int: return self._balance
    def get_inventory(self) -> IngredientInventory: return self._inventory
    def get_book(self) -> RecipeBook: return self._book
    def set_pending(self, b: Beverage, needs: Dict[Ingredient, int]) -> None:
        self._pending = b
        self._pending_needs = needs
    def get_pending_cost(self) -> int: return self._pending.cost()
    def get_pending_needs(self) -> Dict[Ingredient, int]: return self._pending_needs
    def brew_hardware(self) -> None: print(f"Brewing: {self._pending.description()}")
    def give_change(self, c: int) -> None:
        if c > 0: print(f"Change: {c}")
    def refund_balance(self) -> None:
        print(f"Refund: {self._balance}")
        self._balance = 0
    def reset(self) -> None:
        self._balance = 0
        self._pending = None
        self._pending_needs = None

def attempt(label, action):
    try:
        action()
    except Exception as e:
        print(f"{label}: {e}")


def main():
    m = CoffeeMachine()
    m.get_book().add(DrinkType.LATTE,
                     Recipe({Ingredient.WATER: 80, Ingredient.MILK: 60, Ingredient.BEANS: 18}, 150))
    m.get_book().add(DrinkType.BLACK_COFFEE,
                     Recipe({Ingredient.WATER: 150, Ingredient.BEANS: 18}, 90))
    m.refill(Ingredient.WATER, 1000)
    m.refill(Ingredient.MILK, 40)
    m.refill(Ingredient.BEANS, 100)

    attempt("select before paying", lambda: m.select_drink(DrinkType.LATTE, []))
    attempt("insert 0", lambda: m.insert_money(0))
    m.insert_money(100)
    attempt("latte with 100", lambda: m.select_drink(DrinkType.LATTE, []))
    m.insert_money(100)
    attempt("latte with 200", lambda: m.select_drink(DrinkType.LATTE, []))
    print(f"Milk left: {m.get_inventory().level(Ingredient.MILK)}")

    m.select_drink(DrinkType.BLACK_COFFEE, [])
    print(f"Water left: {m.get_inventory().level(Ingredient.WATER)}")

    attempt("refund when idle", lambda: m.refund())
    m.insert_money(50)
    m.refund()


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
        CoffeeMachine m = new CoffeeMachine();
        m.GetBook().Add(DrinkType.LATTE, new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 80 }, { Ingredient.MILK, 60 }, { Ingredient.BEANS, 18 }
        }, 150));
        m.GetBook().Add(DrinkType.BLACK_COFFEE, new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 150 }, { Ingredient.BEANS, 18 }
        }, 90));
        m.Refill(Ingredient.WATER, 1000);
        m.Refill(Ingredient.MILK, 40);
        m.Refill(Ingredient.BEANS, 100);

        Attempt("select before paying", () => m.SelectDrink(DrinkType.LATTE, new List<AddOn>()));
        Attempt("insert 0", () => m.InsertMoney(0));
        m.InsertMoney(100);
        Attempt("latte with 100", () => m.SelectDrink(DrinkType.LATTE, new List<AddOn>()));
        m.InsertMoney(100);
        Attempt("latte with 200", () => m.SelectDrink(DrinkType.LATTE, new List<AddOn>()));
        Console.WriteLine("Milk left: " + m.GetInventory().Level(Ingredient.MILK));

        m.SelectDrink(DrinkType.BLACK_COFFEE, new List<AddOn>());
        Console.WriteLine("Water left: " + m.GetInventory().Level(Ingredient.WATER));

        Attempt("refund when idle", () => m.Refund());
        m.InsertMoney(50);
        m.Refund();
    }

    static void Attempt(string label, Action action)
    {
        try
        {
            action();
        }
        catch (Exception e)
        {
            Console.WriteLine(label + ": " + e.Message);
        }
    }
}

class IngredientInventory
{
    private readonly Dictionary<Ingredient, int> stock = new Dictionary<Ingredient, int>();
    private readonly object sync = new object();

    public bool TryReserve(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                if (Get(e.Key) < e.Value) return false;
            }
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Get(e.Key) - e.Value;
            }
            return true;
        }
    }

    public void Release(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Get(e.Key) + e.Value;
            }
        }
    }

    public void Refill(Ingredient i, int units)
    {
        lock (sync)
        {
            stock[i] = Get(i) + units;
        }
    }

    public int Level(Ingredient i)
    {
        lock (sync)
        {
            return Get(i);
        }
    }

    private int Get(Ingredient i)
    {
        int units;
        return stock.TryGetValue(i, out units) ? units : 0;
    }
}

class IdleState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long amount)
    {
        if (amount <= 0) throw new InvalidAmountException(amount);
        m.AddBalance(amount);
        m.SetState(new HasMoneyState());
    }

    public void SelectDrink(CoffeeMachine m, DrinkType t, List<AddOn> a)
    {
        throw new InvalidOperationException("Insert money first");
    }

    public void Dispense(CoffeeMachine m) { throw new InvalidOperationException("Nothing to dispense"); }
    public void Refund(CoffeeMachine m) { throw new InvalidOperationException("No money to refund"); }
}

class HasMoneyState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long amount) { m.AddBalance(amount); }

    public void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons)
    {
        Beverage b = new BaseBeverage(type, m.GetBook().RecipeFor(type));
        foreach (AddOn a in addons) b = Decorate(b, a);
        if (m.GetBalance() < b.Cost())
            throw new InsufficientBalanceException(b.Cost(), m.GetBalance());
        Dictionary<Ingredient, int> needs = b.Needs();
        if (!m.GetInventory().TryReserve(needs))
            throw new IngredientUnavailableException(needs);
        m.SetPending(b, needs);
        m.SetState(new BrewingState());
        m.Dispense();
    }

    private Beverage Decorate(Beverage b, AddOn a)
    {
        switch (a)
        {
            case AddOn.EXTRA_MILK: return new ExtraMilk(b);
            case AddOn.EXTRA_SUGAR: return new ExtraSugar(b);
            case AddOn.EXTRA_SHOT: return new ExtraShot(b);
            default: throw new ArgumentException(a.ToString());
        }
    }

    public void Dispense(CoffeeMachine m) { throw new InvalidOperationException("Select a drink first"); }

    public void Refund(CoffeeMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class BrewingState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long a) { throw new InvalidOperationException("Brewing"); }
    public void SelectDrink(CoffeeMachine m, DrinkType t, List<AddOn> ad) { throw new InvalidOperationException("Brewing"); }
    public void Refund(CoffeeMachine m) { throw new InvalidOperationException("Brewing"); }

    public void Dispense(CoffeeMachine m)
    {
        try
        {
            m.BrewHardware();
            m.GiveChange(m.GetBalance() - m.GetPendingCost());
        }
        catch (BrewFailureException)
        {
            m.GetInventory().Release(m.GetPendingNeeds());
            m.RefundBalance();
        }
        finally
        {
            m.Reset();
            m.SetState(new IdleState());
        }
    }
}

class CoffeeMachine
{
    private MachineState state = new IdleState();
    private readonly IngredientInventory inventory = new IngredientInventory();
    private readonly RecipeBook book = new RecipeBook();
    private long balance;
    private Beverage pending;
    private Dictionary<Ingredient, int> pendingNeeds;

    public void InsertMoney(long amt) { state.InsertMoney(this, amt); }
    public void SelectDrink(DrinkType t, List<AddOn> a) { state.SelectDrink(this, t, a); }
    public void Dispense() { state.Dispense(this); }
    public void Refund() { state.Refund(this); }

    public void Refill(Ingredient i, int units) { inventory.Refill(i, units); }

    internal void SetState(MachineState s) { state = s; }
    internal void AddBalance(long a) { balance += a; }
    internal long GetBalance() { return balance; }
    internal IngredientInventory GetInventory() { return inventory; }
    internal RecipeBook GetBook() { return book; }
    internal void SetPending(Beverage b, Dictionary<Ingredient, int> needs) { pending = b; pendingNeeds = needs; }
    internal long GetPendingCost() { return pending.Cost(); }
    internal Dictionary<Ingredient, int> GetPendingNeeds() { return pendingNeeds; }
    internal void BrewHardware() { Console.WriteLine("Brewing: " + pending.Description()); }
    internal void GiveChange(long c) { if (c > 0) Console.WriteLine("Change: " + c); }
    internal void RefundBalance() { Console.WriteLine("Refund: " + balance); balance = 0; }
    internal void Reset() { balance = 0; pending = null; pendingNeeds = null; }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

sealed class Recipe
{
    private readonly Dictionary<Ingredient, int> needs;
    private readonly long price;

    public Recipe(Dictionary<Ingredient, int> needs, long price)
    {
        this.needs = new Dictionary<Ingredient, int>(needs);
        this.price = price;
    }

    public Dictionary<Ingredient, int> GetNeeds() { return new Dictionary<Ingredient, int>(needs); }
    public long GetPrice() { return price; }
}

class RecipeBook
{
    private readonly Dictionary<DrinkType, Recipe> book = new Dictionary<DrinkType, Recipe>();

    public void Add(DrinkType type, Recipe r) { book[type] = r; }

    public Recipe RecipeFor(DrinkType type)
    {
        Recipe r;
        if (!book.TryGetValue(type, out r)) throw new UnknownDrinkException(type);
        return r;
    }
}

static class NeedsText
{
    public static string Show(Dictionary<Ingredient, int> needs)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (needs.ContainsKey(i)) parts.Add(i + "=" + needs[i]);
        }
        return "{" + string.Join(", ", parts) + "}";
    }
}

class UnknownDrinkException : Exception
{
    public UnknownDrinkException(DrinkType type) : base("unknown drink " + type) { }
}

class InvalidAmountException : Exception
{
    public InvalidAmountException(long amount) : base("invalid amount " + amount) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(long cost, long balance) : base("need " + cost + ", have " + balance) { }
}

class IngredientUnavailableException : Exception
{
    public IngredientUnavailableException(Dictionary<Ingredient, int> needs) : base("cannot supply " + NeedsText.Show(needs)) { }
}

class BrewFailureException : Exception
{
    public BrewFailureException(string reason) : base(reason) { }
}

interface MachineState
{
    void InsertMoney(CoffeeMachine m, long amount);
    void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void Dispense(CoffeeMachine m);
    void Refund(CoffeeMachine m);
}

interface Beverage
{
    long Cost();
    Dictionary<Ingredient, int> Needs();
    string Description();
}

class BaseBeverage : Beverage
{
    private readonly DrinkType type;
    private readonly Recipe recipe;

    public BaseBeverage(DrinkType type, Recipe recipe)
    {
        this.type = type;
        this.recipe = recipe;
    }

    public long Cost() { return recipe.GetPrice(); }
    public Dictionary<Ingredient, int> Needs() { return recipe.GetNeeds(); }
    public string Description() { return type.ToString(); }
}

abstract class BeverageDecorator : Beverage
{
    protected readonly Beverage inner;

    protected BeverageDecorator(Beverage inner) { this.inner = inner; }

    public abstract long Cost();
    public abstract Dictionary<Ingredient, int> Needs();
    public abstract string Description();

    protected static Dictionary<Ingredient, int> Plus(Dictionary<Ingredient, int> n, Ingredient i, int units)
    {
        int current;
        n.TryGetValue(i, out current);
        n[i] = current + units;
        return n;
    }
}

class ExtraMilk : BeverageDecorator
{
    public ExtraMilk(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 20; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.MILK, 30); }
    public override string Description() { return inner.Description() + " + extra milk"; }
}

class ExtraSugar : BeverageDecorator
{
    public ExtraSugar(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 10; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.SUGAR, 5); }
    public override string Description() { return inner.Description() + " + extra sugar"; }
}

class ExtraShot : BeverageDecorator
{
    public ExtraShot(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 30; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.BEANS, 9); }
    public override string Description() { return inner.Description() + " + extra shot"; }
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

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type AddOn int

const (
	ExtraMilkAddOn AddOn = iota
	ExtraSugarAddOn
	ExtraShotAddOn
)

func (a AddOn) String() string {
	return [...]string{"EXTRA_MILK", "EXTRA_SUGAR", "EXTRA_SHOT"}[a]
}

func show(needs map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := needs[i]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", i, u))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func copyNeeds(needs map[Ingredient]int) map[Ingredient]int {
	copied := map[Ingredient]int{}
	for i, u := range needs {
		copied[i] = u
	}
	return copied
}

type UnknownDrinkError struct{ Type DrinkType }

func (e *UnknownDrinkError) Error() string { return "unknown drink " + e.Type.String() }

type InvalidAmountError struct{ Amount int64 }

func (e *InvalidAmountError) Error() string { return fmt.Sprintf("invalid amount %d", e.Amount) }

type InsufficientBalanceError struct{ Cost, Balance int64 }

func (e *InsufficientBalanceError) Error() string {
	return fmt.Sprintf("need %d, have %d", e.Cost, e.Balance)
}

type IngredientUnavailableError struct{ Needs map[Ingredient]int }

func (e *IngredientUnavailableError) Error() string { return "cannot supply " + show(e.Needs) }

type BrewFailureError struct{ Reason string }

func (e *BrewFailureError) Error() string { return e.Reason }

type Recipe struct {
	needs map[Ingredient]int
	price int64
}

func NewRecipe(needs map[Ingredient]int, price int64) *Recipe {
	return &Recipe{needs: copyNeeds(needs), price: price}
}

func (r *Recipe) GetNeeds() map[Ingredient]int { return copyNeeds(r.needs) }
func (r *Recipe) GetPrice() int64              { return r.price }

type RecipeBook struct {
	book map[DrinkType]*Recipe
}

func NewRecipeBook() *RecipeBook {
	return &RecipeBook{book: map[DrinkType]*Recipe{}}
}

func (b *RecipeBook) Add(drinkType DrinkType, r *Recipe) { b.book[drinkType] = r }

func (b *RecipeBook) RecipeFor(drinkType DrinkType) (*Recipe, error) {
	r, ok := b.book[drinkType]
	if !ok {
		return nil, &UnknownDrinkError{Type: drinkType}
	}
	return r, nil
}

type MachineState interface {
	InsertMoney(m *CoffeeMachine, amount int64) error
	SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn) error
	Dispense(m *CoffeeMachine) error
	Refund(m *CoffeeMachine) error
}

type Beverage interface {
	Cost() int64
	Needs() map[Ingredient]int
	Description() string
}

type BaseBeverage struct {
	drinkType DrinkType
	recipe    *Recipe
}

func NewBaseBeverage(drinkType DrinkType, recipe *Recipe) *BaseBeverage {
	return &BaseBeverage{drinkType: drinkType, recipe: recipe}
}

func (b *BaseBeverage) Cost() int64               { return b.recipe.GetPrice() }
func (b *BaseBeverage) Needs() map[Ingredient]int { return b.recipe.GetNeeds() }
func (b *BaseBeverage) Description() string       { return b.drinkType.String() }

type BeverageDecorator struct {
	inner Beverage
}

type ExtraMilk struct{ BeverageDecorator }

func NewExtraMilk(inner Beverage) *ExtraMilk { return &ExtraMilk{BeverageDecorator{inner}} }

func (d *ExtraMilk) Cost() int64 { return d.inner.Cost() + 20 }
func (d *ExtraMilk) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Milk] += 30
	return n
}
func (d *ExtraMilk) Description() string { return d.inner.Description() + " + extra milk" }

type ExtraSugar struct{ BeverageDecorator }

func NewExtraSugar(inner Beverage) *ExtraSugar { return &ExtraSugar{BeverageDecorator{inner}} }

func (d *ExtraSugar) Cost() int64 { return d.inner.Cost() + 10 }
func (d *ExtraSugar) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Sugar] += 5
	return n
}
func (d *ExtraSugar) Description() string { return d.inner.Description() + " + extra sugar" }

type ExtraShot struct{ BeverageDecorator }

func NewExtraShot(inner Beverage) *ExtraShot { return &ExtraShot{BeverageDecorator{inner}} }

func (d *ExtraShot) Cost() int64 { return d.inner.Cost() + 30 }
func (d *ExtraShot) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Beans] += 9
	return n
}
func (d *ExtraShot) Description() string { return d.inner.Description() + " + extra shot" }

type IngredientInventory struct {
	mu    sync.Mutex
	stock map[Ingredient]int
}

func NewIngredientInventory() *IngredientInventory {
	return &IngredientInventory{stock: map[Ingredient]int{}}
}

func (inv *IngredientInventory) TryReserve(needs map[Ingredient]int) bool {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		if inv.stock[ing] < units {
			return false
		}
	}
	for ing, units := range needs {
		inv.stock[ing] -= units
	}
	return true
}

func (inv *IngredientInventory) Release(needs map[Ingredient]int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		inv.stock[ing] += units
	}
}

func (inv *IngredientInventory) Refill(i Ingredient, units int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	inv.stock[i] += units
}

func (inv *IngredientInventory) Level(i Ingredient) int {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	return inv.stock[i]
}

type IdleState struct{}

func (IdleState) InsertMoney(m *CoffeeMachine, amount int64) error {
	if amount <= 0 {
		return &InvalidAmountError{Amount: amount}
	}
	m.AddBalance(amount)
	m.SetState(HasMoneyState{})
	return nil
}

func (IdleState) SelectDrink(m *CoffeeMachine, t DrinkType, a []AddOn) error {
	return errors.New("Insert money first")
}

func (IdleState) Dispense(m *CoffeeMachine) error { return errors.New("Nothing to dispense") }
func (IdleState) Refund(m *CoffeeMachine) error   { return errors.New("No money to refund") }

type HasMoneyState struct{}

func (HasMoneyState) InsertMoney(m *CoffeeMachine, amount int64) error {
	m.AddBalance(amount)
	return nil
}

func (s HasMoneyState) SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn) error {
	recipe, err := m.GetBook().RecipeFor(drinkType)
	if err != nil {
		return err
	}
	var b Beverage = NewBaseBeverage(drinkType, recipe)
	for _, a := range addons {
		b, err = s.decorate(b, a)
		if err != nil {
			return err
		}
	}
	if m.GetBalance() < b.Cost() {
		return &InsufficientBalanceError{Cost: b.Cost(), Balance: m.GetBalance()}
	}
	needs := b.Needs()
	if !m.GetInventory().TryReserve(needs) {
		return &IngredientUnavailableError{Needs: needs}
	}
	m.SetPending(b, needs)
	m.SetState(BrewingState{})
	return m.Dispense()
}

func (HasMoneyState) decorate(b Beverage, a AddOn) (Beverage, error) {
	switch a {
	case ExtraMilkAddOn:
		return NewExtraMilk(b), nil
	case ExtraSugarAddOn:
		return NewExtraSugar(b), nil
	case ExtraShotAddOn:
		return NewExtraShot(b), nil
	}
	return nil, fmt.Errorf("unknown add-on %s", a)
}

func (HasMoneyState) Dispense(m *CoffeeMachine) error { return errors.New("Select a drink first") }

func (HasMoneyState) Refund(m *CoffeeMachine) error {
	m.RefundBalance()
	m.SetState(IdleState{})
	return nil
}

type BrewingState struct{}

func (BrewingState) InsertMoney(m *CoffeeMachine, a int64) error { return errors.New("Brewing") }
func (BrewingState) SelectDrink(m *CoffeeMachine, t DrinkType, ad []AddOn) error {
	return errors.New("Brewing")
}
func (BrewingState) Refund(m *CoffeeMachine) error { return errors.New("Brewing") }

func (BrewingState) Dispense(m *CoffeeMachine) error {
	defer func() {
		m.Reset()
		m.SetState(IdleState{})
	}()
	if err := m.BrewHardware(); err != nil {
		var failure *BrewFailureError
		if !errors.As(err, &failure) {
			return err
		}
		m.GetInventory().Release(m.GetPendingNeeds())
		m.RefundBalance()
		return nil
	}
	m.GiveChange(m.GetBalance() - m.GetPendingCost())
	return nil
}

type CoffeeMachine struct {
	state        MachineState
	inventory    *IngredientInventory
	book         *RecipeBook
	balance      int64
	pending      Beverage
	pendingNeeds map[Ingredient]int
}

func NewCoffeeMachine() *CoffeeMachine {
	return &CoffeeMachine{state: IdleState{}, inventory: NewIngredientInventory(), book: NewRecipeBook()}
}

func (m *CoffeeMachine) InsertMoney(amt int64) error { return m.state.InsertMoney(m, amt) }
func (m *CoffeeMachine) SelectDrink(t DrinkType, a []AddOn) error {
	return m.state.SelectDrink(m, t, a)
}
func (m *CoffeeMachine) Dispense() error { return m.state.Dispense(m) }
func (m *CoffeeMachine) Refund() error   { return m.state.Refund(m) }

func (m *CoffeeMachine) Refill(i Ingredient, units int) { m.inventory.Refill(i, units) }

func (m *CoffeeMachine) SetState(s MachineState)             { m.state = s }
func (m *CoffeeMachine) AddBalance(a int64)                  { m.balance += a }
func (m *CoffeeMachine) GetBalance() int64                   { return m.balance }
func (m *CoffeeMachine) GetInventory() *IngredientInventory  { return m.inventory }
func (m *CoffeeMachine) GetBook() *RecipeBook                { return m.book }
func (m *CoffeeMachine) GetPendingCost() int64               { return m.pending.Cost() }
func (m *CoffeeMachine) GetPendingNeeds() map[Ingredient]int { return m.pendingNeeds }

func (m *CoffeeMachine) SetPending(b Beverage, needs map[Ingredient]int) {
	m.pending = b
	m.pendingNeeds = needs
}

func (m *CoffeeMachine) BrewHardware() error {
	fmt.Println("Brewing: " + m.pending.Description())
	return nil
}

func (m *CoffeeMachine) GiveChange(c int64) {
	if c > 0 {
		fmt.Printf("Change: %d\n", c)
	}
}

func (m *CoffeeMachine) RefundBalance() {
	fmt.Printf("Refund: %d\n", m.balance)
	m.balance = 0
}

func (m *CoffeeMachine) Reset() {
	m.balance = 0
	m.pending = nil
	m.pendingNeeds = nil
}

func attempt(label string, action func() error) {
	if err := action(); err != nil {
		fmt.Printf("%s: %s\n", label, err)
	}
}

func main() {
	m := NewCoffeeMachine()
	m.GetBook().Add(Latte, NewRecipe(map[Ingredient]int{Water: 80, Milk: 60, Beans: 18}, 150))
	m.GetBook().Add(BlackCoffee, NewRecipe(map[Ingredient]int{Water: 150, Beans: 18}, 90))
	m.Refill(Water, 1000)
	m.Refill(Milk, 40)
	m.Refill(Beans, 100)

	attempt("select before paying", func() error { return m.SelectDrink(Latte, nil) })
	attempt("insert 0", func() error { return m.InsertMoney(0) })
	m.InsertMoney(100)
	attempt("latte with 100", func() error { return m.SelectDrink(Latte, nil) })
	m.InsertMoney(100)
	attempt("latte with 200", func() error { return m.SelectDrink(Latte, nil) })
	fmt.Printf("Milk left: %d\n", m.GetInventory().Level(Milk))

	m.SelectDrink(BlackCoffee, nil)
	fmt.Printf("Water left: %d\n", m.GetInventory().Level(Water))

	attempt("refund when idle", m.Refund)
	m.InsertMoney(50)
	m.Refund()
}

```

### 23.4 The machine and demo

**java**

```java
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        CoffeeMachine m = new CoffeeMachine();
        m.getBook().add(DrinkType.CAPPUCCINO,
            new Recipe(Map.of(Ingredient.WATER, 100, Ingredient.MILK, 60, Ingredient.BEANS, 18), 120));
        m.refill(Ingredient.WATER, 2000);
        m.refill(Ingredient.MILK, 500);
        m.refill(Ingredient.BEANS, 300);
        m.refill(Ingredient.SUGAR, 200);

        m.insertMoney(200);                                        // Idle -> HasMoney
        m.selectDrink(DrinkType.CAPPUCCINO, List.of(AddOn.EXTRA_MILK));
        // Brewing: CAPPUCCINO + extra milk, Change: 60, back to Idle
    }
}

class CoffeeMachine {
    private MachineState state = new IdleState();
    private final IngredientInventory inventory = new IngredientInventory();
    private final RecipeBook book = new RecipeBook();
    private long balance;
    private Beverage pending;
    private Map<Ingredient, Integer> pendingNeeds;

    // customer facing, delegated to the state
    public void insertMoney(long amt) { state.insertMoney(this, amt); }
    public void selectDrink(DrinkType t, List<AddOn> a) { state.selectDrink(this, t, a); }
    public void dispense() { state.dispense(this); }
    public void refund() { state.refund(this); }

    // operator facing
    public void refill(Ingredient i, int units) { inventory.refill(i, units); }

    // callbacks for states
    void setState(MachineState s) { state = s; }
    void addBalance(long a) { balance += a; }
    long getBalance() { return balance; }
    IngredientInventory getInventory() { return inventory; }
    RecipeBook getBook() { return book; }
    void setPending(Beverage b, Map<Ingredient, Integer> needs) { pending = b; pendingNeeds = needs; }
    long getPendingCost() { return pending.cost(); }
    Map<Ingredient, Integer> getPendingNeeds() { return pendingNeeds; }
    void brewHardware() { System.out.println("Brewing: " + pending.description()); }
    void giveChange(long c) { if (c > 0) System.out.println("Change: " + c); }
    void refundBalance() { System.out.println("Refund: " + balance); balance = 0; }
    void reset() { balance = 0; pending = null; pendingNeeds = null; }
}

class IngredientInventory {
    private final Map<Ingredient, Integer> stock = new EnumMap<>(Ingredient.class);

    public synchronized boolean tryReserve(Map<Ingredient, Integer> needs) {
        for (var e : needs.entrySet())
            if (stock.getOrDefault(e.getKey(), 0) < e.getValue()) return false;
        for (var e : needs.entrySet())
            stock.merge(e.getKey(), -e.getValue(), Integer::sum);
        return true;
    }
    public synchronized void release(Map<Ingredient, Integer> needs) {
        needs.forEach((i, u) -> stock.merge(i, u, Integer::sum));
    }
    public synchronized void refill(Ingredient i, int units) { stock.merge(i, units, Integer::sum); }
    public synchronized int level(Ingredient i) { return stock.getOrDefault(i, 0); }
}

class IdleState implements MachineState {
    public void insertMoney(CoffeeMachine m, long amount) {
        if (amount <= 0) throw new InvalidAmountException(amount);
        m.addBalance(amount);
        m.setState(new HasMoneyState());
    }
    public void selectDrink(CoffeeMachine m, DrinkType t, List<AddOn> a) {
        throw new IllegalStateException("Insert money first");
    }
    public void dispense(CoffeeMachine m) { throw new IllegalStateException("Nothing to dispense"); }
    public void refund(CoffeeMachine m) { throw new IllegalStateException("No money to refund"); }
}

class HasMoneyState implements MachineState {
    public void insertMoney(CoffeeMachine m, long amount) { m.addBalance(amount); }
    public void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons) {
        Beverage b = new BaseBeverage(type, m.getBook().recipeFor(type));
        for (AddOn a : addons) b = decorate(b, a);          // stack the wrappers
        if (m.getBalance() < b.cost())
            throw new InsufficientBalanceException(b.cost(), m.getBalance());
        Map<Ingredient, Integer> needs = b.needs();
        if (!m.getInventory().tryReserve(needs))            // atomic, all or nothing
            throw new IngredientUnavailableException(needs);
        m.setPending(b, needs);
        m.setState(new BrewingState());
        m.dispense();
    }
    private Beverage decorate(Beverage b, AddOn a) {
        switch (a) {
            case EXTRA_MILK:  return new ExtraMilk(b);
            case EXTRA_SUGAR: return new ExtraSugar(b);
            case EXTRA_SHOT:  return new ExtraShot(b);
            default: throw new IllegalArgumentException(a.name());
        }
    }
    public void dispense(CoffeeMachine m) { throw new IllegalStateException("Select a drink first"); }
    public void refund(CoffeeMachine m) { m.refundBalance(); m.setState(new IdleState()); }
}

class BrewingState implements MachineState {
    public void insertMoney(CoffeeMachine m, long a) { throw new IllegalStateException("Brewing"); }
    public void selectDrink(CoffeeMachine m, DrinkType t, List<AddOn> ad) { throw new IllegalStateException("Brewing"); }
    public void refund(CoffeeMachine m) { throw new IllegalStateException("Brewing"); }
    public void dispense(CoffeeMachine m) {
        try {
            m.brewHardware();                               // pour the cup
            m.giveChange(m.getBalance() - m.getPendingCost());
        } catch (BrewFailureException e) {
            m.getInventory().release(m.getPendingNeeds());  // compensation
            m.refundBalance();
        } finally {
            m.reset();
            m.setState(new IdleState());
        }
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

final class Recipe {
    private final Map<Ingredient, Integer> needs;
    private final long price;
    Recipe(Map<Ingredient, Integer> needs, long price) { this.needs = Map.copyOf(needs); this.price = price; }
    Map<Ingredient, Integer> getNeeds() { return needs; }
    long getPrice() { return price; }
}

class RecipeBook {
    private final Map<DrinkType, Recipe> book = new EnumMap<>(DrinkType.class);
    void add(DrinkType type, Recipe r) { book.put(type, r); }
    Recipe recipeFor(DrinkType type) {
        Recipe r = book.get(type);
        if (r == null) throw new UnknownDrinkException(type);
        return r;
    }
}

class UnknownDrinkException extends RuntimeException {
    UnknownDrinkException(DrinkType type) { super("unknown drink " + type); }
}

class InvalidAmountException extends RuntimeException {
    InvalidAmountException(long amount) { super("invalid amount " + amount); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(long cost, long balance) { super("need " + cost + ", have " + balance); }
}

class IngredientUnavailableException extends RuntimeException {
    IngredientUnavailableException(Map<Ingredient, Integer> needs) { super("cannot supply " + needs); }
}

class BrewFailureException extends RuntimeException {
    BrewFailureException(String reason) { super(reason); }
}

interface MachineState {
    void insertMoney(CoffeeMachine m, long amount);
    void selectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void dispense(CoffeeMachine m);
    void refund(CoffeeMachine m);
}

interface Beverage {
    long cost();
    Map<Ingredient, Integer> needs();
    String description();
}

class BaseBeverage implements Beverage {
    private final DrinkType type;
    private final Recipe recipe;
    BaseBeverage(DrinkType type, Recipe recipe) { this.type = type; this.recipe = recipe; }
    public long cost() { return recipe.getPrice(); }
    public Map<Ingredient, Integer> needs() { return new EnumMap<>(recipe.getNeeds()); }
    public String description() { return type.name(); }
}

abstract class BeverageDecorator implements Beverage {
    protected final Beverage inner;
    protected BeverageDecorator(Beverage inner) { this.inner = inner; }
}

class ExtraMilk extends BeverageDecorator {
    ExtraMilk(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 20; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.MILK, 30, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra milk"; }
}

class ExtraSugar extends BeverageDecorator {
    ExtraSugar(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 10; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.SUGAR, 5, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra sugar"; }
}

class ExtraShot extends BeverageDecorator {
    ExtraShot(Beverage inner) { super(inner); }
    public long cost() { return inner.cost() + 30; }
    public Map<Ingredient, Integer> needs() {
        Map<Ingredient, Integer> n = inner.needs();
        n.merge(Ingredient.BEANS, 9, Integer::sum);
        return n;
    }
    public String description() { return inner.description() + " + extra shot"; }
}

```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

class CoffeeMachine;

enum class Ingredient { WATER, MILK, BEANS, SUGAR };
enum class DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE };
enum class AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT };

std::string name(Ingredient i) {
    switch (i) {
        case Ingredient::WATER: return "WATER";
        case Ingredient::MILK: return "MILK";
        case Ingredient::BEANS: return "BEANS";
        case Ingredient::SUGAR: return "SUGAR";
    }
    return "";
}

std::string name(DrinkType t) {
    switch (t) {
        case DrinkType::ESPRESSO: return "ESPRESSO";
        case DrinkType::CAPPUCCINO: return "CAPPUCCINO";
        case DrinkType::LATTE: return "LATTE";
        case DrinkType::BLACK_COFFEE: return "BLACK_COFFEE";
    }
    return "";
}

std::string show(const std::map<Ingredient, int>& needs) {
    std::string s = "{";
    for (auto& [ing, units] : needs) {
        if (s.size() > 1) s += ", ";
        s += name(ing) + "=" + std::to_string(units);
    }
    return s + "}";
}

class UnknownDrinkException : public std::runtime_error {
public: explicit UnknownDrinkException(DrinkType t) : std::runtime_error("unknown drink " + name(t)) {}
};

class Recipe {
public:
    Recipe(std::map<Ingredient, int> needs, long price) : needs_(std::move(needs)), price_(price) {}
    std::map<Ingredient, int> getNeeds() const { return needs_; }
    long getPrice() const { return price_; }

private:
    std::map<Ingredient, int> needs_;
    long price_;
};

class RecipeBook {
public:
    void add(DrinkType type, Recipe r) { book_.emplace(type, std::move(r)); }
    const Recipe& recipeFor(DrinkType type) const {
        auto it = book_.find(type);
        if (it == book_.end()) throw UnknownDrinkException(type);
        return it->second;
    }

private:
    std::map<DrinkType, Recipe> book_;
};

struct MachineState {
    virtual void insertMoney(CoffeeMachine& m, long amount) = 0;
    virtual void selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) = 0;
    virtual void dispense(CoffeeMachine& m) = 0;
    virtual void refund(CoffeeMachine& m) = 0;
    virtual ~MachineState() = default;
};

struct Beverage {
    virtual long cost() = 0;
    virtual std::map<Ingredient, int> needs() = 0;
    virtual std::string description() = 0;
    virtual ~Beverage() = default;
};

class BaseBeverage : public Beverage {
public:
    BaseBeverage(DrinkType type, Recipe recipe) : type_(type), recipe_(std::move(recipe)) {}
    long cost() override { return recipe_.getPrice(); }
    std::map<Ingredient, int> needs() override { return recipe_.getNeeds(); }
    std::string description() override { return name(type_); }

private:
    DrinkType type_;
    Recipe recipe_;
};

class BeverageDecorator : public Beverage {
public:
    explicit BeverageDecorator(std::shared_ptr<Beverage> inner) : inner_(std::move(inner)) {}

protected:
    std::shared_ptr<Beverage> inner_;
};

class ExtraMilk : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 20; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::MILK] += 30;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra milk"; }
};

class ExtraSugar : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 10; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::SUGAR] += 5;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra sugar"; }
};

class ExtraShot : public BeverageDecorator {
public:
    using BeverageDecorator::BeverageDecorator;
    long cost() override { return inner_->cost() + 30; }
    std::map<Ingredient, int> needs() override {
        auto n = inner_->needs();
        n[Ingredient::BEANS] += 9;
        return n;
    }
    std::string description() override { return inner_->description() + " + extra shot"; }
};

class IngredientInventory {
public:
    bool tryReserve(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs)
            if (stock_[ing] < units) return false;
        for (auto& [ing, units] : needs)
            stock_[ing] -= units;
        return true;
    }
    void release(const std::map<Ingredient, int>& needs) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& [ing, units] : needs) stock_[ing] += units;
    }
    void refill(Ingredient i, int units) {
        std::lock_guard<std::mutex> lock(mutex_);
        stock_[i] += units;
    }
    int level(Ingredient i) {
        std::lock_guard<std::mutex> lock(mutex_);
        return stock_[i];
    }

private:
    std::map<Ingredient, int> stock_;
    std::mutex mutex_;
};

class InvalidAmountException : public std::runtime_error {
public: explicit InvalidAmountException(long a) : std::runtime_error("invalid amount " + std::to_string(a)) {}
};
class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException(long price, long balance)
    : std::runtime_error("need " + std::to_string(price) + ", have " + std::to_string(balance)) {}
};
class IngredientUnavailableException : public std::runtime_error {
public: explicit IngredientUnavailableException(const std::map<Ingredient, int>& needs)
    : std::runtime_error("cannot supply " + show(needs)) {}
};
class BrewFailureException : public std::runtime_error {
public: BrewFailureException() : std::runtime_error("brew failure") {}
};

class IdleState : public MachineState {
public:
    void insertMoney(CoffeeMachine& m, long amount) override;
    void selectDrink(CoffeeMachine&, DrinkType, const std::vector<AddOn>&) override { throw std::runtime_error("Insert money first"); }
    void dispense(CoffeeMachine&) override { throw std::runtime_error("Nothing to dispense"); }
    void refund(CoffeeMachine&) override { throw std::runtime_error("No money to refund"); }
};

class HasMoneyState : public MachineState {
public:
    void insertMoney(CoffeeMachine& m, long amount) override;
    void selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) override;
    void dispense(CoffeeMachine&) override { throw std::runtime_error("Select a drink first"); }
    void refund(CoffeeMachine& m) override;

private:
    std::shared_ptr<Beverage> decorate(std::shared_ptr<Beverage> b, AddOn a) {
        switch (a) {
            case AddOn::EXTRA_MILK: return std::make_shared<ExtraMilk>(b);
            case AddOn::EXTRA_SUGAR: return std::make_shared<ExtraSugar>(b);
            case AddOn::EXTRA_SHOT: return std::make_shared<ExtraShot>(b);
        }
        throw std::invalid_argument("unknown addon");
    }
};

class BrewingState : public MachineState {
public:
    void insertMoney(CoffeeMachine&, long) override { throw std::runtime_error("Brewing"); }
    void selectDrink(CoffeeMachine&, DrinkType, const std::vector<AddOn>&) override { throw std::runtime_error("Brewing"); }
    void refund(CoffeeMachine&) override { throw std::runtime_error("Brewing"); }
    void dispense(CoffeeMachine& m) override;    // pour the cup, with compensation on failure
};

class CoffeeMachine {
public:
    CoffeeMachine() : state_(std::make_shared<IdleState>()) {}

    // customer facing, delegated to the state
    void insertMoney(long amt) { state_->insertMoney(*this, amt); }
    void selectDrink(DrinkType t, const std::vector<AddOn>& a) { state_->selectDrink(*this, t, a); }
    void dispense() { state_->dispense(*this); }
    void refund() { state_->refund(*this); }

    // operator facing
    void refill(Ingredient i, int units) { inventory_.refill(i, units); }

    // callbacks for states
    void setState(std::shared_ptr<MachineState> s) { state_ = std::move(s); }
    void addBalance(long a) { balance_ += a; }
    long getBalance() const { return balance_; }
    IngredientInventory& getInventory() { return inventory_; }
    RecipeBook& getBook() { return book_; }
    void setPending(std::shared_ptr<Beverage> b, std::map<Ingredient, int> needs) {
        pending_ = std::move(b);
        pendingNeeds_ = std::move(needs);
    }
    long getPendingCost() { return pending_->cost(); }
    std::map<Ingredient, int> getPendingNeeds() { return pendingNeeds_; }
    void brewHardware() { std::cout << "Brewing: " << pending_->description() << "\n"; }
    void giveChange(long c) { if (c > 0) std::cout << "Change: " << c << "\n"; }
    void refundBalance() { std::cout << "Refund: " << balance_ << "\n"; balance_ = 0; }
    void reset() { balance_ = 0; pending_ = nullptr; pendingNeeds_.clear(); }

private:
    std::shared_ptr<MachineState> state_;
    IngredientInventory inventory_;
    RecipeBook book_;
    long balance_ = 0;
    std::shared_ptr<Beverage> pending_;
    std::map<Ingredient, int> pendingNeeds_;
};

void IdleState::insertMoney(CoffeeMachine& m, long amount) {
    if (amount <= 0) throw InvalidAmountException(amount);
    m.addBalance(amount);
    m.setState(std::make_shared<HasMoneyState>());
}
void HasMoneyState::insertMoney(CoffeeMachine& m, long amount) { m.addBalance(amount); }
void HasMoneyState::selectDrink(CoffeeMachine& m, DrinkType type, const std::vector<AddOn>& addons) {
    std::shared_ptr<Beverage> b = std::make_shared<BaseBeverage>(type, m.getBook().recipeFor(type));
    for (AddOn a : addons) b = decorate(b, a);
    if (m.getBalance() < b->cost()) throw InsufficientBalanceException(b->cost(), m.getBalance());
    auto needs = b->needs();
    if (!m.getInventory().tryReserve(needs)) throw IngredientUnavailableException(needs);
    m.setPending(b, needs);
    m.setState(std::make_shared<BrewingState>());
    m.dispense();
}
void HasMoneyState::refund(CoffeeMachine& m) { m.refundBalance(); m.setState(std::make_shared<IdleState>()); }

void BrewingState::dispense(CoffeeMachine& m) {
    try {
        m.brewHardware();                                  // pour the cup
        m.giveChange(m.getBalance() - m.getPendingCost());
    } catch (const BrewFailureException&) {
        m.getInventory().release(m.getPendingNeeds());      // compensation
        m.refundBalance();
    }
    m.reset();
    m.setState(std::make_shared<IdleState>());
}

int main() {
    CoffeeMachine m;
    m.getBook().add(DrinkType::CAPPUCCINO,
        Recipe({ {Ingredient::WATER, 100}, {Ingredient::MILK, 60}, {Ingredient::BEANS, 18} }, 120));
    m.refill(Ingredient::WATER, 2000);
    m.refill(Ingredient::MILK, 500);
    m.refill(Ingredient::BEANS, 300);
    m.refill(Ingredient::SUGAR, 200);

    m.insertMoney(200);                                        // Idle -> HasMoney
    m.selectDrink(DrinkType::CAPPUCCINO, { AddOn::EXTRA_MILK });
    // Brewing: CAPPUCCINO + extra milk, Change: 60, back to Idle
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from enum import Enum
from typing import Dict, List, Optional

class Ingredient(Enum):
    WATER = "water"
    MILK = "milk"
    BEANS = "beans"
    SUGAR = "sugar"


class DrinkType(Enum):
    ESPRESSO = "espresso"
    CAPPUCCINO = "cappuccino"
    LATTE = "latte"
    BLACK_COFFEE = "black_coffee"


class AddOn(Enum):
    EXTRA_MILK = "extra_milk"
    EXTRA_SUGAR = "extra_sugar"
    EXTRA_SHOT = "extra_shot"


def show(needs: Dict[Ingredient, int]) -> str:
    parts = [f"{i.name}={needs[i]}" for i in Ingredient if i in needs]
    return "{" + ", ".join(parts) + "}"


class UnknownDrinkException(Exception):
    def __init__(self, t): super().__init__(f"unknown drink {t.name}")


class Recipe:
    def __init__(self, needs: Dict[Ingredient, int], price: int):
        self._needs = dict(needs)
        self._price = price

    def get_needs(self) -> Dict[Ingredient, int]: return dict(self._needs)
    def get_price(self) -> int: return self._price


class RecipeBook:
    def __init__(self):
        self._book: Dict[DrinkType, Recipe] = {}

    def add(self, drink_type: DrinkType, r: Recipe) -> None: self._book[drink_type] = r

    def recipe_for(self, drink_type: DrinkType) -> Recipe:
        r = self._book.get(drink_type)
        if r is None:
            raise UnknownDrinkException(drink_type)
        return r


class MachineState(ABC):
    @abstractmethod
    def insert_money(self, m: "CoffeeMachine", amount: int) -> None: ...
    @abstractmethod
    def select_drink(self, m: "CoffeeMachine", drink_type: DrinkType, addons: List[AddOn]) -> None: ...
    @abstractmethod
    def dispense(self, m: "CoffeeMachine") -> None: ...
    @abstractmethod
    def refund(self, m: "CoffeeMachine") -> None: ...


class Beverage(ABC):
    @abstractmethod
    def cost(self) -> int: ...
    @abstractmethod
    def needs(self) -> Dict[Ingredient, int]: ...
    @abstractmethod
    def description(self) -> str: ...


class BaseBeverage(Beverage):
    def __init__(self, drink_type: DrinkType, recipe: Recipe):
        self._type = drink_type
        self._recipe = recipe

    def cost(self) -> int: return self._recipe.get_price()
    def needs(self) -> Dict[Ingredient, int]: return self._recipe.get_needs()
    def description(self) -> str: return self._type.name


class BeverageDecorator(Beverage, ABC):
    def __init__(self, inner: Beverage):
        self.inner = inner


class ExtraMilk(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 20
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.MILK] = n.get(Ingredient.MILK, 0) + 30
        return n
    def description(self) -> str: return self.inner.description() + " + extra milk"


class ExtraSugar(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 10
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.SUGAR] = n.get(Ingredient.SUGAR, 0) + 5
        return n
    def description(self) -> str: return self.inner.description() + " + extra sugar"


class ExtraShot(BeverageDecorator):
    def cost(self) -> int: return self.inner.cost() + 30
    def needs(self) -> Dict[Ingredient, int]:
        n = self.inner.needs()
        n[Ingredient.BEANS] = n.get(Ingredient.BEANS, 0) + 9
        return n
    def description(self) -> str: return self.inner.description() + " + extra shot"

class IngredientInventory:
    def __init__(self):
        self._stock: Dict[Ingredient, int] = {}
        self._lock = threading.Lock()

    def try_reserve(self, needs: Dict[Ingredient, int]) -> bool:
        with self._lock:
            for ing, units in needs.items():
                if self._stock.get(ing, 0) < units:
                    return False
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) - units
            return True

    def release(self, needs: Dict[Ingredient, int]) -> None:
        with self._lock:
            for ing, units in needs.items():
                self._stock[ing] = self._stock.get(ing, 0) + units

    def refill(self, i: Ingredient, units: int) -> None:
        with self._lock:
            self._stock[i] = self._stock.get(i, 0) + units

    def level(self, i: Ingredient) -> int:
        with self._lock:
            return self._stock.get(i, 0)


class InvalidAmountException(Exception):
    def __init__(self, a: int): super().__init__(f"invalid amount {a}")


class InsufficientBalanceException(Exception):
    def __init__(self, price: int, balance: int): super().__init__(f"need {price}, have {balance}")


class IngredientUnavailableException(Exception):
    def __init__(self, needs): super().__init__(f"cannot supply {show(needs)}")


class BrewFailureException(Exception): pass


class IdleState(MachineState):
    def insert_money(self, m, amount):
        if amount <= 0:
            raise InvalidAmountException(amount)
        m.add_balance(amount)
        m.set_state(HasMoneyState())

    def select_drink(self, m, drink_type, addons): raise RuntimeError("Insert money first")
    def dispense(self, m): raise RuntimeError("Nothing to dispense")
    def refund(self, m): raise RuntimeError("No money to refund")


class HasMoneyState(MachineState):
    def insert_money(self, m, amount): m.add_balance(amount)

    def select_drink(self, m, drink_type, addons):
        b = BaseBeverage(drink_type, m.get_book().recipe_for(drink_type))
        for a in addons:
            b = self._decorate(b, a)
        if m.get_balance() < b.cost():
            raise InsufficientBalanceException(b.cost(), m.get_balance())
        needs = b.needs()
        if not m.get_inventory().try_reserve(needs):        # atomic, all or nothing
            raise IngredientUnavailableException(needs)
        m.set_pending(b, needs)
        m.set_state(BrewingState())
        m.dispense()

    def _decorate(self, b, a):
        if a == AddOn.EXTRA_MILK: return ExtraMilk(b)
        if a == AddOn.EXTRA_SUGAR: return ExtraSugar(b)
        if a == AddOn.EXTRA_SHOT: return ExtraShot(b)
        raise ValueError(a)

    def dispense(self, m): raise RuntimeError("Select a drink first")

    def refund(self, m):
        m.refund_balance()
        m.set_state(IdleState())


class BrewingState(MachineState):
    def insert_money(self, m, amount): raise RuntimeError("Brewing")
    def select_drink(self, m, drink_type, addons): raise RuntimeError("Brewing")
    def refund(self, m): raise RuntimeError("Brewing")

    def dispense(self, m):
        try:
            m.brew_hardware()                             # pour the cup
            m.give_change(m.get_balance() - m.get_pending_cost())
        except BrewFailureException:
            m.get_inventory().release(m.get_pending_needs())   # compensation
            m.refund_balance()
        finally:
            m.reset()
            m.set_state(IdleState())

class CoffeeMachine:
    def __init__(self):
        self._state: MachineState = IdleState()
        self._inventory = IngredientInventory()
        self._book = RecipeBook()
        self._balance = 0
        self._pending: Optional[Beverage] = None
        self._pending_needs: Optional[Dict[Ingredient, int]] = None

    # customer facing, delegated to the state
    def insert_money(self, amt: int) -> None: self._state.insert_money(self, amt)
    def select_drink(self, t: DrinkType, a: List[AddOn]) -> None: self._state.select_drink(self, t, a)
    def dispense(self) -> None: self._state.dispense(self)
    def refund(self) -> None: self._state.refund(self)

    # operator facing
    def refill(self, i: Ingredient, units: int) -> None: self._inventory.refill(i, units)

    # callbacks for states
    def set_state(self, s: MachineState) -> None: self._state = s
    def add_balance(self, a: int) -> None: self._balance += a
    def get_balance(self) -> int: return self._balance
    def get_inventory(self) -> IngredientInventory: return self._inventory
    def get_book(self) -> RecipeBook: return self._book
    def set_pending(self, b: Beverage, needs: Dict[Ingredient, int]) -> None:
        self._pending = b
        self._pending_needs = needs
    def get_pending_cost(self) -> int: return self._pending.cost()
    def get_pending_needs(self) -> Dict[Ingredient, int]: return self._pending_needs
    def brew_hardware(self) -> None: print(f"Brewing: {self._pending.description()}")
    def give_change(self, c: int) -> None:
        if c > 0: print(f"Change: {c}")
    def refund_balance(self) -> None:
        print(f"Refund: {self._balance}")
        self._balance = 0
    def reset(self) -> None:
        self._balance = 0
        self._pending = None
        self._pending_needs = None

def main():
    m = CoffeeMachine()
    m.get_book().add(DrinkType.CAPPUCCINO,
                      Recipe({Ingredient.WATER: 100, Ingredient.MILK: 60, Ingredient.BEANS: 18}, 120))
    m.refill(Ingredient.WATER, 2000)
    m.refill(Ingredient.MILK, 500)
    m.refill(Ingredient.BEANS, 300)
    m.refill(Ingredient.SUGAR, 200)

    m.insert_money(200)                                        # Idle -> HasMoney
    m.select_drink(DrinkType.CAPPUCCINO, [AddOn.EXTRA_MILK])
    # Brewing: CAPPUCCINO + extra milk, Change: 60, back to Idle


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
        CoffeeMachine m = new CoffeeMachine();
        m.GetBook().Add(DrinkType.CAPPUCCINO, new Recipe(new Dictionary<Ingredient, int>
        {
            { Ingredient.WATER, 100 }, { Ingredient.MILK, 60 }, { Ingredient.BEANS, 18 }
        }, 120));
        m.Refill(Ingredient.WATER, 2000);
        m.Refill(Ingredient.MILK, 500);
        m.Refill(Ingredient.BEANS, 300);
        m.Refill(Ingredient.SUGAR, 200);

        m.InsertMoney(200);
        m.SelectDrink(DrinkType.CAPPUCCINO, new List<AddOn> { AddOn.EXTRA_MILK });
    }
}

class CoffeeMachine
{
    private MachineState state = new IdleState();
    private readonly IngredientInventory inventory = new IngredientInventory();
    private readonly RecipeBook book = new RecipeBook();
    private long balance;
    private Beverage pending;
    private Dictionary<Ingredient, int> pendingNeeds;

    public void InsertMoney(long amt) { state.InsertMoney(this, amt); }
    public void SelectDrink(DrinkType t, List<AddOn> a) { state.SelectDrink(this, t, a); }
    public void Dispense() { state.Dispense(this); }
    public void Refund() { state.Refund(this); }

    public void Refill(Ingredient i, int units) { inventory.Refill(i, units); }

    internal void SetState(MachineState s) { state = s; }
    internal void AddBalance(long a) { balance += a; }
    internal long GetBalance() { return balance; }
    internal IngredientInventory GetInventory() { return inventory; }
    internal RecipeBook GetBook() { return book; }
    internal void SetPending(Beverage b, Dictionary<Ingredient, int> needs) { pending = b; pendingNeeds = needs; }
    internal long GetPendingCost() { return pending.Cost(); }
    internal Dictionary<Ingredient, int> GetPendingNeeds() { return pendingNeeds; }
    internal void BrewHardware() { Console.WriteLine("Brewing: " + pending.Description()); }
    internal void GiveChange(long c) { if (c > 0) Console.WriteLine("Change: " + c); }
    internal void RefundBalance() { Console.WriteLine("Refund: " + balance); balance = 0; }
    internal void Reset() { balance = 0; pending = null; pendingNeeds = null; }
}

class IngredientInventory
{
    private readonly Dictionary<Ingredient, int> stock = new Dictionary<Ingredient, int>();
    private readonly object sync = new object();

    public bool TryReserve(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                if (Get(e.Key) < e.Value) return false;
            }
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Get(e.Key) - e.Value;
            }
            return true;
        }
    }

    public void Release(Dictionary<Ingredient, int> needs)
    {
        lock (sync)
        {
            foreach (KeyValuePair<Ingredient, int> e in needs)
            {
                stock[e.Key] = Get(e.Key) + e.Value;
            }
        }
    }

    public void Refill(Ingredient i, int units)
    {
        lock (sync)
        {
            stock[i] = Get(i) + units;
        }
    }

    public int Level(Ingredient i)
    {
        lock (sync)
        {
            return Get(i);
        }
    }

    private int Get(Ingredient i)
    {
        int units;
        return stock.TryGetValue(i, out units) ? units : 0;
    }
}

class IdleState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long amount)
    {
        if (amount <= 0) throw new InvalidAmountException(amount);
        m.AddBalance(amount);
        m.SetState(new HasMoneyState());
    }

    public void SelectDrink(CoffeeMachine m, DrinkType t, List<AddOn> a)
    {
        throw new InvalidOperationException("Insert money first");
    }

    public void Dispense(CoffeeMachine m) { throw new InvalidOperationException("Nothing to dispense"); }
    public void Refund(CoffeeMachine m) { throw new InvalidOperationException("No money to refund"); }
}

class HasMoneyState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long amount) { m.AddBalance(amount); }

    public void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons)
    {
        Beverage b = new BaseBeverage(type, m.GetBook().RecipeFor(type));
        foreach (AddOn a in addons) b = Decorate(b, a);
        if (m.GetBalance() < b.Cost())
            throw new InsufficientBalanceException(b.Cost(), m.GetBalance());
        Dictionary<Ingredient, int> needs = b.Needs();
        if (!m.GetInventory().TryReserve(needs))
            throw new IngredientUnavailableException(needs);
        m.SetPending(b, needs);
        m.SetState(new BrewingState());
        m.Dispense();
    }

    private Beverage Decorate(Beverage b, AddOn a)
    {
        switch (a)
        {
            case AddOn.EXTRA_MILK: return new ExtraMilk(b);
            case AddOn.EXTRA_SUGAR: return new ExtraSugar(b);
            case AddOn.EXTRA_SHOT: return new ExtraShot(b);
            default: throw new ArgumentException(a.ToString());
        }
    }

    public void Dispense(CoffeeMachine m) { throw new InvalidOperationException("Select a drink first"); }

    public void Refund(CoffeeMachine m)
    {
        m.RefundBalance();
        m.SetState(new IdleState());
    }
}

class BrewingState : MachineState
{
    public void InsertMoney(CoffeeMachine m, long a) { throw new InvalidOperationException("Brewing"); }
    public void SelectDrink(CoffeeMachine m, DrinkType t, List<AddOn> ad) { throw new InvalidOperationException("Brewing"); }
    public void Refund(CoffeeMachine m) { throw new InvalidOperationException("Brewing"); }

    public void Dispense(CoffeeMachine m)
    {
        try
        {
            m.BrewHardware();
            m.GiveChange(m.GetBalance() - m.GetPendingCost());
        }
        catch (BrewFailureException)
        {
            m.GetInventory().Release(m.GetPendingNeeds());
            m.RefundBalance();
        }
        finally
        {
            m.Reset();
            m.SetState(new IdleState());
        }
    }
}

enum Ingredient { WATER, MILK, BEANS, SUGAR }
enum DrinkType { ESPRESSO, CAPPUCCINO, LATTE, BLACK_COFFEE }
enum AddOn { EXTRA_MILK, EXTRA_SUGAR, EXTRA_SHOT }

sealed class Recipe
{
    private readonly Dictionary<Ingredient, int> needs;
    private readonly long price;

    public Recipe(Dictionary<Ingredient, int> needs, long price)
    {
        this.needs = new Dictionary<Ingredient, int>(needs);
        this.price = price;
    }

    public Dictionary<Ingredient, int> GetNeeds() { return new Dictionary<Ingredient, int>(needs); }
    public long GetPrice() { return price; }
}

class RecipeBook
{
    private readonly Dictionary<DrinkType, Recipe> book = new Dictionary<DrinkType, Recipe>();

    public void Add(DrinkType type, Recipe r) { book[type] = r; }

    public Recipe RecipeFor(DrinkType type)
    {
        Recipe r;
        if (!book.TryGetValue(type, out r)) throw new UnknownDrinkException(type);
        return r;
    }
}

static class NeedsText
{
    public static string Show(Dictionary<Ingredient, int> needs)
    {
        List<string> parts = new List<string>();
        foreach (Ingredient i in Enum.GetValues(typeof(Ingredient)))
        {
            if (needs.ContainsKey(i)) parts.Add(i + "=" + needs[i]);
        }
        return "{" + string.Join(", ", parts) + "}";
    }
}

class UnknownDrinkException : Exception
{
    public UnknownDrinkException(DrinkType type) : base("unknown drink " + type) { }
}

class InvalidAmountException : Exception
{
    public InvalidAmountException(long amount) : base("invalid amount " + amount) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(long cost, long balance) : base("need " + cost + ", have " + balance) { }
}

class IngredientUnavailableException : Exception
{
    public IngredientUnavailableException(Dictionary<Ingredient, int> needs) : base("cannot supply " + NeedsText.Show(needs)) { }
}

class BrewFailureException : Exception
{
    public BrewFailureException(string reason) : base(reason) { }
}

interface MachineState
{
    void InsertMoney(CoffeeMachine m, long amount);
    void SelectDrink(CoffeeMachine m, DrinkType type, List<AddOn> addons);
    void Dispense(CoffeeMachine m);
    void Refund(CoffeeMachine m);
}

interface Beverage
{
    long Cost();
    Dictionary<Ingredient, int> Needs();
    string Description();
}

class BaseBeverage : Beverage
{
    private readonly DrinkType type;
    private readonly Recipe recipe;

    public BaseBeverage(DrinkType type, Recipe recipe)
    {
        this.type = type;
        this.recipe = recipe;
    }

    public long Cost() { return recipe.GetPrice(); }
    public Dictionary<Ingredient, int> Needs() { return recipe.GetNeeds(); }
    public string Description() { return type.ToString(); }
}

abstract class BeverageDecorator : Beverage
{
    protected readonly Beverage inner;

    protected BeverageDecorator(Beverage inner) { this.inner = inner; }

    public abstract long Cost();
    public abstract Dictionary<Ingredient, int> Needs();
    public abstract string Description();

    protected static Dictionary<Ingredient, int> Plus(Dictionary<Ingredient, int> n, Ingredient i, int units)
    {
        int current;
        n.TryGetValue(i, out current);
        n[i] = current + units;
        return n;
    }
}

class ExtraMilk : BeverageDecorator
{
    public ExtraMilk(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 20; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.MILK, 30); }
    public override string Description() { return inner.Description() + " + extra milk"; }
}

class ExtraSugar : BeverageDecorator
{
    public ExtraSugar(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 10; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.SUGAR, 5); }
    public override string Description() { return inner.Description() + " + extra sugar"; }
}

class ExtraShot : BeverageDecorator
{
    public ExtraShot(Beverage inner) : base(inner) { }
    public override long Cost() { return inner.Cost() + 30; }
    public override Dictionary<Ingredient, int> Needs() { return Plus(inner.Needs(), Ingredient.BEANS, 9); }
    public override string Description() { return inner.Description() + " + extra shot"; }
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

type Ingredient int

const (
	Water Ingredient = iota
	Milk
	Beans
	Sugar
)

var ingredients = []Ingredient{Water, Milk, Beans, Sugar}

func (i Ingredient) String() string {
	return [...]string{"WATER", "MILK", "BEANS", "SUGAR"}[i]
}

type DrinkType int

const (
	Espresso DrinkType = iota
	Cappuccino
	Latte
	BlackCoffee
)

func (t DrinkType) String() string {
	return [...]string{"ESPRESSO", "CAPPUCCINO", "LATTE", "BLACK_COFFEE"}[t]
}

type AddOn int

const (
	ExtraMilkAddOn AddOn = iota
	ExtraSugarAddOn
	ExtraShotAddOn
)

func (a AddOn) String() string {
	return [...]string{"EXTRA_MILK", "EXTRA_SUGAR", "EXTRA_SHOT"}[a]
}

func show(needs map[Ingredient]int) string {
	parts := []string{}
	for _, i := range ingredients {
		if u, ok := needs[i]; ok {
			parts = append(parts, fmt.Sprintf("%s=%d", i, u))
		}
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func copyNeeds(needs map[Ingredient]int) map[Ingredient]int {
	copied := map[Ingredient]int{}
	for i, u := range needs {
		copied[i] = u
	}
	return copied
}

type UnknownDrinkError struct{ Type DrinkType }

func (e *UnknownDrinkError) Error() string { return "unknown drink " + e.Type.String() }

type InvalidAmountError struct{ Amount int64 }

func (e *InvalidAmountError) Error() string { return fmt.Sprintf("invalid amount %d", e.Amount) }

type InsufficientBalanceError struct{ Cost, Balance int64 }

func (e *InsufficientBalanceError) Error() string {
	return fmt.Sprintf("need %d, have %d", e.Cost, e.Balance)
}

type IngredientUnavailableError struct{ Needs map[Ingredient]int }

func (e *IngredientUnavailableError) Error() string { return "cannot supply " + show(e.Needs) }

type BrewFailureError struct{ Reason string }

func (e *BrewFailureError) Error() string { return e.Reason }

type Recipe struct {
	needs map[Ingredient]int
	price int64
}

func NewRecipe(needs map[Ingredient]int, price int64) *Recipe {
	return &Recipe{needs: copyNeeds(needs), price: price}
}

func (r *Recipe) GetNeeds() map[Ingredient]int { return copyNeeds(r.needs) }
func (r *Recipe) GetPrice() int64              { return r.price }

type RecipeBook struct {
	book map[DrinkType]*Recipe
}

func NewRecipeBook() *RecipeBook {
	return &RecipeBook{book: map[DrinkType]*Recipe{}}
}

func (b *RecipeBook) Add(drinkType DrinkType, r *Recipe) { b.book[drinkType] = r }

func (b *RecipeBook) RecipeFor(drinkType DrinkType) (*Recipe, error) {
	r, ok := b.book[drinkType]
	if !ok {
		return nil, &UnknownDrinkError{Type: drinkType}
	}
	return r, nil
}

type MachineState interface {
	InsertMoney(m *CoffeeMachine, amount int64) error
	SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn) error
	Dispense(m *CoffeeMachine) error
	Refund(m *CoffeeMachine) error
}

type Beverage interface {
	Cost() int64
	Needs() map[Ingredient]int
	Description() string
}

type BaseBeverage struct {
	drinkType DrinkType
	recipe    *Recipe
}

func NewBaseBeverage(drinkType DrinkType, recipe *Recipe) *BaseBeverage {
	return &BaseBeverage{drinkType: drinkType, recipe: recipe}
}

func (b *BaseBeverage) Cost() int64               { return b.recipe.GetPrice() }
func (b *BaseBeverage) Needs() map[Ingredient]int { return b.recipe.GetNeeds() }
func (b *BaseBeverage) Description() string       { return b.drinkType.String() }

type BeverageDecorator struct {
	inner Beverage
}

type ExtraMilk struct{ BeverageDecorator }

func NewExtraMilk(inner Beverage) *ExtraMilk { return &ExtraMilk{BeverageDecorator{inner}} }

func (d *ExtraMilk) Cost() int64 { return d.inner.Cost() + 20 }
func (d *ExtraMilk) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Milk] += 30
	return n
}
func (d *ExtraMilk) Description() string { return d.inner.Description() + " + extra milk" }

type ExtraSugar struct{ BeverageDecorator }

func NewExtraSugar(inner Beverage) *ExtraSugar { return &ExtraSugar{BeverageDecorator{inner}} }

func (d *ExtraSugar) Cost() int64 { return d.inner.Cost() + 10 }
func (d *ExtraSugar) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Sugar] += 5
	return n
}
func (d *ExtraSugar) Description() string { return d.inner.Description() + " + extra sugar" }

type ExtraShot struct{ BeverageDecorator }

func NewExtraShot(inner Beverage) *ExtraShot { return &ExtraShot{BeverageDecorator{inner}} }

func (d *ExtraShot) Cost() int64 { return d.inner.Cost() + 30 }
func (d *ExtraShot) Needs() map[Ingredient]int {
	n := d.inner.Needs()
	n[Beans] += 9
	return n
}
func (d *ExtraShot) Description() string { return d.inner.Description() + " + extra shot" }

type CoffeeMachine struct {
	state        MachineState
	inventory    *IngredientInventory
	book         *RecipeBook
	balance      int64
	pending      Beverage
	pendingNeeds map[Ingredient]int
}

func NewCoffeeMachine() *CoffeeMachine {
	return &CoffeeMachine{state: IdleState{}, inventory: NewIngredientInventory(), book: NewRecipeBook()}
}

func (m *CoffeeMachine) InsertMoney(amt int64) error { return m.state.InsertMoney(m, amt) }
func (m *CoffeeMachine) SelectDrink(t DrinkType, a []AddOn) error {
	return m.state.SelectDrink(m, t, a)
}
func (m *CoffeeMachine) Dispense() error { return m.state.Dispense(m) }
func (m *CoffeeMachine) Refund() error   { return m.state.Refund(m) }

func (m *CoffeeMachine) Refill(i Ingredient, units int) { m.inventory.Refill(i, units) }

func (m *CoffeeMachine) SetState(s MachineState)             { m.state = s }
func (m *CoffeeMachine) AddBalance(a int64)                  { m.balance += a }
func (m *CoffeeMachine) GetBalance() int64                   { return m.balance }
func (m *CoffeeMachine) GetInventory() *IngredientInventory  { return m.inventory }
func (m *CoffeeMachine) GetBook() *RecipeBook                { return m.book }
func (m *CoffeeMachine) GetPendingCost() int64               { return m.pending.Cost() }
func (m *CoffeeMachine) GetPendingNeeds() map[Ingredient]int { return m.pendingNeeds }

func (m *CoffeeMachine) SetPending(b Beverage, needs map[Ingredient]int) {
	m.pending = b
	m.pendingNeeds = needs
}

func (m *CoffeeMachine) BrewHardware() error {
	fmt.Println("Brewing: " + m.pending.Description())
	return nil
}

func (m *CoffeeMachine) GiveChange(c int64) {
	if c > 0 {
		fmt.Printf("Change: %d\n", c)
	}
}

func (m *CoffeeMachine) RefundBalance() {
	fmt.Printf("Refund: %d\n", m.balance)
	m.balance = 0
}

func (m *CoffeeMachine) Reset() {
	m.balance = 0
	m.pending = nil
	m.pendingNeeds = nil
}

type IngredientInventory struct {
	mu    sync.Mutex
	stock map[Ingredient]int
}

func NewIngredientInventory() *IngredientInventory {
	return &IngredientInventory{stock: map[Ingredient]int{}}
}

func (inv *IngredientInventory) TryReserve(needs map[Ingredient]int) bool {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		if inv.stock[ing] < units {
			return false
		}
	}
	for ing, units := range needs {
		inv.stock[ing] -= units
	}
	return true
}

func (inv *IngredientInventory) Release(needs map[Ingredient]int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	for ing, units := range needs {
		inv.stock[ing] += units
	}
}

func (inv *IngredientInventory) Refill(i Ingredient, units int) {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	inv.stock[i] += units
}

func (inv *IngredientInventory) Level(i Ingredient) int {
	inv.mu.Lock()
	defer inv.mu.Unlock()
	return inv.stock[i]
}

type IdleState struct{}

func (IdleState) InsertMoney(m *CoffeeMachine, amount int64) error {
	if amount <= 0 {
		return &InvalidAmountError{Amount: amount}
	}
	m.AddBalance(amount)
	m.SetState(HasMoneyState{})
	return nil
}

func (IdleState) SelectDrink(m *CoffeeMachine, t DrinkType, a []AddOn) error {
	return errors.New("Insert money first")
}

func (IdleState) Dispense(m *CoffeeMachine) error { return errors.New("Nothing to dispense") }
func (IdleState) Refund(m *CoffeeMachine) error   { return errors.New("No money to refund") }

type HasMoneyState struct{}

func (HasMoneyState) InsertMoney(m *CoffeeMachine, amount int64) error {
	m.AddBalance(amount)
	return nil
}

func (s HasMoneyState) SelectDrink(m *CoffeeMachine, drinkType DrinkType, addons []AddOn) error {
	recipe, err := m.GetBook().RecipeFor(drinkType)
	if err != nil {
		return err
	}
	var b Beverage = NewBaseBeverage(drinkType, recipe)
	for _, a := range addons {
		b, err = s.decorate(b, a)
		if err != nil {
			return err
		}
	}
	if m.GetBalance() < b.Cost() {
		return &InsufficientBalanceError{Cost: b.Cost(), Balance: m.GetBalance()}
	}
	needs := b.Needs()
	if !m.GetInventory().TryReserve(needs) {
		return &IngredientUnavailableError{Needs: needs}
	}
	m.SetPending(b, needs)
	m.SetState(BrewingState{})
	return m.Dispense()
}

func (HasMoneyState) decorate(b Beverage, a AddOn) (Beverage, error) {
	switch a {
	case ExtraMilkAddOn:
		return NewExtraMilk(b), nil
	case ExtraSugarAddOn:
		return NewExtraSugar(b), nil
	case ExtraShotAddOn:
		return NewExtraShot(b), nil
	}
	return nil, fmt.Errorf("unknown add-on %s", a)
}

func (HasMoneyState) Dispense(m *CoffeeMachine) error { return errors.New("Select a drink first") }

func (HasMoneyState) Refund(m *CoffeeMachine) error {
	m.RefundBalance()
	m.SetState(IdleState{})
	return nil
}

type BrewingState struct{}

func (BrewingState) InsertMoney(m *CoffeeMachine, a int64) error { return errors.New("Brewing") }
func (BrewingState) SelectDrink(m *CoffeeMachine, t DrinkType, ad []AddOn) error {
	return errors.New("Brewing")
}
func (BrewingState) Refund(m *CoffeeMachine) error { return errors.New("Brewing") }

func (BrewingState) Dispense(m *CoffeeMachine) error {
	defer func() {
		m.Reset()
		m.SetState(IdleState{})
	}()
	if err := m.BrewHardware(); err != nil {
		var failure *BrewFailureError
		if !errors.As(err, &failure) {
			return err
		}
		m.GetInventory().Release(m.GetPendingNeeds())
		m.RefundBalance()
		return nil
	}
	m.GiveChange(m.GetBalance() - m.GetPendingCost())
	return nil
}

func main() {
	m := NewCoffeeMachine()
	m.GetBook().Add(Cappuccino, NewRecipe(map[Ingredient]int{Water: 100, Milk: 60, Beans: 18}, 120))
	m.Refill(Water, 2000)
	m.Refill(Milk, 500)
	m.Refill(Beans, 300)
	m.Refill(Sugar, 200)

	if err := m.InsertMoney(200); err != nil {
		fmt.Println(err)
	}
	if err := m.SelectDrink(Cappuccino, []AddOn{ExtraMilkAddOn}); err != nil {
		fmt.Println(err)
	}
}

```

---

## 24. Folder Structure

**The layout mirrors the responsibilities.**

**java**

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            coffeemachine/
            ├── CoffeeMachine.java           // the context and facade
            ├── Demo.java                    // runnable entry point
            ├── model/
            │   ├── Ingredient.java  DrinkType.java  AddOn.java
            │   ├── Recipe.java              // immutable needs + price
            │   └── RecipeBook.java          // menu as data
            ├── beverage/
            │   ├── Beverage.java            // the interface
            │   ├── BaseBeverage.java
            │   ├── BeverageDecorator.java   // abstract wrapper
            │   └── ExtraMilk.java  ExtraSugar.java  ExtraShot.java
            ├── inventory/
            │   └── IngredientInventory.java // atomic reserve and release
            ├── state/
            │   ├── MachineState.java        // the interface
            │   └── IdleState.java  HasMoneyState.java  BrewingState.java
            ├── payment/
            │   └── PaymentStrategy.java  CashPayment.java  CardPayment.java
            └── exception/
                ├── UnknownDrinkException.java  InsufficientBalanceException.java
                ├── IngredientUnavailableException.java  ChangeUnavailableException.java
                └── BrewFailureException.java  InvalidAmountException.java
            """;
        System.out.print(tree);
    }
}

```

**python**

```python
TREE = """\
coffeemachine/
├── coffee_machine.py            # the context and facade
├── demo.py                      # runnable entry point
├── model/
│   ├── ingredient.py  drink_type.py  add_on.py
│   ├── recipe.py                # immutable needs + price
│   └── recipe_book.py           # menu as data
├── beverage/
│   ├── beverage.py              # the abstract base
│   ├── base_beverage.py
│   ├── beverage_decorator.py    # abstract wrapper
│   └── extras.py                # ExtraMilk, ExtraSugar, ExtraShot
├── inventory/
│   └── ingredient_inventory.py  # atomic reserve and release
├── state/
│   ├── machine_state.py         # the abstract base
│   └── idle_state.py  has_money_state.py  brewing_state.py
├── payment/
│   └── payment_strategy.py  cash_payment.py  card_payment.py
└── exception/
    └── errors.py                # UnknownDrinkError, InsufficientBalanceError,
                                 # IngredientUnavailableError, ChangeUnavailableError,
                                 # BrewFailureError, InvalidAmountError
"""


if __name__ == "__main__":
    print(TREE, end="")

```

**cpp**

```cpp
#include <iostream>

int main() {
    const char* tree = R"TREE(coffeemachine/
├── CoffeeMachine.h / CoffeeMachine.cpp   // the context and facade
├── main.cpp                     // runnable entry point
├── model/
│   ├── Ingredient.h  DrinkType.h  AddOn.h
│   ├── Recipe.h                 // immutable needs + price
│   └── RecipeBook.h             // menu as data
├── beverage/
│   ├── Beverage.h               // the interface
│   ├── BaseBeverage.h
│   ├── BeverageDecorator.h      // abstract wrapper
│   └── ExtraMilk.h  ExtraSugar.h  ExtraShot.h
├── inventory/
│   └── IngredientInventory.h    // atomic reserve and release
├── state/
│   ├── MachineState.h           // the interface
│   └── IdleState.h  HasMoneyState.h  BrewingState.h
├── payment/
│   └── PaymentStrategy.h  CashPayment.h  CardPayment.h
└── exception/
    ├── UnknownDrinkException.h  InsufficientBalanceException.h
    ├── IngredientUnavailableException.h  ChangeUnavailableException.h
    └── BrewFailureException.h  InvalidAmountException.h
)TREE";
    std::cout << tree;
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
        string tree = @"CoffeeMachine/
├── CoffeeMachine.cs             // the context and facade
├── Program.cs                   // runnable entry point
├── Model/
│   ├── Ingredient.cs  DrinkType.cs  AddOn.cs
│   ├── Recipe.cs                // immutable needs + price
│   └── RecipeBook.cs            // menu as data
├── Beverage/
│   ├── Beverage.cs              // the interface
│   ├── BaseBeverage.cs
│   ├── BeverageDecorator.cs     // abstract wrapper
│   └── ExtraMilk.cs  ExtraSugar.cs  ExtraShot.cs
├── Inventory/
│   └── IngredientInventory.cs   // atomic reserve and release
├── State/
│   ├── MachineState.cs          // the interface
│   └── IdleState.cs  HasMoneyState.cs  BrewingState.cs
├── Payment/
│   └── PaymentStrategy.cs  CashPayment.cs  CardPayment.cs
└── Exceptions/
    ├── UnknownDrinkException.cs  InsufficientBalanceException.cs
    ├── IngredientUnavailableException.cs  ChangeUnavailableException.cs
    └── BrewFailureException.cs  InvalidAmountException.cs
";
        Console.Write(tree);
    }
}

```

**go**

```go
package main

import "fmt"

const tree = `coffeemachine/
├── go.mod
├── main.go                      // runnable entry point
├── coffee_machine.go            // the context and facade
├── model.go                     // Ingredient, DrinkType, AddOn
├── recipe.go                    // Recipe and RecipeBook, menu as data
├── beverage.go                  // Beverage interface and BaseBeverage
├── decorators.go                // ExtraMilk, ExtraSugar, ExtraShot
├── inventory.go                 // atomic reserve and release
├── state.go                     // MachineState interface
├── states.go                    // IdleState, HasMoneyState, BrewingState
├── payment.go                   // PaymentStrategy, CashPayment, CardPayment
└── errors.go                    // UnknownDrinkError, InsufficientBalanceError,
                                 // IngredientUnavailableError, ChangeUnavailableError,
                                 // BrewFailureError, InvalidAmountError
`

func main() {
	fmt.Print(tree)
}

```

---

## 25. Interview Discussion Points

**Lead with the two twists, because they are what make this problem not just the snack machine again.**

1. Open by contrasting with the snack machine: **multi ingredient recipes and stackable add-ons** are the new problems
2. Name the three patterns with reasons: State for the session, Decorator for add-ons, Strategy for payment
3. Show the decorator stack computing cost and needs by recursion through the wrappers
4. Walk the two gates in selectDrink: decorated cost against balance, then the atomic reserve
5. Spell out tryReserve: check all, deduct all, one lock, and why per ingredient locks invite deadlock
6. Show release() as the compensating transaction for brew failures
7. Mention recipes as data: menu changes ship without code
8. Close with the outlets race: exactly one latte from 80ml of milk, provably

---

## 26. Trade-offs and Alternative Designs

**Each choice has a credible alternative worth naming.**

### 26.1 Decorator versus flags on the order

An add-on list on the order object with a pricing loop is simpler and fine for two add-ons. Decorator wins when add-ons carry their own logic, ingredient math here, and when stacking depth matters. Say the simple option exists, then justify the pattern with the ingredient needs.

### 26.2 One inventory lock versus per ingredient locks

Per ingredient locks allow more parallelism in theory, but reserving multiple ingredients in different orders risks deadlock, and the critical section is a four entry map walk. One lock is correct, simple, and fast enough by orders of magnitude.

### 26.3 Reserve at selection versus check at brew

Checking only at brew time risks the ingredient vanishing between promise and pour. Reserving at selection makes the promise binding, at the cost of needing release() on cancellation. Binding promises are worth the compensation code.

### 26.4 Recipes as data versus recipe classes

A class per drink lets each override behaviour, but drinks differ only in numbers, needs and price, so data rows in a book are cleaner and enable over the air menu updates. Reserve classes for drinks that genuinely behave differently.

### 26.5 Shared machine state versus per outlet sessions

This design gives each outlet its own session state and shares only the inventory, which matches the hardware. A single global session would serialise customers needlessly; fully independent inventories would misstate shared containers.

---

## 27. Production Considerations and Best Practices

**A production coffee machine is a small factory, and factories run on accounting and alerts.**

- **Consumption journal:** every pour logs its needs map, so physical stock can be audited against sales
- **Low level alerts:** observer thresholds per ingredient page the operator before, not after, sellout
- **Compensation logging:** every release() is logged with its cause, because refunds are where fraud hides
- **Sanitation cycles:** a Cleaning state on a schedule, blocking sales, mirrors real machines
- **Menu rollout:** recipe changes are versioned data pushes, testable on one machine before the fleet
- **Metrics:** drinks per hour, rejection reasons, and ingredient burn rates on dashboards
- **Testing:** property test tryReserve, stock never negative under concurrent storms, plus state transition tables
- **Hardware watchdog:** a brew that exceeds its time budget triggers the failure path automatically

> Reserve everything or nothing, wrap add-ons as decorators, and keep the menu as data. That is the coffee machine in one line.
