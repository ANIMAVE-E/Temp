# Open for Extension, Closed for Modification

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/open-closed-extensibility

The SOLID Principles module introduced the Open/Closed Principle briefly, open for extension, closed for modification.

This lesson comes back to it with the concrete extensibility techniques from the previous topic already in hand, and looks at what actually applying it looks like in real code.

By the end, you should be able to recognize a violation, fix it with a concrete technique, and know when strict adherence is not worth the ceremony.

> A module is open for extension when new behavior can be added, and closed for modification when adding that behavior never requires editing its existing, already tested code.

## 1. A Quick Recap of the Principle

Open for extension means new capability can always be added.

Closed for modification means adding that capability never requires reopening the class that already works.

Both halves sound abstract until you see them fail independently, so it helps to look at each in isolation first.

![A core class stays closed while a new subclass is added alongside it for extension, contrasted with directly editing the existing code](../images/open-closed-extensibility/1783512510527-599835362.png)

#### Why both halves matter together

Extension alone is easy, you can always add new capability by editing existing code. The principle is only interesting because it insists on extension without modification.

- Extension without closure is just ordinary code changes, nothing special.
- Closure without extension would mean a class that can never gain new capability at all, which is too rigid to be useful.
- The principle asks for both together, new capability, zero edits to what already works.

## 2. Why Modifying Existing Tested Code Is Risky

This is the actual reason the principle exists, not an abstract preference for clean code.

It is worth spending a moment on the mechanics of exactly how a small edit turns into a large incident.

Code that already works has, by definition, already been tested and trusted by whoever depends on it.

Every edit to that code reopens all of that trust at once, even if the edit is meant to only affect one narrow case.

This effect has a name worth remembering.

#### The blast radius problem

A one line change inside a shared method can silently affect every single caller of that method, not just the one you had in mind.

![A single one line edit inside a shared method reaching every caller of that method at once](../images/open-closed-extensibility/1783512515083-434859079.png)

> 🧪 **A real world near miss**
> 
> An engineer adds a new discount type by inserting a branch near the top of a pricing method. The new branch subtly changes float rounding for an unrelated case two branches down, and a customer is undercharged for weeks before anyone notices.

> **The core insight**
> 
> Adding new code next to existing code cannot break the existing code. Editing existing code always can, no matter how careful the edit looks.

## 3. Abstract Base Classes as an Extension Mechanism

This is the most direct, language level way to open a design for extension.

One classic way to satisfy Open/Closed is defining an abstract base class that captures the shared shape, letting each variant extend it independently.

![An abstract Discount base class with existing Percentage and Flat subclasses, and a new Seasonal subclass added later without touching the base or its siblings](../images/open-closed-extensibility/1783512516839-71591603.png)

**javascript**

```javascript
class Discount {
  apply(price) { throw new Error('not implemented'); }
}

class PercentageDiscount extends Discount {
  constructor(percent) { super(); this.percent = percent; }
  apply(price) { return price - (price * this.percent) / 100; }
}

class FlatDiscount extends Discount {
  constructor(amount) { super(); this.amount = amount; }
  apply(price) { return Math.max(0, price - this.amount); }
}
```

**python**

```python
class Discount:
    def apply(self, price):
        raise NotImplementedError


class PercentageDiscount(Discount):
    def __init__(self, percent):
        self.percent = percent

    def apply(self, price):
        return price - (price * self.percent) / 100


class FlatDiscount(Discount):
    def __init__(self, amount):
        self.amount = amount

    def apply(self, price):
        return max(0, price - self.amount)


if __name__ == "__main__":
    percentage = PercentageDiscount(10)
    flat = FlatDiscount(20)
    print(percentage.apply(200.0))  # 180.0
    print(flat.apply(200.0))        # 180.0
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Discount percentage = new PercentageDiscount(10);
        Discount flat = new FlatDiscount(20);
        System.out.println(percentage.apply(200)); // 180.0
        System.out.println(flat.apply(200));        // 180.0
    }
}

abstract class Discount {
    abstract double apply(double price);
}

class PercentageDiscount extends Discount {
    private final double percent;
    PercentageDiscount(double percent) { this.percent = percent; }
    double apply(double price) { return price - (price * percent) / 100; }
}

class FlatDiscount extends Discount {
    private final double amount;
    FlatDiscount(double amount) { this.amount = amount; }
    double apply(double price) { return Math.max(0, price - amount); }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <algorithm>
#include <memory>

class Discount {
public:
    virtual ~Discount() = default;
    virtual double apply(double price) const = 0;
};

class PercentageDiscount : public Discount {
public:
    explicit PercentageDiscount(double percent) : percent_(percent) {}
    double apply(double price) const override { return price - (price * percent_) / 100; }

private:
    double percent_;
};

class FlatDiscount : public Discount {
public:
    explicit FlatDiscount(double amount) : amount_(amount) {}
    double apply(double price) const override { return std::max(0.0, price - amount_); }

private:
    double amount_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    std::unique_ptr<Discount> percentage = std::make_unique<PercentageDiscount>(10);
    std::unique_ptr<Discount> flat = std::make_unique<FlatDiscount>(20);
    std::cout << percentage->apply(200) << std::endl; // 180.0
    std::cout << flat->apply(200) << std::endl;        // 180.0
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Discount
{
    public abstract double Apply(double price);
}

class PercentageDiscount : Discount
{
    private readonly double percent;

    public PercentageDiscount(double percent)
    {
        this.percent = percent;
    }

    public override double Apply(double price)
    {
        return price - (price * percent) / 100;
    }
}

class FlatDiscount : Discount
{
    private readonly double amount;

    public FlatDiscount(double amount)
    {
        this.amount = amount;
    }

    public override double Apply(double price)
    {
        return Math.Max(0, price - amount);
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        Discount percentage = new PercentageDiscount(10);
        Discount flat = new FlatDiscount(20);
        Console.WriteLine(Fmt(percentage.Apply(200)));
        Console.WriteLine(Fmt(flat.Apply(200)));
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

type Discount interface {
	apply(price float64) float64
}

type PercentageDiscount struct {
	percent float64
}

func NewPercentageDiscount(percent float64) *PercentageDiscount {
	return &PercentageDiscount{percent: percent}
}

func (d *PercentageDiscount) apply(price float64) float64 {
	return price - (price*d.percent)/100
}

type FlatDiscount struct {
	amount float64
}

func NewFlatDiscount(amount float64) *FlatDiscount {
	return &FlatDiscount{amount: amount}
}

func (d *FlatDiscount) apply(price float64) float64 {
	return math.Max(0, price-d.amount)
}

func main() {
	var percentage Discount = NewPercentageDiscount(10)
	var flat Discount = NewFlatDiscount(20)
	fmt.Printf("%.1f\n", percentage.apply(200))
	fmt.Printf("%.1f\n", flat.apply(200))
}

```

