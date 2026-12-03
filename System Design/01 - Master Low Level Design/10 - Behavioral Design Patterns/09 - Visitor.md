# Visitor

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/visitor

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245816300-a3fa736e.png

Have you ever filed your tax return**?

You visit a tax office. The tax officer looks at what you have a salary, a rental property, a business and calculates tax differently for each one. You do not change what you are. The officer just applies different rules depending on what they are visiting.

Next year a new officer comes in an auditor. Same objects salary, property, business but completely different operations. You still do not change anything. The auditor just visits and does their own thing.

This is exactly what the **Visitor Pattern** does.

Without the pattern:

**javascript**

```javascript
class Salary {
    public void calculateTax() { ... }
    public void audit()        { ... }
    public void generateReport() { ... }
}

class Property {
    public void calculateTax() { ... }
    public void audit()        { ... }
    public void generateReport() { ... }
}
```

**python**

```python
class Salary:
    def calculate_tax(self):
        print("Calculating tax for Salary")

    def audit(self):
        print("Auditing Salary")

    def generate_report(self):
        print("Generating report for Salary")


class Property:
    def calculate_tax(self):
        print("Calculating tax for Property")

    def audit(self):
        print("Auditing Property")

    def generate_report(self):
        print("Generating report for Property")


if __name__ == "__main__":
    salary = Salary()
    salary.calculate_tax()
    salary.audit()
    salary.generate_report()

    property_ = Property()
    property_.calculate_tax()
    property_.audit()
    property_.generate_report()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Salary salary = new Salary();
        salary.calculateTax();
        salary.audit();
        salary.generateReport();

        Property property = new Property();
        property.calculateTax();
        property.audit();
        property.generateReport();
    }
}

class Salary {
    public void calculateTax() { System.out.println("Calculating tax for Salary"); }
    public void audit() { System.out.println("Auditing Salary"); }
    public void generateReport() { System.out.println("Generating report for Salary"); }
}

class Property {
    public void calculateTax() { System.out.println("Calculating tax for Property"); }
    public void audit() { System.out.println("Auditing Property"); }
    public void generateReport() { System.out.println("Generating report for Property"); }
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Salary {
public:
    void calculateTax() { cout << "Calculating tax for Salary" << endl; }
    void audit() { cout << "Auditing Salary" << endl; }
    void generateReport() { cout << "Generating report for Salary" << endl; }
};

class Property {
public:
    void calculateTax() { cout << "Calculating tax for Property" << endl; }
    void audit() { cout << "Auditing Property" << endl; }
    void generateReport() { cout << "Generating report for Property" << endl; }
};

int main() {
    Salary salary;
    salary.calculateTax();
    salary.audit();
    salary.generateReport();

    Property property;
    property.calculateTax();
    property.audit();
    property.generateReport();
    return 0;
}

```

**csharp**

```csharp
using System;

class Salary
{
    public void CalculateTax() { Console.WriteLine("Calculating tax for Salary"); }
    public void Audit() { Console.WriteLine("Auditing Salary"); }
    public void GenerateReport() { Console.WriteLine("Generating report for Salary"); }
}

class Property
{
    public void CalculateTax() { Console.WriteLine("Calculating tax for Property"); }
    public void Audit() { Console.WriteLine("Auditing Property"); }
    public void GenerateReport() { Console.WriteLine("Generating report for Property"); }
}

public class Program
{
    public static void Main(string[] args)
    {
        Salary salary = new Salary();
        salary.CalculateTax();
        salary.Audit();
        salary.GenerateReport();

        Property property = new Property();
        property.CalculateTax();
        property.Audit();
        property.GenerateReport();
    }
}

```

**go**

```go
package main

import "fmt"

type Salary struct{}

func (s *Salary) CalculateTax()   { fmt.Println("Calculating tax for Salary") }
func (s *Salary) Audit()          { fmt.Println("Auditing Salary") }
func (s *Salary) GenerateReport() { fmt.Println("Generating report for Salary") }

type Property struct{}

func (p *Property) CalculateTax()   { fmt.Println("Calculating tax for Property") }
func (p *Property) Audit()          { fmt.Println("Auditing Property") }
func (p *Property) GenerateReport() { fmt.Println("Generating report for Property") }

func main() {
	salary := &Salary{}
	salary.CalculateTax()
	salary.Audit()
	salary.GenerateReport()

	property := &Property{}
	property.CalculateTax()
	property.Audit()
	property.GenerateReport()
}

```

Every new operation audit, report, export means cracking open every single class and adding a new method. Ten classes times five operations equals fifty methods scattered everywhere.

With **Visitor**:

**javascript**

```javascript
// Objects stay simple — they just accept visitors
salary.accept(taxVisitor);
salary.accept(auditVisitor);
salary.accept(reportVisitor);
```

**python**

```python
from abc import ABC, abstractmethod


class Visitor(ABC):
    @abstractmethod
    def visit(self, salary):
        pass


class TaxVisitorDemo(Visitor):
    def visit(self, salary):
        print("Calculating tax...")


class AuditVisitorDemo(Visitor):
    def visit(self, salary):
        print("Auditing...")


class ReportVisitorDemo(Visitor):
    def visit(self, salary):
        print("Generating report...")


class Salary:
    # Objects stay simple - they just accept visitors
    def accept(self, visitor):
        visitor.visit(self)


if __name__ == "__main__":
    salary = Salary()
    tax_visitor = TaxVisitorDemo()
    audit_visitor = AuditVisitorDemo()
    report_visitor = ReportVisitorDemo()

    # Objects stay simple - they just accept visitors
    salary.accept(tax_visitor)
    salary.accept(audit_visitor)
    salary.accept(report_visitor)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Salary salary = new Salary();
        Visitor taxVisitor = new TaxVisitorDemo();
        Visitor auditVisitor = new AuditVisitorDemo();
        Visitor reportVisitor = new ReportVisitorDemo();

        // Objects stay simple - they just accept visitors
        salary.accept(taxVisitor);
        salary.accept(auditVisitor);
        salary.accept(reportVisitor);
    }
}

interface Visitor {
    void visit(Salary salary);
}

class TaxVisitorDemo implements Visitor {
    @Override
    public void visit(Salary salary) {
        System.out.println("Calculating tax...");
    }
}

class AuditVisitorDemo implements Visitor {
    @Override
    public void visit(Salary salary) {
        System.out.println("Auditing...");
    }
}

class ReportVisitorDemo implements Visitor {
    @Override
    public void visit(Salary salary) {
        System.out.println("Generating report...");
    }
}

class Salary {
    // Objects stay simple - they just accept visitors
    public void accept(Visitor visitor) {
        visitor.visit(this);
    }
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Salary;

class Visitor {
public:
    virtual void visit(Salary& salary) = 0;
    virtual ~Visitor() = default;
};

class Salary {
public:
    // Objects stay simple - they just accept visitors
    void accept(Visitor& visitor) {
        visitor.visit(*this);
    }
};

class TaxVisitorDemo : public Visitor {
public:
    void visit(Salary& salary) override {
        cout << "Calculating tax..." << endl;
    }
};

class AuditVisitorDemo : public Visitor {
public:
    void visit(Salary& salary) override {
        cout << "Auditing..." << endl;
    }
};

class ReportVisitorDemo : public Visitor {
public:
    void visit(Salary& salary) override {
        cout << "Generating report..." << endl;
    }
};

int main() {
    Salary salary;
    TaxVisitorDemo taxVisitor;
    AuditVisitorDemo auditVisitor;
    ReportVisitorDemo reportVisitor;

    // Objects stay simple - they just accept visitors
    salary.accept(taxVisitor);
    salary.accept(auditVisitor);
    salary.accept(reportVisitor);
    return 0;
}

```

