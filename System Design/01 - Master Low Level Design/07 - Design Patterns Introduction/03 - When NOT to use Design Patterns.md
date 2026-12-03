# When NOT to Use Design Patterns

*Master Low Level Design › Design Patterns Introduction*

Source: https://algorithmxlr8.io/lld/when-not-to-use-design-patterns

Every engineer who has just learned design patterns goes through the same phase. Suddenly every class needs a factory, every branch needs a strategy, and every object creation needs a builder.

This is not a character flaw. It is what happens when a new tool feels powerful and you want to use it everywhere. The problem is that patterns are supposed to solve recurring structural problems, not decorate code that was already fine.

A pattern applied where it is not needed does not make code more professional. It makes it harder to read, harder to change, and harder for the next engineer to trust.

This lesson is about the other half of learning patterns: knowing when to leave them on the shelf.

> A design pattern that solves no real problem is not architecture, it is just extra code standing between you and the answer.

---

## 1. The Pattern Happy Phase

Once you can name a pattern, you start seeing it everywhere, whether it belongs there or not.

![Decision flow contrasting applying a pattern to every problem versus checking the fit first](../images/when-not-to-use-design-patterns/1783499287605-909496355.png)

#### Real World Analogy

Imagine a carpenter who just learned to use a router. Suddenly every joint in every project gets routed, even the ones a simple butt joint would have handled fine.

The tool is not wrong. The judgment about when to reach for it is what is missing.

#### How This Shows Up In Code

A junior to mid level engineer reads about the Strategy pattern on Monday. By Friday, every if or switch statement in the codebase has been rewritten as a family of strategy classes.

None of those branches were ever going to grow past two or three cases. The refactor added files, added indirection, and added nothing else.

> **Why this happens**
> 
> Patterns are memorable and satisfying to apply. Restraint is not memorable. That asymmetry is why overuse is so common early in a career.

#### A Related Trap: Prestige Over Judgment

Some engineers reach for a pattern because it signals seniority, not because the problem needs it. A pull request full of interfaces and factories can look impressive to a less experienced reviewer.

That impression fades fast once someone has to actually extend or debug the code. Prestige is not a design goal, and code should never be optimized for how clever it looks in a diff.

---

## 2. What A Pattern Is Actually Paying For

Every pattern is a trade. You give up some directness and simplicity, and in exchange you are supposed to get flexibility, testability, or clarity that you will actually use.

![Diagram showing the cost paid now against the benefit promised later, and whether that benefit ever gets used](../images/when-not-to-use-design-patterns/1783499290645-448575929.png)

#### The Trade In Plain Terms

- You add an interface and one or more implementing classes.
- You add a layer of indirection between the caller and the real work.
- You add new vocabulary a reader has to learn before the code makes sense.
- In exchange, you are supposed to gain the ability to swap, extend, or test something independently.

If that exchange does not happen, if nothing ever gets swapped, extended, or tested independently, you paid the cost and got nothing back.

#### The Test That Matters

Ask what this pattern lets you do that a plain function or a plain if statement could not. If the honest answer is nothing, the pattern is decoration.

#### A Simple Mental Model

Think of every pattern as a loan. You are borrowing readability today against a promise of flexibility later.

A loan you never draw on is still debt. The interest is paid by every engineer who has to read the extra layer before they can trust what the code does.

---

## 3. Example: Strategy For Two Options That Will Never Change

The Strategy pattern earns its keep when the set of behaviors is genuinely open ended, chosen at runtime, and likely to grow.

#### A Pattern That Adds Nothing

Consider a shipping cost calculator that only ever has two modes, standard and express. Nobody on the roadmap is planning a third mode.

Wrapping that in a ShippingStrategy interface with StandardShippingStrategy and ExpressShippingStrategy classes plus a context object turns a two line if statement into five files.

**javascript**

```javascript
// Pattern heavy version for two options that never change
class ShippingStrategy {
  calculate(amount) { throw new Error('not implemented'); }
}

class StandardShippingStrategy extends ShippingStrategy {
  calculate(amount) { return amount > 50 ? 0 : 5; }
}

class ExpressShippingStrategy extends ShippingStrategy {
  calculate(amount) { return 15; }
}

class ShippingContext {
  constructor(strategy) { this.strategy = strategy; }
  cost(amount) { return this.strategy.calculate(amount); }
}

const context = new ShippingContext(new StandardShippingStrategy());
console.log(context.cost(60));
```