A new discount type becomes a new subclass. Discount itself, and every existing subclass, stays completely untouched.

That untouched guarantee is the entire point, not a side effect.

It is also what makes independent testing of PercentageDiscount and FlatDiscount possible without any shared setup.

## 4. Strategy Pattern as an Extension Mechanism

If Abstract Base Classes are the foundation, Strategy is the most common practical shape built on top of it.

Strategy is really the same idea applied specifically to swappable algorithms or behaviors chosen at runtime.

Instead of a class inheriting a fixed behavior, it holds a reference to a strategy object and delegates to it.

**javascript**

```javascript
class PriceCalculator {
  constructor(discountStrategy) { this.discountStrategy = discountStrategy; }
  finalPrice(price) { return this.discountStrategy.apply(price); }
}

const calculator = new PriceCalculator(new PercentageDiscount(10));
console.log(calculator.finalPrice(200)); // 180
```

**python**

```python
class Discount:
    def apply(self, price):
        raise NotImplementedError


class PercentageDiscount(Discount):
    def __init__(self, percent):
        self.percent = percent

    def apply(self, price):
        return price - (price * self.percent) / 100


class PriceCalculator:
    def __init__(self, discount_strategy):
        self.discount_strategy = discount_strategy

    def final_price(self, price):
        return self.discount_strategy.apply(price)


if __name__ == "__main__":
    calculator = PriceCalculator(PercentageDiscount(10))
    print(calculator.final_price(200))  # 180.0
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PriceCalculator calculator = new PriceCalculator(new PercentageDiscount(10));
        System.out.println(calculator.finalPrice(200)); // 180.0
    }
}

abstract class Discount {
    abstract double apply(double price);
}

class PercentageDiscount extends Discount {
    private final double percent;
    PercentageDiscount(double percent) { this.percent = percent; }
    double apply(double price) { return price - (price * percent) / 100; }
}

class PriceCalculator {
    private final Discount discountStrategy;
    PriceCalculator(Discount strategy) { this.discountStrategy = strategy; }
    double finalPrice(double price) { return discountStrategy.apply(price); }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>

class Discount {
public:
    virtual ~Discount() = default;
    virtual double apply(double price) const = 0;
};

class PercentageDiscount : public Discount {
public:
    explicit PercentageDiscount(double percent) : percent_(percent) {}
    double apply(double price) const override { return price - (price * percent_) / 100; }

private:
    double percent_;
};

class PriceCalculator {
public:
    explicit PriceCalculator(std::shared_ptr<Discount> strategy) : discountStrategy_(std::move(strategy)) {}
    double finalPrice(double price) const { return discountStrategy_->apply(price); }

private:
    std::shared_ptr<Discount> discountStrategy_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    PriceCalculator calculator(std::make_shared<PercentageDiscount>(10));
    std::cout << calculator.finalPrice(200) << std::endl; // 180.0
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Discount
{
    public abstract double Apply(double price);
}

class PercentageDiscount : Discount
{
    private readonly double percent;

    public PercentageDiscount(double percent)
    {
        this.percent = percent;
    }

    public override double Apply(double price)
    {
        return price - (price * percent) / 100;
    }
}

class PriceCalculator
{
    private readonly Discount discountStrategy;

    public PriceCalculator(Discount strategy)
    {
        this.discountStrategy = strategy;
    }

    public double FinalPrice(double price)
    {
        return discountStrategy.Apply(price);
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        PriceCalculator calculator = new PriceCalculator(new PercentageDiscount(10));
        Console.WriteLine(Fmt(calculator.FinalPrice(200)));
    }
}

```

