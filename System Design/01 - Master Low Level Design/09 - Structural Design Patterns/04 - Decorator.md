# Decorator

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/decorator

> The **Decorator Design Pattern** is a structural pattern that lets you wrap objects with new behavior at runtime without changing their original code.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245786360-d2c538d6.png

- You want to add features to a class without creating endless subclasses.
- You need to stack and combine behaviors freely at runtime.
- You want to avoid classes bloated with optional flags and if-else chains.

Let's walk through a real example and see how Decorator keeps things modular, flexible, and easy to extend.

---

## 1. The Problem: Adding Toppings to a Pizza

Imagine you are building an ordering system for a pizza shop. You start with a basic `Pizza` object. Then the topping requests come in:

- Add cheese
- Add olives
- Add mushrooms
- Any combination of the above

##### The Naive Approach: A Subclass for Every Combination

![image.png](../images/decorator/1778245786559-dbeb703f.png)

3 toppings already produce 7 subclasses. Add a 4th and you hit 15. The formula is **2ⁿ - 1**.

Here is the naive code:

**javascript**

```javascript
interface Pizza {
    String getDescription();
    double getCost();
}

class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}

// One subclass per topping...
class CheesePizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza + Cheese"; }

    @Override
    public double getCost() { return 3.50; }
}

// One subclass per combination...
class CheeseOlivePizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza + Cheese + Olive"; }

    @Override
    public double getCost() { return 4.00; }
}

// CheeseMushroomPizza, OliveMushroomPizza,
// AllToppingsPizza... it never ends.
```

**python**

```python
class Pizza:
    def get_description(self):
        pass

    def get_cost(self):
        pass


class PlainPizza(Pizza):
    def get_description(self):
        return "Pizza"

    def get_cost(self):
        return 3.00


# One subclass per topping...
class CheesePizza(Pizza):
    def get_description(self):
        return "Pizza + Cheese"

    def get_cost(self):
        return 3.50


# One subclass per combination...
class CheeseOlivePizza(Pizza):
    def get_description(self):
        return "Pizza + Cheese + Olive"

    def get_cost(self):
        return 4.00


# CheeseMushroomPizza, OliveMushroomPizza,
# AllToppingsPizza... it never ends.

if __name__ == "__main__":
    pizza = CheeseOlivePizza()
    print(f"{pizza.get_description()} = ${pizza.get_cost()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new CheeseOlivePizza();
        System.out.println(pizza.getDescription() + " = $" + pizza.getCost());
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}

class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}

// One subclass per topping...
class CheesePizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza + Cheese"; }

    @Override
    public double getCost() { return 3.50; }
}

// One subclass per combination...
class CheeseOlivePizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza + Cheese + Olive"; }

    @Override
    public double getCost() { return 4.00; }
}

// CheeseMushroomPizza, OliveMushroomPizza,
// AllToppingsPizza... it never ends.
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

class PlainPizza : public Pizza {
public:
    string getDescription() override { return "Pizza"; }
    double getCost() override { return 3.00; }
};

// One subclass per topping...
class CheesePizza : public Pizza {
public:
    string getDescription() override { return "Pizza + Cheese"; }
    double getCost() override { return 3.50; }
};

// One subclass per combination...
class CheeseOlivePizza : public Pizza {
public:
    string getDescription() override { return "Pizza + Cheese + Olive"; }
    double getCost() override { return 4.00; }
};

// CheeseMushroomPizza, OliveMushroomPizza,
// AllToppingsPizza... it never ends.

int main() {
    cout << fixed << setprecision(1);
    CheeseOlivePizza pizza;
    cout << pizza.getDescription() << " = $" << pizza.getCost() << endl;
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
        Pizza pizza = new CheeseOlivePizza();
        Console.WriteLine(pizza.GetDescription() + " = $" + pizza.GetCost().ToString("F1"));
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}

public class PlainPizza : Pizza
{
    public string GetDescription() { return "Pizza"; }

    public double GetCost() { return 3.00; }
}

// One subclass per topping...
public class CheesePizza : Pizza
{
    public string GetDescription() { return "Pizza + Cheese"; }

    public double GetCost() { return 3.50; }
}

// One subclass per combination...
public class CheeseOlivePizza : Pizza
{
    public string GetDescription() { return "Pizza + Cheese + Olive"; }

    public double GetCost() { return 4.00; }
}

// CheeseMushroomPizza, OliveMushroomPizza,
// AllToppingsPizza... it never ends.
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

type PlainPizza struct{}

func (p *PlainPizza) GetDescription() string { return "Pizza" }

func (p *PlainPizza) GetCost() float64 { return 3.00 }

// One subclass per topping...
type CheesePizza struct{}

func (p *CheesePizza) GetDescription() string { return "Pizza + Cheese" }

func (p *CheesePizza) GetCost() float64 { return 3.50 }

// One subclass per combination...
type CheeseOlivePizza struct{}

func (p *CheeseOlivePizza) GetDescription() string { return "Pizza + Cheese + Olive" }

func (p *CheeseOlivePizza) GetCost() float64 { return 4.00 }

// CheeseMushroomPizza, OliveMushroomPizza,
// AllToppingsPizza... it never ends.

func main() {
	var pizza Pizza = &CheeseOlivePizza{}
	fmt.Printf("%s = $%.1f\n", pizza.GetDescription(), pizza.GetCost())
}
```

