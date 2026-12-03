# Realization

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/realization

Realization is the relationship between an interface and the class that implements it. It's the moment a*promise*(the interface) gets fulfilled by actual working code (the class).

Understanding realization clearly is the foundation for writing loosely coupled, testable, and extensible Java code.

---

## 1. What is Realization?

In OOP and UML, **realization** is the relationship where a class commits to fulfilling the contract defined by an interface. The interface says *what* must be done. The class says *how* it gets done.

> **Note**
> 
> **ANALOGY: A JOB DESCRIPTION AND AN EMPLOYEE**
> 
> A job description says: "This role requires the ability to write reports, conduct meetings, and manage budgets." 
> 
> It defines the capabilities required but it has no person doing those things yet. When someone gets hired and actually does those things, that's realization. 
> 
> The job description is the interface. The employee is the class. The hiring is the `implements` keyword.

---

CreditCardPayment realizes Payable it fulfils the contract with actual code

![image.png](../images/realization/1781423478490-978203615.png)

The `Payable` interface only declares what every payment method must be able to do: `pay()` and `refund()`. It does not contain the actual logic.

`CreditCardPayment` provides the real implementation of those methods. In other words, it fulfills the contract defined by `Payable`.

Think of it like this: the interface says **"every payment method must know how to pay and refund"**, and `CreditCardPayment` says **"I know exactly how to do that for credit cards."**

> **The Core Idea:** The interface makes a promise. The class keeps it. Realization is the act of keeping that promise providing concrete implementations for every method the interface demands.

---

## 2. Interface ( The Contract )

An interface in Java is a **pure contract**. It declares method signatures what a class must be able to do without providing any implementation of how to do it.

Three things an **interface** guarantees:

- What:** The interface defines the method signatures** that every implementing class must provide. It specifies the method name, parameters, and return type, acting as a contract for all classes that realize it.
- Not How:** The interface contains no implementation details**. It only states what operations must exist. Each class that implements the interface is free to provide its own logic for how those operations are performed.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Drawable shape = new Circle(0, 0, 5);
        shape.draw();
        shape.resize(2);
        shape.draw();
        System.out.println("Contains (3, 4): " + shape.contains(3, 4));

        PaymentMethod card = new CardPayment();
        System.out.println("Card available: " + card.isAvailable());
        System.out.println(card.pay(new Money(500, "INR")).getMessage());
        System.out.println(card.refund("TXN-1").getMessage());
    }
}

// Interface — defines the contract, no code inside

interface Drawable {
    void draw();               // no body — just the signature
    void resize(double factor);
    boolean contains(int x, int y);
}

// Interface — payment contract

interface PaymentMethod {
    PaymentResult pay(Money amount);
    PaymentResult refund(String transactionId);
    boolean isAvailable();
}

class Money {
    private final int amount;
    private final String currency;

    public Money(int amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    public int getAmount() { return amount; }
    public String getCurrency() { return currency; }
}

class PaymentResult {
    private final String message;

    public PaymentResult(String message) {
        this.message = message;
    }

    public String getMessage() { return message; }
}

class Circle implements Drawable {
    private final int x;
    private final int y;
    private int radius;

    public Circle(int x, int y, int radius) {
        this.x = x;
        this.y = y;
        this.radius = radius;
    }

    @Override
    public void draw() {
        System.out.println("Drawing circle at (" + x + ", " + y + ") with radius " + radius);
    }

    @Override
    public void resize(double factor) {
        radius = (int) (radius * factor);
    }

    @Override
    public boolean contains(int px, int py) {
        int dx = px - x;
        int dy = py - y;
        return dx * dx + dy * dy <= radius * radius;
    }
}

class CardPayment implements PaymentMethod {
    @Override
    public PaymentResult pay(Money amount) {
        return new PaymentResult("Paid " + amount.getAmount() + " " + amount.getCurrency() + " by card");
    }

    @Override
    public PaymentResult refund(String transactionId) {
        return new PaymentResult("Refunded " + transactionId);
    }

    @Override
    public boolean isAvailable() { return true; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Drawable(ABC):
    @abstractmethod
    def draw(self):
        pass

    @abstractmethod
    def resize(self, factor):
        pass

    @abstractmethod
    def contains(self, x, y):
        pass


class PaymentMethod(ABC):
    @abstractmethod
    def pay(self, amount):
        pass

    @abstractmethod
    def refund(self, transaction_id):
        pass

    @abstractmethod
    def is_available(self):
        pass


class Money:
    def __init__(self, amount, currency):
        self.amount = amount
        self.currency = currency

    def get_amount(self):
        return self.amount

    def get_currency(self):
        return self.currency


class PaymentResult:
    def __init__(self, message):
        self.message = message

    def get_message(self):
        return self.message


class Circle(Drawable):
    def __init__(self, x, y, radius):
        self.x = x
        self.y = y
        self.radius = radius

    def draw(self):
        print(f"Drawing circle at ({self.x}, {self.y}) with radius {self.radius}")

    def resize(self, factor):
        self.radius = int(self.radius * factor)

    def contains(self, px, py):
        dx = px - self.x
        dy = py - self.y
        return dx * dx + dy * dy <= self.radius * self.radius


class CardPayment(PaymentMethod):
    def pay(self, amount):
        return PaymentResult(f"Paid {amount.get_amount()} {amount.get_currency()} by card")

    def refund(self, transaction_id):
        return PaymentResult(f"Refunded {transaction_id}")

    def is_available(self):
        return True


def main():
    shape = Circle(0, 0, 5)
    shape.draw()
    shape.resize(2)
    shape.draw()
    print(f"Contains (3, 4): {str(shape.contains(3, 4)).lower()}")

    card = CardPayment()
    print(f"Card available: {str(card.is_available()).lower()}")
    print(card.pay(Money(500, "INR")).get_message())
    print(card.refund("TXN-1").get_message())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Money {
private:
    int amount;
    string currency;
public:
    Money(int amount, string currency) : amount(amount), currency(currency) {}
    int getAmount() const { return amount; }
    string getCurrency() const { return currency; }
};

class PaymentResult {
private:
    string message;
public:
    PaymentResult(string message) : message(message) {}
    string getMessage() const { return message; }
};

// Abstract class — defines the contract, no code inside

class Drawable {
public:
    virtual void draw() = 0;               // no body — just the signature
    virtual void resize(double factor) = 0;
    virtual bool contains(int x, int y) = 0;
    virtual ~Drawable() {}
};

// Abstract class — payment contract

class PaymentMethod {
public:
    virtual PaymentResult pay(Money amount) = 0;
    virtual PaymentResult refund(string transactionId) = 0;
    virtual bool isAvailable() = 0;
    virtual ~PaymentMethod() {}
};

class Circle : public Drawable {
private:
    int x;
    int y;
    int radius;
public:
    Circle(int x, int y, int radius) : x(x), y(y), radius(radius) {}

    void draw() override {
        cout << "Drawing circle at (" << x << ", " << y << ") with radius " << radius << endl;
    }

    void resize(double factor) override {
        radius = (int) (radius * factor);
    }

    bool contains(int px, int py) override {
        int dx = px - x;
        int dy = py - y;
        return dx * dx + dy * dy <= radius * radius;
    }
};

class CardPayment : public PaymentMethod {
public:
    PaymentResult pay(Money amount) override {
        return PaymentResult("Paid " + to_string(amount.getAmount()) + " " + amount.getCurrency() + " by card");
    }

    PaymentResult refund(string transactionId) override {
        return PaymentResult("Refunded " + transactionId);
    }

    bool isAvailable() override { return true; }
};

int main() {
    Circle circle(0, 0, 5);
    Drawable* shape = &circle;
    shape->draw();
    shape->resize(2);
    shape->draw();
    cout << "Contains (3, 4): " << (shape->contains(3, 4) ? "true" : "false") << endl;

    CardPayment cardPayment;
    PaymentMethod& card = cardPayment;
    cout << "Card available: " << (card.isAvailable() ? "true" : "false") << endl;
    cout << card.pay(Money(500, "INR")).getMessage() << endl;
    cout << card.refund("TXN-1").getMessage() << endl;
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
        Drawable shape = new Circle(0, 0, 5);
        shape.Draw();
        shape.Resize(2);
        shape.Draw();
        Console.WriteLine("Contains (3, 4): " + shape.Contains(3, 4).ToString().ToLower());

        PaymentMethod card = new CardPayment();
        Console.WriteLine("Card available: " + card.IsAvailable().ToString().ToLower());
        Console.WriteLine(card.Pay(new Money(500, "INR")).GetMessage());
        Console.WriteLine(card.Refund("TXN-1").GetMessage());
    }
}

interface Drawable
{
    void Draw();
    void Resize(double factor);
    bool Contains(int x, int y);
}

interface PaymentMethod
{
    PaymentResult Pay(Money amount);
    PaymentResult Refund(string transactionId);
    bool IsAvailable();
}

class Money
{
    private readonly int amount;
    private readonly string currency;