**go**

```go
package main

import "fmt"

type Discount interface {
	apply(price float64) float64
}

type PercentageDiscount struct {
	percent float64
}

func NewPercentageDiscount(percent float64) *PercentageDiscount {
	return &PercentageDiscount{percent: percent}
}

func (d *PercentageDiscount) apply(price float64) float64 {
	return price - (price*d.percent)/100
}

type PriceCalculator struct {
	discountStrategy Discount
}

func NewPriceCalculator(strategy Discount) *PriceCalculator {
	return &PriceCalculator{discountStrategy: strategy}
}

func (c *PriceCalculator) finalPrice(price float64) float64 {
	return c.discountStrategy.apply(price)
}

func main() {
	calculator := NewPriceCalculator(NewPercentageDiscount(10))
	fmt.Printf("%.1f\n", calculator.finalPrice(200))
}

```

PriceCalculator never changes no matter how many discount strategies exist, it only ever calls the shared apply method.

This should feel familiar, it is the same shape covered in the Strategy pattern lesson earlier in this course.

Seeing it reappear here should reinforce just how broadly this one pattern applies.

## 5. Decorator Pattern as an Extension Mechanism

Strategy handles picking one behavior. Decorator handles layering several behaviors together.

Decorator wraps an existing object with new behavior layered around it, without changing the object being wrapped.

This is useful when new behavior needs to combine with existing behavior rather than replace it entirely, like stacking multiple discounts.

![A base discount wrapped by a loyalty decorator and then a seasonal decorator, layering behavior to produce a final stacked price](../images/open-closed-extensibility/1783512518569-767984834.png)

**javascript**

```javascript
class LoyaltyDiscountDecorator extends Discount {
  constructor(wrapped, loyaltyPercent) { super(); this.wrapped = wrapped; this.loyaltyPercent = loyaltyPercent; }
  apply(price) {
    const afterBase = this.wrapped.apply(price);
    return afterBase - (afterBase * this.loyaltyPercent) / 100;
  }
}

const stacked = new LoyaltyDiscountDecorator(new PercentageDiscount(10), 5);
console.log(stacked.apply(200)); // base 10% then loyalty 5%, stacked without touching either
```

**python**

```python
class Discount:
    def apply(self, price):
        raise NotImplementedError


class PercentageDiscount(Discount):
    def __init__(self, percent):
        self.percent = percent

    def apply(self, price):
        return price - (price * self.percent) / 100


class LoyaltyDiscountDecorator(Discount):
    def __init__(self, wrapped, loyalty_percent):
        self.wrapped = wrapped
        self.loyalty_percent = loyalty_percent

    def apply(self, price):
        after_base = self.wrapped.apply(price)
        return after_base - (after_base * self.loyalty_percent) / 100


if __name__ == "__main__":
    stacked = LoyaltyDiscountDecorator(PercentageDiscount(10), 5)
    print(stacked.apply(200))  # base 10% then loyalty 5%, stacked without touching either
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Discount stacked = new LoyaltyDiscountDecorator(new PercentageDiscount(10), 5);
        System.out.println(stacked.apply(200)); // base 10% then loyalty 5%, stacked without touching either
    }
}

abstract class Discount {
    abstract double apply(double price);
}

class PercentageDiscount extends Discount {
    private final double percent;
    PercentageDiscount(double percent) { this.percent = percent; }
    double apply(double price) { return price - (price * percent) / 100; }
}

class LoyaltyDiscountDecorator extends Discount {
    private final Discount wrapped;
    private final double loyaltyPercent;
    LoyaltyDiscountDecorator(Discount wrapped, double loyaltyPercent) {
        this.wrapped = wrapped; this.loyaltyPercent = loyaltyPercent;
    }
    double apply(double price) {
        double afterBase = wrapped.apply(price);
        return afterBase - (afterBase * loyaltyPercent) / 100;
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>

class Discount {
public:
    virtual ~Discount() = default;
    virtual double apply(double price) const = 0;
};

class PercentageDiscount : public Discount {
public:
    explicit PercentageDiscount(double percent) : percent_(percent) {}
    double apply(double price) const override { return price - (price * percent_) / 100; }

private:
    double percent_;
};

class LoyaltyDiscountDecorator : public Discount {
public:
    LoyaltyDiscountDecorator(std::shared_ptr<Discount> wrapped, double loyaltyPercent)
        : wrapped_(std::move(wrapped)), loyaltyPercent_(loyaltyPercent) {}

    double apply(double price) const override {
        double afterBase = wrapped_->apply(price);
        return afterBase - (afterBase * loyaltyPercent_) / 100;
    }

private:
    std::shared_ptr<Discount> wrapped_;
    double loyaltyPercent_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    auto stacked = std::make_shared<LoyaltyDiscountDecorator>(std::make_shared<PercentageDiscount>(10), 5);
    std::cout << stacked->apply(200) << std::endl; // base 10% then loyalty 5%, stacked without touching either
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Discount
{
    public abstract double Apply(double price);
}

class PercentageDiscount : Discount
{
    private readonly double percent;

    public PercentageDiscount(double percent)
    {
        this.percent = percent;
    }

    public override double Apply(double price)
    {
        return price - (price * percent) / 100;
    }
}

class LoyaltyDiscountDecorator : Discount
{
    private readonly Discount wrapped;
    private readonly double loyaltyPercent;

    public LoyaltyDiscountDecorator(Discount wrapped, double loyaltyPercent)
    {
        this.wrapped = wrapped;
        this.loyaltyPercent = loyaltyPercent;
    }

    public override double Apply(double price)
    {
        double afterBase = wrapped.Apply(price);
        return afterBase - (afterBase * loyaltyPercent) / 100;
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        Discount stacked = new LoyaltyDiscountDecorator(new PercentageDiscount(10), 5);
        Console.WriteLine(Fmt(stacked.Apply(200)));
    }
}

```