#### 

#### Where This Falls Apart

**1. Class Explosion** 3 toppings give you 7 classes. 5 toppings give you 31. Most are just reshuffled copies of the same logic.

**2. Rigid at Runtime** Customer wants to remove cheese? You have to swap the entire object. No way to add or drop a single topping on the fly.

**3. Violates Open/Closed Principle** Add a new topping like `pepperoni` and you must create a new subclass for every existing combination that now includes it.

**4. Duplicated Logic** Cheese pricing lives in `CheesePizza`, `CheeseOlivePizza`, `CheeseMushroomPizza` and every other cheese combo. Change the cheese price and you are updating a dozen classes.

---

#### What We Actually Need

A better design should:

- Add or remove toppings independently and dynamically
- Combine any toppings in any order without a new class per combo
- Write each topping once and reuse it everywhere
- Add new toppings by writing one new class, nothing else changes

This is exactly what the Decorator Pattern solves.

---

## 2. What is the Decorator Pattern?

The Decorator Pattern is a structural pattern that wraps an object inside another object to bolt on new behavior at runtime. Instead of reaching for inheritance, you layer functionality on top of the original without ever touching it.

Two core ideas define it:

**1. Same Interface** Every decorator implements the same interface as the object it wraps. The client has no idea whether it is holding a plain object or something wrapped five layers deep. It just calls methods and gets results.

**2. Dynamic Composition** Decorators stack at runtime in any order and any combination you choose. You are not locked into decisions made at compile time you build the behavior you need, when you need it.

> **Note**
> 
> Real-World AnalogyThink of a plain pizza base. Add cheese. Add olives. Add mushrooms. Each topping enhances what came before without replacing it. Remove one and the rest stay intact. The Decorator Pattern works exactly the same way behaviors stack up around a core object, each one adding its own layer without disturbing anything underneath.

![image.png](../images/decorator/1778245786791-6bf866a6.png)

#### 

#### The Four Participants

**1. Component `Pizza`** The shared interface that every participant implements. Both the plain base and every topping wrapper implement `getDescription()` and `getCost()`. The client only ever interacts with this interface.

**2. ConcreteComponent `PlainPizza`** The starting point. It delivers the base behavior a plain pizza with a fixed description and price. Every decorator builds on top of this.

**3. Decorator `ToppingDecorator`** The abstract middle layer. It holds a reference to a `Pizza` object and forwards every call down to it. On its own it adds nothing it exists purely as the foundation for concrete decorators to extend.

**4. ConcreteDecorators `CheeseDecorator`, `OliveDecorator`, `MushroomDecorator`** The actual behavior layers. Each one intercepts the call, adds its own description and price on top, then passes the rest down to whatever it is wrapping. Stack three of these and each one contributes its piece before handing off to the next.

---

## 3. How It Works

Here is the Decorator workflow step by step. Each topping wrapper adds its own piece and passes the rest down to whatever sits beneath it.

![image.png](../images/decorator/1778245786989-e7cc7488.png)

**Step 1: Create the base**

The client creates a `PlainPizza`. This is the core object just a base with a fixed price and description.

**Step 2: Wrap it in a decorator**

The client wraps the plain pizza inside a `CheeseDecorator`. The decorator stores a reference to the plain pizza inside it.

**Step 3: Stack more decorators**

The client wraps the cheese decorator inside an `OliveDecorator`, then wraps that inside a `MushroomDecorator`. Each layer holds a reference to the one below it.

**Step 4: Call the operation**

The client calls `getCost()` on the outermost decorator `MushroomDecorator`.

**Step 5: Decorators add their piece and delegate inward**

`MushroomDecorator` passes the call down to `OliveDecorator`, which passes it to `CheeseDecorator`, which passes it to `PlainPizza`.

**Step 6: Results bubble back up**

`PlainPizza` returns 3.00. `CheeseDecorator` adds 0.50 and returns 3.50. `OliveDecorator` adds 0.30 and returns 3.80. `MushroomDecorator` adds 0.40 and hands 4.20 back to the client.

---

## 4. Implementing the Decorator Pattern

Instead of a subclass per topping combination, we write one class per topping and wrap them around each other freely.

![image.png](../images/decorator/1778245787206-53b0fe77.png)

##### Step 1: Define the Component Interface

**javascript**

```javascript
interface Pizza {
    String getDescription();
    double getCost();
}
```

**python**

