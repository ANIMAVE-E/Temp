# Template Method

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/template-method

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245812220-056ef28f.png

Have you ever made a cup of tea or coffee?

The process is always the same boil water, add the main ingredient, pour into a cup, add extras. The **sequence never changes**. But the details do. Tea uses tea leaves. Coffee uses coffee grounds. Tea gets lemon. Coffee gets milk.

This is exactly what the **Template Method Pattern** does.

It defines the **skeleton of an algorithm** in a base class the fixed sequence of steps. Subclasses fill in the details of specific steps without touching the overall structure.

Without **Template Method**:

**javascript**

```javascript
class TeaMaker {
    public void make() {
        boilWater();
        steepTeaLeaves();  // Tea specific
        pourInCup();
        addLemon();        // Tea specific
    }
}

class CoffeeMaker {
    public void make() {
        boilWater();
        brewCoffeeGrounds(); // Coffee specific
        pourInCup();
        addMilk();           // Coffee specific
    }
}
```

**python**

```python
class TeaMaker:
    def make(self):
        self._boil_water()
        self._steep_tea_leaves()  # Tea specific
        self._pour_in_cup()
        self._add_lemon()         # Tea specific

    def _boil_water(self):
        print("Boiling water")

    def _steep_tea_leaves(self):
        print("Steeping tea leaves")

    def _pour_in_cup(self):
        print("Pouring into cup")

    def _add_lemon(self):
        print("Adding lemon")


class CoffeeMaker:
    def make(self):
        self._boil_water()
        self._brew_coffee_grounds()  # Coffee specific
        self._pour_in_cup()
        self._add_milk()             # Coffee specific

    def _boil_water(self):
        print("Boiling water")

    def _brew_coffee_grounds(self):
        print("Brewing coffee grounds")

    def _pour_in_cup(self):
        print("Pouring into cup")

    def _add_milk(self):
        print("Adding milk")


if __name__ == "__main__":
    tea = TeaMaker()
    tea.make()

    coffee = CoffeeMaker()
    coffee.make()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TeaMaker tea = new TeaMaker();
        tea.make();

        CoffeeMaker coffee = new CoffeeMaker();
        coffee.make();
    }
}

class TeaMaker {
    public void make() {
        boilWater();
        steepTeaLeaves();  // Tea specific
        pourInCup();
        addLemon();        // Tea specific
    }

    private void boilWater() { System.out.println("Boiling water"); }
    private void steepTeaLeaves() { System.out.println("Steeping tea leaves"); }
    private void pourInCup() { System.out.println("Pouring into cup"); }
    private void addLemon() { System.out.println("Adding lemon"); }
}

class CoffeeMaker {
    public void make() {
        boilWater();
        brewCoffeeGrounds(); // Coffee specific
        pourInCup();
        addMilk();           // Coffee specific
    }

    private void boilWater() { System.out.println("Boiling water"); }
    private void brewCoffeeGrounds() { System.out.println("Brewing coffee grounds"); }
    private void pourInCup() { System.out.println("Pouring into cup"); }
    private void addMilk() { System.out.println("Adding milk"); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class TeaMaker {
    void boilWater() { cout << "Boiling water" << endl; }
    void steepTeaLeaves() { cout << "Steeping tea leaves" << endl; }
    void pourInCup() { cout << "Pouring into cup" << endl; }
    void addLemon() { cout << "Adding lemon" << endl; }
public:
    void make() {
        boilWater();
        steepTeaLeaves();  // Tea specific
        pourInCup();
        addLemon();        // Tea specific
    }
};

class CoffeeMaker {
    void boilWater() { cout << "Boiling water" << endl; }
    void brewCoffeeGrounds() { cout << "Brewing coffee grounds" << endl; }
    void pourInCup() { cout << "Pouring into cup" << endl; }
    void addMilk() { cout << "Adding milk" << endl; }
public:
    void make() {
        boilWater();
        brewCoffeeGrounds(); // Coffee specific
        pourInCup();
        addMilk();           // Coffee specific
    }
};

int main() {
    TeaMaker tea;
    tea.make();

    CoffeeMaker coffee;
    coffee.make();
    return 0;
}
```

**csharp**

```csharp
using System;

class TeaMaker
{
    public void Make()
    {
        BoilWater();
        SteepTeaLeaves();
        PourInCup();
        AddLemon();
    }

    private void BoilWater() { Console.WriteLine("Boiling water"); }
    private void SteepTeaLeaves() { Console.WriteLine("Steeping tea leaves"); }
    private void PourInCup() { Console.WriteLine("Pouring into cup"); }
    private void AddLemon() { Console.WriteLine("Adding lemon"); }
}

class CoffeeMaker
{
    public void Make()
    {
        BoilWater();
        BrewCoffeeGrounds();
        PourInCup();
        AddMilk();
    }

    private void BoilWater() { Console.WriteLine("Boiling water"); }
    private void BrewCoffeeGrounds() { Console.WriteLine("Brewing coffee grounds"); }
    private void PourInCup() { Console.WriteLine("Pouring into cup"); }
    private void AddMilk() { Console.WriteLine("Adding milk"); }
}

class Program
{
    static void Main(string[] args)
    {
        TeaMaker tea = new TeaMaker();
        tea.Make();

        CoffeeMaker coffee = new CoffeeMaker();
        coffee.Make();
    }
}

```

**go**

```go
package main

import "fmt"

type TeaMaker struct{}

func (t *TeaMaker) Make() {
	t.boilWater()
	t.steepTeaLeaves()
	t.pourInCup()
	t.addLemon()
}

func (t *TeaMaker) boilWater()      { fmt.Println("Boiling water") }
func (t *TeaMaker) steepTeaLeaves() { fmt.Println("Steeping tea leaves") }
func (t *TeaMaker) pourInCup()      { fmt.Println("Pouring into cup") }
func (t *TeaMaker) addLemon()       { fmt.Println("Adding lemon") }

type CoffeeMaker struct{}

func (c *CoffeeMaker) Make() {
	c.boilWater()
	c.brewCoffeeGrounds()
	c.pourInCup()
	c.addMilk()
}

func (c *CoffeeMaker) boilWater()         { fmt.Println("Boiling water") }
func (c *CoffeeMaker) brewCoffeeGrounds() { fmt.Println("Brewing coffee grounds") }
func (c *CoffeeMaker) pourInCup()         { fmt.Println("Pouring into cup") }
func (c *CoffeeMaker) addMilk()           { fmt.Println("Adding milk") }

func main() {
	tea := &TeaMaker{}
	tea.Make()

	coffee := &CoffeeMaker{}
	coffee.Make()
}

```

`boilWater()` and `pourInCup()` are duplicated everywhere. Add a third drink and you copy the same structure again.

With **Template Method**:

**javascript**