**python**

```python
# Pattern heavy version for two options that never change
class ShippingStrategy:
    def calculate(self, amount):
        raise NotImplementedError


class StandardShippingStrategy(ShippingStrategy):
    def calculate(self, amount):
        return 0.0 if amount > 50 else 5.0


class ExpressShippingStrategy(ShippingStrategy):
    def calculate(self, amount):
        return 15.0


class ShippingContext:
    def __init__(self, strategy):
        self.strategy = strategy

    def cost(self, amount):
        return self.strategy.calculate(amount)


if __name__ == "__main__":
    context = ShippingContext(StandardShippingStrategy())
    print(context.cost(60))
```

**java**

```java
// Pattern heavy version for two options that never change
public class Main {
    public static void main(String[] args) {
        ShippingContext context = new ShippingContext(new StandardShippingStrategy());
        System.out.println(context.cost(60));
    }
}

interface ShippingStrategy {
    double calculate(double amount);
}

class StandardShippingStrategy implements ShippingStrategy {
    public double calculate(double amount) { return amount > 50 ? 0 : 5; }
}

class ExpressShippingStrategy implements ShippingStrategy {
    public double calculate(double amount) { return 15; }
}

class ShippingContext {
    private final ShippingStrategy strategy;
    ShippingContext(ShippingStrategy strategy) { this.strategy = strategy; }
    double cost(double amount) { return strategy.calculate(amount); }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>

class ShippingStrategy {
public:
    virtual double calculate(double amount) const = 0;
    virtual ~ShippingStrategy() = default;
};

class StandardShippingStrategy : public ShippingStrategy {
public:
    double calculate(double amount) const override { return amount > 50 ? 0 : 5; }
};

class ExpressShippingStrategy : public ShippingStrategy {
public:
    double calculate(double amount) const override { return 15; }
};

class ShippingContext {
    std::unique_ptr<ShippingStrategy> strategy;
public:
    explicit ShippingContext(std::unique_ptr<ShippingStrategy> strategy) : strategy(std::move(strategy)) {}
    double cost(double amount) const { return strategy->calculate(amount); }
};

int main() {
    ShippingContext context(std::make_unique<StandardShippingStrategy>());
    std::cout << std::fixed << std::setprecision(1) << context.cost(60) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface ShippingStrategy
{
    double Calculate(double amount);
}

class StandardShippingStrategy : ShippingStrategy
{
    public double Calculate(double amount) { return amount > 50 ? 0 : 5; }
}

class ExpressShippingStrategy : ShippingStrategy
{
    public double Calculate(double amount) { return 15; }
}

class ShippingContext
{
    private readonly ShippingStrategy strategy;
    public ShippingContext(ShippingStrategy strategy) { this.strategy = strategy; }
    public double Cost(double amount) { return strategy.Calculate(amount); }
}

public class Program
{
    public static void Main(string[] args)
    {
        ShippingContext context = new ShippingContext(new StandardShippingStrategy());
        Console.WriteLine(context.Cost(60).ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import "fmt"

type ShippingStrategy interface {
	Calculate(amount float64) float64
}

type StandardShippingStrategy struct{}

func (s StandardShippingStrategy) Calculate(amount float64) float64 {
	if amount > 50 {
		return 0
	}
	return 5
}

type ExpressShippingStrategy struct{}

func (s ExpressShippingStrategy) Calculate(amount float64) float64 {
	return 15
}

type ShippingContext struct {
	strategy ShippingStrategy
}

func NewShippingContext(strategy ShippingStrategy) *ShippingContext {
	return &ShippingContext{strategy: strategy}
}

func (c *ShippingContext) Cost(amount float64) float64 {
	return c.strategy.Calculate(amount)
}

func main() {
	context := NewShippingContext(StandardShippingStrategy{})
	fmt.Printf("%.1f\n", context.Cost(60))
}

```

#### The Direct Version Doing The Same Job

A single function with a plain conditional says exactly the same thing in a fraction of the lines, and a new engineer understands it in seconds.

**javascript**

```javascript
// Direct version, same behavior
function shippingCost(mode, amount) {
  if (mode === 'express') return 15;
  return amount > 50 ? 0 : 5;
}

console.log(shippingCost('standard', 60));
```

**python**