**go**

```go
package main

import "fmt"

type Discount interface {
	apply(price float64) float64
}

type PercentageDiscount struct {
	percent float64
}

func NewPercentageDiscount(percent float64) *PercentageDiscount {
	return &PercentageDiscount{percent: percent}
}

func (d *PercentageDiscount) apply(price float64) float64 {
	return price - (price*d.percent)/100
}

type LoyaltyDiscountDecorator struct {
	wrapped        Discount
	loyaltyPercent float64
}

func NewLoyaltyDiscountDecorator(wrapped Discount, loyaltyPercent float64) *LoyaltyDiscountDecorator {
	return &LoyaltyDiscountDecorator{wrapped: wrapped, loyaltyPercent: loyaltyPercent}
}

func (d *LoyaltyDiscountDecorator) apply(price float64) float64 {
	afterBase := d.wrapped.apply(price)
	return afterBase - (afterBase*d.loyaltyPercent)/100
}

func main() {
	var stacked Discount = NewLoyaltyDiscountDecorator(NewPercentageDiscount(10), 5)
	fmt.Printf("%.1f\n", stacked.apply(200))
}

```

Neither PercentageDiscount nor the base Discount class needed a single edit to support this new stacked behavior.

Stacking a third or fourth discount later follows the exact same wrapping approach.

Each new layer is its own small, independently testable class.

## 6. A Worked Discount Calculation Refactor

Seeing the full before and after in one place ties every technique from this lesson together.

![A stable core with three new behaviors added alongside it, none of them requiring the core itself to be modified](../images/open-closed-extensibility/1783496818102-573054909.png)

Picture a discount system that started as a single if-else chain, the same rigid shape covered in the previous lesson.

**javascript**

```javascript
// The rigid starting point
function calculateDiscount(price, type) {
  if (type === 'percentage10') return price * 0.9;
  if (type === 'flat20') return Math.max(0, price - 20);
  throw new Error('unknown discount type');
}
```

**python**

```python
# The rigid starting point
class DiscountCalculator:
    def calculate_discount(self, price, discount_type):
        if discount_type == "percentage10":
            return price * 0.9
        if discount_type == "flat20":
            return max(0, price - 20)
        raise ValueError("unknown discount type")


if __name__ == "__main__":
    calculator = DiscountCalculator()
    print(calculator.calculate_discount(200, "percentage10"))  # 180.0
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DiscountCalculator calculator = new DiscountCalculator();
        System.out.println(calculator.calculateDiscount(200, "percentage10")); // 180.0
    }
}

// The rigid starting point
class DiscountCalculator {
    double calculateDiscount(double price, String type) {
        if (type.equals("percentage10")) return price * 0.9;
        if (type.equals("flat20")) return Math.max(0, price - 20);
        throw new IllegalArgumentException("unknown discount type");
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <algorithm>
#include <stdexcept>

// The rigid starting point
class DiscountCalculator {
public:
    double calculateDiscount(double price, const std::string& type) {
        if (type == "percentage10") return price * 0.9;
        if (type == "flat20") return std::max(0.0, price - 20);
        throw std::invalid_argument("unknown discount type");
    }
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    DiscountCalculator calculator;
    std::cout << calculator.calculateDiscount(200, "percentage10") << std::endl; // 180.0
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class DiscountCalculator
{
    public double CalculateDiscount(double price, string type)
    {
        if (type == "percentage10") return price * 0.9;
        if (type == "flat20") return Math.Max(0, price - 20);
        throw new ArgumentException("unknown discount type");
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        DiscountCalculator calculator = new DiscountCalculator();
        Console.WriteLine(Fmt(calculator.CalculateDiscount(200, "percentage10")));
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

type DiscountCalculator struct{}

func (c *DiscountCalculator) calculateDiscount(price float64, discountType string) float64 {
	if discountType == "percentage10" {
		return price * 0.9
	}
	if discountType == "flat20" {
		return math.Max(0, price-20)
	}
	panic("unknown discount type")
}

func main() {
	calculator := &DiscountCalculator{}
	fmt.Printf("%.1f\n", calculator.calculateDiscount(200, "percentage10"))
}

```

