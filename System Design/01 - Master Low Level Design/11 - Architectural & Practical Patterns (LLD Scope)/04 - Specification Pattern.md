# Specification Pattern

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/specification-pattern

Filtering logic has a way of quietly growing out of control. What starts as one clean if statement checking whether a product is in stock slowly picks up a price check, then a category check, then a seasonal discount check, until nobody wants to touch that method again. The Specification pattern exists to stop that growth before it starts.

---

## 1. Introduction & Why It Matters

The **Specification pattern** encapsulates a single business rule or query condition as its own object, with one method, isSatisfiedBy, that answers a yes or no question about a candidate. Instead of one method checking five things at once, you get five small specification objects, each responsible for exactly one rule.

What makes the pattern powerful is composition: specifications combine with **AND**, **OR** and **NOT** to build up arbitrarily complex logic from small, already tested pieces. Add a new rule to the system and you write one new class, you never have to reopen and retest the rules that already exist.

---

## 2. Real-Life Analogy

![A bouncer checking age, a valid ID and the guest list as three independent rules that all must pass before entry](../images/specification-pattern/1784889855086-437772329.png)

Picture a nightclub bouncer working the door. They are not running one giant mental checklist all mashed together, they are running three completely separate, independent checks: is this person **21 or older**, do they have a **valid ID**, and are they **on the guest list for tonight**. Each check stands alone, the bouncer could swap out the guest list rule for a different one tomorrow night without changing how the age check or the ID check works at all. Only when every single check passes does the person get waved inside, that is an AND composition of independent specifications, exactly what the pattern models in code.

![A bank loan officer checking credit score, income and existing debt as separate independent criteria before approving a loan](../images/specification-pattern/1784889857129-510847801.png)

A bank loan approval works the same way. A loan officer checks a **credit score threshold**, checks that **income comfortably covers the repayment**, and checks that **existing debt is not too high**, three independent criteria, each one owned by a different rule. Swap the credit score threshold for a stricter one during a downturn, and the income check and the debt check do not need to change at all, because each criterion never knew anything about the others in the first place.

---

## 3. Problem It Solves & Definition

Real applications accumulate business rules constantly: a product must be in stock, under a price limit, in the right category, and not already discontinued, all at once, and the exact combination of rules often changes from one screen or report to the next. Writing every combination as its own if statement or its own query method does not scale, you end up with either one giant unreadable condition or dozens of near duplicate methods that each hardcode a slightly different mix of the same underlying rules.

> **Definition**
> 
> The Specification pattern is a design pattern that encapsulates a single business rule or query criterion inside its own object with one method, isSatisfiedBy, and allows multiple specifications to be combined with AND, OR and NOT into more complex rules. In simple terms: turn every yes or no rule into its own small, combinable object instead of a branch inside a bigger method.

---

## 4. Key Terminology

- **Specification:** an object that encapsulates a single business rule or query condition behind one method, isSatisfiedBy.
- **isSatisfiedBy(candidate):** the one method every specification implements, returning true when the candidate matches the rule.
- **Candidate:** the object being tested against a specification, for example a single Product instance.
- **Composite specification:** a specification built by combining other specifications together, such as AndSpecification, OrSpecification or NotSpecification.
- **AND composition:** a combined specification that is satisfied only when every wrapped specification is satisfied.
- **OR composition:** a combined specification that is satisfied when at least one wrapped specification is satisfied.

---

## 5. Visual Diagram

![The Specification interface with InStockSpecification and PriceBelowSpecification as concrete rules, combined by an AndSpecification](../images/specification-pattern/1784889858840-49555301.png)

Every concrete specification implements the same interface, one method, isSatisfiedBy. AndSpecification is a specification too, except instead of checking the candidate itself, it holds two other specifications and simply asks both of them, returning true only when both agree.

---

## 6. Syntax & Code Example

A specification needs just one method, isSatisfiedBy, on a shared interface. Every concrete rule implements that interface, and a combinator like AndSpecification implements it too, except instead of checking the candidate directly, it delegates to two other specifications and combines their answers:

- **Specification interface:** declares a single method, isSatisfiedBy, that takes a candidate and returns true or false.
- **Concrete specification:** a small class implementing that interface, each one responsible for exactly one independent rule.
- **AndSpecification:** a specification that stores two other specifications and returns true only when both of their isSatisfiedBy calls return true for the same candidate.