```python
# Direct version, same behavior
def shipping_cost(mode, amount):
    if mode == "express":
        return 15.0
    return 0.0 if amount > 50 else 5.0


if __name__ == "__main__":
    print(shipping_cost("standard", 60))
```

**java**

```java
// Direct version, same behavior
public class Main {
    static double shippingCost(String mode, double amount) {
        if (mode.equals("express")) return 15;
        return amount > 50 ? 0 : 5;
    }

    public static void main(String[] args) {
        System.out.println(shippingCost("standard", 60));
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>

// Direct version, same behavior
double shippingCost(const std::string& mode, double amount) {
    if (mode == "express") return 15;
    return amount > 50 ? 0 : 5;
}

int main() {
    std::cout << std::fixed << std::setprecision(1) << shippingCost("standard", 60) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static double ShippingCost(string mode, double amount)
    {
        if (mode.Equals("express")) return 15;
        return amount > 50 ? 0 : 5;
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(ShippingCost("standard", 60).ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import "fmt"

func shippingCost(mode string, amount float64) float64 {
	if mode == "express" {
		return 15
	}
	if amount > 50 {
		return 0
	}
	return 5
}

func main() {
	fmt.Printf("%.1f\n", shippingCost("standard", 60))
}

```

If a third or fourth shipping mode shows up later, that is the moment to consider Strategy, not before it.

---

## 4. Example: Factory For A Class With One Constructor

A Factory pattern earns its keep when creating an object is genuinely complicated, when the concrete type depends on runtime input, or when construction needs to be hidden from callers.

![Diagram comparing a class wrapped in an unnecessary factory against calling its constructor directly](../images/when-not-to-use-design-patterns/1783499292145-714425823.png)

#### A Pattern That Adds Nothing

A class with a single straightforward constructor does not need a factory. Wrapping it in one just renames "new" and adds a hop.

**javascript**

```javascript
// Pattern heavy version for a class with one constructor
class Invoice {
  constructor(id, amount) {
    this.id = id;
    this.amount = amount;
  }
}

class InvoiceFactory {
  static create(id, amount) {
    return new Invoice(id, amount);
  }
}

const invoice = InvoiceFactory.create('INV-1', 200);
```

**python**

```python
# Pattern heavy version for a class with one constructor
class Invoice:
    def __init__(self, id_, amount):
        self.id = id_
        self.amount = amount


class InvoiceFactory:
    @staticmethod
    def create(id_, amount):
        return Invoice(id_, amount)


if __name__ == "__main__":
    invoice = InvoiceFactory.create("INV-1", 200.0)
    print(f"Created invoice {invoice.id} for {invoice.amount}")
```

**java**

```java
// Pattern heavy version for a class with one constructor
public class Main {
    public static void main(String[] args) {
        Invoice invoice = InvoiceFactory.create("INV-1", 200);
        System.out.println("Created invoice " + invoice.id + " for " + invoice.amount);
    }
}

class Invoice {
    String id;
    double amount;
    Invoice(String id, double amount) {
        this.id = id;
        this.amount = amount;
    }
}

class InvoiceFactory {
    static Invoice create(String id, double amount) {
        return new Invoice(id, amount);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <utility>

// Pattern heavy version for a class with one constructor
class Invoice {
public:
    std::string id;
    double amount;
    Invoice(std::string id, double amount) : id(std::move(id)), amount(amount) {}
};

class InvoiceFactory {
public:
    static Invoice create(const std::string& id, double amount) {
        return Invoice(id, amount);
    }
};

int main() {
    Invoice invoice = InvoiceFactory::create("INV-1", 200);
    std::cout << "Created invoice " << invoice.id << " for " << std::fixed << std::setprecision(1) << invoice.amount << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Invoice
{
    public string Id;
    public double Amount;
    public Invoice(string id, double amount)
    {
        Id = id;
        Amount = amount;
    }
}

class InvoiceFactory
{
    public static Invoice Create(string id, double amount)
    {
        return new Invoice(id, amount);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Invoice invoice = InvoiceFactory.Create("INV-1", 200);
        Console.WriteLine("Created invoice " + invoice.Id + " for " + invoice.Amount.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import "fmt"

type Invoice struct {
	ID     string
	Amount float64
}

func NewInvoice(id string, amount float64) *Invoice {
	return &Invoice{ID: id, Amount: amount}
}

type InvoiceFactory struct{}

func (InvoiceFactory) Create(id string, amount float64) *Invoice {
	return NewInvoice(id, amount)
}

func main() {
	invoice := InvoiceFactory{}.Create("INV-1", 200)
	fmt.Printf("Created invoice %s for %.1f\n", invoice.ID, invoice.Amount)
}

```