    public Money(int amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public int GetAmount() { return amount; }
    public string GetCurrency() { return currency; }
}

class PaymentResult
{
    private readonly string message;

    public PaymentResult(string message)
    {
        this.message = message;
    }

    public string GetMessage() { return message; }
}

class Circle : Drawable
{
    private readonly int x;
    private readonly int y;
    private int radius;

    public Circle(int x, int y, int radius)
    {
        this.x = x;
        this.y = y;
        this.radius = radius;
    }

    public void Draw()
    {
        Console.WriteLine("Drawing circle at (" + x + ", " + y + ") with radius " + radius);
    }

    public void Resize(double factor)
    {
        radius = (int)(radius * factor);
    }

    public bool Contains(int px, int py)
    {
        int dx = px - x;
        int dy = py - y;
        return dx * dx + dy * dy <= radius * radius;
    }
}

class CardPayment : PaymentMethod
{
    public PaymentResult Pay(Money amount)
    {
        return new PaymentResult("Paid " + amount.GetAmount() + " " + amount.GetCurrency() + " by card");
    }

    public PaymentResult Refund(string transactionId)
    {
        return new PaymentResult("Refunded " + transactionId);
    }

    public bool IsAvailable() { return true; }
}
```

**go**

```go
package main

import "fmt"

type Drawable interface {
	Draw()
	Resize(factor float64)
	Contains(x, y int) bool
}

type PaymentMethod interface {
	Pay(amount Money) PaymentResult
	Refund(transactionID string) PaymentResult
	IsAvailable() bool
}

type Money struct {
	amount   int
	currency string
}

func NewMoney(amount int, currency string) Money {
	return Money{amount: amount, currency: currency}
}

func (m Money) GetAmount() int      { return m.amount }
func (m Money) GetCurrency() string { return m.currency }

type PaymentResult struct {
	message string
}

func (r PaymentResult) GetMessage() string { return r.message }

type Circle struct {
	x      int
	y      int
	radius int
}

func NewCircle(x, y, radius int) *Circle {
	return &Circle{x: x, y: y, radius: radius}
}

func (c *Circle) Draw() {
	fmt.Printf("Drawing circle at (%d, %d) with radius %d\n", c.x, c.y, c.radius)
}

func (c *Circle) Resize(factor float64) {
	c.radius = int(float64(c.radius) * factor)
}

func (c *Circle) Contains(px, py int) bool {
	dx := px - c.x
	dy := py - c.y
	return dx*dx+dy*dy <= c.radius*c.radius
}

type CardPayment struct{}

func (p *CardPayment) Pay(amount Money) PaymentResult {
	return PaymentResult{message: fmt.Sprintf("Paid %d %s by card", amount.GetAmount(), amount.GetCurrency())}
}

func (p *CardPayment) Refund(transactionID string) PaymentResult {
	return PaymentResult{message: "Refunded " + transactionID}
}

func (p *CardPayment) IsAvailable() bool { return true }

func main() {
	var shape Drawable = NewCircle(0, 0, 5)
	shape.Draw()
	shape.Resize(2)
	shape.Draw()
	fmt.Println("Contains (3, 4):", shape.Contains(3, 4))

	var card PaymentMethod = &CardPayment{}
	fmt.Println("Card available:", card.IsAvailable())
	fmt.Println(card.Pay(NewMoney(500, "INR")).GetMessage())
	fmt.Println(card.Refund("TXN-1").GetMessage())
}
```

---

**ANALOGY: A POWER SOCKET STANDARD**

The standard for a Type-B power socket defines: two flat pins at a specific distance, one round ground pin, 120V AC at 60Hz.

Any device that meets this standard can plug in. Any socket that meets it can accept any compliant device.

The standard is the interface it defines what must be supported, not what device will be plugged in or how the electricity is generated.

> The power of an interface is that many different classes can realize the same one and any code that depends on the interface works with all of them, without knowing which specific one it's using.

---

## 3. Realization in Code

In Java, realization is expressed with the `implements` keyword. The class must provide a concrete body for every method declared in the interface otherwise the compiler rejects it.

**java**

```java
public class Main {

    // Caller only knows the interface — works with any realization

    public static void sortData(Sortable sorter, int[] data) {
        System.out.println("Using: " + sorter.getName());
        sorter.sort(data);
    }

    public static void main(String[] args) {
        int[] data = {5, 3, 1, 4, 2};

        // Both realizations are interchangeable here

        sortData(new QuickSort(), data);   // works
        sortData(new MergeSort(), data);   // works exactly the same way
    }
}

// The contract
interface Sortable {

    void sort(int[] data);
    String getName();
}

// Realization 1 — QuickSort keeps the promise its own way

class QuickSort implements Sortable {
    @Override
    public void sort(int[] data) {
        // quicksort implementation
        System.out.println("Sorting with QuickSort");
    }

    @Override
    public String getName() { return "Quick Sort"; }
}

// Realization 2 — MergeSort keeps the same promise differently

class MergeSort implements Sortable {
    @Override
    public void sort(int[] data) {
        // mergesort implementation
        System.out.println("Sorting with MergeSort");
    }