**csharp**

```csharp
using System;

interface Visitor
{
    void Visit(Salary salary);
}

class TaxVisitorDemo : Visitor
{
    public void Visit(Salary salary)
    {
        Console.WriteLine("Calculating tax...");
    }
}

class AuditVisitorDemo : Visitor
{
    public void Visit(Salary salary)
    {
        Console.WriteLine("Auditing...");
    }
}

class ReportVisitorDemo : Visitor
{
    public void Visit(Salary salary)
    {
        Console.WriteLine("Generating report...");
    }
}

class Salary
{
    public void Accept(Visitor visitor)
    {
        visitor.Visit(this);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Salary salary = new Salary();
        Visitor taxVisitor = new TaxVisitorDemo();
        Visitor auditVisitor = new AuditVisitorDemo();
        Visitor reportVisitor = new ReportVisitorDemo();

        salary.Accept(taxVisitor);
        salary.Accept(auditVisitor);
        salary.Accept(reportVisitor);
    }
}

```

**go**

```go
package main

import "fmt"

type Visitor interface {
	Visit(salary *Salary)
}

type TaxVisitorDemo struct{}

func (v *TaxVisitorDemo) Visit(salary *Salary) {
	fmt.Println("Calculating tax...")
}

type AuditVisitorDemo struct{}

func (v *AuditVisitorDemo) Visit(salary *Salary) {
	fmt.Println("Auditing...")
}

type ReportVisitorDemo struct{}

func (v *ReportVisitorDemo) Visit(salary *Salary) {
	fmt.Println("Generating report...")
}

type Salary struct{}

func (s *Salary) Accept(visitor Visitor) {
	visitor.Visit(s)
}

func main() {
	salary := &Salary{}
	var taxVisitor Visitor = &TaxVisitorDemo{}
	var auditVisitor Visitor = &AuditVisitorDemo{}
	var reportVisitor Visitor = &ReportVisitorDemo{}

	salary.Accept(taxVisitor)
	salary.Accept(auditVisitor)
	salary.Accept(reportVisitor)
}

```

Each operation lives in its own visitor class. Add a new operation create one new visitor. Zero changes to existing classes.

It is useful when:

- You have a fixed set of classes but need to add new operations frequently.
- You want to keep unrelated behaviors out of your domain classes.
- You want to avoid `instanceof` chains to figure out what type you are dealing with.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Adding Operations to a Shopping Cart

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245816378-54f8d687.png

- **PhysicalItem** a product that gets shipped
- **DigitalItem** a downloadable product
- **SubscriptionItem** a recurring monthly plan

Each item needs to support multiple operations:

- Calculate tax
- Apply discount
- Generate invoice line
- Estimate delivery time

The simplest approach is to add all these methods to each item class:

**javascript**

```javascript
interface CartItem {
    double calculateTax();
    double applyDiscount(double percent);
    String generateInvoiceLine();
    String estimateDelivery();
}

class PhysicalItem implements CartItem {
    private String name;
    private double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    public double calculateTax()                  { return price * 0.18; }
    public double applyDiscount(double percent)   { return price - (price * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Physical): $" + price; }
    public String estimateDelivery()              { return "3-5 business days"; }
}

class DigitalItem implements CartItem {
    private String name;
    private double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    public double calculateTax()                  { return price * 0.12; }
    public double applyDiscount(double percent)   { return price - (price * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Digital): $" + price; }
    public String estimateDelivery()              { return "Instant download"; }
}

class SubscriptionItem implements CartItem {
    private String name;
    private double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    public double calculateTax()                  { return monthlyPrice * 0.05; }
    public double applyDiscount(double percent)   { return monthlyPrice - (monthlyPrice * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Subscription): $" + monthlyPrice + "/mo"; }
    public String estimateDelivery()              { return "Activated immediately"; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class CartItem(ABC):
    @abstractmethod
    def calculate_tax(self):
        pass

    @abstractmethod
    def apply_discount(self, percent):
        pass

    @abstractmethod
    def generate_invoice_line(self):
        pass

    @abstractmethod
    def estimate_delivery(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def calculate_tax(self):
        return self.price * 0.18

    def apply_discount(self, percent):
        return self.price - (self.price * percent / 100)

    def generate_invoice_line(self):
        return f"{self.name} (Physical): ${self.price}"

    def estimate_delivery(self):
        return "3-5 business days"


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def calculate_tax(self):
        return self.price * 0.12

    def apply_discount(self, percent):
        return self.price - (self.price * percent / 100)

    def generate_invoice_line(self):
        return f"{self.name} (Digital): ${self.price}"

    def estimate_delivery(self):
        return "Instant download"


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def calculate_tax(self):
        return self.monthly_price * 0.05

    def apply_discount(self, percent):
        return self.monthly_price - (self.monthly_price * percent / 100)

    def generate_invoice_line(self):
        return f"{self.name} (Subscription): ${self.monthly_price}/mo"

    def estimate_delivery(self):
        return "Activated immediately"


if __name__ == "__main__":
    item = PhysicalItem("Mechanical Keyboard", 120.00)
    print(item.generate_invoice_line())
    print(f"Tax: ${item.calculate_tax()}")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        System.out.println(item.generateInvoiceLine());
        System.out.println("Tax: $" + item.calculateTax());
    }
}

interface CartItem {
    double calculateTax();
    double applyDiscount(double percent);
    String generateInvoiceLine();
    String estimateDelivery();
}

class PhysicalItem implements CartItem {
    private String name;
    private double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    public double calculateTax()                  { return price * 0.18; }
    public double applyDiscount(double percent)   { return price - (price * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Physical): $" + price; }
    public String estimateDelivery()              { return "3-5 business days"; }
}

class DigitalItem implements CartItem {
    private String name;
    private double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    public double calculateTax()                  { return price * 0.12; }
    public double applyDiscount(double percent)   { return price - (price * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Digital): $" + price; }
    public String estimateDelivery()              { return "Instant download"; }
}

class SubscriptionItem implements CartItem {
    private String name;
    private double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    public double calculateTax()                  { return monthlyPrice * 0.05; }
    public double applyDiscount(double percent)   { return monthlyPrice - (monthlyPrice * percent / 100); }
    public String generateInvoiceLine()           { return name + " (Subscription): $" + monthlyPrice + "/mo"; }
    public String estimateDelivery()              { return "Activated immediately"; }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

string fmt(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v && string(buf).find('e') == string::npos) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

class CartItem {
public:
    virtual double calculateTax() = 0;
    virtual double applyDiscount(double percent) = 0;
    virtual string generateInvoiceLine() = 0;
    virtual string estimateDelivery() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    double calculateTax() override { return price * 0.18; }
    double applyDiscount(double percent) override { return price - (price * percent / 100); }
    string generateInvoiceLine() override { return name + " (Physical): $" + fmt(price); }
    string estimateDelivery() override { return "3-5 business days"; }
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    double calculateTax() override { return price * 0.12; }
    double applyDiscount(double percent) override { return price - (price * percent / 100); }
    string generateInvoiceLine() override { return name + " (Digital): $" + fmt(price); }
    string estimateDelivery() override { return "Instant download"; }
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    double calculateTax() override { return monthlyPrice * 0.05; }
    double applyDiscount(double percent) override { return monthlyPrice - (monthlyPrice * percent / 100); }
    string generateInvoiceLine() override { return name + " (Subscription): $" + fmt(monthlyPrice) + "/mo"; }
    string estimateDelivery() override { return "Activated immediately"; }
};

int main() {
    PhysicalItem item("Mechanical Keyboard", 120.00);
    cout << item.generateInvoiceLine() << endl;
    cout << "Tax: $" << fmt(item.calculateTax()) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

interface CartItem
{
    double CalculateTax();
    double ApplyDiscount(double percent);
    string GenerateInvoiceLine();
    string EstimateDelivery();
}

class PhysicalItem : CartItem
{
    private string name;
    private double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public double CalculateTax() { return price * 0.18; }
    public double ApplyDiscount(double percent) { return price - (price * percent / 100); }
    public string GenerateInvoiceLine() { return name + " (Physical): $" + Fmt.Num(price); }
    public string EstimateDelivery() { return "3-5 business days"; }
}

class DigitalItem : CartItem
{
    private string name;
    private double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public double CalculateTax() { return price * 0.12; }
    public double ApplyDiscount(double percent) { return price - (price * percent / 100); }
    public string GenerateInvoiceLine() { return name + " (Digital): $" + Fmt.Num(price); }
    public string EstimateDelivery() { return "Instant download"; }
}

class SubscriptionItem : CartItem
{
    private string name;
    private double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public double CalculateTax() { return monthlyPrice * 0.05; }
    public double ApplyDiscount(double percent) { return monthlyPrice - (monthlyPrice * percent / 100); }
    public string GenerateInvoiceLine() { return name + " (Subscription): $" + Fmt.Num(monthlyPrice) + "/mo"; }
    public string EstimateDelivery() { return "Activated immediately"; }
}

static class Fmt
{
    public static string Num(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        for (int p = 1; p <= 17; p++)
        {
            string t = v.ToString("G" + p, CultureInfo.InvariantCulture);
            if (!t.Contains("E") && double.Parse(t, CultureInfo.InvariantCulture) == v)
            {
                s = t;
                break;
            }
        }
        if (!s.Contains(".") && !s.Contains("E"))
        {
            s += ".0";
        }
        return s;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        Console.WriteLine(item.GenerateInvoiceLine());
        Console.WriteLine("Tax: $" + Fmt.Num(item.CalculateTax()));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type CartItem interface {
	CalculateTax() float64
	ApplyDiscount(percent float64) float64
	GenerateInvoiceLine() string
	EstimateDelivery() string
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) CalculateTax() float64 { return i.price * 0.18 }
func (i *PhysicalItem) ApplyDiscount(percent float64) float64 {
	return i.price - (i.price * percent / 100)
}
func (i *PhysicalItem) GenerateInvoiceLine() string {
	return i.name + " (Physical): $" + formatDouble(i.price)
}
func (i *PhysicalItem) EstimateDelivery() string { return "3-5 business days" }

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) CalculateTax() float64 { return i.price * 0.12 }
func (i *DigitalItem) ApplyDiscount(percent float64) float64 {
	return i.price - (i.price * percent / 100)
}
func (i *DigitalItem) GenerateInvoiceLine() string {
	return i.name + " (Digital): $" + formatDouble(i.price)
}
func (i *DigitalItem) EstimateDelivery() string { return "Instant download" }

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) CalculateTax() float64 { return i.monthlyPrice * 0.05 }
func (i *SubscriptionItem) ApplyDiscount(percent float64) float64 {
	return i.monthlyPrice - (i.monthlyPrice * percent / 100)
}
func (i *SubscriptionItem) GenerateInvoiceLine() string {
	return i.name + " (Subscription): $" + formatDouble(i.monthlyPrice) + "/mo"
}
func (i *SubscriptionItem) EstimateDelivery() string { return "Activated immediately" }

func main() {
	var item CartItem = NewPhysicalItem("Mechanical Keyboard", 120.00)
	fmt.Println(item.GenerateInvoiceLine())
	fmt.Println("Tax: $" + formatDouble(item.CalculateTax()))
}

```