#### The Direct Version Doing The Same Job

Calling the constructor directly is exactly as safe and exactly as readable, minus one class and one indirection hop.

**javascript**

```javascript
// Direct version, same behavior
class Invoice {
  constructor(id, amount) {
    this.id = id;
    this.amount = amount;
  }
}

const invoice = new Invoice('INV-1', 200);
```

**python**

```python
# Direct version, same behavior
class Invoice:
    def __init__(self, id_, amount):
        self.id = id_
        self.amount = amount


if __name__ == "__main__":
    invoice = Invoice("INV-1", 200.0)
    print(f"Created invoice {invoice.id} for {invoice.amount}")
```

**java**

```java
// Direct version, same behavior
public class Main {
    public static void main(String[] args) {
        Invoice invoice = new Invoice("INV-1", 200);
        System.out.println("Created invoice " + invoice.id + " for " + invoice.amount);
    }
}

class Invoice {
    String id;
    double amount;
    Invoice(String id, double amount) {
        this.id = id;
        this.amount = amount;
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <utility>

// Direct version, same behavior
class Invoice {
public:
    std::string id;
    double amount;
    Invoice(std::string id, double amount) : id(std::move(id)), amount(amount) {}
};

int main() {
    Invoice invoice("INV-1", 200);
    std::cout << "Created invoice " << invoice.id << " for " << std::fixed << std::setprecision(1) << invoice.amount << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Invoice
{
    public string Id;
    public double Amount;
    public Invoice(string id, double amount)
    {
        Id = id;
        Amount = amount;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Invoice invoice = new Invoice("INV-1", 200);
        Console.WriteLine("Created invoice " + invoice.Id + " for " + invoice.Amount.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import "fmt"

type Invoice struct {
	ID     string
	Amount float64
}

func NewInvoice(id string, amount float64) *Invoice {
	return &Invoice{ID: id, Amount: amount}
}

func main() {
	invoice := NewInvoice("INV-1", 200)
	fmt.Printf("Created invoice %s for %.1f\n", invoice.ID, invoice.Amount)
}

```

A factory becomes worth it once construction involves choosing between several concrete types, reading configuration, or hiding a complex build sequence. A single constructor never needed one.

The same logic applies to Abstract Factory, Builder, and every other creational pattern. The question is always whether construction itself is the hard part of the problem, not whether a pattern exists that could technically wrap it.

---

## 5. Seeing The Difference

The diagram below lines up a plain function call next to a fully patterned version of the same notification feature. Both send a single email. Only one of them needs to exist.

![Direct solution next to an unnecessarily pattern heavy solution for the same task](../images/when-not-to-use-design-patterns/1783494343451-34660400.png)

Notice that the pattern heavy side has more boxes and more arrows for identical behavior. Every extra box is something a future reader has to hold in their head before they can trust the code.

---

## 6. The Real Cost Of Premature Pattern Application

The cost of an unnecessary pattern rarely shows up as a bug. It shows up as friction that accumulates quietly over months.

#### Harder To Read

A reader has to trace through an interface, an implementation, and a context object to find behavior that used to be one function away.

#### Harder To Onboard

New engineers spend their first weeks learning the shape of your abstractions instead of learning the actual business problem the code solves.

#### More Moving Parts

Every extra class is one more place a bug can hide, one more file to keep in sync, and one more thing that has to be updated when requirements shift.

#### False Sense Of Flexibility

Teams often believe a pattern has made their code future proof, then discover the actual future requirement does not fit the abstraction they built and has to be worked around anyway.

| Cost | What It Looks Like In Practice |
|---|---|
| Reading tax | Following one behavior across three or four files instead of one |
| Onboarding tax | New hires learn your abstractions before they learn the domain |
| Change tax | A small requirement tweak now touches an interface and every implementer |
| Trust tax | Reviewers assume the pattern must be load bearing and hesitate to simplify it |

#### Compounding Over Time

None of these costs is dramatic on its own. A single unnecessary factory or strategy rarely sinks a project by itself.