```javascript
abstract class HotDrinkMaker {
    // Template method - sequence is fixed
    public final void make() {
        boilWater();       // shared
        addIngredient();   // subclass fills in
        pourInCup();       // shared
        addExtras();       // subclass fills in
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class HotDrinkMaker(ABC):
    # Template method - sequence is fixed
    def make(self):
        self.boil_water()       # shared
        self.add_ingredient()   # subclass fills in
        self.pour_in_cup()      # shared
        self.add_extras()       # subclass fills in

    def boil_water(self):
        print("Boiling water")

    @abstractmethod
    def add_ingredient(self):
        pass

    def pour_in_cup(self):
        print("Pouring into cup")

    @abstractmethod
    def add_extras(self):
        pass


class TeaMaker(HotDrinkMaker):
    def add_ingredient(self):
        print("Steeping tea leaves")

    def add_extras(self):
        print("Adding lemon")


if __name__ == "__main__":
    tea = TeaMaker()
    tea.make()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        HotDrinkMaker tea = new TeaMaker();
        tea.make();
    }
}

abstract class HotDrinkMaker {
    // Template method - sequence is fixed
    public final void make() {
        boilWater();       // shared
        addIngredient();   // subclass fills in
        pourInCup();       // shared
        addExtras();       // subclass fills in
    }

    protected void boilWater() { System.out.println("Boiling water"); }

    protected abstract void addIngredient();

    protected void pourInCup() { System.out.println("Pouring into cup"); }

    protected abstract void addExtras();
}

class TeaMaker extends HotDrinkMaker {
    @Override
    protected void addIngredient() { System.out.println("Steeping tea leaves"); }

    @Override
    protected void addExtras() { System.out.println("Adding lemon"); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class HotDrinkMaker {
public:
    // Template method - sequence is fixed
    void make() {
        boilWater();       // shared
        addIngredient();   // subclass fills in
        pourInCup();       // shared
        addExtras();       // subclass fills in
    }

    virtual ~HotDrinkMaker() = default;

protected:
    virtual void boilWater() { cout << "Boiling water" << endl; }

    virtual void addIngredient() = 0;

    virtual void pourInCup() { cout << "Pouring into cup" << endl; }

    virtual void addExtras() = 0;
};

class TeaMaker : public HotDrinkMaker {
protected:
    void addIngredient() override { cout << "Steeping tea leaves" << endl; }
    void addExtras() override { cout << "Adding lemon" << endl; }
};

int main() {
    TeaMaker tea;
    tea.make();
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class HotDrinkMaker
{
    public void Make()
    {
        BoilWater();
        AddIngredient();
        PourInCup();
        AddExtras();
    }

    protected virtual void BoilWater() { Console.WriteLine("Boiling water"); }

    protected abstract void AddIngredient();

    protected virtual void PourInCup() { Console.WriteLine("Pouring into cup"); }

    protected abstract void AddExtras();
}

class TeaMaker : HotDrinkMaker
{
    protected override void AddIngredient() { Console.WriteLine("Steeping tea leaves"); }

    protected override void AddExtras() { Console.WriteLine("Adding lemon"); }
}

class Program
{
    static void Main(string[] args)
    {
        HotDrinkMaker tea = new TeaMaker();
        tea.Make();
    }
}

```

**go**

```go
package main

import "fmt"

type DrinkSteps interface {
	AddIngredient()
	AddExtras()
}

type HotDrinkMaker struct {
	steps DrinkSteps
}

func (h *HotDrinkMaker) Make() {
	h.BoilWater()
	h.steps.AddIngredient()
	h.PourInCup()
	h.steps.AddExtras()
}

func (h *HotDrinkMaker) BoilWater() { fmt.Println("Boiling water") }

func (h *HotDrinkMaker) PourInCup() { fmt.Println("Pouring into cup") }

type TeaMaker struct {
	HotDrinkMaker
}

func NewTeaMaker() *TeaMaker {
	t := &TeaMaker{}
	t.steps = t
	return t
}

func (t *TeaMaker) AddIngredient() { fmt.Println("Steeping tea leaves") }

func (t *TeaMaker) AddExtras() { fmt.Println("Adding lemon") }

func main() {
	tea := NewTeaMaker()
	tea.Make()
}

```

The sequence lives in one place. Subclasses only override what is different.

It is useful when:

- Multiple classes share the same sequence of steps.
- Only certain steps differ between implementations.
- You want to avoid duplicating the overall algorithm in every subclass.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Processing Online Orders

Let's say you are building an e-commerce platform that processes orders differently based on the delivery type **Standard**, **Express**, and **International**.

Each order follows the same high-level workflow:

1. **Validate Order** Check item availability and customer details
2. **Calculate Cost** Compute total price including delivery charges
3. **Process Payment** Charge the customer
4. **Package Items** Pack the order for shipment
5. **Ship Order** Dispatch using the appropriate carrier
6. **Send Confirmation** Notify the customer

The workflow is identical across all delivery types. Only the cost calculation and shipping step differ. But if you implement each processor independently, you end up duplicating all the shared logic every time.

#### Naive Approach

**javascript**

```javascript
class StandardOrderProcessor {
    public void process(String orderId) {
        System.out.println("Standard: Validating order " + orderId);
        // ... validation logic ...

        System.out.println("Standard: Calculating cost — base rate");
        // ... standard cost calculation ...

        System.out.println("Standard: Processing payment");
        // ... payment logic ...

        System.out.println("Standard: Packaging items");
        // ... packaging logic ...

        System.out.println("Standard: Shipping via postal service — 5 to 7 days");
        // ... standard shipping logic ...

        System.out.println("Standard: Sending confirmation email");
        // ... email logic ...
    }
}

class ExpressOrderProcessor {
    public void process(String orderId) {
        System.out.println("Express: Validating order " + orderId);
        // ... same validation logic copied ...

        System.out.println("Express: Calculating cost — base rate + express surcharge");
        // ... express cost calculation ...

        System.out.println("Express: Processing payment");
        // ... same payment logic copied ...

        System.out.println("Express: Packaging items");
        // ... same packaging logic copied ...

        System.out.println("Express: Shipping via express courier — same day");
        // ... express shipping logic ...

        System.out.println("Express: Sending confirmation email");
        // ... same email logic copied ...
    }
}

class InternationalOrderProcessor {
    public void process(String orderId) {
        System.out.println("International: Validating order " + orderId);
        // ... same validation logic copied again ...

        System.out.println("International: Calculating cost — base rate + customs + tax");
        // ... international cost calculation ...

        System.out.println("International: Processing payment");
        // ... same payment logic copied again ...

        System.out.println("International: Packaging items");
        // ... same packaging logic copied again ...

        System.out.println("International: Shipping via international freight");
        // ... international shipping logic ...

        System.out.println("International: Sending confirmation email");
        // ... same email logic copied again ...
    }
}
```

**python**

```python
class StandardOrderProcessor:
    def process(self, order_id):
        print(f"Standard: Validating order {order_id}")
        # ... validation logic ...

        print("Standard: Calculating cost - base rate")
        # ... standard cost calculation ...

        print("Standard: Processing payment")
        # ... payment logic ...

        print("Standard: Packaging items")
        # ... packaging logic ...

        print("Standard: Shipping via postal service - 5 to 7 days")
        # ... standard shipping logic ...

        print("Standard: Sending confirmation email")
        # ... email logic ...


class ExpressOrderProcessor:
    def process(self, order_id):
        print(f"Express: Validating order {order_id}")
        # ... same validation logic copied ...

        print("Express: Calculating cost - base rate + express surcharge")
        # ... express cost calculation ...

        print("Express: Processing payment")
        # ... same payment logic copied ...

        print("Express: Packaging items")
        # ... same packaging logic copied ...

        print("Express: Shipping via express courier - same day")
        # ... express shipping logic ...

        print("Express: Sending confirmation email")
        # ... same email logic copied ...


class InternationalOrderProcessor:
    def process(self, order_id):
        print(f"International: Validating order {order_id}")
        # ... same validation logic copied again ...

        print("International: Calculating cost - base rate + customs + tax")
        # ... international cost calculation ...

        print("International: Processing payment")
        # ... same payment logic copied again ...

        print("International: Packaging items")
        # ... same packaging logic copied again ...

        print("International: Shipping via international freight")
        # ... international shipping logic ...

        print("International: Sending confirmation email")
        # ... same email logic copied again ...


if __name__ == "__main__":
    StandardOrderProcessor().process("ORD-001")
    ExpressOrderProcessor().process("ORD-002")
    InternationalOrderProcessor().process("ORD-003")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new StandardOrderProcessor().process("ORD-001");
        new ExpressOrderProcessor().process("ORD-002");
        new InternationalOrderProcessor().process("ORD-003");
    }
}

class StandardOrderProcessor {
    public void process(String orderId) {
        System.out.println("Standard: Validating order " + orderId);
        // ... validation logic ...

        System.out.println("Standard: Calculating cost - base rate");
        // ... standard cost calculation ...

        System.out.println("Standard: Processing payment");
        // ... payment logic ...

        System.out.println("Standard: Packaging items");
        // ... packaging logic ...

        System.out.println("Standard: Shipping via postal service - 5 to 7 days");
        // ... standard shipping logic ...

        System.out.println("Standard: Sending confirmation email");
        // ... email logic ...
    }
}

class ExpressOrderProcessor {
    public void process(String orderId) {
        System.out.println("Express: Validating order " + orderId);
        // ... same validation logic copied ...

        System.out.println("Express: Calculating cost - base rate + express surcharge");
        // ... express cost calculation ...

        System.out.println("Express: Processing payment");
        // ... same payment logic copied ...

        System.out.println("Express: Packaging items");
        // ... same packaging logic copied ...

        System.out.println("Express: Shipping via express courier - same day");
        // ... express shipping logic ...

        System.out.println("Express: Sending confirmation email");
        // ... same email logic copied ...
    }
}

class InternationalOrderProcessor {
    public void process(String orderId) {
        System.out.println("International: Validating order " + orderId);
        // ... same validation logic copied again ...

        System.out.println("International: Calculating cost - base rate + customs + tax");
        // ... international cost calculation ...

        System.out.println("International: Processing payment");
        // ... same payment logic copied again ...

        System.out.println("International: Packaging items");
        // ... same packaging logic copied again ...

        System.out.println("International: Shipping via international freight");
        // ... international shipping logic ...

        System.out.println("International: Sending confirmation email");
        // ... same email logic copied again ...
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class StandardOrderProcessor {
public:
    void process(const string& orderId) {
        cout << "Standard: Validating order " << orderId << endl;
        // ... validation logic ...

        cout << "Standard: Calculating cost - base rate" << endl;
        // ... standard cost calculation ...

        cout << "Standard: Processing payment" << endl;
        // ... payment logic ...

        cout << "Standard: Packaging items" << endl;
        // ... packaging logic ...

        cout << "Standard: Shipping via postal service - 5 to 7 days" << endl;
        // ... standard shipping logic ...

        cout << "Standard: Sending confirmation email" << endl;
        // ... email logic ...
    }
};

class ExpressOrderProcessor {
public:
    void process(const string& orderId) {
        cout << "Express: Validating order " << orderId << endl;
        // ... same validation logic copied ...

        cout << "Express: Calculating cost - base rate + express surcharge" << endl;
        // ... express cost calculation ...

        cout << "Express: Processing payment" << endl;
        // ... same payment logic copied ...

        cout << "Express: Packaging items" << endl;
        // ... same packaging logic copied ...

        cout << "Express: Shipping via express courier - same day" << endl;
        // ... express shipping logic ...

        cout << "Express: Sending confirmation email" << endl;
        // ... same email logic copied ...
    }
};

class InternationalOrderProcessor {
public:
    void process(const string& orderId) {
        cout << "International: Validating order " << orderId << endl;
        // ... same validation logic copied again ...

        cout << "International: Calculating cost - base rate + customs + tax" << endl;
        // ... international cost calculation ...

        cout << "International: Processing payment" << endl;
        // ... same payment logic copied again ...

        cout << "International: Packaging items" << endl;
        // ... same packaging logic copied again ...

        cout << "International: Shipping via international freight" << endl;
        // ... international shipping logic ...

        cout << "International: Sending confirmation email" << endl;
        // ... same email logic copied again ...
    }
};

int main() {
    StandardOrderProcessor().process("ORD-001");
    ExpressOrderProcessor().process("ORD-002");
    InternationalOrderProcessor().process("ORD-003");
    return 0;
}
```