After applying the Discount abstraction and Strategy pattern shown earlier, a brand new seasonal discount can be added as follows.

Notice how little new surface area this change actually touches.

One new file, one new class, and nothing else in the codebase needs to know it exists until it is wired in.

**javascript**

```javascript
class SeasonalDiscount extends Discount {
  apply(price) { return price * 0.85; } // 15% off, new class, zero edits elsewhere
}
const calculator = new PriceCalculator(new SeasonalDiscount());
```

**python**

```python
class Discount:
    def apply(self, price):
        raise NotImplementedError


class SeasonalDiscount(Discount):
    def apply(self, price):
        return price * 0.85  # 15% off, new class, zero edits elsewhere


class PriceCalculator:
    def __init__(self, discount_strategy):
        self.discount_strategy = discount_strategy

    def final_price(self, price):
        return self.discount_strategy.apply(price)


if __name__ == "__main__":
    calculator = PriceCalculator(SeasonalDiscount())
    print(calculator.final_price(200))  # 170.0
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PriceCalculator calculator = new PriceCalculator(new SeasonalDiscount());
        System.out.println(calculator.finalPrice(200)); // 170.0, 15% off
    }
}

abstract class Discount {
    abstract double apply(double price);
}

class SeasonalDiscount extends Discount {
    double apply(double price) { return price * 0.85; } // new class, zero edits elsewhere
}

class PriceCalculator {
    private final Discount discountStrategy;
    PriceCalculator(Discount strategy) { this.discountStrategy = strategy; }
    double finalPrice(double price) { return discountStrategy.apply(price); }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>

class Discount {
public:
    virtual ~Discount() = default;
    virtual double apply(double price) const = 0;
};

class SeasonalDiscount : public Discount {
public:
    double apply(double price) const override { return price * 0.85; } // 15% off, new class, zero edits elsewhere
};

class PriceCalculator {
public:
    explicit PriceCalculator(std::shared_ptr<Discount> strategy) : discountStrategy_(std::move(strategy)) {}
    double finalPrice(double price) const { return discountStrategy_->apply(price); }

private:
    std::shared_ptr<Discount> discountStrategy_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    PriceCalculator calculator(std::make_shared<SeasonalDiscount>());
    std::cout << calculator.finalPrice(200) << std::endl; // 170.0
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Discount
{
    public abstract double Apply(double price);
}

class SeasonalDiscount : Discount
{
    public override double Apply(double price)
    {
        return price * 0.85;
    }
}

class PriceCalculator
{
    private readonly Discount discountStrategy;

    public PriceCalculator(Discount strategy)
    {
        this.discountStrategy = strategy;
    }

    public double FinalPrice(double price)
    {
        return discountStrategy.Apply(price);
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        PriceCalculator calculator = new PriceCalculator(new SeasonalDiscount());
        Console.WriteLine(Fmt(calculator.FinalPrice(200)));
    }
}

```

**go**

```go
package main

import "fmt"

type Discount interface {
	apply(price float64) float64
}

type SeasonalDiscount struct{}

func (d *SeasonalDiscount) apply(price float64) float64 {
	return price * 0.85
}

type PriceCalculator struct {
	discountStrategy Discount
}

func NewPriceCalculator(strategy Discount) *PriceCalculator {
	return &PriceCalculator{discountStrategy: strategy}
}

func (c *PriceCalculator) finalPrice(price float64) float64 {
	return c.discountStrategy.apply(price)
}

func main() {
	calculator := NewPriceCalculator(&SeasonalDiscount{})
	fmt.Printf("%.1f\n", calculator.finalPrice(200))
}

```

PriceCalculator, Discount, PercentageDiscount, and FlatDiscount are all exactly as they were before this addition.

That is the entire promise of Open/Closed, made concrete in one small example.

| Version | Adding a new discount type requires |
|---|---|
| Rigid if-else | Editing the shared function, retesting every existing branch |
| Strategy plus abstraction | Writing one new class, zero edits to existing code |

## 6.5. Recognizing a Violation in Code Review

Once you know what to look for, Open/Closed violations become easy to spot in a pull request.

#### The telltale diff shape

A diff that adds a new else-if or case branch to an existing method, rather than adding a new file, is almost always a violation waiting to be refactored.

![An if-else chain handling a type field growing a third and fourth branch over time, the pattern a reviewer should flag](../images/open-closed-extensibility/1783512520168-318490807.png)

- A new branch added to an existing switch or if-else chain handling a type field.
- A new parameter added to a shared function purely to change its behavior for one caller.
- A comment reading something like special case for the new client, inserted into shared logic.

**javascript**

```javascript
// A reviewer should pause here
function renderInvoice(invoice, format) {
  if (format === 'pdf') return renderPdf(invoice);
  if (format === 'html') return renderHtml(invoice);
  if (format === 'csv') return renderCsv(invoice); // <- newly added branch
}
```

**python**