#### 

#### Why This Breaks Down

**1. Violates Single Responsibility** Each item class now contains tax logic, discount logic, invoice logic, and delivery logic all completely unrelated to what an item actually is. The classes are bloated and hard to maintain.

**2. Hard to Extend** Need a new operation like `exportToAccountingSoftware()` or `calculateShippingWeight()`? You must open every single item class and add the method. Three classes today, ten classes tomorrow the problem compounds fast. This violates the Open/Closed Principle.

**3. You Don't Always Control the Classes** What if item classes come from a third-party library or are auto-generated? You cannot add methods directly.

**4. Scattered Logic** Tax calculation logic for all item types is spread across three different classes. To understand how tax works, you have to jump between files. Changing the tax rules means hunting through every class.

---

#### What We Really Need

- Keep item classes clean they should only know what they are, not what can be done with them.
- Add new operations without modifying existing item classes.
- Keep all logic for one operation tax, discount, invoice in one place.

This is exactly what the **Visitor Pattern** is designed to solve.

---

## 2. What is the Visitor Pattern?

The Visitor Pattern lets you separate algorithms from the objects they operate on. It enables you to add new operations to a class hierarchy without modifying the classes themselves.

Two characteristics define it:

**1. Separation of algorithm and structure** The item classes stay clean they only hold their data. All operational logic lives in separate visitor classes. Tax logic lives in `TaxVisitor`. Discount logic lives in `DiscountVisitor`. Each operation is completely isolated.

**2. Double dispatch** The correct method to call is determined by both the type of the element and the type of the visitor. The element calls back the visitor with `this` which tells the visitor exactly what concrete type it is dealing with. This two-step dispatch eliminates all `instanceof` checks.

> **Note**
> 
> **Real-World Analogy**
> 
> Think about a shopping mall inspection.
> 
> The mall has different types of stores a food court, a clothing shop, an electronics store. Different inspectors visit the mall a health inspector, a fire safety officer, an electrical auditor. Each inspector visits every store and applies their own rules.
> 
> The stores do not need to know how to evaluate their own fire safety or electrical wiring. They just open the door and let each inspector do their job. Adding a new type of inspection say a noise compliance audit does not require changing any store. You just bring in a new inspector.
> 
> The Visitor Pattern works the same way elements accept visitors, and new operations are just new visitors.

**Class Diagram**

![image.png](../images/visitor/1778245816711-0f33791d.png)

---

### The Four Participants

**Element Interface `CartItem`** Declares only `accept(ItemVisitor)` plus basic getters. No operation logic anywhere. The `accept()`method is the entry point for double dispatch each element calls back the visitor with `this`, telling it exactly which concrete type it is dealing with.

**Concrete Elements `PhysicalItem`, `DigitalItem`, `SubscriptionItem`** Each implements `accept()` by calling the correct visitor method  `visitor.visitPhysical(this)`, `visitor.visitDigital(this)`, `visitor.visitSubscription(this)`. That one line is all the pattern needs from the element side.

**Visitor Interface `ItemVisitor`** Declares a `visit` method for every concrete element type. Every new operation implements this interface. The compiler enforces that every visitor handles every element type.

**Concrete Visitors `TaxVisitor`, `DiscountVisitor`, `InvoiceVisitor`** Each implements one complete operation across all item types. All tax logic lives in `TaxVisitor`. All discount logic lives in `DiscountVisitor`. Add a new operation create one new visitor class, zero changes to items.

---

## 3. How It Works

The Visitor workflow involves a two-step dispatch that routes execution to the right method based on both the element type and the visitor type.

---

**Sequence Diagram**

![image.png](../images/visitor/1778245817029-4d845d74.png)

**Step 1** The client creates a concrete visitor `TaxVisitor`, `DiscountVisitor`, or `InvoiceVisitor`.

**Step 2** The client iterates over the cart items and calls `item.accept(visitor)` on each one.

**Step 3** Inside `accept()` each element calls back the visitor's specific method `visitor.visitPhysical(this)` for a `PhysicalItem`, `visitor.visitDigital(this)` for a `DigitalItem`. This is the **double dispatch** the element resolves its own concrete type.