    @Override
    public String getName() { return "Merge Sort"; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Sortable(ABC):
    @abstractmethod
    def sort(self, data):
        pass

    @abstractmethod
    def get_name(self):
        pass


class QuickSort(Sortable):
    def sort(self, data):
        print("Sorting with QuickSort")

    def get_name(self):
        return "Quick Sort"


class MergeSort(Sortable):
    def sort(self, data):
        print("Sorting with MergeSort")

    def get_name(self):
        return "Merge Sort"


def sort_data(sorter, data):
    print(f"Using: {sorter.get_name()}")
    sorter.sort(data)


def main():
    data = [5, 3, 1, 4, 2]

    sort_data(QuickSort(), data)
    sort_data(MergeSort(), data)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

// The contract
class Sortable {
public:
    virtual void sort(vector<int>& data) = 0;
    virtual string getName() = 0;
    virtual ~Sortable() {}
};

// Realization 1 — QuickSort keeps the promise its own way

class QuickSort : public Sortable {
public:
    void sort(vector<int>& data) override {
        // quicksort implementation
        cout << "Sorting with QuickSort" << endl;
    }

    string getName() override { return "Quick Sort"; }
};

// Realization 2 — MergeSort keeps the same promise differently

class MergeSort : public Sortable {
public:
    void sort(vector<int>& data) override {
        // mergesort implementation
        cout << "Sorting with MergeSort" << endl;
    }

    string getName() override { return "Merge Sort"; }
};

// Caller only knows the interface — works with any realization

void sortData(Sortable& sorter, vector<int>& data) {
    cout << "Using: " << sorter.getName() << endl;
    sorter.sort(data);
}

int main() {
    vector<int> data = {5, 3, 1, 4, 2};

    // Both realizations are interchangeable here
    QuickSort quickSort;
    MergeSort mergeSort;
    sortData(quickSort, data);   // works
    sortData(mergeSort, data);   // works exactly the same way
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void SortData(Sortable sorter, int[] data)
    {
        Console.WriteLine("Using: " + sorter.GetName());
        sorter.Sort(data);
    }

    public static void Main(string[] args)
    {
        int[] data = { 5, 3, 1, 4, 2 };

        SortData(new QuickSort(), data);
        SortData(new MergeSort(), data);
    }
}

interface Sortable
{
    void Sort(int[] data);
    string GetName();
}

class QuickSort : Sortable
{
    public void Sort(int[] data)
    {
        Console.WriteLine("Sorting with QuickSort");
    }

    public string GetName() { return "Quick Sort"; }
}

class MergeSort : Sortable
{
    public void Sort(int[] data)
    {
        Console.WriteLine("Sorting with MergeSort");
    }

    public string GetName() { return "Merge Sort"; }
}
```

**go**

```go
package main

import "fmt"

type Sortable interface {
	Sort(data []int)
	GetName() string
}

type QuickSort struct{}

func (q *QuickSort) Sort(data []int) {
	fmt.Println("Sorting with QuickSort")
}

func (q *QuickSort) GetName() string { return "Quick Sort" }

type MergeSort struct{}

func (m *MergeSort) Sort(data []int) {
	fmt.Println("Sorting with MergeSort")
}

func (m *MergeSort) GetName() string { return "Merge Sort" }

func SortData(sorter Sortable, data []int) {
	fmt.Println("Using:", sorter.GetName())
	sorter.Sort(data)
}

func main() {
	data := []int{5, 3, 1, 4, 2}

	SortData(&QuickSort{}, data)
	SortData(&MergeSort{}, data)
}
```

All three classes realize the`Sortable`interface. They each keep the same promise in completely different ways. Code that uses`Sortable`doesn't care which one it gets they're all interchangeable.

### Understanding:

The **Sortable interface** defines a contract. It says that every sorting algorithm must provide two methods: one to `sort()` the data and another to return its name using `getName()`.

The interface only defines **what must exist**, not how sorting should happen.

Now, **QuickSort**, **MergeSort**, and **BubbleSort** all realize (implement) this interface. That means each class promises to provide its own version of `sort()` and `getName()`.

The important point is that all three classes follow the same contract, but their internal implementations are completely different.

QuickSort uses the quicksort algorithm, MergeSort uses mergesort, and BubbleSort uses bubblesort.

Because they all implement the same interface, code can work with the **Sortable** type instead of a specific algorithm.

The caller doesn't need to know whether it's QuickSort or MergeSort. It simply calls `sort()` and trusts that the object knows how to sort.

Think of it like this:

- **Sortable** = "I can sort data" (promise/contract)
- **QuickSort** = "I sort using Quick Sort"
- **MergeSort** = "I sort using Merge Sort"
- **BubbleSort** = "I sort using Bubble Sort"

The caller only talks to **Sortable**, so the sorting algorithm can be swapped anytime without changing the caller's code.

> That's the main benefit of realization: **same interface, different implementations, all interchangeable.**

---

## 4. Multiple Interfaces ( One Class )

A class can realize multiple interfaces** simultaneously. This is one of the biggest advantages over inheritance Java only allows a class to extend one parent, but it can implement as many interfaces as needed.

Each interface is a separate contract the class is committing to honour.

> **Note**
> 
> **ANALOGY: A PERSON WITH MULTIPLE ROLES**
> 
> One person can be a Doctor, a Teacher, and a Volunteer at the same time. Each role defines what they must be able to do in that context. When they're in the hospital, they fulfil the Doctor contract. 
> 
> When they're in the classroom, they fulfil the Teacher contract. The person (class) realizes all three roles (interfaces) simultaneously..

---

**java**

```java
public class Main {
    public static void main(String[] args) {

        // Each interface type can be used independently

        Saveable   s = new Report();  s.save();           // only save visible
        Printable  p = new Report();  p.print();          // only print visible
        Exportable e = new Report();  e.export("PDF");   // only export visible
    }
}

// Three separate contracts

interface Saveable  { void save(); }
interface Printable { void print(); }
interface Exportable{ void export(String format); }

// One class realizing all three
class Report implements Saveable, Printable, Exportable {

    @Override
    public void save() {
        System.out.println("Saving report to DB...");
    }

    @Override
    public void print() {
        System.out.println("Printing report...");
    }

    @Override
    public void export(String format) {
        System.out.println("Exporting as " + format);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Saveable(ABC):
    @abstractmethod
    def save(self):
        pass


class Printable(ABC):
    @abstractmethod
    def print(self):
        pass


class Exportable(ABC):
    @abstractmethod
    def export(self, format):
        pass


class Report(Saveable, Printable, Exportable):
    def save(self):
        print("Saving report to DB...")

    def print(self):
        print("Printing report...")

    def export(self, format):
        print(f"Exporting as {format}")


def main():
    s: Saveable = Report()
    s.save()
    p: Printable = Report()
    p.print()
    e: Exportable = Report()
    e.export("PDF")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Three separate contracts

class Saveable   { public: virtual void save() = 0; virtual ~Saveable() {} };
class Printable  { public: virtual void print() = 0; virtual ~Printable() {} };
class Exportable { public: virtual void exportData(string format) = 0; virtual ~Exportable() {} };

// One class realizing all three
class Report : public Saveable, public Printable, public Exportable {
public:
    void save() override {
        cout << "Saving report to DB..." << endl;
    }

    void print() override {
        cout << "Printing report..." << endl;
    }

    void exportData(string format) override {
        cout << "Exporting as " << format << endl;
    }
};

int main() {
    Report report;

    // Each interface type can be used independently
    Saveable&   s = report;  s.save();              // only save visible
    Printable&  p = report;  p.print();              // only print visible
    Exportable& e = report;  e.exportData("PDF");    // only export visible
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
        Saveable s = new Report();
        s.Save();
        Printable p = new Report();
        p.Print();
        Exportable e = new Report();
        e.Export("PDF");
    }
}

interface Saveable { void Save(); }
interface Printable { void Print(); }
interface Exportable { void Export(string format); }

class Report : Saveable, Printable, Exportable
{
    public void Save()
    {
        Console.WriteLine("Saving report to DB...");
    }

    public void Print()
    {
        Console.WriteLine("Printing report...");
    }

    public void Export(string format)
    {
        Console.WriteLine("Exporting as " + format);
    }
}
```

**go**

```go
package main

import "fmt"

type Saveable interface{ Save() }
type Printable interface{ Print() }
type Exportable interface{ Export(format string) }

type Report struct{}

func (r *Report) Save() {
	fmt.Println("Saving report to DB...")
}

func (r *Report) Print() {
	fmt.Println("Printing report...")
}

func (r *Report) Export(format string) {
	fmt.Println("Exporting as " + format)
}

func main() {
	var s Saveable = &Report{}
	s.Save()
	var p Printable = &Report{}
	p.Print()
	var e Exportable = &Report{}
	e.Export("PDF")
}
```

---

**IMPORTANT OBSERVATION**

When a `Report` is assigned to a `Saveable` reference, only `save()` is visible. The other methods are hidden.

This is deliberate it means each part of your system only sees the capabilities relevant to it.

This is called **programming to an interface**, and it's one of the most powerful tools in OOP.

---

## 5. Realization vs Inheritance

These two are easy to confuse both are shown as arrows in UML. The difference is fundamental.

##### 1. Realization (implements)

When a class implements an interface, it is getting **a contract only**.

`Payable` says:

> "Any class implementing me must provide `pay()`."

But it gives **no code**, no data members, and no implementation.

So when `CreditCard` implements `Payable`, it must write everything itself.

**Interface = Rules****Class = Follows those rules**

That's realization.

---

##### 2. Inheritance (extends)

When a class extends another class, it gets actual code and behavior** from the parent.

`Dog extends Animal`

Here, `Dog` inherits whatever `Animal` already has, such as:

- name
- age
- eat()
- sleep()

So `Dog` reuses existing code and can add more features of its own.

**Parent class = Already built functionality****Child class = Reuses and extends it**

---

**1. Relationship**

- Realization (implements):** A class agrees to follow a set of rules defined by an interface.
- Inheritance (extends):** A class reuses and builds upon an existing parent class.

---

**2. What Does the Child Get?**

- Realization:** The class gets only the method declarations and must write the implementation itself.
- Inheritance:** The child automatically receives fields, methods, and behavior from the parent.

---

**3. Flexibility**

- Realization:** A class can implement multiple interfaces at the same time.

Example: A class can be both `Payable` and `Serializable`.

- Inheritance:** A class can extend only one parent class.

Example: `Dog` can extend `Animal`, but cannot extend another class simultaneously.

---

**4. Code Reuse**

- Realization:** Mainly about defining capabilities and contracts, not sharing code.
- Inheritance:** Mainly about reusing existing code and common behavior.

---

**5. Dependency**

- Realization:** The class depends only on the interface contract, making it easier to replace implementations.
- Inheritance:** The child depends heavily on the parent's structure and behavior.

---

**6. UML Notation**

- Realization:** Dashed line pointing to an interface.
- Inheritance:** Solid line pointing to a parent class.

---

## 6. Realization in UML

In UML class diagrams, realization is shown as a **dashed line with an open hollow arrowhead** pointing from the implementing class to the interface. The interface is usually drawn with the stereotype `«interface»` above its name.

![image.png](../images/realization/1781423478576-156616636.png)

Each class has its own fields and its own implementation of`send()`and`isAvailable()`.

But all three realize the same`NotificationChannel`contract they're interchangeable wherever that interface is used.

---

## 7. Why Realization Matters

Realization is not just a technical mechanism. It's a design decision that unlocks three powerful capabilities:

**1. Code that works with anything**

Any code that depends on an interface automatically works with every class that realizes it present and future. You write it once, it works with all implementations.

**java**

```java
public class Main {

    // This method works with ANY NotificationChannel — past, present, future

    public static void notifyUser(NotificationChannel channel, String message) {
        if (channel.isAvailable()) {
            channel.send(message);
        }
    }

    public static void main(String[] args) {
        // Works with all three, and any new channel added later
        notifyUser(new EmailChannel(), "Order confirmed");
        notifyUser(new SmsChannel(),   "Order confirmed");
        notifyUser(new PushChannel(),  "Order confirmed");
    }
}

interface NotificationChannel {
    void send(String message);
    boolean isAvailable();
}

class EmailChannel implements NotificationChannel {
    @Override public void send(String message) { System.out.println("Email sent: " + message); }
    @Override public boolean isAvailable()     { return true; }
}

class SmsChannel implements NotificationChannel {
    @Override public void send(String message) { System.out.println("SMS sent: " + message); }
    @Override public boolean isAvailable()     { return true; }
}

class PushChannel implements NotificationChannel {
    @Override public void send(String message) { System.out.println("Push sent: " + message); }
    @Override public boolean isAvailable()     { return true; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass

    @abstractmethod
    def is_available(self):
        pass


class EmailChannel(NotificationChannel):
    def send(self, message):
        print(f"Email sent: {message}")

    def is_available(self):
        return True


class SmsChannel(NotificationChannel):
    def send(self, message):
        print(f"SMS sent: {message}")

    def is_available(self):
        return True


class PushChannel(NotificationChannel):
    def send(self, message):
        print(f"Push sent: {message}")

    def is_available(self):
        return True


def notify_user(channel, message):
    if channel.is_available():
        channel.send(message)


def main():
    notify_user(EmailChannel(), "Order confirmed")
    notify_user(SmsChannel(), "Order confirmed")
    notify_user(PushChannel(), "Order confirmed")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(string message) = 0;
    virtual bool isAvailable() = 0;
    virtual ~NotificationChannel() {}
};

class EmailChannel : public NotificationChannel {
public:
    void send(string message) override { cout << "Email sent: " << message << endl; }
    bool isAvailable() override { return true; }
};

class SmsChannel : public NotificationChannel {
public:
    void send(string message) override { cout << "SMS sent: " << message << endl; }
    bool isAvailable() override { return true; }
};

class PushChannel : public NotificationChannel {
public:
    void send(string message) override { cout << "Push sent: " << message << endl; }
    bool isAvailable() override { return true; }
};

// This method works with ANY NotificationChannel — past, present, future

void notifyUser(NotificationChannel& channel, string message) {
    if (channel.isAvailable()) {
        channel.send(message);
    }
}

int main() {
    EmailChannel email;
    SmsChannel sms;
    PushChannel push;

    // Works with all three, and any new channel added later
    notifyUser(email, "Order confirmed");
    notifyUser(sms,   "Order confirmed");
    notifyUser(push,  "Order confirmed");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void NotifyUser(NotificationChannel channel, string message)
    {
        if (channel.IsAvailable())
        {
            channel.Send(message);
        }
    }

    public static void Main(string[] args)
    {
        NotifyUser(new EmailChannel(), "Order confirmed");
        NotifyUser(new SmsChannel(), "Order confirmed");
        NotifyUser(new PushChannel(), "Order confirmed");
    }
}

interface NotificationChannel
{
    void Send(string message);
    bool IsAvailable();
}

class EmailChannel : NotificationChannel
{
    public void Send(string message) { Console.WriteLine("Email sent: " + message); }
    public bool IsAvailable() { return true; }
}

class SmsChannel : NotificationChannel
{
    public void Send(string message) { Console.WriteLine("SMS sent: " + message); }
    public bool IsAvailable() { return true; }
}

class PushChannel : NotificationChannel
{
    public void Send(string message) { Console.WriteLine("Push sent: " + message); }
    public bool IsAvailable() { return true; }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
	IsAvailable() bool
}

type EmailChannel struct{}

func (c *EmailChannel) Send(message string) { fmt.Println("Email sent: " + message) }
func (c *EmailChannel) IsAvailable() bool   { return true }

type SmsChannel struct{}

func (c *SmsChannel) Send(message string) { fmt.Println("SMS sent: " + message) }
func (c *SmsChannel) IsAvailable() bool   { return true }

type PushChannel struct{}

func (c *PushChannel) Send(message string) { fmt.Println("Push sent: " + message) }
func (c *PushChannel) IsAvailable() bool   { return true }

func NotifyUser(channel NotificationChannel, message string) {
	if channel.IsAvailable() {
		channel.Send(message)
	}
}

func main() {
	NotifyUser(&EmailChannel{}, "Order confirmed")
	NotifyUser(&SmsChannel{}, "Order confirmed")
	NotifyUser(&PushChannel{}, "Order confirmed")
}
```

---

**2. Open-Closed Principle**

Adding a new implementation (e.g. `WhatsAppChannel`) requires zero changes to existing code.

You just write a new class that realizes the interface.

Everything that uses `NotificationChannel` instantly works with it. This is "open for extension, closed for modification."

---

**3. Testability through mock implementations**

In tests, you create a simple "**fake**" implementation of the interface. No real email, no real SMS. Tests run in milliseconds with predictable, controllable behaviour.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {

    public static void notifyUser(NotificationChannel channel, String message) {
        if (channel.isAvailable()) {
            channel.send(message);
        }
    }

    public static void assertEquals(Object expected, Object actual) {
        if (!expected.equals(actual)) {
            throw new AssertionError("expected " + expected + " but got " + actual);
        }
        System.out.println("PASS: " + actual);
    }

    public static void main(String[] args) {
        // Test — no real email server needed

        FakeNotificationChannel fake = new FakeNotificationChannel();
        notifyUser(fake, "Test message");
        assertEquals(1, fake.sentMessages.size());
        assertEquals("Test message", fake.sentMessages.get(0));
        System.out.println("All tests passed");
    }
}

interface NotificationChannel {
    void send(String msg);
    boolean isAvailable();
}

// Fake implementation for tests

class FakeNotificationChannel implements NotificationChannel {
    public List<String> sentMessages = new ArrayList<>();

    @Override public void send(String msg) { sentMessages.add(msg); }
    @Override public boolean isAvailable()  { return true; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, msg):
        pass

    @abstractmethod
    def is_available(self):
        pass


class FakeNotificationChannel(NotificationChannel):
    def __init__(self):
        self.sent_messages = []

    def send(self, msg):
        self.sent_messages.append(msg)

    def is_available(self):
        return True


def notify_user(channel, message):
    if channel.is_available():
        channel.send(message)


def assert_equals(expected, actual):
    if expected != actual:
        raise AssertionError(f"expected {expected} but got {actual}")
    print(f"PASS: {actual}")


def main():
    fake = FakeNotificationChannel()
    notify_user(fake, "Test message")
    assert_equals(1, len(fake.sent_messages))
    assert_equals("Test message", fake.sent_messages[0])
    print("All tests passed")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class NotificationChannel {
public:
    virtual void send(string msg) = 0;
    virtual bool isAvailable() = 0;
    virtual ~NotificationChannel() {}
};

// Fake implementation for tests

class FakeNotificationChannel : public NotificationChannel {
public:
    vector<string> sentMessages;

    void send(string msg) override { sentMessages.push_back(msg); }
    bool isAvailable() override { return true; }
};

void notifyUser(NotificationChannel& channel, string message) {
    if (channel.isAvailable()) {
        channel.send(message);
    }
}

template <typename E, typename A>
void assertEquals(const E& expected, const A& actual) {
    if (!(expected == actual)) {
        throw runtime_error("assertion failed");
    }
    cout << "PASS: " << actual << endl;
}

int main() {
    // Test — no real email server needed

    FakeNotificationChannel fake;
    notifyUser(fake, "Test message");
    assertEquals(1, (int) fake.sentMessages.size());
    assertEquals(string("Test message"), fake.sentMessages[0]);
    cout << "All tests passed" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void NotifyUser(NotificationChannel channel, string message)
    {
        if (channel.IsAvailable())
        {
            channel.Send(message);
        }
    }

    public static void AssertEquals(object expected, object actual)
    {
        if (!expected.Equals(actual))
        {
            throw new Exception("expected " + expected + " but got " + actual);
        }
        Console.WriteLine("PASS: " + actual);
    }

    public static void Main(string[] args)
    {
        FakeNotificationChannel fake = new FakeNotificationChannel();
        NotifyUser(fake, "Test message");
        AssertEquals(1, fake.SentMessages.Count);
        AssertEquals("Test message", fake.SentMessages[0]);
        Console.WriteLine("All tests passed");
    }
}

interface NotificationChannel
{
    void Send(string msg);
    bool IsAvailable();
}

class FakeNotificationChannel : NotificationChannel
{
    public List<string> SentMessages = new List<string>();

    public void Send(string msg) { SentMessages.Add(msg); }
    public bool IsAvailable() { return true; }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(msg string)
	IsAvailable() bool
}

type FakeNotificationChannel struct {
	SentMessages []string
}

func (f *FakeNotificationChannel) Send(msg string)   { f.SentMessages = append(f.SentMessages, msg) }
func (f *FakeNotificationChannel) IsAvailable() bool { return true }

func NotifyUser(channel NotificationChannel, message string) {
	if channel.IsAvailable() {
		channel.Send(message)
	}
}

func AssertEquals(expected, actual interface{}) {
	if expected != actual {
		panic(fmt.Sprintf("expected %v but got %v", expected, actual))
	}
	fmt.Println("PASS:", actual)
}

func main() {
	fake := &FakeNotificationChannel{}
	NotifyUser(fake, "Test message")
	AssertEquals(1, len(fake.SentMessages))
	AssertEquals("Test message", fake.SentMessages[0])
	fmt.Println("All tests passed")
}
```

---

## 8. Abstract Classes vs Interfaces

Abstract classes also require subclasses to provide implementations for abstract methods so they look similar to interfaces. The difference matters.

**1. Has State (Fields)?**

- Interface:** Cannot store instance data. It mainly defines behavior (methods). Only constants are allowed.
- Abstract Class:** Can have instance variables and maintain shared state that child classes inherit.

---

**2. Has Concrete Methods?**

- Interface:** Mostly declares methods. (Java 8+ allows `default` methods with implementation.)
- Abstract Class:** Can contain fully implemented methods as well as abstract methods.

---

**3. Multiple Inheritance?**

- Interface:** A class can implement multiple interfaces.
- Abstract Class:** A class can extend only one abstract class.

---

**4. Constructor?**

- Interface:** Cannot have constructors because interfaces cannot be instantiated.
- Abstract Class:** Can have constructors that initialize common data for child classes.

---

**5. When to Use?**

- Interface:** Use when you want to define a common capability or contract that many unrelated classes can follow.

Example: `Payable`, `Sortable`, `Runnable`.

- Abstract Class:** Use when related classes share common code, fields, and behavior.

Example: `Animal`, `Vehicle`, `Employee`.

---

**6. Relationship Type**

**Interface:** Represents a **"Can Do"** relationship.

Example:

- Bird can fly
- Robot can fly

Both can implement `Flyable` even though they are unrelated.

**Abstract Class:** Represents an **"Is A"** relationship.

Example:

- Dog is an Animal
- Cat is an Animal

They share common characteristics inherited from `Animal`.

---

> **Note**
> 
> **ANALOGY: INTERFACE: A DRIVING LICENCE. ABSTRACT CLASS: A VEHICLE MANUAL.**
> 
> A driving licence says "**this person can operate a vehicle**" it defines the capability. Any person from any background can get one; it's a cross-cutting certification. That's an interface. 
> 
> A vehicle manual is specific to one vehicle family it contains shared procedures and parts for all variants of that model. That's an abstract class shared implementation for a related group.

---

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Shape circle = new Circle("Red", 5);
        System.out.println(circle.describe());
        System.out.println("Perimeter: " + String.format("%.2f", circle.perimeter()));

        List<Resizable> items = Arrays.asList(new Window(800, 600), new FontStyle(12));
        for (Resizable item : items) {
            item.resize(2);
        }
    }
}

// Abstract class — shared base for related shapes

abstract class Shape {
    protected String colour;          // shared state

    public abstract double area();     // must implement
    public abstract double perimeter();// must implement

    public String describe() {          // shared concrete method
        return colour + " shape with area " + String.format("%.2f", area());
    }
}

class Circle extends Shape {
    private double radius;

    public Circle(String colour, double radius) {
        this.colour = colour;
        this.radius = radius;
    }

    @Override public double area()      { return Math.PI * radius * radius; }
    @Override public double perimeter() { return 2 * Math.PI * radius; }
}

// Interface — capability across unrelated classes

interface Resizable {
    void resize(double factor);
}

// Unrelated classes can both be Resizable

class Window implements Resizable {
    private int width;
    private int height;

    public Window(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void resize(double f) {
        width = (int) (width * f);
        height = (int) (height * f);
        System.out.println("Window resized to " + width + "x" + height);
    }
}

class FontStyle implements Resizable {
    private int size;

    public FontStyle(int size) {
        this.size = size;
    }

    public void resize(double f) {
        size = (int) (size * f);
        System.out.println("Font size is now " + size);
    }
}
```

**python**

```python
import math
from abc import ABC, abstractmethod


class Shape(ABC):
    def __init__(self, colour):
        self.colour = colour

    @abstractmethod
    def area(self):
        pass

    @abstractmethod
    def perimeter(self):
        pass

    def describe(self):
        return f"{self.colour} shape with area {self.area():.2f}"


class Circle(Shape):
    def __init__(self, colour, radius):
        super().__init__(colour)
        self.radius = radius

    def area(self):
        return math.pi * self.radius * self.radius

    def perimeter(self):
        return 2 * math.pi * self.radius


class Resizable(ABC):
    @abstractmethod
    def resize(self, factor):
        pass


class Window(Resizable):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def resize(self, f):
        self.width = int(self.width * f)
        self.height = int(self.height * f)
        print(f"Window resized to {self.width}x{self.height}")


class FontStyle(Resizable):
    def __init__(self, size):
        self.size = size

    def resize(self, f):
        self.size = int(self.size * f)
        print(f"Font size is now {self.size}")


def main():
    circle = Circle("Red", 5)
    print(circle.describe())
    print(f"Perimeter: {circle.perimeter():.2f}")

    items = [Window(800, 600), FontStyle(12)]
    for item in items:
        item.resize(2)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <memory>
#include <sstream>
#include <iomanip>
#include <string>
#include <vector>
using namespace std;

string format2(double value) {
    ostringstream out;
    out << fixed << setprecision(2) << value;
    return out.str();
}

// Abstract class — shared base for related shapes

class Shape {
protected:
    string colour;                      // shared state
public:
    virtual double area() = 0;           // must implement
    virtual double perimeter() = 0;      // must implement

    string describe() {                  // shared concrete method
        return colour + " shape with area " + format2(area());
    }
    virtual ~Shape() {}
};

class Circle : public Shape {
private:
    double radius;
public:
    Circle(string colour, double radius) : radius(radius) {
        this->colour = colour;
    }

    double area() override      { return M_PI * radius * radius; }
    double perimeter() override { return 2 * M_PI * radius; }
};

// Abstract class (interface) — capability across unrelated classes

class Resizable {
public:
    virtual void resize(double factor) = 0;
    virtual ~Resizable() {}
};

// Unrelated classes can both be Resizable

class Window : public Resizable {
private:
    int width;
    int height;
public:
    Window(int width, int height) : width(width), height(height) {}

    void resize(double f) override {
        width = (int) (width * f);
        height = (int) (height * f);
        cout << "Window resized to " << width << "x" << height << endl;
    }
};

class FontStyle : public Resizable {
private:
    int size;
public:
    FontStyle(int size) : size(size) {}

    void resize(double f) override {
        size = (int) (size * f);
        cout << "Font size is now " << size << endl;
    }
};

int main() {
    Circle circle("Red", 5);
    Shape& shape = circle;
    cout << shape.describe() << endl;
    cout << "Perimeter: " << format2(shape.perimeter()) << endl;

    vector<unique_ptr<Resizable>> items;
    items.push_back(make_unique<Window>(800, 600));
    items.push_back(make_unique<FontStyle>(12));
    for (auto& item : items) {
        item->resize(2);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Shape circle = new Circle("Red", 5);
        Console.WriteLine(circle.Describe());
        Console.WriteLine("Perimeter: " + circle.Perimeter().ToString("F2", CultureInfo.InvariantCulture));

        List<Resizable> items = new List<Resizable> { new Window(800, 600), new FontStyle(12) };
        foreach (Resizable item in items)
        {
            item.Resize(2);
        }
    }
}

abstract class Shape
{
    protected string colour;

    public abstract double Area();
    public abstract double Perimeter();

    public string Describe()
    {
        return colour + " shape with area " + Area().ToString("F2", CultureInfo.InvariantCulture);
    }
}

class Circle : Shape
{
    private double radius;

    public Circle(string colour, double radius)
    {
        this.colour = colour;
        this.radius = radius;
    }

    public override double Area() { return Math.PI * radius * radius; }
    public override double Perimeter() { return 2 * Math.PI * radius; }
}

interface Resizable
{
    void Resize(double factor);
}

class Window : Resizable
{
    private int width;
    private int height;

    public Window(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public void Resize(double f)
    {
        width = (int)(width * f);
        height = (int)(height * f);
        Console.WriteLine("Window resized to " + width + "x" + height);
    }
}

class FontStyle : Resizable
{
    private int size;

    public FontStyle(int size)
    {
        this.size = size;
    }

    public void Resize(double f)
    {
        size = (int)(size * f);
        Console.WriteLine("Font size is now " + size);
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

type Shape interface {
	Area() float64
	Perimeter() float64
	Describe() string
}

type BaseShape struct {
	colour string
}

func describe(colour string, area float64) string {
	return fmt.Sprintf("%s shape with area %.2f", colour, area)
}

type Circle struct {
	BaseShape
	radius float64
}

func NewCircle(colour string, radius float64) *Circle {
	return &Circle{BaseShape: BaseShape{colour: colour}, radius: radius}
}

func (c *Circle) Area() float64      { return math.Pi * c.radius * c.radius }
func (c *Circle) Perimeter() float64 { return 2 * math.Pi * c.radius }
func (c *Circle) Describe() string   { return describe(c.colour, c.Area()) }

type Resizable interface {
	Resize(factor float64)
}

type Window struct {
	width  int
	height int
}

func NewWindow(width, height int) *Window {
	return &Window{width: width, height: height}
}

func (w *Window) Resize(f float64) {
	w.width = int(float64(w.width) * f)
	w.height = int(float64(w.height) * f)
	fmt.Printf("Window resized to %dx%d\n", w.width, w.height)
}

type FontStyle struct {
	size int
}

func NewFontStyle(size int) *FontStyle {
	return &FontStyle{size: size}
}

func (s *FontStyle) Resize(f float64) {
	s.size = int(float64(s.size) * f)
	fmt.Println("Font size is now", s.size)
}

func main() {
	var circle Shape = NewCircle("Red", 5)
	fmt.Println(circle.Describe())
	fmt.Printf("Perimeter: %.2f\n", circle.Perimeter())

	items := []Resizable{NewWindow(800, 600), NewFontStyle(12)}
	for _, item := range items {
		item.Resize(2)
	}
}
```

---

## 9. Real-World Patterns Built on Realization

Realization is the backbone of several key design patterns. Recognising it makes these patterns much easier to understand.

![image.png](../images/realization/1781423478729-726360371.png)

---

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-101");

        // EventBus iterates all listeners — each is a realization of the same interface

        List<OrderEventListener> listeners = List.of(
            new InventoryService(),
            new EmailNotifier(),
            new AnalyticsTracker()
        );
        listeners.forEach(l -> l.onOrderPlaced(order));
    }
}

class Order {
    private final String id;

    public Order(String id) {
        this.id = id;
    }

    public String getId() { return id; }
}

// Observer pattern — realization in action

interface OrderEventListener {
    void onOrderPlaced(Order order);
}

// Three classes realize the same listener interface

class InventoryService implements OrderEventListener {
    @Override public void onOrderPlaced(Order order) {
        System.out.println("Reserving stock for: " + order.getId());
    }
}

class EmailNotifier implements OrderEventListener {
    @Override public void onOrderPlaced(Order order) {
        System.out.println("Sending confirmation for: " + order.getId());
    }
}

class AnalyticsTracker implements OrderEventListener {
    @Override public void onOrderPlaced(Order order) {
        System.out.println("Recording revenue for: " + order.getId());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, order_id):
        self.order_id = order_id

    def get_id(self):
        return self.order_id


class OrderEventListener(ABC):
    @abstractmethod
    def on_order_placed(self, order):
        pass


class InventoryService(OrderEventListener):
    def on_order_placed(self, order):
        print(f"Reserving stock for: {order.get_id()}")


class EmailNotifier(OrderEventListener):
    def on_order_placed(self, order):
        print(f"Sending confirmation for: {order.get_id()}")


class AnalyticsTracker(OrderEventListener):
    def on_order_placed(self, order):
        print(f"Recording revenue for: {order.get_id()}")


def main():
    order = Order("ORD-101")

    listeners = [
        InventoryService(),
        EmailNotifier(),
        AnalyticsTracker(),
    ]
    for listener in listeners:
        listener.on_order_placed(order)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Order {
private:
    string id;
public:
    Order(string id) : id(id) {}
    string getId() const { return id; }
};

// Observer pattern — realization in action
class OrderEventListener {
public:
    virtual void onOrderPlaced(Order& order) = 0;
    virtual ~OrderEventListener() {}
};

// Three classes realize the same listener interface

class InventoryService : public OrderEventListener {
public:
    void onOrderPlaced(Order& order) override {
        cout << "Reserving stock for: " << order.getId() << endl;
    }
};

class EmailNotifier : public OrderEventListener {
public:
    void onOrderPlaced(Order& order) override {
        cout << "Sending confirmation for: " << order.getId() << endl;
    }
};

class AnalyticsTracker : public OrderEventListener {
public:
    void onOrderPlaced(Order& order) override {
        cout << "Recording revenue for: " << order.getId() << endl;
    }
};

int main() {
    Order order("ORD-101");

    // EventBus iterates all listeners — each is a realization of the same interface
    vector<unique_ptr<OrderEventListener>> listeners;
    listeners.push_back(make_unique<InventoryService>());
    listeners.push_back(make_unique<EmailNotifier>());
    listeners.push_back(make_unique<AnalyticsTracker>());

    for (auto& l : listeners) {
        l->onOrderPlaced(order);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        Order order = new Order("ORD-101");

        List<OrderEventListener> listeners = new List<OrderEventListener>
        {
            new InventoryService(),
            new EmailNotifier(),
            new AnalyticsTracker()
        };
        listeners.ForEach(l => l.OnOrderPlaced(order));
    }
}

class Order
{
    private readonly string id;

    public Order(string id)
    {
        this.id = id;
    }

    public string GetId() { return id; }
}

interface OrderEventListener
{
    void OnOrderPlaced(Order order);
}

class InventoryService : OrderEventListener
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Reserving stock for: " + order.GetId());
    }
}

class EmailNotifier : OrderEventListener
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Sending confirmation for: " + order.GetId());
    }
}

class AnalyticsTracker : OrderEventListener
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Recording revenue for: " + order.GetId());
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string { return o.id }

type OrderEventListener interface {
	OnOrderPlaced(order *Order)
}

type InventoryService struct{}

func (s *InventoryService) OnOrderPlaced(order *Order) {
	fmt.Println("Reserving stock for: " + order.GetID())
}

type EmailNotifier struct{}

func (n *EmailNotifier) OnOrderPlaced(order *Order) {
	fmt.Println("Sending confirmation for: " + order.GetID())
}

type AnalyticsTracker struct{}

func (t *AnalyticsTracker) OnOrderPlaced(order *Order) {
	fmt.Println("Recording revenue for: " + order.GetID())
}

func main() {
	order := NewOrder("ORD-101")

	listeners := []OrderEventListener{
		&InventoryService{},
		&EmailNotifier{},
		&AnalyticsTracker{},
	}
	for _, l := range listeners {
		l.OnOrderPlaced(order)
	}
}
```

---

## 10. Common Mistakes

**Mistake 1: Partial implementation (missing methods)**

If a class claims to implement an interface but doesn't provide all the methods, the compiler rejects it. The contract must be fully honoured there is no partial realization.

**MISSING METHOD: WON'T COMPILE**

**java**

```java
public class Main {
    public static void main(String[] args) {
        BasicEmailChannel channel = new BasicEmailChannel();
        channel.send("Welcome");

        boolean realizes = NotificationChannel.class.isAssignableFrom(BasicEmailChannel.class);
        System.out.println("BasicEmailChannel realizes NotificationChannel: " + realizes);
        System.out.println("Adding implements NotificationChannel without isAvailable() is a compile error");
    }
}

interface NotificationChannel {
    void send(String msg);
    boolean isAvailable();
}

class BasicEmailChannel {
    public void send(String msg) { System.out.println("Sending email: " + msg); }
    // isAvailable() not implemented → compile error!
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, msg):
        pass

    @abstractmethod
    def is_available(self):
        pass


class BasicEmailChannel:
    def send(self, msg):
        print(f"Sending email: {msg}")


def main():
    channel = BasicEmailChannel()
    channel.send("Welcome")

    realizes = isinstance(channel, NotificationChannel)
    print(f"BasicEmailChannel realizes NotificationChannel: {str(realizes).lower()}")
    print("Adding implements NotificationChannel without isAvailable() is a compile error")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <type_traits>
using namespace std;

class NotificationChannel {
public:
    virtual void send(string msg) = 0;
    virtual bool isAvailable() = 0;
    virtual ~NotificationChannel() {}
};

class BasicEmailChannel {
public:
    void send(string msg) { cout << "Sending email: " << msg << endl; }
    // isAvailable() not implemented → compile error!
};

int main() {
    BasicEmailChannel channel;
    channel.send("Welcome");

    bool realizes = is_base_of<NotificationChannel, BasicEmailChannel>::value;
    cout << "BasicEmailChannel realizes NotificationChannel: " << (realizes ? "true" : "false") << endl;
    cout << "Adding implements NotificationChannel without isAvailable() is a compile error" << endl;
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
        BasicEmailChannel channel = new BasicEmailChannel();
        channel.Send("Welcome");

        bool realizes = typeof(NotificationChannel).IsAssignableFrom(typeof(BasicEmailChannel));
        Console.WriteLine("BasicEmailChannel realizes NotificationChannel: " + realizes.ToString().ToLower());
        Console.WriteLine("Adding implements NotificationChannel without isAvailable() is a compile error");
    }
}

interface NotificationChannel
{
    void Send(string msg);
    bool IsAvailable();
}

class BasicEmailChannel
{
    public void Send(string msg) { Console.WriteLine("Sending email: " + msg); }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(msg string)
	IsAvailable() bool
}

type BasicEmailChannel struct{}

func (c *BasicEmailChannel) Send(msg string) { fmt.Println("Sending email: " + msg) }

func main() {
	channel := &BasicEmailChannel{}
	channel.Send("Welcome")

	var candidate interface{} = channel
	_, realizes := candidate.(NotificationChannel)
	fmt.Println("BasicEmailChannel realizes NotificationChannel:", realizes)
	fmt.Println("Adding implements NotificationChannel without isAvailable() is a compile error")
}
```

**ALL METHODS IMPLEMENTED**

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationChannel channel = new BasicEmailChannel();
        System.out.println("Available: " + channel.isAvailable());
        if (channel.isAvailable()) {
            channel.send("Welcome");
        }
    }
}

interface NotificationChannel {
    void send(String msg);
    boolean isAvailable();
}

class BasicEmailChannel implements NotificationChannel {
    @Override public void send(String msg)    { System.out.println("Sending email: " + msg); }
    @Override public boolean isAvailable()     { return true; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, msg):
        pass

    @abstractmethod
    def is_available(self):
        pass


class BasicEmailChannel(NotificationChannel):
    def send(self, msg):
        print(f"Sending email: {msg}")

    def is_available(self):
        return True


def main():
    channel = BasicEmailChannel()
    print(f"Available: {str(channel.is_available()).lower()}")
    if channel.is_available():
        channel.send("Welcome")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(string msg) = 0;
    virtual bool isAvailable() = 0;
    virtual ~NotificationChannel() {}
};

class BasicEmailChannel : public NotificationChannel {
public:
    void send(string msg) override      { cout << "Sending email: " << msg << endl; }
    bool isAvailable() override         { return true; }
};

int main() {
    BasicEmailChannel email;
    NotificationChannel& channel = email;
    cout << "Available: " << (channel.isAvailable() ? "true" : "false") << endl;
    if (channel.isAvailable()) {
        channel.send("Welcome");
    }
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
        NotificationChannel channel = new BasicEmailChannel();
        Console.WriteLine("Available: " + channel.IsAvailable().ToString().ToLower());
        if (channel.IsAvailable())
        {
            channel.Send("Welcome");
        }
    }
}

interface NotificationChannel
{
    void Send(string msg);
    bool IsAvailable();
}

class BasicEmailChannel : NotificationChannel
{
    public void Send(string msg) { Console.WriteLine("Sending email: " + msg); }
    public bool IsAvailable() { return true; }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(msg string)
	IsAvailable() bool
}

type BasicEmailChannel struct{}

func (c *BasicEmailChannel) Send(msg string)   { fmt.Println("Sending email: " + msg) }
func (c *BasicEmailChannel) IsAvailable() bool { return true }

func main() {
	var channel NotificationChannel = &BasicEmailChannel{}
	fmt.Println("Available:", channel.IsAvailable())
	if channel.IsAvailable() {
		channel.Send("Welcome")
	}
}
```

---

**Mistake 2: Fat interfaces (too many methods)**

An interface with 20 methods forces every implementing class to provide 20 methods even if it only cares about 3. This violates the Interface Segregation Principle. Keep interfaces small and focused.

**FAT INTERFACE: CLASSES ARE FORCED TO IMPLEMENT IRRELEVANT METHODS**

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserActions admin = new AdminPanel();
        admin.generateReport();
        admin.exportData();
        try {
            admin.login();
        } catch (UnsupportedOperationException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

interface UserActions {

    void login();   void logout();   void updateProfile();
    void deleteAccount();   void generateReport();   void exportData();
    // AdminPanel must implement all — even login/logout are irrelevant for admin
}

class AdminPanel implements UserActions {
    public void login()         { throw new UnsupportedOperationException("AdminPanel does not need login()"); }
    public void logout()        { throw new UnsupportedOperationException("AdminPanel does not need logout()"); }
    public void updateProfile() { throw new UnsupportedOperationException("AdminPanel does not need updateProfile()"); }
    public void deleteAccount() { throw new UnsupportedOperationException("AdminPanel does not need deleteAccount()"); }
    public void generateReport() { System.out.println("Generating report"); }
    public void exportData()     { System.out.println("Exporting data"); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class UserActions(ABC):
    @abstractmethod
    def login(self):
        pass

    @abstractmethod
    def logout(self):
        pass

    @abstractmethod
    def update_profile(self):
        pass

    @abstractmethod
    def delete_account(self):
        pass

    @abstractmethod
    def generate_report(self):
        pass

    @abstractmethod
    def export_data(self):
        pass


class AdminPanel(UserActions):
    def login(self):
        raise NotImplementedError("AdminPanel does not need login()")

    def logout(self):
        raise NotImplementedError("AdminPanel does not need logout()")

    def update_profile(self):
        raise NotImplementedError("AdminPanel does not need updateProfile()")

    def delete_account(self):
        raise NotImplementedError("AdminPanel does not need deleteAccount()")

    def generate_report(self):
        print("Generating report")

    def export_data(self):
        print("Exporting data")


def main():
    admin = AdminPanel()
    admin.generate_report()
    admin.export_data()
    try:
        admin.login()
    except NotImplementedError as e:
        print(f"Error: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

class UserActions {
public:
    virtual void login() = 0;   virtual void logout() = 0;   virtual void updateProfile() = 0;
    virtual void deleteAccount() = 0;   virtual void generateReport() = 0;   virtual void exportData() = 0;
    // AdminPanel must implement all — even login/logout are irrelevant for admin
    virtual ~UserActions() {}
};

class AdminPanel : public UserActions {
public:
    void login() override         { throw logic_error("AdminPanel does not need login()"); }
    void logout() override        { throw logic_error("AdminPanel does not need logout()"); }
    void updateProfile() override { throw logic_error("AdminPanel does not need updateProfile()"); }
    void deleteAccount() override { throw logic_error("AdminPanel does not need deleteAccount()"); }
    void generateReport() override { cout << "Generating report" << endl; }
    void exportData() override     { cout << "Exporting data" << endl; }
};

int main() {
    AdminPanel panel;
    UserActions& admin = panel;
    admin.generateReport();
    admin.exportData();
    try {
        admin.login();
    } catch (const logic_error& e) {
        cout << "Error: " << e.what() << endl;
    }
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
        UserActions admin = new AdminPanel();
        admin.GenerateReport();
        admin.ExportData();
        try
        {
            admin.Login();
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}

interface UserActions
{
    void Login();
    void Logout();
    void UpdateProfile();
    void DeleteAccount();
    void GenerateReport();
    void ExportData();
}

class AdminPanel : UserActions
{
    public void Login() { throw new NotSupportedException("AdminPanel does not need login()"); }
    public void Logout() { throw new NotSupportedException("AdminPanel does not need logout()"); }
    public void UpdateProfile() { throw new NotSupportedException("AdminPanel does not need updateProfile()"); }
    public void DeleteAccount() { throw new NotSupportedException("AdminPanel does not need deleteAccount()"); }
    public void GenerateReport() { Console.WriteLine("Generating report"); }
    public void ExportData() { Console.WriteLine("Exporting data"); }
}
```

**go**

```go
package main

import "fmt"

type UserActions interface {
	Login()
	Logout()
	UpdateProfile()
	DeleteAccount()
	GenerateReport()
	ExportData()
}

type AdminPanel struct{}

func (a *AdminPanel) Login()          { panic("AdminPanel does not need login()") }
func (a *AdminPanel) Logout()         { panic("AdminPanel does not need logout()") }
func (a *AdminPanel) UpdateProfile()  { panic("AdminPanel does not need updateProfile()") }
func (a *AdminPanel) DeleteAccount()  { panic("AdminPanel does not need deleteAccount()") }
func (a *AdminPanel) GenerateReport() { fmt.Println("Generating report") }
func (a *AdminPanel) ExportData()     { fmt.Println("Exporting data") }

func tryLogin(admin UserActions) {
	defer func() {
		if r := recover(); r != nil {
			fmt.Println("Error:", r)
		}
	}()
	admin.Login()
}

func main() {
	var admin UserActions = &AdminPanel{}
	admin.GenerateReport()
	admin.ExportData()
	tryLogin(admin)
}
```

**SEGREGATED INTERFACES: EACH CLASS IMPLEMENTS ONLY WHAT IT NEEDS**

**java**

```java
public class Main {
    public static void main(String[] args) {
        RegularUser user = new RegularUser();
        user.login();
        user.updateProfile();
        user.logout();

        AdminPanel admin = new AdminPanel();
        admin.generateReport();
        admin.exportData();
    }
}

interface Authenticatable { void login(); void logout(); }
interface Profileable      { void updateProfile(); void deleteAccount(); }
interface Reportable       { void generateReport(); void exportData(); }

class RegularUser implements Authenticatable, Profileable {
    public void login()         { System.out.println("User logged in"); }
    public void logout()        { System.out.println("User logged out"); }
    public void updateProfile() { System.out.println("Profile updated"); }
    public void deleteAccount() { System.out.println("Account deleted"); }
}

class AdminPanel  implements Reportable {  // only what it needs
    public void generateReport() { System.out.println("Admin report generated"); }
    public void exportData()     { System.out.println("Admin data exported"); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Authenticatable(ABC):
    @abstractmethod
    def login(self):
        pass

    @abstractmethod
    def logout(self):
        pass


class Profileable(ABC):
    @abstractmethod
    def update_profile(self):
        pass

    @abstractmethod
    def delete_account(self):
        pass


class Reportable(ABC):
    @abstractmethod
    def generate_report(self):
        pass

    @abstractmethod
    def export_data(self):
        pass


class RegularUser(Authenticatable, Profileable):
    def login(self):
        print("User logged in")

    def logout(self):
        print("User logged out")

    def update_profile(self):
        print("Profile updated")

    def delete_account(self):
        print("Account deleted")


class AdminPanel(Reportable):
    def generate_report(self):
        print("Admin report generated")

    def export_data(self):
        print("Admin data exported")


def main():
    user = RegularUser()
    user.login()
    user.update_profile()
    user.logout()

    admin = AdminPanel()
    admin.generate_report()
    admin.export_data()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Authenticatable { public: virtual void login() = 0; virtual void logout() = 0; virtual ~Authenticatable() {} };
class Profileable      { public: virtual void updateProfile() = 0; virtual void deleteAccount() = 0; virtual ~Profileable() {} };
class Reportable       { public: virtual void generateReport() = 0; virtual void exportData() = 0; virtual ~Reportable() {} };

class RegularUser : public Authenticatable, public Profileable {
public:
    void login() override         { cout << "User logged in" << endl; }
    void logout() override        { cout << "User logged out" << endl; }
    void updateProfile() override { cout << "Profile updated" << endl; }
    void deleteAccount() override { cout << "Account deleted" << endl; }
};

class AdminPanel  : public Reportable {  // only what it needs
public:
    void generateReport() override { cout << "Admin report generated" << endl; }
    void exportData() override     { cout << "Admin data exported" << endl; }
};

int main() {
    RegularUser user;
    user.login();
    user.updateProfile();
    user.logout();

    AdminPanel admin;
    admin.generateReport();
    admin.exportData();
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
        RegularUser user = new RegularUser();
        user.Login();
        user.UpdateProfile();
        user.Logout();

        AdminPanel admin = new AdminPanel();
        admin.GenerateReport();
        admin.ExportData();
    }
}

interface Authenticatable { void Login(); void Logout(); }
interface Profileable { void UpdateProfile(); void DeleteAccount(); }
interface Reportable { void GenerateReport(); void ExportData(); }

class RegularUser : Authenticatable, Profileable
{
    public void Login() { Console.WriteLine("User logged in"); }
    public void Logout() { Console.WriteLine("User logged out"); }
    public void UpdateProfile() { Console.WriteLine("Profile updated"); }
    public void DeleteAccount() { Console.WriteLine("Account deleted"); }
}

class AdminPanel : Reportable
{
    public void GenerateReport() { Console.WriteLine("Admin report generated"); }
    public void ExportData() { Console.WriteLine("Admin data exported"); }
}
```

**go**

```go
package main

import "fmt"

type Authenticatable interface {
	Login()
	Logout()
}

type Profileable interface {
	UpdateProfile()
	DeleteAccount()
}

type Reportable interface {
	GenerateReport()
	ExportData()
}

type RegularUser struct{}

func (u *RegularUser) Login()         { fmt.Println("User logged in") }
func (u *RegularUser) Logout()        { fmt.Println("User logged out") }
func (u *RegularUser) UpdateProfile() { fmt.Println("Profile updated") }
func (u *RegularUser) DeleteAccount() { fmt.Println("Account deleted") }

type AdminPanel struct{}

func (a *AdminPanel) GenerateReport() { fmt.Println("Admin report generated") }
func (a *AdminPanel) ExportData()     { fmt.Println("Admin data exported") }

func main() {
	user := &RegularUser{}
	user.Login()
	user.UpdateProfile()
	user.Logout()

	admin := &AdminPanel{}
	admin.GenerateReport()
	admin.ExportData()
}
```

---

**Mistake 3: Confusing realization with inheritance in UML**

In diagrams, using a solid arrow (inheritance) when you mean a dashed arrow (realization), or vice versa, gives a completely wrong picture of your design. Remember: dashed = implements interface. Solid = extends class.

---

## 11. Summary

- ****Realization** is the relationship where a class fulfils the contract defined by an interface. The interface says what; the class provides how.
- **In Java, realization is expressed with the `implements` keyword. The class must provide concrete code for every method in the interface.
- **A class can realize multiple interfaces simultaneously unlike inheritance, where a class can only extend one parent.
- **In UML: realization = dashed line with open hollow arrowhead (pointing to the interface). Inheritance = solid line with open hollow arrowhead (pointing to the parent class).
- **Multiple classes can realize the same interface they're interchangeable wherever that interface type is used. This is "programming to an interface."
- **Realization enables: extensibility (add new classes without changing callers), testability (fake implementations for tests), and loose coupling.
- **Use an interface when defining a capability multiple unrelated classes can fulfil. Use an abstract class when sharing code and state among closely related classes.
- **Keep interfaces small (Interface Segregation Principle) each should define one focused capability. Fat interfaces force unnecessary implementations.
- **Realization is the foundation of Strategy, Observer, Command, Factory, Decorator, and Repository patterns.