```python
from abc import ABC, abstractmethod


class Pizza(ABC):
    @abstractmethod
    def get_description(self):
        pass

    @abstractmethod
    def get_cost(self):
        pass


if __name__ == "__main__":
    print("Pizza interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Pizza interface defined.");
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

int main() {
    cout << "Pizza interface defined." << endl;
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
        Console.WriteLine("Pizza interface defined.");
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

func main() {
	fmt.Println("Pizza interface defined.")
}
```

##### Step 2: Implement the Base Component

**javascript**

```javascript
class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Pizza(ABC):
    @abstractmethod
    def get_description(self):
        pass

    @abstractmethod
    def get_cost(self):
        pass


class PlainPizza(Pizza):
    def get_description(self):
        return "Pizza"

    def get_cost(self):
        return 3.00


if __name__ == "__main__":
    pizza = PlainPizza()
    print(f"{pizza.get_description()} = ${pizza.get_cost()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new PlainPizza();
        System.out.println(pizza.getDescription() + " = $" + pizza.getCost());
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}

class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

class PlainPizza : public Pizza {
public:
    string getDescription() override { return "Pizza"; }
    double getCost() override { return 3.00; }
};

int main() {
    cout << fixed << setprecision(1);
    PlainPizza pizza;
    cout << pizza.getDescription() << " = $" << pizza.getCost() << endl;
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
        Pizza pizza = new PlainPizza();
        Console.WriteLine(pizza.GetDescription() + " = $" + pizza.GetCost().ToString("F1"));
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}

public class PlainPizza : Pizza
{
    public string GetDescription() { return "Pizza"; }

    public double GetCost() { return 3.00; }
}
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

type PlainPizza struct{}

func (p *PlainPizza) GetDescription() string { return "Pizza" }

func (p *PlainPizza) GetCost() float64 { return 3.00 }

func main() {
	var pizza Pizza = &PlainPizza{}
	fmt.Printf("%s = $%.1f\n", pizza.GetDescription(), pizza.GetCost())
}
```

##### Step 3: Create the Abstract Decorator

**javascript**

```javascript
abstract class ToppingDecorator implements Pizza {
    protected final Pizza inner;

    public ToppingDecorator(Pizza inner) {
        this.inner = inner;
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Pizza(ABC):
    @abstractmethod
    def get_description(self):
        pass

    @abstractmethod
    def get_cost(self):
        pass


class ToppingDecorator(Pizza):
    def __init__(self, inner):
        self.inner = inner


if __name__ == "__main__":
    print("ToppingDecorator abstract class defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("ToppingDecorator abstract class defined.");
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}

abstract class ToppingDecorator implements Pizza {
    protected final Pizza inner;

    public ToppingDecorator(Pizza inner) {
        this.inner = inner;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

class ToppingDecorator : public Pizza {
protected:
    Pizza* inner;
public:
    ToppingDecorator(Pizza* inner) : inner(inner) {}
};

int main() {
    cout << "ToppingDecorator abstract class defined." << endl;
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
        Console.WriteLine("ToppingDecorator abstract class defined.");
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}

public abstract class ToppingDecorator : Pizza
{
    protected readonly Pizza inner;

    public ToppingDecorator(Pizza inner)
    {
        this.inner = inner;
    }

    public abstract string GetDescription();

    public abstract double GetCost();
}
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

type ToppingDecorator struct {
	inner Pizza
}

func main() {
	fmt.Println("ToppingDecorator abstract class defined.")
}
```

##### Step 4: Implement Concrete Decorators

**javascript**