**csharp**

```csharp
using System;

class StandardOrderProcessor
{
    public void Process(string orderId)
    {
        Console.WriteLine("Standard: Validating order " + orderId);

        Console.WriteLine("Standard: Calculating cost - base rate");

        Console.WriteLine("Standard: Processing payment");

        Console.WriteLine("Standard: Packaging items");

        Console.WriteLine("Standard: Shipping via postal service - 5 to 7 days");

        Console.WriteLine("Standard: Sending confirmation email");
    }
}

class ExpressOrderProcessor
{
    public void Process(string orderId)
    {
        Console.WriteLine("Express: Validating order " + orderId);

        Console.WriteLine("Express: Calculating cost - base rate + express surcharge");

        Console.WriteLine("Express: Processing payment");

        Console.WriteLine("Express: Packaging items");

        Console.WriteLine("Express: Shipping via express courier - same day");

        Console.WriteLine("Express: Sending confirmation email");
    }
}

class InternationalOrderProcessor
{
    public void Process(string orderId)
    {
        Console.WriteLine("International: Validating order " + orderId);

        Console.WriteLine("International: Calculating cost - base rate + customs + tax");

        Console.WriteLine("International: Processing payment");

        Console.WriteLine("International: Packaging items");

        Console.WriteLine("International: Shipping via international freight");

        Console.WriteLine("International: Sending confirmation email");
    }
}

class Program
{
    static void Main(string[] args)
    {
        new StandardOrderProcessor().Process("ORD-001");
        new ExpressOrderProcessor().Process("ORD-002");
        new InternationalOrderProcessor().Process("ORD-003");
    }
}

```

**go**

```go
package main

import "fmt"

type StandardOrderProcessor struct{}

func (s *StandardOrderProcessor) Process(orderID string) {
	fmt.Println("Standard: Validating order " + orderID)

	fmt.Println("Standard: Calculating cost - base rate")

	fmt.Println("Standard: Processing payment")

	fmt.Println("Standard: Packaging items")

	fmt.Println("Standard: Shipping via postal service - 5 to 7 days")

	fmt.Println("Standard: Sending confirmation email")
}

type ExpressOrderProcessor struct{}

func (s *ExpressOrderProcessor) Process(orderID string) {
	fmt.Println("Express: Validating order " + orderID)

	fmt.Println("Express: Calculating cost - base rate + express surcharge")

	fmt.Println("Express: Processing payment")

	fmt.Println("Express: Packaging items")

	fmt.Println("Express: Shipping via express courier - same day")

	fmt.Println("Express: Sending confirmation email")
}

type InternationalOrderProcessor struct{}

func (s *InternationalOrderProcessor) Process(orderID string) {
	fmt.Println("International: Validating order " + orderID)

	fmt.Println("International: Calculating cost - base rate + customs + tax")

	fmt.Println("International: Processing payment")

	fmt.Println("International: Packaging items")

	fmt.Println("International: Shipping via international freight")

	fmt.Println("International: Sending confirmation email")
}

func main() {
	(&StandardOrderProcessor{}).Process("ORD-001")
	(&ExpressOrderProcessor{}).Process("ORD-002")
	(&InternationalOrderProcessor{}).Process("ORD-003")
}

```

---

#### What's Wrong With This Design?

**1. Code Duplication** Validation, payment, packaging, and confirmation are copied verbatim into every processor. Add a fourth delivery type and you copy the same boilerplate again. Every duplicated line is a future bug waiting to happen.

**2. Maintenance Overhead** Need to add fraud detection before payment? Or change how confirmation emails are sent? You must make the same change in every processor class. Miss one and that delivery type silently behaves differently.

**3. Inconsistent Behavior** Nothing stops a developer from accidentally skipping a step, reordering them, or adding a step in one processor but not another. The system drifts toward inconsistency over time.

**4. Poor Extensibility** Adding a new delivery type means copying an entire class and tweaking a few lines. It is completely unclear which parts are shared logic and which parts are specific to each delivery type.

---

#### What We Really Need

- Define the common order processing workflow **once** in a single base class.
- Allow subclasses to override only the format-specific steps cost calculation and shipping.
- Enforce a consistent step ordering so no processor can accidentally skip or reorder steps.
- Make adding a new delivery type as simple as creating one subclass with two method overrides.

This is exactly what the **Template Method Pattern** provides.

---

## 2. What is the Template Method Pattern?

The **Template Method Pattern** defines the skeleton of an algorithm in a base class and defers specific steps to subclasses. It keeps the overall structure of the process consistent while giving subclasses the flexibility to customize only the parts that differ.

Two characteristics define it:

**1. Algorithm skeleton in the base class** The base class contains a method the **template method** that defines the fixed sequence of steps. This method is marked `final` so subclasses cannot alter the order or skip steps.

**2. Subclasses override specific steps** The base class declares abstract methods for the steps that vary. Subclasses implement only those methods. They never control when those methods are called the template method handles that.

> **Note**
> 
> **Real-World Analogy**
> 
> Think of a car assembly line.
> 
> Every car sedan, SUV, or truck goes through the same assembly sequence: build the chassis, install the engine, fit the body, paint, install interiors, run quality checks.
> 
> The sequence never changes. But installing a truck engine is completely different from installing a sedan engine. Fitting an SUV body is different from fitting a sedan body. Each model fills in its own details but the assembly line always runs in the same order.
> 
> The Template Method Pattern works exactly the same way the base class owns the sequence, subclasses own the details.

**Class Diagram**

![image.png](../images/template-method/1778245812393-32ba2b4a.png)

#### 

#### The Key Participants