```python
class Invoice:
    def __init__(self, invoice_id):
        self.id = invoice_id


# A reviewer should pause here
class InvoiceRenderer:
    def render_invoice(self, invoice, format):
        if format == "pdf":
            return self._render_pdf(invoice)
        if format == "html":
            return self._render_html(invoice)
        if format == "csv":  # newly added branch
            return self._render_csv(invoice)
        return None

    def _render_pdf(self, invoice):
        return f"PDF({invoice.id})"

    def _render_html(self, invoice):
        return f"<html>{invoice.id}</html>"

    def _render_csv(self, invoice):
        return f"csv,{invoice.id}"


if __name__ == "__main__":
    renderer = InvoiceRenderer()
    print(renderer.render_invoice(Invoice("inv-1"), "csv"))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        InvoiceRenderer renderer = new InvoiceRenderer();
        System.out.println(renderer.renderInvoice(new Invoice("inv-1"), "csv"));
    }
}

class Invoice {
    private final String id;
    Invoice(String id) { this.id = id; }
    String getId() { return id; }
}

// A reviewer should pause here
class InvoiceRenderer {
    String renderInvoice(Invoice invoice, String format) {
        if (format.equals("pdf")) return renderPdf(invoice);
        if (format.equals("html")) return renderHtml(invoice);
        if (format.equals("csv")) return renderCsv(invoice); // newly added branch
        return null;
    }

    private String renderPdf(Invoice invoice) { return "PDF(" + invoice.getId() + ")"; }
    private String renderHtml(Invoice invoice) { return "<html>" + invoice.getId() + "</html>"; }
    private String renderCsv(Invoice invoice) { return "csv," + invoice.getId(); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class Invoice {
public:
    explicit Invoice(std::string id) : id_(std::move(id)) {}
    const std::string& getId() const { return id_; }

private:
    std::string id_;
};

// A reviewer should pause here
class InvoiceRenderer {
public:
    std::string renderInvoice(const Invoice& invoice, const std::string& format) {
        if (format == "pdf") return renderPdf(invoice);
        if (format == "html") return renderHtml(invoice);
        if (format == "csv") return renderCsv(invoice); // newly added branch
        return "";
    }

private:
    std::string renderPdf(const Invoice& invoice) { return "PDF(" + invoice.getId() + ")"; }
    std::string renderHtml(const Invoice& invoice) { return "<html>" + invoice.getId() + "</html>"; }
    std::string renderCsv(const Invoice& invoice) { return "csv," + invoice.getId(); }
};

int main() {
    InvoiceRenderer renderer;
    std::cout << renderer.renderInvoice(Invoice("inv-1"), "csv") << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Invoice
{
    private readonly string id;

    public Invoice(string id)
    {
        this.id = id;
    }

    public string GetId()
    {
        return id;
    }
}

class InvoiceRenderer
{
    public string RenderInvoice(Invoice invoice, string format)
    {
        if (format == "pdf") return RenderPdf(invoice);
        if (format == "html") return RenderHtml(invoice);
        if (format == "csv") return RenderCsv(invoice);
        return null;
    }

    private string RenderPdf(Invoice invoice)
    {
        return "PDF(" + invoice.GetId() + ")";
    }

    private string RenderHtml(Invoice invoice)
    {
        return "<html>" + invoice.GetId() + "</html>";
    }

    private string RenderCsv(Invoice invoice)
    {
        return "csv," + invoice.GetId();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        InvoiceRenderer renderer = new InvoiceRenderer();
        Console.WriteLine(renderer.RenderInvoice(new Invoice("inv-1"), "csv"));
    }
}

```

**go**

```go
package main

import "fmt"

type Invoice struct {
	id string
}

func NewInvoice(id string) *Invoice {
	return &Invoice{id: id}
}

func (i *Invoice) getID() string {
	return i.id
}

type InvoiceRenderer struct{}

func (r *InvoiceRenderer) renderInvoice(invoice *Invoice, format string) string {
	if format == "pdf" {
		return r.renderPdf(invoice)
	}
	if format == "html" {
		return r.renderHTML(invoice)
	}
	if format == "csv" {
		return r.renderCsv(invoice)
	}
	return ""
}

func (r *InvoiceRenderer) renderPdf(invoice *Invoice) string {
	return "PDF(" + invoice.getID() + ")"
}

func (r *InvoiceRenderer) renderHTML(invoice *Invoice) string {
	return "<html>" + invoice.getID() + "</html>"
}

func (r *InvoiceRenderer) renderCsv(invoice *Invoice) string {
	return "csv," + invoice.getID()
}

func main() {
	renderer := &InvoiceRenderer{}
	fmt.Println(renderer.renderInvoice(NewInvoice("inv-1"), "csv"))
}

```

None of this means every new branch is wrong, a one off script or a class with only ever two cases is often fine as is.

Context always matters more than a rigid rule applied without thinking.

The signal worth watching for is the same branch growing a third, fourth, and fifth case over time, that pattern is what justifies the refactor.

> **A review habit worth building**
> 
> Ask whether this pull request could have been a new file instead of an edit to an existing one. If the answer is clearly yes and the class already has this pattern of repeated edits, flag it.

## 7. When Strict Adherence Is Not Worth It

Every technique shown so far adds a small amount of structure. That structure needs to earn its place.