```javascript
class CheeseDecorator extends ToppingDecorator {
    public CheeseDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Cheese";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.50; }
}

class OliveDecorator extends ToppingDecorator {
    public OliveDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Olive";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.30; }
}

class MushroomDecorator extends ToppingDecorator {
    public MushroomDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Mushroom";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.40; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Pizza(ABC):
    @abstractmethod
    def get_description(self):
        pass

    @abstractmethod
    def get_cost(self):
        pass


class PlainPizza(Pizza):
    def get_description(self):
        return "Pizza"

    def get_cost(self):
        return 3.00


class ToppingDecorator(Pizza):
    def __init__(self, inner):
        self.inner = inner


class CheeseDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Cheese"

    def get_cost(self):
        return self.inner.get_cost() + 0.50


class OliveDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Olive"

    def get_cost(self):
        return self.inner.get_cost() + 0.30


class MushroomDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Mushroom"

    def get_cost(self):
        return self.inner.get_cost() + 0.40


if __name__ == "__main__":
    pizza = CheeseDecorator(PlainPizza())
    print(f"{pizza.get_description()} = ${pizza.get_cost()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new CheeseDecorator(new PlainPizza());
        System.out.println(pizza.getDescription() + " = $" + pizza.getCost());
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}

class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}

abstract class ToppingDecorator implements Pizza {
    protected final Pizza inner;

    public ToppingDecorator(Pizza inner) {
        this.inner = inner;
    }
}

class CheeseDecorator extends ToppingDecorator {
    public CheeseDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Cheese";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.50; }
}

class OliveDecorator extends ToppingDecorator {
    public OliveDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Olive";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.30; }
}

class MushroomDecorator extends ToppingDecorator {
    public MushroomDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Mushroom";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.40; }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

class PlainPizza : public Pizza {
public:
    string getDescription() override { return "Pizza"; }
    double getCost() override { return 3.00; }
};

class ToppingDecorator : public Pizza {
protected:
    Pizza* inner;
public:
    ToppingDecorator(Pizza* inner) : inner(inner) {}
};

class CheeseDecorator : public ToppingDecorator {
public:
    CheeseDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Cheese"; }
    double getCost() override { return inner->getCost() + 0.50; }
};

class OliveDecorator : public ToppingDecorator {
public:
    OliveDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Olive"; }
    double getCost() override { return inner->getCost() + 0.30; }
};

class MushroomDecorator : public ToppingDecorator {
public:
    MushroomDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Mushroom"; }
    double getCost() override { return inner->getCost() + 0.40; }
};

int main() {
    cout << fixed << setprecision(1);
    PlainPizza plain;
    CheeseDecorator pizza(&plain);
    cout << pizza.getDescription() << " = $" << pizza.getCost() << endl;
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
        Pizza pizza = new CheeseDecorator(new PlainPizza());
        Console.WriteLine(pizza.GetDescription() + " = $" + pizza.GetCost().ToString("F1"));
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}

public class PlainPizza : Pizza
{
    public string GetDescription() { return "Pizza"; }

    public double GetCost() { return 3.00; }
}

public abstract class ToppingDecorator : Pizza
{
    protected readonly Pizza inner;

    public ToppingDecorator(Pizza inner)
    {
        this.inner = inner;
    }

    public abstract string GetDescription();

    public abstract double GetCost();
}

public class CheeseDecorator : ToppingDecorator
{
    public CheeseDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Cheese";
    }

    public override double GetCost() { return inner.GetCost() + 0.50; }
}

public class OliveDecorator : ToppingDecorator
{
    public OliveDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Olive";
    }

    public override double GetCost() { return inner.GetCost() + 0.30; }
}

public class MushroomDecorator : ToppingDecorator
{
    public MushroomDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Mushroom";
    }

    public override double GetCost() { return inner.GetCost() + 0.40; }
}
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

type PlainPizza struct{}

func (p *PlainPizza) GetDescription() string { return "Pizza" }

func (p *PlainPizza) GetCost() float64 { return 3.00 }

type ToppingDecorator struct {
	inner Pizza
}

type CheeseDecorator struct {
	ToppingDecorator
}

func NewCheeseDecorator(inner Pizza) *CheeseDecorator {
	return &CheeseDecorator{ToppingDecorator{inner: inner}}
}

func (d *CheeseDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Cheese"
}

func (d *CheeseDecorator) GetCost() float64 { return d.inner.GetCost() + 0.50 }

type OliveDecorator struct {
	ToppingDecorator
}

func NewOliveDecorator(inner Pizza) *OliveDecorator {
	return &OliveDecorator{ToppingDecorator{inner: inner}}
}

func (d *OliveDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Olive"
}

func (d *OliveDecorator) GetCost() float64 { return d.inner.GetCost() + 0.30 }

type MushroomDecorator struct {
	ToppingDecorator
}

func NewMushroomDecorator(inner Pizza) *MushroomDecorator {
	return &MushroomDecorator{ToppingDecorator{inner: inner}}
}

func (d *MushroomDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Mushroom"
}

func (d *MushroomDecorator) GetCost() float64 { return d.inner.GetCost() + 0.40 }

func main() {
	var pizza Pizza = NewCheeseDecorator(&PlainPizza{})
	fmt.Printf("%s = $%.1f\n", pizza.GetDescription(), pizza.GetCost())
}
```

##### Step 5: Client Code

**javascript**