**Abstract Class `OrderProcessor`** Contains the template method `processOrder()` marked `final` the fixed sequence no subclass can reorder or skip. Declares abstract methods for steps that vary across delivery types `calculateCost()` and `shipOrder()`. Provides concrete implementations for shared steps `validateOrder()`, `processPayment()`, `packageItems()`, `sendConfirmation()`. Also provides hook methods like `addInsurance()` that subclasses can optionally override.

**Concrete Classes `StandardOrderProcessor`, `ExpressOrderProcessor`, `InternationalOrderProcessor`** Each extends `OrderProcessor`and provides its own implementation of only the abstract steps. Optionally overrides hook methods for extra behavior. Never touches the sequence that belongs to the base class.

**Template Method `processOrder()`** The `final` method in `OrderProcessor` that orchestrates the entire sequence. Mixes concrete steps owned by the base class with abstract steps filled in by subclasses and hook steps optionally customized.

**Hooks `addInsurance()`** A concrete method in the base class with an empty default implementation. Standard orders skip it. Express and International orders override it to add insurance. Provides an extension point without forcing every subclass to implement it.

> **Note**
> 
> **Key Design Decision**
> 
> We use an **abstract class** rather than an interface because the base class needs to provide a concrete template method with real logic the step ordering. An interface cannot contain a method that calls other methods in a fixed sequence while enforcing that sequence.
> 
> This is one of the few patterns where **inheritance is the right tool** not composition.

---

## 3. How It Works

The Template Method workflow follows a clear delegation sequence:

---

**Sequence Diagram**

![image.png](../images/template-method/1778245812664-69787162.png)

**Step 1** The client creates an instance of a concrete class `StandardOrderProcessor`, `ExpressOrderProcessor`, or `InternationalOrderProcessor`.

**Step 2** The client calls the template method `processOrder()` on the concrete instance.

**Step 3** The template method, defined in the abstract base class `OrderProcessor`, begins executing. It calls all steps in the fixed order defined by the skeleton.

**Step 4** For shared steps `validateOrder()`, `processPayment()`, `packageItems()`, `sendConfirmation()` the base class implementation runs directly.

**Step 5** For abstract steps `calculateCost()` and `shipOrder()` the call is dispatched to the concrete subclass's own implementation.

**Step 6** For hook steps `addInsurance()`  the base class empty default runs unless the subclass has overridden it. `ExpressOrderProcessor` and `InternationalOrderProcessor` override it. `StandardOrderProcessor` does not.

**Step 7** The template method completes. The client gets a consistent result regardless of which processor was used.

---

## 4. Implementing Template Method

Let's refactor the order processing system using the Template Method Pattern. The goal is to extract the common workflow into a single base class and let each delivery type override only the steps that differ.

---

#### Step 1: Create the Abstract Base Class

**javascript**

```javascript
abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class _DemoProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] Calculating cost...")

    def ship_order(self, order_id):
        print(f"[{order_id}] Shipping order...")


if __name__ == "__main__":
    processor = _DemoProcessor()
    processor.process_order("ORD-000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor processor = new OrderProcessor() {
            @Override
            protected void calculateCost(String orderId) {
                System.out.println("[" + orderId + "] Calculating cost...");
            }

            @Override
            protected void shipOrder(String orderId) {
                System.out.println("[" + orderId + "] Shipping order...");
            }
        };
        processor.processOrder("ORD-000");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class DemoProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] Calculating cost..." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] Shipping order..." << endl;
    }
};

int main() {
    DemoProcessor processor;
    processor.processOrder("ORD-000");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class DemoProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Calculating cost...");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Shipping order...");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor processor = new DemoProcessor();
        processor.ProcessOrder("ORD-000");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type DemoProcessor struct {
	OrderProcessor
}

func NewDemoProcessor() *DemoProcessor {
	p := &DemoProcessor{}
	p.steps = p
	return p
}

func (p *DemoProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] Calculating cost...\n", orderID)
}

func (p *DemoProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] Shipping order...\n", orderID)
}

func main() {
	processor := NewDemoProcessor()
	processor.ProcessOrder("ORD-000")
}

```

#### Step 2: Implement Concrete Processors

**StandardOrderProcessor**

Implements the two abstract steps. Does not override the hook standard orders have no insurance.

**javascript**

```javascript
class StandardOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Standard: base rate applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Standard: shipped via postal service. ETA 5-7 days.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class StandardOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] Standard: base rate applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] Standard: shipped via postal service. ETA 5-7 days.")


if __name__ == "__main__":
    standard = StandardOrderProcessor()
    standard.process_order("ORD-001")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor standard = new StandardOrderProcessor();
        standard.processOrder("ORD-001");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

class StandardOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Standard: base rate applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Standard: shipped via postal service. ETA 5-7 days.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class StandardOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] Standard: base rate applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] Standard: shipped via postal service. ETA 5-7 days." << endl;
    }
};

int main() {
    StandardOrderProcessor standard;
    standard.processOrder("ORD-001");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class StandardOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Standard: base rate applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Standard: shipped via postal service. ETA 5-7 days.");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor standard = new StandardOrderProcessor();
        standard.ProcessOrder("ORD-001");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type StandardOrderProcessor struct {
	OrderProcessor
}

func NewStandardOrderProcessor() *StandardOrderProcessor {
	p := &StandardOrderProcessor{}
	p.steps = p
	return p
}

func (p *StandardOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] Standard: base rate applied.\n", orderID)
}

func (p *StandardOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] Standard: shipped via postal service. ETA 5-7 days.\n", orderID)
}

func main() {
	standard := NewStandardOrderProcessor()
	standard.ProcessOrder("ORD-001")
}

```

**ExpressOrderProcessor**

Implements abstract steps with express-specific logic. Overrides the hook to add insurance.

**javascript**

```javascript
class ExpressOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Express: base rate + express surcharge applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Express: shipped via express courier. ETA same day.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] Express: shipment insurance added.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class ExpressOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] Express: base rate + express surcharge applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] Express: shipped via express courier. ETA same day.")

    def add_insurance(self, order_id):
        print(f"[{order_id}] Express: shipment insurance added.")


if __name__ == "__main__":
    express = ExpressOrderProcessor()
    express.process_order("ORD-002")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor express = new ExpressOrderProcessor();
        express.processOrder("ORD-002");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

class ExpressOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Express: base rate + express surcharge applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Express: shipped via express courier. ETA same day.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] Express: shipment insurance added.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class ExpressOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] Express: base rate + express surcharge applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] Express: shipped via express courier. ETA same day." << endl;
    }

    void addInsurance(const string& orderId) override {
        cout << "[" << orderId << "] Express: shipment insurance added." << endl;
    }
};

int main() {
    ExpressOrderProcessor express;
    express.processOrder("ORD-002");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class ExpressOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: base rate + express surcharge applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: shipped via express courier. ETA same day.");
    }

    protected override void AddInsurance(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: shipment insurance added.");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor express = new ExpressOrderProcessor();
        express.ProcessOrder("ORD-002");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type ExpressOrderProcessor struct {
	OrderProcessor
}

func NewExpressOrderProcessor() *ExpressOrderProcessor {
	p := &ExpressOrderProcessor{}
	p.steps = p
	return p
}

func (p *ExpressOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] Express: base rate + express surcharge applied.\n", orderID)
}

func (p *ExpressOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] Express: shipped via express courier. ETA same day.\n", orderID)
}

func (p *ExpressOrderProcessor) AddInsurance(orderID string) {
	fmt.Printf("[%s] Express: shipment insurance added.\n", orderID)
}

func main() {
	express := NewExpressOrderProcessor()
	express.ProcessOrder("ORD-002")
}

```

**InternationalOrderProcessor**

Implements abstract steps with international-specific logic. Also overrides the hook for customs insurance.

**javascript**