This principle, like every principle in this course, has a cost, and that cost is not always worth paying.

Not every piece of logic deserves an abstraction built around future flexibility.

#### A genuinely small, stable case

A tax calculation with exactly two fixed brackets that a government sets once a year, and essentially never changes structurally, does not need an abstraction built in preparation for a third bracket type that may never come.

**✅ Pros**

- New behavior ships without risking already tested code
- Code review for a new feature stays scoped to just that feature
- Independent behaviors can be tested completely in isolation

**❌ Cons**

- Extra interface or abstract class for behavior that may only ever have one implementation
- Slightly more files and indirection to navigate for a simple case
- Can encourage speculative extension points nobody ends up needing

> **A practical rule**
> 
> Apply Open/Closed once you have already seen a second variant, or you are confident a second variant is genuinely coming soon. Otherwise, a direct implementation you can refactor later is completely reasonable.

#### Refactoring later is not a failure

Starting with a simple if-else and refactoring to Strategy once a third case appears is a perfectly normal, healthy path, not a sign of a bad initial design.

| Signal | Suggests |
|---|---|
| One or two stable cases, unlikely to grow | A direct implementation is fine, skip the abstraction for now |
| A third case just appeared | Good moment to extract an extension point |
| Cases are added every release cycle | The abstraction should already exist |

## 7.5. Combining Techniques in Practice

Real systems rarely use just one technique in isolation, they usually combine a few of the ones covered in this lesson.

#### A layered example

A billing system might use Abstract Base Classes for the core discount contract, Strategy to pick one discount for a given order, and Decorator to stack a loyalty bonus on top of whichever discount was chosen.

**javascript**

```javascript
const base = new PercentageDiscount(10);
const withLoyalty = new LoyaltyDiscountDecorator(base, 5);
const calculator = new PriceCalculator(withLoyalty);
console.log(calculator.finalPrice(200)); // base discount, then loyalty, fully composed
```

**python**

```python
class Discount:
    def apply(self, price):
        raise NotImplementedError


class PercentageDiscount(Discount):
    def __init__(self, percent):
        self.percent = percent

    def apply(self, price):
        return price - (price * self.percent) / 100


class LoyaltyDiscountDecorator(Discount):
    def __init__(self, wrapped, loyalty_percent):
        self.wrapped = wrapped
        self.loyalty_percent = loyalty_percent

    def apply(self, price):
        after_base = self.wrapped.apply(price)
        return after_base - (after_base * self.loyalty_percent) / 100


class PriceCalculator:
    def __init__(self, discount_strategy):
        self.discount_strategy = discount_strategy

    def final_price(self, price):
        return self.discount_strategy.apply(price)


if __name__ == "__main__":
    base = PercentageDiscount(10)
    with_loyalty = LoyaltyDiscountDecorator(base, 5)
    calculator = PriceCalculator(with_loyalty)
    print(calculator.final_price(200))  # base discount, then loyalty, fully composed
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Discount base = new PercentageDiscount(10);
        Discount withLoyalty = new LoyaltyDiscountDecorator(base, 5);
        PriceCalculator calculator = new PriceCalculator(withLoyalty);
        System.out.println(calculator.finalPrice(200)); // fully composed
    }
}

abstract class Discount {
    abstract double apply(double price);
}

class PercentageDiscount extends Discount {
    private final double percent;
    PercentageDiscount(double percent) { this.percent = percent; }
    double apply(double price) { return price - (price * percent) / 100; }
}

class LoyaltyDiscountDecorator extends Discount {
    private final Discount wrapped;
    private final double loyaltyPercent;
    LoyaltyDiscountDecorator(Discount wrapped, double loyaltyPercent) {
        this.wrapped = wrapped; this.loyaltyPercent = loyaltyPercent;
    }
    double apply(double price) {
        double afterBase = wrapped.apply(price);
        return afterBase - (afterBase * loyaltyPercent) / 100;
    }
}

class PriceCalculator {
    private final Discount discountStrategy;
    PriceCalculator(Discount strategy) { this.discountStrategy = strategy; }
    double finalPrice(double price) { return discountStrategy.apply(price); }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>

class Discount {
public:
    virtual ~Discount() = default;
    virtual double apply(double price) const = 0;
};

class PercentageDiscount : public Discount {
public:
    explicit PercentageDiscount(double percent) : percent_(percent) {}
    double apply(double price) const override { return price - (price * percent_) / 100; }

private:
    double percent_;
};

class LoyaltyDiscountDecorator : public Discount {
public:
    LoyaltyDiscountDecorator(std::shared_ptr<Discount> wrapped, double loyaltyPercent)
        : wrapped_(std::move(wrapped)), loyaltyPercent_(loyaltyPercent) {}

    double apply(double price) const override {
        double afterBase = wrapped_->apply(price);
        return afterBase - (afterBase * loyaltyPercent_) / 100;
    }

private:
    std::shared_ptr<Discount> wrapped_;
    double loyaltyPercent_;
};

class PriceCalculator {
public:
    explicit PriceCalculator(std::shared_ptr<Discount> strategy) : discountStrategy_(std::move(strategy)) {}
    double finalPrice(double price) const { return discountStrategy_->apply(price); }

private:
    std::shared_ptr<Discount> discountStrategy_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1);
    auto base = std::make_shared<PercentageDiscount>(10);
    auto withLoyalty = std::make_shared<LoyaltyDiscountDecorator>(base, 5);
    PriceCalculator calculator(withLoyalty);
    std::cout << calculator.finalPrice(200) << std::endl; // fully composed
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Discount
{
    public abstract double Apply(double price);
}

class PercentageDiscount : Discount
{
    private readonly double percent;

    public PercentageDiscount(double percent)
    {
        this.percent = percent;
    }

    public override double Apply(double price)
    {
        return price - (price * percent) / 100;
    }
}

class LoyaltyDiscountDecorator : Discount
{
    private readonly Discount wrapped;
    private readonly double loyaltyPercent;

    public LoyaltyDiscountDecorator(Discount wrapped, double loyaltyPercent)
    {
        this.wrapped = wrapped;
        this.loyaltyPercent = loyaltyPercent;
    }

    public override double Apply(double price)
    {
        double afterBase = wrapped.Apply(price);
        return afterBase - (afterBase * loyaltyPercent) / 100;
    }
}

class PriceCalculator
{
    private readonly Discount discountStrategy;

    public PriceCalculator(Discount strategy)
    {
        this.discountStrategy = strategy;
    }

    public double FinalPrice(double price)
    {
        return discountStrategy.Apply(price);
    }
}

public class Program
{
    static string Fmt(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        Discount baseDiscount = new PercentageDiscount(10);
        Discount withLoyalty = new LoyaltyDiscountDecorator(baseDiscount, 5);
        PriceCalculator calculator = new PriceCalculator(withLoyalty);
        Console.WriteLine(Fmt(calculator.FinalPrice(200)));
    }
}

```