Here is a full, runnable example: a Product to filter, two independent rules, InStockSpecification and PriceBelowSpecification, and an AndSpecification combining them across a small list of products:

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.List<Product> products = new java.util.ArrayList<>();
        products.add(new Product("Laptop", true, 800));
        products.add(new Product("Phone", false, 500));
        products.add(new Product("Tablet", true, 1200));
        products.add(new Product("Headphones", true, 150));

        Specification<Product> inStock = new InStockSpecification();
        Specification<Product> under1000 = new PriceBelowSpecification(1000);
        Specification<Product> affordableAndAvailable = new AndSpecification(inStock, under1000);

        // controlled entry point: run every product through the combined rule
        for (Product product : products) {
            if (affordableAndAvailable.isSatisfiedBy(product)) {
                System.out.println(product.getName() + " matches the combined specification");
            }
        }
    }
}

interface Specification<T> {
    boolean isSatisfiedBy(T candidate);
}

class Product {
    private String name;
    private boolean inStock;
    private double price;

    public Product(String name, boolean inStock, double price) {
        this.name = name;
        this.inStock = inStock;
        this.price = price;
    }

    public String getName() {
        return name;
    }

    public boolean isInStock() {
        return inStock;
    }

    public double getPrice() {
        return price;
    }
}

class InStockSpecification implements Specification<Product> {
    @Override
    public boolean isSatisfiedBy(Product candidate) {
        // independent rule: only looks at stock, knows nothing about price
        return candidate.isInStock();
    }
}

class PriceBelowSpecification implements Specification<Product> {
    private double limit;

    public PriceBelowSpecification(double limit) {
        this.limit = limit; // each instance owns its own threshold
    }

    @Override
    public boolean isSatisfiedBy(Product candidate) {
        // independent rule: only looks at price, knows nothing about stock
        return candidate.getPrice() < limit;
    }
}

class AndSpecification implements Specification<Product> {
    private Specification<Product> first;
    private Specification<Product> second;

    public AndSpecification(Specification<Product> first, Specification<Product> second) {
        this.first = first;
        this.second = second;
    }

    @Override
    public boolean isSatisfiedBy(Product candidate) {
        // combinator: delegates to both wrapped specifications, combines with AND
        return first.isSatisfiedBy(candidate) && second.isSatisfiedBy(candidate);
    }
}

```

**python**

```python
class Specification:
    def is_satisfied_by(self, candidate):
        raise NotImplementedError


class Product:
    def __init__(self, name, in_stock, price):
        self.name = name
        self.in_stock = in_stock
        self.price = price


class InStockSpecification(Specification):
    def is_satisfied_by(self, candidate):
        # independent rule: only looks at stock, knows nothing about price
        return candidate.in_stock


class PriceBelowSpecification(Specification):
    def __init__(self, limit):
        self.limit = limit  # each instance owns its own threshold

    def is_satisfied_by(self, candidate):
        # independent rule: only looks at price, knows nothing about stock
        return candidate.price < self.limit


class AndSpecification(Specification):
    def __init__(self, first, second):
        self.first = first
        self.second = second

    def is_satisfied_by(self, candidate):
        # combinator: delegates to both wrapped specifications, combines with AND
        return self.first.is_satisfied_by(candidate) and self.second.is_satisfied_by(candidate)


if __name__ == "__main__":
    products = [
        Product("Laptop", True, 800),
        Product("Phone", False, 500),
        Product("Tablet", True, 1200),
        Product("Headphones", True, 150),
    ]

    in_stock = InStockSpecification()
    under_1000 = PriceBelowSpecification(1000)
    affordable_and_available = AndSpecification(in_stock, under_1000)

    # controlled entry point: run every product through the combined rule
    for product in products:
        if affordable_and_available.is_satisfied_by(product):
            print(product.name + " matches the combined specification")

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>

class Product {
public:
    std::string name;
    bool inStock;
    double price;

    Product(std::string name, bool inStock, double price)
        : name(name), inStock(inStock), price(price) {}
};

class Specification {
public:
    virtual bool isSatisfiedBy(const Product& candidate) const = 0;
    virtual ~Specification() = default;
};

class InStockSpecification : public Specification {
public:
    bool isSatisfiedBy(const Product& candidate) const override {
        // independent rule: only looks at stock, knows nothing about price
        return candidate.inStock;
    }
};