**Step 4** The visitor's `visitPhysical()` or `visitDigital()` method runs and performs the operation using the element's own data.

**Step 5** To add a new operation say `DeliveryEstimateVisitor` you create one new visitor class. Zero element classes change.

---

## 4. Implementing Visitor Pattern

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245817610-fd38ef11.png

Let's refactor the shopping cart system using the Visitor Pattern to perform three operations tax calculation, discount application, and invoice generation without putting any operational logic inside the item classes.

#### Step 1: Define the Element Interface

**javascript**

```javascript
interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}
```

**python**

```python
from abc import ABC, abstractmethod


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


if __name__ == "__main__":
    print("CartItem interface defined.")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("CartItem interface defined.");
    }
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

interface ItemVisitor {
    void visitPhysical(Object item);
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ItemVisitor;

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class ItemVisitor {
public:
    virtual void visitPhysical(void* item) = 0;
    virtual ~ItemVisitor() = default;
};

int main() {
    cout << "CartItem interface defined." << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

interface ItemVisitor
{
    void VisitPhysical(object item);
}

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine("CartItem interface defined.");
    }
}

```

**go**

```go
package main

import "fmt"

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type ItemVisitor interface {
	VisitPhysical(item interface{})
}

func main() {
	fmt.Println("CartItem interface defined.")
}

```

#### Step 2: Create Concrete Element Classes

Each item implements `accept()` and calls back the correct visitor method. That one line is all the pattern needs from the element side.

**javascript**

```javascript
class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


if __name__ == "__main__":
    item = PhysicalItem("Mechanical Keyboard", 120.00)
    print(f"{item.get_name()}: ${item.get_price()}")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        System.out.println(item.getName() + ": $" + item.getPrice());
    }
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

string fmt(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v && string(buf).find('e') == string::npos) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

int main() {
    PhysicalItem item("Mechanical Keyboard", 120.00);
    CartItem& cartItem = item;
    cout << cartItem.getName() << ": $" << fmt(cartItem.getPrice()) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        for (int p = 1; p <= 17; p++)
        {
            string t = v.ToString("G" + p, CultureInfo.InvariantCulture);
            if (!t.Contains("E") && double.Parse(t, CultureInfo.InvariantCulture) == v)
            {
                s = t;
                break;
            }
        }
        if (!s.Contains(".") && !s.Contains("E"))
        {
            s += ".0";
        }
        return s;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        Console.WriteLine(item.GetName() + ": $" + Fmt.Num(item.GetPrice()));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

func main() {
	var item CartItem = NewPhysicalItem("Mechanical Keyboard", 120.00)
	fmt.Println(item.GetName() + ": $" + formatDouble(item.GetPrice()))
}

```

#### Step 3: Define the Visitor Interface

**javascript**

```javascript
interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}
```

**python**

```python
from abc import ABC, abstractmethod


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


if __name__ == "__main__":
    print("ItemVisitor interface defined.")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("ItemVisitor interface defined.");
    }
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

int main() {
    cout << "ItemVisitor interface defined." << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine("ItemVisitor interface defined.");
    }
}

```

**go**

```go
package main

import "fmt"

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

func main() {
	fmt.Println("ItemVisitor interface defined.")
}

```

#### Step 4: Implement Concrete Visitors

**TaxVisitor**

**javascript**

```javascript
class TaxVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        double tax = item.getPrice() * 0.18;
        System.out.println("Tax [Physical] " + item.getName() +
                           ": $" + tax);
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double tax = item.getPrice() * 0.12;
        System.out.println("Tax [Digital] " + item.getName() +
                           ": $" + tax);
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        double tax = item.getPrice() * 0.05;
        System.out.println("Tax [Subscription] " + item.getName() +
                           ": $" + tax);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


class TaxVisitor(ItemVisitor):
    def visit_physical(self, item):
        tax = item.get_price() * 0.18
        print(f"Tax [Physical] {item.get_name()}: ${tax:.2f}")

    def visit_digital(self, item):
        tax = item.get_price() * 0.12
        print(f"Tax [Digital] {item.get_name()}: ${tax:.2f}")

    def visit_subscription(self, item):
        tax = item.get_price() * 0.05
        print(f"Tax [Subscription] {item.get_name()}: ${tax:.2f}")


if __name__ == "__main__":
    item = PhysicalItem("Mechanical Keyboard", 120.00)
    tax_visitor = TaxVisitor()
    item.accept(tax_visitor)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor taxVisitor = new TaxVisitor();
        item.accept(taxVisitor);
    }
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

class TaxVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        double tax = item.getPrice() * 0.18;
        System.out.println("Tax [Physical] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double tax = item.getPrice() * 0.12;
        System.out.println("Tax [Digital] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        double tax = item.getPrice() * 0.05;
        System.out.println("Tax [Subscription] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

string fmt(double v) {
    char buf[64];
    snprintf(buf, sizeof(buf), "%.2f", v);
    return buf;
}

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

class TaxVisitor : public ItemVisitor {
public:
    void visitPhysical(PhysicalItem& item) override {
        double tax = item.getPrice() * 0.18;
        cout << "Tax [Physical] " << item.getName() << ": $" << fmt(tax) << endl;
    }

    void visitDigital(DigitalItem& item) override {
        double tax = item.getPrice() * 0.12;
        cout << "Tax [Digital] " << item.getName() << ": $" << fmt(tax) << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        double tax = item.getPrice() * 0.05;
        cout << "Tax [Subscription] " << item.getName() << ": $" << fmt(tax) << endl;
    }
};

int main() {
    PhysicalItem item("Mechanical Keyboard", 120.00);
    TaxVisitor taxVisitor;
    item.accept(taxVisitor);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

class TaxVisitor : ItemVisitor
{
    public void VisitPhysical(PhysicalItem item)
    {
        double tax = item.GetPrice() * 0.18;
        Console.WriteLine("Tax [Physical] " + item.GetName() + ": $" + Fmt.Num(tax));
    }

    public void VisitDigital(DigitalItem item)
    {
        double tax = item.GetPrice() * 0.12;
        Console.WriteLine("Tax [Digital] " + item.GetName() + ": $" + Fmt.Num(tax));
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        double tax = item.GetPrice() * 0.05;
        Console.WriteLine("Tax [Subscription] " + item.GetName() + ": $" + Fmt.Num(tax));
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        return v.ToString("0.00", CultureInfo.InvariantCulture);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor taxVisitor = new TaxVisitor();
        item.Accept(taxVisitor);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func formatDouble(v float64) string {
	return strconv.FormatFloat(v, 'f', 2, 64)
}

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

type TaxVisitor struct{}

func (v *TaxVisitor) VisitPhysical(item *PhysicalItem) {
	tax := item.GetPrice() * 0.18
	fmt.Println("Tax [Physical] " + item.GetName() + ": $" + formatDouble(tax))
}

func (v *TaxVisitor) VisitDigital(item *DigitalItem) {
	tax := item.GetPrice() * 0.12
	fmt.Println("Tax [Digital] " + item.GetName() + ": $" + formatDouble(tax))
}

func (v *TaxVisitor) VisitSubscription(item *SubscriptionItem) {
	tax := item.GetPrice() * 0.05
	fmt.Println("Tax [Subscription] " + item.GetName() + ": $" + formatDouble(tax))
}

func main() {
	var item CartItem = NewPhysicalItem("Mechanical Keyboard", 120.00)
	var taxVisitor ItemVisitor = &TaxVisitor{}
	item.Accept(taxVisitor)
}

```

**DiscountVisitor**

**javascript**