**go**

```go
package main

import "fmt"

type Discount interface {
	apply(price float64) float64
}

type PercentageDiscount struct {
	percent float64
}

func NewPercentageDiscount(percent float64) *PercentageDiscount {
	return &PercentageDiscount{percent: percent}
}

func (d *PercentageDiscount) apply(price float64) float64 {
	return price - (price*d.percent)/100
}

type LoyaltyDiscountDecorator struct {
	wrapped        Discount
	loyaltyPercent float64
}

func NewLoyaltyDiscountDecorator(wrapped Discount, loyaltyPercent float64) *LoyaltyDiscountDecorator {
	return &LoyaltyDiscountDecorator{wrapped: wrapped, loyaltyPercent: loyaltyPercent}
}

func (d *LoyaltyDiscountDecorator) apply(price float64) float64 {
	afterBase := d.wrapped.apply(price)
	return afterBase - (afterBase*d.loyaltyPercent)/100
}

type PriceCalculator struct {
	discountStrategy Discount
}

func NewPriceCalculator(strategy Discount) *PriceCalculator {
	return &PriceCalculator{discountStrategy: strategy}
}

func (c *PriceCalculator) finalPrice(price float64) float64 {
	return c.discountStrategy.apply(price)
}

func main() {
	var base Discount = NewPercentageDiscount(10)
	var withLoyalty Discount = NewLoyaltyDiscountDecorator(base, 5)
	calculator := NewPriceCalculator(withLoyalty)
	fmt.Printf("%.1f\n", calculator.finalPrice(200))
}

```

Every piece here, PercentageDiscount, LoyaltyDiscountDecorator, and PriceCalculator, was written once and never touched again as new combinations appeared.

That is a strong signal the abstraction boundaries were drawn in the right place.

This composability is the real, compounding payoff of applying Open/Closed consistently across a codebase rather than in one isolated spot.

---

## 8. Closing This Module

This is the last topic in Dependency Management and Extensibility, so it is worth stepping back before moving on.

This closes out the Dependency Management and Extensibility module.

Take a moment to notice how naturally the three lessons built on each other.

Three lessons, one underlying theme, worth restating plainly.

- Inversion of Control, decide who really controls a dependency or a decision.
- Designing for Extensibility, notice real repeated variation and build a seam for exactly that.
- Open and Closed, once that seam exists, grow behavior alongside it instead of editing it.

Across Inversion of Control, Designing for Extensibility, and Open/Closed here, one thread runs through all three, control and change should live at seams you choose deliberately, not scattered wherever a class happens to need something.

None of these ideas ask you to predict the future perfectly. They ask you to notice real, repeated variation when it shows up, and to respond to it with a specific, well understood technique rather than either rigid code or speculative abstraction.

That balance, structure exactly where it earns its keep and simplicity everywhere else, is the actual skill this module has been building toward.

Carry it forward into every design decision from here, including the ones covered in later modules of this course.

When in doubt, prefer the simpler version today, and refactor once real variation actually shows up.

That single habit will serve you well long after the specific patterns in this lesson are second nature.

Good design is a practice, not a checklist, and it gets sharper the more you apply it deliberately.

> Closed for modification is a promise to your future self and your team. Keep that promise only where it is actually worth keeping.