```javascript
public class PizzaShopApp {
    public static void main(String[] args) {
        Pizza pizza = new PlainPizza();
        System.out.println(pizza.getDescription() + " = $" + pizza.getCost());

        Pizza cheesePizza = new CheeseDecorator(pizza);
        System.out.println(cheesePizza.getDescription() + " = $" + cheesePizza.getCost());

        Pizza cheeseOlive = new OliveDecorator(new CheeseDecorator(pizza));
        System.out.println(cheeseOlive.getDescription() + " = $" + cheeseOlive.getCost());

        Pizza allToppings = new MushroomDecorator(
            new OliveDecorator(new CheeseDecorator(pizza)));
        System.out.println(allToppings.getDescription() + " = $" + allToppings.getCost());
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Pizza(ABC):
    @abstractmethod
    def get_description(self):
        pass

    @abstractmethod
    def get_cost(self):
        pass


class PlainPizza(Pizza):
    def get_description(self):
        return "Pizza"

    def get_cost(self):
        return 3.00


class ToppingDecorator(Pizza):
    def __init__(self, inner):
        self.inner = inner


class CheeseDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Cheese"

    def get_cost(self):
        return self.inner.get_cost() + 0.50


class OliveDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Olive"

    def get_cost(self):
        return self.inner.get_cost() + 0.30


class MushroomDecorator(ToppingDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_description(self):
        return f"{self.inner.get_description()} + Mushroom"

    def get_cost(self):
        return self.inner.get_cost() + 0.40


if __name__ == "__main__":
    pizza = PlainPizza()
    print(f"{pizza.get_description()} = ${pizza.get_cost()}")

    cheese_pizza = CheeseDecorator(pizza)
    print(f"{cheese_pizza.get_description()} = ${cheese_pizza.get_cost()}")

    cheese_olive = OliveDecorator(CheeseDecorator(pizza))
    print(f"{cheese_olive.get_description()} = ${cheese_olive.get_cost()}")

    all_toppings = MushroomDecorator(OliveDecorator(CheeseDecorator(pizza)))
    print(f"{all_toppings.get_description()} = ${all_toppings.get_cost()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new PlainPizza();
        System.out.println(pizza.getDescription() + " = $" + pizza.getCost());

        Pizza cheesePizza = new CheeseDecorator(pizza);
        System.out.println(cheesePizza.getDescription() + " = $" + cheesePizza.getCost());

        Pizza cheeseOlive = new OliveDecorator(new CheeseDecorator(pizza));
        System.out.println(cheeseOlive.getDescription() + " = $" + cheeseOlive.getCost());

        Pizza allToppings = new MushroomDecorator(
            new OliveDecorator(new CheeseDecorator(pizza)));
        System.out.println(allToppings.getDescription() + " = $" + allToppings.getCost());
    }
}

interface Pizza {
    String getDescription();
    double getCost();
}

class PlainPizza implements Pizza {
    @Override
    public String getDescription() { return "Pizza"; }

    @Override
    public double getCost() { return 3.00; }
}

abstract class ToppingDecorator implements Pizza {
    protected final Pizza inner;

    public ToppingDecorator(Pizza inner) {
        this.inner = inner;
    }
}

class CheeseDecorator extends ToppingDecorator {
    public CheeseDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Cheese";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.50; }
}

class OliveDecorator extends ToppingDecorator {
    public OliveDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Olive";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.30; }
}

class MushroomDecorator extends ToppingDecorator {
    public MushroomDecorator(Pizza inner) { super(inner); }

    @Override
    public String getDescription() {
        return inner.getDescription() + " + Mushroom";
    }

    @Override
    public double getCost() { return inner.getCost() + 0.40; }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Pizza {
public:
    virtual string getDescription() = 0;
    virtual double getCost() = 0;
    virtual ~Pizza() = default;
};

class PlainPizza : public Pizza {
public:
    string getDescription() override { return "Pizza"; }
    double getCost() override { return 3.00; }
};

class ToppingDecorator : public Pizza {
protected:
    Pizza* inner;
public:
    ToppingDecorator(Pizza* inner) : inner(inner) {}
};

class CheeseDecorator : public ToppingDecorator {
public:
    CheeseDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Cheese"; }
    double getCost() override { return inner->getCost() + 0.50; }
};

class OliveDecorator : public ToppingDecorator {
public:
    OliveDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Olive"; }
    double getCost() override { return inner->getCost() + 0.30; }
};

class MushroomDecorator : public ToppingDecorator {
public:
    MushroomDecorator(Pizza* inner) : ToppingDecorator(inner) {}

    string getDescription() override { return inner->getDescription() + " + Mushroom"; }
    double getCost() override { return inner->getCost() + 0.40; }
};

int main() {
    cout << fixed << setprecision(1);
    PlainPizza plain;
    Pizza* pizza = &plain;
    cout << pizza->getDescription() << " = $" << pizza->getCost() << endl;

    CheeseDecorator cheesePizza(pizza);
    cout << cheesePizza.getDescription() << " = $" << cheesePizza.getCost() << endl;

    CheeseDecorator cheeseForOlive(pizza);
    OliveDecorator cheeseOlive(&cheeseForOlive);
    cout << cheeseOlive.getDescription() << " = $" << cheeseOlive.getCost() << endl;

    CheeseDecorator cheeseForAll(pizza);
    OliveDecorator oliveForAll(&cheeseForAll);
    MushroomDecorator allToppings(&oliveForAll);
    cout << allToppings.getDescription() << " = $" << allToppings.getCost() << endl;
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
        Pizza pizza = new PlainPizza();
        Console.WriteLine(pizza.GetDescription() + " = $" + pizza.GetCost().ToString("F1"));

        Pizza cheesePizza = new CheeseDecorator(pizza);
        Console.WriteLine(cheesePizza.GetDescription() + " = $" + cheesePizza.GetCost().ToString("F1"));

        Pizza cheeseOlive = new OliveDecorator(new CheeseDecorator(pizza));
        Console.WriteLine(cheeseOlive.GetDescription() + " = $" + cheeseOlive.GetCost().ToString("F1"));

        Pizza allToppings = new MushroomDecorator(
            new OliveDecorator(new CheeseDecorator(pizza)));
        Console.WriteLine(allToppings.GetDescription() + " = $" + allToppings.GetCost().ToString("F1"));
    }
}

public interface Pizza
{
    string GetDescription();
    double GetCost();
}

public class PlainPizza : Pizza
{
    public string GetDescription() { return "Pizza"; }

    public double GetCost() { return 3.00; }
}

public abstract class ToppingDecorator : Pizza
{
    protected readonly Pizza inner;

    public ToppingDecorator(Pizza inner)
    {
        this.inner = inner;
    }

    public abstract string GetDescription();

    public abstract double GetCost();
}

public class CheeseDecorator : ToppingDecorator
{
    public CheeseDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Cheese";
    }

    public override double GetCost() { return inner.GetCost() + 0.50; }
}

public class OliveDecorator : ToppingDecorator
{
    public OliveDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Olive";
    }

    public override double GetCost() { return inner.GetCost() + 0.30; }
}

public class MushroomDecorator : ToppingDecorator
{
    public MushroomDecorator(Pizza inner) : base(inner) { }

    public override string GetDescription()
    {
        return inner.GetDescription() + " + Mushroom";
    }

    public override double GetCost() { return inner.GetCost() + 0.40; }
}
```