The damage comes from compounding. A codebase with dozens of small, unearned abstractions becomes slow to work in long before anyone can point to a single cause.

![Diagram showing reading, onboarding, change, and trust costs compounding into a codebase that is slow to work in](../images/when-not-to-use-design-patterns/1783499293601-456866585.png)

---

## 7. Telling A Real Problem From A Decorated One

Before reaching for a pattern, ask what would actually break or get harder without it.

![Decision flow showing whether to keep simple direct code or let the pattern earn its place](../images/when-not-to-use-design-patterns/1783499295335-439868891.png)

#### Questions Worth Asking

1. Will there realistically be more than two or three variants of this behavior within the next year, not in theory but on the actual roadmap?
2. Does this object get created in more than one place, with different concrete types chosen at runtime?
3. Is construction genuinely complex, involving multiple steps, optional pieces, or validation that would otherwise be duplicated?
4. Will a test need to substitute a fake implementation for this specific piece and nothing else?
5. Does removing the pattern and inlining the logic make the code harder to follow, not easier?

If most of the honest answers are no, the code you have right now, before any pattern was added, is probably the right amount of structure.

#### A Useful Reversal

Instead of asking "which pattern fits this problem," try writing the simplest version first. Only reach for a pattern when the simple version visibly strains under real, current requirements.

> **The reversal in one line**
> 
> Let the pain justify the pattern. Do not let the pattern go looking for pain to justify itself.

This reversal also makes code review easier. A pull request that adds a pattern alongside the requirement that forced it is far easier to trust than one that adds a pattern speculatively.

---

## 8. Signs You Are Overapplying A Pattern

#### What This Looks Like Day To Day

These signals show up during code review and during day to day maintenance, often before anyone names the actual problem.

- You can describe the pattern in the code, but nobody can describe the problem it was solving.
- There is exactly one implementation of an interface that was meant to support many.
- A reviewer asks "why is this a class" and the honest answer is "it felt more proper."
- Adding a genuinely new case still requires touching three files instead of one, because the abstraction guessed the wrong axis of change.
- Removing the pattern and inlining the code makes the diff smaller and the behavior identical.

> 🧪 **A Quick Gut Check**
> 
> Delete the interface in your head and imagine calling the concrete class directly. If nothing about the call site, the tests, or the readability gets worse, the interface was not paying rent.

---

## 9. A Grounded Checklist Before Reaching For A Pattern

Use this checklist as a short pause before committing to a pattern, not as a ritual to justify one you already decided to use.

1. Name the concrete pain the pattern removes, in one sentence, without naming the pattern itself.
2. Confirm there are at least two real variants today, or a near certain third one on the roadmap.
3. Confirm the abstraction lines up with the axis that actually changes, not just any axis that could theoretically change.
4. Estimate the number of new files and interfaces the pattern introduces, and ask if that count is proportional to the problem.
5. Check whether a plain function, a plain conditional, or a plain constructor call would read just as clearly.
6. Ask a teammate unfamiliar with the change to read both versions and say which one they would rather maintain.

**✅ Pros**

- Patterns applied where they fit make future variation cheap and predictable.
- A shared vocabulary of patterns speeds up communication among engineers who already know them.
- The right pattern in the right place reduces duplicated logic.

**❌ Cons**

- Patterns applied where they do not fit add files and indirection with no payoff.
- Unused flexibility is a maintenance cost that never gets cashed in.
- Overapplied patterns slow down onboarding and code review.

#### Revisit The Decision Later

A pattern that earned its place a year ago can stop earning it. Requirements shrink, variants get retired, and an abstraction that once tracked three real cases can end up tracking one.

> **Treat this as ongoing**
> 
> Reviewing whether an old pattern still earns its complexity deserves the same attention as deciding whether to add a new one.

---

## 10. Closing Thoughts

Design patterns are answers to problems that show up repeatedly across codebases. They are not a checklist to complete or a signal of seniority.

The engineers who use patterns well are not the ones who apply the most of them. They are the ones who can point at the exact pain a pattern removes, and who are just as comfortable deleting a pattern that stopped earning its place.

#### Practical Takeaway

Write the direct, boring version first. Reach for a pattern only when that direct version visibly struggles under real requirements, not hypothetical ones.

Simple code that does the job is not a missed opportunity for architecture. It is the architecture, until the day it genuinely is not enough.