class PriceBelowSpecification : public Specification {
private:
    double limit; // each instance owns its own threshold

public:
    PriceBelowSpecification(double limit) : limit(limit) {}

    bool isSatisfiedBy(const Product& candidate) const override {
        // independent rule: only looks at price, knows nothing about stock
        return candidate.price < limit;
    }
};

class AndSpecification : public Specification {
private:
    const Specification& first;
    const Specification& second;

public:
    AndSpecification(const Specification& first, const Specification& second)
        : first(first), second(second) {}

    bool isSatisfiedBy(const Product& candidate) const override {
        // combinator: delegates to both wrapped specifications, combines with AND
        return first.isSatisfiedBy(candidate) && second.isSatisfiedBy(candidate);
    }
};

int main() {
    std::vector<Product> products;
    products.push_back(Product("Laptop", true, 800));
    products.push_back(Product("Phone", false, 500));
    products.push_back(Product("Tablet", true, 1200));
    products.push_back(Product("Headphones", true, 150));

    InStockSpecification inStock;
    PriceBelowSpecification under1000(1000);
    AndSpecification affordableAndAvailable(inStock, under1000);

    // controlled entry point: run every product through the combined rule
    for (const Product& product : products) {
        if (affordableAndAvailable.isSatisfiedBy(product)) {
            std::cout << product.name << " matches the combined specification" << std::endl;
        }
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ISpecification<T>
{
    bool IsSatisfiedBy(T candidate);
}

class Product
{
    private string name;
    private bool inStock;
    private double price;

    public Product(string name, bool inStock, double price)
    {
        this.name = name;
        this.inStock = inStock;
        this.price = price;
    }

    public string GetName()
    {
        return name;
    }

    public bool IsInStock()
    {
        return inStock;
    }

    public double GetPrice()
    {
        return price;
    }
}

class InStockSpecification : ISpecification<Product>
{
    public bool IsSatisfiedBy(Product candidate)
    {
        return candidate.IsInStock();
    }
}

class PriceBelowSpecification : ISpecification<Product>
{
    private double limit;

    public PriceBelowSpecification(double limit)
    {
        this.limit = limit;
    }

    public bool IsSatisfiedBy(Product candidate)
    {
        return candidate.GetPrice() < limit;
    }
}

class AndSpecification : ISpecification<Product>
{
    private ISpecification<Product> first;
    private ISpecification<Product> second;

    public AndSpecification(ISpecification<Product> first, ISpecification<Product> second)
    {
        this.first = first;
        this.second = second;
    }

    public bool IsSatisfiedBy(Product candidate)
    {
        return first.IsSatisfiedBy(candidate) && second.IsSatisfiedBy(candidate);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<Product> products = new List<Product>();
        products.Add(new Product("Laptop", true, 800));
        products.Add(new Product("Phone", false, 500));
        products.Add(new Product("Tablet", true, 1200));
        products.Add(new Product("Headphones", true, 150));

        ISpecification<Product> inStock = new InStockSpecification();
        ISpecification<Product> under1000 = new PriceBelowSpecification(1000);
        ISpecification<Product> affordableAndAvailable = new AndSpecification(inStock, under1000);

        foreach (Product product in products)
        {
            if (affordableAndAvailable.IsSatisfiedBy(product))
            {
                Console.WriteLine(product.GetName() + " matches the combined specification");
            }
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Specification interface {
	IsSatisfiedBy(candidate *Product) bool
}

type Product struct {
	name    string
	inStock bool
	price   float64
}

func NewProduct(name string, inStock bool, price float64) *Product {
	return &Product{name: name, inStock: inStock, price: price}
}

func (p *Product) GetName() string {
	return p.name
}

func (p *Product) IsInStock() bool {
	return p.inStock
}

func (p *Product) GetPrice() float64 {
	return p.price
}

type InStockSpecification struct{}

func (s *InStockSpecification) IsSatisfiedBy(candidate *Product) bool {
	return candidate.IsInStock()
}

type PriceBelowSpecification struct {
	limit float64
}

func NewPriceBelowSpecification(limit float64) *PriceBelowSpecification {
	return &PriceBelowSpecification{limit: limit}
}

func (s *PriceBelowSpecification) IsSatisfiedBy(candidate *Product) bool {
	return candidate.GetPrice() < s.limit
}

type AndSpecification struct {
	first  Specification
	second Specification
}

func NewAndSpecification(first Specification, second Specification) *AndSpecification {
	return &AndSpecification{first: first, second: second}
}

func (s *AndSpecification) IsSatisfiedBy(candidate *Product) bool {
	return s.first.IsSatisfiedBy(candidate) && s.second.IsSatisfiedBy(candidate)
}

func main() {
	products := []*Product{
		NewProduct("Laptop", true, 800),
		NewProduct("Phone", false, 500),
		NewProduct("Tablet", true, 1200),
		NewProduct("Headphones", true, 150),
	}

	var inStock Specification = &InStockSpecification{}
	var under1000 Specification = NewPriceBelowSpecification(1000)
	var affordableAndAvailable Specification = NewAndSpecification(inStock, under1000)

	for _, product := range products {
		if affordableAndAvailable.IsSatisfiedBy(product) {
			fmt.Println(product.GetName() + " matches the combined specification")
		}
	}
}

```

---

## 7. Code Breakdown

- **Specification interface:** declares one method, isSatisfiedBy, that every concrete specification must implement.
- **InStockSpecification:** checks a single, independent rule, whether the product is currently in stock.
- **PriceBelowSpecification:** checks a second independent rule, whether the price is under a given limit, using its own stored limit field.
- **AndSpecification:** wraps two specifications and is satisfied only when both of them return true for the same candidate.
- **The loop in main:** tests every product against one combined specification instead of writing a single tangled if statement that checks both conditions at once.

---

## 8. Dry Run & Combined Filtering

![Four candidate products about to be tested against a combined in stock and price below specification](../images/specification-pattern/1784889860489-836938303.png)

Here is exactly what happens when the combined specification, affordableAndAvailable, runs its isSatisfiedBy check against each of the four products in the list:

| Product | Individual Checks | Combined AND Result |
|---|---|---|
| Laptop (in stock, priced at 800) | InStockSpecification passes. PriceBelowSpecification passes. | AndSpecification returns true, included |
| Phone (out of stock, priced at 500) | InStockSpecification fails. PriceBelowSpecification passes. | AndSpecification returns false, excluded |
| Tablet (in stock, priced at 1200) | InStockSpecification passes. PriceBelowSpecification fails. | AndSpecification returns false, excluded |
| Headphones (in stock, priced at 150) | InStockSpecification passes. PriceBelowSpecification passes. | AndSpecification returns true, included |

Laptop and Headphones satisfy both wrapped rules at once and make it into the filtered result. Phone fails the stock check alone, and Tablet fails the price check alone, either single failure is enough to make the whole AndSpecification return false for that candidate.

![Laptop and Headphones passing the combined specification while Phone and Tablet each fail one of the two wrapped rules](../images/specification-pattern/1784889862236-397165149.png)

That is the entire benefit of the pattern in one dry run: one combined specification correctly separates the products that satisfy every rule from the ones that fail even a single check, without a single tangled if statement anywhere in sight.

---

## 9. Behind the Scenes (Specifications as a Composite Tree)

Composing specifications with AND, OR and NOT is not magic, underneath, a combinator is just another specification that happens to hold references to other specifications instead of checking the candidate itself.

---

### 9.1 Every Combinator Wraps Other Specifications

AndSpecification stores exactly two specifications, first and second, and its own isSatisfiedBy simply calls isSatisfiedBy on both and combines the answers with a boolean AND. Nest an AndSpecification inside another AndSpecification, or mix in an OrSpecification, and you get a tree of specifications, each node only ever knowing about its own direct children.

![AndSpecification wrapping InStockSpecification and PriceBelowSpecification, each running isSatisfiedBy before the results combine](../images/specification-pattern/1784889864008-128651926.png)

Walking that tree for a single candidate is exactly what the diagram shows: each wrapped specification runs its own isSatisfiedBy independently, and only once both answers are known does the AndSpecification combine them into one final true or false.

---

### 9.2 Order, Short-Circuiting and Reusability

Most languages evaluate the boolean AND with short circuiting, so if the first wrapped specification already returns false, the second one never even runs. That is a real reason to put the cheaper or more likely to fail check first when you build a combinator by hand. None of this changes the fact that InStockSpecification and PriceBelowSpecification remain fully independent, either one can be reused inside a completely different combination, or tested entirely on its own, without ever touching AndSpecification at all.

---

## 10. Real-World Use Cases & Industry Examples

![Fixed independent rules modeled as specifications across e-commerce, banking, social media and gaming domains](../images/specification-pattern/1784889865737-490798619.png)

- **E-commerce:** a product search filter combines specifications like InStockSpecification, PriceBelowSpecification and CategorySpecification, letting shoppers stack any combination of filters without the backend writing a brand new query for every combination.
- **Banking:** fraud detection rules such as LargeTransactionSpecification and UnusualLocationSpecification combine with OR, so a transaction gets flagged the moment any single suspicious rule matches.
- **Social Media:** a content moderation pipeline combines specifications such as ContainsBannedWordSpecification and ReportedByMultipleUsersSpecification to decide whether a post needs manual review.
- **Gaming:** a matchmaking system combines specifications like SkillRangeSpecification and RegionSpecification to decide which players can be grouped into the same match.

This same idea is not just a hand-rolled interface, it ships directly inside a framework used in production systems every day:

![Spring Data JPA using a Specification interface whose toPredicate method builds a dynamic WHERE clause at query time](../images/specification-pattern/1784889867338-387995868.png)

**Spring Data JPA** ships a real Specification interface with one method, toPredicate, playing exactly the same role as isSatisfiedBy here, except it builds a JPA Criteria Predicate instead of returning a plain boolean. A repository that extends JpaSpecificationExecutor can accept any combination of specifications chained together with and, or and negation helpers, letting an application compose dynamic SQL filters from small, independently tested pieces, the same idea as the bouncer checklist from earlier, just aimed at a database query instead of a person at a door.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Each rule becomes an isolated, independently testable object instead of a branch buried inside one large method. | Introduces a brand new class for every single rule, which can feel heavy for a one-off check used in exactly one place. |
| New rules combine with AND, OR and NOT without ever touching or risking the existing, already tested specifications. | Deeply nested combinations of specifications can become just as hard to read as the tangled conditional they replaced. |
| The exact same specification object can be reused across a search filter, a validation check and a reporting query. | Naive implementations recompute an entire specification chain repeatedly instead of caching or short circuiting once a result is already known. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Building one giant AndSpecification with ten different rules squeezed into a single isSatisfiedBy method, recreating the exact tangled conditional the pattern was meant to replace.
- Giving a specification hidden side effects, like logging or sending a notification inside isSatisfiedBy, when it should only ever answer a yes or no question about the candidate.
- Hardcoding a fixed comparison value inside a specification instead of storing it as a field, which makes the same rule impossible to reuse with a different threshold.
- Reimplementing AND and OR combination logic by hand at every call site instead of writing one reusable AndSpecification and OrSpecification a single time.

### 12.2 Best Practices

- Keep each concrete specification focused on exactly one rule, and name it after that rule directly, like InStockSpecification.
- Implement AndSpecification, OrSpecification and NotSpecification once as generic combinators that work with any specification of the same candidate type.
- Unit test every concrete specification in isolation, with at least one candidate that should pass and one that should fail.
- Put the cheaper, more likely to fail check first inside a combined AndSpecification, so failing candidates get rejected as early as possible.

---

## 13. Key Takeaways & Cheat Sheet

- The Specification pattern wraps a single business rule behind one method, isSatisfiedBy, so the rule can be tested, reused and combined on its own.
- AndSpecification, OrSpecification and NotSpecification let you build arbitrarily complex filtering logic out of small, already tested pieces.
- Adding a brand new rule never requires editing or risking any of the existing specifications, you just write one new class.
- The pattern trades a small amount of extra class overhead for rules that are independently testable, reusable and easy to recombine.

| Term | One-line Meaning |
|---|---|
| Specification | An object encapsulating one rule behind isSatisfiedBy |
| AndSpecification | Combined specification satisfied only when every wrapped rule passes |
| OrSpecification | Combined specification satisfied when at least one wrapped rule passes |
| NotSpecification | Combined specification that inverts a single wrapped rule |
| Candidate | The object being tested against a specification |

> **Interview tip**
> 
> If asked why not just write one big if statement instead of the Specification pattern, the fastest correct answer is: a giant conditional cannot be tested rule by rule, reused across different parts of the codebase, or extended with a new rule without touching and risking every existing check, a Specification object can do all three.