**go**

```go
package main

import "fmt"

type Pizza interface {
	GetDescription() string
	GetCost() float64
}

type PlainPizza struct{}

func (p *PlainPizza) GetDescription() string { return "Pizza" }

func (p *PlainPizza) GetCost() float64 { return 3.00 }

type ToppingDecorator struct {
	inner Pizza
}

type CheeseDecorator struct {
	ToppingDecorator
}

func NewCheeseDecorator(inner Pizza) *CheeseDecorator {
	return &CheeseDecorator{ToppingDecorator{inner: inner}}
}

func (d *CheeseDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Cheese"
}

func (d *CheeseDecorator) GetCost() float64 { return d.inner.GetCost() + 0.50 }

type OliveDecorator struct {
	ToppingDecorator
}

func NewOliveDecorator(inner Pizza) *OliveDecorator {
	return &OliveDecorator{ToppingDecorator{inner: inner}}
}

func (d *OliveDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Olive"
}

func (d *OliveDecorator) GetCost() float64 { return d.inner.GetCost() + 0.30 }

type MushroomDecorator struct {
	ToppingDecorator
}

func NewMushroomDecorator(inner Pizza) *MushroomDecorator {
	return &MushroomDecorator{ToppingDecorator{inner: inner}}
}

func (d *MushroomDecorator) GetDescription() string {
	return d.inner.GetDescription() + " + Mushroom"
}

func (d *MushroomDecorator) GetCost() float64 { return d.inner.GetCost() + 0.40 }

func main() {
	var pizza Pizza = &PlainPizza{}
	fmt.Printf("%s = $%.1f\n", pizza.GetDescription(), pizza.GetCost())

	var cheesePizza Pizza = NewCheeseDecorator(pizza)
	fmt.Printf("%s = $%.1f\n", cheesePizza.GetDescription(), cheesePizza.GetCost())

	var cheeseOlive Pizza = NewOliveDecorator(NewCheeseDecorator(pizza))
	fmt.Printf("%s = $%.1f\n", cheeseOlive.GetDescription(), cheeseOlive.GetCost())

	var allToppings Pizza = NewMushroomDecorator(
		NewOliveDecorator(NewCheeseDecorator(pizza)))
	fmt.Printf("%s = $%.1f\n", allToppings.GetDescription(), allToppings.GetCost())
}
```

Output:

**java**

```java
Pizza = $3.0
Pizza + Cheese = $3.5
Pizza + Cheese + Olive = $3.8
Pizza + Cheese + Olive + Mushroom = $4.2
```

---

#### What We Achieved

- **Dynamic layering** Toppings stack and combine freely at runtime
- **Modular design** Each decorator handles exactly one topping and nothing else
- **No class explosion** 3 toppings need 5 classes total, not 7 combination subclasses
- **Open/Closed Principle** Add a new topping by writing one new class, nothing existing changes
- **Flexible ordering** Any topping in any order is possible with zero extra code

---

## 5. Practical Example: Tea Customization System

To see the Decorator pattern in a different setting, let's build a tea ordering system. Start with a plain tea and stack add-ons on top each one contributing its own price and description.

![image.png](../images/decorator/1778245787406-e4c0d2d8.png)

##### Implementation

**javascript**

