# Abstract Classes

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/abstract-classes

**Interfaces** are pure contracts, zero implementation, zero state. But sometimes you want something in between a plain interface and a full concrete class: a base class that provides SOME real, shared implementation, while still forcing subclasses to fill in the rest. That is exactly what an **abstract class** is for.

---

## 1. Introduction & Why It Matters

An **abstract class** is a class that cannot be instantiated directly, and can mix fully implemented (concrete) methods with unimplemented (abstract) methods that subclasses are required to fill in. Unlike an interface, it can also hold real state, actual fields.

Without abstract classes, you would face an awkward choice: either duplicate the exact same checkIn() logic in every Employee subtype (since a pure interface cannot share code), or write one giant concrete Employee class with a bunch of if-else branches for every employee type. Abstract classes let the shared part live in exactly one place, while still forcing every subtype to supply its own version of the part that genuinely varies.

---

## 2. Real-Life Analogy

![A coffee recipe template with shared boiling and serving steps, but a brewing step that varies per drink](../images/abstract-classes/1784884671452-366483528.png)

Think of a coffee shop’s recipe template. Boiling the water and serving the cup are exactly the same for every drink, that part is written once and followed by everyone. But the actual brewing step is completely different for an espresso versus a filter coffee, that part is deliberately left open for each specific recipe to define.

![A company onboarding template with shared steps for everyone and role-specific training that varies](../images/abstract-classes/1784884673116-308442345.png)

A company’s onboarding checklist works the same way. Getting a badge photo taken and setting up a laptop is identical for every new hire, that part is shared. But the actual training content is completely different for an engineer versus someone in sales, that part is left for each team to fill in.

---

## 3. Problem It Solves & Definition

![A pure interface sharing no code at all, contrasted with an abstract class sharing code while still forcing overrides](../images/abstract-classes/1784884674560-292054695.png)

Abstract classes solve the problem of needing **both** shared implementation AND a guarantee that certain methods will be provided by every subclass. A pure interface cannot share checkIn()’s logic at all, every implementer would have to rewrite it identically. An abstract class solves both needs in one type.

> **Definition**
> 
> An abstract class is a class, declared with the abstract keyword, that cannot be instantiated directly and may contain both fully implemented (concrete) methods and unimplemented (abstract) methods that every concrete subclass must override.

---

## 4. Key Terminology

- **Abstract class:** a class that cannot be instantiated directly, marked with the abstract keyword.
- **Abstract method:** a method declared with no body, that every concrete subclass must implement.
- **Concrete method:** a fully implemented method inside an abstract class, inherited as-is unless overridden.
- **Template method pattern:** a design pattern built directly on this idea, a shared algorithm skeleton with specific steps left abstract.
- **Cannot instantiate directly:** the compiler refuses new AbstractClassName(), since it may have unimplemented methods.

---

## 5. Visual Diagram

![Employee providing a shared checkIn method while leaving calculateSalary abstract for each subtype to define](../images/abstract-classes/1784884675953-389684726.png)

Every Employee subtype gets checkIn() completely for free, written once inside Employee itself. But calculateSalary() has no body at all in Employee, FullTimeEmployee and ContractEmployee are each forced to supply their own version, since salary genuinely differs between the two.

---

## 6. Syntax & Code Example

An abstract class is marked with the abstract keyword, and any method left without a body is marked abstract too:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Employee emp = new Intern();
        emp.checkIn();
        System.out.println(emp.calculateSalary());
    }
}

abstract class Employee {
    public void checkIn() { // concrete: shared as-is
        System.out.println("Checked in");
    }

    public abstract double calculateSalary(); // abstract: subclasses must implement
}