```javascript
class DiscountVisitor implements ItemVisitor {
    private final double percent;

    public DiscountVisitor(double percent) {
        this.percent = percent;
    }

    @Override
    public void visitPhysical(PhysicalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Physical] " + item.getName() +
                           ": $" + item.getPrice() + " → $" + discounted);
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Digital] " + item.getName() +
                           ": $" + item.getPrice() + " → $" + discounted);
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("Discount [Subscription] " + item.getName() +
                           ": Subscriptions are not discountable.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


class DiscountVisitor(ItemVisitor):
    def __init__(self, percent):
        self.percent = percent

    def visit_physical(self, item):
        discounted = item.get_price() * (1 - self.percent / 100)
        print(f"Discount [Physical] {item.get_name()}: ${item.get_price():.2f} -> ${discounted:.2f}")

    def visit_digital(self, item):
        discounted = item.get_price() * (1 - self.percent / 100)
        print(f"Discount [Digital] {item.get_name()}: ${item.get_price():.2f} -> ${discounted:.2f}")

    def visit_subscription(self, item):
        print(f"Discount [Subscription] {item.get_name()}: Subscriptions are not discountable.")


if __name__ == "__main__":
    item = PhysicalItem("Mechanical Keyboard", 120.00)
    discount_visitor = DiscountVisitor(10)
    item.accept(discount_visitor)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor discountVisitor = new DiscountVisitor(10);
        item.accept(discountVisitor);
    }
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

class DiscountVisitor implements ItemVisitor {
    private final double percent;

    public DiscountVisitor(double percent) {
        this.percent = percent;
    }

    @Override
    public void visitPhysical(PhysicalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Physical] " + item.getName() +
                           ": $" + String.format("%.2f", item.getPrice()) +
                           " -> $" + String.format("%.2f", discounted));
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Digital] " + item.getName() +
                           ": $" + String.format("%.2f", item.getPrice()) +
                           " -> $" + String.format("%.2f", discounted));
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("Discount [Subscription] " + item.getName() +
                           ": Subscriptions are not discountable.");
    }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

string fmt(double v) {
    char buf[64];
    snprintf(buf, sizeof(buf), "%.2f", v);
    return buf;
}

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

class DiscountVisitor : public ItemVisitor {
    double percent;
public:
    DiscountVisitor(double percent) : percent(percent) {}

    void visitPhysical(PhysicalItem& item) override {
        double discounted = item.getPrice() * (1 - percent / 100);
        cout << "Discount [Physical] " << item.getName() << ": $" << fmt(item.getPrice()) << " -> $" << fmt(discounted) << endl;
    }

    void visitDigital(DigitalItem& item) override {
        double discounted = item.getPrice() * (1 - percent / 100);
        cout << "Discount [Digital] " << item.getName() << ": $" << fmt(item.getPrice()) << " -> $" << fmt(discounted) << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        cout << "Discount [Subscription] " << item.getName() << ": Subscriptions are not discountable." << endl;
    }
};

int main() {
    PhysicalItem item("Mechanical Keyboard", 120.00);
    DiscountVisitor discountVisitor(10);
    item.accept(discountVisitor);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

class DiscountVisitor : ItemVisitor
{
    private readonly double percent;

    public DiscountVisitor(double percent)
    {
        this.percent = percent;
    }

    public void VisitPhysical(PhysicalItem item)
    {
        double discounted = item.GetPrice() * (1 - percent / 100);
        Console.WriteLine("Discount [Physical] " + item.GetName() + ": $" + Fmt.Num(item.GetPrice()) + " -> $" + Fmt.Num(discounted));
    }

    public void VisitDigital(DigitalItem item)
    {
        double discounted = item.GetPrice() * (1 - percent / 100);
        Console.WriteLine("Discount [Digital] " + item.GetName() + ": $" + Fmt.Num(item.GetPrice()) + " -> $" + Fmt.Num(discounted));
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        Console.WriteLine("Discount [Subscription] " + item.GetName() + ": Subscriptions are not discountable.");
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        return v.ToString("0.00", CultureInfo.InvariantCulture);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor discountVisitor = new DiscountVisitor(10);
        item.Accept(discountVisitor);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func formatDouble(v float64) string {
	return strconv.FormatFloat(v, 'f', 2, 64)
}

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

type DiscountVisitor struct {
	percent float64
}

func NewDiscountVisitor(percent float64) *DiscountVisitor {
	return &DiscountVisitor{percent: percent}
}

func (v *DiscountVisitor) VisitPhysical(item *PhysicalItem) {
	discounted := item.GetPrice() * (1 - v.percent/100)
	fmt.Println("Discount [Physical] " + item.GetName() + ": $" + formatDouble(item.GetPrice()) + " -> $" + formatDouble(discounted))
}

func (v *DiscountVisitor) VisitDigital(item *DigitalItem) {
	discounted := item.GetPrice() * (1 - v.percent/100)
	fmt.Println("Discount [Digital] " + item.GetName() + ": $" + formatDouble(item.GetPrice()) + " -> $" + formatDouble(discounted))
}

func (v *DiscountVisitor) VisitSubscription(item *SubscriptionItem) {
	fmt.Println("Discount [Subscription] " + item.GetName() + ": Subscriptions are not discountable.")
}

func main() {
	var item CartItem = NewPhysicalItem("Mechanical Keyboard", 120.00)
	var discountVisitor ItemVisitor = NewDiscountVisitor(10)
	item.Accept(discountVisitor)
}

```

**InvoiceVisitor**

**javascript**

```javascript
class InvoiceVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Physical | Price: $" + item.getPrice() +
                           " | Ships in 3-5 days");
    }

    @Override
    public void visitDigital(DigitalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Digital | Price: $" + item.getPrice() +
                           " | Instant download");
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Subscription | Price: $" + item.getPrice() +
                           "/mo | Activates immediately");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


class InvoiceVisitor(ItemVisitor):
    def visit_physical(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Physical | Price: ${item.get_price():.2f} | Ships in 3-5 days")

    def visit_digital(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Digital | Price: ${item.get_price():.2f} | Instant download")

    def visit_subscription(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Subscription | Price: ${item.get_price():.2f}/mo | Activates immediately")


if __name__ == "__main__":
    item = PhysicalItem("Mechanical Keyboard", 120.00)
    invoice_visitor = InvoiceVisitor()
    item.accept(invoice_visitor)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor invoiceVisitor = new InvoiceVisitor();
        item.accept(invoiceVisitor);
    }
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

class InvoiceVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Physical | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           " | Ships in 3-5 days");
    }

    @Override
    public void visitDigital(DigitalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Digital | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           " | Instant download");
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Subscription | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           "/mo | Activates immediately");
    }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

string fmt(double v) {
    char buf[64];
    snprintf(buf, sizeof(buf), "%.2f", v);
    return buf;
}

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

class InvoiceVisitor : public ItemVisitor {
public:
    void visitPhysical(PhysicalItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Physical | Price: $" << fmt(item.getPrice()) << " | Ships in 3-5 days" << endl;
    }

    void visitDigital(DigitalItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Digital | Price: $" << fmt(item.getPrice()) << " | Instant download" << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Subscription | Price: $" << fmt(item.getPrice()) << "/mo | Activates immediately" << endl;
    }
};

int main() {
    PhysicalItem item("Mechanical Keyboard", 120.00);
    InvoiceVisitor invoiceVisitor;
    item.accept(invoiceVisitor);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

class InvoiceVisitor : ItemVisitor
{
    public void VisitPhysical(PhysicalItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Physical | Price: $" + Fmt.Num(item.GetPrice()) + " | Ships in 3-5 days");
    }

    public void VisitDigital(DigitalItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Digital | Price: $" + Fmt.Num(item.GetPrice()) + " | Instant download");
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Subscription | Price: $" + Fmt.Num(item.GetPrice()) + "/mo | Activates immediately");
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        return v.ToString("0.00", CultureInfo.InvariantCulture);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CartItem item = new PhysicalItem("Mechanical Keyboard", 120.00);
        ItemVisitor invoiceVisitor = new InvoiceVisitor();
        item.Accept(invoiceVisitor);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func formatDouble(v float64) string {
	return strconv.FormatFloat(v, 'f', 2, 64)
}

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

type InvoiceVisitor struct{}

func (v *InvoiceVisitor) VisitPhysical(item *PhysicalItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Physical | Price: $" + formatDouble(item.GetPrice()) + " | Ships in 3-5 days")
}

func (v *InvoiceVisitor) VisitDigital(item *DigitalItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Digital | Price: $" + formatDouble(item.GetPrice()) + " | Instant download")
}

func (v *InvoiceVisitor) VisitSubscription(item *SubscriptionItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Subscription | Price: $" + formatDouble(item.GetPrice()) + "/mo | Activates immediately")
}

func main() {
	var item CartItem = NewPhysicalItem("Mechanical Keyboard", 120.00)
	var invoiceVisitor ItemVisitor = &InvoiceVisitor{}
	item.Accept(invoiceVisitor)
}

```