```javascript
class InternationalOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] International: base rate + customs duty + tax applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] International: shipped via international freight. ETA 14-21 days.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] International: full customs insurance added.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class InternationalOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] International: base rate + customs duty + tax applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] International: shipped via international freight. ETA 14-21 days.")

    def add_insurance(self, order_id):
        print(f"[{order_id}] International: full customs insurance added.")


if __name__ == "__main__":
    international = InternationalOrderProcessor()
    international.process_order("ORD-003")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor international = new InternationalOrderProcessor();
        international.processOrder("ORD-003");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

class InternationalOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] International: base rate + customs duty + tax applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] International: shipped via international freight. ETA 14-21 days.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] International: full customs insurance added.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class InternationalOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] International: base rate + customs duty + tax applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] International: shipped via international freight. ETA 14-21 days." << endl;
    }

    void addInsurance(const string& orderId) override {
        cout << "[" << orderId << "] International: full customs insurance added." << endl;
    }
};

int main() {
    InternationalOrderProcessor international;
    international.processOrder("ORD-003");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class InternationalOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: base rate + customs duty + tax applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: shipped via international freight. ETA 14-21 days.");
    }

    protected override void AddInsurance(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: full customs insurance added.");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor international = new InternationalOrderProcessor();
        international.ProcessOrder("ORD-003");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type InternationalOrderProcessor struct {
	OrderProcessor
}

func NewInternationalOrderProcessor() *InternationalOrderProcessor {
	p := &InternationalOrderProcessor{}
	p.steps = p
	return p
}

func (p *InternationalOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] International: base rate + customs duty + tax applied.\n", orderID)
}

func (p *InternationalOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] International: shipped via international freight. ETA 14-21 days.\n", orderID)
}

func (p *InternationalOrderProcessor) AddInsurance(orderID string) {
	fmt.Printf("[%s] International: full customs insurance added.\n", orderID)
}

func main() {
	international := NewInternationalOrderProcessor()
	international.ProcessOrder("ORD-003")
}

```

Notice the difference between `ExpressOrderProcessor` an `StandardOrderProcessor`. Both implement the two required abstract methods.

But only `ExpressOrderProcessor` and`InternationalOrderProcessor` override the `addInsurance()` hook  because standard orders do not need it. This is the power of hooks: subclasses opt into extra behavior without forcing every subclass to deal with it.

#### Step 3: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        OrderProcessor standard      = new StandardOrderProcessor();
        OrderProcessor express       = new ExpressOrderProcessor();
        OrderProcessor international = new InternationalOrderProcessor();

        standard.processOrder("ORD-001");
        express.processOrder("ORD-002");
        international.processOrder("ORD-003");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class StandardOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] Standard: base rate applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] Standard: shipped via postal service. ETA 5-7 days.")


class ExpressOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] Express: base rate + express surcharge applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] Express: shipped via express courier. ETA same day.")

    def add_insurance(self, order_id):
        print(f"[{order_id}] Express: shipment insurance added.")


class InternationalOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] International: base rate + customs duty + tax applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] International: shipped via international freight. ETA 14-21 days.")

    def add_insurance(self, order_id):
        print(f"[{order_id}] International: full customs insurance added.")


if __name__ == "__main__":
    standard = StandardOrderProcessor()
    express = ExpressOrderProcessor()
    international = InternationalOrderProcessor()

    standard.process_order("ORD-001")
    express.process_order("ORD-002")
    international.process_order("ORD-003")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor standard      = new StandardOrderProcessor();
        OrderProcessor express       = new ExpressOrderProcessor();
        OrderProcessor international = new InternationalOrderProcessor();

        standard.processOrder("ORD-001");
        express.processOrder("ORD-002");
        international.processOrder("ORD-003");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

class StandardOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Standard: base rate applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Standard: shipped via postal service. ETA 5-7 days.");
    }
}

class ExpressOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] Express: base rate + express surcharge applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] Express: shipped via express courier. ETA same day.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] Express: shipment insurance added.");
    }
}

class InternationalOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] International: base rate + customs duty + tax applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] International: shipped via international freight. ETA 14-21 days.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] International: full customs insurance added.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class StandardOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] Standard: base rate applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] Standard: shipped via postal service. ETA 5-7 days." << endl;
    }
};

class ExpressOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] Express: base rate + express surcharge applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] Express: shipped via express courier. ETA same day." << endl;
    }

    void addInsurance(const string& orderId) override {
        cout << "[" << orderId << "] Express: shipment insurance added." << endl;
    }
};

class InternationalOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] International: base rate + customs duty + tax applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] International: shipped via international freight. ETA 14-21 days." << endl;
    }

    void addInsurance(const string& orderId) override {
        cout << "[" << orderId << "] International: full customs insurance added." << endl;
    }
};

int main() {
    StandardOrderProcessor standard;
    ExpressOrderProcessor express;
    InternationalOrderProcessor international;

    standard.processOrder("ORD-001");
    express.processOrder("ORD-002");
    international.processOrder("ORD-003");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class StandardOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Standard: base rate applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Standard: shipped via postal service. ETA 5-7 days.");
    }
}

class ExpressOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: base rate + express surcharge applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: shipped via express courier. ETA same day.");
    }

    protected override void AddInsurance(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Express: shipment insurance added.");
    }
}

class InternationalOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: base rate + customs duty + tax applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: shipped via international freight. ETA 14-21 days.");
    }

    protected override void AddInsurance(string orderId)
    {
        Console.WriteLine("[" + orderId + "] International: full customs insurance added.");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor standard = new StandardOrderProcessor();
        OrderProcessor express = new ExpressOrderProcessor();
        OrderProcessor international = new InternationalOrderProcessor();

        standard.ProcessOrder("ORD-001");
        express.ProcessOrder("ORD-002");
        international.ProcessOrder("ORD-003");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type StandardOrderProcessor struct {
	OrderProcessor
}

func NewStandardOrderProcessor() *StandardOrderProcessor {
	p := &StandardOrderProcessor{}
	p.steps = p
	return p
}

func (p *StandardOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] Standard: base rate applied.\n", orderID)
}

func (p *StandardOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] Standard: shipped via postal service. ETA 5-7 days.\n", orderID)
}

type ExpressOrderProcessor struct {
	OrderProcessor
}

func NewExpressOrderProcessor() *ExpressOrderProcessor {
	p := &ExpressOrderProcessor{}
	p.steps = p
	return p
}

func (p *ExpressOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] Express: base rate + express surcharge applied.\n", orderID)
}

func (p *ExpressOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] Express: shipped via express courier. ETA same day.\n", orderID)
}

func (p *ExpressOrderProcessor) AddInsurance(orderID string) {
	fmt.Printf("[%s] Express: shipment insurance added.\n", orderID)
}

type InternationalOrderProcessor struct {
	OrderProcessor
}

func NewInternationalOrderProcessor() *InternationalOrderProcessor {
	p := &InternationalOrderProcessor{}
	p.steps = p
	return p
}

func (p *InternationalOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] International: base rate + customs duty + tax applied.\n", orderID)
}

func (p *InternationalOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] International: shipped via international freight. ETA 14-21 days.\n", orderID)
}

func (p *InternationalOrderProcessor) AddInsurance(orderID string) {
	fmt.Printf("[%s] International: full customs insurance added.\n", orderID)
}

func main() {
	standard := NewStandardOrderProcessor()
	express := NewExpressOrderProcessor()
	international := NewInternationalOrderProcessor()

	standard.ProcessOrder("ORD-001")
	express.ProcessOrder("ORD-002")
	international.ProcessOrder("ORD-003")
}

```

**Output**

**java**

```java
[ORD-001] Validating order...
[ORD-001] Standard: base rate applied.
[ORD-001] Processing payment...
[ORD-001] Packaging items...
[ORD-001] Standard: shipped via postal service. ETA 5-7 days.
[ORD-001] Sending confirmation email...
Order ORD-001 processing complete.

[ORD-002] Validating order...
[ORD-002] Express: base rate + express surcharge applied.
[ORD-002] Processing payment...
[ORD-002] Packaging items...
[ORD-002] Express: shipped via express courier. ETA same day.
[ORD-002] Express: shipment insurance added.
[ORD-002] Sending confirmation email...
Order ORD-002 processing complete.