class Intern extends Employee {
    public double calculateSalary() {
        return 1000;
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Employee(ABC):
    def check_in(self):  # concrete: shared as-is
        print("Checked in")

    @abstractmethod
    def calculate_salary(self):
        pass  # abstract: subclasses must implement


class Intern(Employee):
    def calculate_salary(self):
        return 1000.0


if __name__ == "__main__":
    emp = Intern()
    emp.check_in()
    print(emp.calculate_salary())
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

class Employee {
public:
    void checkIn() { // concrete: shared as-is
        cout << "Checked in" << endl;
    }

    virtual double calculateSalary() = 0; // abstract: subclasses must implement
    virtual ~Employee() {}
};

class Intern : public Employee {
public:
    double calculateSalary() override {
        return 1000;
    }
};

int main() {
    Employee* emp = new Intern();
    emp->checkIn();
    cout << fixed << setprecision(1) << emp->calculateSalary() << endl;
    delete emp;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Employee
{
    public void CheckIn()
    {
        Console.WriteLine("Checked in");
    }

    public abstract double CalculateSalary();
}

class Intern : Employee
{
    public override double CalculateSalary()
    {
        return 1000;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Employee emp = new Intern();
        emp.CheckIn();
        Console.WriteLine(emp.CalculateSalary().ToString("F1", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

type Employee interface {
	CheckIn()
	CalculateSalary() float64
}

type BaseEmployee struct{}

func (b *BaseEmployee) CheckIn() {
	fmt.Println("Checked in")
}

type Intern struct {
	BaseEmployee
}

func (i *Intern) CalculateSalary() float64 {
	return 1000
}

func main() {
	var emp Employee = &Intern{}
	emp.CheckIn()
	fmt.Printf("%.1f\n", emp.CalculateSalary())
}

```

This example builds an Employee abstract class with one shared method and one abstract method, then two subtypes that each calculate salary differently:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Employee emp1 = new FullTimeEmployee("Asha", "E1", 60000);
        Employee emp2 = new ContractEmployee("Raj", "E2", 50, 120);

        emp1.checkIn(); // shared, inherited directly, never rewritten
        emp2.checkIn(); // shared, inherited directly, never rewritten

        System.out.println(emp1.getName() + "'s salary: " + emp1.calculateSalary());
        System.out.println(emp2.getName() + "'s salary: " + emp2.calculateSalary());

        // Employee emp3 = new Employee("X", "E3"); // would NOT compile: Employee is abstract
    }
}

abstract class Employee {
    protected String name;
    protected String id;

    Employee(String name, String id) {
        this.name = name;
        this.id = id;
    }

    // Concrete method: shared by EVERY employee, no need to override
    public void checkIn() {
        System.out.println(name + " checked in for the day");
    }

    // Abstract method: each employee type MUST provide its own version
    public abstract double calculateSalary();

    public String getName() {
        return name;
    }
}

class FullTimeEmployee extends Employee {
    private double monthlySalary;

    FullTimeEmployee(String name, String id, double monthlySalary) {
        super(name, id);
        this.monthlySalary = monthlySalary;
    }

    @Override
    public double calculateSalary() {
        return monthlySalary;
    }
}

class ContractEmployee extends Employee {
    private double hourlyRate;
    private int hoursWorked;

    ContractEmployee(String name, String id, double hourlyRate, int hoursWorked) {
        super(name, id);
        this.hourlyRate = hourlyRate;
        this.hoursWorked = hoursWorked;
    }

    @Override
    public double calculateSalary() {
        return hourlyRate * hoursWorked;
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Employee(ABC):
    def __init__(self, name, emp_id):
        self.name = name
        self.emp_id = emp_id

    def check_in(self):
        # Concrete method: shared by EVERY employee, no need to override
        print(f"{self.name} checked in for the day")

    @abstractmethod
    def calculate_salary(self):
        pass  # each employee type MUST provide its own version


class FullTimeEmployee(Employee):
    def __init__(self, name, emp_id, monthly_salary):
        super().__init__(name, emp_id)
        self.monthly_salary = monthly_salary

    def calculate_salary(self):
        return self.monthly_salary


class ContractEmployee(Employee):
    def __init__(self, name, emp_id, hourly_rate, hours_worked):
        super().__init__(name, emp_id)
        self.hourly_rate = hourly_rate
        self.hours_worked = hours_worked

    def calculate_salary(self):
        return self.hourly_rate * self.hours_worked


if __name__ == "__main__":
    emp1 = FullTimeEmployee("Asha", "E1", 60000.0)
    emp2 = ContractEmployee("Raj", "E2", 50.0, 120)

    emp1.check_in()  # shared, inherited directly, never rewritten
    emp2.check_in()  # shared, inherited directly, never rewritten

    print(f"{emp1.name}'s salary: {emp1.calculate_salary()}")
    print(f"{emp2.name}'s salary: {emp2.calculate_salary()}")

    # emp3 = Employee("X", "E3")  # would raise TypeError: Can't instantiate abstract class
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Employee {
protected:
    string name;
    string id;

public:
    Employee(string name, string id) : name(name), id(id) {}

    // Concrete method: shared by EVERY employee, no need to override
    void checkIn() {
        cout << name << " checked in for the day" << endl;
    }

    // Pure virtual: each employee type MUST provide its own version
    virtual double calculateSalary() = 0;

    string getName() {
        return name;
    }

    virtual ~Employee() {}
};

class FullTimeEmployee : public Employee {
private:
    double monthlySalary;
public:
    FullTimeEmployee(string name, string id, double monthlySalary)
        : Employee(name, id), monthlySalary(monthlySalary) {}

    double calculateSalary() override {
        return monthlySalary;
    }
};

class ContractEmployee : public Employee {
private:
    double hourlyRate;
    int hoursWorked;
public:
    ContractEmployee(string name, string id, double hourlyRate, int hoursWorked)
        : Employee(name, id), hourlyRate(hourlyRate), hoursWorked(hoursWorked) {}

    double calculateSalary() override {
        return hourlyRate * hoursWorked;
    }
};

int main() {
    Employee* emp1 = new FullTimeEmployee("Asha", "E1", 60000);
    Employee* emp2 = new ContractEmployee("Raj", "E2", 50, 120);

    emp1->checkIn(); // shared, inherited directly, never rewritten
    emp2->checkIn(); // shared, inherited directly, never rewritten

    cout << fixed << setprecision(1);
    cout << emp1->getName() << "'s salary: " << emp1->calculateSalary() << endl;
    cout << emp2->getName() << "'s salary: " << emp2->calculateSalary() << endl;

    delete emp1;
    delete emp2;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Employee
{
    protected string name;
    protected string id;

    public Employee(string name, string id)
    {
        this.name = name;
        this.id = id;
    }

    public void CheckIn()
    {
        Console.WriteLine(name + " checked in for the day");
    }

    public abstract double CalculateSalary();

    public string GetName()
    {
        return name;
    }
}

class FullTimeEmployee : Employee
{
    private double monthlySalary;

    public FullTimeEmployee(string name, string id, double monthlySalary) : base(name, id)
    {
        this.monthlySalary = monthlySalary;
    }

    public override double CalculateSalary()
    {
        return monthlySalary;
    }
}

class ContractEmployee : Employee
{
    private double hourlyRate;
    private int hoursWorked;

    public ContractEmployee(string name, string id, double hourlyRate, int hoursWorked) : base(name, id)
    {
        this.hourlyRate = hourlyRate;
        this.hoursWorked = hoursWorked;
    }

    public override double CalculateSalary()
    {
        return hourlyRate * hoursWorked;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Employee emp1 = new FullTimeEmployee("Asha", "E1", 60000);
        Employee emp2 = new ContractEmployee("Raj", "E2", 50, 120);

        emp1.CheckIn();
        emp2.CheckIn();

        Console.WriteLine(emp1.GetName() + "'s salary: " + emp1.CalculateSalary().ToString("F1", CultureInfo.InvariantCulture));
        Console.WriteLine(emp2.GetName() + "'s salary: " + emp2.CalculateSalary().ToString("F1", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

type Employee interface {
	CheckIn()
	CalculateSalary() float64
	GetName() string
}

type BaseEmployee struct {
	name string
	id   string
}

func (b *BaseEmployee) CheckIn() {
	fmt.Println(b.name + " checked in for the day")
}

func (b *BaseEmployee) GetName() string {
	return b.name
}

type FullTimeEmployee struct {
	BaseEmployee
	monthlySalary float64
}

func NewFullTimeEmployee(name, id string, monthlySalary float64) *FullTimeEmployee {
	return &FullTimeEmployee{BaseEmployee: BaseEmployee{name: name, id: id}, monthlySalary: monthlySalary}
}

func (f *FullTimeEmployee) CalculateSalary() float64 {
	return f.monthlySalary
}

type ContractEmployee struct {
	BaseEmployee
	hourlyRate  float64
	hoursWorked int
}

func NewContractEmployee(name, id string, hourlyRate float64, hoursWorked int) *ContractEmployee {
	return &ContractEmployee{BaseEmployee: BaseEmployee{name: name, id: id}, hourlyRate: hourlyRate, hoursWorked: hoursWorked}
}

func (c *ContractEmployee) CalculateSalary() float64 {
	return c.hourlyRate * float64(c.hoursWorked)
}

func main() {
	var emp1 Employee = NewFullTimeEmployee("Asha", "E1", 60000)
	var emp2 Employee = NewContractEmployee("Raj", "E2", 50, 120)

	emp1.CheckIn()
	emp2.CheckIn()

	fmt.Printf("%s's salary: %.1f\n", emp1.GetName(), emp1.CalculateSalary())
	fmt.Printf("%s's salary: %.1f\n", emp2.GetName(), emp2.CalculateSalary())
}

```

---

## 7. Code Breakdown

- **abstract class Employee** cannot be instantiated on its own, new Employee(...) would not compile.
- **checkIn()** has a full body directly inside Employee, both FullTimeEmployee and ContractEmployee inherit it completely unchanged.
- **calculateSalary()** has no body in Employee at all, it is declared abstract, which forces FullTimeEmployee and ContractEmployee to each provide their own implementation.
- **FullTimeEmployee.calculateSalary()** simply returns the fixed monthly salary, while **ContractEmployee.calculateSalary()** multiplies hourly rate by hours worked, genuinely different logic living in exactly the right place.

---

## 8. Dry Run & Shared vs Overridden Behavior

![Both employees sharing the same checkIn while each computing salary its own way](../images/abstract-classes/1784884677698-685088101.png)

Here is exactly what runs for each call:

| Step | Call | What runs |
|---|---|---|
| 1 | emp1.checkIn() | Employee’s shared checkIn(), prints "Asha checked in for the day" |
| 2 | emp1.calculateSalary() | FullTimeEmployee’s version, returns 60000 |
| 3 | emp2.checkIn() | the exact same shared Employee.checkIn(), prints "Raj checked in for the day" |
| 4 | emp2.calculateSalary() | ContractEmployee’s version, returns 50 times 120, which is 6000 |

---

## 9. Behind the Scenes (Why You Cannot Instantiate It)

![The compiler rejecting a direct Employee instance while allowing a fully implemented subclass](../images/abstract-classes/1784884679298-886536620.png)

If you tried new Employee("X", "E3"), the compiler rejects it immediately, Employee still has an unimplemented calculateSalary(), so no valid, complete object could ever be built from it directly. new FullTimeEmployee(...) compiles fine, because FullTimeEmployee has supplied every abstract method Employee declared, there are no gaps left to worry about.

---

## 10. Real-World Use Cases & Industry Examples

![Abstract classes sharing common logic while forcing subclass-specific overrides across several domains](../images/abstract-classes/1784884680912-844276975.png)

- **E-commerce:** a Product abstract class shares getDisplayName(), but forces every subtype to implement calculateTax() differently.
- **Banking:** a LoanAccount abstract class shares getStatement(), but forces every loan type to implement calculateInterest() differently.
- **Social Media:** a Post abstract class shares getTimestamp(), but forces every post type to implement render() differently.
- **Gaming:** an Enemy abstract class shares takeDamage(), but forces every enemy type to implement its own attackPattern().

This exact pattern is baked directly into a very common piece of Java infrastructure:

![HttpServlet providing a fully implemented service method while leaving doGet for you to override](../images/abstract-classes/1784884682412-352061674.png)

Java’s **HttpServlet** class is a real abstract class: it provides a fully implemented service() method that handles the general request-routing logic, but leaves doGet() and doPost() for you to override with your own application-specific behavior.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Shared logic lives in exactly one place, unlike a pure interface which cannot share any code at all. | A class can only extend one abstract class, the same single-inheritance limit as any other class. |
| Still forces subclasses to implement whatever genuinely needs to differ. | Cannot be instantiated directly, always requires at least one concrete subclass to actually use it. |
| Can hold real state (fields), unlike an interface. | Overusing abstract classes for things that are really just "capabilities" (better modeled as interfaces) can force an unnatural hierarchy. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Reaching for an abstract class when a plain interface would do, if there is no shared state or shared implementation, an interface is usually the better, more flexible fit.
- Forgetting that a subclass MUST implement every abstract method, or it becomes abstract itself and cannot be instantiated either.
- Putting too much shared logic in the abstract class, forcing every subclass into a rigid structure it does not really need.
- Confusing "cannot be instantiated" with "cannot be used," an abstract class is used constantly, just always through a concrete subclass.

### 12.2 Best Practices

- Reach for an abstract class specifically when subclasses share real state or real implementation, not just a method signature.
- Keep abstract methods focused on the parts that genuinely and meaningfully differ between subclasses.
- Document what each abstract method is expected to do, since the compiler only enforces that it exists, not that it behaves correctly.
- Choose interface vs abstract class based on the actual need: pure capability contract, use an interface, shared state plus partial implementation, use an abstract class.

---

## 13. Key Takeaways & Cheat Sheet

- An abstract class cannot be instantiated directly, and can mix concrete (shared) methods with abstract (subclass-provided) methods.
- Unlike an interface, an abstract class can hold real state (fields) and constructor logic.
- Every concrete subclass must implement every abstract method it inherits, or it remains abstract too.
- Use an abstract class when subclasses share real implementation or state, use an interface when you only need a pure capability contract.

| Aspect | Interface | Abstract Class |
|---|---|---|
| Implementation | None (except default methods) | Can mix concrete and abstract methods |
| State (fields) | Not allowed (only constants) | Fully allowed |
| Multiple inheritance | A class can implement many | A class can extend only one |
| Use when | Need a pure capability contract | Need shared state or shared logic |

> **Interview tip**
> 
> If asked "when would you use an abstract class over an interface," the fastest correct answer is: when subclasses genuinely share real state or implementation, not just a method signature, since only an abstract class can hold fields and concrete method bodies that every subclass inherits directly.