```javascript
interface Tea {
    double getCost();
    String getDescription();
}

class PlainTea implements Tea {
    @Override
    public double getCost() { return 1.00; }

    @Override
    public String getDescription() { return "Plain Tea"; }
}

abstract class TeaDecorator implements Tea {
    protected final Tea inner;
    public TeaDecorator(Tea inner) { this.inner = inner; }
}

class LemonDecorator extends TeaDecorator {
    public LemonDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.20; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Lemon"; }
}

class HoneyDecorator extends TeaDecorator {
    public HoneyDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.30; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Honey"; }
}

class MintDecorator extends TeaDecorator {
    public MintDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.25; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Mint"; }
}

public class TeaShopDemo {
    public static void main(String[] args) {
        Tea order1 = new PlainTea();
        System.out.printf("Order 1: %s | $%.2f%n",
            order1.getDescription(), order1.getCost());

        Tea order2 = new HoneyDecorator(new LemonDecorator(new PlainTea()));
        System.out.printf("Order 2: %s | $%.2f%n",
            order2.getDescription(), order2.getCost());

        Tea order3 = new MintDecorator(
            new HoneyDecorator(new HoneyDecorator(new PlainTea())));
        System.out.printf("Order 3: %s | $%.2f%n",
            order3.getDescription(), order3.getCost());
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Tea(ABC):
    @abstractmethod
    def get_cost(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class PlainTea(Tea):
    def get_cost(self):
        return 1.00

    def get_description(self):
        return "Plain Tea"


class TeaDecorator(Tea):
    def __init__(self, inner):
        self.inner = inner


class LemonDecorator(TeaDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_cost(self):
        return self.inner.get_cost() + 0.20

    def get_description(self):
        return f"{self.inner.get_description()}, Lemon"


class HoneyDecorator(TeaDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_cost(self):
        return self.inner.get_cost() + 0.30

    def get_description(self):
        return f"{self.inner.get_description()}, Honey"


class MintDecorator(TeaDecorator):
    def __init__(self, inner):
        super().__init__(inner)

    def get_cost(self):
        return self.inner.get_cost() + 0.25

    def get_description(self):
        return f"{self.inner.get_description()}, Mint"


if __name__ == "__main__":
    order1 = PlainTea()
    print(f"Order 1: {order1.get_description()} | ${order1.get_cost():.2f}")

    order2 = HoneyDecorator(LemonDecorator(PlainTea()))
    print(f"Order 2: {order2.get_description()} | ${order2.get_cost():.2f}")

    order3 = MintDecorator(HoneyDecorator(HoneyDecorator(PlainTea())))
    print(f"Order 3: {order3.get_description()} | ${order3.get_cost():.2f}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Tea order1 = new PlainTea();
        System.out.printf("Order 1: %s | $%.2f%n",
            order1.getDescription(), order1.getCost());

        Tea order2 = new HoneyDecorator(new LemonDecorator(new PlainTea()));
        System.out.printf("Order 2: %s | $%.2f%n",
            order2.getDescription(), order2.getCost());

        Tea order3 = new MintDecorator(
            new HoneyDecorator(new HoneyDecorator(new PlainTea())));
        System.out.printf("Order 3: %s | $%.2f%n",
            order3.getDescription(), order3.getCost());
    }
}

interface Tea {
    double getCost();
    String getDescription();
}

class PlainTea implements Tea {
    @Override
    public double getCost() { return 1.00; }

    @Override
    public String getDescription() { return "Plain Tea"; }
}

abstract class TeaDecorator implements Tea {
    protected final Tea inner;
    public TeaDecorator(Tea inner) { this.inner = inner; }
}

class LemonDecorator extends TeaDecorator {
    public LemonDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.20; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Lemon"; }
}

class HoneyDecorator extends TeaDecorator {
    public HoneyDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.30; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Honey"; }
}

class MintDecorator extends TeaDecorator {
    public MintDecorator(Tea inner) { super(inner); }

    @Override
    public double getCost() { return inner.getCost() + 0.25; }

    @Override
    public String getDescription() { return inner.getDescription() + ", Mint"; }
}
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Tea {
public:
    virtual double getCost() = 0;
    virtual string getDescription() = 0;
    virtual ~Tea() = default;
};

class PlainTea : public Tea {
public:
    double getCost() override { return 1.00; }
    string getDescription() override { return "Plain Tea"; }
};

class TeaDecorator : public Tea {
protected:
    Tea* inner;
public:
    TeaDecorator(Tea* inner) : inner(inner) {}
};

class LemonDecorator : public TeaDecorator {
public:
    LemonDecorator(Tea* inner) : TeaDecorator(inner) {}

    double getCost() override { return inner->getCost() + 0.20; }
    string getDescription() override { return inner->getDescription() + ", Lemon"; }
};

class HoneyDecorator : public TeaDecorator {
public:
    HoneyDecorator(Tea* inner) : TeaDecorator(inner) {}

    double getCost() override { return inner->getCost() + 0.30; }
    string getDescription() override { return inner->getDescription() + ", Honey"; }
};

class MintDecorator : public TeaDecorator {
public:
    MintDecorator(Tea* inner) : TeaDecorator(inner) {}

    double getCost() override { return inner->getCost() + 0.25; }
    string getDescription() override { return inner->getDescription() + ", Mint"; }
};

int main() {
    cout << fixed << setprecision(2);

    PlainTea plain1;
    Tea* order1 = &plain1;
    cout << "Order 1: " << order1->getDescription() << " | $" << order1->getCost() << endl;

    PlainTea plain2;
    LemonDecorator lemon2(&plain2);
    HoneyDecorator order2(&lemon2);
    cout << "Order 2: " << order2.getDescription() << " | $" << order2.getCost() << endl;

    PlainTea plain3;
    HoneyDecorator honey3a(&plain3);
    HoneyDecorator honey3b(&honey3a);
    MintDecorator order3(&honey3b);
    cout << "Order 3: " << order3.getDescription() << " | $" << order3.getCost() << endl;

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
        Tea order1 = new PlainTea();
        Console.WriteLine("Order 1: " + order1.GetDescription() + " | $" + order1.GetCost().ToString("F2"));

        Tea order2 = new HoneyDecorator(new LemonDecorator(new PlainTea()));
        Console.WriteLine("Order 2: " + order2.GetDescription() + " | $" + order2.GetCost().ToString("F2"));

        Tea order3 = new MintDecorator(
            new HoneyDecorator(new HoneyDecorator(new PlainTea())));
        Console.WriteLine("Order 3: " + order3.GetDescription() + " | $" + order3.GetCost().ToString("F2"));
    }
}

public interface Tea
{
    double GetCost();
    string GetDescription();
}

public class PlainTea : Tea
{
    public double GetCost() { return 1.00; }

    public string GetDescription() { return "Plain Tea"; }
}

public abstract class TeaDecorator : Tea
{
    protected readonly Tea inner;

    public TeaDecorator(Tea inner) { this.inner = inner; }

    public abstract double GetCost();

    public abstract string GetDescription();
}

public class LemonDecorator : TeaDecorator
{
    public LemonDecorator(Tea inner) : base(inner) { }

    public override double GetCost() { return inner.GetCost() + 0.20; }

    public override string GetDescription() { return inner.GetDescription() + ", Lemon"; }
}

public class HoneyDecorator : TeaDecorator
{
    public HoneyDecorator(Tea inner) : base(inner) { }

    public override double GetCost() { return inner.GetCost() + 0.30; }

    public override string GetDescription() { return inner.GetDescription() + ", Honey"; }
}

public class MintDecorator : TeaDecorator
{
    public MintDecorator(Tea inner) : base(inner) { }

    public override double GetCost() { return inner.GetCost() + 0.25; }

    public override string GetDescription() { return inner.GetDescription() + ", Mint"; }
}
```