[ORD-003] Validating order...
[ORD-003] International: base rate + customs duty + tax applied.
[ORD-003] Processing payment...
[ORD-003] Packaging items...
[ORD-003] International: shipped via international freight. ETA 14-21 days.
[ORD-003] International: full customs insurance added.
[ORD-003] Sending confirmation email...
Order ORD-003 processing complete.
```

By applying the **Template Method Pattern** we have eliminated code duplication by moving the shared workflow into a single base class, enforced consistency by locking the step order in the`final`template method,

made the system extensible adding a`SameDayOrderProcessor`means one new subclass with two method overrides, and provided clear extension points through abstract methods (required) and hooks (optional).

---

## 5. Evolving the System: Adding a New Delivery Type

The real test of any pattern is what happens when requirements change. The business now wants a **Same Day Delivery**option. With the Template Method Pattern in place, this means creating one new subclass.

No changes to `OrderProcessor`, no changes to`StandardOrderProcessor`, `ExpressOrderProcessor`, or `InternationalOrderProcessor`.

**javascript**

```javascript
class SameDayOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] SameDay: base rate + priority handling fee applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] SameDay: dispatched via local courier. ETA within 2 hours.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] SameDay: express delivery insurance added.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderProcessor(ABC):

    # Template method - fixed sequence, cannot be overridden
    def process_order(self, order_id):
        self.validate_order(order_id)
        self.calculate_cost(order_id)
        self.process_payment(order_id)
        self.package_items(order_id)
        self.ship_order(order_id)
        self.add_insurance(order_id)  # Hook - optional override
        self.send_confirmation(order_id)
        print(f"Order {order_id} processing complete.\n")

    # Concrete - shared across all subclasses
    def validate_order(self, order_id):
        print(f"[{order_id}] Validating order...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def calculate_cost(self, order_id):
        pass

    # Concrete - shared across all subclasses
    def process_payment(self, order_id):
        print(f"[{order_id}] Processing payment...")

    # Concrete - shared across all subclasses
    def package_items(self, order_id):
        print(f"[{order_id}] Packaging items...")

    # Abstract - each subclass MUST implement
    @abstractmethod
    def ship_order(self, order_id):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_insurance(self, order_id):
        # Default: no insurance. Express and International override this.
        pass

    # Concrete - shared across all subclasses
    def send_confirmation(self, order_id):
        print(f"[{order_id}] Sending confirmation email...")


class SameDayOrderProcessor(OrderProcessor):
    def calculate_cost(self, order_id):
        print(f"[{order_id}] SameDay: base rate + priority handling fee applied.")

    def ship_order(self, order_id):
        print(f"[{order_id}] SameDay: dispatched via local courier. ETA within 2 hours.")

    def add_insurance(self, order_id):
        print(f"[{order_id}] SameDay: express delivery insurance added.")


if __name__ == "__main__":
    same_day = SameDayOrderProcessor()
    same_day.process_order("ORD-004")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor sameDay = new SameDayOrderProcessor();
        sameDay.processOrder("ORD-004");
    }
}

abstract class OrderProcessor {

    // Template method — fixed sequence, cannot be overridden
    public final void processOrder(String orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook — optional override
        sendConfirmation(orderId);
        System.out.println("Order " + orderId + " processing complete.\n");
    }

    // Concrete — shared across all subclasses
    protected void validateOrder(String orderId) {
        System.out.println("[" + orderId + "] Validating order...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void calculateCost(String orderId);

    // Concrete — shared across all subclasses
    protected void processPayment(String orderId) {
        System.out.println("[" + orderId + "] Processing payment...");
    }

    // Concrete — shared across all subclasses
    protected void packageItems(String orderId) {
        System.out.println("[" + orderId + "] Packaging items...");
    }

    // Abstract — each subclass MUST implement
    protected abstract void shipOrder(String orderId);

    // Hook — empty default, subclasses can optionally override
    protected void addInsurance(String orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete — shared across all subclasses
    protected void sendConfirmation(String orderId) {
        System.out.println("[" + orderId + "] Sending confirmation email...");
    }
}

class SameDayOrderProcessor extends OrderProcessor {

    @Override
    protected void calculateCost(String orderId) {
        System.out.println("[" + orderId + "] SameDay: base rate + priority handling fee applied.");
    }

    @Override
    protected void shipOrder(String orderId) {
        System.out.println("[" + orderId + "] SameDay: dispatched via local courier. ETA within 2 hours.");
    }

    @Override
    protected void addInsurance(String orderId) {
        System.out.println("[" + orderId + "] SameDay: express delivery insurance added.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class OrderProcessor {
public:
    // Template method - fixed sequence, cannot be overridden
    void processOrder(const string& orderId) {
        validateOrder(orderId);
        calculateCost(orderId);
        processPayment(orderId);
        packageItems(orderId);
        shipOrder(orderId);
        addInsurance(orderId);   // Hook - optional override
        sendConfirmation(orderId);
        cout << "Order " << orderId << " processing complete." << endl << endl;
    }

    virtual ~OrderProcessor() = default;

protected:
    // Concrete - shared across all subclasses
    virtual void validateOrder(const string& orderId) {
        cout << "[" << orderId << "] Validating order..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void calculateCost(const string& orderId) = 0;

    // Concrete - shared across all subclasses
    virtual void processPayment(const string& orderId) {
        cout << "[" << orderId << "] Processing payment..." << endl;
    }

    // Concrete - shared across all subclasses
    virtual void packageItems(const string& orderId) {
        cout << "[" << orderId << "] Packaging items..." << endl;
    }

    // Abstract - each subclass MUST implement
    virtual void shipOrder(const string& orderId) = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addInsurance(const string& orderId) {
        // Default: no insurance. Express and International override this.
    }

    // Concrete - shared across all subclasses
    virtual void sendConfirmation(const string& orderId) {
        cout << "[" << orderId << "] Sending confirmation email..." << endl;
    }
};

class SameDayOrderProcessor : public OrderProcessor {
protected:
    void calculateCost(const string& orderId) override {
        cout << "[" << orderId << "] SameDay: base rate + priority handling fee applied." << endl;
    }

    void shipOrder(const string& orderId) override {
        cout << "[" << orderId << "] SameDay: dispatched via local courier. ETA within 2 hours." << endl;
    }

    void addInsurance(const string& orderId) override {
        cout << "[" << orderId << "] SameDay: express delivery insurance added." << endl;
    }
};

int main() {
    SameDayOrderProcessor sameDay;
    sameDay.processOrder("ORD-004");
    return 0;
}
```

**csharp**

```csharp
using System;

abstract class OrderProcessor
{
    public void ProcessOrder(string orderId)
    {
        ValidateOrder(orderId);
        CalculateCost(orderId);
        ProcessPayment(orderId);
        PackageItems(orderId);
        ShipOrder(orderId);
        AddInsurance(orderId);
        SendConfirmation(orderId);
        Console.WriteLine("Order " + orderId + " processing complete.\n");
    }

    protected virtual void ValidateOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Validating order...");
    }

    protected abstract void CalculateCost(string orderId);

    protected virtual void ProcessPayment(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Processing payment...");
    }

    protected virtual void PackageItems(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Packaging items...");
    }

    protected abstract void ShipOrder(string orderId);

    protected virtual void AddInsurance(string orderId)
    {
    }

    protected virtual void SendConfirmation(string orderId)
    {
        Console.WriteLine("[" + orderId + "] Sending confirmation email...");
    }
}

class SameDayOrderProcessor : OrderProcessor
{
    protected override void CalculateCost(string orderId)
    {
        Console.WriteLine("[" + orderId + "] SameDay: base rate + priority handling fee applied.");
    }

    protected override void ShipOrder(string orderId)
    {
        Console.WriteLine("[" + orderId + "] SameDay: dispatched via local courier. ETA within 2 hours.");
    }

    protected override void AddInsurance(string orderId)
    {
        Console.WriteLine("[" + orderId + "] SameDay: express delivery insurance added.");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderProcessor sameDay = new SameDayOrderProcessor();
        sameDay.ProcessOrder("ORD-004");
    }
}

```

**go**

```go
package main

import "fmt"

type OrderSteps interface {
	CalculateCost(orderID string)
	ShipOrder(orderID string)
	AddInsurance(orderID string)
}

type OrderProcessor struct {
	steps OrderSteps
}

func (p *OrderProcessor) ProcessOrder(orderID string) {
	p.ValidateOrder(orderID)
	p.steps.CalculateCost(orderID)
	p.ProcessPayment(orderID)
	p.PackageItems(orderID)
	p.steps.ShipOrder(orderID)
	p.steps.AddInsurance(orderID)
	p.SendConfirmation(orderID)
	fmt.Printf("Order %s processing complete.\n\n", orderID)
}

func (p *OrderProcessor) ValidateOrder(orderID string) {
	fmt.Printf("[%s] Validating order...\n", orderID)
}

func (p *OrderProcessor) ProcessPayment(orderID string) {
	fmt.Printf("[%s] Processing payment...\n", orderID)
}

func (p *OrderProcessor) PackageItems(orderID string) {
	fmt.Printf("[%s] Packaging items...\n", orderID)
}

func (p *OrderProcessor) AddInsurance(orderID string) {
}

func (p *OrderProcessor) SendConfirmation(orderID string) {
	fmt.Printf("[%s] Sending confirmation email...\n", orderID)
}

type SameDayOrderProcessor struct {
	OrderProcessor
}

func NewSameDayOrderProcessor() *SameDayOrderProcessor {
	p := &SameDayOrderProcessor{}
	p.steps = p
	return p
}

func (p *SameDayOrderProcessor) CalculateCost(orderID string) {
	fmt.Printf("[%s] SameDay: base rate + priority handling fee applied.\n", orderID)
}

func (p *SameDayOrderProcessor) ShipOrder(orderID string) {
	fmt.Printf("[%s] SameDay: dispatched via local courier. ETA within 2 hours.\n", orderID)
}

func (p *SameDayOrderProcessor) AddInsurance(orderID string) {
	fmt.Printf("[%s] SameDay: express delivery insurance added.\n", orderID)
}

func main() {
	sameDay := NewSameDayOrderProcessor()
	sameDay.ProcessOrder("ORD-004")
}

```

---

That is the entire change. One new class, three method overrides, zero modifications to existing code.

The `OrderProcessor`base class is untouched. All existing processors are untouched. This is the **Open/Closed Principle** at work open for extension, closed for modification.

---

## 6. Practical Example: Meal Preparation System

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245813153-789e0276.png

Let's reinforce the pattern with a different domain. A restaurant kitchen prepares different types of meals Vegetarian**, NonVegetarian**, and Vegan**. Every meal follows the same preparation sequence but differs in ingredients and cooking steps.

**javascript**

```javascript
// Abstract Base Class
abstract class MealPreparer {

    // Template method — fixed sequence
    public final void prepareMeal() {
        gatherIngredients();
        prepareIngredients();
        cook();
        addCondiments();     // Hook — optional
        plate();
        System.out.println("Meal ready!\n");
    }

    // Concrete — shared
    protected void gatherIngredients() {
        System.out.println("Gathering ingredients from storage...");
    }

    // Abstract — subclass MUST implement
    protected abstract void prepareIngredients();

    // Abstract — subclass MUST implement
    protected abstract void cook();

    // Hook — empty default, subclasses can optionally override
    protected void addCondiments() {}

    // Concrete — shared
    protected void plate() {
        System.out.println("Plating the meal...");
    }
}

// Concrete Classes
class VegetarianMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("Vegetarian: chopping vegetables and tofu...");
    }

    @Override
    protected void cook() {
        System.out.println("Vegetarian: stir frying with olive oil...");
    }

    @Override
    protected void addCondiments() {
        System.out.println("Vegetarian: adding herbs and lemon dressing...");
    }
}

class NonVegetarianMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("NonVeg: marinating chicken and prepping sides...");
    }

    @Override
    protected void cook() {
        System.out.println("NonVeg: grilling chicken on high heat...");
    }

    @Override
    protected void addCondiments() {
        System.out.println("NonVeg: adding BBQ sauce and seasoning...");
    }
}

class VeganMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("Vegan: washing lentils, chopping greens...");
    }

    @Override
    protected void cook() {
        System.out.println("Vegan: slow cooking lentil stew...");
    }
    // No condiments — uses default empty hook
}