#### Step 5: Client Code

**javascript**

```javascript
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<CartItem> cart = List.of(
            new PhysicalItem("Mechanical Keyboard", 120.00),
            new DigitalItem("Photoshop License",    55.00),
            new SubscriptionItem("Netflix Plan",    15.00)
        );

        System.out.println("=== Tax Calculation ===");
        ItemVisitor taxVisitor = new TaxVisitor();
        for (CartItem item : cart) item.accept(taxVisitor);

        System.out.println("\n=== Applying 10% Discount ===");
        ItemVisitor discountVisitor = new DiscountVisitor(10);
        for (CartItem item : cart) item.accept(discountVisitor);

        System.out.println("\n=== Generating Invoice ===");
        ItemVisitor invoiceVisitor = new InvoiceVisitor();
        for (CartItem item : cart) item.accept(invoiceVisitor);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ItemVisitor(ABC):
    @abstractmethod
    def visit_physical(self, item):
        pass

    @abstractmethod
    def visit_digital(self, item):
        pass

    @abstractmethod
    def visit_subscription(self, item):
        pass


class CartItem(ABC):
    @abstractmethod
    def accept(self, visitor):
        pass

    @abstractmethod
    def get_name(self):
        pass

    @abstractmethod
    def get_price(self):
        pass


class PhysicalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_physical(self)


class DigitalItem(CartItem):
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.price

    def accept(self, visitor):
        visitor.visit_digital(self)


class SubscriptionItem(CartItem):
    def __init__(self, name, monthly_price):
        self.name = name
        self.monthly_price = monthly_price

    def get_name(self):
        return self.name

    def get_price(self):
        return self.monthly_price

    def accept(self, visitor):
        visitor.visit_subscription(self)


class TaxVisitor(ItemVisitor):
    def visit_physical(self, item):
        tax = item.get_price() * 0.18
        print(f"Tax [Physical] {item.get_name()}: ${tax:.2f}")

    def visit_digital(self, item):
        tax = item.get_price() * 0.12
        print(f"Tax [Digital] {item.get_name()}: ${tax:.2f}")

    def visit_subscription(self, item):
        tax = item.get_price() * 0.05
        print(f"Tax [Subscription] {item.get_name()}: ${tax:.2f}")


class DiscountVisitor(ItemVisitor):
    def __init__(self, percent):
        self.percent = percent

    def visit_physical(self, item):
        discounted = item.get_price() * (1 - self.percent / 100)
        print(f"Discount [Physical] {item.get_name()}: ${item.get_price():.2f} -> ${discounted:.2f}")

    def visit_digital(self, item):
        discounted = item.get_price() * (1 - self.percent / 100)
        print(f"Discount [Digital] {item.get_name()}: ${item.get_price():.2f} -> ${discounted:.2f}")

    def visit_subscription(self, item):
        print(f"Discount [Subscription] {item.get_name()}: Subscriptions are not discountable.")


class InvoiceVisitor(ItemVisitor):
    def visit_physical(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Physical | Price: ${item.get_price():.2f} | Ships in 3-5 days")

    def visit_digital(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Digital | Price: ${item.get_price():.2f} | Instant download")

    def visit_subscription(self, item):
        print(f"INVOICE: {item.get_name()} | Type: Subscription | Price: ${item.get_price():.2f}/mo | Activates immediately")


if __name__ == "__main__":
    cart = [
        PhysicalItem("Mechanical Keyboard", 120.00),
        DigitalItem("Photoshop License", 55.00),
        SubscriptionItem("Netflix Plan", 15.00),
    ]

    print("=== Tax Calculation ===")
    tax_visitor = TaxVisitor()
    for item in cart:
        item.accept(tax_visitor)

    print("\n=== Applying 10% Discount ===")
    discount_visitor = DiscountVisitor(10)
    for item in cart:
        item.accept(discount_visitor)

    print("\n=== Generating Invoice ===")
    invoice_visitor = InvoiceVisitor()
    for item in cart:
        item.accept(invoice_visitor)

```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<CartItem> cart = List.of(
            new PhysicalItem("Mechanical Keyboard", 120.00),
            new DigitalItem("Photoshop License",    55.00),
            new SubscriptionItem("Netflix Plan",    15.00)
        );

        System.out.println("=== Tax Calculation ===");
        ItemVisitor taxVisitor = new TaxVisitor();
        for (CartItem item : cart) item.accept(taxVisitor);

        System.out.println("\n=== Applying 10% Discount ===");
        ItemVisitor discountVisitor = new DiscountVisitor(10);
        for (CartItem item : cart) item.accept(discountVisitor);

        System.out.println("\n=== Generating Invoice ===");
        ItemVisitor invoiceVisitor = new InvoiceVisitor();
        for (CartItem item : cart) item.accept(invoiceVisitor);
    }
}

interface ItemVisitor {
    void visitPhysical(PhysicalItem item);
    void visitDigital(DigitalItem item);
    void visitSubscription(SubscriptionItem item);
}

interface CartItem {
    void accept(ItemVisitor visitor);
    String getName();
    double getPrice();
}

class PhysicalItem implements CartItem {
    private final String name;
    private final double price;

    public PhysicalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitPhysical(this);
    }
}

class DigitalItem implements CartItem {
    private final String name;
    private final double price;

    public DigitalItem(String name, double price) {
        this.name  = name;
        this.price = price;
    }

    @Override public String getName()  { return name;  }
    @Override public double getPrice() { return price; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitDigital(this);
    }
}

class SubscriptionItem implements CartItem {
    private final String name;
    private final double monthlyPrice;

    public SubscriptionItem(String name, double monthlyPrice) {
        this.name         = name;
        this.monthlyPrice = monthlyPrice;
    }

    @Override public String getName()  { return name;         }
    @Override public double getPrice() { return monthlyPrice; }

    @Override
    public void accept(ItemVisitor visitor) {
        visitor.visitSubscription(this);
    }
}

class TaxVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        double tax = item.getPrice() * 0.18;
        System.out.println("Tax [Physical] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double tax = item.getPrice() * 0.12;
        System.out.println("Tax [Digital] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        double tax = item.getPrice() * 0.05;
        System.out.println("Tax [Subscription] " + item.getName() +
                           ": $" + String.format("%.2f", tax));
    }
}

class DiscountVisitor implements ItemVisitor {
    private final double percent;

    public DiscountVisitor(double percent) {
        this.percent = percent;
    }