**go**

```go
package main

import "fmt"

type Tea interface {
	GetCost() float64
	GetDescription() string
}

type PlainTea struct{}

func (t *PlainTea) GetCost() float64 { return 1.00 }

func (t *PlainTea) GetDescription() string { return "Plain Tea" }

type TeaDecorator struct {
	inner Tea
}

type LemonDecorator struct {
	TeaDecorator
}

func NewLemonDecorator(inner Tea) *LemonDecorator {
	return &LemonDecorator{TeaDecorator{inner: inner}}
}

func (d *LemonDecorator) GetCost() float64 { return d.inner.GetCost() + 0.20 }

func (d *LemonDecorator) GetDescription() string { return d.inner.GetDescription() + ", Lemon" }

type HoneyDecorator struct {
	TeaDecorator
}

func NewHoneyDecorator(inner Tea) *HoneyDecorator {
	return &HoneyDecorator{TeaDecorator{inner: inner}}
}

func (d *HoneyDecorator) GetCost() float64 { return d.inner.GetCost() + 0.30 }

func (d *HoneyDecorator) GetDescription() string { return d.inner.GetDescription() + ", Honey" }

type MintDecorator struct {
	TeaDecorator
}

func NewMintDecorator(inner Tea) *MintDecorator {
	return &MintDecorator{TeaDecorator{inner: inner}}
}

func (d *MintDecorator) GetCost() float64 { return d.inner.GetCost() + 0.25 }

func (d *MintDecorator) GetDescription() string { return d.inner.GetDescription() + ", Mint" }

func main() {
	var order1 Tea = &PlainTea{}
	fmt.Printf("Order 1: %s | $%.2f\n",
		order1.GetDescription(), order1.GetCost())

	var order2 Tea = NewHoneyDecorator(NewLemonDecorator(&PlainTea{}))
	fmt.Printf("Order 2: %s | $%.2f\n",
		order2.GetDescription(), order2.GetCost())

	var order3 Tea = NewMintDecorator(
		NewHoneyDecorator(NewHoneyDecorator(&PlainTea{})))
	fmt.Printf("Order 3: %s | $%.2f\n",
		order3.GetDescription(), order3.GetCost())
}
```

**java**

```java

Order 1: Plain Tea | $1.00
Order 2: Plain Tea, Lemon, Honey | $1.50
Order 3: Plain Tea, Honey, Honey, Mint | $1.85
```

Notice how`HoneyDecorator`is applied twice in Order 3. Each decorator is completely independent wrapping the same one twice simply adds its cost again. With inheritance you would need a`DoubleHoneyMintTea`class. With Decorator you just wrap it twice.