// Client
public class Main {
    public static void main(String[] args) {
        MealPreparer veg    = new VegetarianMeal();
        MealPreparer nonVeg = new NonVegetarianMeal();
        MealPreparer vegan  = new VeganMeal();

        System.out.println("--- Vegetarian ---");
        veg.prepareMeal();

        System.out.println("--- Non Vegetarian ---");
        nonVeg.prepareMeal();

        System.out.println("--- Vegan ---");
        vegan.prepareMeal();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


# Abstract Base Class
class MealPreparer(ABC):

    # Template method - fixed sequence
    def prepare_meal(self):
        self.gather_ingredients()
        self.prepare_ingredients()
        self.cook()
        self.add_condiments()     # Hook - optional
        self.plate()
        print("Meal ready!\n")

    # Concrete - shared
    def gather_ingredients(self):
        print("Gathering ingredients from storage...")

    # Abstract - subclass MUST implement
    @abstractmethod
    def prepare_ingredients(self):
        pass

    # Abstract - subclass MUST implement
    @abstractmethod
    def cook(self):
        pass

    # Hook - empty default, subclasses can optionally override
    def add_condiments(self):
        pass

    # Concrete - shared
    def plate(self):
        print("Plating the meal...")


# Concrete Classes
class VegetarianMeal(MealPreparer):
    def prepare_ingredients(self):
        print("Vegetarian: chopping vegetables and tofu...")

    def cook(self):
        print("Vegetarian: stir frying with olive oil...")

    def add_condiments(self):
        print("Vegetarian: adding herbs and lemon dressing...")


class NonVegetarianMeal(MealPreparer):
    def prepare_ingredients(self):
        print("NonVeg: marinating chicken and prepping sides...")

    def cook(self):
        print("NonVeg: grilling chicken on high heat...")

    def add_condiments(self):
        print("NonVeg: adding BBQ sauce and seasoning...")


class VeganMeal(MealPreparer):
    def prepare_ingredients(self):
        print("Vegan: washing lentils, chopping greens...")

    def cook(self):
        print("Vegan: slow cooking lentil stew...")
    # No condiments - uses default empty hook


# Client
if __name__ == "__main__":
    veg = VegetarianMeal()
    non_veg = NonVegetarianMeal()
    vegan = VeganMeal()

    print("--- Vegetarian ---")
    veg.prepare_meal()

    print("--- Non Vegetarian ---")
    non_veg.prepare_meal()

    print("--- Vegan ---")
    vegan.prepare_meal()
```

**java**

```java
// Client
public class Main {
    public static void main(String[] args) {
        MealPreparer veg    = new VegetarianMeal();
        MealPreparer nonVeg = new NonVegetarianMeal();
        MealPreparer vegan  = new VeganMeal();

        System.out.println("--- Vegetarian ---");
        veg.prepareMeal();

        System.out.println("--- Non Vegetarian ---");
        nonVeg.prepareMeal();

        System.out.println("--- Vegan ---");
        vegan.prepareMeal();
    }
}

// Abstract Base Class
abstract class MealPreparer {

    // Template method — fixed sequence
    public final void prepareMeal() {
        gatherIngredients();
        prepareIngredients();
        cook();
        addCondiments();     // Hook — optional
        plate();
        System.out.println("Meal ready!\n");
    }

    // Concrete — shared
    protected void gatherIngredients() {
        System.out.println("Gathering ingredients from storage...");
    }

    // Abstract — subclass MUST implement
    protected abstract void prepareIngredients();

    // Abstract — subclass MUST implement
    protected abstract void cook();

    // Hook — empty default, subclasses can optionally override
    protected void addCondiments() {}

    // Concrete — shared
    protected void plate() {
        System.out.println("Plating the meal...");
    }
}

// Concrete Classes
class VegetarianMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("Vegetarian: chopping vegetables and tofu...");
    }

    @Override
    protected void cook() {
        System.out.println("Vegetarian: stir frying with olive oil...");
    }

    @Override
    protected void addCondiments() {
        System.out.println("Vegetarian: adding herbs and lemon dressing...");
    }
}

class NonVegetarianMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("NonVeg: marinating chicken and prepping sides...");
    }

    @Override
    protected void cook() {
        System.out.println("NonVeg: grilling chicken on high heat...");
    }

    @Override
    protected void addCondiments() {
        System.out.println("NonVeg: adding BBQ sauce and seasoning...");
    }
}

class VeganMeal extends MealPreparer {
    @Override
    protected void prepareIngredients() {
        System.out.println("Vegan: washing lentils, chopping greens...");
    }