    @Override
    public void visitPhysical(PhysicalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Physical] " + item.getName() +
                           ": $" + String.format("%.2f", item.getPrice()) +
                           " -> $" + String.format("%.2f", discounted));
    }

    @Override
    public void visitDigital(DigitalItem item) {
        double discounted = item.getPrice() * (1 - percent / 100);
        System.out.println("Discount [Digital] " + item.getName() +
                           ": $" + String.format("%.2f", item.getPrice()) +
                           " -> $" + String.format("%.2f", discounted));
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("Discount [Subscription] " + item.getName() +
                           ": Subscriptions are not discountable.");
    }
}

class InvoiceVisitor implements ItemVisitor {
    @Override
    public void visitPhysical(PhysicalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Physical | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           " | Ships in 3-5 days");
    }

    @Override
    public void visitDigital(DigitalItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Digital | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           " | Instant download");
    }

    @Override
    public void visitSubscription(SubscriptionItem item) {
        System.out.println("INVOICE: " + item.getName() +
                           " | Type: Subscription | Price: $" +
                           String.format("%.2f", item.getPrice()) +
                           "/mo | Activates immediately");
    }
}

```

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

string fmt(double v) {
    char buf[64];
    snprintf(buf, sizeof(buf), "%.2f", v);
    return buf;
}

class PhysicalItem;
class DigitalItem;
class SubscriptionItem;

class ItemVisitor {
public:
    virtual void visitPhysical(PhysicalItem& item) = 0;
    virtual void visitDigital(DigitalItem& item) = 0;
    virtual void visitSubscription(SubscriptionItem& item) = 0;
    virtual ~ItemVisitor() = default;
};

class CartItem {
public:
    virtual void accept(ItemVisitor& visitor) = 0;
    virtual string getName() = 0;
    virtual double getPrice() = 0;
    virtual ~CartItem() = default;
};

class PhysicalItem : public CartItem {
    string name;
    double price;
public:
    PhysicalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class DigitalItem : public CartItem {
    string name;
    double price;
public:
    DigitalItem(string name, double price) : name(name), price(price) {}

    string getName() override { return name; }
    double getPrice() override { return price; }

    void accept(ItemVisitor& visitor) override;
};

class SubscriptionItem : public CartItem {
    string name;
    double monthlyPrice;
public:
    SubscriptionItem(string name, double monthlyPrice) : name(name), monthlyPrice(monthlyPrice) {}

    string getName() override { return name; }
    double getPrice() override { return monthlyPrice; }

    void accept(ItemVisitor& visitor) override;
};

void PhysicalItem::accept(ItemVisitor& visitor) { visitor.visitPhysical(*this); }
void DigitalItem::accept(ItemVisitor& visitor) { visitor.visitDigital(*this); }
void SubscriptionItem::accept(ItemVisitor& visitor) { visitor.visitSubscription(*this); }

class TaxVisitor : public ItemVisitor {
public:
    void visitPhysical(PhysicalItem& item) override {
        double tax = item.getPrice() * 0.18;
        cout << "Tax [Physical] " << item.getName() << ": $" << fmt(tax) << endl;
    }

    void visitDigital(DigitalItem& item) override {
        double tax = item.getPrice() * 0.12;
        cout << "Tax [Digital] " << item.getName() << ": $" << fmt(tax) << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        double tax = item.getPrice() * 0.05;
        cout << "Tax [Subscription] " << item.getName() << ": $" << fmt(tax) << endl;
    }
};

class DiscountVisitor : public ItemVisitor {
    double percent;
public:
    DiscountVisitor(double percent) : percent(percent) {}

    void visitPhysical(PhysicalItem& item) override {
        double discounted = item.getPrice() * (1 - percent / 100);
        cout << "Discount [Physical] " << item.getName() << ": $" << fmt(item.getPrice()) << " -> $" << fmt(discounted) << endl;
    }

    void visitDigital(DigitalItem& item) override {
        double discounted = item.getPrice() * (1 - percent / 100);
        cout << "Discount [Digital] " << item.getName() << ": $" << fmt(item.getPrice()) << " -> $" << fmt(discounted) << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        cout << "Discount [Subscription] " << item.getName() << ": Subscriptions are not discountable." << endl;
    }
};

class InvoiceVisitor : public ItemVisitor {
public:
    void visitPhysical(PhysicalItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Physical | Price: $" << fmt(item.getPrice()) << " | Ships in 3-5 days" << endl;
    }

    void visitDigital(DigitalItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Digital | Price: $" << fmt(item.getPrice()) << " | Instant download" << endl;
    }

    void visitSubscription(SubscriptionItem& item) override {
        cout << "INVOICE: " << item.getName() << " | Type: Subscription | Price: $" << fmt(item.getPrice()) << "/mo | Activates immediately" << endl;
    }
};

int main() {
    PhysicalItem keyboard("Mechanical Keyboard", 120.00);
    DigitalItem photoshop("Photoshop License", 55.00);
    SubscriptionItem netflix("Netflix Plan", 15.00);

    vector<CartItem*> cart = { &keyboard, &photoshop, &netflix };

    cout << "=== Tax Calculation ===" << endl;
    TaxVisitor taxVisitor;
    for (auto item : cart) item->accept(taxVisitor);

    cout << endl << "=== Applying 10% Discount ===" << endl;
    DiscountVisitor discountVisitor(10);
    for (auto item : cart) item->accept(discountVisitor);

    cout << endl << "=== Generating Invoice ===" << endl;
    InvoiceVisitor invoiceVisitor;
    for (auto item : cart) item->accept(invoiceVisitor);

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

interface ItemVisitor
{
    void VisitPhysical(PhysicalItem item);
    void VisitDigital(DigitalItem item);
    void VisitSubscription(SubscriptionItem item);
}

interface CartItem
{
    void Accept(ItemVisitor visitor);
    string GetName();
    double GetPrice();
}

class PhysicalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public PhysicalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitPhysical(this);
    }
}

class DigitalItem : CartItem
{
    private readonly string name;
    private readonly double price;

    public DigitalItem(string name, double price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitDigital(this);
    }
}

class SubscriptionItem : CartItem
{
    private readonly string name;
    private readonly double monthlyPrice;

    public SubscriptionItem(string name, double monthlyPrice)
    {
        this.name = name;
        this.monthlyPrice = monthlyPrice;
    }

    public string GetName() { return name; }
    public double GetPrice() { return monthlyPrice; }

    public void Accept(ItemVisitor visitor)
    {
        visitor.VisitSubscription(this);
    }
}

class TaxVisitor : ItemVisitor
{
    public void VisitPhysical(PhysicalItem item)
    {
        double tax = item.GetPrice() * 0.18;
        Console.WriteLine("Tax [Physical] " + item.GetName() + ": $" + Fmt.Num(tax));
    }

    public void VisitDigital(DigitalItem item)
    {
        double tax = item.GetPrice() * 0.12;
        Console.WriteLine("Tax [Digital] " + item.GetName() + ": $" + Fmt.Num(tax));
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        double tax = item.GetPrice() * 0.05;
        Console.WriteLine("Tax [Subscription] " + item.GetName() + ": $" + Fmt.Num(tax));
    }
}

class DiscountVisitor : ItemVisitor
{
    private readonly double percent;

    public DiscountVisitor(double percent)
    {
        this.percent = percent;
    }

    public void VisitPhysical(PhysicalItem item)
    {
        double discounted = item.GetPrice() * (1 - percent / 100);
        Console.WriteLine("Discount [Physical] " + item.GetName() + ": $" + Fmt.Num(item.GetPrice()) + " -> $" + Fmt.Num(discounted));
    }

    public void VisitDigital(DigitalItem item)
    {
        double discounted = item.GetPrice() * (1 - percent / 100);
        Console.WriteLine("Discount [Digital] " + item.GetName() + ": $" + Fmt.Num(item.GetPrice()) + " -> $" + Fmt.Num(discounted));
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        Console.WriteLine("Discount [Subscription] " + item.GetName() + ": Subscriptions are not discountable.");
    }
}

class InvoiceVisitor : ItemVisitor
{
    public void VisitPhysical(PhysicalItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Physical | Price: $" + Fmt.Num(item.GetPrice()) + " | Ships in 3-5 days");
    }

    public void VisitDigital(DigitalItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Digital | Price: $" + Fmt.Num(item.GetPrice()) + " | Instant download");
    }

    public void VisitSubscription(SubscriptionItem item)
    {
        Console.WriteLine("INVOICE: " + item.GetName() + " | Type: Subscription | Price: $" + Fmt.Num(item.GetPrice()) + "/mo | Activates immediately");
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        return v.ToString("0.00", CultureInfo.InvariantCulture);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<CartItem> cart = new List<CartItem>
        {
            new PhysicalItem("Mechanical Keyboard", 120.00),
            new DigitalItem("Photoshop License", 55.00),
            new SubscriptionItem("Netflix Plan", 15.00)
        };

        Console.WriteLine("=== Tax Calculation ===");
        ItemVisitor taxVisitor = new TaxVisitor();
        foreach (CartItem item in cart) item.Accept(taxVisitor);

        Console.WriteLine("\n=== Applying 10% Discount ===");
        ItemVisitor discountVisitor = new DiscountVisitor(10);
        foreach (CartItem item in cart) item.Accept(discountVisitor);

        Console.WriteLine("\n=== Generating Invoice ===");
        ItemVisitor invoiceVisitor = new InvoiceVisitor();
        foreach (CartItem item in cart) item.Accept(invoiceVisitor);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func formatDouble(v float64) string {
	return strconv.FormatFloat(v, 'f', 2, 64)
}

type ItemVisitor interface {
	VisitPhysical(item *PhysicalItem)
	VisitDigital(item *DigitalItem)
	VisitSubscription(item *SubscriptionItem)
}

type CartItem interface {
	Accept(visitor ItemVisitor)
	GetName() string
	GetPrice() float64
}

type PhysicalItem struct {
	name  string
	price float64
}

func NewPhysicalItem(name string, price float64) *PhysicalItem {
	return &PhysicalItem{name: name, price: price}
}

func (i *PhysicalItem) GetName() string   { return i.name }
func (i *PhysicalItem) GetPrice() float64 { return i.price }
func (i *PhysicalItem) Accept(visitor ItemVisitor) {
	visitor.VisitPhysical(i)
}

type DigitalItem struct {
	name  string
	price float64
}

func NewDigitalItem(name string, price float64) *DigitalItem {
	return &DigitalItem{name: name, price: price}
}

func (i *DigitalItem) GetName() string   { return i.name }
func (i *DigitalItem) GetPrice() float64 { return i.price }
func (i *DigitalItem) Accept(visitor ItemVisitor) {
	visitor.VisitDigital(i)
}

type SubscriptionItem struct {
	name         string
	monthlyPrice float64
}

func NewSubscriptionItem(name string, monthlyPrice float64) *SubscriptionItem {
	return &SubscriptionItem{name: name, monthlyPrice: monthlyPrice}
}

func (i *SubscriptionItem) GetName() string   { return i.name }
func (i *SubscriptionItem) GetPrice() float64 { return i.monthlyPrice }
func (i *SubscriptionItem) Accept(visitor ItemVisitor) {
	visitor.VisitSubscription(i)
}

type TaxVisitor struct{}

func (v *TaxVisitor) VisitPhysical(item *PhysicalItem) {
	tax := item.GetPrice() * 0.18
	fmt.Println("Tax [Physical] " + item.GetName() + ": $" + formatDouble(tax))
}

func (v *TaxVisitor) VisitDigital(item *DigitalItem) {
	tax := item.GetPrice() * 0.12
	fmt.Println("Tax [Digital] " + item.GetName() + ": $" + formatDouble(tax))
}

func (v *TaxVisitor) VisitSubscription(item *SubscriptionItem) {
	tax := item.GetPrice() * 0.05
	fmt.Println("Tax [Subscription] " + item.GetName() + ": $" + formatDouble(tax))
}

type DiscountVisitor struct {
	percent float64
}

func NewDiscountVisitor(percent float64) *DiscountVisitor {
	return &DiscountVisitor{percent: percent}
}

func (v *DiscountVisitor) VisitPhysical(item *PhysicalItem) {
	discounted := item.GetPrice() * (1 - v.percent/100)
	fmt.Println("Discount [Physical] " + item.GetName() + ": $" + formatDouble(item.GetPrice()) + " -> $" + formatDouble(discounted))
}

func (v *DiscountVisitor) VisitDigital(item *DigitalItem) {
	discounted := item.GetPrice() * (1 - v.percent/100)
	fmt.Println("Discount [Digital] " + item.GetName() + ": $" + formatDouble(item.GetPrice()) + " -> $" + formatDouble(discounted))
}

func (v *DiscountVisitor) VisitSubscription(item *SubscriptionItem) {
	fmt.Println("Discount [Subscription] " + item.GetName() + ": Subscriptions are not discountable.")
}

type InvoiceVisitor struct{}

func (v *InvoiceVisitor) VisitPhysical(item *PhysicalItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Physical | Price: $" + formatDouble(item.GetPrice()) + " | Ships in 3-5 days")
}

func (v *InvoiceVisitor) VisitDigital(item *DigitalItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Digital | Price: $" + formatDouble(item.GetPrice()) + " | Instant download")
}

func (v *InvoiceVisitor) VisitSubscription(item *SubscriptionItem) {
	fmt.Println("INVOICE: " + item.GetName() + " | Type: Subscription | Price: $" + formatDouble(item.GetPrice()) + "/mo | Activates immediately")
}

func main() {
	cart := []CartItem{
		NewPhysicalItem("Mechanical Keyboard", 120.00),
		NewDigitalItem("Photoshop License", 55.00),
		NewSubscriptionItem("Netflix Plan", 15.00),
	}

	fmt.Println("=== Tax Calculation ===")
	var taxVisitor ItemVisitor = &TaxVisitor{}
	for _, item := range cart {
		item.Accept(taxVisitor)
	}

	fmt.Println("\n=== Applying 10% Discount ===")
	var discountVisitor ItemVisitor = NewDiscountVisitor(10)
	for _, item := range cart {
		item.Accept(discountVisitor)
	}

	fmt.Println("\n=== Generating Invoice ===")
	var invoiceVisitor ItemVisitor = &InvoiceVisitor{}
	for _, item := range cart {
		item.Accept(invoiceVisitor)
	}
}

```

Output

**java**

```java
=== Tax Calculation ===
Tax [Physical] Mechanical Keyboard: $21.60
Tax [Digital] Photoshop License: $6.60
Tax [Subscription] Netflix Plan: $0.75

=== Applying 10% Discount ===
Discount [Physical] Mechanical Keyboard: $120.00 -> $108.00
Discount [Digital] Photoshop License: $55.00 -> $49.50
Discount [Subscription] Netflix Plan: Subscriptions are not discountable.

=== Generating Invoice ===
INVOICE: Mechanical Keyboard | Type: Physical | Price: $120.00 | Ships in 3-5 days
INVOICE: Photoshop License | Type: Digital | Price: $55.00 | Instant download
INVOICE: Netflix Plan | Type: Subscription | Price: $15.00/mo | Activates immediately
```

### 

### What We Achieved

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245817901-c844fb48.jpg