    @Override
    protected void cook() {
        System.out.println("Vegan: slow cooking lentil stew...");
    }
    // No condiments — uses default empty hook
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Abstract Base Class
class MealPreparer {
public:
    // Template method - fixed sequence
    void prepareMeal() {
        gatherIngredients();
        prepareIngredients();
        cook();
        addCondiments();     // Hook - optional
        plate();
        cout << "Meal ready!" << endl << endl;
    }

    virtual ~MealPreparer() = default;

protected:
    // Concrete - shared
    virtual void gatherIngredients() {
        cout << "Gathering ingredients from storage..." << endl;
    }

    // Abstract - subclass MUST implement
    virtual void prepareIngredients() = 0;

    // Abstract - subclass MUST implement
    virtual void cook() = 0;

    // Hook - empty default, subclasses can optionally override
    virtual void addCondiments() {}

    // Concrete - shared
    virtual void plate() {
        cout << "Plating the meal..." << endl;
    }
};

// Concrete Classes
class VegetarianMeal : public MealPreparer {
protected:
    void prepareIngredients() override {
        cout << "Vegetarian: chopping vegetables and tofu..." << endl;
    }

    void cook() override {
        cout << "Vegetarian: stir frying with olive oil..." << endl;
    }

    void addCondiments() override {
        cout << "Vegetarian: adding herbs and lemon dressing..." << endl;
    }
};

class NonVegetarianMeal : public MealPreparer {
protected:
    void prepareIngredients() override {
        cout << "NonVeg: marinating chicken and prepping sides..." << endl;
    }

    void cook() override {
        cout << "NonVeg: grilling chicken on high heat..." << endl;
    }

    void addCondiments() override {
        cout << "NonVeg: adding BBQ sauce and seasoning..." << endl;
    }
};

class VeganMeal : public MealPreparer {
protected:
    void prepareIngredients() override {
        cout << "Vegan: washing lentils, chopping greens..." << endl;
    }

    void cook() override {
        cout << "Vegan: slow cooking lentil stew..." << endl;
    }
    // No condiments - uses default empty hook
};

// Client
int main() {
    VegetarianMeal veg;
    NonVegetarianMeal nonVeg;
    VeganMeal vegan;

    cout << "--- Vegetarian ---" << endl;
    veg.prepareMeal();

    cout << "--- Non Vegetarian ---" << endl;
    nonVeg.prepareMeal();

    cout << "--- Vegan ---" << endl;
    vegan.prepareMeal();

    return 0;
}
```

**csharp**

```csharp
using System;

abstract class MealPreparer
{
    public void PrepareMeal()
    {
        GatherIngredients();
        PrepareIngredients();
        Cook();
        AddCondiments();
        Plate();
        Console.WriteLine("Meal ready!\n");
    }

    protected virtual void GatherIngredients()
    {
        Console.WriteLine("Gathering ingredients from storage...");
    }

    protected abstract void PrepareIngredients();

    protected abstract void Cook();

    protected virtual void AddCondiments() { }

    protected virtual void Plate()
    {
        Console.WriteLine("Plating the meal...");
    }
}

class VegetarianMeal : MealPreparer
{
    protected override void PrepareIngredients()
    {
        Console.WriteLine("Vegetarian: chopping vegetables and tofu...");
    }

    protected override void Cook()
    {
        Console.WriteLine("Vegetarian: stir frying with olive oil...");
    }

    protected override void AddCondiments()
    {
        Console.WriteLine("Vegetarian: adding herbs and lemon dressing...");
    }
}

class NonVegetarianMeal : MealPreparer
{
    protected override void PrepareIngredients()
    {
        Console.WriteLine("NonVeg: marinating chicken and prepping sides...");
    }

    protected override void Cook()
    {
        Console.WriteLine("NonVeg: grilling chicken on high heat...");
    }

    protected override void AddCondiments()
    {
        Console.WriteLine("NonVeg: adding BBQ sauce and seasoning...");
    }
}

class VeganMeal : MealPreparer
{
    protected override void PrepareIngredients()
    {
        Console.WriteLine("Vegan: washing lentils, chopping greens...");
    }

    protected override void Cook()
    {
        Console.WriteLine("Vegan: slow cooking lentil stew...");
    }
}

class Program
{
    static void Main(string[] args)
    {
        MealPreparer veg = new VegetarianMeal();
        MealPreparer nonVeg = new NonVegetarianMeal();
        MealPreparer vegan = new VeganMeal();

        Console.WriteLine("--- Vegetarian ---");
        veg.PrepareMeal();

        Console.WriteLine("--- Non Vegetarian ---");
        nonVeg.PrepareMeal();

        Console.WriteLine("--- Vegan ---");
        vegan.PrepareMeal();
    }
}

```

**go**

```go
package main

import "fmt"

type MealSteps interface {
	PrepareIngredients()
	Cook()
	AddCondiments()
}

type MealPreparer struct {
	steps MealSteps
}

func (m *MealPreparer) PrepareMeal() {
	m.GatherIngredients()
	m.steps.PrepareIngredients()
	m.steps.Cook()
	m.steps.AddCondiments()
	m.Plate()
	fmt.Print("Meal ready!\n\n")
}

func (m *MealPreparer) GatherIngredients() {
	fmt.Println("Gathering ingredients from storage...")
}

func (m *MealPreparer) AddCondiments() {}

func (m *MealPreparer) Plate() {
	fmt.Println("Plating the meal...")
}

type VegetarianMeal struct {
	MealPreparer
}

func NewVegetarianMeal() *VegetarianMeal {
	m := &VegetarianMeal{}
	m.steps = m
	return m
}

func (m *VegetarianMeal) PrepareIngredients() {
	fmt.Println("Vegetarian: chopping vegetables and tofu...")
}

func (m *VegetarianMeal) Cook() {
	fmt.Println("Vegetarian: stir frying with olive oil...")
}

func (m *VegetarianMeal) AddCondiments() {
	fmt.Println("Vegetarian: adding herbs and lemon dressing...")
}

type NonVegetarianMeal struct {
	MealPreparer
}

func NewNonVegetarianMeal() *NonVegetarianMeal {
	m := &NonVegetarianMeal{}
	m.steps = m
	return m
}

func (m *NonVegetarianMeal) PrepareIngredients() {
	fmt.Println("NonVeg: marinating chicken and prepping sides...")
}

func (m *NonVegetarianMeal) Cook() {
	fmt.Println("NonVeg: grilling chicken on high heat...")
}

func (m *NonVegetarianMeal) AddCondiments() {
	fmt.Println("NonVeg: adding BBQ sauce and seasoning...")
}

type VeganMeal struct {
	MealPreparer
}

func NewVeganMeal() *VeganMeal {
	m := &VeganMeal{}
	m.steps = m
	return m
}

func (m *VeganMeal) PrepareIngredients() {
	fmt.Println("Vegan: washing lentils, chopping greens...")
}

func (m *VeganMeal) Cook() {
	fmt.Println("Vegan: slow cooking lentil stew...")
}

func main() {
	veg := NewVegetarianMeal()
	nonVeg := NewNonVegetarianMeal()
	vegan := NewVeganMeal()

	fmt.Println("--- Vegetarian ---")
	veg.PrepareMeal()

	fmt.Println("--- Non Vegetarian ---")
	nonVeg.PrepareMeal()

	fmt.Println("--- Vegan ---")
	vegan.PrepareMeal()
}

```

**Output**

****

**java**

```java
--- Vegetarian ---
Gathering ingredients from storage...
Vegetarian: chopping vegetables and tofu...
Vegetarian: stir frying with olive oil...
Vegetarian: adding herbs and lemon dressing...
Plating the meal...
Meal ready!

--- Non Vegetarian ---
Gathering ingredients from storage...
NonVeg: marinating chicken and prepping sides...
NonVeg: grilling chicken on high heat...
NonVeg: adding BBQ sauce and seasoning...
Plating the meal...
Meal ready!

--- Vegan ---
Gathering ingredients from storage...
Vegan: washing lentils, chopping greens...
Vegan: slow cooking lentil stew...
Plating the meal...
Meal ready!
```

**`MealPreparer`controls the pipeline gather, prepare, cook, condiments, plate. Each meal type customizes only what it needs.**

**`VegetarianMeal`and`NonVegetarianMeal`override the`addCondiments()`hook to add their own finishing touches.`VeganMeal`skips it entirely and gets the empty default. **

**Adding a new meal type like`GlutenFreeMeal`means one new subclass nothing else changes.**
